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

# --- Talk engine, carry-over and friendship talks (IS#I225.BCS, IS#I25J) -----
# Static checks on the decompiled script and dialogue, then a simulation: the
# decompiled IS#I225.BCS runs block by block (first true block wins; Continue()
# blocks run and the scan goes on; the talk timer always expired) and every
# dialogue it starts is played through the decompiled IS#I25J. The simulation
# covers the carry-over combinations of the SoA counters (IS#I2Friend,
# IS#I2Rom, IS#I2After left odd or even, the reconciliation and freeze
# states, the romance state and turn, the quest and faith outcomes) and fails
# on any state where a counter stays odd and no talk can start.
python3 -I - "$WORK/out" <<'PY' || FAILED=1
import re, sys, os, itertools
d = sys.argv[1]
rd = lambda f: open(os.path.join(d, f), encoding="latin-1").read()
baf, dlg_raw = rd("IS#I225.baf"), rd("IS#I25J.d")
dlg = re.sub(r'/\*.*?\*/', '', dlg_raw, flags=re.S)
bad = []
def fail(m):
    if m not in bad: bad.append(m)

FR, TIMER_NAME, START = "IS#I25Friend", "IS#I25Timer", "IS#I2TobStart"
TIMER = 'RealSetGlobalTimer("%s","GLOBAL",' % TIMER_NAME
SAFE = ['InParty(Myself)', 'IsValidForPartyDialogue(Myself)', 'IsValidForPartyDialogue(Player1)', 'CombatCounter(0)', '!See([ENEMY])']
# Every ToB track that exists now, and the SoA counters the carry-over checks:
# their "talk ready" values. Later tasks add their tracks here.
READY = {
    FR: list(range(1, 14, 2)),
    "IS#I2Friend": list(range(1, 20, 2)),
    "IS#I2Rom": list(range(1, 60, 2)),
    "IS#I2After": [1, 3, 5],
}
SOA_ODD = ("IS#I2Friend", "IS#I2Rom", "IS#I2After")

def parse(s):
    return [(n == '!', f, [x.strip().strip('"') for x in a.split(',')] if a.strip() else [])
            for n, f, a in re.findall(r'(!?)(\w+)\(([^()]*)\)', s)]
def ev1(t, V, ctx):
    neg, f, a = t
    g = lambda n: V.get(n, 0)
    if f == 'Global': r = g(a[0]) == int(a[2])
    elif f == 'GlobalGT': r = g(a[0]) > int(a[2])
    elif f == 'GlobalLT': r = g(a[0]) < int(a[2])
    elif f == 'InParty': r = ctx.get('party', True)
    elif f in ('IsValidForPartyDialogue', 'RealGlobalTimerExpired', 'True'): r = True
    elif f == 'CombatCounter': r = a == ['0']
    elif f == 'PartyRested': r = ctx.get('rest', False)
    else: r = False                                  # See, HasItem, AreaCheck, ...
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
pos = lambda name, val, t: re.search(r'(?<![!tT])Global\("%s","GLOBAL",%d\)' % (name, val), t)

blocks = [(trig, parse(trig), act) for trig, act in re.findall(r'^IF\n(.*?)^THEN\n(.*?)^END', baf, re.S | re.M)]
S = {}
for trig, num, body in re.findall(r'^IF (?:WEIGHT #-?\d+ )?~(.*?)~ THEN BEGIN (\d+)[^\n]*\n(.*?)^END', dlg, re.S | re.M):
    trs = []
    for tt, rest in re.findall(r'^  IF ~(.*?)~ THEN(.*?)(?=^  IF ~|\Z)', body, re.S | re.M):
        a = re.search(r'DO ~(.*?)~', rest, re.S)
        g = re.search(r'GOTO (\d+)', rest)
        trs.append({'trig': tt, 't': parse(tt), 'reply': 'REPLY #' in rest, 'act': a.group(1) if a else '',
                    'goto': int(g.group(1)) if g else None, 'exit': 'EXIT' in rest})
    S[int(num)] = {'trig': trig, 't': parse(trig), 'tr': trs, 'n': int(num), 'body': body}
RAW = {int(n): body for n, body in re.findall(r'THEN BEGIN (\d+)[^\n]*\n(.*?)^END', dlg_raw, re.S | re.M)}
entries = [s for s in S.values() if s['trig'].strip()]

# --- Friendship talks: 7 talks on IS#I25Friend 1,3,...,13 ---------------------
talk_entries = {}
for i, v in enumerate(READY[FR], 1):
    e = [s for s in entries if pos(FR, v, s['trig'])]
    talk_entries[v] = e
    if not e:
        fail("IS#I25J has no entry state for friendship talk %d (IS#I25Friend %d)" % (i, v)); continue
    for s in e:
        reps = [tr for tr in s['tr'] if tr['reply']]
        if len(reps) < 2 or len(reps) != len(s['tr']):
            fail("friendship talk %d entry state needs player replies only (at least two)" % i)
        for tr in reps:
            if 'IncrementGlobal("%s","GLOBAL",1)' % FR not in tr['act'] or TIMER not in tr['act'] \
                    or 'SetGlobal("IS#I2RomTurn","GLOBAL",0)' not in tr['act']:
                fail("a reply of friendship talk %d does not raise IS#I25Friend, restart IS#I25Timer and set IS#I2RomTurn 0" % i)
# Talk 1: two exclusive openings, the unresolved one with her Aldren line.
UNRES = ['GlobalLT("IS#I2Quest","GLOBAL",10)', 'Global("IS#I2Quest","GLOBAL",11)', 'OR(2)']
RES = ['!GlobalLT("IS#I2Quest","GLOBAL",10)', '!Global("IS#I2Quest","GLOBAL",11)']
t1 = talk_entries.get(1, [])
un = [s for s in t1 if all(x in s['trig'] for x in UNRES) and not any(x in s['trig'] for x in RES)]
rs = [s for s in t1 if all(x in s['trig'] for x in RES)]
if len(t1) != 2 or len(un) != 1 or len(rs) != 1:
    fail("talk 1 needs two openings: one for an unresolved quest (IS#I2Quest < 10 or 11), one for a resolved one")
elif 'Athkatla' not in RAW[un[0]['n']] or 'Athkatla' in RAW[rs[0]['n']]:
    fail("only the unresolved opening of talk 1 has her line that Aldren still waits in Athkatla")
# Talk 1: the romance-opening reply, only while IS#I2RomActive 0, leads to a
# stub state that sets nothing and ends (Task 4 fills it).
for s in t1:
    rom = [tr for tr in s['tr'] if tr['reply'] and 'IS#I2RomActive' in tr['trig']]
    if len(rom) != 1 or not re.fullmatch(r'\s*Global\("IS#I2RomActive","GLOBAL",0\)\s*', rom[0]['trig']):
        fail("each opening of talk 1 needs one romance-opening reply gated on IS#I2RomActive 0 only"); continue
    st = S.get(rom[0]['goto'])
    if not st or st['trig'].strip() or len(st['tr']) != 1 or st['tr'][0]['act'] or not st['tr'][0]['exit'] \
            or st['tr'][0]['reply'] or st['tr'][0]['trig'].strip():
        fail("the romance-opening reply of talk 1 must lead to a stub state that sets nothing and exits")
# Talk 3 reacts to IS#Faith 0, 1, 2 and 3; talk 5 to every quest outcome.
for v, conds, what in ((5, ['Global("IS#Faith","GLOBAL",0)', 'Global("IS#Faith","GLOBAL",1)',
                            'Global("IS#Faith","GLOBAL",2)', 'GlobalGT("IS#Faith","GLOBAL",2)'], "IS#Faith"),
                       (9, ['GlobalLT("IS#I2Quest","GLOBAL",3)', 'Global("IS#I2Quest","GLOBAL",10)',
                            'Global("IS#I2Quest","GLOBAL",11)', 'Global("IS#I2Quest","GLOBAL",12)',
                            'GlobalGT("IS#I2Quest","GLOBAL",12)'], "IS#I2Quest")):
    seen, todo, txt = set(), [s['n'] for s in talk_entries.get(v, [])], ""
    while todo:
        n = todo.pop()
        if n in seen or n not in S: continue
        seen.add(n)
        txt += S[n]['body']
        todo += [tr['goto'] for tr in S[n]['tr'] if tr['goto'] is not None]
    for c in conds:
        if c not in txt:
            fail("friendship talk %d does not branch on %s" % ((v + 1) // 2, c))

# --- Scheduler ----------------------------------------------------------------
carry = [(t, a) for t, p, a in blocks if 'Global("%s","GLOBAL",0)' % START in t]
if not carry or not any('SetGlobal("%s","GLOBAL",1)' % START in a for t, a in carry):
    fail("no carry-over block guarded by IS#I2TobStart 0 that sets it to 1")
for t, p, a in blocks:
    if 'SetGlobal("%s","GLOBAL",1)' % START in a and 'Global("%s","GLOBAL",0)' % START not in t:
        fail("IS#I2TobStart is set outside a block guarded by IS#I2TobStart 0")
    touches = [x for x in SOA_ODD + ("IS#I25Recon",) if re.search(r'(Set|Increment)Global\("%s"' % x, a)]
    if touches and 'Global("%s","GLOBAL",0)' % START not in t:
        fail("a block changing %s is not part of the carry-over (IS#I2TobStart 0)" % "/".join(touches))
    if re.search(r'(Set|Increment)Global\("IS#I2RomOther"', a):
        fail("IS#I225.BCS changes IS#I2RomOther")
last_carry = max((i for i, (t, p, a) in enumerate(blocks) if 'Global("%s","GLOBAL",0)' % START in t), default=-1)
if last_carry >= 0 and 'SetGlobal("%s","GLOBAL",1)' % START not in blocks[last_carry][2]:
    fail("the carry-over block setting IS#I2TobStart 1 must come after the other carry-over blocks")
# Raise blocks: outside the carry-over, a block that makes a track ready.
raisers = 0
for t, p, a in blocks:
    if 'Global("%s","GLOBAL",0)' % START in t: continue
    raised = set()
    for k, vals in READY.items():
        if re.search(r'IncrementGlobal\("%s","GLOBAL",1\)' % k, a): raised.add(k)
        for v in re.findall(r'SetGlobal\("%s","GLOBAL",(\d+)\)' % k, a):
            if int(v) in vals: raised.add(k)
    if not raised: continue
    raisers += 1
    name = "/".join(sorted(raised))
    if 'RealGlobalTimerExpired("%s","GLOBAL")' % TIMER_NAME not in t:
        fail("a block raising %s does not wait for IS#I25Timer" % name)
    if 'InParty(Myself)' not in t:
        fail("a block raising %s does not require InParty(Myself)" % name)
    for k, vals in READY.items():
        if k in raised: continue
        missing = [v for v in vals if '!Global("%s","GLOBAL",%d)' % (k, v) not in t]
        if missing:
            fail("a block raising %s does not require %s even (missing %s)" % (name, k, missing[:4]))
if raisers < 3:
    fail("IS#I225.BCS has fewer than three raise blocks (friendship talks 1-3, 4-5, 6-7)")
fr = [t for t, p, a in blocks if re.search(r'IncrementGlobal\("%s","GLOBAL",1\)' % FR, a)]
waits = lambda t: {int(v) for v in re.findall(r'(?<!!)Global\("%s","GLOBAL",(\d+)\)' % FR, t)}
for vals, gate, what in (({0, 2, 4}, None, "talks 1-3 without a chapter gate"),
                         ({6, 8}, 'GlobalGT("Chapter","GLOBAL",8)', "talks 4-5 gated on Chapter >= 9"),
                         ({10, 12}, 'GlobalGT("Chapter","GLOBAL",9)', "talks 6-7 gated on Chapter >= 10")):
    m = [t for t in fr if waits(t) == vals]
    if len(m) != 1 or (gate is None and 'Chapter' in m[0]) or (gate and gate not in m[0]):
        fail("no single friendship raise block for %s" % what)
start = [t for t, p, a in blocks if re.search(r'StartDialog(ue)?NoSet\(Player1\)', a) and FR in t]
if not any(all(n in t for n in SAFE) and all(pos(FR, v, t) for v in READY[FR]) for t in start):
    fail("no block starts a ready friendship talk (IS#I25Friend odd) under the party-dialogue conditions")
if not re.search(r'Global\("IS#I25TimerOn","GLOBAL",0\).*?THEN.*?RealSetGlobalTimer\("IS#I25Timer","GLOBAL",[^)]+\)', baf, re.S):
    fail("IS#I225.BCS never starts the first IS#I25Timer")
if not any('PartyRested()' in t and 'SetGlobal("IS#I2Rested","GLOBAL",1)' in a for t, p, a in blocks):
    fail("IS#I225.BCS never records a rest (PartyRested -> IS#I2Rested 1)")
if not any('Global("IS#I2RomTurn","GLOBAL",1)' in t and 'SetGlobal("IS#I2RomTurn","GLOBAL",0)' in a
           and 'Global("%s","GLOBAL",14)' % FR in t for t, p, a in blocks):
    fail("IS#I225.BCS never gives the turn back to the romance once the friendship talks are done")

# --- Simulation ---------------------------------------------------------------
def talk(V, log, pick):
    es = [s for s in entries if ev(s['t'], V, {})]
    if len(es) != 1:
        return "a talk was started with %d matching IS#I25J states (IS#I25Friend %d)" % (len(es), V.get(FR, 0))
    st = es[0]
    if not pos(FR, V.get(FR, 0), st['trig']):
        return "a talk started that is not the ready friendship talk"
    log.append(("friend", V[FR], V["Chapter"], st['n']))
    reps = [tr for tr in st['tr'] if tr['reply'] and ev(tr['t'], V, {})]
    if not reps: return "IS#I25J state %d has no reply" % st['n']
    tr, depth = reps[pick % len(reps)], 0
    while True:
        run_actions(tr['act'], V)
        if tr['goto'] is None: break
        depth += 1
        if depth > 20: return "IS#I25J talk loops"
        nxt = S[tr['goto']]
        rr = [x for x in nxt['tr'] if x['reply'] and ev(x['t'], V, {})]
        if rr: tr = rr[pick % len(rr)]; continue
        tt = [x for x in nxt['tr'] if ev(x['t'], V, {})]
        if len(tt) != 1: return "IS#I25J state %d has %d true transitions" % (nxt['n'], len(tt))
        tr = tt[0]
    return None
def run(V, pick, away=None, limit=600):
    log, steps = [], 0
    for n in range(limit):
        party = not (away and away[0] <= n < away[1])
        ctx = {'party': party}
        fired = None
        for t, p, a in blocks:
            if ev(p, V, ctx):
                if 'Continue()' in a:
                    run_actions(a, V); continue
                fired = a; break
        if fired is None:
            if not party: continue
            if V["Chapter"] < 10:
                V["Chapter"] += 1; continue
            return log, None
        if not party and re.search(r'StartDialog(ue)?NoSet', fired):
            return log, "a talk started while she was out of the party"
        before = dict(V)
        run_actions(fired, V)
        if re.search(r'StartDialog(ue)?NoSet\(Player1\)', fired):
            err = talk(V, log, pick)
            if err: return log, err
        elif V == before:
            return log, "a block fired without changing anything (IS#I25Friend %d)" % V.get(FR, 0)
    return log, "the script never settled"

RECON = [(0, 0, 0), (1, 1, 1), (2, 1, 1), (1, 0, 1), (2, 0, 1), (3, 0, 1)]  # IS#I2Recon, IS#I2RomFreeze, IS#I2Against
QUEST = [0, 5, 10, 11, 12, 13]
combos = list(itertools.product([0, 7, 19, 20], [0, 13, 30, 59, 62], [0, 3, 5, 6], RECON, [0, 1, 4], [0, 1], [0, 2]))
for i, (f, r, af, (rc, fz, ag), act, turn, oth) in enumerate(combos):
    V = {"IS#I2Friend": f, "IS#I2Rom": r, "IS#I2After": af, "IS#I2Recon": rc, "IS#I2RomFreeze": fz, "IS#I2Against": ag,
         "IS#I2RomActive": act, "IS#I2RomTurn": turn, "IS#I2RomOther": oth, "IS#I2Quest": QUEST[i % len(QUEST)],
         "IS#Faith": i % 4, "Chapter": 8, "IS#I2Summoned": 2, "IS#I2Met": 1}
    init = dict(V)
    away = (40, 60) if i % 7 == 0 else None
    log, err = run(V, i, away)
    name = "carry-over %s" % {k: init[k] for k in ("IS#I2Friend", "IS#I2Rom", "IS#I2After", "IS#I2Recon", "IS#I2RomFreeze",
                                                    "IS#I2RomActive", "IS#I2RomTurn", "IS#I2Quest")}
    if err: fail("%s: %s" % (name, err)); continue
    stuck = [k for k in READY if V.get(k, 0) % 2]
    if stuck: fail("%s: ends with %s odd and no talk can start" % (name, stuck)); continue
    if V.get(START) != 1: fail("%s: IS#I2TobStart is not 1" % name)
    if V.get(FR) != 14: fail("%s: ends at IS#I25Friend %d, not 14" % (name, V.get(FR, 0)))
    for k in SOA_ODD:
        if V[k] != init[k] + init[k] % 2: fail("%s: %s went from %d to %d, not to the next even value" % (name, k, init[k], V[k]))
    if V["IS#I2RomOther"] != init["IS#I2RomOther"]: fail("%s: IS#I2RomOther changed" % name)
    want = 1 if init["IS#I2Recon"] in (1, 2) and init["IS#I2RomFreeze"] == 1 else 0
    if V.get("IS#I25Recon", 0) != want: fail("%s: IS#I25Recon is %d, expected %d" % (name, V.get("IS#I25Recon", 0), want))
    if V["IS#I2RomTurn"] != 0: fail("%s: IS#I2RomTurn left at 1 after the last friendship talk" % name)
    seq = [e[1] for e in log]
    if seq != READY[FR]: fail("%s: friendship talks played %s, not 1,3,...,13 once each in order" % (name, seq))
    for e in log:
        if (e[1] in (7, 9) and e[2] < 9) or (e[1] in (11, 13) and e[2] < 10):
            fail("%s: friendship talk %d played in Chapter %d" % (name, (e[1] + 1) // 2, e[2]))
print("tob simulator: %d carry-over combinations" % len(combos))
# Every quest outcome and faith reaches a single path through every talk, and
# talk 1's unresolved opening plays exactly when the quest is unresolved.
for q in range(0, 14):
    for fa in range(0, 4):
        for pick in range(4):
            V = {"IS#I2Quest": q, "IS#Faith": fa, "Chapter": 8, "IS#I2Summoned": 2}
            log, err = run(V, pick)
            if err: fail("quest %d, faith %d: %s" % (q, fa, err)); continue
            first = [e for e in log if e[1] == 1]
            if first and (first[0][3] == un[0]['n'] if un else False) != (q < 10 or q == 11):
                fail("quest %d: talk 1 used the wrong opening" % q)

for b in bad[:40]:
    print("check: " + b)
if len(bad) > 40: print("check: ... and %d more" % (len(bad) - 40))
sys.exit(1 if bad else 0)
PY

exit $FAILED
