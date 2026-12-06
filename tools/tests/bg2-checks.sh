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

# Icons of an item's magical (once-a-day) ability headers, one per line.
item_ability_icons() { # FILE
  python3 -I - "$1" <<'PY'
import struct, sys
d = open(sys.argv[1], "rb").read()
off, cnt = struct.unpack_from("<I", d, 0x64)[0], struct.unpack_from("<H", d, 0x68)[0]
for h in range(cnt):
    o = off + h * 0x38
    if d[o] == 3:
        print(d[o + 4:o + 12].split(b"\0", 1)[0].decode("ascii"))
PY
}

# Final Mercy +1 (SoA): usable only by IS#I2 (opcode 319, parameter 2 = 11 for
# the script name).
cp "$GAME_DIR/override/IS#MERC2.ITM" "$WORK/out/" || { echo "check: override/IS#MERC2.ITM missing"; exit 1; }
item_effects "$WORK/out/IS#MERC2.ITM" > "$WORK/merc2.fx"
/usr/bin/grep -qx "319 11 IS#I2" "$WORK/merc2.fx" || { echo "check: IS#MERC2.ITM has no opcode 319 effect naming exactly IS#I2"; FAILED=1; }
[ "$(item_ability_icons "$WORK/out/IS#MERC2.ITM")" = SPPR108B ] || { echo "check: IS#MERC2.ITM's Remove Fear ability has the wrong icon"; FAILED=1; }

# Creature: Fighter 8 / Cleric 8 at 300000 XP, THAC0 13, saves 7/11/10/12/12 (see
# lib/bg2.tpa), no default script (never DPLAYER2).
python3 -I "$REPO_DIR/tools/tests/cre.py" "$GAME_DIR/override/IS#I2.CRE" xp=300000 class=8 alignment=0x21 \
  level=8 thac0=13 saves=7/11/10/12/12 hp_max=60 script_name=IS#I2 dialog=IS#I2 override_script=IS#I2 \
  default_script= || { echo "check: IS#I2.CRE fields wrong"; FAILED=1; }
# Second class level (Cleric) at 0x235, which cre.py does not read.
[ "$(od -An -tu1 -j $((0x235)) -N1 "$GAME_DIR/override/IS#I2.CRE" | tr -d ' ')" = 8 ] || { echo "check: IS#I2.CRE Cleric level is not 8"; FAILED=1; }

# Dialogues and scripts: decompile the mod's files and the patched area script
# from the game's override folder (WeiDU writes .d and .baf next to them).
for f in IS#I2.DLG IS#I2P.DLG IS#I2J.DLG IS#I2.BCS IS#I2D.BCS AR0800.BCS \
         IS#ALDR.DLG IS#NECR.DLG DAWNMAS.DLG IS#ALDR.BCS IS#NECR.BCS AR0807.BCS; do
  cp "$GAME_DIR/override/$f" "$WORK/out/" || { echo "check: override/$f missing"; exit 1; }
  (cd "$WORK" && "$WEIDU" --use-lang en_US --out out --no-exit-pause "out/$f" >/dev/null 2>&1 </dev/null)
done
for f in IS#I2.d IS#I2P.d IS#I2J.d IS#I2.baf IS#I2D.baf AR0800.baf \
         IS#ALDR.d IS#NECR.d DAWNMAS.d IS#ALDR.baf IS#NECR.baf AR0807.baf; do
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
    "IS#I2Clue": [1, 3],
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
    if "RealGlobalTimerExpired(\"IS#I2TalkTimer\",\"GLOBAL\")" not in trig and raised & {"IS#I2Friend", "IS#I2Rom", "IS#I2After", "IS#I2Recon"}:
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
# Talks 6-10 react to the quest (IS#I2Quest 10/11/12/13), to IS#Faith and,
# with a cold note, to an outcome against her wish that is not yet reconciled
# (IS#I2Against 1 and IS#I2Recon < 3), never to IS#I2RomFreeze.
for g in ('Global("IS#I2Quest","GLOBAL",10)', 'Global("IS#I2Quest","GLOBAL",11)', 'Global("IS#I2Quest","GLOBAL",12)',
          'GlobalGT("IS#I2Quest","GLOBAL",12)', 'Global("IS#Faith","GLOBAL",2)', 'GlobalGT("IS#Faith","GLOBAL",2)'):
    if g not in dlg:
        fail("IS#I2J never branches on %s" % g)
gotos = re.findall(r'^  IF ~([^~]*)~ THEN (?:GOTO|EXIT)', dlg, re.M)
cold = [t for t in gotos if re.search(r'(?<!!)Global\("IS#I2Against","GLOBAL",1\)', t)]
warm = [t for t in gotos if '!Global("IS#I2Against","GLOBAL",1)' in t]
if len(cold) < 21 or len(warm) < 21:
    fail("IS#I2J needs 21 cold-note and 21 matching no-cold transitions in talks 6-10 (got %d/%d)" % (len(cold), len(warm)))
if any('GlobalLT("IS#I2Recon","GLOBAL",3)' not in t for t in cold):
    fail("a cold-note transition is not gated on IS#I2Recon < 3")
if any('GlobalGT("IS#I2Recon","GLOBAL",2)' not in t or 'OR(2)' not in t for t in warm):
    fail("a no-cold transition is not OR(2) !IS#I2Against 1 / IS#I2Recon > 2")
if 'Global("IS#I2RomFreeze","GLOBAL",1)' in dlg:
    fail("IS#I2J still branches on IS#I2RomFreeze 1 (cold notes use IS#I2Against / IS#I2Recon)")

for b in bad:
    print("check: " + b)
sys.exit(1 if bad else 0)
PY

# The Unquiet Dead (bg2/dlg/quest.d, bg2/baf/*.baf). Scheduler blocks in
# IS#I2.BCS, the clue, reconciliation and aftermath talks in IS#I2J, the
# outcomes in IS#ALDR and DAWNMAS, the crypt spawn in AR0807.
python3 -I - "$WORK/out" "${ROM_LAST:-0}" <<'PY' || FAILED=1
import re, sys, os
d = sys.argv[1]
rd = lambda f: open(os.path.join(d, f)).read()
baf, dlg, ald, dawn = rd("IS#I2.baf"), rd("IS#I2J.d"), rd("IS#ALDR.d"), rd("DAWNMAS.d")
crypt, aldb, necb, dream, necd = rd("AR0807.baf"), rd("IS#ALDR.baf"), rd("IS#NECR.baf"), rd("IS#I2D.baf"), rd("IS#NECR.d")
bad = []
def fail(msg): bad.append(msg)
pos = lambda name, val, t: re.search(r'(?<![!t])Global\("%s","GLOBAL",%d\)' % (name, val), t)
blocks = re.findall(r'^IF\n(.*?)^THEN\n(.*?)^END', baf, re.S | re.M)
def states(text):
    out = []
    for trig, num, body in re.findall(r'^IF (?:WEIGHT #-?\d+ )?~(.*?)~ THEN BEGIN (\d+).*?\n(.*?)^END', text, re.S | re.M):
        out.append((trig, num, body, re.findall(r'^  IF ~.*?(?=^  IF ~|\Z)', body, re.S | re.M)))
    return out
safe = ['IsValidForPartyDialogue(Myself)', 'IsValidForPartyDialogue(Player1)', 'CombatCounter(0)', '!See([ENEMY])', 'InParty(Myself)']
timer = 'RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",'

# --- Scheduler -------------------------------------------------------------
def raising(name, val=None):
    out = []
    for t, a in blocks:
        if val is None and re.search(r'IncrementGlobal\("%s","GLOBAL",1\)' % name, a): out.append(t)
        if val is not None and re.search(r'SetGlobal\("%s","GLOBAL",%d\)' % (name, val), a): out.append(t)
    return out
rec = raising("IS#I2Recon", 1)
if len(rec) != 1:
    fail("IS#I2.BCS needs exactly one block readying the reconciliation (IS#I2Recon 1)")
else:
    t = rec[0]
    for need in ('Global("IS#I2Against","GLOBAL",1)', 'Global("IS#I2Rested","GLOBAL",1)',
                 'Global("IS#I2Recon","GLOBAL",0)', 'Global("IS#I2Recon","GLOBAL",2)'):
        if need not in t: fail("the reconciliation block does not require %s" % need)
aft = raising("IS#I2After")
if len(aft) != 1:
    fail("IS#I2.BCS needs exactly one aftermath raise block (IncrementGlobal IS#I2After)")
else:
    t = aft[0]
    if not all(pos("IS#I2Quest", q, t) for q in (10, 12, 13)) or pos("IS#I2Quest", 11, t):
        fail("the aftermath block must wait for IS#I2Quest 10, 12 or 13 (never 11)")
    if not all(pos("IS#I2After", v, t) for v in (0, 2, 4)):
        fail("the aftermath block does not raise IS#I2After from 0, 2 and 4")
    if '!Global("IS#I2Against","GLOBAL",1)' not in t or 'Global("IS#I2Recon","GLOBAL",3)' not in t:
        fail("the aftermath block does not wait for the reconciliation (IS#I2Against 0 or IS#I2Recon 3)")
c1, c3 = raising("IS#I2Clue", 1), raising("IS#I2Clue", 3)
areas = ["AR0020", "AR0300", "AR0400", "AR0500", "AR0700", "AR0800", "AR0900", "AR1000"]
if len(c1) != 1 or not all(x in c1[0] for x in ['Global("IS#I2Quest","GLOBAL",0)', 'Global("IS#I2Clue","GLOBAL",0)',
        'GlobalGT("IS#I2Friend","GLOBAL",5)', 'GlobalGT("Chapter","GLOBAL",1)', 'RealGlobalTimerExpired("IS#I2TalkTimer","GLOBAL")']
        + ['AreaCheck("%s")' % a for a in areas]) or 'OR(8)' not in c1[0]:
    fail("no single clue-1 block (IS#I2Quest 0, IS#I2Friend >= 6, Chapter >= 2, timer, one of the 8 Athkatla exteriors)")
if len(c3) != 1 or not all(x in c3[0] for x in ['Global("IS#I2Quest","GLOBAL",1)', 'Global("IS#I2Clue","GLOBAL",2)', 'AreaCheck("AR0800")']):
    fail("no single clue-2 block (IS#I2Quest 1, IS#I2Clue 2, in AR0800)")
fr = raising("IS#I2RomFreeze", 1)
if len(fr) != 1 or not all(x in fr[0] for x in ['Global("IS#I2Against","GLOBAL",1)', 'Global("IS#I2RomActive","GLOBAL",1)',
        'GlobalLT("IS#I2Recon","GLOBAL",3)', 'Global("IS#I2RomFreeze","GLOBAL",0)']):
    fail("no single freeze block (IS#I2Against 1, IS#I2RomActive 1, IS#I2Recon < 3)")
rom_last = int(sys.argv[2]) if len(sys.argv) > 2 else 59
drop = [t for t, a in blocks if 'IncrementGlobal("IS#I2Rom","GLOBAL",-1)' in a]
odd = range(1, rom_last + 1, 2)
if len(drop) != 1 or 'Global("IS#I2RomFreeze","GLOBAL",1)' not in drop[0] or \
        not all(pos("IS#I2Rom", v, drop[0]) for v in odd) or 'OR(%d)' % len(odd) not in drop[0]:
    fail("no freeze-safety block turning every ready (odd) IS#I2Rom back to waiting while IS#I2RomFreeze 1")
if not any('PartyRested()' in t and 'SetGlobal("IS#I2Rested","GLOBAL",1)' in a for t, a in blocks):
    fail("IS#I2.BCS never records a rest (PartyRested -> IS#I2Rested 1)")
if 'SetGlobal("IS#I2Rested","GLOBAL",1)' not in dream:
    fail("the dream script IS#I2D does not record a rest (IS#I2Rested 1)")
for name, vals in (("IS#I2Clue", (1, 3)), ("IS#I2Recon", (1,)), ("IS#I2After", (1, 3, 5))):
    if not any(re.search(r'StartDialog(ue)?NoSet\(Player1\)', a) and all(pos(name, v, t) for v in vals)
               and all(x in t for x in safe) for t, a in blocks):
        fail("no block starts a ready %s talk under the party-dialogue conditions" % name)

# --- IS#I2J: clue, reconciliation and aftermath talks -----------------------
S = states(dlg)
def entries(*conds):
    return [st for st in S if all(re.search(c, st[0]) for c in conds)]
for v, sets, extra in ((1, ('SetGlobal("IS#I2Clue","GLOBAL",2)', 'SetGlobal("IS#I2Quest","GLOBAL",1)'), None),
                       (3, ('SetGlobal("IS#I2Clue","GLOBAL",4)', 'SetGlobal("IS#I2Quest","GLOBAL",2)'), 'UNSOLVED_JOURNAL')):
    e = entries(r'(?<!!)Global\("IS#I2Clue","GLOBAL",%d\)' % v)
    if not e: fail("IS#I2J has no clue talk on IS#I2Clue %d" % v)
    for st in e:
        for tr in st[3]:
            if not all(x in tr for x in sets + (timer,)) or (extra and extra not in tr):
                fail("a reply of clue talk %d does not set %s, restart the timer%s" % (v, "/".join(sets), " and add the journal entry" if extra else ""))
e = entries(r'(?<!!)Global\("IS#I2Recon","GLOBAL",1\)')
if not e: fail("IS#I2J has no reconciliation talk on IS#I2Recon 1")
kinds = set()
for st in e:
    for tr in st[3]:
        warm = 'SetGlobal("IS#I2Recon","GLOBAL",3)' in tr and 'SetGlobal("IS#I2RomFreeze","GLOBAL",0)' in tr
        cold = 'SetGlobal("IS#I2Recon","GLOBAL",2)' in tr and 'SetGlobal("IS#I2Rested","GLOBAL",0)' in tr
        if warm == cold or timer not in tr:
            fail("a reconciliation reply is neither warm (Recon 3, RomFreeze 0) nor cold (Recon 2, Rested 0), or keeps the timer")
        kinds.add("warm" if warm else "cold")
if kinds != {"warm", "cold"}:
    fail("the reconciliation needs both warm and cold replies")
for v in (1, 3, 5):
    for q, qc in ((10, r'(?<![!t])Global\("IS#I2Quest","GLOBAL",10\)'), (12, r'(?<![!t])Global\("IS#I2Quest","GLOBAL",12\)'),
                  (13, r'GlobalGT\("IS#I2Quest","GLOBAL",12\)')):
        e = entries(r'(?<!!)Global\("IS#I2After","GLOBAL",%d\)' % v, qc)
        if len(e) != 1:
            fail("IS#I2J needs one aftermath talk for IS#I2After %d and outcome %d" % (v, q))
            continue
        if not e[0][3] or any('IncrementGlobal("IS#I2After","GLOBAL",1)' not in tr or timer not in tr for tr in e[0][3]):
            fail("a reply of aftermath talk %d (outcome %d) does not raise IS#I2After and restart the timer" % (v, q))

# --- Aldren and the Dawnmaster: outcomes -------------------------------------
def trans(text):
    return [tr for st in states(text) for tr in st[3]]
TA, TD = trans(ald), trans(dawn)
def sets_q(tr, q): return 'SetGlobal("IS#I2Quest","GLOBAL",%d)' % q in tr
against = 'SetGlobal("IS#I2Against","GLOBAL",1)'
swap = ('TakePartyItem("IS#MERC2")', 'DestroyItem("IS#MERC2")', 'GiveItemCreate("IS#MERC3","IS#I2",0,0,0)')
for q, where, src, faith in ((10, "IS#ALDR", TA, 1), (11, "IS#ALDR", TA, None), (12, "DAWNMAS", TD, 2), (13, "IS#ALDR", TA, 3)):
    ts = [tr for tr in src if sets_q(tr, q)]
    if not ts:
        fail("%s never sets IS#I2Quest %d" % (where, q)); continue
    for tr in ts:
        if timer not in tr: fail("a transition setting IS#I2Quest %d does not restart IS#I2TalkTimer" % q)
        if faith and 'SetGlobal("IS#Faith","GLOBAL",%d)' % faith not in tr: fail("IS#I2Quest %d does not set IS#Faith %d" % (q, faith))
        if q != 11 and not all(x in tr for x in swap): fail("IS#I2Quest %d does not swap IS#MERC2 for IS#MERC3" % q)
        if q == 11 and 'IS#MERC3' in tr: fail("Mortality pending (11) already gives IS#MERC3")
        if against in tr and 'SetGlobal("IS#I2Rested","GLOBAL",0)' not in tr:
            fail("IS#I2Quest %d sets IS#I2Against without resetting IS#I2Rested" % q)
        if 'SetGlobal("IS#I2RomFreeze","GLOBAL",1)' in tr: fail("an outcome sets IS#I2RomFreeze 1 directly (the scheduler does)")
    if q in (10, 11):
        bad_wish = 2 if q == 10 else 1
        hit = [tr for tr in ts if pos("IS#I2Wish", bad_wish, tr.split('~ THEN')[0])]
        miss = [tr for tr in ts if '!Global("IS#I2Wish","GLOBAL",%d)' % bad_wish in tr.split('~ THEN')[0]]
        if not hit or not miss or len(hit) + len(miss) != len(ts):
            fail("IS#I2Quest %d transitions must split on IS#I2Wish %d" % (q, bad_wish))
        if any(against not in tr for tr in hit): fail("IS#I2Quest %d against the wish does not set IS#I2Against 1" % q)
        if any(against in tr for tr in miss): fail("IS#I2Quest %d with the wish sets IS#I2Against" % q)
        if q == 10:
            # Rest can be re-chosen after Mortality (from 11): with the wish it
            # clears what Mortality set; against it, the reconciliation restarts.
            if any(not all(x in tr for x in ('SetGlobal("IS#I2Against","GLOBAL",0)', 'SetGlobal("IS#I2RomFreeze","GLOBAL",0)',
                                              'SetGlobal("IS#I2Recon","GLOBAL",0)')) for tr in miss):
                fail("Rest with the wish does not clear IS#I2Against, IS#I2RomFreeze and IS#I2Recon")
            if any('SetGlobal("IS#I2Recon","GLOBAL",0)' not in tr for tr in hit):
                fail("Rest against the wish does not restart the reconciliation (IS#I2Recon 0)")
    if q == 13 and any(against not in tr for tr in ts): fail("Acceptance (13) does not always set IS#I2Against 1")
    if q == 13 and any('SetGlobal("IS#I2Recon","GLOBAL",0)' not in tr for tr in ts): fail("Acceptance (13) does not restart the reconciliation (IS#I2Recon 0)")
    if q == 12 and any(against in tr for tr in ts): fail("the temple step (12) changes IS#I2Against")
# (the meeting's last line before the wish is Isolde's, so these transitions
# may sit in IS#I2J)
w = [tr for tr in TA + trans(dlg) if 'SetGlobal("IS#I2Wish","GLOBAL",' in tr]
w1 = [tr for tr in w if 'SetGlobal("IS#I2Wish","GLOBAL",1)' in tr and '!GlobalsLT("IS#WishRest","IS#WishLife")' in tr]
w2 = [tr for tr in w if 'SetGlobal("IS#I2Wish","GLOBAL",2)' in tr and re.search(r'(?<!!)GlobalsLT\("IS#WishRest","IS#WishLife"\)', tr)]
if not w1 or not w2 or len(w1) + len(w2) != len(w) or any(not sets_q(tr, 3) or timer not in tr for tr in w):
    fail("the meeting must fix IS#I2Wish (1 if WishRest >= WishLife, else 2) while setting IS#I2Quest 3 and restarting the timer")
# Mortality pending (11) can never dead-end: with Isolde there, Aldren's state
# on IS#I2Quest 11 leads (through his and Isolde's states) to both Rest (10)
# and Acceptance (13).
def graph(text):
    return {int(n): tr for t, n, b, tr in states(text)}
G = {"IS#ALDR": graph(ald), "IS#I2J": graph(dlg)}
e11 = [int(n) for t, n, b, tr in states(ald) if pos("IS#I2Quest", 11, t) and 'IsValidForPartyDialogue("IS#I2")' in t
       and '!IsValidForPartyDialogue("IS#I2")' not in t]
if len(e11) != 1:
    fail("IS#ALDR needs one state on IS#I2Quest 11 for when Isolde can talk")
else:
    seen, todo, outs = set(), [("IS#ALDR", e11[0])], set()
    while todo:
        f, n = todo.pop()
        if (f, n) in seen or n not in G[f]: continue
        seen.add((f, n))
        for tr in G[f][n]:
            for q in (10, 13):
                if sets_q(tr, q): outs.add(q)
            for m in re.findall(r'GOTO (\d+)', tr): todo.append((f, int(m)))
            for x, m in re.findall(r'EXTERN ~([^~]+)~ (\d+)', tr):
                if x in G: todo.append((x, int(m)))
    if outs != {10, 13}:
        fail("from Mortality pending (IS#I2Quest 11) Aldren does not lead to both Rest and Acceptance (reaches %s)" % sorted(outs))
if any('LeaveParty' in x or 'ChangeAIScript' in x for x in (ald, dawn, dlg, crypt, aldb, necd)):
    fail("the quest makes Isolde leave the party")
if not re.search(r'Global\("IS#I2Quest","GLOBAL",11\)', dawn) or 'IsValidForPartyDialogue("IS#I2")' not in dawn or 'StartStore("Temlath"' not in dawn:
    fail("DAWNMAS: the temple step must be offered only on IS#I2Quest 11 with Isolde able to talk, beside the vanilla store reply")

# --- Crypt and creatures -----------------------------------------------------
for x, why in (('Global("IS#I2Quest","GLOBAL",2)', "waits for IS#I2Quest 2"), ('InParty("IS#I2")', "needs Isolde in the party"),
               ('Global("IS#I2Crypt","GLOBAL",0)', "is guarded by IS#I2Crypt"), ('SetGlobal("IS#I2Crypt","GLOBAL",1)', "sets IS#I2Crypt"),
               ('CreateCreature("IS#ALDR",[376.267]', "creates Aldren at [376.267]"), ('CreateCreature("IS#NECR",[280.338]', "creates the necromancer at [280.338]")):
    if x not in crypt: fail("AR0807.BCS spawn block: %s" % why)
if len(re.findall(r'CreateCreature\("(SKELWA01|GHOGR01)"', crypt)) not in (2, 3):
    fail("AR0807.BCS must create two or three vanilla undead")
if not re.search(r'Global\("IS#I2Quest","GLOBAL",2\).*?IsValidForPartyDialogue\("IS#I2"\).*?StartDialog(ue)?NoSet', aldb, re.S):
    fail("IS#ALDR.BCS does not start the meeting on IS#I2Quest 2 with Isolde able to talk")
if not re.search(r'Global\("IS#I2Quest","GLOBAL",10\).*?DestroySelf\(\)', aldb, re.S):
    fail("IS#ALDR.BCS does not remove Aldren after Rest (IS#I2Quest 10)")
# Aldren must never stay hostile: the first block turns him back to neutral.
if not re.match(r'\s*IF\n\s*!Allegiance\(Myself,NEUTRAL\)\nTHEN\n\s*RESPONSE #100\n\s*ChangeEnemyAlly\(Myself,NEUTRAL\)', aldb):
    fail("IS#ALDR.BCS does not start with a block turning him back to neutral")
if 'Enemy()' not in necd or not re.search(r'StartDialog(ue)?NoSet', necb):
    fail("IS#NECR must open its own talk and can turn hostile (Enemy())")

for b in bad:
    print("check: " + b)
sys.exit(1 if bad else 0)
PY

# AR0807.ARE now names its script; IS#ALDR is a neutral undead with his own
# script and dialogue; IS#MERC3 is a +3 mace usable only by IS#I2.
[ "$(dd if="$GAME_DIR/override/AR0807.ARE" bs=1 skip=$((0x94)) count=6 2>/dev/null)" = AR0807 ] || { echo "check: AR0807.ARE does not name the script AR0807"; FAILED=1; }
python3 -I "$REPO_DIR/tools/tests/cre.py" "$GAME_DIR/override/IS#ALDR.CRE" ea=128 general=4 script_name=IS#ALDR dialog=IS#ALDR \
  override_script=IS#ALDR >/dev/null || { echo "check: IS#ALDR.CRE fields wrong (neutral undead, script/dialogue IS#ALDR)"; FAILED=1; }
# Aldren cannot be killed or removed before the choice: minimum HP 1 (208) and
# immunity (101) to charm, kill, slay, teleport, petrification, Power Word:
# Kill, imprisonment, maze, disintegrate and control.
python3 -I - "$GAME_DIR/override/IS#ALDR.CRE" <<'PY' || { echo "check: IS#ALDR.CRE lacks minimum HP 1 or an immunity (opcode 101)"; FAILED=1; }
import struct, sys
c = open(sys.argv[1], "rb").read()
off, n = struct.unpack_from("<II", c, 0x2c4)
fx = [struct.unpack_from("<Iii", c, off + i * 0x108 + 8)[0:1] + struct.unpack_from("<ii", c, off + i * 0x108 + 0x14) for i in range(n)] if c[0x33] else []
imm = {p2 for op, p1, p2 in fx if op == 101}
sys.exit(0 if (208, 1, 0) in [(op, p1, p2) for op, p1, p2 in fx] and imm >= {5, 13, 55, 124, 134, 209, 211, 213, 238, 241} else 1)
PY
python3 -I "$REPO_DIR/tools/tests/cre.py" "$GAME_DIR/override/IS#NECR.CRE" script_name=IS#NECR dialog=IS#NECR \
  override_script=IS#NECR >/dev/null || { echo "check: IS#NECR.CRE fields wrong"; FAILED=1; }
cp "$GAME_DIR/override/IS#MERC3.ITM" "$WORK/out/" 2>/dev/null || { echo "check: override/IS#MERC3.ITM missing"; FAILED=1; }
if [ -f "$WORK/out/IS#MERC3.ITM" ]; then
  item_effects "$WORK/out/IS#MERC3.ITM" > "$WORK/merc3.fx"
  /usr/bin/grep -qx "319 11 IS#I2" "$WORK/merc3.fx" || { echo "check: IS#MERC3.ITM is not restricted to IS#I2"; FAILED=1; }
  /usr/bin/grep -qx "146 1 SPPR413" "$WORK/merc3.fx" || { echo "check: IS#MERC3.ITM has no once-a-day Negative Plane Protection (146 SPPR413)"; FAILED=1; }
  [ "$(item_ability_icons "$WORK/out/IS#MERC3.ITM")" = SPPR413B ] || { echo "check: IS#MERC3.ITM's ability has the wrong icon"; FAILED=1; }
  /usr/bin/grep -qx "177 3 IS#MERCY" "$WORK/merc3.fx" || { echo "check: IS#MERC3.ITM lost its bonus against undead"; FAILED=1; }
  [ "$(od -An -tu4 -j $((0x60)) -N4 "$WORK/out/IS#MERC3.ITM" | tr -d ' ')" = 3 ] || { echo "check: IS#MERC3.ITM is not enchanted +3"; FAILED=1; }
fi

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
