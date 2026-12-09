#!/usr/bin/env python3
"""Checks of Isolde's four place dialogues (IS#WDCandle, IS#WDUnder, IS#WDUlgoth, IS#WDBaldur).

Usage: python3 -I tools/tests/world-gate.py DIR [JOIN] [AREA_PREFIX]

DIR holds the decompiled files of an installed game (see bg1-checks.sh and
eet-checks.sh): IS#ISOL.baf and her join file JOIN.d (default IS#ISOLJ;
IS#I2J on EET after EET_end). AREA_PREFIX is the BG1 area prefix of the
platform: AR on BG:EE (default), BG on EET. Prints "check: <reason>" lines and
exits 1 on a failure.

  places_raise   one raise block per place: both BG1 gates, she in the party,
                 she and the player able to talk, no combat, no enemy in sight,
                 not asleep, the shared timer IS#WTimer expired, the place's
                 area(s), IS#WD<Name> 0; it sets the global to 1 and the timer to
                 3 s. Candlekeep needs CHAPTER above 5 and the Undercity above 6
  places_start   one start block per place with the same safety, the area, the
                 global at 1, IS#WTimer restarted and StartDialogueNoSet(Player1);
                 all of them come after every other block that starts a dialogue
                 (talks, flirt, story, Body Trade: a ready talk goes first)
  places_areas   Candlekeep catacombs <P>2619, maze and Undercity <P>0123 and
                 <P>0125, Ulgoth's Beard <P>1000, Balduran's Isle <P>2000
                 (each read from the ARE files of an EET game: the catacombs
                 hold the false Gorion and the doppelganger, <P>0123 sets
                 EnteredElderCity, <P>0125 creates Sarevok)
  places_states  one start state per place with both BG1 gates, three replies that
                 each set the global to 2 and restart IS#WTimer; nothing
                 reachable from them writes IS#Talk, IS#TalkB, IS#TalkC,
                 IS#Talk9, IS#Flirt or IS#FlirtEnd
  places_text    the text is in bg1_places.tra at @11000 + 20*(n-1), inside
                 @11000-@11079, used, shared with no other tra file, none hardcoded
"""
import os
import re
import sys

repo = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
d = sys.argv[1] if len(sys.argv) > 1 else "."
join = sys.argv[2] if len(sys.argv) > 2 else "IS#ISOLJ"
P = sys.argv[3] if len(sys.argv) > 3 else "AR"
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
if baf is None or dlg is None:
    fail("IS#ISOL.baf or %s.d was not decompiled" % join)
    sys.exit(1)

PLACES = [("Candle", ["2619"], 5), ("Under", ["0123", "0125"], 6), ("Ulgoth", ["1000"], None), ("Baldur", ["2000"], None)]
BG1 = ('GlobalLT("CHAPTER","GLOBAL",8)', 'Global("SOD_fromimport","GLOBAL",0)')
SAFE = BG1 + ("InParty(Myself)", "IsValidForPartyDialogue(Myself)", "IsValidForPartyDialogue(Player1)",
              "CombatCounter(0)", "!See([ENEMY])", "!StateCheck(Myself,STATE_SLEEPING)",
              'RealGlobalTimerExpired("IS#WTimer","GLOBAL")', '!Global("IS#Talk9","GLOBAL",1)')
blocks = [(m.start(), m.group(0)) for m in re.finditer(r"^IF\n.*?^END", baf, re.M | re.S)]


def mine(name, kind):
    out = []
    for i, (_, b) in enumerate(blocks):
        if ('Global("IS#WD%s","GLOBAL",%d)' % (name, 0 if kind == "raise" else 1)) in b:
            if (kind == "raise" and 'SetGlobal("IS#WD%s","GLOBAL",1)' % name in b) or (kind == "start" and "StartDialog" in b):
                out.append(i)
    return out


start_idx = []
for name, codes, chap in PLACES:
    for kind in ("raise", "start"):
        idx = mine(name, kind)
        label = "places_" + kind
        if len(idx) != 1:
            fail("%s: %d %s blocks for IS#WD%s (want 1)" % (label, len(idx), kind, name))
            continue
        b = blocks[idx[0]][1]
        for g in SAFE:
            if g not in b:
                fail("%s: the %s block of IS#WD%s has no %s" % (label, kind, name, g))
        found = sorted(re.findall(r'AreaCheck\("%s(\d+)"\)' % P, b))
        if found != sorted(codes):
            fail("places_areas: the %s block of IS#WD%s checks areas %s, want %s" % (kind, name, found, sorted(codes)))
        if chap is not None and 'GlobalGT("CHAPTER","GLOBAL",%d)' % chap not in b:
            fail("%s: the %s block of IS#WD%s lacks GlobalGT(CHAPTER, %d)" % (label, kind, name, chap))
        if kind == "raise" and 'RealSetGlobalTimer("IS#WTimer","GLOBAL",3)' not in b:
            fail("places_raise: the raise block of IS#WD%s does not set the 3 s timer" % name)
        if kind == "start":
            start_idx.append(idx[0])
            if "StartDialogNoSet(Player1)" not in b or 'RealSetGlobalTimer("IS#WTimer"' not in b:
                fail("places_start: the start block of IS#WD%s lacks StartDialogueNoSet(Player1) or the timer restart" % name)
        if re.search(r'IS#(Talk|TalkB|TalkC|Flirt|FlirtEnd|FlirtTalk)"', b.replace("IS#Talk9", "")) and kind == "raise":
            fail("places_raise: the raise block of IS#WD%s writes or reads a talk counter" % name)

# (the SoD block, CHAPTER above 7, belongs to another chapter and may come last)
others = [i for i, (_, b) in enumerate(blocks) if "StartDialog" in b and "IS#WD" not in b and "IS#SoDFlirt" not in b]
if start_idx and others and min(start_idx) < max(others):
    fail("places_start: a place start block comes before another dialogue start block")
if 'RealSetGlobalTimer("IS#WTimer","GLOBAL",' not in baf or 'Global("IS#WTimerStarted","GLOBAL",0)' not in baf:
    fail("places_raise: no block starts IS#WTimer on her first pass")

# --- dialogue states ---------------------------------------------------------
states = {}
for m in re.finditer(r"^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN (\d+)[^\n]*\n(.*?)^END", dlg, re.M | re.S):
    states[int(m.group(2))] = (m.group(1), m.group(3))
WRITE = r'(?:SetGlobal|IncrementGlobal|SetGlobalTimer|RealSetGlobalTimer)\("IS#(?:Talk|TalkB|TalkC|Talk9|Flirt|FlirtEnd)"'
for name, _, _ in PLACES:
    st = [n for n, (t, _) in states.items() if 'Global("IS#WD%s","GLOBAL",1)' % name in t]
    if len(st) != 1:
        fail("places_states: %d states start on IS#WD%s 1 in %s (want 1)" % (len(st), name, join))
        continue
    trig, body = states[st[0]]
    for g in BG1:
        if g not in trig:
            fail("places_states: the IS#WD%s state has no %s" % (name, g))
    reps = re.findall(r"THEN REPLY [^\n]*?DO ~([^~]*)~", body)
    if len(re.findall(r"THEN REPLY", body)) != 3 or len(reps) != 3:
        fail("places_states: the IS#WD%s state does not have 3 replies with actions" % name)
    for act in reps:
        if 'SetGlobal("IS#WD%s","GLOBAL",2)' % name not in act or 'RealSetGlobalTimer("IS#WTimer"' not in act:
            fail("places_states: an opening reply of IS#WD%s does not set it to 2 and restart IS#WTimer" % name)
    seen, todo = set(), [st[0]]
    while todo:
        k = todo.pop()
        if k in seen or k not in states:
            continue
        seen.add(k)
        todo += [int(x) for x in re.findall(r"GOTO (\d+)", states[k][1])]
    for k in seen:
        if re.search(WRITE, states[k][1]):
            fail("places_states: IS#WD%s (state %d) writes a talk or flirt global" % (name, k))

# --- text --------------------------------------------------------------------
tradir = os.path.join(repo, "IS_Isolde", "tra", "english")
tra = rd(os.path.join(tradir, "bg1_places.tra"))
src = rd(os.path.join(repo, "IS_Isolde", "bg1", "dlg", "places.d"))
if tra is None or src is None:
    fail("places_text: bg1_places.tra or places.d is missing")
else:
    defined = [int(x) for x in re.findall(r"^@(\d+)\s*=", tra, re.M)]
    if len(defined) != len(set(defined)):
        fail("places_text: bg1_places.tra defines a number twice")
    if any(not 11000 <= x <= 11079 for x in defined):
        fail("places_text: bg1_places.tra has a number outside @11000-@11079")
    for fn in sorted(os.listdir(tradir)):
        if fn.endswith(".tra") and fn != "bg1_places.tra":
            other = {int(x) for x in re.findall(r"^@(\d+)\s*=", rd(os.path.join(tradir, fn)) or "", re.M)}
            for x in sorted(other & set(defined)):
                fail("places_text: @%d is defined in both bg1_places.tra and %s" % (x, fn))
    used = sorted({int(x) for x in re.findall(r"@(\d+)", re.sub(r"//[^\n]*", "", src))})
    for x in used:
        if x not in defined:
            fail("places_text: places.d uses @%d, which bg1_places.tra does not define" % x)
    for x in defined:
        if x not in used:
            fail("places_text: @%d is defined but never used" % x)
    for n, (name, _, _) in enumerate(PLACES):
        m = re.search(r"IS#WD%s\",\"GLOBAL\",1\)[^\n]*THEN BEGIN \w+\n\s*SAY @(\d+)" % name, src)
        if not m or int(m.group(1)) != 11000 + 20 * n:
            fail("places_text: the %s state does not open with @%d" % (name, 11000 + 20 * n))
    if re.search(r"SAY\s+~", src) or re.search(r"REPLY\s+~", src):
        fail("places_text: places.d has hardcoded text")

if not failed:
    print("world-gate: all checks passed")
sys.exit(failed)
