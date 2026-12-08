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
python3 -I "$REPO_DIR/tools/tests/cre.py" "$GAME_DIR/override/IS#I2.CRE" xp=300000 class=8 alignment=0x12 \
  level=8 thac0=13 saves=7/11/10/12/12 hp_max=60 script_name=IS#I2 dialog=IS#I2 override_script=IS#I2 \
  default_script= || { echo "check: IS#I2.CRE fields wrong"; FAILED=1; }
# Second class level (Cleric) at 0x235, which cre.py does not read.
[ "$(od -An -tu1 -j $((0x235)) -N1 "$GAME_DIR/override/IS#I2.CRE" | tr -d ' ')" = 8 ] || { echo "check: IS#I2.CRE Cleric level is not 8"; FAILED=1; }

# Dialogues and scripts: decompile the mod's files and the patched area script
# from the game's override folder (WeiDU writes .d and .baf next to them).
for f in IS#I2.DLG IS#I2P.DLG IS#I2J.DLG IS#I2.BCS IS#I2D.BCS AR0800.BCS \
         IS#ALDR.DLG IS#NECR.DLG DAWNMAS.DLG IS#ALDR.BCS IS#NECR.BCS; do
  cp "$GAME_DIR/override/$f" "$WORK/out/" || { echo "check: override/$f missing"; exit 1; }
  (cd "$WORK" && "$WEIDU" --use-lang en_US --out out --no-exit-pause "out/$f" >/dev/null 2>&1 </dev/null)
done
for f in IS#I2.d IS#I2P.d IS#I2J.d IS#I2.baf IS#I2D.baf AR0800.baf \
         IS#ALDR.d IS#NECR.d DAWNMAS.d IS#ALDR.baf IS#NECR.baf; do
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
# Taking her back restarts the talk timer, so no talk is raised at once.
python3 -I - "$WORK/out/IS#I2P.d" <<'PY' || { echo "check: IS#I2P rejoin (IS#I2KickedOut 1 -> JoinParty) does not restart IS#I2TalkTimer"; FAILED=1; }
import re, sys
t = open(sys.argv[1]).read()
st = re.search(r'IF ~\s*Global\("IS#I2KickedOut","GLOBAL",1\)\s*~ THEN BEGIN \d+.*?^END', t, re.S | re.M)
joins = [tr for tr in re.findall(r'DO ~([^~]*)~', st.group(0)) if 'JoinParty()' in tr] if st else []
sys.exit(0 if joins and all('RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",' in tr for tr in joins) else 1)
PY

# Talk engine (IS#I2.BCS) and friendship talks (IS#I2J). Every block that
# raises a track's counter must also require every other track to have no talk
# ready (odd counter, or 1 for IS#I2Recon / IS#I2RomOther). The highest ready
# IS#I2Rom value the scheduler covers is read from lib/bg2.tpa.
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
        # Two replies that exclude each other (soa-flirt-gate.py).
        if len(rom) != 2 or not all(re.match(r'\s*IF ~\s*Global\("IS#I2RomActive","GLOBAL",0\)\s', r) for r in rom):
            fail("talk 1 needs two romance-start replies, offered only while IS#I2RomActive is 0")
        elif any(re.search(r'Gender|Race\(|Sex', r) for r in rom):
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
python3 -I "$REPO_DIR/tools/tests/soa-flirt-gate.py" talk1 "$WORK/out/IS#I2J.d" || FAILED=1

# The Unquiet Dead (bg2/dlg/quest.d, bg2/baf/*.baf). Scheduler blocks in
# IS#I2.BCS, the clue, reconciliation and aftermath talks in IS#I2J, the
# outcomes in IS#ALDR and DAWNMAS, the crypt spawn in AR0807.
python3 -I - "$WORK/out" "${ROM_LAST:-0}" <<'PY' || FAILED=1
import re, sys, os
d = sys.argv[1]
rd = lambda f: open(os.path.join(d, f)).read()
baf, dlg, ald, dawn = rd("IS#I2.baf"), rd("IS#I2J.d"), rd("IS#ALDR.d"), rd("DAWNMAS.d")
aldb, necb, dream, necd = rd("IS#ALDR.baf"), rd("IS#NECR.baf"), rd("IS#I2D.baf"), rd("IS#NECR.d")
bad = []
def fail(msg): bad.append(msg)
pos = lambda name, val, t: re.search(r'(?<![!t])Global\("%s","GLOBAL",%d\)' % (name, val), t)
blocks = re.findall(r'^IF\n(.*?)^THEN\n(.*?)^END', baf, re.S | re.M)
# The crypt block lives in IS#I2.BCS (AreaCheck AR0807), so it also works when
# the crypt was visited before the install (its saved ARE names no script).
cb = [t + "THEN\n" + a for t, a in blocks if 'CreateCreature("IS#ALDR"' in a]
crypt = cb[0] if len(cb) == 1 else ""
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
# Clue 2 never follows clue 1 at once: it needs the talk timer (restarted by
# clue 1's replies), the party at the tomb's door (Door0807, its toggle point
# [2211.1163]) or the party already inside the tomb (AR0807).
elif not re.search(r'OR\(3\)\s*RealGlobalTimerExpired\("IS#I2TalkTimer","GLOBAL"\)\s*NearLocation\(Myself,2211,1163,\d+\)\s*AreaCheck\("AR0807"\)', c3[0]):
    fail("the clue-2 block does not wait for the talk timer, the tomb's door or the tomb (OR(3))")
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
# Mortality: while the rite is pending (IS#I2Quest 11) the reconciliation opens
# with its own line (@1938: "Nothing is done yet"); only after the rite (12)
# does it say Aldren is happy (@1831). Each state has the same four replies.
m11 = entries(r'(?<![!tT])Global\("IS#I2Recon","GLOBAL",1\)', r'(?<![!tT])Global\("IS#I2Quest","GLOBAL",11\)')
m12 = entries(r'(?<![!tT])Global\("IS#I2Recon","GLOBAL",1\)', r'(?<![!tT])Global\("IS#I2Quest","GLOBAL",12\)')
if len(m11) != 1 or 'Nothing is done yet' not in m11[0][2] or 'I saw his face' in m11[0][2] or len(m11[0][3]) != 4:
    fail("the reconciliation on IS#I2Quest 11 needs one state with the rite-pending line (@1938) and four replies")
if len(m12) != 1 or 'He is happy; I saw his face' not in m12[0][2] or 'Nothing is done yet' in m12[0][2] or len(m12[0][3]) != 4:
    fail("the reconciliation on IS#I2Quest 12 needs one state with the rite-done line (@1831) and four replies")
if len(m11) == 1 and len(m12) == 1 and [re.sub(r'\s+', ' ', x) for x in m11[0][3]] != [re.sub(r'\s+', ' ', x) for x in m12[0][3]]:
    fail("the Mortality reconciliation states (11 and 12) do not have the same replies and actions")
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
if len(cb) != 1 or 'AreaCheck("AR0807")' not in crypt or 'InParty(Myself)' not in crypt:
    fail("IS#I2.BCS needs one crypt block (AreaCheck AR0807, InParty(Myself)) creating Aldren")
for x, why in (('Global("IS#I2Quest","GLOBAL",2)', "waits for IS#I2Quest 2"), ('InParty(Myself)', "needs Isolde in the party"),
               ('Global("IS#I2Crypt","GLOBAL",0)', "is guarded by IS#I2Crypt"), ('SetGlobal("IS#I2Crypt","GLOBAL",1)', "sets IS#I2Crypt"),
               ('CreateCreature("IS#ALDR",[376.267]', "creates Aldren at [376.267]"), ('CreateCreature("IS#NECR",[280.338]', "creates the necromancer at [280.338]")):
    if x not in crypt: fail("the crypt block %s" % why)
if len(re.findall(r'CreateCreature\("(SKELWA01|GHOGR01)"', crypt)) not in (2, 3):
    fail("the crypt block must create two or three vanilla undead")
# Final Mercy +1 left in a container at an outcome: taken and destroyed later,
# on a one-minute timer so a copy the engine cannot take never stalls the talks.
mb = [(t, a) for t, a in blocks if 'TakePartyItem("IS#MERC2")' in a and 'DestroyItem("IS#MERC2")' in a]
if len(mb) != 1 or not all(x in mb[0][0] for x in ('PartyHasItem("IS#MERC2")', 'RealGlobalTimerExpired("IS#I2MercTimer","GLOBAL")', 'OR(3)')) \
        or not all(pos("IS#I2Quest", q, mb[0][0]) for q in (10, 12, 13)) or pos("IS#I2Quest", 11, mb[0][0]) \
        or 'RealSetGlobalTimer("IS#I2MercTimer","GLOBAL",' not in mb[0][1]:
    fail("IS#I2.BCS needs one block removing a stray IS#MERC2 after outcomes 10/12/13, on IS#I2MercTimer")
if not re.search(r'Global\("IS#I2Quest","GLOBAL",2\).*?IsValidForPartyDialogue\("IS#I2"\).*?StartDialog(ue)?NoSet', aldb, re.S):
    fail("IS#ALDR.BCS does not start the meeting on IS#I2Quest 2 with Isolde able to talk")
if not re.search(r'Global\("IS#I2Quest","GLOBAL",10\).*?DestroySelf\(\)', aldb, re.S):
    fail("IS#ALDR.BCS does not remove Aldren after Rest (IS#I2Quest 10)")
# The Rest fade cannot leave him behind: IS#AldrGone is set only after the
# screen is back, inside SetInterrupt(FALSE).
if not re.search(r'SetInterrupt\(FALSE\)\s*FadeToColor\(.*?FadeFromColor\(.*?SetGlobal\("IS#AldrGone","LOCALS",1\)\s*SetInterrupt\(TRUE\)\s*DestroySelf\(\)', aldb, re.S):
    fail("IS#ALDR.BCS Rest block: IS#AldrGone must be set after the fade, uninterruptible, before DestroySelf()")
# Her vow at the temple is reluctant when she had wished for Rest (the CHAIN
# puts the condition on the transition into her line).
if not re.search(r'(?<!!)Global\("IS#I2Wish","GLOBAL",1\)', dawn) or '!Global("IS#I2Wish","GLOBAL",1)' not in dawn:
    fail("the temple vow does not branch on IS#I2Wish 1 (reluctant) / not 1")
# Aldren must never stay hostile: the first block turns him back to neutral.
if not re.match(r'\s*IF\n\s*!Allegiance\(Myself,NEUTRAL\)\nTHEN\n\s*RESPONSE #100\n\s*ChangeEnemyAlly\(Myself,NEUTRAL\)', aldb):
    fail("IS#ALDR.BCS does not start with a block turning him back to neutral")
if 'Enemy()' not in necd or not re.search(r'StartDialog(ue)?NoSet', necb):
    fail("IS#NECR must open its own talk and can turn hostile (Enemy())")

for b in bad:
    print("check: " + b)
sys.exit(1 if bad else 0)
PY

# The romance (bg2/dlg/romance.d, the romance blocks of bg2/baf/IS#I2.baf).
# Static checks on the decompiled files, then a simulation: the decompiled
# IS#I2.BCS runs block by block (first true block wins, the talk timer always
# expired) and every dialogue it starts is played through the decompiled IS#I2J
# with a chosen answer to each invitation. Every combination of answers (accept
# at once, decline then accept the second offer, decline twice) for the four
# invitations must play the right talks, offer each invitation the right number
# of times and end at the SoA end value; a freeze injected at any point must
# hold everything until it is lifted; the quest gate, the turn-taking with
# friendship and the "other romance" talk are simulated too.
python3 -I - "$WORK/out" <<'PY' || FAILED=1
import re, sys, os, itertools
d = sys.argv[1]
rd = lambda f: open(os.path.join(d, f)).read()
baf, dlg = rd("IS#I2.baf"), rd("IS#I2J.d")
others = {f: rd(f) for f in ("IS#I2.d", "IS#I2P.d", "IS#I2D.baf")}
bad = []
def fail(m):
    if m not in bad: bad.append(m)

TIMER = 'RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",'
SAFE = ['InParty(Myself)', 'IsValidForPartyDialogue(Myself)', 'IsValidForPartyDialogue(Player1)', 'CombatCounter(0)', '!See([ENEMY])']
ROM, ACT, FRZ, TURN, OTHER = "IS#I2Rom", "IS#I2RomActive", "IS#I2RomFreeze", "IS#I2RomTurn", "IS#I2RomOther"
INV = {k: "IS#I2Inv%d" % k for k in (1, 2, 3, 4)}
DONE = 62                                   # SoA romance over (every path ends here)
TALKS = [1, 3] + [9, 11, 13, 15] + [23, 25, 27, 29] + [37, 39, 41, 43] + [51, 53, 55, 57]
STAGE = {v: k for k, vs in ((1, (9, 11, 13, 15)), (2, (23, 25, 27, 29)), (3, (37, 39, 41, 43)), (4, (51, 53, 55, 57))) for v in vs}
OTHERS = ["AerieRomanceActive", "AnomenRomanceActive", "JaheiraRomanceActive", "ViconiaRomanceActive",
          "NeeraRomanceActive", "DornRomanceActive", "RasaadRomanceActive", "HexxatRomanceActive"]

def parse(s):
    return [(n == '!', f, [x.strip().strip('"') for x in a.split(',')] if a.strip() else [])
            for n, f, a in re.findall(r'(!?)(\w+)\(([^()]*)\)', s)]
def ev1(t, V, ctx):
    neg, f, a = t
    g = lambda n: V.get(n, 0)
    if f == 'Global': r = g(a[0]) == int(a[2])
    elif f == 'GlobalGT': r = g(a[0]) > int(a[2])
    elif f == 'GlobalLT': r = g(a[0]) < int(a[2])
    elif f == 'GlobalsLT': r = g(a[0]) < g(a[1])
    elif f in ('InParty', 'IsValidForPartyDialogue', 'RealGlobalTimerExpired', 'True'): r = True
    elif f == 'CombatCounter': r = a == ['0']
    elif f in ('See', 'AreaCheck'): r = False
    elif f == 'PartyRested': r = ctx.get('rest', False)
    else: r = False
    return r != neg
def ev(ts, V, ctx):
    i = 0
    while i < len(ts):
        if ts[i][1] == 'OR':
            n = int(ts[i][2][0])
            if not any(ev1(t, V, ctx) for t in ts[i + 1:i + 1 + n]): return False
            i += 1 + n
        else:
            if not ev1(ts[i], V, ctx): return False
            i += 1
    return True
def run_actions(s, V):
    for neg, f, a in parse(s):
        if f == 'SetGlobal': V[a[0]] = int(a[2])
        elif f == 'IncrementGlobal': V[a[0]] = V.get(a[0], 0) + int(a[2])

blocks = [(trig, parse(trig), act) for trig, act in re.findall(r'^IF\n(.*?)^THEN\n(.*?)^END', baf, re.S | re.M)]
dl = re.sub(r'/\*.*?\*/', '', dlg, flags=re.S)
S = {}
for trig, num, body in re.findall(r'^IF (?:WEIGHT #-?\d+ )?~(.*?)~ THEN BEGIN (\d+)[^\n]*\n(.*?)^END', dl, re.S | re.M):
    trs = []
    for tt, rest in re.findall(r'^  IF ~(.*?)~ THEN(.*?)(?=^  IF ~|\Z)', body, re.S | re.M):
        a = re.search(r'DO ~(.*?)~', rest, re.S)
        g = re.search(r'GOTO (\d+)', rest)
        trs.append({'trig': tt, 't': parse(tt), 'reply': 'REPLY #' in rest, 'act': a.group(1) if a else '',
                    'goto': int(g.group(1)) if g else None})
    S[int(num)] = {'trig': trig, 't': parse(trig), 'tr': trs, 'n': int(num)}
entries = [s for s in S.values() if s['trig'].strip()]
pos = lambda name, val, t: re.search(r'(?<![!tT])Global\("%s","GLOBAL",%d\)' % (name, val), t)

# --- Static checks ------------------------------------------------------------
# Romance start (friendship talk 1): open to every player character.
f1 = [s for s in entries if pos("IS#I2Friend", 1, s['trig'])]
rs = [tr for s in f1 for tr in s['tr'] if 'SetGlobal("%s","GLOBAL",1)' % ACT in tr['act']]
# Two replies, one for each value of IS#FlirtEnd (soa-flirt-gate.py).
if len(rs) != 2:
    fail("friendship talk 1 needs exactly two romance-start replies")
for tr in rs:
    if re.search(r'Gender|Race|Sex|RomanceActive|ED#E2|%s|IS#I2Inv|Class|Kit|Alignment' % OTHER, tr['trig']):
        fail("the romance-start reply checks gender, race, class or another romance")
    if 'SetGlobal("%s","GLOBAL",0)' % ROM not in tr['act'] or TIMER not in tr['act']:
        fail("the romance-start reply does not set IS#I2Rom 0 and restart the timer")
# Other romances are read only by the one block that readies the "other
# romance" talk.
readers = [(t, a) for t, p, a in blocks if 'RomanceActive' in t or 'ED#E2RomActive' in t]
if len(readers) != 1:
    fail("IS#I2.BCS needs exactly one block reading other romances (got %d)" % len(readers))
else:
    t, a = readers[0]
    if a.strip().split('\n')[-1].strip() != 'SetGlobal("%s","GLOBAL",1)' % OTHER and 'SetGlobal("%s","GLOBAL",1)' % OTHER not in a:
        fail("the other-romance block does not set IS#I2RomOther 1")
    for need in ['Global("%s","GLOBAL",0)' % OTHER, 'Global("%s","GLOBAL",1)' % ACT, 'Global("%s","GLOBAL",0)' % FRZ,
                 'RealGlobalTimerExpired("IS#I2TalkTimer","GLOBAL")', 'Global("ED#E2RomActive","GLOBAL",1)', 'OR(9)'] + \
                ['Global("%s","GLOBAL",2)' % n for n in OTHERS]:
        if need not in t: fail("the other-romance block does not require %s" % need)
    if re.search(r'SetGlobal\("(?!%s")' % OTHER, a) or 'IncrementGlobal' in a:
        fail("the other-romance block changes more than IS#I2RomOther")
for f, text in [("IS#I2J", dlg)] + list(others.items()):
    if 'RomanceActive' in text or 'ED#E2RomActive' in text:
        fail("%s reads another romance's global" % f)
# IS#I2RomActive: never 2 (and never 5, "ended by the rivalry choice", which
# only ToB sets) in SoA; 4 (dormant) only when every invitation was
# declined twice, and then IS#I2Rom goes to the end value (never left odd).
alltext = [baf, dlg] + list(others.values())
if any('SetGlobal("%s","GLOBAL",%d)' % (ACT, v) in x for x in alltext for v in (2, 5)):
    fail("something in SoA sets IS#I2RomActive 2 or 5")
dorm = [(t, a) for t, p, a in blocks if 'SetGlobal("%s","GLOBAL",4)' % ACT in a]
if not dorm or 'SetGlobal("%s","GLOBAL",4)' % ACT in dlg:
    fail("IS#I2RomActive 4 must be set by a script block (and only there)")
for t, a in dorm:
    if not all(pos(INV[k], 3, t) for k in INV) or re.search(r'OR\(', t):
        fail("the block setting IS#I2RomActive 4 does not require IS#I2Inv1-4 all 3")
    if 'SetGlobal("%s","GLOBAL",%d)' % (ROM, DONE) not in a:
        fail("the dormancy block does not move IS#I2Rom to the end value %d" % DONE)
# Romance talks and invitations: every reply moves IS#I2Rom on, restarts the
# timer and hands the turn to the friendship track.
rom_entries = [s for s in entries if re.search(r'(?<![!tT])Global\("%s","GLOBAL",(\d+)\)' % ROM, s['trig'])]
for s in rom_entries:
    for tr in s['tr']:
        if not tr['reply'] or 'IncrementGlobal("%s","GLOBAL",1)' % ROM not in tr['act'] or TIMER not in tr['act'] \
                or 'SetGlobal("%s","GLOBAL",1)' % TURN not in tr['act']:
            fail("a reply of a romance talk does not raise IS#I2Rom, restart the timer and set IS#I2RomTurn 1")
for k, g in INV.items():
    inv = [s for s in rom_entries if any(re.search(r'SetGlobal\("%s"' % g, tr['act']) for tr in s['tr'])]
    first = [s for s in inv if pos(g, 0, s['trig'])]
    second = [s for s in inv if pos(g, 2, s['trig'])]
    if not first or not second or len(first) + len(second) != len(inv):
        fail("invitation %d needs a first offer (IS#I2Inv%d 0) and a second offer (IS#I2Inv%d 2)" % (k, k, k))
    for s in first:
        if not any('SetGlobal("%s","GLOBAL",1)' % g in tr['act'] for tr in s['tr']) or \
           not any('SetGlobal("%s","GLOBAL",2)' % g in tr['act'] for tr in s['tr']):
            fail("invitation %d (first offer) needs an accept reply (1) and a decline reply (2)" % k)
    for s in second:
        if not any('SetGlobal("%s","GLOBAL",1)' % g in tr['act'] for tr in s['tr']) or \
           not any('SetGlobal("%s","GLOBAL",3)' % g in tr['act'] for tr in s['tr']):
            fail("invitation %d (second offer) needs an accept reply (1) and a decline reply (3)" % k)
    for s in inv:
        if any(re.search(r'SetGlobal\("%s","GLOBAL",[^123]' % g, tr['act']) for tr in s['tr']):
            fail("invitation %d sets IS#I2Inv%d to a value other than 1, 2 or 3" % (k, k))
# The other-romance talk changes only IS#I2RomOther (and restarts the timer).
ot = [s for s in entries if pos(OTHER, 1, s['trig'])]
if len(ot) != 1:
    fail("IS#I2J needs one other-romance talk (IS#I2RomOther 1)")
else:
    seen, todo = set(), [ot[0]['n']]
    while todo:
        n = todo.pop()
        if n in seen or n not in S: continue
        seen.add(n)
        for tr in S[n]['tr']:
            acts = [x for x in re.findall(r'\w+\([^()]*\)', tr['act'])]
            ok = {'SetGlobal("%s","GLOBAL",2)' % OTHER} if n == ot[0]['n'] else set()
            if any(not (x in ok or x.startswith('RealSetGlobalTimer("IS#I2TalkTimer"')) for x in acts):
                fail("the other-romance talk changes something other than IS#I2RomOther")
            if n == ot[0]['n'] and 'SetGlobal("%s","GLOBAL",2)' % OTHER not in tr['act']:
                fail("a reply of the other-romance talk does not set IS#I2RomOther 2")
            if tr['goto'] is not None: todo.append(tr['goto'])
# Every block that starts a romance talk is safe; a ready third invitation
# (the night together) starts only after a rest, and only that block sets
# IS#I2RomNight, which its dialogue states need.
for t, p, a in blocks:
    if re.search(r'StartDialog(ue)?NoSet', a) and (ROM in t or OTHER in t):
        if any(x not in t for x in SAFE): fail("a block starting a romance talk lacks the party-dialogue conditions")
night = [t for t, p, a in blocks if 'SetGlobal("IS#I2RomNight","GLOBAL",1)' in a]
if len(night) != 1 or 'PartyRested()' not in night[0]:
    fail("exactly one PartyRested() block must start the night invitation (IS#I2RomNight 1)")
if not any(ev(s['t'], {ROM: 31, ACT: 1, INV[3]: 0, "IS#I2RomNight": 1}, {}) for s in rom_entries) or \
        any(ev(s['t'], {ROM: v, ACT: 1, INV[3]: i, "IS#I2RomNight": 0}, {}) for s in rom_entries for v in (31, 47) for i in (0, 2)):
    fail("the night invitation (IS#I2Rom 31/47) must need IS#I2RomNight 1")

# --- Simulation ---------------------------------------------------------------
BASE = {ACT: 1, ROM: 0, "IS#I2Friend": 20, "IS#I2Quest": 10, "IS#I2After": 6, "IS#I2Clue": 4, "IS#I2Recon": 0,
        "IS#I2Against": 0, "IS#I2TalkTimerStarted": 1, "IS#Faith": 1, "Chapter": 2}
def inv_of(st):
    for k, g in INV.items():
        if any(re.search(r'SetGlobal\("%s"' % g, tr['act']) for tr in st['tr']): return k
def talk(V, policy, log, frozen):
    ctx = {}
    es = [s for s in entries if ev(s['t'], V, ctx)]
    if len(es) != 1:
        return "a talk was started with %d matching IS#I2J states (%s)" % (len(es), {k: V.get(k) for k in (ROM, "IS#I2Friend", OTHER)})
    st = es[0]
    is_rom = st in rom_entries or pos(OTHER, 1, st['trig'])
    if is_rom and frozen and not pos(OTHER, 1, st['trig']):
        return "a romance talk started during a freeze"
    k = inv_of(st)
    reps = [tr for tr in st['tr'] if tr['reply'] and ev(tr['t'], V, ctx)]
    if not reps: return "IS#I2J state %d has no reply" % st['n']
    before = dict(V)
    if k:
        second = pos(INV[k], 2, st['trig']) is not None
        want = {"A": 1, "DD": (3 if second else 2), "DA": (1 if second else 2)}[policy[k]]
        reps = [tr for tr in reps if 'SetGlobal("%s","GLOBAL",%d)' % (INV[k], want) in tr['act']] or reps
        nxt = INV.get(k + 1)
        log.append(("inv", k, second, want == 1, V[ROM], V.get(nxt, 0) if nxt else 0,
                    bool(nxt and pos(nxt, 1, st['trig']))))
    elif st in rom_entries:
        log.append(("talk", V[ROM]))
    elif pos(OTHER, 1, st['trig']):
        log.append(("other",))
    elif pos("IS#I2Friend", V.get("IS#I2Friend", 0), st['trig']):
        log.append(("friend", V["IS#I2Friend"]))
    else:
        log.append(("misc",))
    tr, depth = reps[0], 0
    while True:
        run_actions(tr['act'], V)
        if tr['goto'] is None or depth > 20: break
        depth += 1
        nxt = S[tr['goto']]
        rr = [x for x in nxt['tr'] if x['reply'] and ev(x['t'], V, ctx)]
        if rr: tr = rr[0]; continue
        tt = [x for x in nxt['tr'] if ev(x['t'], V, ctx)]
        if is_rom and len(tt) != 1:
            return "IS#I2J state %d has %d true transitions" % (nxt['n'], len(tt))
        if not tt: return "IS#I2J state %d is a dead end" % nxt['n']
        tr = tt[0]
    if log[-1][0] == "other":
        diff = {x for x in set(V) | set(before) if V.get(x, 0) != before.get(x, 0)}
        if diff != {OTHER} or V[OTHER] != 2:
            return "the other-romance talk changed %s" % sorted(diff)
    return None
def run(V, policy, freeze_at=None, hook=None, limit=4000):
    log, rest, frozen, rests = [], False, False, 0
    for n in range(limit):
        if freeze_at is not None and n == freeze_at:
            V[FRZ], frozen = 1, True
        if hook: hook(V, n, log)
        ctx = {'rest': rest}
        fired = next(((t, a) for t, p, a in blocks if ev(p, V, ctx)), None)
        rest = False
        if not fired:
            if frozen:
                if V[ROM] % 2: return log, "IS#I2Rom %d left ready during a freeze" % V[ROM]
                V[FRZ], frozen = 0, False
                continue
            if V[ROM] in (31, 47) and rests < 1:
                rest, rests = True, rests + 1
                continue
            return log, None
        before = dict(V)
        rests = 0
        run_actions(fired[1], V)
        if re.search(r'StartDialog(ue)?NoSet', fired[1]):
            err = talk(V, policy, log, frozen)
            if err: return log, err
        elif V == before:
            return log, "a block fired without changing anything (IS#I2Rom %d)" % V[ROM]
    return log, "the script never settled"

def judge(name, policy, V, log, err):
    if err: fail("%s: %s" % (name, err)); return
    if V[ROM] != DONE: fail("%s: ends at IS#I2Rom %d, not %d" % (name, V[ROM], DONE)); return
    dormant = all(policy[k] == "DD" for k in INV)
    if V[ACT] != (4 if dormant else 1): fail("%s: IS#I2RomActive is %d" % (name, V[ACT]))
    talks = [e[1] for e in log if e[0] == "talk"]
    if len(talks) != len(set(talks)): fail("%s: a romance talk played twice" % name)
    if talks[:2] != [1, 3]: fail("%s: the two opening talks did not play first" % name)
    for k in INV:
        offers = [i for i, e in enumerate(log) if e[0] == "inv" and e[1] == k]
        if len(offers) != (1 if policy[k] == "A" else 2): fail("%s: invitation %d offered %d times" % (name, k, len(offers))); continue
        if V[INV[k]] != (3 if policy[k] == "DD" else 1): fail("%s: IS#I2Inv%d ends at %d" % (name, k, V[INV[k]]))
        # (the fourth has no later invitation: its second offer comes one talk
        # delay after the first, which the raise checks above enforce)
        if k < 4 and len(offers) == 2 and not any(log[i][0] in ("talk", "inv") for i in range(offers[0] + 1, offers[1])):
            fail("%s: invitation %d was offered again before any other romance talk or invitation" % (name, k))
        # A second offer that comes after the next invitation was accepted uses
        # the reframed state (trigger IS#I2Inv(k+1) 1); otherwise the plain one.
        for i in offers[1:]:
            if k < 4 and log[i][6] != (log[i][5] == 1):
                fail("%s: second offer of invitation %d %s the reframed text (IS#I2Inv%d is %d)"
                     % (name, k, "lacks" if log[i][5] == 1 else "wrongly uses", k + 1, log[i][5]))
            if k < 4 and log[i][6]: reframed.add(k)
        st = [i for i, e in enumerate(log) if e[0] == "talk" and STAGE.get(e[1]) == k]
        if policy[k] == "DD":
            if st: fail("%s: stage %d talks played although invitation %d was declined twice" % (name, k, k))
        else:
            if [log[i][1] for i in st] != sorted(v for v in STAGE if STAGE[v] == k):
                fail("%s: stage %d talks did not all play in order" % (name, k))
            elif min(st) < offers[-1]: fail("%s: stage %d talks played before invitation %d was accepted" % (name, k, k))

reframed = set()
combos = list(itertools.product(("A", "DA", "DD"), repeat=4))
for c in combos:
    pol = dict(zip((1, 2, 3, 4), c))
    for faith, quest, chap in ((1, 10, 2), (2, 12, 5), (3, 13, 6)):
        V = dict(BASE, **{"IS#Faith": faith, "IS#I2Quest": quest, "Chapter": chap})
        log, err = run(V, pol)
        judge("answers %s (quest %d)" % ("/".join(c), quest), pol, V, log, err)
if reframed != {1, 2, 3}:
    fail("the reframed second offers were not all reached (got %s)" % sorted(reframed))
# A freeze at any point (a talk or an invitation waiting or ready) holds the
# romance until it is lifted, and nothing is lost.
for c in [("A",) * 4, ("DD",) * 4, ("DA", "A", "A", "A"), ("A", "DA", "A", "A"), ("A", "A", "DA", "A"),
          ("A", "A", "A", "DA"), ("DA", "DA", "DA", "DA"), ("DD", "DA", "DD", "DA")]:
    pol = dict(zip((1, 2, 3, 4), c))
    for at in range(0, 140):
        V = dict(BASE)
        log, err = run(V, pol, freeze_at=at)
        judge("answers %s, frozen at step %d" % ("/".join(c), at), pol, V, log, err)
# Stage 3 needs the quest resolved (IS#I2Quest 10, 12 or 13).
for q in (0, 3, 11):
    V = dict(BASE, **{"IS#I2Quest": q})
    log, err = run(V, dict.fromkeys(INV, "A"))
    if err or V[ROM] != 30 or V.get(INV[3], 0) != 0 or any(e[0] == "inv" and e[1] == 3 for e in log):
        fail("with IS#I2Quest %d the romance must wait before the third invitation (IS#I2Rom 30), got %d %s" % (q, V[ROM], err or ""))
# Turn-taking: while friendship talks can play, no two romance items in a row;
# a dormant romance (every invitation declined twice) leaves friendship going.
for c in (("A",) * 4, ("DD",) * 4):
    V = dict(BASE, **{"IS#I2Friend": 2, "IS#I2Quest": 10})
    log, err = run(V, dict(zip((1, 2, 3, 4), c)))
    seq = [e for e in log if e[0] in ("talk", "inv", "friend")]
    if err or V["IS#I2Friend"] != 20 or V[ROM] != DONE:
        fail("turn-taking (%s): friendship %d, romance %d %s" % (c[0], V["IS#I2Friend"], V[ROM], err or ""))
    for i in range(len(seq) - 1):
        if seq[i][0] != "friend" and seq[i + 1][0] != "friend" and any(e[0] == "friend" for e in seq[i + 2:]):
            fail("turn-taking (%s): two romance items in a row while friendship talks were left" % c[0]); break
# Turn release: with friendship talks 1-5 done (IS#I2Friend 10) and Aldren
# not yet met (IS#I2Quest < 3), no friendship talk can be raised, so the turn
# goes straight back to the romance; it must reach the quest gate (IS#I2Rom
# 30) with no friendship talk played and nothing left ready.
for q in (0, 1, 2):
    V = dict(BASE, **{"IS#I2Friend": 10, "IS#I2Quest": q})
    log, err = run(V, dict.fromkeys(INV, "A"))
    if err or V[ROM] != 30 or V["IS#I2Friend"] != 10 or any(e[0] == "friend" for e in log) \
            or [e[1] for e in log if e[0] == "talk"] != [1, 3, 9, 11, 13, 15, 23, 25, 27, 29]:
        fail("turn release (IS#I2Friend 10, IS#I2Quest %d): romance at %d, friendship %d %s"
             % (q, V[ROM], V["IS#I2Friend"], err or ""))
# The night together fades to black and back (as in Elara's romance), after
# the line that ends the scene, for every accept.
night = [s for s in S.values() if 'FadeToColor(' in ''.join(tr['act'] for tr in s['tr'])]
if len(night) != 1 or not all(x in night[0]['tr'][0]['act'] for x in ('SetInterrupt(FALSE)', 'FadeFromColor(', 'SetInterrupt(TRUE)')):
    fail("IS#I2J needs one night state ending in SetInterrupt(FALSE) FadeToColor ... FadeFromColor SetInterrupt(TRUE)")
else:
    into = [s['n'] for s in S.values() for tr in s['tr'] if tr['goto'] == night[0]['n']]
    if len(into) != 3: fail("the night fade state must follow all three accepts of the third invitation (got %d)" % len(into))
# Stage 2 after the night (the kiss accepted only at its second offer, after
# invitation 3 was accepted): talks 1 and 3 open with their late versions.
for v in (23, 27):
    es = [s for s in rom_entries if pos(ROM, v, s['trig'])]
    if len(es) != 2 or sum(pos(INV[3], 1, s['trig']) is not None for s in es) != 1 \
            or sum('!Global("%s","GLOBAL",1)' % INV[3] in s['trig'] for s in es) != 1:
        fail("stage 2 talk IS#I2Rom %d needs two opening states split on IS#I2Inv3 1" % v)
V = dict(BASE)
log, err = run(V, {1: "A", 2: "DA", 3: "A", 4: "A"})
if err or V[ROM] != DONE: fail("late kiss after the night: %s" % (err or V[ROM]))

# Another romance: one talk, once, changing only IS#I2RomOther; nothing ends.
for name, val in [(n, 2) for n in OTHERS] + [("ED#E2RomActive", 1)]:
    def hook(V, n, log, name=name, val=val):
        if n == 30: V[name] = val
    V = dict(BASE)
    log, err = run(V, dict.fromkeys(INV, "A"), hook=hook)
    judge("with %s %d" % (name, val), dict.fromkeys(INV, "A"), V, log, err)
    if sum(e[0] == "other" for e in log) != 1:
        fail("with %s %d the other-romance talk played %d times" % (name, val, sum(e[0] == "other" for e in log)))
V = dict(BASE, **{ACT: 4, ROM: DONE, "AerieRomanceActive": 2})
log, err = run(V, dict.fromkeys(INV, "A"))
if any(e[0] == "other" for e in log): fail("the other-romance talk plays for a dormant romance")

for b in bad[:40]:
    print("check: " + b)
if len(bad) > 40: print("check: ... and %d more" % (len(bad) - 40))
sys.exit(1 if bad else 0)
PY

# IS#ALDR is a neutral undead with his own script and dialogue; IS#MERC3 is a
# +3 mace usable only by IS#I2.
python3 -I "$REPO_DIR/tools/tests/cre.py" "$GAME_DIR/override/IS#ALDR.CRE" ea=128 general=4 script_name=IS#ALDR dialog=IS#ALDR \
  override_script=IS#ALDR small_portrait=IS#ALDRS large_portrait=IS#ALDRL >/dev/null ||
  { echo "check: IS#ALDR.CRE fields wrong (neutral undead, script/dialogue IS#ALDR, portraits IS#ALDRS/L)"; FAILED=1; }
# Aldren cannot be killed or removed before the choice: minimum HP 1 (208) and
# immunity (101) to charm, kill, slay, teleport, petrification, remove creature
# (168: Death Spell and banishing effects), Power Word: Kill, imprisonment,
# maze, disintegrate and control.
python3 -I - "$GAME_DIR/override/IS#ALDR.CRE" <<'PY' || { echo "check: IS#ALDR.CRE lacks minimum HP 1 or an immunity (opcode 101)"; FAILED=1; }
import struct, sys
c = open(sys.argv[1], "rb").read()
off, n = struct.unpack_from("<II", c, 0x2c4)
fx = [struct.unpack_from("<Iii", c, off + i * 0x108 + 8)[0:1] + struct.unpack_from("<ii", c, off + i * 0x108 + 0x14) for i in range(n)] if c[0x33] else []
imm = {p2 for op, p1, p2 in fx if op == 101}
sys.exit(0 if (208, 1, 0) in [(op, p1, p2) for op, p1, p2 in fx] and imm >= {5, 13, 55, 124, 134, 168, 209, 211, 213, 238, 241} else 1)
PY
python3 -I "$REPO_DIR/tools/tests/cre.py" "$GAME_DIR/override/IS#NECR.CRE" script_name=IS#NECR dialog=IS#NECR \
  override_script=IS#NECR small_portrait=IS#NECRS large_portrait=IS#NECRL >/dev/null || { echo "check: IS#NECR.CRE fields wrong"; FAILED=1; }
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
# dev-install.sh installs component 2 (ToB) as well, which appends the ToB
# columns (checked by tob-checks.sh); the SoA columns come first either way.
[ "$(cut -d' ' -f1-4 "$WORK/pd.row" | sed 's/ *$//')" = "IS#I2 IS#I2P IS#I2J IS#I2D" ] || { echo "check: PDIALOG.2DA row does not start IS#I2 IS#I2P IS#I2J IS#I2D"; FAILED=1; }
/usr/bin/grep -E '^IS#I2[[:space:]]' "$WORK/out/INTERDIA.2DA" | tr -d '\r' | tr -s ' \t' '  ' > "$WORK/id.row"
[ "$(cut -d' ' -f1-2 "$WORK/id.row" | sed 's/ *$//')" = "IS#I2 IS#I2B" ] || { echo "check: INTERDIA.2DA row does not start IS#I2 IS#I2B"; FAILED=1; }

# Banters (bg2/dlg/banters.d, elara.d) and interjections (interjections.d).
# Decompile Isolde's banter file, Elara's (ED#E2B, patched only because the
# BG2:EE test game has ED_Elara installed), the nine vanilla banter files and
# the eight interjection targets.
BANTER_DLGS="IS#I2B ED#E2B BKELDOR BJAHEIR BMINSC BIMOEN2 BAERIE BANOMEN BVICONI BEDWIN BKORGAN"
IJ_DLGS="BODHI GAAL PPIRENI2 LASSAL BODHI2 KAMIR BHCRYPT HLKANG GAELAN ARAN PPIRENI1 PPSAEM UDSILVER UDPHAE01 UDARDUL SUELHAN SUELLE UHMAY01 SHAGHO02 KPCAPT01 FUAGNON INSPECT TRSKIN01 FIRKRA01 SAHKNG01 LESTER SCSAIN HMELVIN"
for f in $BANTER_DLGS $IJ_DLGS; do
  cp "$GAME_DIR/override/$f.DLG" "$WORK/out/" 2>/dev/null || { echo "check: override/$f.DLG missing"; FAILED=1; continue; }
  (cd "$WORK" && "$WEIDU" --use-lang en_US --out out --no-exit-pause "out/$f.DLG" >/dev/null 2>&1 </dev/null)
  [ -s "$WORK/out/$f.d" ] || { echo "check: could not decompile $f.DLG"; FAILED=1; }
done
python3 -I - "$WORK/out" <<'PY' || FAILED=1
import os, re, sys
out = sys.argv[1]
bad = []
def fail(m): bad.append(m)
def states(name):
    """Top-level (triggered) states of a decompiled DLG: [(trigger, body)]."""
    p = os.path.join(out, name + ".d")
    if not os.path.exists(p): return None
    t = open(p, encoding="latin-1").read()
    res = []
    for m in re.finditer(r'^IF (?:WEIGHT #-?\d+ )?~(.*?)~ THEN BEGIN \d+.*?^END$', t, re.S | re.M):
        res.append((m.group(1), m.group(0)))
    return res
def text(name):
    p = os.path.join(out, name + ".d")
    return open(p, encoding="latin-1").read() if os.path.exists(p) else ""

# Vanilla banters: (global suffix, opener's file, partner's script name). Each
# plays once: its opening state needs the partner able to talk and seen, and
# IS#I2B<Name> 0; the opening line sets it to 1, and nothing else sets it.
VANILLA = [("Keldorn", "BKELDOR", "IS#I2"), ("Jaheira", "IS#I2B", "Jaheira"),
           ("Minsc", "BMINSC", "IS#I2"), ("Imoen", "BIMOEN2", "IS#I2"),
           ("Aerie", "IS#I2B", "Aerie"), ("Anomen", "BANOMEN", "IS#I2"),
           ("Viconia", "BVICONI", "IS#I2"), ("Edwin", "BEDWIN", "IS#I2"),
           ("Korgan", "IS#I2B", "Korgan")]
alltext = "".join(text(n) for n in "IS#I2B ED#E2B BKELDOR BJAHEIR BMINSC BIMOEN2 BAERIE BANOMEN BVICONI BEDWIN BKORGAN".split())
# Anomen has two openings (squire; knight or failed), one global between them.
OPENINGS = {"Anomen": 2}
for name, f, partner in VANILLA:
    g = 'Global("IS#I2B%s","GLOBAL",0)' % name
    st = [s for s in (states(f) or []) if g in s[0]]
    want = OPENINGS.get(name, 1)
    if len(st) != want:
        fail("%s needs exactly %d opening state(s) guarded by %s (got %d)" % (f, want, g, len(st))); continue
    for trig, body in st:
        for need in ('InParty("%s")' % partner, 'IsValidForPartyDialogue("%s")' % partner, 'See("%s")' % partner):
            if need not in trig: fail("%s banter %s: trigger lacks %s" % (f, name, need))
        if 'SetGlobal("IS#I2B%s","GLOBAL",1)' % name not in body:
            fail("%s banter %s: the opening line does not set IS#I2B%s to 1" % (f, name, name))
    # (a CHAIN whose next line is conditional repeats the opening action on
    # each of its transitions, so count outside the opening states)
    n = alltext.count('SetGlobal("IS#I2B%s","GLOBAL",1)' % name) - sum(b.count('SetGlobal("IS#I2B%s","GLOBAL",1)' % name) for t, b in st)
    if n != 0: fail("IS#I2B%s is set %d times outside its opening state(s)" % (name, n))
an = [t for t, b in (states("BANOMEN") or []) if 'Global("IS#I2BAnomen","GLOBAL",0)' in t]
if len(an) == 2 and not (any('Global("AnomenIsKnight","GLOBAL",0)' in t and '!Global("AnomenIsNotKnight","GLOBAL",1)' in t for t in an)
                         and any('Global("AnomenIsKnight","GLOBAL",1)' in t and 'Global("AnomenIsNotKnight","GLOBAL",1)' in t and 'OR(2)' in t for t in an)):
    fail("the Anomen banter openings must split on AnomenIsKnight 0 (squire) and AnomenIsKnight 1 / AnomenIsNotKnight 1")
# Keldorn's middle lines split on the quest: searching (< 3), Aldren found
# (3-9), resolved (>= 10).
kel = text("BKELDOR") + text("IS#I2B")   # (conditions sit on the previous speaker's transitions)
for g in ('GlobalLT("IS#I2Quest","GLOBAL",3)', 'GlobalGT("IS#I2Quest","GLOBAL",2)', 'GlobalLT("IS#I2Quest","GLOBAL",10)', 'GlobalGT("IS#I2Quest","GLOBAL",9)'):
    if g not in kel: fail("the Keldorn banter does not branch on %s" % g)
# Imoen and Jaheira: one line each for players who met her in BG1 (IS#I2Reunion 1)
# and for those who did not.
# (CHAIN puts each condition on the transition into the line, so it sits in
# the previous speaker's file: Imoen's in BIMOEN2, Jaheira's in IS#I2B.)
for name, where in (("Imoen", "BIMOEN2"), ("Jaheira", "IS#I2B")):
    t = text(where)
    if t.count('!Global("IS#I2Reunion","GLOBAL",1)') < 1 or len(re.findall(r'(?<!!)Global\("IS#I2Reunion","GLOBAL",1\)', t)) < 1:
        fail("the %s banter has no line for each of IS#I2Reunion 1 and not 1 (in %s)" % (name, where))

# Elara: ten banters in order, alternating who opens: Isolde (IS#I2B) at
# IS#I2BElara 0, 2, 4, 6, 8 and Elara (ED#E2B) at 1, 3, 5, 7, 9. Each needs the
# real-time timer expired and the other one able to talk, and its opening
# line raises the counter and restarts the timer.
for k in range(10):
    f, partner = ("IS#I2B", "ED#E2") if k % 2 == 0 else ("ED#E2B", "IS#I2")
    g = 'Global("IS#I2BElara","GLOBAL",%d)' % k
    st = [s for s in (states(f) or []) if g in s[0]]
    if len(st) != 1:
        fail("Elara banter %d: %s needs exactly one opening state guarded by %s (got %d)" % (k + 1, f, g, len(st))); continue
    trig, body = st[0]
    for need in ('IsValidForPartyDialogue("%s")' % partner, 'See("%s")' % partner,
                 'RealGlobalTimerExpired("IS#I2BElaraTimer","GLOBAL")'):
        if need not in trig: fail("Elara banter %d: trigger lacks %s" % (k + 1, need))
    if 'IncrementGlobal("IS#I2BElara","GLOBAL",1)' not in body or 'RealSetGlobalTimer("IS#I2BElaraTimer","GLOBAL",' not in body:
        fail("Elara banter %d: the opening line does not raise IS#I2BElara and restart IS#I2BElaraTimer" % (k + 1))
n = alltext.count('IncrementGlobal("IS#I2BElara","GLOBAL",1)')
if n != 10: fail("IS#I2BElara is raised %d times, expected 10 (once per banter)" % n)
# Banters 9 and 10 (the friendship after the track's first eight) never play
# while both romances with the player are active, and 9 waits for Chapter 5.
for k in (8, 9):
    f = "IS#I2B" if k % 2 == 0 else "ED#E2B"
    g = 'Global("IS#I2BElara","GLOBAL",%d)' % k
    st = [s for s in (states(f) or []) if g in s[0]]
    if len(st) != 1: continue
    for need in ('OR(2)', '!Global("IS#I2RomActive","GLOBAL",1)', '!Global("ED#E2RomActive","GLOBAL",1)'):
        if need not in st[0][0]: fail("Elara banter %d: trigger lacks %s (not while both romances are active)" % (k + 1, need))
    if k == 8 and 'GlobalGT("Chapter","GLOBAL",4)' not in st[0][0]:
        fail("Elara banter 9: trigger lacks GlobalGT(Chapter, 4)")
# The Elara banters never touch a joined-talk track.
for k in ("IS#I2Friend", "IS#I2Rom\"", "IS#I2After", "IS#I2TalkTimer"):
    if k in text("ED#E2B") or k in text("IS#I2B"):
        fail("a banter file touches the joined-talk global %s" % k.strip('"'))

# Interjections IS#I2I1-8: each in exactly one vanilla state, firing once
# while she can talk, into her joined dialogue IS#I2J.
IJ = {1: "BODHI", 2: "GAAL", 3: "PPIRENI2", 4: "LASSAL", 5: "BODHI2", 6: "KAMIR", 7: "BHCRYPT", 8: "HLKANG"}
ijtext = {f: text(f) for f in IJ.values()}
for n, f in IJ.items():
    g = "IS#I2I%d" % n
    where = [x for x, t in ijtext.items() if 'Global("%s","GLOBAL",0)' % g in t]
    if where != [f]: fail("%s must be checked in %s only (found in %s)" % (g, f, where or "none")); continue
    m = re.search(r'IF ~([^~]*Global\("%s","GLOBAL",0\)[^~]*)~ THEN DO ~([^~]*)~ EXTERN ~IS#I2J~ \d+' % g, ijtext[f])
    if not m: fail("%s: no transition from %s into IS#I2J" % (g, f)); continue
    if 'IsValidForPartyDialogue("IS#I2")' not in m.group(1): fail("%s: transition does not check IsValidForPartyDialogue(\"IS#I2\")" % g)
    if 'SetGlobal("%s","GLOBAL",1)' % g not in m.group(2): fail("%s: transition does not set %s to 1" % (g, g))

for b in bad: print("check: " + b)
sys.exit(1 if bad else 0)
PY

# The SoA interjections IS#I2I9-29: main plot and side quests (soa-ict-gate.py).
python3 -I "$REPO_DIR/tools/tests/soa-ict-gate.py" "$WORK/out" "$REPO_DIR/IS_Isolde/tra/english/bg2_interjections.tra" || FAILED=1

# --- Romance jokes (joke-gate.py) -------------------------------------------
python3 -I "$REPO_DIR/tools/tests/joke-gate.py" dlg "$WORK/out/IS#I2J.d" "$REPO_DIR/IS_Isolde/tra/english/bg2_jokes.tra" 1 || FAILED=1
python3 -I "$REPO_DIR/tools/tests/joke-gate.py" baf "$WORK/out/IS#I2.baf" soa || FAILED=1

# --- Elara-Isolde rivalry (rivals-gate.py) ----------------------------------
python3 -I "$REPO_DIR/tools/tests/rivals-gate.py" dlg-soa "$WORK/out/IS#I2B.d" "$WORK/out/ED#E2B.d" || FAILED=1

# --- Life-arc counter IS#Arc: the SoA floors 20, 30, 40 in IS#I2.BCS. Chapters
# are SoA's own here (is_ch_n = n). The ToB floor (50) is in IS#I225 only.
. "$REPO_DIR/tools/tests/arc-gate.sh"
arc_floor "$WORK/out/IS#I2.baf" 20 'GlobalGT("Chapter","GLOBAL",1)' || FAILED=1
arc_floor "$WORK/out/IS#I2.baf" 30 'GlobalGT("Chapter","GLOBAL",3)' 'GlobalGT("IS#Arc","GLOBAL",22)' || FAILED=1
arc_floor "$WORK/out/IS#I2.baf" 40 'GlobalGT("Chapter","GLOBAL",5)' 'GlobalGT("IS#Arc","GLOBAL",31)' || FAILED=1
arc_no_set "$WORK/out/IS#I2.baf" 50 || FAILED=1
arc_no_set "$WORK/out/IS#I2.baf" 10 || FAILED=1

for f in BVALYGA BNALIA BCERND BMAZZY BHAERDA BJAN; do
  cp "$GAME_DIR/override/$f.DLG" "$WORK/out/" 2>/dev/null || { echo "check: override/$f.DLG missing"; FAILED=1; continue; }
  (cd "$WORK" && "$WEIDU" --use-lang en_US --out out --no-exit-pause "out/$f.DLG" >/dev/null 2>&1 </dev/null)
  [ -s "$WORK/out/$f.d" ] || { echo "check: could not decompile $f.DLG"; FAILED=1; }
done
arc_min_gate "$WORK/out/IS#I2B.d" 20 || FAILED=1
arc_open_free "$WORK/out/IS#I2B.d" || FAILED=1
arc_player_states "$WORK/out/IS#I2B.d" 20 3 'IsValidForPartyDialogue("IS#I2")' 'See("IS#I2")' '!StateCheck("IS#I2",STATE_SLEEPING)' 'CombatCounter(0)' '!See([ENEMY])' 'RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")' || FAILED=1
arc_player_states "$WORK/out/IS#I2B.d" 30 2 'IsValidForPartyDialogue("IS#I2")' 'See("IS#I2")' '!StateCheck("IS#I2",STATE_SLEEPING)' 'CombatCounter(0)' '!See([ENEMY])' 'RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")' || FAILED=1
arc_timer "$WORK/out/IS#I2B.d" 20 3 || FAILED=1
arc_timer "$WORK/out/IS#I2B.d" 30 2 || FAILED=1
arc_player_states "$WORK/out/IS#I2B.d" 40 2 'IsValidForPartyDialogue("IS#I2")' 'See("IS#I2")' '!StateCheck("IS#I2",STATE_SLEEPING)' 'CombatCounter(0)' '!See([ENEMY])' 'RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")' || FAILED=1
arc_timer "$WORK/out/IS#I2B.d" 40 2 || FAILED=1
for f in BKELDOR BVALYGA BNALIA BANOMEN BCERND BMAZZY BHAERDA BJAN BMINSC BAERIE; do arc_min_gate "$WORK/out/$f.d" 20 || FAILED=1; done
(ACB_SOA=1; ACB_DV=IS#I2; export ACB_SOA ACB_DV; arc_companion_banters 39 "$WORK/out/BHAERDA.d" Haerdalis 1 "$WORK/out/BJAN.d" Jan 1 "$WORK/out/BMINSC.d" Minsc 2 "$WORK/out/BVALYGA.d" Valygar 2 "$WORK/out/BAERIE.d" Aerie 1) || FAILED=1
(ACB_SOA=1; ACB_DV=IS#I2; export ACB_SOA ACB_DV; arc_companion_banters 19 "$WORK/out/BKELDOR.d" Keldorn 1 "$WORK/out/BVALYGA.d" Valygar 1 "$WORK/out/BNALIA.d" Nalia 1) || FAILED=1
arc_unique_globals "$WORK/out" || FAILED=1
(ACB_SOA=1; ACB_DV=IS#I2; export ACB_SOA ACB_DV; arc_companion_banters 29 "$WORK/out/BANOMEN.d" Anomen 1 "$WORK/out/BCERND.d" Cernd 1 "$WORK/out/BMAZZY.d" Mazzy 1) || FAILED=1
arc_soa_text "$REPO_DIR/IS_Isolde/tra/english/bg2_arc.tra" || FAILED=1

[ "$FAILED" = 0 ] && echo "bg2-checks: ok"
exit $FAILED
