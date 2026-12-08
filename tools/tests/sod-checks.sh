#!/bin/sh
# Structural checks of a BG:EE game with Siege of Dragonspear and IS_Isolde
# component 0, run by regress.sh while the mod is installed:
#
#   tools/tests/regress.sh SRC_GAME REPO "0" OUT tools/tests/sod-checks.sh
#
# Runs bg1-checks.sh first, then asserts the SoD rejoin (lib/sod.tpa): her rows
# in the SoD post-dialogue and banter tables that CAMPAIGN.2DA names (BDDIALOG,
# BDBANTER), the rejoin blocks in the scripts of BD0101, BD7100 and BD3000
# (read from their ARE headers), and IS#ISOLP's reunion, camp, closed-area and
# chapter 13 states, and the follow-up to the BG1 flirt (sod-gate.sh).
# Decompiles into a temporary folder; the game folder is only read. With
# IS_CHECK_KEEP=DIR the decompiled files are copied to DIR. Exit 0 = pass;
# otherwise prints "check: <reason>" lines and exits 1.
set -u

REPO_DIR=$(cd "$(dirname "$0")/../.." && pwd)
GAME_DIR=${1:-}
[ -f "$GAME_DIR/chitin.key" ] || { echo "Usage: $0 GAME_DIR" >&2; exit 2; }
WEIDU="$REPO_DIR/tools/weidu/weidu"
OV="$GAME_DIR/override"
FAILED=0
fail() { echo "check: $1"; FAILED=1; }
. "$REPO_DIR/tools/tests/sod-gate.sh"
. "$REPO_DIR/tools/tests/arc-gate.sh"

"$REPO_DIR/tools/tests/bg1-checks.sh" "$GAME_DIR" || FAILED=1

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
for x in chitin.key data lang; do ln -s "$GAME_DIR/$x" "$WORK/$x"; done
# The merged SoD BIFs live in sod-dlc/.
[ -e "$GAME_DIR/sod-dlc" ] && ln -s "$GAME_DIR/sod-dlc" "$WORK/sod-dlc"
mkdir "$WORK/out" "$WORK/are"
(cd "$WORK" && "$WEIDU" --game . --noautoupdate --list-files 2>/dev/null) | grep -qi '^BD0103\.ARE' ||
  { echo "check: $GAME_DIR has no Siege of Dragonspear (BD0103.ARE)"; exit 1; }

# --- NPC tables: the SOD row of CAMPAIGN.2DA names them (PDIALOG, INTERDIA) ---
CAMP="$OV/CAMPAIGN.2DA"
if [ ! -f "$CAMP" ]; then
  (cd "$WORK" && "$WEIDU" --game . --noautoupdate --out are --biff-get CAMPAIGN.2DA >/dev/null 2>&1)
  CAMP="$WORK/are/CAMPAIGN.2DA"
fi
python3 -I - "$OV" "$CAMP" <<'PY' || FAILED=1
import sys, os
ov, camp = sys.argv[1:3]
bad = 0
try:
    lines = open(camp, encoding="latin-1").read().splitlines()
    hdr = [h.upper() for h in lines[2].split()]
    sod = [l.split() for l in lines[3:] if l.split() and l.split()[0].upper() == "SOD"][0]
    tables = {"PDIALOG": sod[hdr.index("PDIALOG") + 1].upper(), "INTERDIA": sod[hdr.index("INTERDIA") + 1].upper()}
except Exception as e:
    print(f"check: cannot read the SOD row of CAMPAIGN.2DA: {e}"); sys.exit(1)
print(f"sod-checks: SoD tables {tables['PDIALOG']} and {tables['INTERDIA']} (CAMPAIGN.2DA)")
for t, key, cols in ((tables["PDIALOG"], "IS#ISOL", ["IS#ISOLP", "IS#ISOLJ", "IS#ISOLD"]),
                     (tables["INTERDIA"], "IS#ISOL", ["IS#ISOLB"])):
    p = os.path.join(ov, t + ".2DA")
    if not os.path.exists(p):
        print(f"check: override/{t}.2DA missing"); bad = 1; continue
    rows = [l.split() for l in open(p, encoding="latin-1").read().splitlines()[3:]]
    mine = [r for r in rows if r and r[0].upper() == key]
    if len(mine) != 1 or [c.upper() for c in mine[0][1:len(cols) + 1]] != cols:
        print(f"check: {t}.2DA rows for {key}: {mine}, want one '{key} {' '.join(cols)}'"); bad = 1
sys.exit(bad)
PY

# --- Decompile the three SoD area scripts and IS#ISOLP -----------------------------
area_script() { # AREA -> upper-case name of the script in the ARE header (0x94)
  A="$OV/$1.ARE"
  if [ ! -f "$A" ]; then
    (cd "$WORK" && "$WEIDU" --game . --noautoupdate --out are --biff-get "$1.ARE" >/dev/null 2>&1)
    A="$WORK/are/$1.ARE"
  fi
  python3 -I -c '
import sys; d = open(sys.argv[1], "rb").read()
print(d[0x94:0x9c].split(b"\0", 1)[0].decode("latin-1").upper())' "$A" 2>/dev/null
}
S0101=$(area_script BD0101); S7100=$(area_script BD7100); S3000=$(area_script BD3000)
[ -n "$S0101" ] && [ -n "$S7100" ] && [ -n "$S3000" ] || fail "could not read the area scripts of BD0101 / BD7100 / BD3000"
for f in IS#ISOL.BCS IS#ISOLP.DLG IS#ISOLJ.DLG IS#ISOLB.DLG "$S0101.BCS" "$S7100.BCS" "$S3000.BCS" \
         BDLIIA.DLG BDBENCE.DLG BDCAELAR.DLG BDHEPHER.DLG BDDORNB.DLG BDNEERAB.DLG \
         BDRASAAJ.DLG BDBAELOJ.DLG BDMINSCJ.DLG BDDORNJ.DLG BDNEERAJ.DLG \
         BDCORWIB.DLG BDGLINTB.DLG BDCORWIJ.DLG BDGLINTJ.DLG BDVOGHIJ.DLG BDMKHIIJ.DLG BDJAHEIJ.DLG; do
  [ -f "$OV/$f" ] && cp "$OV/$f" "$WORK/out/$f" || fail "override/$f missing"
done
# Elara's banter file (ED_Elara, if installed): the SoD banters with her.
ELARA=0
# Her SoD join file ED#ELARJ holds Elara's lines in four interjections.
if [ -f "$OV/ED#ELARB.DLG" ]; then
  cp "$OV/ED#ELARB.DLG" "$WORK/out/ED#ELARB.DLG"; ELARA=1
  [ -f "$OV/ED#ELARJ.DLG" ] && cp "$OV/ED#ELARJ.DLG" "$WORK/out/ED#ELARJ.DLG" || fail "override/ED#ELARJ.DLG missing"
fi
for f in "$WORK"/out/*; do
  (cd "$WORK" && "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom --out out "out/$(basename "$f")" >>"$WORK/decompile.log" 2>&1)
done
O="$WORK/out"
[ -n "${IS_CHECK_KEEP:-}" ] && mkdir -p "$IS_CHECK_KEEP" && cp "$O"/*.baf "$O"/*.d "$IS_CHECK_KEEP"/ 2>/dev/null

sod_move_block "$O/$S0101.baf" BD0101 'Global("IS#SoDMoved","GLOBAL",0)' 1
sod_move_block "$O/$S7100.baf" BD7100 'GlobalLT("IS#SoDMoved","GLOBAL",3)' 3
sod_move_block "$O/$S3000.baf" BD3000 'GlobalLT("IS#SoDMoved","GLOBAL",4)' 4
# IS#Arc floor 10: once SoD has started, in each of the three area scripts.
arc_floor "$O/$S0101.baf" 10 'BeenInParty("IS#ISOL")' || FAILED=1
arc_floor "$O/$S7100.baf" 10 'BeenInParty("IS#ISOL")' || FAILED=1
arc_floor "$O/$S3000.baf" 10 'BeenInParty("IS#ISOL")' || FAILED=1
sod_dialogue "$O/IS#ISOLP.d"
sod_flirt "$O/IS#ISOLP.d" "$O/IS#ISOLJ.d" "$O/IS#ISOL.baf"
sod_interjections "$O" IS#ISOLJ "$([ "$ELARA" = 1 ] && echo ED#ELARJ)"
sod_banters "$O" "$ELARA" bd
sod_dangling "$O"
# Life arc stage 2: two player banters at IS#Arc 10-11 in IS#ISOLB (SoD
# chapters, spaced by the real-time timer and chapter 10+ for the second), and
# one with Jaheira, who has none of her own in SoD yet.
arc_player_states "$O/IS#ISOLB.d" 10 2 'IsValidForPartyDialogue("IS#ISOL")' 'See("IS#ISOL")' '!StateCheck("IS#ISOL",STATE_SLEEPING)' 'CombatCounter(0)' '!See([ENEMY])' 'GlobalGT("CHAPTER","GLOBAL",7)' 'GlobalLT("CHAPTER","GLOBAL",13)' 'RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")' || FAILED=1
(AS_BASE=10; export AS_BASE; arc_spacing "$O/IS#ISOLB.d" 9) || FAILED=1
arc_open_free "$O/IS#ISOLB.d" || FAILED=1
(ACB_SOD=1; ACB_HOST=1; ACB_QUIET=1; export ACB_SOD ACB_HOST ACB_QUIET; arc_companion_banters 9 "$O/IS#ISOLB.d" Jaheira 1) || FAILED=1
arc_unique_globals "$O" || FAILED=1
sod_arc_jaheira "$O" BDJAHEIJ

[ "$FAILED" = 0 ] && echo "sod-checks: all checks passed"
exit $FAILED
