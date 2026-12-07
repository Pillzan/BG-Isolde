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

# Decompile Isolde's override script, her joined dialogue and the quest NPCs'
# dialogues (WeiDU writes .baf and .d next to them).
for f in IS#ISOL.BCS IS#ISOLJ.DLG IS#BTSEX.DLG; do
  if cp "$GAME_DIR/override/$f" "$WORK/out/" 2>/dev/null; then
    (cd "$WORK" && "$WEIDU" --use-lang en_US --out out --no-exit-pause "out/$f" >/dev/null 2>&1 </dev/null)
  else
    echo "check: override/$f missing"; FAILED=1
  fi
done
for f in IS#ISOL.baf IS#ISOLJ.d IS#BTSEX.d; do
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
for f in ("IS#ISOLJ.d", "IS#BTSEX.d"):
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
baf, isolj, sex = rd("IS#ISOL.baf"), rd("IS#ISOLJ.d"), rd("IS#BTSEX.d")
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

# Journal coverage: every dialogue transition that changes IS#BT writes a
# journal entry.
for name, text in (("IS#ISOLJ", isolj), ("IS#BTSEX", sex)):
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
