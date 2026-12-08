#!/bin/sh
# Copy the mod into a BG:EE, BG2:EE or EET installation and (re)install it with WeiDU.
#
# Usage:
#   tools/dev-install.sh "/path/to/game folder" [install|uninstall|reinstall|uninstall-mature]
#
# The game path can also be given through the BGEE_DIR or BG2EE_DIR environment
# variable. The folder must contain chitin.key.
# - An EET folder (one that has EET/EET.tp2) installs component 3. EET_end must
#   stay the last mod, so the run is wrapped: EET_end is uninstalled first and
#   reinstalled at the end (from an EXIT trap, so also after a failure).
# - A BG2:EE folder (one that has AR0903.ARE) installs components 1 (SoA) and
#   2 (ToB).
# - A BG:EE folder installs component 0 and, if it has Siege of Dragonspear as
#   dlc/sod-dlc.zip, must be merged first with DLC Merger (see README.md).
#
# The optional mature romance scenes (component 4) are not installed by
# default. IS_MATURE=1 adds them to install and reinstall (BG2:EE and EET
# only), IS_MATURE=0 leaves them out. With IS_MATURE unset, a run in a terminal
# asks; a run without a terminal (tests, scripts) leaves them out. An uninstall
# or reinstall always removes component 4 first when it is in WeiDU.log. The
# action uninstall-mature removes component 4 alone. The component needs the
# local, untracked IS_Isolde/tra/english/bg2_romance_mature.tra.
#
# Exit status: non-zero if any WeiDU step fails (checked against WeiDU.log,
# since WeiDU can exit 0 after an error) or, on EET, if EET_end is not in
# WeiDU.log at the end.
#
# Test hook: IS_TEST_BAD_COMPONENT=N makes the mod install step ask for
# component N instead (used by tools/tests/eet-tooling-test.sh).
# Test hook: IS_TEST_SKIP_EET_END=1 leaves EET_end uninstalled at the end (to
# check the mod in the state it has before EET_end). Any later run without it
# reinstalls EET_end.
set -eu

REPO_DIR=$(cd "$(dirname "$0")/.." && pwd)
GAME_DIR=${1:-${BGEE_DIR:-${BG2EE_DIR:-}}}
ACTION=${2:-reinstall}

if [ -z "$GAME_DIR" ] || [ ! -f "$GAME_DIR/chitin.key" ]; then
  echo "Give the game folder (the one with chitin.key) as the first argument or in BGEE_DIR / BG2EE_DIR." >&2
  exit 1
fi
case "$ACTION" in
  install|uninstall|reinstall|uninstall-mature) ;;
  *) echo "Unknown action: $ACTION (install, uninstall, reinstall or uninstall-mature)" >&2; exit 1 ;;
esac

case "$(uname -s)-$(uname -m)" in
  Darwin-*) WEIDU="$REPO_DIR/tools/weidu/weidu" ;;
  *) WEIDU=$(command -v weidu || true) ;;
esac
if [ -z "$WEIDU" ] || [ ! -x "$WEIDU" ]; then
  echo "WeiDU not found. Put the WeiDU binary in tools/weidu/ or on PATH." >&2
  exit 1
fi

cd "$GAME_DIR"
EET=0
if [ -f EET/EET.tp2 ]; then
  EET=1
  COMPONENT=3   # EET: BG1, SoD, SoA and ToB in one component
else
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
fi
WEIDU_ARGS="--language 0 --use-lang en_US --no-exit-pause --noautoupdate --skip-at-view --log setup-IS_Isolde.debug"

isolde_logged() { grep -qi '^~IS_ISOLDE/IS_ISOLDE.TP2~' WeiDU.log 2>/dev/null; }
isolde_component_logged() { grep -qi "^~IS_ISOLDE/IS_ISOLDE.TP2~ #[0-9]* #$1 " WeiDU.log 2>/dev/null; }
eet_end_logged() { grep -qi '^~EET_END/EET_END.TP2~' WeiDU.log 2>/dev/null; }

DO_UNINSTALL=0
DO_INSTALL=0
if [ "$ACTION" != install ] && [ -f setup-IS_Isolde ] && isolde_logged; then
  DO_UNINSTALL=1
fi
if [ "$ACTION" = uninstall-mature ] && ! isolde_component_logged 4; then
  DO_UNINSTALL=0
fi
if [ "$ACTION" != uninstall ] && [ "$ACTION" != uninstall-mature ]; then
  DO_INSTALL=1
fi
# Component 4 (mature scenes) goes in only on request, and always comes out
# with the others, ahead of them.
INSTALL_EXTRA=""
# Asked only when IS_MATURE is unset, something is installed on BG2:EE or EET,
# and the script runs in a terminal. Y or N is required; end of input counts as N.
if [ -z "${IS_MATURE:-}" ] && [ "$DO_INSTALL" = 1 ] && [ "$COMPONENT" != 0 ] \
   && [ -t 0 ] && [ -t 1 ]; then
  while [ -z "${IS_MATURE:-}" ]; do
    printf 'Install the mature romance scenes (18+, component 4)? [Y/N] '
    if ! read -r is_mature_answer; then
      IS_MATURE=0
      echo
      break
    fi
    case "$is_mature_answer" in
      [yY]) IS_MATURE=1 ;;
      [nN]) IS_MATURE=0 ;;
      *) echo "Please answer Y or N." ;;
    esac
  done
fi
if [ "${IS_MATURE:-}" = 1 ]; then
  if [ "$COMPONENT" = 0 ]; then
    echo "IS_MATURE=1 needs BG2:EE or EET: the scenes are in Shadows of Amn and Throne of Bhaal." >&2
    exit 1
  fi
  if [ ! -f "$REPO_DIR/IS_Isolde/tra/english/bg2_romance_mature.tra" ]; then
    echo "IS_MATURE=1 needs the local IS_Isolde/tra/english/bg2_romance_mature.tra (not in the repository)." >&2
    exit 1
  fi
  INSTALL_EXTRA=" 4"
fi

# EET: take EET_end off before any change to the mod, and put it back on exit
# whatever happened, also on Ctrl-C or kill (INT, TERM): dash runs an EXIT trap
# only on a normal exit, not when a signal ends the script. The exit status
# keeps the first failure (130 for INT, 143 for TERM); a missing EET_end at the
# end is a failure of its own. The traps are cleared first, so the restore runs
# once even when its own exit or a second signal would trigger them again.
if [ "$EET" = 1 ] && { [ "$DO_UNINSTALL" = 1 ] || [ "$DO_INSTALL" = 1 ]; }; then
  restore_eet_end() {
    rc=$?
    [ -n "${1:-}" ] && rc=$1
    trap - EXIT
    trap '' INT TERM
    set +e
    if [ "${IS_TEST_SKIP_EET_END:-}" = 1 ]; then
      echo "dev-install: IS_TEST_SKIP_EET_END=1, leaving EET_end uninstalled" >&2
      exit "$rc"
    fi
    if ! eet_end_logged; then
      echo "dev-install: reinstalling EET_end" >&2
      ./setup-EET_end --force-install 0 --language 0 --use-lang en_US --no-exit-pause \
        --noautoupdate --skip-at-view </dev/null >/dev/null 2>&1
    fi
    if ! eet_end_logged; then
      echo "dev-install: EET_end is not in WeiDU.log; reinstall it with ./setup-EET_end" >&2
      [ "$rc" = 0 ] && rc=1
    fi
    exit "$rc"
  }
  trap restore_eet_end EXIT
  trap 'restore_eet_end 130' INT
  trap 'restore_eet_end 143' TERM
  if eet_end_logged; then
    echo "dev-install: uninstalling EET_end" >&2
    ./setup-EET_end --force-uninstall 0 --no-exit-pause --noautoupdate </dev/null >/dev/null 2>&1 || true
    if eet_end_logged; then
      echo "dev-install: could not uninstall EET_end" >&2
      exit 1
    fi
  fi
fi

if [ "$DO_UNINSTALL" = 1 ]; then
  # Uninstall only the components WeiDU.log lists, the last one first (WeiDU
  # fails when asked to remove a component that is not installed).
  INSTALLED=""
  UNINSTALL_SET="$COMPONENT 4"
  [ "$ACTION" = uninstall-mature ] && UNINSTALL_SET=4
  for c in $UNINSTALL_SET; do
    if isolde_component_logged "$c"; then
      INSTALLED="$c $INSTALLED"
    fi
  done
  ./setup-IS_Isolde $WEIDU_ARGS --force-uninstall-list $INSTALLED </dev/null
  if { [ "$ACTION" = uninstall-mature ] && isolde_component_logged 4; } ||
     { [ "$ACTION" != uninstall-mature ] && isolde_logged; }; then
    echo "dev-install: uninstall failed; WeiDU.log still lists IS_Isolde (see setup-IS_Isolde.debug)" >&2
    exit 1
  fi
fi

if [ "$DO_INSTALL" = 1 ]; then
  rm -rf IS_Isolde
  cp -R "$REPO_DIR/IS_Isolde" IS_Isolde
  cp "$WEIDU" setup-IS_Isolde
  INSTALL_COMPONENT=${IS_TEST_BAD_COMPONENT:-$COMPONENT$INSTALL_EXTRA}
  ./setup-IS_Isolde $WEIDU_ARGS --force-install-list $INSTALL_COMPONENT </dev/null
  for c in $INSTALL_COMPONENT; do
    if ! isolde_component_logged "$c"; then
      echo "dev-install: component $c of IS_Isolde is not in WeiDU.log (see setup-IS_Isolde.debug)" >&2
      exit 1
    fi
  done
fi
