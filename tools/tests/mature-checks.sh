#!/bin/sh
# Structural checks of the optional "Mature romance scenes (18+)" component
# (IS_Isolde component 4) in an installed BG2:EE or EET game folder:
#
#   tools/tests/mature-checks.sh GAME_DIR
#
# The mode follows WeiDU.log:
#  - component 4 installed: every scene has its queue block, start block and
#    opening state behind the romance, rivalry, Elara-first and male-protagonist
#    gates (mature-gates.py).
#  - component 4 not installed: no IS#Mature string in her scripts and
#    dialogues.
# The game folder is only read. Exit 0 = pass.
set -eu

REPO=$(cd "$(dirname "$0")/../.." && pwd)
GAME=${1:?usage: mature-checks.sh GAME_DIR}
WEIDU="$REPO/tools/weidu/weidu"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

comp_logged() { grep -qi "^~IS_ISOLDE/IS_ISOLDE.TP2~ #[0-9]* #$1 " "$GAME/WeiDU.log"; }

FILES='IS#I2.BCS IS#I2J.DLG'
TOB=0
MERGED=0
if comp_logged 2 || comp_logged 3; then
  TOB=1
  # After EET_end (logged after IS_Isolde component 3) IS#I25J.DLG is a stub: its
  # states were merged into IS#I2J. Same signal as eet-checks.sh, not a file size.
  ISOLDE_LINE=$(grep -ni '^~IS_ISOLDE/IS_ISOLDE.TP2~ #[0-9]* #3 ' "$GAME/WeiDU.log" | head -1 | cut -d: -f1)
  EETEND_LINE=$(grep -ni '^~EET_END/EET_END.TP2~' "$GAME/WeiDU.log" | tail -1 | cut -d: -f1)
  if [ -n "$ISOLDE_LINE" ] && [ -n "$EETEND_LINE" ] && [ "$EETEND_LINE" -gt "$ISOLDE_LINE" ]; then
    FILES="$FILES IS#I225.BCS"; MERGED=1
  else
    [ -f "$GAME/override/IS#I25J.DLG" ] || { echo "mature-checks: IS#I25J.DLG missing and EET_end is not logged after IS_Isolde" >&2; exit 1; }
    FILES="$FILES IS#I225.BCS IS#I25J.DLG"
  fi
fi

for entry in chitin.key data lang; do ln -sf "$GAME/$entry" "$WORK/$entry"; done
mkdir -p "$WORK/out"
for file in $FILES; do cp "$GAME/override/$file" "$WORK/out/$file"; done
(cd "$WORK" && "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom \
  $(for file in $FILES; do printf 'out/%s ' "$file"; done) --out out) >"$WORK/decompile.log" 2>&1
if grep -qiE 'parse error|parse warning|fatal' "$WORK/decompile.log"; then
  cat "$WORK/decompile.log" >&2
  exit 1
fi

if comp_logged 4; then
  python3 "$REPO/tools/tests/mature-gates.py" "$WORK/out" "$TOB" "$MERGED"
  echo "mature-checks: PASS (installed)"
else
  if grep -l 'IS#Mature' "$WORK"/out/*.baf "$WORK"/out/*.d 2>/dev/null; then
    echo "mature-checks: IS#Mature found without component 4" >&2
    exit 1
  fi
  # dialog.tlk is not checked: WeiDU leaves the strings it appended when only
  # component 4 is uninstalled, and nothing refers to them any more.
  echo "mature-checks: PASS (not installed)"
fi
