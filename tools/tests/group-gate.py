#!/usr/bin/env python3
"""Checks of Isolde's eight new BG1 talks with the player (counter IS#TalkB).

Usage: python3 -I tools/tests/group-gate.py DIR [JOIN]

DIR holds the decompiled files of an installed game (WeiDU decompiles, see
bg1-checks.sh and eet-checks.sh): IS#ISOL.baf and her join file JOIN.d
(default IS#ISOLJ; IS#I2J on EET after EET_end). Prints "check: <reason>" lines
and exits 1 on a failure.

  talkb_states      one start state per B talk (IS#TalkB 1, 3 ... 15) with
                    both BG1 gates; every opening reply adds 1 to IS#TalkB and
                    restarts IS#TalkTimer; nothing reachable from them
                    writes IS#Talk, IS#Flirt or IS#FlirtEnd
  talkb_gates       B4-B6 need CHAPTER above 2, B7-B8 above 4, in every block that
                    raises, skips or starts them; every such block carries both
                    BG1 gates
  talkb_interleave  every raise and skip block needs the old counter even and
                    one of: 16; CHAPTER below 3 with 6; CHAPTER below 5 with 12
                    (the values the old raise blocks cannot move on from), every
                    value of IS#TalkB has a block for each variant that can
                    happen, and all of them come after every old raise block
  talkb_skip        B2 needs ED#ElaraTalkTimerStarted 1 and B4 needs EM#TalkTimerStarted 1 to be raised; when the
                    partner is unmet the turn is skipped (counter +2, no dialogue)
  talkb_text        the talk text is in bg1_group.tra at @10000 + 20*(n-1), and
                    inside @10000-@10199
"""
import os
import re
import sys

repo = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
d = sys.argv[1] if len(sys.argv) > 1 else "."
join = sys.argv[2] if len(sys.argv) > 2 else "IS#ISOLJ"
failed = 0


def fail(msg):
    global failed
    print("check: " + msg)
    failed = 1


def rd(p):
    try:
        return open(p, encoding="latin-1").read()
    except OSError:
        return None


baf = rd(os.path.join(d, "IS#ISOL.baf"))
dlg = rd(os.path.join(d, join + ".d"))
if baf is None:
    fail("IS#ISOL.baf was not decompiled")
if dlg is None:
    fail(join + ".d was not decompiled")
if baf is None or dlg is None:
    sys.exit(1)

BG1 = ('GlobalLT("CHAPTER","GLOBAL",8)', 'Global("SOD_fromimport","GLOBAL",0)')
CNT = r'(?<![!\w])Global\("IS#TalkB","GLOBAL",(\d+)\)'
OLD = r'(?<![!\w])Global\("IS#Talk","GLOBAL",(\d+)\)'
TIMER = 'RealSetGlobalTimer("IS#TalkTimer"'
WRITE_OLD = r'(?:SetGlobal|IncrementGlobal|SetGlobalTimer|RealSetGlobalTimer)\("IS#(?:Talk|Flirt|FlirtEnd)"'


def need_chapter(talk):
    return 'GlobalGT("CHAPTER","GLOBAL",4)' if talk >= 7 else (
        'GlobalGT("CHAPTER","GLOBAL",2)' if talk >= 4 else None)


# --- dialogue states -------------------------------------------------------
states = {}
order = []
for m in re.finditer(r"^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN (\d+)[^\n]*\n(.*?)^END", dlg, re.M | re.S):
    states[int(m.group(2))] = (m.group(1), m.group(3))
    order.append(int(m.group(2)))

starts = {}
for n, (trig, body) in states.items():
    for v in re.findall(CNT, trig):
        if int(v) % 2:
            starts.setdefault(int(v), []).append(n)

for v in range(1, 16, 2):
    if len(starts.get(v, [])) != 1:
        fail("talkb_states: no talkb%d: %d states start on IS#TalkB %d in %s" % ((v + 1) // 2, len(starts.get(v, [])), v, join))

for v, ns in sorted(starts.items()):
    if len(ns) != 1:
        continue
    n = ns[0]
    trig, body = states[n]
    label = "talkb%d" % ((v + 1) // 2)
    for g in BG1:
        if g not in trig:
            fail("talkb_states: %s has no %s in its trigger" % (label, g))
    replies = re.findall(r"IF ([^\n]*?) THEN REPLY [^\n]*?DO ~([^~]*)~", body)
    replies_all = re.findall(r"THEN REPLY", body)
    if len(replies_all) != 3 or len(replies) != 3:
        fail("talkb_states: %s has %d replies with actions (want 3)" % (label, len(replies_all)))
    for _, act in replies:
        if 'IncrementGlobal("IS#TalkB","GLOBAL",1)' not in act or TIMER not in act:
            fail("talkb_states: %s has an opening reply that does not add 1 to IS#TalkB and restart IS#TalkTimer" % label)
    # Everything reachable from the opening state.
    seen, todo = set(), [n]
    while todo:
        k = todo.pop()
        if k in seen or k not in states:
            continue
        seen.add(k)
        todo += [int(x) for x in re.findall(r"GOTO (\d+)", states[k][1])]
    for k in seen:
        if re.search(WRITE_OLD, states[k][1]):
            fail("talkb_states: %s (state %d) writes IS#Talk, IS#Flirt or IS#FlirtEnd" % (label, k))

# --- script blocks -----------------------------------------------------------
blocks = [(m.start(), m.group(0)) for m in re.finditer(r"^IF\n.*?^END", baf, re.M | re.S)]
old_raise = [i for i, (_, b) in enumerate(blocks) if 'IncrementGlobal("IS#Talk",' in b]
raises, skips, begins = [], [], []
for i, (_, b) in enumerate(blocks):
    if 'IncrementGlobal("IS#TalkB","GLOBAL",1)' in b:
        raises.append(i)
    elif 'IncrementGlobal("IS#TalkB","GLOBAL",2)' in b:
        skips.append(i)
    elif "StartDialog" in b and re.search(CNT, b):
        begins.append(i)

if not raises:
    fail("talkb_interleave: no raise block for IS#TalkB in IS#ISOL.baf")
if len(begins) != 1:
    fail("talkb_states: %d start blocks for IS#TalkB (want 1)" % len(begins))
else:
    vals = sorted(int(v) for v in re.findall(CNT, blocks[begins[0]][1]))
    if vals != list(range(1, 16, 2)):
        fail("talkb_states: the start block does not name IS#TalkB 1, 3 ... 15: %s" % vals)
    for g in BG1 + ('!Global("IS#Talk9","GLOBAL",1)', "IsValidForPartyDialogue(Myself)", "IsValidForPartyDialogue(Player1)", "CombatCounter(0)", "!See([ENEMY])"):
        if g not in blocks[begins[0]][1]:
            fail("talkb_states: the start block has no %s" % g)

variants = {16: None, 6: 'GlobalLT("CHAPTER","GLOBAL",3)', 12: 'GlobalLT("CHAPTER","GLOBAL",5)'}
covered = {}
for i in raises + skips + begins:
    b = blocks[i][1]
    for g in BG1:
        if g not in b:
            fail("talkb_gates: a block that touches IS#TalkB has no %s:\n%s" % (g, b.strip()))
    if i in begins:
        continue
    vs = [int(v) for v in re.findall(CNT, b)]
    if not vs or any(v % 2 for v in vs):
        fail("talkb_interleave: a raise or skip block does not test an even IS#TalkB:\n" + b.strip())
        continue
    if i in raises and 'RealGlobalTimerExpired("IS#TalkTimer","GLOBAL")' not in b:
        fail("talkb_interleave: a raise block does not wait for IS#TalkTimer:\n" + b.strip())
    if "InParty(Myself)" not in b:
        fail("talkb_interleave: a raise or skip block lacks InParty(Myself):\n" + b.strip())
    for v in vs:
        talk = v // 2 + 1
        g = need_chapter(talk)
        if g and g not in b:
            fail("talkb_gates: talk B%d (IS#TalkB %d) is raised or skipped without %s" % (talk, v, g))
    olds = [int(x) for x in re.findall(OLD, b)]
    if len(olds) != 1 or olds[0] not in variants:
        fail("talkb_interleave: a raise or skip block has not exactly one IS#Talk of 16, 6 or 12:\n" + b.strip())
        continue
    if variants[olds[0]] and variants[olds[0]] not in b:
        fail("talkb_interleave: IS#Talk %d without %s:\n%s" % (olds[0], variants[olds[0]], b.strip()))
    for v in vs:
        covered.setdefault((v, "skip" if i in skips else "raise"), set()).add(olds[0])
    if old_raise and i < max(old_raise):
        fail("talkb_interleave: a B block comes before an old raise block of IS#ISOL.baf")

# Which variants can happen for each value of IS#TalkB: variant 6 is
# CHAPTER below 3 and 12 is below 5, so a talk that needs CHAPTER above 2 never
# meets variant 6, and one that needs CHAPTER above 4 meets only variant 16.
for v in range(0, 16, 2):
    talk = v // 2 + 1
    want = {16} | ({6} if talk < 4 else set()) | ({12} if talk < 7 else set())
    kinds = ["raise"]
    if v in (2, 6):
        kinds.append("skip")
    for k in kinds:
        got = covered.get((v, k), set())
        if got != want:
            fail("talkb_interleave: B%d (IS#TalkB %d) has %s blocks for old counters %s, want %s" % (talk, v, k, sorted(got), sorted(want)))

# --- the partners ------------------------------------------------------------
for v, partner in ((2, "ED#ElaraTalkTimerStarted"), (6, "EM#TalkTimerStarted")):
    talk = v // 2 + 1
    for i in raises:
        b = blocks[i][1]
        if v in [int(x) for x in re.findall(CNT, b)]:
            if 'Global("%s","GLOBAL",1)' % partner not in b:
                fail("talkb_skip: B%d is raised without Global(\"%s\",\"GLOBAL\",1)" % (talk, partner))
            if len(re.findall(CNT, b)) != 1:
                fail("talkb_skip: the B%d raise block shares its block with another counter value" % talk)
    for i in skips:
        b = blocks[i][1]
        if v in [int(x) for x in re.findall(CNT, b)]:
            if 'Global("%s","GLOBAL",0)' % partner not in b:
                fail("talkb_skip: the B%d skip block has no Global(\"%s\",\"GLOBAL\",0)" % (talk, partner))
            if len(re.findall(CNT, b)) != 1:
                fail("talkb_skip: the B%d skip block names more than one counter value" % talk)
for i in skips:
    vs = [int(x) for x in re.findall(CNT, blocks[i][1])]
    if vs not in ([2], [6]):
        fail("talkb_skip: a skip block for IS#TalkB %s (only 2 and 6 may be skipped)" % vs)

# --- the text ----------------------------------------------------------------
tra = rd(os.path.join(repo, "IS_Isolde", "tra", "english", "bg1_group.tra"))
src = rd(os.path.join(repo, "IS_Isolde", "bg1", "dlg", "talks_group.d"))
if tra is None or src is None:
    fail("talkb_text: bg1_group.tra or talks_group.d is missing")
else:
    defined = [int(x) for x in re.findall(r"^@(\d+)\s*=", tra, re.M)]
    if len(defined) != len(set(defined)):
        fail("talkb_text: bg1_group.tra defines a number twice")
    text = [x for x in defined if 10000 <= x <= 10199]
    if any(x for x in defined if 10000 <= x <= 10799 and not (10000 <= x <= 10199)):
        fail("talkb_text: bg1_group.tra holds Isolde numbers outside @10000-@10199 (the flirt range comes later)")
    used = sorted({int(x) for x in re.findall(r"@(\d+)", re.sub(r"//[^\n]*", "", src))})
    for x in used:
        if x not in defined:
            fail("talkb_text: talks_group.d uses @%d, which bg1_group.tra does not define" % x)
        elif not 10000 <= x <= 10199:
            fail("talkb_text: talks_group.d uses @%d, outside @10000-@10199" % x)
    for x in text:
        if x not in used:
            fail("talkb_text: @%d is defined but never used" % x)
    for n in range(1, 9):
        base = 10000 + 20 * (n - 1)
        m = re.search(r"BEGIN talkb%d\n\s*SAY @(\d+)" % n, src)
        if not m or int(m.group(1)) != base:
            fail("talkb_text: talkb%d does not open with @%d" % (n, base))
    if re.search(r"SAY\s+~", src) or re.search(r"REPLY\s+~", src):
        fail("talkb_text: talks_group.d has hardcoded text")

if not failed:
    print("group-gate: all checks passed")
sys.exit(failed)
