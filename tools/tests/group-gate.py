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

Her six talks C (counter IS#TalkC, bg1/dlg/talks_c.d):

  talkc_states      one start state per C talk (IS#TalkC 1, 3 ... 17) with both
                    BG1 gates and three replies that each add 1 to IS#TalkC and
                    restart IS#TalkTimer; nothing reachable from them writes
                    IS#Talk, IS#TalkB, IS#Flirt or IS#FlirtEnd
  talkc_raise       every raise block needs the timer, both BG1 gates, an even
                    IS#TalkC and both old counters at the same one of 16, 6 (with
                    CHAPTER below 3) or 12 (with CHAPTER below 5); C3-C4 need
                    CHAPTER above 2, C5-C6 above 4, C7-C8 above 5, C9 CHAPTER 7 with IS#Talk9 2
                    (also in its start state); every value has a block
                    for each variant that can happen; all raise blocks come after
                    every old and B raise and skip block; one start block
  talkc_text        the text is in bg1_talks_c.tra at @10800 + 20*(n-1), inside
                    @10800-@10979, nothing hardcoded, no number shared with
                    another tra file

Her four flirt conversations (counter IS#FlirtTalk, bg1/dlg/flirt_group.d):

  flirt_gates       F1-F4 carry exactly the gates of the design, in the start
                    state and in the raise block, with both BG1 gates; one
                    FTimer start block, one F4 timer block, one start block
  flirt_no_old_write nothing reachable from an F state writes IS#Flirt,
                    IS#FlirtEnd or IS#Talk9
  flirt_raise_idle  every F raise block needs IS#Talk, IS#TalkB and IS#TalkC
                    even (no odd value of either) and the expired FTimer
  flirt_counter     only the "keep going" reply of F1-F3 adds 1 to IS#Flirt2
                    (once per conversation); F4 and every other state never
                    write it; every opening reply adds 1 to IS#FlirtTalk
  flirt_text        the text is in bg1_group.tra at @10200 + 40*(n-1), inside
                    @10200-@10399, nothing hardcoded; is_flirt_delay = 3600

Her five later banters with Elara and the flirt tease (bg1/dlg/elara_group.d,
compiled only if ED#ELARB.DLG exists; IS#ISOLB.d and ED#ELARB.d in DIR):

  elara2_order      banter n (IS#BElara2 n-1, n = 1-5) needs IS#BElara 8,
                    CHAPTER above 2 (1-2) or above 4 (3-5), both BG1 gates,
                    the timer, both speakers valid and in sight; they open
                    Elara first (1, 3, 5: ED#ELARB) and Isolde first (2, 4:
                    IS#ISOLB); every opening adds 1 to IS#BElara2 and
                    restarts IS#BElaraTimer; nothing else writes IS#BElara2
  tease_gate        IS#BTease 0 -> 1 after banter 13 (IS#BElara 8, IS#BElara2 5),
                    CHAPTER above 4, both flirt counters
                    above 0, neither flirt end 2, opened by Isolde, restarts
                    IS#BElaraTimer, both BG1 gates
  no_elara_bare     without ED#ELARB.d (no Elara installed): no ED#ELARB, no
                    IS#BElara2 and no IS#BTease in IS#ISOLB.d, the join file
                    or the script; and elara_group.d is compiled only inside
                    the ED#ELARB.DLG check of lib/bg1.tpa
  elara2_text       elara_group.d text is in bg1_group.tra at @10400 +
                    10*(n-1) (tease @10450), inside @10400-@10499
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
    if any(x for x in defined if x > 10799):
        fail("talkb_text: bg1_group.tra holds numbers above @10799 (talks @10000-@10199, flirt conversations @10200-@10399, Elara banters @10400-@10499, story scenes @10500-@10799)")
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

# =============================================================================
# Talks C1-C6
# =============================================================================
CC = r'(?<![!\w])Global\("IS#TalkC","GLOBAL",(\d+)\)'
WRITE_C = r'(?:SetGlobal|IncrementGlobal|SetGlobalTimer|RealSetGlobalTimer)\("IS#(?:Talk|TalkB|Flirt|FlirtEnd)"'
OLDB = r'(?<![!\w])Global\("IS#TalkB","GLOBAL",(\d+)\)'

cstarts = {}
for n, (trig, body) in states.items():
    for v in re.findall(CC, trig):
        if int(v) % 2:
            cstarts.setdefault(int(v), []).append(n)

for v in range(1, 18, 2):
    t = (v + 1) // 2
    if len(cstarts.get(v, [])) != 1:
        fail("talkc_states: no talkc%d: %d states start on IS#TalkC %d in %s" % (t, len(cstarts.get(v, [])), v, join))
        continue
    n = cstarts[v][0]
    trig, body = states[n]
    for g in BG1:
        if g not in trig:
            fail("talkc_states: talkc%d has no %s in its trigger" % (t, g))
    replies = re.findall(r"IF ([^\n]*?) THEN REPLY [^\n]*?DO ~([^~]*)~", body)
    if len(re.findall(r"THEN REPLY", body)) != 3 or len(replies) != 3:
        fail("talkc_states: talkc%d does not have 3 replies with actions" % t)
    for _, act in replies:
        if 'IncrementGlobal("IS#TalkC","GLOBAL",1)' not in act or TIMER not in act:
            fail("talkc_states: talkc%d has an opening reply that does not add 1 to IS#TalkC and restart IS#TalkTimer" % t)
    seen, todo = set(), [n]
    while todo:
        k = todo.pop()
        if k in seen or k not in states:
            continue
        seen.add(k)
        todo += [int(x) for x in re.findall(r"GOTO (\d+)", states[k][1])]
    for k in seen:
        if re.search(WRITE_C, states[k][1]):
            fail("talkc_states: talkc%d (state %d) writes IS#Talk, IS#TalkB, IS#Flirt or IS#FlirtEnd" % (t, k))

craises, cbegins = [], []
for i, (_, b) in enumerate(blocks):
    if 'IncrementGlobal("IS#TalkC","GLOBAL",1)' in b:
        craises.append(i)
    elif "StartDialog" in b and re.search(CC, b):
        cbegins.append(i)
if not craises:
    fail("talkc_raise: no raise block for IS#TalkC in IS#ISOL.baf")
if len(cbegins) != 1:
    fail("talkc_states: %d start blocks for IS#TalkC (want 1)" % len(cbegins))
else:
    vals = sorted(int(v) for v in re.findall(CC, blocks[cbegins[0]][1]))
    if vals != list(range(1, 18, 2)):
        fail("talkc_states: the start block does not name IS#TalkC 1, 3 ... 17: %s" % vals)
    for g in BG1 + ('!Global("IS#Talk9","GLOBAL",1)', "IsValidForPartyDialogue(Myself)", "IsValidForPartyDialogue(Player1)", "CombatCounter(0)", "!See([ENEMY])"):
        if g not in blocks[cbegins[0]][1]:
            fail("talkc_states: the C start block has no %s" % g)
    if cbegins[0] < max(begins + old_raise + raises + skips):
        fail("talkc_raise: the C start block comes before an old or B block")

ccov = {}
for i in craises:
    b = blocks[i][1]
    for g in BG1 + ("InParty(Myself)", 'RealGlobalTimerExpired("IS#TalkTimer","GLOBAL")'):
        if g not in b:
            fail("talkc_raise: a raise block has no %s:\n%s" % (g, b.strip()))
    vs = [int(v) for v in re.findall(CC, b)]
    olds = [int(x) for x in re.findall(OLD, b)]
    bs = [int(x) for x in re.findall(OLDB, b)]
    if not vs or any(v % 2 for v in vs):
        fail("talkc_raise: a raise block does not test an even IS#TalkC:\n" + b.strip())
        continue
    if len(olds) != 1 or olds[0] not in variants or bs != olds:
        fail("talkc_raise: a raise block does not have IS#Talk and IS#TalkB both at the same one of 16, 6 or 12:\n" + b.strip())
        continue
    if variants[olds[0]] and variants[olds[0]] not in b:
        fail("talkc_raise: IS#Talk %d without %s:\n%s" % (olds[0], variants[olds[0]], b.strip()))
    for v in vs:
        talk = v // 2 + 1
        if talk == 9:
            wants = ('Global("CHAPTER","GLOBAL",7)', 'Global("IS#Talk9","GLOBAL",2)')
        elif talk >= 7:
            wants = ('GlobalGT("CHAPTER","GLOBAL",5)',)
        elif talk >= 5:
            wants = ('GlobalGT("CHAPTER","GLOBAL",4)',)
        elif talk >= 3:
            wants = ('GlobalGT("CHAPTER","GLOBAL",2)',)
        else:
            wants = ()
        for want in wants:
            if want not in b:
                fail("talkc_raise: talk C%d (IS#TalkC %d) is raised without %s" % (talk, v, want))
        ccov.setdefault(v, set()).add(olds[0])
    if i < max(old_raise + raises + skips):
        fail("talkc_raise: a C raise block comes before an old or B raise or skip block")

for v in range(0, 18, 2):
    talk = v // 2 + 1
    want = {16} | ({6} if talk < 3 else set()) | ({12} if talk < 5 else set())
    if ccov.get(v, set()) != want:
        fail("talkc_raise: C%d (IS#TalkC %d) has raise blocks for old counters %s, want %s" % (talk, v, sorted(ccov.get(v, set())), sorted(want)))

ctra = rd(os.path.join(repo, "IS_Isolde", "tra", "english", "bg1_talks_c.tra"))
csrc = rd(os.path.join(repo, "IS_Isolde", "bg1", "dlg", "talks_c.d"))
if ctra is None or csrc is None:
    fail("talkc_text: bg1_talks_c.tra or talks_c.d is missing")
else:
    cdef = [int(x) for x in re.findall(r"^@(\d+)\s*=", ctra, re.M)]
    if len(cdef) != len(set(cdef)):
        fail("talkc_text: bg1_talks_c.tra defines a number twice")
    if any(not 10800 <= x <= 10979 for x in cdef):
        fail("talkc_text: bg1_talks_c.tra has a number outside @10800-@10979")
    tradir = os.path.join(repo, "IS_Isolde", "tra", "english")
    for fn in sorted(os.listdir(tradir)):
        if fn.endswith(".tra") and fn != "bg1_talks_c.tra":
            other = {int(x) for x in re.findall(r"^@(\d+)\s*=", rd(os.path.join(tradir, fn)) or "", re.M)}
            for x in sorted(other & set(cdef)):
                fail("talkc_text: @%d is defined in both bg1_talks_c.tra and %s" % (x, fn))
    cused = sorted({int(x) for x in re.findall(r"@(\d+)", re.sub(r"//[^\n]*", "", csrc))})
    for x in cused:
        if x not in cdef:
            fail("talkc_text: talks_c.d uses @%d, which bg1_talks_c.tra does not define" % x)
    for x in cdef:
        if x not in cused:
            fail("talkc_text: @%d is defined but never used" % x)
    for n in range(1, 10):
        base = 10800 + 20 * (n - 1)
        m = re.search(r"BEGIN talkc%d\n\s*SAY @(\d+)" % n, csrc)
        if not m or int(m.group(1)) != base:
            fail("talkc_text: talkc%d does not open with @%d" % (n, base))
    if re.search(r"SAY\s+~", csrc) or re.search(r"REPLY\s+~", csrc):
        fail("talkc_text: talks_c.d has hardcoded text")

# C9 (the Bhaal blood) waits for her Chapter 7 talk 9 and carries its chapter in the state itself.
if cstarts.get(17) and len(cstarts[17]) == 1:
    ctrig = states[cstarts[17][0]][0]
    for g in ('Global("CHAPTER","GLOBAL",7)', 'Global("IS#Talk9","GLOBAL",2)'):
        if g not in ctrig:
            fail("talkc_states: talkc9 has no %s in its trigger" % g)

# =============================================================================
# Flirt conversations F1-F4
# =============================================================================
FC = r'(?<![!\w])Global\("IS#FlirtTalk","GLOBAL",(\d+)\)'
FTIMER = 'RealSetGlobalTimer("IS#FTimer"'
WRITE_FLIRT = r'(?:SetGlobal|IncrementGlobal)\("IS#(?:Flirt|FlirtEnd|Talk9)"'
SAFE = ("IsValidForPartyDialogue(Myself)", "IsValidForPartyDialogue(Player1)", "CombatCounter(0)", "!See([ENEMY])")
EARLY = ('GlobalLT("IS#Talk9","GLOBAL",2)', 'Global("IS#FlirtEnd","GLOBAL",0)')
FGATES = {
    1: ('GlobalGT("IS#Flirt","GLOBAL",0)', 'GlobalGT("CHAPTER","GLOBAL",1)') + EARLY,
    2: ('GlobalGT("IS#Flirt","GLOBAL",1)', 'GlobalGT("CHAPTER","GLOBAL",2)') + EARLY,
    3: ('GlobalGT("IS#Flirt","GLOBAL",2)', 'GlobalGT("CHAPTER","GLOBAL",4)') + EARLY,
    4: ('Global("IS#Talk9","GLOBAL",2)', 'Global("IS#FlirtEnd","GLOBAL",1)', 'Global("CHAPTER","GLOBAL",7)'),
}

flirt2_ok = set()
fstarts = {}
for n, (trig, body) in states.items():
    for v in re.findall(FC, trig):
        if int(v) % 2:
            fstarts.setdefault(int(v), []).append(n)

for v in (1, 3, 5, 7):
    t = (v + 1) // 2
    if len(fstarts.get(v, [])) != 1:
        fail("flirt_gates: no F%d: %d states start on IS#FlirtTalk %d in %s" % (t, len(fstarts.get(v, [])), v, join))
        continue
    n = fstarts[v][0]
    trig, body = states[n]
    for g in BG1 + FGATES[t]:
        if g not in trig:
            fail("flirt_gates: F%d has no %s in its trigger" % (t, g))
    if t < 4 and 'Global("IS#FlirtEnd","GLOBAL",1)' in trig:
        fail("flirt_gates: F%d must not need IS#FlirtEnd 1" % t)
    # The opening line can run on into a second state (SAY @a = @b); the two
    # replies are in the first state, from the opener on, that has any.
    seen, todo, rstate = set(), [n], None
    while todo:
        k = todo.pop(0)
        if k in seen or k not in states:
            continue
        seen.add(k)
        if rstate is None and "THEN REPLY" in states[k][1]:
            rstate = k
        todo += [int(x) for x in re.findall(r"GOTO (\d+)", states[k][1])]
    rbody = states[rstate][1] if rstate is not None else ""
    if t < 4 and rstate is not None:
        flirt2_ok.add(rstate)
    replies = re.findall(r"THEN REPLY [^\n]*?DO ~([^~]*)~", rbody)
    if len(re.findall(r"THEN REPLY", rbody)) != 2 or len(replies) != 2:
        fail("flirt_counter: F%d has %d replies with actions (want 2)" % (t, len(re.findall(r"THEN REPLY", rbody))))
    keep = 0
    for act in replies:
        if 'IncrementGlobal("IS#FlirtTalk","GLOBAL",1)' not in act:
            fail("flirt_counter: F%d has an opening reply that does not add 1 to IS#FlirtTalk" % t)
        if t < 4 and FTIMER not in act:
            fail("flirt_counter: F%d has an opening reply that does not restart IS#FTimer" % t)
        if 'IncrementGlobal("IS#Flirt2","GLOBAL",1)' in act:
            keep += 1
        if re.search(r'IS#Flirt2', act) and 'IncrementGlobal("IS#Flirt2","GLOBAL",1)' not in act:
            fail("flirt_counter: F%d writes IS#Flirt2 other than by adding 1" % t)
    if t < 4 and keep != 1:
        fail("flirt_counter: F%d has %d replies that add 1 to IS#Flirt2 (want exactly 1, the keep-going reply)" % (t, keep))
    if t == 4 and keep:
        fail("flirt_counter: F4 must not write IS#Flirt2")
    for k in seen:
        if re.search(WRITE_FLIRT, states[k][1]):
            fail("flirt_no_old_write: F%d (state %d) writes IS#Flirt, IS#FlirtEnd or IS#Talk9" % (t, k))
        if k not in (n, rstate) and re.search(r'IncrementGlobal\("IS#Flirt2"|IS#FlirtTalk', states[k][1]):
            fail("flirt_counter: F%d answer state %d writes IS#Flirt2 or IS#FlirtTalk" % (t, k))

# IS#Flirt2 is written only in F1-F3, and read nowhere in BG1
for n, (trig, body) in states.items():
    if "IS#Flirt2" in body and n not in flirt2_ok:
        fail("flirt_counter: state %d writes IS#Flirt2 outside F1-F3" % n)
    if "IS#Flirt2" in trig:
        fail("flirt_counter: state %d reads IS#Flirt2 (a BG2 seed, read nowhere in BG1)" % n)
if re.search(r"(?<![\w])(?:Global|GlobalGT|GlobalLT)\w*\(\"IS#Flirt2\"", baf):
    fail("flirt_counter: IS#ISOL.baf reads IS#Flirt2")

fraise, ftimer, f4timer, fsettle, fbegin = {}, [], [], [], []
for i, (_, b) in enumerate(blocks):
    if 'IncrementGlobal("IS#FlirtTalk","GLOBAL",1)' in b:
        vs = [int(v) for v in re.findall(FC, b)]
        if len(vs) != 1 or vs[0] % 2:
            fail("flirt_gates: a flirt raise block does not test exactly one even IS#FlirtTalk:\n" + b.strip())
        else:
            fraise.setdefault(vs[0], []).append(i)
    elif FTIMER in b and 'IS#FTimerStarted' in b:
        ftimer.append(i)
    elif FTIMER in b and 'IS#F4Started' in b:
        f4timer.append(i)
    elif 'SetGlobal("IS#FlirtTalk"' in b:
        fsettle.append(i)
    elif "StartDialog" in b and re.search(FC, b):
        fbegin.append(i)

for v in (0, 2, 4, 6):
    t = v // 2 + 1
    if len(fraise.get(v, [])) != 1:
        fail("flirt_gates: %d raise blocks for F%d (IS#FlirtTalk %d), want 1" % (len(fraise.get(v, [])), t, v))
        continue
    b = blocks[fraise[v][0]][1]
    for g in BG1 + FGATES[t] + ("InParty(Myself)", 'RealGlobalTimerExpired("IS#FTimer","GLOBAL")'):
        if g not in b:
            fail("flirt_gates: the F%d raise block has no %s" % (t, g))
    if t < 4 and 'Global("IS#Talk9","GLOBAL",0)' not in b:
        fail("flirt_raise_idle: the F%d raise block does not need Global(\"IS#Talk9\",\"GLOBAL\",0) (talk 9 not ready)" % t)
    if t == 4 and 'Global("IS#F4Started","GLOBAL",1)' not in b:
        fail("flirt_gates: the F4 raise block does not wait for IS#F4Started 1")
    for k in range(1, 16, 2):
        for ctr in ("IS#Talk", "IS#TalkB"):
            if '!Global("%s","GLOBAL",%d)' % (ctr, k) not in b:
                fail("flirt_raise_idle: the F%d raise block does not need !Global(\"%s\",\"GLOBAL\",%d)" % (t, ctr, k))
    for k in range(1, 18, 2):
        if '!Global("IS#TalkC","GLOBAL",%d)' % k not in b:
            fail("flirt_raise_idle: the F%d raise block does not need !Global(\"IS#TalkC\",\"GLOBAL\",%d)" % (t, k))
    if re.search(WRITE_FLIRT, b):
        fail("flirt_no_old_write: the F%d raise block writes an old flirt global" % t)

if len(ftimer) != 1:
    fail("flirt_gates: %d blocks start IS#FTimer on her first pass (want 1)" % len(ftimer))
else:
    b = blocks[ftimer[0]][1]
    for g in BG1 + ("InParty(Myself)", 'Global("IS#FTimerStarted","GLOBAL",0)', 'GlobalGT("IS#Flirt","GLOBAL",0)',
                    'SetGlobal("IS#FTimerStarted","GLOBAL",1)'):
        if g not in b:
            fail("flirt_gates: the FTimer start block has no %s" % g)
if len(f4timer) != 1:
    fail("flirt_gates: %d blocks start the F4 delay (want 1)" % len(f4timer))
else:
    b = blocks[f4timer[0]][1]
    for g in BG1 + FGATES[4] + ("InParty(Myself)", 'Global("IS#F4Started","GLOBAL",0)', 'SetGlobal("IS#F4Started","GLOBAL",1)'):
        if g not in b:
            fail("flirt_gates: the F4 delay block has no %s" % g)
if len(fsettle) != 1:
    fail("flirt_gates: %d settle blocks (want 1: talk 9 done moves IS#FlirtTalk below 6 to 6)" % len(fsettle))
else:
    b = blocks[fsettle[0]][1]
    for g in BG1 + ("InParty(Myself)", 'Global("IS#Talk9","GLOBAL",2)', 'GlobalLT("IS#FlirtTalk","GLOBAL",6)',
                    'SetGlobal("IS#FlirtTalk","GLOBAL",6)'):
        if g not in b:
            fail("flirt_gates: the settle block has no %s" % g)
if len(fbegin) != 1:
    fail("flirt_gates: %d start blocks for IS#FlirtTalk (want 1)" % len(fbegin))
else:
    b = blocks[fbegin[0]][1]
    vals = sorted(int(v) for v in re.findall(FC, b))
    if vals != [1, 3, 5, 7]:
        fail("flirt_gates: the flirt start block does not name IS#FlirtTalk 1, 3, 5, 7: %s" % vals)
    for g in BG1 + SAFE + ('!Global("IS#Talk9","GLOBAL",1)', "InParty(Myself)"):
        if g not in b:
            fail("flirt_gates: the flirt start block has no %s" % g)
    later = [i for i in begins]
    if later and fbegin[0] < max(later):
        fail("flirt_gates: the flirt start block comes before the talk start blocks")
    if fraise and any(fbegin[0] < r for rs in fraise.values() for r in rs):
        fail("flirt_gates: the flirt start block comes before a flirt raise block")
if fsettle and fraise and any(fsettle[0] > r for rs in fraise.values() for r in rs):
    fail("flirt_gates: the settle block comes after a flirt raise block")
allb = [i for rs in fraise.values() for i in rs] + ftimer + f4timer + fsettle
if allb and old_raise and min(allb) < max(old_raise):
    fail("flirt_gates: a flirt block comes before an old raise block")
if allb and raises and min(allb) < max(raises + skips):
    fail("flirt_gates: a flirt block comes before a B raise or skip block")
if fbegin and begins and fbegin[0] < begins[0]:
    fail("flirt_gates: the flirt start block comes before the B start block")
if "IS#FlirtTalk" in baf and not re.search(r"RealSetGlobalTimer\(\"IS#FTimer\",\"GLOBAL\",(?:TWELVE_HOURS|3600)\)", baf):
    fail("flirt_gates: IS#FTimer is never started with is_flirt_delay (3600 s)")

# --- the text ----------------------------------------------------------------
fsrc = rd(os.path.join(repo, "IS_Isolde", "bg1", "dlg", "flirt_group.d"))
cfg = rd(os.path.join(repo, "IS_Isolde", "lib", "config.tpa"))
if fsrc is None or tra is None:
    fail("flirt_text: flirt_group.d or bg1_group.tra is missing")
else:
    defined = [int(x) for x in re.findall(r"^@(\d+)\s*=", tra, re.M)]
    ftext = [x for x in defined if 10200 <= x <= 10399]
    used = sorted({int(x) for x in re.findall(r"@(\d+)", re.sub(r"//[^\n]*", "", fsrc))})
    for x in used:
        if x not in defined:
            fail("flirt_text: flirt_group.d uses @%d, which bg1_group.tra does not define" % x)
        elif not 10200 <= x <= 10399:
            fail("flirt_text: flirt_group.d uses @%d, outside @10200-@10399" % x)
    for x in ftext:
        if x not in used:
            fail("flirt_text: @%d is defined but never used" % x)
    for n in range(1, 5):
        base = 10200 + 40 * (n - 1)
        m = re.search(r"BEGIN flirt%d\n\s*SAY @(\d+)" % n, fsrc)
        if not m or int(m.group(1)) != base:
            fail("flirt_text: flirt%d does not open with @%d" % (n, base))
        mine = [x for x in used if base <= x < base + 40]
        if not mine:
            fail("flirt_text: F%d uses no text inside @%d-@%d" % (n, base, base + 39))
    if re.search(r"SAY\s+~", fsrc) or re.search(r"REPLY\s+~", fsrc):
        fail("flirt_text: flirt_group.d has hardcoded text")
if cfg is None or not re.search(r"^OUTER_SET\s+is_flirt_delay\s*=\s*3600\b", cfg, re.M):
    fail("flirt_text: lib/config.tpa has no is_flirt_delay = 3600")

# =============================================================================
# Elara banters 9-13 and the flirt tease (IS#BElara2, IS#BTease)
# =============================================================================
def chain_states(text):
    out = []
    for m in re.finditer(r"^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN (\d+)[^\n]*\n(.*?)^END", text or "", re.M | re.S):
        out.append((m.group(1), m.group(3)))
    return out


isolb = rd(os.path.join(d, "IS#ISOLB.d"))
elarb = rd(os.path.join(d, "ED#ELARB.d"))
egrp = rd(os.path.join(repo, "IS_Isolde", "bg1", "dlg", "elara_group.d"))
bg1tpa = rd(os.path.join(repo, "IS_Isolde", "lib", "bg1.tpa")) or ""

# no_elara_bare: the repo side, always
m_blk = re.search(r"ACTION_IF \(FILE_EXISTS_IN_GAME ~ED#ELARB\.DLG~\) BEGIN(.*?)\nEND ELSE BEGIN", bg1tpa, re.S)
if not m_blk or "elara_group.d" not in m_blk.group(1):
    fail("no_elara_bare: lib/bg1.tpa does not compile elara_group.d inside ACTION_IF (FILE_EXISTS_IN_GAME ~ED#ELARB.DLG~)")
if bg1tpa.count("elara_group.d") > 1:
    fail("no_elara_bare: elara_group.d is named more than once in lib/bg1.tpa")

if elarb is None:
    # No Elara in this game: nothing of the later banters may be compiled.
    for name, text in (("IS#ISOLB.d", isolb), (join + ".d", dlg), ("IS#ISOL.baf", baf)):
        if text and (re.search(r"IS#BElara2|IS#BTease|ED#ELARB", text)):
            fail("no_elara_bare: %s refers to ED#ELARB, IS#BElara2 or IS#BTease although ED#ELARB.DLG is not installed" % name)
else:
    allst = [(t, b, "ED#ELARB") for t, b in chain_states(elarb)] + [(t, b, "IS#ISOLB") for t, b in chain_states(isolb)]
    EL = r'IsValidForPartyDialogue\("ED#E\w*"\)'
    E_SEE = r'See\("ED#E\w*"\)'
    opens = {1: "ED#ELARB", 2: "IS#ISOLB", 3: "ED#ELARB", 4: "IS#ISOLB", 5: "ED#ELARB"}
    TIMERS = 'RealSetGlobalTimer("IS#BElaraTimer","GLOBAL",'
    for n in range(1, 6):
        mine = [(t, b, f) for t, b, f in allst if re.search(r'(?<!!)Global\("IS#BElara2","GLOBAL",%d\)' % (n - 1), t)]
        if len(mine) != 1:
            fail("elara2_order: %d opening states for banter %d (IS#BElara2 %d), want 1" % (len(mine), n + 8, n - 1))
            continue
        t, b, f = mine[0]
        lab = "banter %d (IS#BElara2 %d)" % (n + 8, n - 1)
        if f != opens[n]:
            fail("elara2_order: %s opens from %s, want %s" % (lab, f, opens[n]))
        for g in BG1 + ('Global("IS#BElara","GLOBAL",8)', 'RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")',
                        'GlobalGT("CHAPTER","GLOBAL",%d)' % (2 if n <= 2 else 4)):
            if g not in t:
                fail("elara2_order: %s has no %s in its trigger" % (lab, g))
        if opens[n] == "ED#ELARB":
            if 'IsValidForPartyDialogue("IS#ISOL")' not in t or 'See("IS#ISOL")' not in t:
                fail("elara2_order: %s (Elara opens) needs IsValidForPartyDialogue and See of IS#ISOL" % lab)
        else:
            if not re.search(EL, t) or not re.search(E_SEE, t):
                fail("elara2_order: %s (Isolde opens) needs IsValidForPartyDialogue and See of Elara" % lab)
        if b.count('IncrementGlobal("IS#BElara2","GLOBAL",1)') != 1 or TIMERS not in b:
            fail("elara2_order: %s does not add 1 to IS#BElara2 and restart IS#BElaraTimer exactly once" % lab)
        if re.search(r'IncrementGlobal\("IS#BElara","GLOBAL"|SetGlobal\("IS#BElara"', b):
            fail("elara2_order: %s writes IS#BElara (the old counter)" % lab)
    for t, b, f in allst:
        if re.search(r'(?:SetGlobal|IncrementGlobal)\("IS#BElara2"', b) and not re.search(r'(?<!!)Global\("IS#BElara2"', t):
            fail("elara2_order: a state outside the five openings writes IS#BElara2")
    # tease
    ts = [(t, b, f) for t, b, f in allst if re.search(r'(?<!!)Global\("IS#BTease","GLOBAL",0\)', t)]
    if len(ts) != 1:
        fail("tease_gate: %d opening states for the tease, want 1" % len(ts))
    else:
        t, b, f = ts[0]
        if f != "IS#ISOLB":
            fail("tease_gate: the tease opens from %s, want IS#ISOLB (Isolde)" % f)
        for g in BG1 + ('GlobalGT("CHAPTER","GLOBAL",4)', 'Global("IS#BElara","GLOBAL",8)', 'Global("IS#BElara2","GLOBAL",5)', 'GlobalGT("ED#ElaraFlirt","GLOBAL",0)', 'GlobalGT("IS#Flirt","GLOBAL",0)',
                        '!Global("ED#ElaraFlirtEnd","GLOBAL",2)', '!Global("IS#FlirtEnd","GLOBAL",2)',
                        'RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")'):
            if g not in t:
                fail("tease_gate: the tease has no %s in its trigger" % g)
        if not re.search(EL, t) or not re.search(E_SEE, t):
            fail("tease_gate: the tease needs IsValidForPartyDialogue and See of Elara")
        if 'SetGlobal("IS#BTease","GLOBAL",1)' not in b or TIMERS not in b:
            fail("tease_gate: the tease does not set IS#BTease 1 and restart IS#BElaraTimer")
        if re.search(r'(?:SetGlobal|IncrementGlobal)\("(?:ED#ElaraFlirt\w*|IS#Flirt\w*|IS#BElara2?)"', b):
            fail("tease_gate: the tease writes a flirt counter or a banter counter")
    for t, b, f in allst:
        if "IS#BTease" in b and not re.search(r'(?<!!)Global\("IS#BTease","GLOBAL",0\)', t):
            fail("tease_gate: a state outside the tease writes IS#BTease")

# --- the text ----------------------------------------------------------------
if egrp is None:
    if elarb is not None:
        fail("elara2_text: bg1/dlg/elara_group.d is missing")
else:
    defined = [int(x) for x in re.findall(r"^@(\d+)\s*=", tra or "", re.M)]
    used = sorted({int(x) for x in re.findall(r"@(\d+)", re.sub(r"//[^\n]*", "", egrp))})
    for x in used:
        if x not in defined:
            fail("elara2_text: elara_group.d uses @%d, which bg1_group.tra does not define" % x)
        elif not 10400 <= x <= 10499:
            fail("elara2_text: elara_group.d uses @%d, outside @10400-@10499" % x)
    for x in [y for y in defined if 10400 <= y <= 10499]:
        if x not in used:
            fail("elara2_text: @%d is defined but never used" % x)
    for n in range(0, 6):
        base = 10400 + 10 * n
        if not re.search(r"@%d\b" % base, re.sub(r"//[^\n]*", "", egrp)):
            fail("elara2_text: elara_group.d does not open %s with @%d" % ("the tease" if n == 5 else "banter %d" % (n + 9), base))
    if re.search(r"(?:==\s*~[\w#]+~(?:\s+IF\s+~[^~]*~\s+THEN)?|THEN\s+~[\w#]+~\s+\w+)\s+~", re.sub(r"//[^\n]*", "", egrp)):
        fail("elara2_text: elara_group.d has hardcoded text")

# --- pacing: the new start blocks wait for the other companions' talk 9 and story scenes
# Spec order: talk 9 > story > flirt > talk. A talk 9 that stays 1 because its owner left the
# party must not block her (OR(2) !Talk9 1 / !InParty), and a ready story scene (IS#Story1-8,
# EM#Story1-8 at 1) goes before her B and flirt talks.
has_story = "IS#Story" in dlg
for label, idx in (("B talks", begins), ("flirt talks", fbegin)):
    if len(idx) != 1:
        fail("pacing_waits: %d start blocks for %s (want 1)" % (len(idx), label))
        continue
    b = blocks[idx[0]][1]
    for g, who in (("ED#ElaraTalk9", "ED#ELARA"), ("EM#Talk9", "EM#EVELY")):
        if not re.search(r'OR\(2\)\s+!Global\("%s","GLOBAL",1\)\s+!InParty\("%s"\)' % (g, who), b):
            fail("pacing_waits: %s start block lacks OR(2) !Global(%s 1) !InParty(%s)" % (label, g, who))
        if re.search(r'^\s*!Global\("%s","GLOBAL",1\)' % g, b, re.M) and not re.search(r'OR\(2\)\s+!Global\("%s"' % g, b):
            fail("pacing_waits: %s start block has a bare !Global(%s 1)" % (label, g))
    # (only when the scenes exist, that is with Elara's join file: a game without her has no story name)
    for pre in ("IS", "EM"):
        for k in range(1, 9):
            here = '!Global("%s#Story%d","GLOBAL",1)' % (pre, k) in b
            if has_story and not here:
                fail("pacing_waits: %s start block does not wait for %s#Story%d" % (label, pre, k))
            if not has_story and "%s#Story" % pre in b:
                fail("pacing_waits: %s start block names %s#Story%d although no scene is installed" % (label, pre, k))

if not failed:
    print("group-gate: all checks passed")
sys.exit(failed)
