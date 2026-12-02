# claude-wrap

Run `/wrap` at the end of a Claude Code session. It summarizes completed work, decisions, handoffs and next steps before you start a fresh conversation with `/clear`. It can keep the report in chat or append notes to a Markdown directory, including an Obsidian vault.

## Install

Requires Bash and Python 3.9 or later on Linux or macOS. Run `bash /path/to/claude-wrap/install.sh` from your project directory for a project install. For a global install, run the same command from any directory and select the global option. Start a new Claude Code session and run `/wrap`.

Chat-only is the default. For file output, choose an existing notes directory and optionally enable a daily notes subdirectory, profile notes, a task list and a tool register. Create any required subdirectories before running `/wrap`. Enable vault identity validation if the notes directory depends on a mount, and create its `.vault-id` before installation.

Personal settings are generated locally in `.claude/claude-wrap/profile.json`. Keep that directory and the generated `.claude/commands/wrap.md` and `.bak` out of shared repositories. Each project install can point to its own profile. Preserve a customized command and its helper scripts when upgrading. The installer asks before replacing an existing command and backs up the old command and generated profile. To migrate custom behavior, optionally add `"local_rules": "/absolute/path/to/local-rules.md"` to the generated profile and keep that rules file private. It can describe how to route a session, which sessions to exclude and how to review correction candidates. An optional `alternate_profiles` array of absolute profile paths makes those profiles available for routing. Generate each through a separate project install before adding it. Each write is checked against the selected profile independently.

The included writer enforces the configured directory and targets, checks the vault identity when enabled, and rejects symlinks. It limits writes made through this helper. Claude Code's own tool permissions govern its other filesystem actions.

## Handoffs

Any assistant can return a handoff. Ask for these fields when delegating, using the same IDs in the request and its response. The user can also paste a handoff from a separate chat.

| Field | What to provide |
| --- | --- |
| Project and parent session ID | Scope of the work |
| Participant and task ID | Who did the work and which delegated task it belongs to |
| Result and status | Outcome and whether work is done, blocked or pending |
| Changes | Relevant files, branch or commit |
| Checks | What was verified and how |
| Open items | Work still to do |

The command can request missing handoffs from linked assistants when their tools are available. Standalone chats can supply a handoff via copy and paste. The optional helper command `import-codex` accepts a known JSONL log, an exact worktree and a timezone-aware start and end. Use `python3 wrap.py import-codex --help` for syntax. The installer itself does not connect to external services.

## Test

`bash test.sh` checks installation modes, overwrite behavior, the Markdown writer and the Codex importer using synthetic data. Claude Code's in-session behavior and linked integrations depend on the running client, its tools and permissions.

MIT License.
