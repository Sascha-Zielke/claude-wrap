#!/usr/bin/env bash
# Selbsttest: Antworten per stdin, Ergebnis prüfen.
set -euo pipefail
cd "$(dirname "$0")"; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
# Variante A: Vault, Tagesnotiz, Profil, Codex, Subsessions, ausführlich
printf 'Anna\nDeutsch\n1\n%s\nj\nDaily\nProfil.md\nTodo.md\n\nj\nj\nj\n2\n1\n' "$T/vault" | WRAP_OUT="$T/a.md" ./install.sh >/dev/null
grep -q "Anna" "$T/a.md" && grep -q "$T/vault/Daily" "$T/a.md" && grep -q "Profil.md" "$T/a.md" && grep -q "Autonom abgelegt" "$T/a.md" && grep -q ausführlich "$T/a.md"
grep -q "Schritt 1b — Codex-Arbeit" "$T/a.md" && grep -q "🤝 Codex" "$T/a.md" && grep -q "(Codex)" "$T/a.md"
grep -q "Schritt 1c — Subsessions" "$T/a.md" && grep -q "🧩 Subsessions" "$T/a.md" && grep -q "### Subsessions" "$T/a.md"
# Das eingebettete Python-Skript muss gültig sein
sed -n "/^python3 -I - <<'EOF'$/,/^EOF$/p" "$T/a.md" | sed '1d;$d' > "$T/codex.py"
python3 -m py_compile "$T/codex.py"
# Variante B: nur Chat, keine Transparenzzeile, ohne Codex und Subsessions
printf 'Bob\nEnglish\n2\nn\nn\nn\n1\n1\n' | WRAP_OUT="$T/b.md" ./install.sh >/dev/null
grep -q "Nichts sichern" "$T/b.md" && ! grep -q "Autonom abgelegt" "$T/b.md" && ! grep -q "Tagesnotiz" "$T/b.md"
! grep -q "Codex" "$T/b.md" && ! grep -q "Subsessions" "$T/b.md"
echo "OK"
