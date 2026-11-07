#!/usr/bin/env bash
# Selbsttest: Antworten per stdin, Ergebnis prüfen.
set -euo pipefail
cd "$(dirname "$0")"; T=$(mktemp -d)
# Variante A: Vault, Tagesnotiz, Profil, ausführlich
printf 'Anna\nDeutsch\n1\n%s\nj\nDaily\nProfil.md\nTodo.md\n\nj\n2\n1\n' "$T/vault" | WRAP_OUT="$T/a.md" ./install.sh >/dev/null
grep -q "Anna" "$T/a.md" && grep -q "$T/vault/Daily" "$T/a.md" && grep -q "Profil.md" "$T/a.md" && grep -q "Autonom abgelegt" "$T/a.md" && grep -q ausführlich "$T/a.md"
# Variante B: nur Chat, keine Transparenzzeile
printf 'Bob\nEnglish\n2\nn\n1\n1\n' | WRAP_OUT="$T/b.md" ./install.sh >/dev/null
grep -q "Nichts sichern" "$T/b.md" && ! grep -q "Autonom abgelegt" "$T/b.md" && ! grep -q "Tagesnotiz" "$T/b.md"
echo "OK"
