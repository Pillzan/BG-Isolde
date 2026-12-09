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
fail() { echo "check: $1"; FAILED=1; }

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
quest = ["IS_Isolde/lib/bodytrade.tpa", "IS_Isolde/bg1/baf/bodytrade.baf", "IS_Isolde/bg1/dlg/bodytrade.d",
         "IS_Isolde/bg1/baf/IS#BTLDR.baf", "IS_Isolde/bg1/baf/IS#BTTHG.baf", "IS_Isolde/bg1/dlg/bodytrade_elara.d"]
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
    # No BG2 spoiler anywhere in the quest's text (dialogue, journal, items).
    for w in ("Hollis", "Venn", "undead", "Undead"):
        if w in re.sub(r'//[^\n]*', '', open(tra).read()):
            bad.append("bg1_quest.tra mentions '%s' (BG2 spoiler)" % w)
else:
    bad.append("IS_Isolde/tra/english/bg1_quest.tra is missing")
# Elara's lines compile into ED#ELARJ, so both her files must be required.
tpa = open(os.path.join(repo, "IS_Isolde/lib/bodytrade.tpa")).read()
if not re.search(r'ACTION_IF \(FILE_EXISTS_IN_GAME ~ED#ELARB\.DLG~ AND FILE_EXISTS_IN_GAME ~ED#ELARJ\.DLG~\)', tpa):
    bad.append("bodytrade.tpa must require both ED#ELARB.DLG and ED#ELARJ.DLG before compiling Elara's lines")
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
# The fence has a third triggered state: the "after" line splits on IS#BTTalked
# (he talked, or the party took his note without a word).
want = {"IS#BTSEX.DLG": (1, 2), "IS#BTCAR.DLG": (3, 2), "IS#BTFEN.DLG": (4, 3), "IS#BTLDR.DLG": (6, 2)}
def ev(trig, v, tk=0):
    terms = [t for t in re.split(r'\s*\n\s*|\s{2,}|(?<=\))\s+(?=!?\w+\()', trig.strip()) if t]
    res = True
    for t in terms:
        m = re.fullmatch(r'Global(GT|LT)?\("IS#BT","GLOBAL",(\d+)\)', t)
        if m:
            op, n = m.group(1), int(m.group(2))
            if not (v == n if op is None else v > n if op == "GT" else v < n): res = False
            continue
        m = re.fullmatch(r'Global\("IS#BTTalked","GLOBAL",(\d+)\)', t)
        if m:
            if tk != int(m.group(1)): res = False
            continue
        return None
    return res
for f, (stage, ntrig) in want.items():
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
    if len(trigs) != ntrig:
        bad.append("%s has %d states with a trigger; want exactly %d: %s" % (f, len(trigs), ntrig, trigs))
        continue
    for i, t in trigs:
        if ev(t, 0) is None:
            bad.append("%s state %d has an unexpected trigger %r" % (f, i, t))
    if any(ev(t, 0) is None for i, t in trigs): continue
    for v in range(0, 11):
      for tk in (0, 1):
        on = [i for i, t in trigs if ev(t, v, tk)]
        if len(on) > 1:
            bad.append("%s: states %s can both open at IS#BT %d, IS#BTTalked %d" % (f, on, v, tk))
        if v == stage and not on:
            bad.append("%s: no state opens at IS#BT %d" % (f, v))
        if v > stage and not on:
            bad.append("%s: no after state opens at IS#BT %d, IS#BTTalked %d" % (f, v, tk))
for b in bad: print("check: " + b)
sys.exit(1 if bad else 0)
PY

# Decompile Isolde's override script, her joined dialogue and the quest NPCs'
# dialogues (WeiDU writes .baf and .d next to them).
for f in IS#ISOL.BCS IS#ISOLJ.DLG IS#BTSEX.DLG IS#BTCAR.DLG IS#BTFEN.DLG IS#BTLDR.DLG IS#BTLDR.BCS IS#BTTHG.BCS; do
  if cp "$GAME_DIR/override/$f" "$WORK/out/" 2>/dev/null; then
    (cd "$WORK" && "$WEIDU" --use-lang en_US --out out --no-exit-pause "out/$f" >/dev/null 2>&1 </dev/null)
  else
    echo "check: override/$f missing"; FAILED=1
  fi
done
for f in IS#ISOL.baf IS#ISOLJ.d IS#BTSEX.d IS#BTCAR.d IS#BTFEN.d IS#BTLDR.d IS#BTLDR.baf IS#BTTHG.baf; do
  [ -s "$WORK/out/$f" ] || : > "$WORK/out/$f"
done
# BG1-only content closes after chapter 7 (chapter-gate.sh): the spawn script
# (named in BG4800.ARE's header), the interjected dialogues, her banter file
# and the companions' banter files, and Elara's (if her mod is installed).
. "$REPO_DIR/tools/tests/chapter-gate.sh"
. "$REPO_DIR/tools/tests/arc-gate.sh"
copy_up() { # SOURCE-PATH -> out/NAME in upper case
  cp "$1" "$WORK/out/$(basename "$1" | tr '[:lower:]' '[:upper:]')"
}
mkdir "$WORK/are"
(cd "$WORK" && "$WEIDU" --game . --out are --biff-get BG4800.ARE >/dev/null 2>&1; "$WEIDU" --game . --out are --biff-get AR4800.ARE >/dev/null 2>&1)
A=$(find "$WORK/are" "$GAME_DIR/override" -maxdepth 1 -type f \( -iname 'BG4800.ARE' -o -iname 'AR4800.ARE' \) | head -1)
SPAWN_SCRIPT=$(python3 -I -c '
import sys; d = open(sys.argv[1], "rb").read()
print(d[0x94:0x9c].split(b"\0", 1)[0].decode("latin-1").upper())' "$A" 2>/dev/null)
[ -n "$SPAWN_SCRIPT" ] || fail "could not read the area script name of Nashkel's ARE"
GATE_FILES="$SPAWN_SCRIPT.BCS IS#ISOLB.DLG IS#ISOLJ.DLG BIMOEN.DLG BXZAR.DLG BJAHEI.DLG BVICON.DLG BKHALI.DLG BMINSC.DLG BDYNAH.DLG BAJANT.DLG BASSIL.DLG BRAGE.DLG MULAHE.DLG KORAX.DLG ULCAST.DLG DAVAEO.DLG NEB.DLG SAREVO.DLG NIMBUL.DLG WINSKI.DLG GORION3.DLG ANGELO.DLG ENDER.DLG CYTHAN.DLG PRISM.DLG DELTAN2.DLG ARKION.DLG MUTAMI.DLG"
HAVE_ELARA=0
find "$GAME_DIR/override" -maxdepth 1 -type f -iname 'ED#ELARB.DLG' | grep -q . && HAVE_ELARA=1
[ "$HAVE_ELARA" = 1 ] && GATE_FILES="$GATE_FILES ED#ELARB.DLG ED#ELARJ.DLG"
for f in $GATE_FILES; do
  g=$(find "$GAME_DIR/override" -maxdepth 1 -type f -iname "$f" | head -1)
  [ -n "$g" ] && copy_up "$g" || fail "override/$f missing"
done
(cd "$WORK" && ls out | grep -E '\.(BCS|DLG)$' | sed 's|^|out/|' | tr '\n' '\0' |
  xargs -0 "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom --out out >"$WORK/decompile.log" 2>&1)
O="$WORK/out"
[ -f "$O/$SPAWN_SCRIPT.baf" ] || fail "could not decompile $SPAWN_SCRIPT.BCS"
gate_all "$O" "$O/$SPAWN_SCRIPT.baf" "$O/BASSIL.d" "$O/BRAGE.d" "$O/MULAHE.d" "$O/KORAX.d" "$O/ULCAST.d" "$O/DAVAEO.d" "$O/NEB.d" "$O/SAREVO.d" "$O/NIMBUL.d" "$O/WINSKI.d" "$O/GORION3.d" "$O/ANGELO.d" "$O/ENDER.d" "$O/CYTHAN.d" "$O/PRISM.d" "$O/DELTAN2.d" "$O/ARKION.d" "$O/MUTAMI.d"
gate_ict_actions "$O" IS#ISOLJ
gate_korax "$O" IS#ISOLJ
gate_talk_states "$O/IS#ISOLJ.d"
gate_flirt "$O/IS#ISOLJ.d"
gate_talk9 "$O/IS#ISOL.baf" "$O/IS#ISOLJ.d"
# Her eight new talks with the player (IS#TalkB, bg1/dlg/talks_group.d).
python3 -I "$REPO_DIR/tools/tests/group-gate.py" "$O" IS#ISOLJ || FAILED=1
# The eight story scenes with Elara (IS#Story, bg1/dlg/story.d): none without her.
python3 -I "$REPO_DIR/tools/tests/story-gate.py" "$O" IS#ISOLJ AR || FAILED=1
# Her four place dialogues (IS#WD, bg1/dlg/places.d).
python3 -I "$REPO_DIR/tools/tests/world-gate.py" "$O" IS#ISOLJ AR || FAILED=1
gate_destroy "$O/IS#ISOL.baf"
# Life arc IS#Arc: stage 1 starts at 0 with no floor, and no later stage's floor
# belongs in the BG1 script (the SoD floor is in the SoD area scripts).
for v in 10 20 30 40 50; do arc_no_set "$O/IS#ISOL.baf" $v || FAILED=1; done
grep -q 'IS#Arc' "$REPO_DIR/IS_Isolde/bg1/baf/IS#ISOL.baf" || fail "bg1/baf/IS#ISOL.baf header does not name IS#Arc"
if [ "$HAVE_ELARA" = 1 ]; then
  gate_banters 12 "$O/IS#ISOLB.d" "$O/BIMOEN.d" "$O/BXZAR.d" "$O/BJAHEI.d" "$O/BVICON.d" "$O/ED#ELARB.d"
  # Her two lines in The Body Trade exist only if ED#ELARJ.DLG was there too.
  if grep -q 'IS#BTElaraLdr' "$O/IS#BTLDR.d" 2>/dev/null; then gate_elara_bt "$O/IS#BTLDR.d" "$O/IS#ISOLJ.d"; fi
else
  gate_banters 4 "$O/IS#ISOLB.d" "$O/BIMOEN.d" "$O/BXZAR.d" "$O/BJAHEI.d" "$O/BVICON.d"
fi
# Life arc stage 1: four player banters (IS#Arc 0..3) in her banter file, spaced
# by chapter and a timer, and four companion banters that never touch the counter.
arc_min_gate "$O/IS#ISOLB.d" 0 || FAILED=1
arc_player_states "$O/IS#ISOLB.d" 0 4 'IsValidForPartyDialogue("IS#ISOL")' 'See("IS#ISOL")' '!StateCheck("IS#ISOL",STATE_SLEEPING)' 'CombatCounter(0)' '!See([ENEMY])' "$CH8" "$SOD0" || FAILED=1
arc_spacing "$O/IS#ISOLB.d" 1 2 4 || FAILED=1
arc_open_free "$O/IS#ISOLB.d" || FAILED=1
arc_companion_banters -1 "$O/BKHALI.d" Khalid 1 "$O/BMINSC.d" Minsc 1 "$O/BDYNAH.d" Dynaheir 1 "$O/BAJANT.d" Ajantis 1 || FAILED=1
arc_unique_globals "$O" || FAILED=1
# The Candlekeep relocation (relocate.baf) exists only when she starts in
# Candlekeep: check its source.
for g in "$CH8" "$SOD0"; do
  grep -qF "$g" "$REPO_DIR/IS_Isolde/bg1/baf/relocate.baf" || fail "bg1/baf/relocate.baf lacks $g"
done
# Debugging: BG1_CHECKS_DUMP=DIR keeps a copy of the decompiled files.
[ -n "${BG1_CHECKS_DUMP:-}" ] && mkdir -p "$BG1_CHECKS_DUMP" && cp "$WORK/out/"*.d "$WORK/out/"*.baf "$BG1_CHECKS_DUMP/"

# Journal grouping: ADD_JOURNAL TITLE puts the quest into BGEE.LUA as a
# createQuest with its entries. Find the title's strref in dialog.tlk; the
# entries under it must be exactly the journal strrefs that the quest's
# dialogue transitions write (stage changes, and the "search the body"
# entries that point onward without one).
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
for f in ("IS#ISOLJ.d", "IS#BTSEX.d", "IS#BTCAR.d", "IS#BTFEN.d", "IS#BTLDR.d"):
    text = open(os.path.join(out, f), encoding="latin1").read()
    for x in re.findall(r'^  IF ~.*?(?=^  IF ~|^END)', text, re.S | re.M):
        # Quest transitions only (they set an IS#BT* global); IS#ISOLJ also
        # holds vanilla transitions copied by her interjections.
        if re.search(r'SetGlobal\("IS#BT', x):
            dlg |= {int(r) for r in re.findall(r'(?:UN)?SOLVED_JOURNAL #(\d+)', x)}
# The first entry (IS#BT 1) is written by Isolde's script, where the sexton
# is created: AddJournalEntry with a tra string, type QUEST.
baf_j = {int(r) for r in re.findall(r'AddJournalEntry\((\d+),QUEST\)', open(os.path.join(out, "IS#ISOL.baf"), encoding="latin1").read())}
if len(baf_j) != 1:
    bad.append("IS#ISOL.BCS must write exactly one journal entry (the first one, with the sexton); found %s" % sorted(baf_j))
dlg |= baf_j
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
    isolj_t = open(os.path.join(out, "IS#ISOLJ.d"), encoding="latin1").read()
    m9 = re.search(r'^IF (?:WEIGHT #-?\d+ (?:/\*.*?\*/\s*)?)?~[^~]*Global\("IS#BTTalk","GLOBAL",9\)[^~]*~ THEN BEGIN \d+.*?^END', isolj_t, re.S | re.M)
    j9 = {int(r) for r in re.findall(r'SOLVED_JOURNAL #(\d+)', m9.group(0))} if m9 else set()
    if not j9:
        bad.append("IS#ISOLJ's IS#BTTalk 9 state writes no journal entry")
    elif not j9 <= lua_e:
        bad.append("the IS#BTTalk 9 journal strref %s is not registered under 'The Body Trade' in BGEE.LUA" % sorted(j9))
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
    return re.findall(r'^IF (?:WEIGHT #-?\d+ (?:/\*.*?\*/\s*)?)?~(.*?)~ THEN BEGIN (\d+).*?\n(.*?)^END', text, re.S | re.M)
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
    # IS#BTLeader is never negative, so GlobalGT(..,0) is the complement of Global(..,0).
    # The BG1 gates (chapter 8 and SoD) are on every state alike: left out.
    extra = [re.sub(r'\s+', ' ', t.replace(term, '').replace('GlobalLT("CHAPTER","GLOBAL",8)', '').replace('Global("SOD_fromimport","GLOBAL",0)', '').replace('GlobalGT("IS#BTLeader","GLOBAL",0)', '!Global("IS#BTLeader","GLOBAL",0)')).strip()
             for t, n, b in states(isolj) if term in t]
    if not extra:
        fail("IS#ISOLJ has no state for IS#BTTalk %s" % v)
        continue
    # Exhaustive over the extra conditions: for every truth assignment at
    # least one state's extras hold (otherwise the start block would loop).
    terms = [re.findall(r'!?\w+\((?:[^()]|\([^()]*\))*\)', e) for e in extra]
    atoms = sorted({x.lstrip('!') for ts in terms for x in ts})
    for bits in range(2 ** len(atoms)):
        val = {a: bool(bits >> i & 1) for i, a in enumerate(atoms)}
        if not any(all(val[x.lstrip('!')] != x.startswith('!') for x in ts) for ts in terms):
            fail("the IS#ISOLJ states for IS#BTTalk %s can all be false (%s): the start block would loop"
                 % (v, [a for a in atoms if val[a]]))
            break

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

# --- The Docks, the hideout and the ending (IS#BT 4 -> 10) --------------------
python3 -I - "$WORK/out" "$GAME_DIR" <<'PY' || FAILED=1
import re, struct, sys, os
d, game = sys.argv[1], sys.argv[2]
ov = os.path.join(game, "override")
rd = lambda f: open(os.path.join(d, f), encoding="latin1").read()
baf, isolj, fen, ldr = rd("IS#ISOL.baf"), rd("IS#ISOLJ.d"), rd("IS#BTFEN.d"), rd("IS#BTLDR.d")
ldr_bcs, thg_bcs = rd("IS#BTLDR.baf"), rd("IS#BTTHG.baf")
bad = []
def fail(msg): bad.append(msg)
low = lambda s: s.lower()
blocks = re.findall(r'^IF\n(.*?)^THEN\n(.*?)^END', baf, re.S | re.M)
def bcs_blocks(text): return re.findall(r'^IF\n(.*?)^THEN\n(.*?)^END', text, re.S | re.M)
def states(text):
    return re.findall(r'^IF (?:WEIGHT #-?\d+ (?:/\*.*?\*/\s*)?)?~(.*?)~ THEN BEGIN (\d+).*?\n(.*?)^END', text, re.S | re.M)
def trans(body):
    return re.findall(r'^  IF ~.*?(?=^  IF ~|\Z)', body, re.S | re.M)
nocomm = lambda x: re.sub(r'/\*.*?\*/', '', x, flags=re.S)
def cond(x): return x.split(' THEN ')[0]
def journal(x):
    j = re.search(r'(?:UN)?SOLVED_JOURNAL #\d+ /\* ~(.*?)~ \*/', x, re.S)
    return j.group(1) if j else None
def has(t, need): return low(need) in low(t)

# Dialogue graph over every quest file (GOTO and EXTERN).
files = {"IS#ISOLJ": isolj, "IS#BTFEN": fen, "IS#BTLDR": ldr}
graph = {}
for fname, text in files.items():
    for t, n, b in states(text):
        graph[(fname, n)] = (t, trans(b))
def entries(fname, trig):
    return [(fname, n) for t, n, b in states(files[fname]) if re.search(trig, t)]
def walk(start, pred, where, seen=None):
    """Every path from state 'start' to EXIT passes a transition for which
    pred(x) holds. Returns the transitions that reach EXIT."""
    exits = []
    stack = [(start, False)]
    seen = set()
    while stack:
        node, flag = stack.pop()
        if (node, flag) in seen: continue
        seen.add((node, flag))
        if node not in graph:
            fail("%s: transition to unknown state %s" % (where, node)); continue
        for x in graph[node][1]:
            f = flag or bool(pred(x))
            c = nocomm(x)
            m = re.search(r'\bGOTO (\d+)', c); e = re.search(r'\bEXTERN ~([^~]+)~ (\d+)', c)
            if m: stack.append(((node[0], m.group(1)), f))
            elif e:
                tgt = e.group(1).upper()
                if tgt == "ED#ELARJ": continue  # Elara's I_C_T copies, checked below
                stack.append(((tgt, e.group(2)), f))
            elif re.search(r'\bEXIT\b', c):
                exits.append(x)
                if not f: fail("%s: a path exits without %s" % (where, pred.__doc__))
            else:
                fail("%s: a transition with no target" % where)
    return exits

# --- The fence (AR1200, Chapter 5+) ------------------------------------------
fb = [(t, a) for t, a in blocks if 'CreateCreature("IS#BTFEN"' in a]
if len(fb) != 1:
    fail("IS#ISOL.BCS needs exactly one block creating IS#BTFEN (found %d)" % len(fb))
else:
    t, a = fb[0]
    for need in ('AreaCheck("AR1200")', 'InParty(Myself)', 'GlobalGT("Chapter","GLOBAL",4)',
                 'Global("IS#BT","GLOBAL",4)', 'Global("IS#BTFence","GLOBAL",0)'):
        if not has(t, need): fail("the IS#BTFEN block lacks the trigger %s" % need)
    if 'SetGlobal("IS#BTFence","GLOBAL",1)' not in a:
        fail("the IS#BTFEN block does not set IS#BTFence to 1")
    if 'CreateCreature("IS#BTFEN",[3400.1650],S)' not in a:
        fail("IS#BTFEN is not created at [3400.1650] facing S (0)")
for t, a in blocks:
    if re.search(r'SetGlobal\("IS#BT","GLOBAL",(5|8|10)\)', a):
        fail("a script block sets IS#BT 5, 8 or 10; only dialogue may (it writes the journal)")

def to5(x):
    "IS#BT 5 + IS#BTTalked 1 + a journal naming the house east of the Docks and its door"
    j = journal(x) or ""
    return ('SetGlobal("IS#BT","GLOBAL",5)' in x and 'SetGlobal("IS#BTTalked","GLOBAL",1)' in x
            and "a house in the district east of the Docks" in j and "door" in j)
fo = entries("IS#BTFEN", r'(?<!!)Global\("IS#BT","GLOBAL",4\)')
if not fo: fail("IS#BTFEN has no state for IS#BT 4")
for node in fo:
    tr = [x for x in graph[node][1] if 'REPLY' in x]
    # A multi-line SAY decompiles to a chain of GOTOs: follow it to the replies.
    while not tr and len(graph[node][1]) == 1 and re.search(r'GOTO (\d+)', graph[node][1][0]):
        node = (node[0], re.search(r'GOTO (\d+)', graph[node][1][0]).group(1))
        tr = [x for x in graph[node][1] if 'REPLY' in x]
    gold = [x for x in tr if 'PartyGoldGT(' in cond(x) and 'TakePartyGold(' in x]
    press = [x for x in tr if 'IsValidForPartyDialogue("IS#ISOL")' in cond(x) and 'EXTERN ~IS#ISOLJ~' in nocomm(x)]
    plain = [x for x in tr if x not in gold and x not in press and re.match(r'\s*IF ~~ THEN REPLY', x)]
    if not gold: fail("the fence has no bribe reply (PartyGoldGT and TakePartyGold)")
    if not press: fail("the fence has no Isolde threat reply (IS#ISOL valid, EXTERN IS#ISOLJ)")
    if len(plain) < 2: fail("the fence needs unconditional bluff and threat replies")
    walk(node, to5, "IS#BTFEN opening")

# The fence carries his note (droppable); the leader carries the ledger.
def cre_items(f):
    p = os.path.join(ov, f)
    if not os.path.exists(p): fail("override/%s missing" % f); return {}
    c = open(p, "rb").read()
    io, n = struct.unpack_from("<II", c, 0x2bc)
    out = {}
    for i in range(n):
        r = c[io + i * 20: io + i * 20 + 8].rstrip(b"\0").decode("latin1").upper()
        out[r] = struct.unpack_from("<I", c, io + i * 20 + 16)[0]
    return out
def cre_field(f, off, fmt, n=None):
    c = open(os.path.join(ov, f), "rb").read()
    if fmt == "s": return c[off:off + n].rstrip(b"\0").decode("latin1").upper()
    return struct.unpack_from(fmt, c, off)[0]
for f, item in (("IS#BTFEN.CRE", "IS#BTNOT"), ("IS#BTLDR.CRE", "IS#LEDG")):
    it = cre_items(f)
    if item not in it: fail("%s does not carry %s" % (f, item))
    elif it[item] & 0x8: fail("%s carries %s undroppable" % (f, item))

# Fence address fallback (the dead fence, his note lost): one block marks that
# the party left the Docks since the search prompt (IS#BTFenDead 2); a second,
# on the return, raises IS#BTTalk 9 once; IS#ISOLJ's state for it moves the
# quest to 5 with a journal entry. The start-talk block takes any IS#BTTalk
# above 0 but 6, which the check of that block above already covers.
lb = [(t, a) for t, a in blocks if 'SetGlobal("IS#BTFenDead","GLOBAL",2)' in a]
rb = [(t, a) for t, a in blocks if 'SetGlobal("IS#BTFenDead","GLOBAL",3)' in a]
if len(lb) != 1: fail("IS#ISOL.BCS needs exactly one block marking that the party left the Docks (IS#BTFenDead 2) (found %d)" % len(lb))
else:
    t, a = lb[0]
    for need in ('InParty(Myself)', 'Global("IS#BTFenDead","GLOBAL",1)', '!AreaCheck("AR1200")', 'Global("IS#BT","GLOBAL",4)'):
        if not has(t, need): fail("the left-the-Docks block lacks the trigger %s" % need)
if len(rb) != 1: fail("IS#ISOL.BCS needs exactly one dead-fence address fallback block (IS#BTFenDead 3) (found %d)" % len(rb))
else:
    t, a = rb[0]
    for need in ('InParty(Myself)', 'AreaCheck("AR1200")', 'Dead("IS#BTFEN")', 'Global("IS#BT","GLOBAL",4)',
                 'Global("IS#BTTalk","GLOBAL",0)', '!PartyHasItem("IS#BTNOT")', 'Global("IS#BTFenDead","GLOBAL",2)'):
        if not has(t, need): fail("the address fallback block lacks the trigger %s" % need)
    if 'SetGlobal("IS#BTFenDead","GLOBAL",3)' not in a: fail("the address fallback block does not set IS#BTFenDead 3")
    v = re.search(r'SetGlobal\("IS#BTTalk","GLOBAL",(\d+)\)', a)
    if not v or v.group(1) in ("0", "8"):
        fail("the address fallback block does not raise its own Isolde talk (IS#BTTalk, not 0 or 8)")
    else:
        fs = entries("IS#ISOLJ", r'(?<!!)Global\("IS#BTTalk","GLOBAL",%s\)' % v.group(1))
        if len(fs) != 1: fail("IS#ISOLJ needs exactly one state for IS#BTTalk %s (the address fallback), found %d" % (v.group(1), len(fs)))
        def addr5(x):
            "IS#BT 5 + IS#BTTalk 0 + a journal naming the house east of the Docks, its street door and Corlen"
            j = journal(x) or ""
            return ('SetGlobal("IS#BT","GLOBAL",5)' in x and 'SetGlobal("IS#BTTalk","GLOBAL",0)' in x
                    and "a house in the district east of the Docks" in j and "street door" in j and "Corlen" in j
                    and "Hollis" not in j and "Venn" not in j and "Aldren" not in j)
        for node in fs: walk(node, addr5, "address fallback talk")
        # The talk never says IS#BTTalked 1: Corlen still does not yield.
        for node in fs:
            for x in graph[node][1]:
                if 'IS#BTTalked' in x: fail("the address fallback talk touches IS#BTTalked (Corlen must not surrender)")

# Fence fallback: the note in the party's hands (anywhere), or the fence dead
# in AR1200, raises an Isolde talk; the note moves the quest to 5 with a
# journal entry, the body without a note points the party to search it.
nb = [(t, a) for t, a in blocks if 'PartyHasItem("IS#BTNOT")' in t and not re.search(r'!\s*PartyHasItem\("IS#BTNOT"\)', t)]
db = [(t, a) for t, a in blocks if re.search(r'(?<!!)Dead\("IS#BTFEN"\)', t) and not has(t, 'Global("IS#BTFenDead","GLOBAL",2)')]
if len(nb) != 1: fail("IS#ISOL.BCS needs exactly one block raising a talk when the party has the fence's note (found %d)" % len(nb))
if len(db) != 1: fail("IS#ISOL.BCS needs exactly one dead-fence block (found %d)" % len(db))
nv = dv = None
for lst, kind in ((nb, "note"), (db, "dead-fence")):
    if len(lst) != 1: continue
    t, a = lst[0]
    for need in ('InParty(Myself)', 'Global("IS#BT","GLOBAL",4)', 'Global("IS#BTTalk","GLOBAL",0)'):
        if not has(t, need): fail("the %s block lacks the trigger %s" % (kind, need))
    v = re.search(r'SetGlobal\("IS#BTTalk","GLOBAL",(\d+)\)', a)
    if not v or v.group(1) == "0": fail("the %s block does not raise an Isolde talk" % kind); continue
    if kind == "note":
        nv = v.group(1)
        if 'AreaCheck' in t: fail("the note block must work in any area (no AreaCheck)")
    else:
        dv = v.group(1)
        if not has(t, 'AreaCheck("AR1200")'): fail("the dead-fence block lacks AreaCheck(\"AR1200\")")
        g = [x for x in re.findall(r'(?<![!\w])Global\("(IS#BT\w+)","GLOBAL",0\)', t) if x not in ("IS#BTTalk",)]
        if not any('SetGlobal("%s","GLOBAL",1)' % x in a for x in g):
            fail("the dead-fence block has no once-guard set in its response")
if nv and dv and nv != dv: fail("the note and dead-fence blocks raise different talks (%s, %s)" % (nv, dv))
if nv:
    ns = entries("IS#ISOLJ", r'(?s)^(?=.*Global\("IS#BTTalk","GLOBAL",%s\))(?=.*(?<!!)PartyHasItem\("IS#BTNOT"\))' % nv)
    ds = entries("IS#ISOLJ", r'(?s)^(?=.*Global\("IS#BTTalk","GLOBAL",%s\))(?=.*!\s*PartyHasItem\("IS#BTNOT"\))(?=.*(?<!!)Dead\("IS#BTFEN"\))' % nv)
    # The same talk with the fence alive: neutral, and it keeps the quest
    # moving (IS#BTTalk 0, IS#BT stays 4 so his own talk still gives the address).
    als = entries("IS#ISOLJ", r'(?s)^(?=.*Global\("IS#BTTalk","GLOBAL",%s\))(?=.*!\s*PartyHasItem\("IS#BTNOT"\))(?=.*!\s*Dead\("IS#BTFEN"\))' % nv)
    if not ns: fail("IS#ISOLJ has no note state (IS#BTTalk %s with PartyHasItem IS#BTNOT)" % nv)
    if not ds: fail("IS#ISOLJ has no dead-fence state (IS#BTTalk %s without IS#BTNOT)" % nv)
    def note5(x):
        "IS#BT 5 + IS#BTTalk 0 + a journal naming the house east of the Docks and its door"
        j = journal(x) or ""
        return ('SetGlobal("IS#BT","GLOBAL",5)' in x and 'SetGlobal("IS#BTTalk","GLOBAL",0)' in x
                and "a house in the district east of the Docks" in j and "door" in j)
    for node in ns: walk(node, note5, "note talk")
    def search(x):
        "IS#BTTalk 0 + a journal saying to search the fence's body for a note"
        j = journal(x) or ""
        return ('SetGlobal("IS#BTTalk","GLOBAL",0)' in x and 'SetGlobal("IS#BT","GLOBAL"' not in x
                and "search" in j and "note" in j and "Docks" in j)
    for node in ds: walk(node, search, "dead-fence talk")
    if not als: fail('IS#ISOLJ has no live-fence state (IS#BTTalk %s without IS#BTNOT, !Dead("IS#BTFEN"))' % nv)
    def alive(x):
        "IS#BTTalk 0 and a journal entry, IS#BT unchanged"
        return ('SetGlobal("IS#BTTalk","GLOBAL",0)' in x and 'SetGlobal("IS#BT","GLOBAL"' not in x and journal(x))
    for node in als: walk(node, alive, "live-fence talk")
    for a_ in ds:
        for b_ in als:
            if graph[a_][0] == graph[b_][0]: fail("the dead-fence and live-fence states share a trigger")
    # The fence's repeat lines (fn_after): one when he talked, one when he did not.
    fa = [(t, b) for t, n_, b in states(fen) if 'GlobalGT("IS#BT","GLOBAL",4)' in t]
    f1 = [b for t, b in fa if re.search(r'(?<!!)Global\("IS#BTTalked","GLOBAL",1\)', t)]
    f0 = [b for t, b in fa if re.search(r'(?<!!)Global\("IS#BTTalked","GLOBAL",0\)', t)]
    if len(f1) != 1 or len(f0) != 1 or len(fa) != 2:
        fail("IS#BTFEN needs one after state for IS#BTTalked 1 and one for IS#BTTalked 0")
    elif re.search(r'SAY #(\d+)', f1[0]).group(1) == re.search(r'SAY #(\d+)', f0[0]).group(1):
        fail("the fence's two after states say the same line")
    # Path walk "the fence dies before he talks": dead block -> search talk ->
    # the party loots the note -> note block -> note talk -> IS#BT 5.
    if dv == nv and ds and ns:
        pass
    else:
        fail("the fence-dies path does not lead from his death to IS#BT 5")

# --- The hideout (AR1312) ----------------------------------------------------
gb = [(t, a) for t, a in blocks if 'CreateCreature("IS#BTLDR"' in a or 'CreateCreature("IS#BTTHG"' in a]
if len(gb) != 1:
    fail("IS#ISOL.BCS needs exactly one block creating the gang (found %d)" % len(gb))
else:
    t, a = gb[0]
    for need in ('AreaCheck("AR1312")', 'InParty(Myself)', 'Global("IS#BT","GLOBAL",5)', 'Global("IS#BTGang","GLOBAL",0)'):
        if not has(t, need): fail("the gang block lacks the trigger %s" % need)
    for need in ('SetGlobal("IS#BTGang","GLOBAL",1)', 'SetGlobal("IS#BT","GLOBAL",6)'):
        if need not in a: fail("the gang block lacks %s" % need)
    if not re.search(r'CreateCreature\("IS#BTLDR",\[152\.444\],\w+\)', a):
        fail("IS#BTLDR is not created at [152.444]")
    pts = re.findall(r'CreateCreature\("IS#BTTHG",\[(\d+\.\d+)\],\w+\)', a)
    if sorted(pts) != sorted(["456.348", "376.508", "280.540"]):
        fail("the gang block does not create three IS#BTTHG at [456.348], [376.508], [280.540]: %s" % pts)

for f, scr in (("IS#BTLDR.CRE", "IS#BTLDR"), ("IS#BTTHG.CRE", "IS#BTTHG")):
    if not os.path.exists(os.path.join(ov, f)): fail("override/%s missing" % f); continue
    if cre_field(f, 0x270, "<B") != 128: fail("%s is not created neutral (EA 128)" % f)
    if cre_field(f, 0x248, "s", 8) != scr: fail("%s override script is not %s" % (f, scr))
    if cre_field(f, 0x280, "s", 32) != scr: fail("%s script name is not %s" % (f, scr))
lv = cre_field("IS#BTLDR.CRE", 0x234, "<B") if os.path.exists(os.path.join(ov, "IS#BTLDR.CRE")) else 0
if not 6 <= lv <= 8: fail("the leader is level %d; want about 7" % lv)
tv = cre_field("IS#BTTHG.CRE", 0x234, "<B") if os.path.exists(os.path.join(ov, "IS#BTTHG.CRE")) else 0
if not 4 <= tv <= 5: fail("the thugs are level %d; want 4-5" % tv)

# Leader script: opens his talk on sight while neutral at IS#BT 6; surrenders
# below 25% HP only if the fence gave the hideout up through talk.
lb = bcs_blocks(ldr_bcs)
if not any(re.search(r'StartDialog(ue)?NoSet', a) and 'Global("IS#BT","GLOBAL",6)' in t and '!Allegiance(Myself,ENEMY)' in t
           and 'See(' in t for t, a in lb):
    fail("IS#BTLDR.BCS has no block opening his talk on sight at IS#BT 6 while not hostile")
sb = [(t, a) for t, a in lb if 'HPPercentLT(Myself,25)' in t]
if len(sb) != 1: fail("IS#BTLDR.BCS needs exactly one surrender block (HPPercentLT(Myself,25))")
else:
    t, a = sb[0]
    for need in ('Global("IS#BTTalked","GLOBAL",1)', 'Global("IS#BT","GLOBAL",6)'):
        if need not in t: fail("the surrender block lacks the trigger %s" % need)
    for need in ('ChangeEnemyAlly(Myself,NEUTRAL)', 'SetGlobal("IS#BT","GLOBAL",7)'):
        if need not in a: fail("the surrender block lacks %s" % need)
if not any(re.search(r'StartDialog(ue)?NoSet', a) and 'Global("IS#BT","GLOBAL",7)' in t
           and 'Global("IS#BTLeader","GLOBAL",0)' in t for t, a in lb):
    fail("IS#BTLDR.BCS has no block opening the surrender talk (IS#BT 7, IS#BTLeader 0)")
# The thugs turn hostile with him.
if not any('Global("IS#BTHostile","GLOBAL",1)' in t and 'Enemy()' in a for t, a in bcs_blocks(thg_bcs)):
    fail("IS#BTTHG.BCS has no block turning a thug hostile on IS#BTHostile 1")

# The leader's opening: every path turns the gang hostile and writes the
# journal (stage 6 is script-only).
lo = entries("IS#BTLDR", r'(?<!!)Global\("IS#BT","GLOBAL",6\)')
if not lo: fail("IS#BTLDR has no state for IS#BT 6")
def hostile(x):
    "Enemy(), IS#BTHostile 1 and a journal entry"
    return 'Enemy()' in x and 'SetGlobal("IS#BTHostile","GLOBAL",1)' in x and journal(x)
for node in lo: walk(node, hostile, "IS#BTLDR opening")

# Surrender: the after state leads to the choices. Fist below Chapter 7,
# "leave him tied" above Chapter 6, kill always; each hands over the ledger.
la = entries("IS#BTLDR", r'GlobalGT\("IS#BT","GLOBAL",6\)')
reps = []
for node in la:
    seen = set(); todo = [node]
    while todo:
        n = todo.pop()
        if n in seen or n not in graph: continue
        seen.add(n)
        for x in graph[n][1]:
            if 'REPLY' in x: reps.append(x)
            m = re.search(r'\bGOTO (\d+)', nocomm(x))
            if m and 'REPLY' not in x: todo.append((n[0], m.group(1)))
def leader(v): return [x for x in reps if 'SetGlobal("IS#BTLeader","GLOBAL",%d)' % v in x]
fist, kill, tied = leader(1), leader(2), leader(3)
if not fist or not all('GlobalLT("Chapter","GLOBAL",7)' in cond(x) for x in fist):
    fail("the Fist reply (IS#BTLeader 1) must exist and need GlobalLT(\"Chapter\",\"GLOBAL\",7)")
if not tied or not all('GlobalGT("Chapter","GLOBAL",6)' in cond(x) for x in tied):
    fail("the leave-him-tied reply (IS#BTLeader 3) must exist and need GlobalGT(\"Chapter\",\"GLOBAL\",6)")
if not kill or any('Chapter' in cond(x) for x in kill):
    fail("the kill reply (IS#BTLeader 2) must exist with no Chapter condition")
for x in fist + kill + tied:
    if 'GiveItem("IS#LEDG"' not in x: fail("a surrender choice does not hand over the ledger (GiveItem IS#LEDG)")
for ch in range(5, 9):
    on = [x for x in fist + tied if (ch < 7) == ('GlobalLT("Chapter","GLOBAL",7)' in cond(x))]
    if len(on) != 1: fail("Chapter %d: want exactly one of Fist / leave him tied" % ch)

# Isolde's script: leader dead at 6 -> 7; once he is dead or dealt with, the
# ledger talk (3); ledger-wait (6) back to 3 when the party has the ledger;
# the end talk on the quest timer or a rest (Ruling A).
dl = [(t, a) for t, a in blocks if re.search(r'(?<!!)Dead\("IS#BTLDR"\)', t) and 'Global("IS#BT","GLOBAL",6)' in t]
if len(dl) != 1: fail("IS#ISOL.BCS needs exactly one leader-dead block at IS#BT 6")
elif not all(n in dl[0][1] for n in ('SetGlobal("IS#BT","GLOBAL",7)', 'SetGlobal("IS#BTLeader","GLOBAL",0)')):
    fail("the leader-dead block does not set IS#BT 7 and IS#BTLeader 0")
lr = [(t, a) for t, a in blocks if 'SetGlobal("IS#BTTalk","GLOBAL",3)' in a and 'Global("IS#BT","GLOBAL",7)' in t]
if len(lr) != 1: fail("IS#ISOL.BCS needs exactly one block raising the ledger talk at IS#BT 7")
else:
    t = lr[0][0]
    for need in ('Global("IS#BTTalk","GLOBAL",0)', 'Dead("IS#BTLDR")', 'GlobalGT("IS#BTLeader","GLOBAL",0)', 'OR(2)'):
        if need not in t: fail("the ledger-raise block lacks %s" % need)
w6 = [(t, a) for t, a in blocks if 'Global("IS#BTTalk","GLOBAL",6)' in t and 'PartyHasItem("IS#LEDG")' in t
      and 'SetGlobal("IS#BTTalk","GLOBAL",3)' in a]
if len(w6) != 1: fail("IS#ISOL.BCS needs one block moving IS#BTTalk 6 to 3 once PartyHasItem(\"IS#LEDG\")")
st = [t for t, a in blocks if re.search(r'StartDialog(ue)?NoSet\(Player1\)', a) and 'GlobalGT("IS#BTTalk","GLOBAL",0)' in t]
if len(st) != 1 or '!Global("IS#BTTalk","GLOBAL",6)' not in st[0]:
    fail("the quest-talk start block does not exclude IS#BTTalk 6 (ledger-wait)")
tb = [(t, a) for t, a in blocks if 'SetGlobal("IS#BT","GLOBAL",9)' in a]
if len(tb) != 1: fail("IS#ISOL.BCS needs exactly one block moving IS#BT 8 to 9")
else:
    t, a = tb[0]
    for need in ('Global("IS#BT","GLOBAL",8)', 'RealGlobalTimerExpired("IS#BTTimer","GLOBAL")', 'Global("IS#BTTalk","GLOBAL",0)'):
        if need not in t: fail("the 8->9 block lacks %s" % need)
    if 'SetGlobal("IS#BTTalk","GLOBAL",5)' not in a: fail("the 8->9 block does not raise the end talk (IS#BTTalk 5)")

# Ledger talk (IS#BTTalk 3): with the ledger, the canon line and on to the
# bodies (IS#BTTalk 4); without, a journal entry and IS#BTTalk 6.
CANON = "Taken at the cemetery gate after the trouble: one old priest, for H. personally. Paid double."
ly = entries("IS#ISOLJ", r'(?s)^(?=.*Global\("IS#BTTalk","GLOBAL",3\))(?=.*(?<!!)PartyHasItem\("IS#LEDG"\))')
ln_all = entries("IS#ISOLJ", r'(?s)^(?=.*Global\("IS#BTTalk","GLOBAL",3\))(?=.*!\s*PartyHasItem\("IS#LEDG"\))')
# Two states without the ledger, exhaustive and exclusive on IS#BTLeader: Corlen
# handed it over (IS#BTLeader 1-3: Isolde finds it again herself, never ending at
# IS#BTTalk 6) and Corlen dead in the fight (IS#BTLeader 0: it is on his body).
lf = [n_ for n_ in ln_all if re.search(r'GlobalGT\("IS#BTLeader","GLOBAL",0\)', graph[n_][0])]
ln = [n_ for n_ in ln_all if n_ not in lf]
if len(lf) != 1: fail("IS#ISOLJ needs one handed-over ledger fallback state (IS#BTTalk 3, !PartyHasItem IS#LEDG, GlobalGT IS#BTLeader 0); found %d" % len(lf))
if len(ln) != 1: fail("IS#ISOLJ needs exactly one ledger-missing state for IS#BTLeader 0; found %d" % len(ln))
for n_ in ln:
    if not re.search(r'(?<![!T])Global\("IS#BTLeader","GLOBAL",0\)', graph[n_][0]):
        fail("the ledger-missing state must be limited to IS#BTLeader 0 (Corlen dead in the fight)")
for n_ in lf:
    for x in graph[n_][1]:
        c = nocomm(x)
        tgt = re.search(r'\bGOTO (\d+)', c)
        if 'GiveItemCreate("IS#LEDG"' not in x or not tgt or ("IS#ISOLJ", tgt.group(1)) not in ly:
            fail("the handed-over fallback must GiveItemCreate IS#LEDG and go on to the ledger talk (it must not end at IS#BTTalk 6)")
        if 'SetGlobal("IS#BTTalk","GLOBAL",6)' in x:
            fail("the handed-over fallback sets IS#BTTalk 6")
# The Fist reply: Corlen drops his inventory before he is destroyed.
if not re.search(r'DropInventory\(\)\s*DestroySelf\(\)', ldr):
    fail("IS#BTLDR: the Fist transition must run DropInventory() before DestroySelf()")
if not ly: fail("IS#ISOLJ has no ledger state (IS#BTTalk 3 with PartyHasItem IS#LEDG)")
if not ln: fail("IS#ISOLJ has no ledger-missing state (IS#BTTalk 3 without IS#LEDG)")
if CANON not in isolj: fail("IS#ISOLJ does not contain the ledger line verbatim")
def bury8(x):
    "IS#BT 8, IS#BTTalk 0, IS#BTBury, the IS#BTTimer and a journal entry"
    return ('SetGlobal("IS#BT","GLOBAL",8)' in x and 'SetGlobal("IS#BTTalk","GLOBAL",0)' in x
            and re.search(r'SetGlobal\("IS#BTBury","GLOBAL",[12]\)', x)
            # %is_talk_delay% (2700) decompiles to its GTIMES.IDS name
            and re.search(r'RealSetGlobalTimer\("IS#BTTimer","GLOBAL",(2700|NINE_HOURS)\)', x) and journal(x))
for node in ly:
    ex = walk(node, bury8, "ledger talk")
    if not any('SetGlobal("IS#BTTalk","GLOBAL",4)' in x for n2 in graph for x in graph[n2][1] if n2[0] == "IS#ISOLJ"):
        fail("the ledger talk never sets IS#BTTalk 4 (the bodies)")
    b1 = [x for x in ex if 'SetGlobal("IS#BTBury","GLOBAL",1)' in x]
    b2 = [x for x in ex if 'SetGlobal("IS#BTBury","GLOBAL",2)' in x]
    if not b1 or not all('AddexperienceParty(500)' in x and 'FadeToColor(' in x for x in b1):
        fail("the burial (IS#BTBury 1) needs a fade and AddexperienceParty(500)")
    if not b2: fail("the bodies talk has no refusal (IS#BTBury 2)")
for node in entries("IS#ISOLJ", r'(?<!!)Global\("IS#BTTalk","GLOBAL",4\)'):
    walk(node, bury8, "bodies talk")
if not entries("IS#ISOLJ", r'(?<!!)Global\("IS#BTTalk","GLOBAL",4\)'):
    fail("IS#ISOLJ has no state for IS#BTTalk 4 (the bodies)")
def wait6(x):
    "IS#BTTalk 6 and a journal entry naming the ledger and Gantolandan's House"
    j = journal(x) or ""
    return 'SetGlobal("IS#BTTalk","GLOBAL",6)' in x and "ledger" in j and "Gantolandan's House" in j
for node in ln: walk(node, wait6, "ledger-missing talk")

# End talk (IS#BTTalk 5): lines for every IS#BTLeader and IS#BTBury value,
# then IS#BT 10, the amulet, 2500 XP and the solved entry.
eo = entries("IS#ISOLJ", r'(?<!!)Global\("IS#BTTalk","GLOBAL",5\)')
if not eo: fail("IS#ISOLJ has no state for IS#BTTalk 5 (the end)")
def done(x):
    "IS#BT 10, IS#BTTalk 0, IS#JERG, AddexperienceParty(2500), the ledger removed once and SOLVED_JOURNAL"
    return (x.count('TakePartyItemAll("IS#LEDG")') == 1 and x.count('DestroyItem("IS#LEDG")') == 1 and'SetGlobal("IS#BT","GLOBAL",10)' in x and 'SetGlobal("IS#BTTalk","GLOBAL",0)' in x
            and 'GiveItemCreate("IS#JERG"' in x and 'AddexperienceParty(2500)' in x and 'SOLVED_JOURNAL' in x
            and 'UNSOLVED_JOURNAL' not in x)
for node in eo: walk(node, done, "end talk")
for var, vals in (("IS#BTLeader", range(0, 4)), ("IS#BTBury", range(1, 3))):
    for v in vals:
        if not re.search(r'IF ~\s*Global\("%s","GLOBAL",%d\)\s*~ THEN GOTO' % (var, v), isolj):
            fail("the end talk has no line for %s %d" % (var, v))

# Script-only stage changes lead to a talk that writes the next entry (Ruling C):
# 6 -> the leader's opening (checked above), 7 -> the ledger talk, 9 -> the end.
for t, a in blocks:
    if re.search(r'SetGlobal\("IS#BT","GLOBAL",(6|7|9)\)', a) and 'JOURNAL' in a:
        fail("a script block writes the journal")

# Items: the amulet is modest (+1 save vs. death only); the ledger and the
# note carry their text.
def itm(f):
    p = os.path.join(ov, f)
    return open(p, "rb").read() if os.path.exists(p) else None
tlk = open(os.path.join(game, "lang/en_US/dialog.tlk"), "rb").read()
tn, toff = struct.unpack_from("<II", tlk, 10)
def s(r):
    if r < 0 or r >= tn: return ""
    o, l = struct.unpack_from("<II", tlk, 18 + r * 26 + 18)
    return tlk[toff + o:toff + o + l].decode("latin1")
j = itm("IS#JERG.ITM")
if not j: fail("override/IS#JERG.ITM missing")
else:
    fo_, nh = struct.unpack_from("<I", j, 0x6a)[0], struct.unpack_from("<H", j, 0x68)[0]
    ne = struct.unpack_from("<H", j, 0x70)[0]
    eq = [struct.unpack_from("<HBBii", j, fo_ + i * 0x30) for i in range(ne)]
    if [(e[0], e[3]) for e in eq] != [(33, 1)]:
        fail("IS#JERG must have exactly one equipped effect, +1 save vs. death (opcode 33): %s" % eq)
    if nh: fail("IS#JERG has ability headers")
    if struct.unpack_from("<H", j, 0x1c)[0] != 1: fail("IS#JERG is not an amulet (category 1)")
l = itm("IS#LEDG.ITM")
if not l: fail("override/IS#LEDG.ITM missing")
elif CANON not in s(struct.unpack_from("<i", l, 0x54)[0]) or "H., at the old cemetery, Athkatla" not in s(struct.unpack_from("<i", l, 0x54)[0]):
    fail("IS#LEDG's description lacks the ledger line or 'H., at the old cemetery, Athkatla'")
for nm_, it_ in (("IS#LEDG", l), ("IS#BTNOT", itm("IS#BTNOT.ITM"))):
    if it_ and struct.unpack_from("<I", it_, 0x18)[0] & 1:
        fail("%s.ITM has the critical-item flag (0x18 bit 0); it must keep the template's flags" % nm_)
n = itm("IS#BTNOT.ITM")
if not n: fail("override/IS#BTNOT.ITM missing")
elif "Gantolandan's House" not in s(struct.unpack_from("<i", n, 0x54)[0]):
    fail("IS#BTNOT's description does not name Gantolandan's House")

# Elara (only with her mod): one line at the hideout, one after the burial.
ovl = {f.upper() for f in os.listdir(ov)}
if "ED#ELARB.DLG" in ovl and "ED#ELARJ.DLG" in ovl:
    if "EXTERN ~ED#ELARJ~" not in ldr: fail("Elara has no line at the hideout (IS#BTLDR, EXTERN ED#ELARJ)")
    if not any(any('SetGlobal("IS#BTBury","GLOBAL",1)' in x for x in trans(b_))
               and any("EXTERN ~ED#ELARJ~" in nocomm(x) for x in trans(b_)) for t, n_, b_ in states(isolj)):
        fail("Elara has no line after the burial (the burial state of IS#ISOLJ has no EXTERN ED#ELARJ)")

# Spoilers and journal coverage in the new dialogues.
for name, text in (("IS#BTFEN", fen), ("IS#BTLDR", ldr)):
    for w in ("Hollis", "Venn", "undead"):
        if w in text: fail("%s mentions '%s' (BG2 spoiler)" % (name, w))
    for t, n_, b in states(text):
        for x in trans(b):
            if 'SetGlobal("IS#BT","GLOBAL",' in x and not re.search(r'(UN)?SOLVED_JOURNAL', x):
                fail("%s state %s changes IS#BT without a journal entry" % (name, n_))

for b in bad: print("check: " + b)
sys.exit(1 if bad else 0)
PY

# Dialogue portraits of the fence and Corlen (lib/bodytrade.tpa).
python3 -I "$REPO_DIR/tools/tests/cre.py" "$GAME_DIR/override/IS#BTFEN.CRE" small_portrait=IS#FENS large_portrait=IS#FENL \
  >/dev/null || { echo "check: IS#BTFEN.CRE portraits are not IS#FENS/IS#FENL"; FAILED=1; }
python3 -I "$REPO_DIR/tools/tests/cre.py" "$GAME_DIR/override/IS#BTLDR.CRE" small_portrait=IS#CORLS large_portrait=IS#CORLL \
  >/dev/null || { echo "check: IS#BTLDR.CRE portraits are not IS#CORLS/IS#CORLL"; FAILED=1; }

# BG1 interjections never make her run the speaker's actions (Enemy(), LOCALS...),
# and I_C_T2 sits only on states whose transitions share their actions.
python3 -I "$REPO_DIR/tools/tests/ict-actions-check.py" "$O" "$REPO_DIR/IS_Isolde/bg1/dlg/interjections.d" IS#ISOLJ || FAILED=1

[ "$FAILED" = 0 ] && echo "bg1-checks: ok"
exit $FAILED
