# claude-wrap

Ein `/wrap`-Befehl für [Claude Code](https://claude.com/claude-code): Vor `/clear` oder am Ende einer Session wertet Claude die Konversation aus, sichert Erkenntnisse und offene Aufgaben in deinen Notizen und gibt einen kurzen Abschlussbericht.

Damit es zu dir passt, richtest du es einmal über einen **Fragenkatalog** ein. Der Installer erzeugt daraus deine persönliche `wrap.md`.

## Installation

```bash
git clone https://github.com/Sascha-Zielke/claude-wrap.git
cd claude-wrap
./install.sh
```

Danach Claude Code neu starten und `/wrap` eingeben.

## Was gefragt wird

1. Wie Claude dich nennen soll
2. Sprache des Berichts
3. Wohin gesichert wird: Notiz-Ordner (Obsidian oder beliebiger Markdown-Ordner) oder nur Chat
4. Pfad zum Notiz-Ordner
5. Tagesnotiz pro Session ja/nein, und in welchem Unterordner
6. Profil-Dateien, die auf Updates geprüft werden (z. B. „Über mich.md")
7. Datei für offene Aufgaben
8. Datei als Tool-/Skill-Register
9. Zeile „Autonom abgelegt" im Bericht (Transparenz, was Claude ungefragt geschrieben hat)
10. Arbeitet Codex (OpenAI) mit? Dann erfasst /wrap auch dessen Sitzungen aus `~/.codex/sessions` (ohne Doppelungen mit Aufträgen aus der Konversation)
11. Startet Claude Subsessions (`start_session` in Claude Desktop)? Dann liest /wrap deren Berichte, stößt ein fehlendes /wrap an und verweist im Tagesnotiz-Block nur auf sie
12. Berichtslänge kurz/ausführlich
13. Installationsort: global oder nur aktuelles Projekt

Bestehende `wrap.md` wird nur nach Rückfrage überschrieben (Backup als `.bak`).
Neu einrichten: `./install.sh` einfach nochmal ausführen.

## Test

```bash
./test.sh
```

## Lizenz

MIT
