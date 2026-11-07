#!/usr/bin/env bash
# claude-wrap: Fragenkatalog -> persönliche /wrap-Datei für Claude Code.
# Aufruf: ./install.sh            (interaktiv)
#         WRAP_OUT=/pfad ./install.sh   (Zieldatei überschreiben, z. B. für Tests)
set -euo pipefail

ask() { # ask VAR "Frage" "default"
  local a; read -r -p "$2${3:+ [$3]}: " a || a=""
  printf -v "$1" '%s' "${a:-$3}"
}
yn() { local a; read -r -p "$1 [${2}]: " a || a=""; a="${a:-$2}"; [[ "$a" =~ ^([jJyY]) ]]; }

echo "== /wrap einrichten — ein paar Fragen, dann ist es auf dich zugeschnitten =="
echo

echo "1/9  Wer bist du?"
ask NAME "     Wie soll Claude dich nennen" "Du"
echo "2/9  Sprache des Abschlussberichts"
ask LANG_ "     (z. B. Deutsch, English)" "Deutsch"

echo "3/9  Wohin soll Claude Erkenntnisse sichern?"
echo "     1) Notiz-Ordner (Obsidian-Vault oder beliebiger Markdown-Ordner)"
echo "     2) Nirgends — nur Bericht im Chat"
ask MODE "     Auswahl" "1"
NOTES=""; DAILY=""; DAILYDIR=""; PROFILES=""; TASKS=""; TOOLS=""
if [ "$MODE" = "1" ]; then
  ask NOTES "4/9  Pfad zum Notiz-Ordner (absolut)" "$HOME/Notizen"
  [ -d "$NOTES" ] || echo "     Hinweis: $NOTES existiert noch nicht — wird von Claude bei Bedarf angelegt."
  if yn "5/9  Tagesnotiz (Logbuch) pro Session schreiben?" "j"; then
    DAILY=1; ask DAILYDIR "     Unterordner dafür" "Daily Notes"
  fi
  echo "6/9  Profil-/Kontext-Dateien, die Claude auf Updates prüfen soll"
  echo "     (z. B. 'Über mich.md', 'Schreibstil.md' — relativ zum Notiz-Ordner, kommagetrennt, leer = keine)"
  ask PROFILES "     Dateien" ""
  ask TASKS "7/9  Datei für offene Aufgaben (relativ, leer = keine)" "Offene Aufgaben.md"
  ask TOOLS "8/9  Datei als Register für neue Tools/Skills (relativ, leer = keine)" ""
fi
yn "9/9  Zeile 'Autonom abgelegt' im Bericht (zeigt, was Claude ungefragt geschrieben hat)?" "j" && TRANSP=1 || TRANSP=""
echo
echo "Berichtslänge: 1) kurz  2) ausführlich"
ask LEN "     Auswahl" "1"

echo
echo "Wo installieren?  1) global (~/.claude/commands, in jedem Projekt)  2) nur dieses Projekt (./.claude/commands)"
ask WHERE "     Auswahl" "1"
if [ -n "${WRAP_OUT:-}" ]; then OUT="$WRAP_OUT"
elif [ "$WHERE" = "2" ]; then OUT="$PWD/.claude/commands/wrap.md"
else OUT="$HOME/.claude/commands/wrap.md"; fi

[ -e "$OUT" ] && { yn "$OUT existiert — überschreiben? (Backup .bak wird angelegt)" "n" || { echo "Abgebrochen."; exit 1; }; cp "$OUT" "$OUT.bak"; }
mkdir -p "$(dirname "$OUT")"

{
cat <<HEAD
---
description: Session-Abschluss vor /clear. Wertet die Konversation aus, sichert Erkenntnisse und offene Aufgaben und gibt einen Abschlussbericht. Use when $NAME /clear nutzen will oder eine Session abschließt.
argument-hint: ""
---

# /wrap — Session-Abschluss

Antworte auf **$LANG_**. Sprich den Nutzer als **$NAME** an. Führe jetzt einen strukturierten Abschluss durch, bevor der Kontext gecleart wird.

## Schritt 1 — Konversation auswerten

Lies die Konversation vollständig und extrahiere:
1. **Erkenntnisse und Entscheidungen**, die noch nirgends festgehalten sind
2. **Neue Tools/Skills/MCPs**, die eingerichtet oder beschlossen wurden
3. **Offene Aufgaben**, die weitergeführt werden müssen
HEAD

if [ "$MODE" = "1" ]; then
cat <<NOTE

## Schritt 2 — Sichern

Notiz-Ordner: \`$NOTES\`. Schreibe nur dorthin, nie außerhalb. Ist er nicht erreichbar: abbrechen und melden, nicht woandershin ausweichen.
Bestehende Dateien ergänzen oder anhängen, nie überschreiben.
NOTE
[ -n "$PROFILES" ] && cat <<PROF

**Profil-Dateien prüfen** (relativ zum Notiz-Ordner): $PROFILES
Prüffragen: Wurde ein Kommunikationsstil, Ziel oder eine Präferenz sichtbar, die noch fehlt? Nur bei echtem Neuwert aktualisieren, kein Padding. Kleine Ergänzung direkt, größere Änderung als Vorschlag.
PROF
[ -n "$TASKS" ] && printf '\n**Offene Aufgaben** → `%s` aktualisieren.\n' "$TASKS"
[ -n "$TOOLS" ] && printf '\n**Neue Tools/Skills** → `%s` aktualisieren.\n' "$TOOLS"
[ -n "$DAILY" ] && cat <<DAY

## Schritt 3 — Tagesnotiz (immer, auch bei kurzen Sessions)

Datei: \`$NOTES/$DAILYDIR/JJJJ-MM-TT.md\` (heutiges Datum). Existiert sie, die Session als neuen Block **anhängen**; sonst neu anlegen mit Frontmatter \`tags: [daily-note]\` und \`date:\`.

\`\`\`
## ✅ Session — <Kurztitel>
### Erledigt
- …
### Entscheidungen
- …
### Offen
- …
\`\`\`
Leere Abschnitte weglassen. Keine Floskeln.
DAY
else
cat <<NONE

## Schritt 2 — Nichts sichern

Es gibt keinen Notiz-Ordner. Schreibe keine Dateien; alles landet im Bericht.
NONE
fi

cat <<REP

## Abschlussbericht

\`\`\`
✅ Session-Abschluss
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
📝 Gesichert:  [was wo gespeichert wurde]
REP
[ -n "$TRANSP" ] && echo '🗂️ Autonom abgelegt: [alles, was ohne Rückfrage geschrieben/geändert wurde, mit Pfad; sonst "nichts"]'
cat <<REP2
⏳ Offen:      [was nächste Session weitermacht]
🧠 Kontext:    [ein Satz als Einstieg für die nächste Session]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
→ Jetzt kannst du /clear nutzen.
\`\`\`
REP2
[ "$LEN" = "2" ] && echo '
Bericht ausführlich: je Punkt Zieldatei und Aktion nennen, Unsicherheiten als Hinweis kennzeichnen.' \
 || echo '
Bericht kurz halten. Ist nichts zu sichern, kurz bestätigen und direkt berichten.'
[ -n "$TRANSP" ] && echo '"Autonom abgelegt" ist Pflicht: weise aktiv darauf hin, was du selbstständig geschrieben hast.'
} > "$OUT"

echo
echo "Fertig: $OUT"
echo "Starte Claude Code neu und nutze /wrap."
