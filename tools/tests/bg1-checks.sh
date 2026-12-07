#!/bin/sh
# Structural checks of the installed BG:EE component, run by check-install.sh
# while the mod is installed:
#
#   tools/tests/check-install.sh GAME_DIR tools/tests/bg1-files.txt tools/tests/bg1-checks.sh
#
# Decompiles Isolde's override script and the dialogues of "The Body Trade"
# (lib/bodytrade.tpa) from GAME_DIR/override into a temporary folder (the game
# folder is only read) and asserts the pieces the quest relies on. Exit 0 =
# pass; otherwise prints "check: <reason>" lines and exits 1. Later tasks add
# assertions as they add steps.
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

# Repo-side checks first: they need no install.
# Mid-game install: the quest adds no area file and patches no area script
# (AR4800.BCS is Isolde's own spawn, from before the quest).
python3 -I - "$REPO_DIR" <<'PY' || FAILED=1
import re, sys, os, glob
repo = sys.argv[1]
bad = []
files = [l.strip() for l in open(os.path.join(repo, "tools/tests/bg1-files.txt")) if l.strip() and not l.startswith("#")]
for f in files:
    if f.upper().endswith(".ARE"):
        bad.append("bg1-files.txt lists an area file: %s" % f)
    if re.match(r'(?i)^AR\d{4}\.BCS$', f) and f.upper() != "AR4800.BCS":
        bad.append("bg1-files.txt lists an area script other than AR4800.BCS: %s" % f)
# Every tra reference of the quest lies in @6700-@6999, and so does every
# string of bg1_quest.tra.
quest = ["IS_Isolde/lib/bodytrade.tpa", "IS_Isolde/bg1/baf/bodytrade.baf", "IS_Isolde/bg1/dlg/bodytrade.d"]
for q in quest:
    p = os.path.join(repo, q)
    if not os.path.exists(p):
        bad.append("%s is missing" % q); continue
    text = re.sub(r'//[^\n]*', '', open(p).read())
    for n in re.findall(r'@(\d+)', text):
        if not 6700 <= int(n) <= 6999:
            bad.append("%s uses @%s, outside @6700-@6999" % (q, n))
tra = os.path.join(repo, "IS_Isolde/tra/english/bg1_quest.tra")
if os.path.exists(tra):
    for n in re.findall(r'^@(\d+)\s*=', open(tra).read(), re.M):
        if not 6700 <= int(n) <= 6999:
            bad.append("bg1_quest.tra defines @%s, outside @6700-@6999" % n)
else:
    bad.append("IS_Isolde/tra/english/bg1_quest.tra is missing")
for b in bad: print("check: " + b)
sys.exit(1 if bad else 0)
PY

# Entry states of the quest NPCs' dialogues, read from the compiled DLG: only
# states with a state trigger can open a dialogue (IF ~~ compiles to trigger
# index -1). The triggered states must be exactly the intended openings, with
# triggers exclusive on IS#BT, and the "after" state must cover every later
# stage.
python3 -I - "$GAME_DIR/override" <<'PY' || FAILED=1
import re, struct, sys, os
ov = sys.argv[1]
bad = []
# file: (opening stage, the "after" state covers stages above it)
want = {"IS#BTSEX.DLG": 1, "IS#BTCAR.DLG": 3}
def ev(trig, v):
    terms = [t for t in re.split(r'\s*\n\s*|\s{2,}|(?<=\))\s+(?=!?\w+\()', trig.strip()) if t]
    for t in terms:
        m = re.fullmatch(r'Global(GT|LT)?\("IS#BT","GLOBAL",(\d+)\)', t)
        if not m: return None
        op, n = m.group(1), int(m.group(2))
        if not (v == n if op is None else v > n if op == "GT" else v < n): return False
    return True
for f, stage in want.items():
    p = os.path.join(ov, f)
    if not os.path.exists(p):
        bad.append("override/%s missing" % f); continue
    d = open(p, "rb").read()
    ns, so, nt, to, sto, nst = struct.unpack_from("<IIIIII", d, 8)
    trigs = []
    for i in range(ns):
        ti = struct.unpack_from("<i", d, so + i * 16 + 12)[0]
        if ti >= 0:
            o, l = struct.unpack_from("<II", d, sto + ti * 8)
            trigs.append((i, d[o:o + l].decode("latin1").strip()))
    if len(trigs) != 2:
        bad.append("%s has %d states with a trigger; want exactly 2 (the opening and the after state): %s" % (f, len(trigs), trigs))
        continue
    for i, t in trigs:
        if ev(t, 0) is None:
            bad.append("%s state %d has an unexpected trigger %r" % (f, i, t))
    if any(ev(t, 0) is None for i, t in trigs): continue
    for v in range(0, 11):
        on = [i for i, t in trigs if ev(t, v)]
        if len(on) > 1:
            bad.append("%s: states %s can both open at IS#BT %d" % (f, on, v))
        if v == stage and not on:
            bad.append("%s: no state opens at IS#BT %d" % (f, v))
        if v > stage and not on:
            bad.append("%s: no after state opens at IS#BT %d" % (f, v))
for b in bad: print("check: " + b)
sys.exit(1 if bad else 0)
PY

# Decompile Isolde's override script, her joined dialogue and the quest NPCs'
# dialogues (WeiDU writes .baf and .d next to them).
for f in IS#ISOL.BCS IS#ISOLJ.DLG IS#BTSEX.DLG IS#BTCAR.DLG; do
  if cp "$GAME_DIR/override/$f" "$WORK/out/" 2>/dev/null; then
    (cd "$WORK" && "$WEIDU" --use-lang en_US --out out --no-exit-pause "out/$f" >/dev/null 2>&1 </dev/null)
  else
    echo "check: override/$f missing"; FAILED=1
  fi
done
for f in IS#ISOL.baf IS#ISOLJ.d IS#BTSEX.d IS#BTCAR.d; do
  [ -s "$WORK/out/$f" ] || : > "$WORK/out/$f"
done

# Journal grouping: ADD_JOURNAL TITLE puts the quest into BGEE.LUA as a
# createQuest with its entries. Find the title's strref in dialog.tlk; the
# entries under it must be exactly the journal strrefs that the quest's
# dialogue transitions (those changing IS#BT) write.
python3 -I - "$GAME_DIR" "$WORK/out" <<'PY' || FAILED=1
import re, struct, sys, os
game, out = sys.argv[1], sys.argv[2]
bad = []
d = open(os.path.join(game, "lang/en_US/dialog.tlk"), "rb").read()
n, off = struct.unpack_from("<II", d, 10)
title = None
for i in range(n - 1, -1, -1):
    o, l = struct.unpack_from("<II", d, 18 + i * 26 + 18)
    if l == 14 and d[off + o:off + o + l] == b"The Body Trade":
        title = i; break
dlg = set()
for f in ("IS#ISOLJ.d", "IS#BTSEX.d", "IS#BTCAR.d"):
    text = open(os.path.join(out, f), encoding="latin1").read()
    for x in re.findall(r'^  IF ~.*?(?=^  IF ~|^END)', text, re.S | re.M):
        if 'SetGlobal("IS#BT","GLOBAL",' in x:
            dlg |= {int(r) for r in re.findall(r'(?:UN)?SOLVED_JOURNAL #(\d+)', x)}
lua = os.path.join(game, "override/BGEE.LUA")
if title is None:
    bad.append("dialog.tlk has no string 'The Body Trade'")
elif not os.path.exists(lua):
    bad.append("override/BGEE.LUA missing: the journal entries are not grouped")
else:
    t = open(lua, encoding="latin1").read()
    if not re.search(r'createQuest\s*\(\s*%d\s*\)' % title, t):
        bad.append("BGEE.LUA has no createQuest for 'The Body Trade' (strref %d)" % title)
    lua_e = {int(r) for r in re.findall(r'createEntry\s*\(\s*%d\s*,\s*-?\d+\s*,\s*(\d+)' % title, t)}
    if not dlg:
        bad.append("no quest dialogue transition writes a journal entry")
    elif lua_e != dlg:
        bad.append("BGEE.LUA entries under 'The Body Trade' %s differ from the dialogues' journal strrefs %s"
                   % (sorted(lua_e), sorted(dlg)))
for b in bad: print("check: " + b)
sys.exit(1 if bad else 0)
PY

python3 -I - "$WORK/out" <<'PY' || FAILED=1
import re, sys, os
d = sys.argv[1]
rd = lambda f: open(os.path.join(d, f), encoding="latin1").read()
baf, isolj, sex, car = rd("IS#ISOL.baf"), rd("IS#ISOLJ.d"), rd("IS#BTSEX.d"), rd("IS#BTCAR.d")
bad = []
def fail(msg): bad.append(msg)

blocks = re.findall(r'^IF\n(.*?)^THEN\n(.*?)^END', baf, re.S | re.M)
def states(text):
    return re.findall(r'^IF (?:WEIGHT #-?\d+ )?~(.*?)~ THEN BEGIN (\d+).*?\n(.*?)^END', text, re.S | re.M)
def trans(body):
    return re.findall(r'^  IF ~.*?(?=^  IF ~|\Z)', body, re.S | re.M)
def entry(text, trig):
    """Bodies of the states whose trigger matches trig, each followed through
    the plain GOTO chain that a multi-line SAY (@a = @b) decompiles to, to the
    state that holds the replies."""
    st = {n: (t, b) for t, n, b in states(text)}
    out = []
    for n, (t, b) in st.items():
        if not re.search(trig, t):
            continue
        seen = set()
        while n not in seen:
            seen.add(n)
            tr = trans(st[n][1])
            m = re.match(r'\s*IF ~~ THEN GOTO (\d+)\s*$', tr[0]) if len(tr) == 1 else None
            if not m or m.group(1) not in st:
                break
            n = m.group(1)
        out.append(st[n][1])
    return out
def low(s): return s.lower()

# Stage 1: exactly one block creates the sexton, gated as the brief says, and
# sets its own guard (IS#BT 1) in the same response.
sb = [(t, a) for t, a in blocks if 'CreateCreature("IS#BTSEX"' in a]
if len(sb) != 1:
    fail("IS#ISOL.BCS needs exactly one block creating IS#BTSEX (found %d)" % len(sb))
else:
    t, a = sb[0]
    for need in ('AreaCheck("AR4800")', 'InParty(Myself)', 'GlobalGT("IS#Talk","GLOBAL",7)',
                 'GlobalGT("Chapter","GLOBAL",2)', 'Global("IS#BT","GLOBAL",0)'):
        if low(need) not in low(t):
            fail("the IS#BTSEX block lacks the trigger %s" % need)
    if 'SetGlobal("IS#BT","GLOBAL",1)' not in a:
        fail("the IS#BTSEX block does not set IS#BT to 1")
    if 'CreateCreature("IS#BTSEX",[2160.1290],NNW)' not in a:
        fail("IS#BTSEX is not created at [2160.1290] facing NNW (7)")
# Every quest creation block sets its guard in the same response.
for t, a in blocks:
    for res in re.findall(r'CreateCreature\("(IS#BT\w*|IS#LEDG)"', a):
        guards = re.findall(r'(?<![!\w])Global\("(IS#BT\w*)","GLOBAL",(\d+)\)', t)
        if not any('SetGlobal("%s","GLOBAL",' % g in a and 'SetGlobal("%s","GLOBAL",%s)' % (g, v) not in a for g, v in guards):
            fail("the block creating %s does not change its guard global in the same response" % res)

# Stage 2: the sexton's opening state (IS#BT 1); every reply sets IS#BT 2 and
# writes the journal. He then walks to the robbed grave.
st = entry(sex, r'(?<!!)Global\("IS#BT","GLOBAL",1\)')
if not st:
    fail("IS#BTSEX has no state for IS#BT 1")
for b in st:
    tr = trans(b)
    if not tr or not all('SetGlobal("IS#BT","GLOBAL",2)' in x and 'UNSOLVED_JOURNAL' in x for x in tr):
        fail("a reply of the sexton's IS#BT 1 state does not set IS#BT 2 with UNSOLVED_JOURNAL")
if 'MoveToPoint([2120.1200])' not in sex:
    fail("the sexton never walks to the grave point [2120.1200]")
if not any('IS#ISOLJ' in x for x in re.findall(r'EXTERN ~([^~]*)~', sex)):
    fail("Isolde never interjects in the sexton's dialogue (== IS#ISOLJ)")

# Stage 3: the grave talk. A block raises IS#BTTalk 1 when the sexton stands
# within range at the grave (See + Range, not NearLocation).
gb = [t for t, a in blocks if 'SetGlobal("IS#BTTalk","GLOBAL",1)' in a and 'See("IS#BTSEX")' in t]
if len(gb) != 1:
    fail("IS#ISOL.BCS needs exactly one block setting IS#BTTalk 1 when she sees the sexton (found %d)" % len(gb))
else:
    for need in ('Global("IS#BT","GLOBAL",2)', 'Global("IS#BTTalk","GLOBAL",0)', 'AreaCheck("AR4800")',
                 'InParty(Myself)', 'See("IS#BTSEX")', 'Range("IS#BTSEX",15)'):
        if low(need) not in low(gb[0]):
            fail("the grave-talk block lacks the trigger %s" % need)
if 'NearLocation' in baf:
    fail("IS#ISOL.BCS uses NearLocation")

# Fallback: a dead sexton (before or after his talk) must not stall the
# quest. One block raises the grave talk without him, and moves stage 1 on.
db = [(t, a) for t, a in blocks if 'SetGlobal("IS#BTTalk","GLOBAL",1)' in a and 'Dead("IS#BTSEX")' in t]
if len(db) != 1:
    fail("IS#ISOL.BCS needs exactly one dead-sexton fallback block setting IS#BTTalk 1 (found %d)" % len(db))
else:
    t, a = db[0]
    for need in ('InParty(Myself)', 'AreaCheck("AR4800")', 'Global("IS#BTTalk","GLOBAL",0)', 'OR(2)',
                 'Global("IS#BT","GLOBAL",1)', 'Global("IS#BT","GLOBAL",2)'):
        if low(need) not in low(t):
            fail("the dead-sexton fallback block lacks the trigger %s" % need)
    if re.search(r'!\s*Dead\("IS#BTSEX"\)', t):
        fail('the dead-sexton fallback block negates Dead("IS#BTSEX")')
    if 'SetGlobal("IS#BT","GLOBAL",2)' not in a:
        fail("the dead-sexton fallback block does not move IS#BT to 2")

st = entry(isolj, r'(?<!!)Global\("IS#BTTalk","GLOBAL",1\)')
if not st:
    fail("IS#ISOLJ has no state for IS#BTTalk 1 (the grave)")
# Both openings exist: with the sexton alive and with him dead. The dead
# opening's journal also carries what the sexton would have told (the graves
# of Nashkel, the shrouds), since his talk may never have happened.
gst = {n: t for t, n, b in states(isolj) if re.search(r'(?<!!)Global\("IS#BTTalk","GLOBAL",1\)', t)}
if not any(re.search(r'!\s*Dead\("IS#BTSEX"\)', t) for t in gst.values()):
    fail('IS#ISOLJ has no grave opening for a living sexton (!Dead("IS#BTSEX"))')
dead_st = entry(isolj, r'(?s)^(?=.*(?<!!)Global\("IS#BTTalk","GLOBAL",1\))(?=.*Dead\("IS#BTSEX"\))(?!.*!\s*Dead\("IS#BTSEX"\))')
if not dead_st:
    fail('IS#ISOLJ has no grave opening for a dead sexton (Dead("IS#BTSEX"))')
for b in dead_st:
    for x in trans(b):
        j = re.search(r'UNSOLVED_JOURNAL #\d+ /\* ~(.*?)~ \*/', x, re.S)
        if not j or "shrouds" not in j.group(1) or "Nashkel" not in j.group(1):
            fail("a reply of the dead-sexton grave opening has no journal entry with the sexton's news (Nashkel, shrouds)")
for b in st:
    tr = trans(b)
    if not tr: fail("the grave state has no transitions")
    for x in tr:
        if 'SetGlobal("IS#BT","GLOBAL",3)' not in x or 'SetGlobal("IS#BTTalk","GLOBAL",0)' not in x:
            fail("a reply of the grave state does not set IS#BT 3 and IS#BTTalk 0")
        j = re.search(r'UNSOLVED_JOURNAL #\d+ /\* ~(.*?)~ \*/', x, re.S)
        if not j or "the north road out of Beregost" not in j.group(1) or "a carter" not in j.group(1):
            fail("a reply of the grave state has no journal entry naming the north road out of Beregost and a carter")

# Quest talks start under the party-dialogue conditions, before the
# friendship-talk start block, and never touch the friendship talk engine.
need = ['InParty(Myself)', 'GlobalGT("IS#BTTalk","GLOBAL",0)', 'IsValidForPartyDialogue(Myself)',
        'IsValidForPartyDialogue(Player1)', 'CombatCounter(0)', '!See([ENEMY])']
starts = [i for i, (t, a) in enumerate(blocks) if re.search(r'StartDialog(ue)?NoSet\(Player1\)', a)]
qs = [i for i in starts if all(n in blocks[i][0] for n in need)]
fs = [i for i in starts if 'Global("IS#Talk","GLOBAL",1)' in blocks[i][0]]
if len(qs) != 1:
    fail("IS#ISOL.BCS needs exactly one quest-talk start block (GlobalGT IS#BTTalk 0, party-dialogue conditions)")
elif not fs or qs[0] > fs[0]:
    fail("the quest-talk start block does not come before the friendship-talk start block")
for t, a in blocks:
    if 'IS#BT' in t + a and re.search(r'IS#TalkTimer|Global\("IS#Talk","GLOBAL"', a):
        fail("a quest block changes IS#Talk or IS#TalkTimer")

# --- Beregost: the carter (IS#BT 3 -> 4) -------------------------------------
# Exactly one block creates the carter, gated as the brief says, and sets its
# guard IS#BTCart in the same response.
cb = [(t, a) for t, a in blocks if 'CreateCreature("IS#BTCAR"' in a]
if len(cb) != 1:
    fail("IS#ISOL.BCS needs exactly one block creating IS#BTCAR (found %d)" % len(cb))
else:
    t, a = cb[0]
    for need in ('AreaCheck("AR3300")', 'InParty(Myself)', 'Global("IS#BT","GLOBAL",3)',
                 'Global("IS#BTCart","GLOBAL",0)'):
        if low(need) not in low(t):
            fail("the IS#BTCAR block lacks the trigger %s" % need)
    if 'SetGlobal("IS#BTCart","GLOBAL",1)' not in a:
        fail("the IS#BTCAR block does not set IS#BTCart to 1")
    if 'CreateCreature("IS#BTCAR",[1760.620],N)' not in a:
        fail("IS#BTCAR is not created at [1760.620] facing N (8)")
for t, a in blocks:
    if 'SetGlobal("IS#BT","GLOBAL",4)' in a:
        fail("a script block sets IS#BT 4; only dialogue may (it writes the journal)")

# Dialogue graph over the carter and Isolde: every path from a reply of the
# carter's opening state must pass a transition that sets IS#BT 4 with a
# journal entry before it exits.
nocomm = lambda x: re.sub(r'/\*.*?\*/', '', x, flags=re.S)
graph = {}
for fname, text in (("IS#BTCAR", car), ("IS#ISOLJ", isolj)):
    for t, n, b in states(text):
        graph[(fname, n)] = trans(b)
def sets4(x):
    return 'SetGlobal("IS#BT","GLOBAL",4)' in x and re.search(r'UNSOLVED_JOURNAL #\d+', x)
def walk(x, fname, flag, seen, where):
    flag = flag or bool(sets4(x))
    c = nocomm(x)
    m = re.search(r'\bGOTO (\d+)', c); e = re.search(r'\bEXTERN ~([^~]+)~ (\d+)', c)
    if m: nxt = (fname, m.group(1))
    elif e: nxt = (e.group(1).upper(), e.group(2))
    elif re.search(r'\bEXIT\b', c):
        if not flag: fail("%s: a path exits without setting IS#BT 4 with a journal entry" % where)
        return
    else:
        fail("%s: a transition with no target" % where); return
    if (nxt, flag) in seen: return
    seen.add((nxt, flag))
    if nxt not in graph:
        fail("%s: transition to unknown state %s" % (where, nxt)); return
    for y in graph[nxt]:
        walk(y, nxt[0], flag, seen, where)
cst = entry(car, r'(?<!!)Global\("IS#BT","GLOBAL",3\)')
if not cst:
    fail("IS#BTCAR has no state for IS#BT 3")
for b in cst:
    tr = [x for x in trans(b) if 'REPLY' in x]
    if len(tr) < 3:
        fail("the carter's IS#BT 3 state has fewer than three replies")
    gold = [x for x in tr if 'PartyGoldGT(' in x.split(' THEN ')[0] and 'TakePartyGold(' in x]
    press = [x for x in tr if 'IsValidForPartyDialogue("IS#ISOL")' in x.split(' THEN ')[0] and 'EXTERN ~IS#ISOLJ~' in nocomm(x)]
    kind = [x for x in tr if x not in gold and x not in press and re.match(r'\s*IF ~~ THEN REPLY', x)]
    if not gold: fail("the carter has no gold reply (PartyGoldGT in the trigger, TakePartyGold in the action)")
    for x in gold:
        g = re.search(r'PartyGoldGT\((\d+)\)', x); tk = re.search(r'TakePartyGold\((\d+)\)', x)
        if not g or not tk or int(g.group(1)) + 1 != int(tk.group(1)) or not 10 <= int(tk.group(1)) <= 50:
            fail("the carter's gold reply must test PartyGoldGT(n-1) and take a modest n gold (10-50)")
    if not press: fail("the carter has no Isolde pressure reply (IsValidForPartyDialogue IS#ISOL, EXTERN IS#ISOLJ)")
    if not kind: fail("the carter has no unconditional kind reply")
    for x in tr:
        walk(x, "IS#BTCAR", False, set(), "IS#BTCAR opening reply")

# Every transition that sets IS#BT 4 (carter or Isolde) writes the onward
# journal entry; below Chapter 5 it says the gates open later in the story.
n4 = 0
for fname, text in (("IS#BTCAR", car), ("IS#ISOLJ", isolj)):
    for t, n, b in states(text):
        for x in trans(b):
            if 'SetGlobal("IS#BT","GLOBAL",4)' not in x:
                continue
            n4 += 1
            j = re.search(r'UNSOLVED_JOURNAL #\d+ /\* ~(.*?)~ \*/', x, re.S)
            j = j.group(1) if j else ""
            for w in ("Baldur's Gate", "a buyer in the city", "the Docks"):
                if w not in j:
                    fail("%s state %s sets IS#BT 4 without '%s' in its journal entry" % (fname, n, w))
            cond = x.split(' THEN ')[0]
            if 'GlobalLT("Chapter","GLOBAL",5)' in cond:
                if "later in the story" not in j:
                    fail("%s state %s (Chapter < 5): the journal entry does not say the gates open later in the story" % (fname, n))
            elif 'GlobalGT("Chapter","GLOBAL",4)' in cond:
                if "later in the story" in j:
                    fail("%s state %s (Chapter 5+): the journal entry still says the gates open later" % (fname, n))
            else:
                fail("%s state %s sets IS#BT 4 without a Chapter branch" % (fname, n))
if n4 == 0:
    fail("no dialogue transition sets IS#BT 4")

# Fallback: a dead carter must not stall the quest. One block in AR3300
# raises an Isolde talk; that talk sets IS#BT 4 with the journal (checked
# above) and clears IS#BTTalk.
dc = [(t, a) for t, a in blocks if re.search(r'(?<!!)Dead\("IS#BTCAR"\)', t)]
if len(dc) != 1:
    fail("IS#ISOL.BCS needs exactly one dead-carter fallback block (found %d)" % len(dc))
else:
    t, a = dc[0]
    for need in ('InParty(Myself)', 'AreaCheck("AR3300")', 'Global("IS#BT","GLOBAL",3)', 'Global("IS#BTTalk","GLOBAL",0)'):
        if low(need) not in low(t):
            fail("the dead-carter fallback block lacks the trigger %s" % need)
    v = re.search(r'SetGlobal\("IS#BTTalk","GLOBAL",(\d+)\)', a)
    if not v or v.group(1) == "0":
        fail("the dead-carter fallback block does not raise an Isolde talk (IS#BTTalk)")
    else:
        ds = entry(isolj, r'(?<!!)Global\("IS#BTTalk","GLOBAL",%s\)' % v.group(1))
        if not ds:
            fail("IS#ISOLJ has no state for the dead-carter talk (IS#BTTalk %s)" % v.group(1))
        for b in ds:
            for x in trans(b):
                if 'SetGlobal("IS#BT","GLOBAL",4)' not in x or 'SetGlobal("IS#BTTalk","GLOBAL",0)' not in x:
                    fail("a transition of the dead-carter talk does not set IS#BT 4 and IS#BTTalk 0")
                walk(x, "IS#ISOLJ", False, set(), "dead-carter talk")

# The closed city: one block raises the line once (IS#BTWait), only when no
# other quest talk is pending; the state clears it. A block before the start
# block drops it if the city opens first.
wb = [(t, a) for t, a in blocks if 'SetGlobal("IS#BTTalk","GLOBAL",2)' in a]
if len(wb) != 1:
    fail("IS#ISOL.BCS needs exactly one block raising the closed-city line (IS#BTTalk 2) (found %d)" % len(wb))
else:
    t, a = wb[0]
    for need in ('InParty(Myself)', 'Global("IS#BT","GLOBAL",4)', 'GlobalLT("Chapter","GLOBAL",5)',
                 'Global("IS#BTWait","GLOBAL",0)', 'Global("IS#BTTalk","GLOBAL",0)'):
        if low(need) not in low(t):
            fail("the closed-city block lacks the trigger %s" % need)
ws = entry(isolj, r'(?<!!)Global\("IS#BTTalk","GLOBAL",2\)')
if not ws:
    fail("IS#ISOLJ has no state for IS#BTTalk 2 (the closed city)")
for b in ws:
    for x in trans(b):
        if 'SetGlobal("IS#BTWait","GLOBAL",1)' not in x or 'SetGlobal("IS#BTTalk","GLOBAL",0)' not in x:
            fail("a transition of the closed-city line does not set IS#BTWait 1 and IS#BTTalk 0")
        if re.search(r'IS#Talk"|IS#TalkTimer', x):
            fail("the closed-city line touches the friendship talks")
cl = [i for i, (t, a) in enumerate(blocks) if 'Global("IS#BTTalk","GLOBAL",2)' in t
      and 'GlobalGT("Chapter","GLOBAL",4)' in t and 'SetGlobal("IS#BTTalk","GLOBAL",0)' in a
      and 'SetGlobal("IS#BTWait","GLOBAL",1)' in a]
if len(cl) != 1 or (qs and cl[0] > qs[0]):
    fail("IS#ISOL.BCS needs one block, before the quest-talk start block, that drops the closed-city line once Chapter > 4")

# No pending quest talk can stall the start block: for every IS#BTTalk value a
# block raises, IS#ISOLJ has a state whose trigger is that value alone, or a
# pair of states with complementary extra conditions.
for v in sorted(set(re.findall(r'SetGlobal\("IS#BTTalk","GLOBAL",(\d+)\)', baf)) - {"0"}):
    term = 'Global("IS#BTTalk","GLOBAL",%s)' % v
    extra = [re.sub(r'\s+', ' ', t.replace(term, '')).strip() for t, n, b in states(isolj) if term in t]
    if not extra:
        fail("IS#ISOLJ has no state for IS#BTTalk %s" % v)
    elif '' not in extra and not any(('!' + e) in extra for e in extra):
        fail("the IS#ISOLJ states for IS#BTTalk %s can all be false: the start block would loop" % v)

# No BG2 spoilers in the new text.
for name, text in (("IS#BTCAR", car), ("IS#ISOLJ", isolj)):
    for w in ("Hollis", "Venn", "undead"):
        if w in text:
            fail("%s mentions '%s' (BG2 spoiler)" % (name, w))

# Journal coverage: every dialogue transition that changes IS#BT writes a
# journal entry.
for name, text in (("IS#ISOLJ", isolj), ("IS#BTSEX", sex), ("IS#BTCAR", car)):
    for t, n, b in states(text):
        for x in trans(b):
            if 'SetGlobal("IS#BT","GLOBAL",' in x and not re.search(r'(UN)?SOLVED_JOURNAL', x):
                fail("%s state %s changes IS#BT without a journal entry" % (name, n))
            if name == "IS#ISOLJ" and 'IS#BT' in x and 'IS#TalkTimer' in x:
                fail("IS#ISOLJ state %s: a quest transition touches IS#TalkTimer" % n)

for b in bad: print("check: " + b)
sys.exit(1 if bad else 0)
PY

[ "$FAILED" = 0 ] && echo "bg1-checks: ok"
exit $FAILED
