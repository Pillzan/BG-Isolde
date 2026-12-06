#!/bin/sh
# Structural checks of the installed BG2:EE component, run by check-install.sh
# while the mod is installed:
#
#   tools/tests/check-install.sh GAME_DIR tools/tests/bg2-files.txt tools/tests/bg2-checks.sh
#
# Decompiles the mod's scripts and dialogues from GAME_DIR/override into a
# temporary folder (the game folder is only read) and asserts that the pieces
# the in-game checklist relies on are there. Exit 0 = pass; otherwise prints
# "check: <reason>" lines and exits 1. Later tasks add assertions as they add
# files.
set -u

REPO_DIR=$(cd "$(dirname "$0")/../.." && pwd)
GAME_DIR=${1:-}
[ -f "$GAME_DIR/chitin.key" ] || { echo "Usage: $0 GAME_DIR" >&2; exit 2; }
WEIDU="$REPO_DIR/tools/weidu/weidu"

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

# ITM has no text decompiler: list the opcode and resource of every effect of
# the item (header and equipping effects) as "opcode param2 resource" lines.
item_effects() { # FILE
  python3 -I - "$1" <<'PY'
import struct, sys
d = open(sys.argv[1], "rb").read()
off, = struct.unpack_from("<I", d, 0x6a)
hdr_off, hdr_cnt = struct.unpack_from("<IH", d, 0x64)[0], struct.unpack_from("<H", d, 0x68)[0]
total = struct.unpack_from("<H", d, 0x70)[0]
for h in range(hdr_cnt):
    total += struct.unpack_from("<H", d, hdr_off + h * 0x38 + 0x1e)[0]
for i in range(total):
    o = off + i * 0x30
    op, = struct.unpack_from("<H", d, o)
    p2, = struct.unpack_from("<i", d, o + 8)
    res = d[o + 0x14:o + 0x1c].split(b"\0", 1)[0].decode("ascii")
    print(op, p2, res)
PY
}

# Final Mercy +1 (SoA): usable only by IS#I2 (opcode 319, parameter 2 = 11 for
# the script name).
cp "$GAME_DIR/override/IS#MERC2.ITM" "$WORK/out/" || { echo "check: override/IS#MERC2.ITM missing"; exit 1; }
item_effects "$WORK/out/IS#MERC2.ITM" > "$WORK/merc2.fx"
/usr/bin/grep -qx "319 11 IS#I2" "$WORK/merc2.fx" || { echo "check: IS#MERC2.ITM has no opcode 319 effect naming exactly IS#I2"; FAILED=1; }

# Creature: Fighter 8 / Cleric 8 at 300000 XP, THAC0 13, saves 7/11/10/12/12 (see
# lib/bg2.tpa), no default script (never DPLAYER2).
python3 -I "$REPO_DIR/tools/tests/cre.py" "$GAME_DIR/override/IS#I2.CRE" xp=300000 class=8 alignment=0x21 \
  level=8 thac0=13 saves=7/11/10/12/12 hp_max=60 script_name=IS#I2 dialog=IS#I2 override_script=IS#I2 \
  default_script= || { echo "check: IS#I2.CRE fields wrong"; FAILED=1; }
# Second class level (Cleric) at 0x235, which cre.py does not read.
[ "$(od -An -tu1 -j $((0x235)) -N1 "$GAME_DIR/override/IS#I2.CRE" | tr -d ' ')" = 8 ] || { echo "check: IS#I2.CRE Cleric level is not 8"; FAILED=1; }

# Dialogues and scripts: decompile the mod's files and the patched area script
# from the game's override folder (WeiDU writes .d and .baf next to them).
for f in IS#I2.DLG IS#I2P.DLG IS#I2J.DLG AR0800.BCS; do
  cp "$GAME_DIR/override/$f" "$WORK/out/" || { echo "check: override/$f missing"; exit 1; }
  (cd "$WORK" && "$WEIDU" --use-lang en_US --out out --no-exit-pause "out/$f" >/dev/null 2>&1 </dev/null)
done
for f in IS#I2.d IS#I2P.d IS#I2J.d AR0800.baf; do
  [ -s "$WORK/out/$f" ] || { echo "check: could not decompile $f"; exit 1; }
done

# Spawn: once per game, guarded by IS#I2Spawned, at the configured point.
has "$WORK/out/AR0800.baf" 'Global("IS#I2Spawned","GLOBAL",0)' "AR0800 has no IS#I2Spawned guard"
has "$WORK/out/AR0800.baf" 'SetGlobal("IS#I2Spawned","GLOBAL",1)' "AR0800 spawn does not set IS#I2Spawned"
has "$WORK/out/AR0800.baf" 'CreateCreature("IS#I2",[1064.642],W)' "AR0800 does not create IS#I2 at [1064.642] facing W (4)"
hasnot "$WORK/out/AR0800.baf" 'IS#ISOL' "AR0800 mentions the BG:EE Isolde"

# Meeting: the reunion reply sets IS#I2Reunion; both branches end in JoinParty().
has "$WORK/out/IS#I2.d" 'SetGlobal("IS#I2Reunion","GLOBAL",1)' "IS#I2 has no reunion reply"
has "$WORK/out/IS#I2.d" 'SetGlobal("IS#I2Met","GLOBAL",1)' "IS#I2 never sets IS#I2Met"
[ "$(/usr/bin/grep -c 'JoinParty()' "$WORK/out/IS#I2.d")" -ge 2 ] || { echo "check: IS#I2 has fewer than two JoinParty() exits"; FAILED=1; }

# Dismissal: only IS#I2KickedOut changes; going back uses the spawn point.
has "$WORK/out/IS#I2P.d" 'MoveGlobal("AR0800",Myself,[1064.642])' "IS#I2P go-back does not move her to the spawn point"
has "$WORK/out/IS#I2P.d" 'SetGlobal("IS#I2KickedOut","GLOBAL",1)' "IS#I2P never sets IS#I2KickedOut to 1"
hasnot "$WORK/out/IS#I2P.d" 'IS#I2Rom' "IS#I2P touches the romance"
hasnot "$WORK/out/IS#I2P.d" 'IS#I2Quest' "IS#I2P touches the quest"
hasnot "$WORK/out/IS#I2P.d" 'IS#Faith' "IS#I2P touches faith"
hasnot "$WORK/out/IS#I2P.d" 'DPLAYER2' "IS#I2P names DPLAYER2"

# Registration: PDIALOG.2DA and INTERDIA.2DA have exactly one IS#I2 row each.
cp "$GAME_DIR/override/PDIALOG.2DA" "$GAME_DIR/override/INTERDIA.2DA" "$WORK/out/"
[ "$(/usr/bin/grep -cE '^IS#I2[[:space:]]' "$WORK/out/PDIALOG.2DA")" = 1 ] || { echo "check: PDIALOG.2DA needs exactly one IS#I2 row"; FAILED=1; }
[ "$(/usr/bin/grep -cE '^IS#I2[[:space:]]' "$WORK/out/INTERDIA.2DA")" = 1 ] || { echo "check: INTERDIA.2DA needs exactly one IS#I2 row"; FAILED=1; }
/usr/bin/grep -E '^IS#I2[[:space:]]' "$WORK/out/PDIALOG.2DA" | tr -d '\r' | tr -s ' \t' '  ' > "$WORK/pd.row"
[ "$(cat "$WORK/pd.row")" = "IS#I2 IS#I2P IS#I2J IS#I2D" ] || { echo "check: PDIALOG.2DA row is not IS#I2 IS#I2P IS#I2J IS#I2D"; FAILED=1; }
/usr/bin/grep -E '^IS#I2[[:space:]]' "$WORK/out/INTERDIA.2DA" | tr -d '\r' | tr -s ' \t' '  ' > "$WORK/id.row"
[ "$(cat "$WORK/id.row")" = "IS#I2 IS#I2B" ] || { echo "check: INTERDIA.2DA row is not IS#I2 IS#I2B"; FAILED=1; }

[ "$FAILED" = 0 ] && echo "bg2-checks: ok"
exit $FAILED
