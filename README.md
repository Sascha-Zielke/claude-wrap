# claude-wrap

**Session-Abschluss für Claude Code · Session closeout for Claude Code**

[Deutsch](#deutsch) · [English](#english) · [MIT License](LICENSE)

---

## Deutsch

**`/wrap` hält fest, was du erledigt und entschieden hast und wo du weitermachst.** Du kannst die Zusammenfassung im Chat behalten oder sie in Markdown-Notizen ablegen, etwa in Obsidian. Danach kannst du selbst mit `/clear` eine neue Unterhaltung starten.

| Funktion | So funktioniert sie |
| --- | --- |
| **Abschlussbericht** | Claude fasst erledigte Arbeit, Entscheidungen, offene Aufgaben und den Einstieg für die nächste Session zusammen. Die Berichtssprache wählst du bei der Einrichtung. |
| **Markdown-Ablage** | Optional ergänzt `/wrap` Tagesnotizen, Profilnotizen, eine Aufgabenliste oder ein Tool-Register. Die Schreibziele legst du selbst fest. |
| **Übergaben** | Claude kann Berichte verknüpfter Assistenten einbeziehen und fehlende Übergaben über verfügbare Integrationen anfragen. Übergaben aus separaten Chats kannst du einfügen. |
| **Codex-Import** | Der optionale Helfer liest eine ausdrücklich angegebene JSONL-Datei und prüft, ob sie zum angegebenen Worktree und Zeitfenster gehört. |

### Schnellstart

Du brauchst Claude Code, Bash und Python 3.9 oder neuer unter Linux oder macOS.

1. Klone das Repository über **Code** auf GitHub.
2. Führe für eine projektbezogene Installation den folgenden Befehl **aus deinem Projektordner** aus. Für eine globale Installation kannst du den Befehl aus einem beliebigen Ordner starten und im Installer **global** wählen.

   ```bash
   bash /path/to/claude-wrap/install.sh
   ```

3. Starte eine neue Claude-Code-Sitzung und rufe `/wrap` auf.

**Standardmäßig bleibt der Bericht im Chat.** Für die Markdown-Ablage wählst du einen vorhandenen Ordner. Lege benötigte Unterordner vorher an. Bei einem eingebundenen Vault kannst du eine vorhandene `.vault-id` prüfen lassen. Der Schreibhelfer begrenzt seine eigenen Schreibvorgänge auf die konfigurierten Ziele und lehnt symbolische Links ab. Für andere Dateizugriffe gelten die Berechtigungen von Claude Code.

### Übergabeformat

Bitte beteiligte Assistenten beim Delegieren um eine kurze Übergabe mit diesen Angaben:

| Feld | Inhalt |
| --- | --- |
| Projekt und Hauptsitzungs-ID | Zu welcher Arbeit gehört die Übergabe? |
| Assistent und Auftrags-ID | Wer hat welchen Auftrag bearbeitet? |
| Status und Ergebnis | Erledigt, blockiert oder offen. Was kam dabei heraus? |
| Änderungen und Prüfungen | Relevante Dateien, Branch oder Commit und durchgeführte Prüfungen |
| Offene Punkte | Was muss noch erledigt werden? |

Syntax für den gezielten Codex-Import: `python3 wrap.py import-codex --help`.

### Lokale Einstellungen und Tests

Die Einstellungen liegen je nach Installationsort in `~/.claude/claude-wrap/profile.json` oder im Projekt unter `.claude/claude-wrap/profile.json`. Halte den Profilordner, generierte Befehlsdateien und ihre Sicherungen aus geteilten Repositories heraus. Der Installer fragt vor dem Ersetzen eines bestehenden Befehls nach und sichert ihn sowie ein vorhandenes Profil als `.bak`.

Optional kannst du im Profil lokale Markdown-Regeln über `local_rules` und weitere Profile über `alternate_profiles` hinterlegen. Beide verwenden absolute Pfade. Erzeuge zusätzliche Profile über separate Projektinstallationen. Lokale Regeln können die Ablage, Ausnahmen und Berichtsvorgaben beschreiben.

`bash test.sh` prüft den Installer, den Überschreibschutz, den Markdown-Schreibhelfer und den Codex-Import mit Beispieldaten. Übergaben in einer laufenden Claude-Sitzung hängen von den verfügbaren Werkzeugen und Berechtigungen ab.

---

## English

**`/wrap` captures what you finished, what you decided, and where to pick up next.** Keep the summary in chat or append it to Markdown notes, including an Obsidian vault. You can then run `/clear` to start a fresh conversation.

| Feature | How it works |
| --- | --- |
| **Closeout report** | Claude summarizes completed work, decisions, open tasks, and a starting point for the next session. Choose the report language during setup. |
| **Markdown notes** | Optionally append to daily notes, profile notes, a task list, or a tool register. You choose the write targets. |
| **Handoffs** | Claude can include reports from linked assistants and request missing handoffs through available integrations. You can paste handoffs from separate chats. |
| **Codex import** | The optional helper reads a JSONL file you specify and checks that it belongs to the given worktree and time window. |

### Quick start

You'll need Claude Code, Bash, and Python 3.9 or later on Linux or macOS.

1. Clone the repository using **Code** on GitHub.
2. For a project install, run the command below **from your project directory**. For a global install, run it from any directory and select **global** in the installer.

   ```bash
   bash /path/to/claude-wrap/install.sh
   ```

3. Start a new Claude Code session and run `/wrap`.

**The report stays in chat by default.** To save Markdown notes, choose an existing directory and create any required subdirectories beforehand. For a mounted vault, you can enable verification of an existing `.vault-id`. The write helper limits its own writes to configured targets and rejects symlinks. Claude Code's permissions govern its other filesystem actions.

### Handoff format

When delegating, ask participating assistants to return a short handoff with these fields:

| Field | What to provide |
| --- | --- |
| Project and parent session ID | Which work does this handoff belong to? |
| Assistant and task ID | Who handled which task? |
| Status and result | Done, blocked, or pending. What was the outcome? |
| Changes and checks | Relevant files, branch or commit, and checks performed |
| Open items | What still needs to happen? |

For scoped Codex import syntax, run `python3 wrap.py import-codex --help`.

### Local settings and tests

Depending on the install location, settings live in `~/.claude/claude-wrap/profile.json` or the project's `.claude/claude-wrap/profile.json`. Keep the profile directory, generated command files, and their backups out of shared repositories. The installer asks before replacing an existing command and makes `.bak` copies of the command and any existing profile.

Optionally, add local Markdown rules via `local_rules` and additional profiles via `alternate_profiles`. Both use absolute paths. Generate additional profiles through separate project installs. Local rules can describe where to save notes, which sessions to exclude, and what to include in reports.

`bash test.sh` checks the installer, overwrite protection, Markdown writer, and Codex importer with sample data. Handoffs in a running Claude session depend on available tools and permissions.
