#!/usr/bin/env python3
"""Install a local /wrap profile, append notes, and import scoped Codex turns."""

import argparse
import datetime as dt
import fcntl
import json
import os
from pathlib import Path
import re
import shlex
import shutil
import stat
import sys
import tempfile


def atomic_text(path, text):
    with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", dir=path.parent, delete=False) as file:
        temporary = Path(file.name)
        try:
            file.write(text)
            file.close()
            temporary.replace(path)
        finally:
            temporary.unlink(missing_ok=True)


def safe_parts(value):
    path = Path(value)
    if path.is_absolute() or ".." in path.parts or not path.parts:
        raise ValueError("Targets must be relative paths inside the configured directory.")
    return path.parts


def install(args):
    out = Path(args.output).absolute()
    out.parent.mkdir(parents=True, exist_ok=True)
    data = out.parent.parent / "claude-wrap" if out.parent.name == "commands" else out.parent / (out.stem + ".data")
    data.mkdir(mode=0o700, exist_ok=True)
    helper, profile = data / "wrap.py", data / "profile.json"
    config = {"name": args.name, "language": args.language, "notes": None, "targets": {}}
    if args.notes:
        root = Path(args.notes).expanduser()
        if not root.is_absolute() or not root.is_dir():
            raise ValueError("Choose an existing absolute notes directory.")
        root = root.resolve(strict=True)
        config["notes"] = str(root)
        if args.verify:
            config["vault_id"] = (root / ".vault-id").read_text(encoding="utf-8").strip()
            if not config["vault_id"]:
                raise ValueError("The vault identity file is empty.")
        for kind in ("daily", "tasks", "tools"):
            value = getattr(args, kind)
            if value:
                safe_parts(value)
                config["targets"][kind] = value
        for index, value in enumerate(filter(None, (item.strip() for item in args.profiles.split(","))), 1):
            safe_parts(value)
            config["targets"][f"profile-{index}"] = value
    source = Path(__file__).with_name("wrap.md").read_text(encoding="utf-8")
    binding = (
        "\n\n## Local installation\n\n"
        f"Read the local profile at `{profile}`. Its configured targets are opt-in. "
        f"Invoke `python3 {shlex.quote(str(helper))} --help` for available operations. "
        f"For writes pass `--profile {shlex.quote(str(profile))}` to `append`.\n"
    )
    if out.exists():
        shutil.copyfile(out, out.with_suffix(out.suffix + ".bak"))
        if profile.exists():
            shutil.copyfile(profile, profile.with_suffix(".json.bak"))
    atomic_text(helper, Path(__file__).read_text(encoding="utf-8"))
    atomic_text(profile, json.dumps(config, indent=2, ensure_ascii=False) + "\n")
    atomic_text(out, "---\ndescription: Summarize the current session and save configured notes\ndisable-model-invocation: true\n---\n\n" + source + binding)


def open_folder(parts):
    flags = os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW
    descriptor = os.open("/", flags)
    try:
        for part in parts:
            child = os.open(part, flags, dir_fd=descriptor)
            os.close(descriptor)
            descriptor = child
        return descriptor
    except BaseException:
        os.close(descriptor)
        raise


def append(args):
    config = json.loads(Path(args.profile).read_text(encoding="utf-8"))
    if not config["notes"] or args.target not in config["targets"]:
        raise ValueError("This write target is disabled.")
    if not re.fullmatch(r"[A-Za-z0-9._-]{1,128}", args.key):
        raise ValueError("Supply a stable entry key using letters, digits, dot, underscore or hyphen.")
    parts = safe_parts(config["targets"][args.target])
    day = dt.date.fromisoformat(args.date) if args.date else dt.date.today()
    if args.target == "daily":
        if day > dt.date.today():
            raise ValueError("Daily entry date is in the future.")
        parts += (f"{day.isoformat()}.md",)
    if Path(parts[-1]).suffix.lower() != ".md":
        raise ValueError("Only Markdown targets are supported.")
    root = Path(config["notes"])
    if not root.is_absolute() or ".." in root.parts:
        raise ValueError("The configured notes root is invalid.")
    content = sys.stdin.read().strip()
    if not content:
        raise ValueError("The note is empty.")
    marker = f"<!-- claude-wrap:{args.key} -->\n"
    root_fd = open_folder(root.parts[1:])
    folder_fd = os.dup(root_fd)
    try:
        if "vault_id" in config:
            identity = os.open(".vault-id", os.O_RDONLY | os.O_NOFOLLOW, dir_fd=root_fd)
            with os.fdopen(identity, encoding="utf-8") as file:
                if file.read().strip() != config["vault_id"]:
                    raise ValueError("Vault identity does not match.")
        for part in parts[:-1]:
            child = os.open(part, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW, dir_fd=folder_fd)
            os.close(folder_fd)
            folder_fd = child
        fd = os.open(parts[-1], os.O_RDWR | os.O_APPEND | os.O_CREAT | os.O_NOFOLLOW | os.O_NONBLOCK, 0o600, dir_fd=folder_fd)
        with os.fdopen(fd, "a+", encoding="utf-8") as file:
            info = os.fstat(file.fileno())
            if not stat.S_ISREG(info.st_mode) or info.st_nlink != 1:
                raise ValueError("Refusing to append to a non-regular or hard-linked file.")
            fcntl.flock(file, fcntl.LOCK_EX)
            file.seek(0)
            previous = file.read()
            if marker.rstrip() in previous.splitlines():
                print("Entry already saved.")
                return
            if not previous and args.target == "daily":
                file.write(f"---\ntags: [daily-note]\ndate: {day.isoformat()}\n---\n")
            file.write("\n" + marker + content + "\n")
        print(root.joinpath(*parts))
    finally:
        os.close(folder_fd)
        os.close(root_fd)


def timestamp(value):
    result = dt.datetime.fromisoformat(value.replace("Z", "+00:00"))
    if result.tzinfo is None:
        raise ValueError("Timestamps must include a time zone.")
    return result


def import_codex(args):
    start, end = timestamp(args.since), timestamp(args.until)
    if start >= end:
        raise ValueError("The time window must have a positive duration.")
    expected = Path(args.worktree).resolve(strict=True)
    turns = []
    pending = ""
    with Path(args.log).open(encoding="utf-8") as file:
        first = json.loads(file.readline())
        metadata = first.get("payload", {})
        if first.get("type") != "session_meta" or not metadata.get("id") or not metadata.get("cwd"):
            raise ValueError("Codex session metadata is missing.")
        if Path(metadata["cwd"]).resolve() != expected or not start <= timestamp(metadata["timestamp"]) <= end:
            raise ValueError("Codex session is outside the configured worktree or time window.")
        for line in file:
            event = json.loads(line)
            if "timestamp" not in event or not start <= timestamp(event["timestamp"]) <= end:
                continue
            payload = event.get("payload", {})
            if event.get("type") == "response_item" and payload.get("type") == "message" and payload.get("role") == "user":
                pending = "\n".join(item["text"] for item in payload.get("content", []) if isinstance(item.get("text"), str))
            elif event.get("type") == "event_msg" and payload.get("type") == "task_complete" and pending:
                turns.append({"task": pending[:1000], "result": (payload.get("last_agent_message") or "")[:2000]})
                pending = ""
    print(json.dumps({"session_id": metadata["id"], "turns": turns}, ensure_ascii=False))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    setup = commands.add_parser("install")
    for name in ("output", "name", "language", "notes", "daily", "profiles", "tasks", "tools", "verify"):
        setup.add_argument(name)
    setup.set_defaults(action=install)
    writer = commands.add_parser("append")
    for option in ("profile", "target", "key"):
        writer.add_argument(f"--{option}", required=True)
    writer.add_argument("--date")
    writer.set_defaults(action=append)
    importer = commands.add_parser("import-codex")
    for option in ("log", "worktree", "since", "until"):
        importer.add_argument(f"--{option}", required=True)
    importer.set_defaults(action=import_codex)
    args = parser.parse_args()
    try:
        args.action(args)
    except (OSError, ValueError, KeyError, TypeError) as error:
        parser.exit(1, f"claude-wrap: {error}\n")


if __name__ == "__main__":
    main()
