#!/usr/bin/env bash
set -euo pipefail

ask() {
  local answer
  read -r -p "$2 [${3}]: " answer || answer=""
  printf -v "$1" '%s' "${answer:-$3}"
}

base="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
command -v python3 >/dev/null || { echo "Python 3 is required." >&2; exit 1; }

echo "Configure /wrap"
ask name "What should the report call you?" "User"
ask language "Report language?" "English"
ask mode "Save to (1) chat or (2) Markdown directory?" "1"
notes="" daily="" profiles="" tasks="" tools="" vault_id=""
case "$mode" in
  1) ;;
  2)
    ask notes "Existing Markdown directory (absolute path)" ""
    [[ -n "$notes" ]] || { echo "A notes directory is required." >&2; exit 1; }
    ask daily "Daily notes subdirectory (empty = off)" ""
    ask profiles "Profile files (comma-separated relative paths, empty = off)" ""
    ask tasks "Task file (relative path, empty = off)" ""
    ask tools "Tool register (relative path, empty = off)" ""
    ask vault_id "Verify an existing .vault-id? (y/n)" "n"
    [[ "$vault_id" =~ ^[Yy]$ ]] || vault_id=""
    ;;
  *) echo "Choose 1 or 2." >&2; exit 1 ;;
esac
ask scope "Install (1) globally or (2) in the current project?" "1"
case "$scope" in
  1) config="$HOME/.claude" ;;
  2) config="$PWD/.claude" ;;
  *) echo "Choose 1 or 2." >&2; exit 1 ;;
esac
output="${WRAP_OUT:-$config/commands/wrap.md}"
if [[ -e "$output" ]]; then
  ask replace "Replace the installed command and keep a .bak copy? (y/n)" "n"
  [[ "$replace" =~ ^[Yy]$ ]] || exit 1
fi

python3 "$base/wrap.py" install "$output" "$name" "$language" "$notes" "$daily" "$profiles" "$tasks" "$tools" "$vault_id"
echo "Installed $output. Start a new Claude Code session and run /wrap."
