#!/bin/sh
# Test of dev-install.sh's EET_end wrap on an EET game:
#
#   tools/tests/eet-tooling-test.sh GAME_DIR
#
# 1. `dev-install.sh install` with IS_TEST_BAD_COMPONENT=99: the mod install
#    step asks for component 99, which does not exist, so it fails after
#    EET_end has been uninstalled. The script must exit non-zero, and EET_end
#    must be back in WeiDU.log (reinstalled by the EXIT trap).
# 2. `dev-install.sh uninstall`: exits 0, WeiDU.log lists no IS_Isolde and
#    still lists EET_end.
# Exit 0 = pass; otherwise prints "FAIL: <reason>" and exits 1.
set -u

REPO_DIR=$(cd "$(dirname "$0")/../.." && pwd)
GAME_DIR=${1:-}
[ -f "$GAME_DIR/EET/EET.tp2" ] || { echo "Usage: $0 EET_GAME_DIR" >&2; exit 2; }
INSTALL="$REPO_DIR/tools/dev-install.sh"
LOG="$GAME_DIR/WeiDU.log"
FAILED=0
fail() { echo "FAIL: $1"; FAILED=1; }
eet_end_logged() { grep -qi '^~EET_END/EET_END.TP2~' "$LOG"; }
isolde_logged() { grep -qi '^~IS_ISOLDE/IS_ISOLDE.TP2~' "$LOG"; }

eet_end_logged || { echo "FAIL: EET_end is not installed at the start"; exit 1; }
! isolde_logged || { echo "FAIL: IS_Isolde is installed at the start; uninstall it first"; exit 1; }

echo "1. install with IS_TEST_BAD_COMPONENT=99"
OUT=$(IS_TEST_BAD_COMPONENT=99 "$INSTALL" "$GAME_DIR" install 2>&1); rc=$?
printf '%s\n' "$OUT" | grep -i -e 'dev-install' -e 'error' | sed 's/^/   /'
echo "   exit status: $rc"
[ "$rc" != 0 ] || fail "dev-install.sh exited 0 although component 99 does not exist"
printf '%s\n' "$OUT" | grep -q 'uninstalling EET_end' || fail "EET_end was not uninstalled before the mod step"
printf '%s\n' "$OUT" | grep -q 'reinstalling EET_end' || fail "the EXIT trap did not reinstall EET_end"
eet_end_logged || fail "EET_end is not in WeiDU.log after the failed install"
! isolde_logged || fail "WeiDU.log lists IS_Isolde after the failed install"
tail -2 "$LOG" | sed 's/^/   /'

echo "2. uninstall"
OUT=$("$INSTALL" "$GAME_DIR" uninstall 2>&1); rc=$?
printf '%s\n' "$OUT" | grep -i -e 'dev-install' -e 'error' | sed 's/^/   /'
echo "   exit status: $rc"
[ "$rc" = 0 ] || fail "dev-install.sh uninstall exited $rc"
! isolde_logged || fail "WeiDU.log lists IS_Isolde after uninstall"
eet_end_logged || fail "EET_end is not in WeiDU.log after uninstall"
tail -2 "$LOG" | sed 's/^/   /'

[ "$FAILED" = 0 ] && echo "PASS: EET_end restored after a failed install; clean log after uninstall"
exit $FAILED
