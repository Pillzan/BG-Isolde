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
for f in IS#I2.DLG IS#I2P.DLG IS#I2J.DLG IS#I2.BCS AR0800.BCS; do
  cp "$GAME_DIR/override/$f" "$WORK/out/" || { echo "check: override/$f missing"; exit 1; }
  (cd "$WORK" && "$WEIDU" --use-lang en_US --out out --no-exit-pause "out/$f" >/dev/null 2>&1 </dev/null)
done
for f in IS#I2.d IS#I2P.d IS#I2J.d IS#I2.baf AR0800.baf; do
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

# Talk engine (IS#I2.BCS) and friendship talks (IS#I2J). Every block that
# raises a track's counter must also require every other track to have no talk
# ready (odd counter, or 1 for IS#I2Recon / IS#I2RomOther). The highest ready IS#I2Rom value the scheduler covers is read from lib/bg2.tpa.
ROM_LAST=$(sed -n 's/^OUTER_SET is_i2_rom_last_ready = \([0-9]*\).*/\1/p' "$REPO_DIR/IS_Isolde/lib/bg2.tpa")
python3 -I - "$WORK/out/IS#I2.baf" "$WORK/out/IS#I2J.d" "${ROM_LAST:-0}" <<'PY' || FAILED=1
import re, sys
baf, dlg, rom_last = open(sys.argv[1]).read(), open(sys.argv[2]).read(), int(sys.argv[3])
bad = []
def fail(msg): bad.append(msg)

# "No talk of track T is ready": the trigger list every other track's raise
# blocks must carry. IS#I2Recon and IS#I2RomOther are ready at 1.
ready = {
    "IS#I2Friend": list(range(1, 20, 2)),
    "IS#I2Rom": list(range(1, rom_last + 1, 2)),
    "IS#I2After": [1, 3, 5],
    "IS#I2Recon": [1],
    "IS#I2RomOther": [1],
}
if rom_last < 39:
    fail("is_i2_rom_last_ready in lib/bg2.tpa is missing or below 39 (20 romance talks)")

# Script blocks: IF <triggers> THEN <responses> END.
blocks = re.findall(r'^IF\n(.*?)^THEN\n(.*?)^END', baf, re.S | re.M)
raisers = 0
for trig, act in blocks:
    raised = set()
    for t in ready:
        if re.search(r'IncrementGlobal\("%s","GLOBAL",1\)' % t, act):
            raised.add(t)
        for v in re.findall(r'SetGlobal\("%s","GLOBAL",(\d+)\)' % t, act):
            if int(v) in ready[t]:
                raised.add(t)
    if not raised:
        continue
    raisers += 1
    name = "/".join(sorted(raised))
    if "RealGlobalTimerExpired(\"IS#I2TalkTimer\",\"GLOBAL\")" not in trig and raised & {"IS#I2Friend", "IS#I2Rom", "IS#I2After"}:
        fail("a block raising %s does not wait for IS#I2TalkTimer" % name)
    if "InParty(Myself)" not in trig:
        fail("a block raising %s does not require InParty(Myself)" % name)
    for t, vals in ready.items():
        if t in raised:
            continue
        missing = [v for v in vals if '!Global("%s","GLOBAL",%d)' % (t, v) not in trig]
        if missing:
            fail("a block raising %s does not require %s not ready (missing %s)" % (name, t, missing[:4]))
if raisers < 2:
    fail("IS#I2.BCS has fewer than two counter-raising blocks (friendship talks 1-5 and 6-10)")

# Friendship raise blocks: talks 1-5 any time, 6-10 only with IS#I2Quest >= 3.
fr = [(t, a) for t, a in blocks if re.search(r'IncrementGlobal\("IS#I2Friend","GLOBAL",1\)', a)]
waits = lambda t: {int(v) for v in re.findall(r'Global\("IS#I2Friend","GLOBAL",(\d+)\)', t) if '!Global("IS#I2Friend","GLOBAL",%s)' % v not in t}
early = [t for t, a in fr if waits(t) == {0, 2, 4, 6, 8}]
late = [t for t, a in fr if waits(t) == {10, 12, 14, 16, 18}]
if len(early) != 1 or 'IS#I2Quest' in early[0]:
    fail("no single friendship block raising IS#I2Friend 0,2,4,6,8 without a quest gate")
if len(late) != 1 or 'GlobalGT("IS#I2Quest","GLOBAL",2)' not in late[0]:
    fail("no single friendship block raising IS#I2Friend 10,...,18 gated on GlobalGT(IS#I2Quest,2)")

# A ready friendship talk starts only when it is safe.
# (the decompiler writes StartDialogueNoSet as StartDialogNoSet)
start = [t for t, a in blocks if re.search(r'StartDialog(ue)?NoSet\(Player1\)', a) and 'IS#I2Friend' in t]
need = ['InParty(Myself)', 'IsValidForPartyDialogue(Myself)', 'IsValidForPartyDialogue(Player1)', 'CombatCounter(0)', '!See([ENEMY])']
need += ['Global("IS#I2Friend","GLOBAL",%d)' % v for v in ready["IS#I2Friend"]]
if not any(all(n in t for n in need) for t in start):
    fail("no block starts a ready friendship talk (IS#I2Friend odd) under the party-dialogue conditions")
if not re.search(r'Global\("IS#I2TalkTimerStarted","GLOBAL",0\).*?THEN.*?RealSetGlobalTimer\("IS#I2TalkTimer","GLOBAL",[^)]+\)', baf, re.S):
    fail("IS#I2.BCS never starts the first IS#I2TalkTimer")

# Dialogue states: IF ~trigger~ THEN BEGIN n ... END.
states = re.findall(r'^IF ~(.*?)~ THEN BEGIN (\d+).*?\n(.*?)^END', dlg, re.S | re.M)
for i, v in enumerate(ready["IS#I2Friend"], 1):
    entry = [(t, body) for t, n, body in states if re.search(r'(?<!!)Global\("IS#I2Friend","GLOBAL",%d\)' % v, t)]
    if not entry:
        fail("IS#I2J has no entry state for friendship talk %d (IS#I2Friend %d)" % (i, v))
        continue
    for t, body in entry:
        trans = re.findall(r'^  IF ~.*?(?=^  IF ~|\Z)', body, re.S | re.M)
        if not trans:
            fail("friendship talk %d entry state has no transitions" % i)
        for tr in trans:
            if 'IncrementGlobal("IS#I2Friend","GLOBAL",1)' not in tr or 'RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",' not in tr:
                fail("a reply of friendship talk %d does not raise IS#I2Friend and restart IS#I2TalkTimer" % i)
        if i <= 5:
            for w in ("IS#WishRest", "IS#WishLife"):
                if len([tr for tr in trans if 'IncrementGlobal("%s","GLOBAL",1)' % w in tr]) != 1:
                    fail("friendship talk %d needs exactly one reply raising %s" % (i, w))
    if i == 1:
        rom = [tr for t, body in entry for tr in re.findall(r'^  IF ~.*?(?=^  IF ~|\Z)', body, re.S | re.M)
               if 'SetGlobal("IS#I2RomActive","GLOBAL",1)' in tr]
        if len(rom) != 1 or not re.match(r'\s*IF ~\s*Global\("IS#I2RomActive","GLOBAL",0\)\s*~', rom[0]):
            fail("talk 1 needs one romance-start reply, offered only while IS#I2RomActive is 0")
        elif re.search(r'Gender|Race\(|Sex', rom[0]):
            fail("the romance-start reply is gated on gender or race")
# Talks 6-10 react to the quest (IS#I2Quest 10/11/12/13), to IS#Faith and to
# a frozen romance (IS#I2RomFreeze 1).
for g in ('Global("IS#I2Quest","GLOBAL",10)', 'Global("IS#I2Quest","GLOBAL",11)', 'Global("IS#I2Quest","GLOBAL",12)',
          'GlobalGT("IS#I2Quest","GLOBAL",12)', 'Global("IS#Faith","GLOBAL",2)', 'GlobalGT("IS#Faith","GLOBAL",2)',
          'Global("IS#I2RomFreeze","GLOBAL",1)'):
    if g not in dlg:
        fail("IS#I2J never branches on %s" % g)

for b in bad:
    print("check: " + b)
sys.exit(1 if bad else 0)
PY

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
