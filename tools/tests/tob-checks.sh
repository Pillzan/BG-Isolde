#!/bin/sh
# Structural checks of the installed BG2:EE Throne of Bhaal component
# (component 2), run by check-install.sh while the mod is installed:
#
#   tools/tests/check-install.sh GAME_DIR tools/tests/tob-files.txt tools/tests/tob-checks.sh
#
# Decompiles the mod's ToB scripts and dialogues and the patched vanilla files
# from GAME_DIR/override into a temporary folder (the game folder is only
# read) and asserts that the pieces the in-game checklist relies on are there.
# Exit 0 = pass; otherwise prints "check: <reason>" lines and exits 1. Later
# tasks add assertions as they add files.
set -u

REPO_DIR=$(cd "$(dirname "$0")/../.." && pwd)
GAME_DIR=${1:-}
[ -f "$GAME_DIR/chitin.key" ] || { echo "Usage: $0 GAME_DIR" >&2; exit 2; }
WEIDU="$REPO_DIR/tools/weidu/weidu"
OVR="$GAME_DIR/override"

# WeiDU reads lang/ relative to the working folder, so decompile in a temporary
# folder that links to the game's key, data and lang (never written to).
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
for x in chitin.key data lang; do ln -s "$GAME_DIR/$x" "$WORK/$x"; done
mkdir "$WORK/out"

FAILED=0
has() { # FILE FIXED-STRING DESCRIPTION
  /usr/bin/grep -qF "$2" "$1" || { echo "check: $3"; FAILED=1; }
}
hasnot() { # FILE FIXED-STRING DESCRIPTION
  ! /usr/bin/grep -qF "$2" "$1" || { echo "check: $3"; FAILED=1; }
}

# --- Registration ----------------------------------------------------------
# PDIALOG.2DA: her row carries the SoA and the ToB columns (POST, JOIN, DREAM,
# 25POST, 25JOIN, 25DREAM, 25OVERRIDE), INTERDIA.2DA the SoA and ToB banters.
for f in PDIALOG.2DA INTERDIA.2DA; do
  [ -f "$OVR/$f" ] || { echo "check: override/$f missing"; exit 1; }
done
[ "$(/usr/bin/grep -c '^IS#I2[[:space:]]' "$OVR/PDIALOG.2DA")" = 1 ] ||
  { echo "check: PDIALOG.2DA does not have exactly one IS#I2 row"; FAILED=1; }
ROW=$(/usr/bin/grep '^IS#I2[[:space:]]' "$OVR/PDIALOG.2DA" | tr -d '\r' | awk '{$1=$1; print}')
[ "$ROW" = "IS#I2 IS#I2P IS#I2J IS#I2D IS#I25P IS#I25J IS#I2D IS#I225" ] ||
  { echo "check: PDIALOG.2DA IS#I2 row is \"$ROW\""; FAILED=1; }
ROW=$(/usr/bin/grep '^IS#I2[[:space:]]' "$OVR/INTERDIA.2DA" | tr -d '\r' | awk '{$1=$1; print}')
[ "$ROW" = "IS#I2 IS#I2B IS#I25B" ] ||
  { echo "check: INTERDIA.2DA IS#I2 row is \"$ROW\""; FAILED=1; }

# --- Summoned creature ------------------------------------------------------
# IS#I2.CRE raised to ToB (lib/tob.tpa): 2500000 XP like the vanilla ToB
# joiners (KELDOR14, JAHEI14), Fighter 13 / Cleric 13, THAC0 8, saves
# 5/7/6/5/8, 77 HP; same script name, ToB override script and post dialogue.
python3 -I "$REPO_DIR/tools/tests/cre.py" "$OVR/IS#I2T.CRE" xp=2500000 class=8 level=13 thac0=8 \
  saves=5/7/6/5/8 hp_max=77 script_name=IS#I2 dialog=IS#I25P override_script=IS#I225 \
  default_script= || { echo "check: IS#I2T.CRE fields wrong"; FAILED=1; }
[ "$(od -An -tu1 -j $((0x235)) -N1 "$OVR/IS#I2T.CRE" | tr -d ' ')" = 13 ] ||
  { echo "check: IS#I2T.CRE Cleric level is not 13"; FAILED=1; }

# --- Final Mercy +5 ----------------------------------------------------------
# Enchantment 5, melee THAC0 and damage bonus 5, the once-a-day ability kept,
# usable only by IS#I2 (opcode 319, parameter 2 = 11 for the script name).
python3 -I - "$OVR/IS#MERC5.ITM" <<'PY' || FAILED=1
import struct, sys
d = open(sys.argv[1], "rb").read()
bad = []
if struct.unpack_from("<i", d, 0x60)[0] != 5:
    bad.append("enchantment is not 5")
hoff, = struct.unpack_from("<I", d, 0x64)
hcnt, = struct.unpack_from("<H", d, 0x68)
fxoff, = struct.unpack_from("<I", d, 0x6a)
total, = struct.unpack_from("<H", d, 0x70)
types = []
for h in range(hcnt):
    o = hoff + h * 0x38
    types.append(d[o])
    total += struct.unpack_from("<H", d, o + 0x1e)[0]
    if d[o] == 1:
        if struct.unpack_from("<h", d, o + 0x14)[0] != 5:
            bad.append("melee THAC0 bonus is not 5")
        if struct.unpack_from("<h", d, o + 0x1a)[0] != 5:
            bad.append("melee damage bonus is not 5")
if 1 not in types:
    bad.append("no melee header")
if 3 not in types:
    bad.append("no once-a-day (magical) header")
fx = []
for i in range(total):
    o = fxoff + i * 0x30
    fx.append((struct.unpack_from("<H", d, o)[0], struct.unpack_from("<i", d, o + 8)[0],
               d[o + 0x14:o + 0x1c].split(b"\0", 1)[0].decode("ascii")))
if (319, 11, "IS#I2") not in fx:
    bad.append("no opcode 319 effect naming exactly IS#I2")
for b in bad:
    print("check: IS#MERC5.ITM " + b)
sys.exit(1 if bad else 0)
PY

# --- Scripts and dialogues ---------------------------------------------------
for f in IS#I25P.DLG IS#I25J.DLG FATESP.DLG IS#I225.BCS AR4500.BCS IS#I2.BCS; do
  cp "$OVR/$f" "$WORK/out/" || { echo "check: override/$f missing"; exit 1; }
  (cd "$WORK" && "$WEIDU" --use-lang en_US --out out --no-exit-pause "out/$f" >/dev/null 2>&1 </dev/null)
done
for f in IS#I25P.d FATESP.d IS#I225.baf AR4500.baf IS#I2.baf; do
  [ -s "$WORK/out/$f" ] || { echo "check: could not decompile $f"; exit 1; }
done
# An empty dialogue decompiles to a bare BEGIN; check the file exists.
[ -f "$WORK/out/IS#I25J.d" ] || { echo "check: could not decompile IS#I25J.d"; exit 1; }

# Fate Spirit: one reply that asks for her, offered only while she is alive,
# not here, not in the party and never asked for.
python3 -I - "$WORK/out/FATESP.d" <<'PY' || FAILED=1
import re, sys
text = re.sub(r'/\*.*?\*/', '', open(sys.argv[1]).read(), flags=re.S)  # string comments hold ~
replies = re.findall(r'IF ~([^~]*)~ THEN REPLY [^~]*DO ~([^~]*)~', text)
mine = [t for t, a in replies if 'SetGlobal("IS#I2Summoned","GLOBAL",1)' in a]
bad = []
if len(mine) != 1:
    bad.append("FATESP has %d replies that set IS#I2Summoned 1, expected 1" % len(mine))
else:
    for g in ('!Dead("IS#I2")', '!InMyArea("IS#I2")', '!InParty("IS#I2")',
              'Global("IS#I2Summoned","GLOBAL",0)'):
        if g not in mine[0]:
            bad.append("FATESP reply is not guarded by " + g)
for b in bad:
    print("check: " + b)
sys.exit(1 if bad else 0)
PY

# Pocket plane: IS#I2T is created once, at the vanilla summoning point.
has "$WORK/out/AR4500.baf" 'Global("IS#I2Summoned","GLOBAL",1)' "AR4500 does not wait for IS#I2Summoned 1"
has "$WORK/out/AR4500.baf" 'Global("IS#I2SpawnPlane","GLOBAL",0)' "AR4500 has no IS#I2SpawnPlane guard"
has "$WORK/out/AR4500.baf" 'CreateCreature("IS#I2T",[1999.1218]' "AR4500 does not create IS#I2T at [1999.1218]"
has "$WORK/out/AR4500.baf" 'SetGlobal("IS#I2SpawnPlane","GLOBAL",1)' "AR4500 never sets IS#I2SpawnPlane"

# SoA script: a carried-over Isolde switches to the ToB script in Chapter 8+.
has "$WORK/out/IS#I2.baf" 'ChangeAIScript("IS#I225",OVERRIDE)' "IS#I2.BCS does not switch to IS#I225"
has "$WORK/out/IS#I2.baf" 'GlobalGT("Chapter","GLOBAL",7)' "IS#I2.BCS switch is not gated on Chapter > 7"

# ToB script safety blocks: in a ToB party IS#I2Summoned becomes 2, and a
# summoned copy still holding Final Mercy +1 after the quest is resolved
# swaps it for Final Mercy +3.
has "$WORK/out/IS#I225.baf" 'SetGlobal("IS#I2Summoned","GLOBAL",2)' "IS#I225 never sets IS#I2Summoned 2"
has "$WORK/out/IS#I225.baf" 'HasItem("IS#MERC2",Myself)' "IS#I225 does not look for IS#MERC2"
has "$WORK/out/IS#I225.baf" 'GiveItemCreate("IS#MERC3",Myself' "IS#I225 does not give IS#MERC3"
for q in 10 12 13; do
  has "$WORK/out/IS#I225.baf" "Global(\"IS#I2Quest\",\"GLOBAL\",$q)" "IS#I225 swap does not cover IS#I2Quest $q"
done
hasnot "$WORK/out/IS#I225.baf" 'Global("IS#I2Quest","GLOBAL",11)' "IS#I225 treats IS#I2Quest 11 (rite pending) as resolved"

# Post dialogue: exactly one opening state for a known Isolde (IS#I2Met 1) and
# one for a stranger (IS#I2Met 0); both lead to JoinParty(). Dismissal offers
# the pocket plane and touches nothing but IS#I2KickedOut.
python3 -I - "$WORK/out/IS#I25P.d" <<'PY' || FAILED=1
import re, sys
text = re.sub(r'/\*.*?\*/', '', open(sys.argv[1]).read(), flags=re.S)  # string comments hold ~
states = {}
for m in re.finditer(r'IF ~([^~]*)~ THEN BEGIN (\d+)(.*?)\nEND', text, re.S):
    states[int(m.group(2))] = (m.group(1), m.group(3))
def reaches_join(n, seen=None):
    seen = set() if seen is None else seen
    if n in seen or n not in states:
        return False
    seen.add(n)
    body = states[n][1]
    if "JoinParty()" in body:
        return True
    return any(reaches_join(int(g), seen) for g in re.findall(r'GOTO (\d+)', body))
known = [n for n, (t, _) in states.items() if 'Global("IS#I2Met","GLOBAL",1)' in t]
stranger = [n for n, (t, _) in states.items() if 'Global("IS#I2Met","GLOBAL",0)' in t]
bad = []
if len(known) != 1:
    bad.append("IS#I25P has %d known (IS#I2Met 1) states, expected 1" % len(known))
if len(stranger) != 1:
    bad.append("IS#I25P has %d stranger (IS#I2Met 0) states, expected 1" % len(stranger))
for n in known + stranger:
    if not reaches_join(n):
        bad.append("IS#I25P state %d cannot reach JoinParty()" % n)
for g in ('SetGlobal("IS#I2Summoned","GLOBAL",2)', 'SetGlobal("IS#I2Met","GLOBAL",1)',
          'MoveBetweenAreas("AR4500"', 'SetGlobal("IS#I2KickedOut","GLOBAL",1)'):
    if g not in text:
        bad.append("IS#I25P has no " + g)
for g in ('SetGlobal("IS#I2Rom', 'SetGlobal("IS#I2Quest', "IS#Faith", "DPLAYER2"):
    if g in text:
        bad.append("IS#I25P must not contain " + g)
for b in bad:
    print("check: " + b)
sys.exit(1 if bad else 0)
PY

exit $FAILED
