#!/bin/sh
# Regression harness: install IS_Isolde into an APFS clone of a game folder and
# write a manifest of the resulting files, so two source trees can be compared.
#
# Usage: tools/tests/regress.sh SRC_GAME REPO_DIR "COMPONENTS" OUT_MANIFEST [CHECK_SCRIPT]
#
# SRC_GAME     game folder with chitin.key; it is only read, never written
# REPO_DIR     repository (or worktree) whose IS_Isolde folder is installed
# CHECK_SCRIPT optional; run as `CHECK_SCRIPT GAME_DIR` against the clone while the
#              mod is installed (before the clone is deleted), e.g.
#              tools/tests/bg1-checks.sh. It must only read the game folder; a
#              non-zero exit fails the run. The manifest is written first.
# COMPONENTS   e.g. "0" for BG:EE or "1 2" for BG2:EE
# OUT_MANIFEST receives one "NAME SHA1" line per file: every override/ file
#              listed in tools/tests/bg1-files.txt and bg2-files.txt (absent
#              ones show as "absent"), every override/ file listed in
#              tools/tests/tob-files.txt, eet-files.txt and sod-files.txt (if
#              it exists) that is present (absent ones are left out), plus
#              lang/en_US/dialog.tlk as dialog.tlk
#
# The clone is made with `cp -cR` (copy-on-write, no space used). If the source
# already has IS_Isolde installed (WeiDU.log), it is uninstalled in the clone
# first, with the clone's own setup-IS_Isolde, so the manifest starts from the
# game without Isolde. Other installed mods stay. The clone is deleted at the end.
set -eu

[ $# -eq 4 ] || [ $# -eq 5 ] || { echo "Usage: $0 SRC_GAME REPO_DIR \"COMPONENTS\" OUT_MANIFEST [CHECK_SCRIPT]" >&2; exit 2; }
CHECK=${5:-}
[ -z "$CHECK" ] || { [ -x "$CHECK" ] && CHECK=$(cd "$(dirname "$CHECK")" && pwd -P)/$(basename "$CHECK"); } || { echo "CHECK_SCRIPT is not executable: ${5:-}" >&2; exit 2; }
SRC=$1; REPO=$(cd "$2" && pwd -P); COMPONENTS=$3
mkdir -p "$(dirname "$4")"
OUT=$(cd "$(dirname "$4")" && pwd -P)/$(basename "$4")
HERE=$(cd "$(dirname "$0")" && pwd)
SCRATCH=${TMPDIR:-/tmp}
SCRATCH=${REGRESS_SCRATCH:-$SCRATCH}

[ -f "$SRC/chitin.key" ] || { echo "SRC_GAME has no chitin.key: $SRC" >&2; exit 2; }
SRC=$(cd "$SRC" && pwd -P)
mkdir -p "$SCRATCH"; SCRATCH=$(cd "$SCRATCH" && pwd -P)
case "$SRC/" in "$SCRATCH"/*) echo "SRC_GAME is inside the scratch folder: $SRC" >&2; exit 2 ;; esac
[ -d "$REPO/IS_Isolde" ] || { echo "no IS_Isolde in $REPO" >&2; exit 2; }
WEIDU="$REPO/tools/weidu/weidu"
[ -x "$WEIDU" ] || WEIDU="$HERE/../weidu/weidu"
[ -x "$WEIDU" ] || { echo "WeiDU binary not found" >&2; exit 2; }

guard() { (cd "$SRC" && ls -lR . 2>&1 | shasum -a 1 | cut -d' ' -f1); }
GUARD_BEFORE=$(guard)

CLONE=$(mktemp -d "$SCRATCH/regress-clone.XXXXXX")
# On INT/TERM: remove the clone and stop (130/143); the EXIT trap is cleared
# first so the removal runs once.
trap 'rm -rf "$CLONE"' EXIT
trap 'trap - EXIT; rm -rf "$CLONE"; exit 130' INT
trap 'trap - EXIT; rm -rf "$CLONE"; exit 143' TERM
G="$CLONE/game"
cp -cR "$SRC" "$G"
cd "$G"

ARGS="--language 0 --use-lang en_US --no-exit-pause --noautoupdate --skip-at-view --log setup-IS_Isolde.debug"
# Remove an older IS_Isolde that the source has installed (clone only).
if [ -f setup-IS_Isolde ] && grep -qi '^~IS_ISOLDE/IS_ISOLDE.TP2~' WeiDU.log 2>/dev/null; then
  OLD=$(grep -i '^~IS_ISOLDE/IS_ISOLDE.TP2~' WeiDU.log | sed 's/.*#0 #\([0-9]*\).*/\1/' | sort -rn | tr '\n' ' ')
  ./setup-IS_Isolde $ARGS --force-uninstall-list $OLD </dev/null >/dev/null 2>&1 || true
  if grep -qi '^~IS_ISOLDE/IS_ISOLDE.TP2~' WeiDU.log; then
    echo "FAIL: could not uninstall the old IS_Isolde in the clone" >&2; exit 1
  fi
fi
rm -rf IS_Isolde
cp -R "$REPO/IS_Isolde" IS_Isolde
cp "$WEIDU" setup-IS_Isolde
./setup-IS_Isolde $ARGS --force-install-list $COMPONENTS </dev/null >"$CLONE/install.log" 2>&1 || true
for c in $COMPONENTS; do
  grep -qi "^~IS_ISOLDE/IS_ISOLDE.TP2~ #0 #$c " WeiDU.log ||
    { echo "FAIL: component $c not installed; see $CLONE/install.log" >&2; tail -20 "$CLONE/install.log" >&2; trap - EXIT; exit 1; }
done

NAMES=$( { grep -hv '^#' "$HERE/bg1-files.txt" "$HERE/bg2-files.txt"
           grep -h '^# patched:' "$HERE/bg1-files.txt" "$HERE/bg2-files.txt" | sed 's/^# patched: *//'
         } | grep -v '^$' | sort -u)
{
  for n in $NAMES; do
    if [ -f "override/$n" ]; then echo "$n $(shasum -a 1 "override/$n" | cut -d' ' -f1)"; else echo "$n absent"; fi
  done
  # Present-only lists: games without these components get the same manifest.
  EXTRA_NAMES=$( { for f in tob-files.txt eet-files.txt sod-files.txt; do
                     [ -f "$HERE/$f" ] || continue
                     grep -hv '^#' "$HERE/$f"; sed -n 's/^# patched: *//p' "$HERE/$f"
                   done; } | grep -v '^$' | sort -u)
  for n in $EXTRA_NAMES; do
    case " $(echo $NAMES) " in *" $n "*) continue ;; esac
    [ -f "override/$n" ] && echo "$n $(shasum -a 1 "override/$n" | cut -d' ' -f1)"
  done
  echo "dialog.tlk $(shasum -a 1 lang/en_US/dialog.tlk | cut -d' ' -f1)"
} >"$OUT"

if [ -n "$CHECK" ]; then
  "$CHECK" "$G" || { echo "FAIL: check script failed: $CHECK" >&2; exit 1; }
fi

cd /
rm -rf "$CLONE"; trap - EXIT INT TERM
GUARD_AFTER=$(guard)
[ "$GUARD_BEFORE" = "$GUARD_AFTER" ] || { echo "FAIL: SRC_GAME changed during the run: $SRC" >&2; exit 1; }
echo "wrote $OUT ($(wc -l <"$OUT" | tr -d ' ') lines)"
