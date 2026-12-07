#!/bin/sh
# Copy the mod into a BG:EE or BG2:EE installation and (re)install it with WeiDU.
#
# Usage:
#   tools/dev-install.sh "/path/to/game folder" [install|uninstall|reinstall]
#
# The game path can also be given through the BGEE_DIR or BG2EE_DIR environment
# variable. The folder must contain chitin.key. A BG2:EE folder (one that has
# AR0903.ARE) installs components 1 (SoA) and 2 (ToB); a BG:EE folder installs component 0
# and, if it has Siege of Dragonspear as dlc/sod-dlc.zip, must be merged first
# with DLC Merger (see README.md).
set -eu

REPO_DIR=$(cd "$(dirname "$0")/.." && pwd)
GAME_DIR=${1:-${BGEE_DIR:-${BG2EE_DIR:-}}}
ACTION=${2:-reinstall}

if [ -z "$GAME_DIR" ] || [ ! -f "$GAME_DIR/chitin.key" ]; then
  echo "Give the game folder (the one with chitin.key) as the first argument or in BGEE_DIR / BG2EE_DIR." >&2
  exit 1
fi

case "$(uname -s)-$(uname -m)" in
  Darwin-*) WEIDU="$REPO_DIR/tools/weidu/weidu" ;;
  *) WEIDU=$(command -v weidu || true) ;;
esac
if [ -z "$WEIDU" ] || [ ! -x "$WEIDU" ]; then
  echo "WeiDU not found. Put the WeiDU binary in tools/weidu/ or on PATH." >&2
  exit 1
fi

cd "$GAME_DIR"
# Decide the game from its resources: AR0903 (Order of the Radiant Heart) is
# BG2:EE, AR2600 (Candlekeep) is BG:EE. WeiDU exits 0 even after a fatal error,
# so if it fails or lists neither area, stop rather than guess the component.
GAME_FILES=$("$WEIDU" --game . --list-files 2>&1) || GAME_FILES=
if printf '%s\n' "$GAME_FILES" | grep -qi '^AR0903\.ARE'; then
  COMPONENT="1 2"   # BG2:EE: Shadows of Amn and Throne of Bhaal
elif ! printf '%s\n' "$GAME_FILES" | grep -qi '^AR2600\.ARE'; then
  echo "weidu --list-files failed in $GAME_DIR, or it is neither BG:EE nor BG2:EE:" >&2
  printf '%s\n' "$GAME_FILES" | grep -i 'error' | head -3 >&2
  exit 1
else
  COMPONENT=0   # BG:EE
  if [ -f dlc/sod-dlc.zip ]; then
    echo "dlc/sod-dlc.zip is still active: merge it with DLC Merger before installing mods." >&2
    exit 1
  fi
fi
WEIDU_ARGS="--language 0 --use-lang en_US --no-exit-pause --noautoupdate --skip-at-view --log setup-IS_Isolde.debug"

if [ "$ACTION" = uninstall ] || [ "$ACTION" = reinstall ]; then
  # Uninstall only the components WeiDU.log lists, the last one first (WeiDU
  # fails when asked to remove a component that is not installed).
  INSTALLED=""
  for c in $COMPONENT; do
    if grep -qi "^~IS_ISOLDE/IS_ISOLDE.TP2~ #[0-9]* #$c " WeiDU.log 2>/dev/null; then
      INSTALLED="$c $INSTALLED"
    fi
  done
  if [ -f setup-IS_Isolde ] && [ -n "$INSTALLED" ]; then
    ./setup-IS_Isolde $WEIDU_ARGS --force-uninstall-list $INSTALLED </dev/null
  fi
fi

if [ "$ACTION" = install ] || [ "$ACTION" = reinstall ]; then
  rm -rf IS_Isolde
  cp -R "$REPO_DIR/IS_Isolde" IS_Isolde
  cp "$WEIDU" setup-IS_Isolde
  ./setup-IS_Isolde $WEIDU_ARGS --force-install-list $COMPONENT </dev/null
fi
