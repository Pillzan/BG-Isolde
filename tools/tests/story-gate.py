#!/usr/bin/env python3
"""Checks of the eight story scenes with Elara, Isolde build (IS#Story1-8).

Usage: python3 -I tools/tests/story-gate.py DIR [JOIN] [AREA_PREFIX]

DIR holds the decompiled files of an installed game (WeiDU decompiles, see
bg1-checks.sh and eet-checks.sh): IS#ISOL.baf, her join file JOIN.d (default
IS#ISOLJ; IS#I2J on EET after EET_end) and, if Elara is installed,
ED#ELARJ.d. AREA_PREFIX is the BG1 area prefix of the platform: AR on BG:EE
(default), BG on EET. Prints "check: <reason>" lines and exits 1 on a failure.

The design is "Shared design: story scenes" (the trigger table); the one
deliberate difference is scene 5, see story_raise.

  story_raise       one raise block per scene, with the table's condition and
                    nothing weaker: InParty of Isolde and Elara, not
                    InParty("EM#EVELY"), both BG1 gates, the scene at 0, not
                    already played by the Evelyn build (EM#Story<n> 2), and no
                    earlier IS#Story<k> at 1. Scene 4 is raised in the eight
                    city areas of Baldur's Gate (the OR list of Evelyn's
                    world.baf) above Chapter 4; scene 5 in Chapter 6 once
                    Tethtoril has teleported the party out of the cell
                    (Global "Teth" above 0; TalkedToTethtoril 2 is set in the
                    prologue, so it cannot tell the arrest); scene 6 in
                    Chapter 7 with one OR(2) per companion (not in the party,
                    or her talk 9 is 2); scene 7 on SarevokBehavior above 0;
                    scene 8 on EnteredElderCity 1
  story_once        one start block per scene (StartDialogueNoSet(Player1)),
                    needing IS#Story<n> 1, not EM#Story<n> 2, both partners
                    valid for dialogue, Elara in the party, Evelyn out of it,
                    no combat, no enemy in sight, both BG1 gates; one start
                    state per scene in the join file with the same gates and
                    not while her talk 9 is ready, that sets IS#Story<n> 2 in its first transition; nothing else
                    writes IS#Story; nothing writes EM#Story
  story_drop        scenes 1-5: a block drops 1 to 3 when the chapter is past
                    the scene (above 3, 4, 5, 5, 6). Scenes 6-8 never drop on
                    the chapter. Every scene also drops 1 to 3 when the Evelyn
                    build played it (EM#Story<n> 2), so a scene that both
                    builds had ready cannot block the later ones for good
  story_ch7_order   the raise blocks of 6, 7, 8 need no earlier scene at 1,
                    and every start block needs no talk 9 of Elara or Isolde ready
                    (Evelyn is out of the party, her talk 9 is not read)
  story_top         every story block is above every other block of
                    IS#ISOL.baf (EXTEND_TOP), so a ready scene starts before
                    the talks
  story_text        the text is in bg1_group.tra at @10500 + 30 * (n - 1),
                    inside @10500-@10799, nothing hardcoded
  no_elara_bare     without ED#ELARJ.d (no Elara installed): no IS#Story in
                    the script or the join file; and story.d and story.baf are
                    compiled only inside the ED#ELARJ.DLG check of lib/bg1.tpa
"""
import os
import re
import sys

repo = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
d = sys.argv[1] if len(sys.argv) > 1 else "."
join = sys.argv[2] if len(sys.argv) > 2 else "IS#ISOLJ"
pre = sys.argv[3] if len(sys.argv) > 3 else "AR"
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
elarj = rd(os.path.join(d, "ED#ELARJ.d"))
if baf is None:
    fail("IS#ISOL.baf was not decompiled")
if dlg is None:
    fail(join + ".d was not decompiled")
if baf is None or dlg is None:
    sys.exit(1)

def no_elara_bare():
    """The source side of no_elara_bare, and without ED#ELARJ.d the installed side."""
    if elarj is None and ("IS#Story" in baf or "IS#Story" in dlg):
        fail("no_elara_bare: IS#Story in IS#ISOL.baf or %s.d although ED#ELARJ is not installed" % join)
    tpa = rd(os.path.join(repo, "IS_Isolde", "lib", "bg1.tpa")) or ""
    tpa_c = re.sub(r"//[^\n]*", "", tpa)
    for f in ("story.d", "story.baf"):
        if len(re.findall(re.escape(f), tpa_c)) != 1:
            fail("no_elara_bare: lib/bg1.tpa names %s %d times (want once)" % (f, len(re.findall(re.escape(f), tpa_c))))
    m = re.search(r"ACTION_IF\s*\(\s*FILE_EXISTS_IN_GAME\s+~ED#ELARJ\.DLG~\s*\)\s*BEGIN", tpa_c)
    if not m:
        fail("no_elara_bare: lib/bg1.tpa has no ACTION_IF (FILE_EXISTS_IN_GAME ~ED#ELARJ.DLG~) BEGIN")
    else:
        depth, pos, end = 1, m.end(), None
        for t in re.finditer(r"\b(BEGIN|END)\b", tpa_c[m.end():]):
            depth += 1 if t.group(1) == "BEGIN" else -1
            if depth == 0:
                end = m.end() + t.start()
                break
        inner = tpa_c[m.end():end] if end else ""
        for f in ("story.d", "story.baf"):
            if f not in inner:
                fail("no_elara_bare: %s is not inside the ED#ELARJ.DLG check of lib/bg1.tpa" % f)

# Without Elara nothing of the story scenes may exist; nothing else to check.
if elarj is None:
    no_elara_bare()
    if not failed:
        print("story-gate: all checks passed (no Elara: no story scenes)")
    sys.exit(failed)

BG1 = ('GlobalLT("CHAPTER","GLOBAL",8)', 'Global("SOD_fromimport","GLOBAL",0)')
ELARA = '"ED#ELARA"'
IS = 'Global("IS#Story%d","GLOBAL",%s)'
EMS = 'Global("EM#Story%d","GLOBAL",2)'


def parse_blocks(text):
    out = []
    for m in re.finditer(r"^IF\n(.*?)^THEN\n(.*?)^END", text, re.M | re.S):
        lines = [re.sub(r"\s*//.*$", "", l).strip() for l in m.group(1).split("\n") if l.strip()]
        conds, groups, i = [], [], 0
        while i < len(lines):
            mo = re.match(r"OR\((\d+)\)$", lines[i])
            if mo:
                n = int(mo.group(1))
                groups.append(lines[i + 1:i + 1 + n])
                i += 1 + n
            else:
                conds.append(lines[i])
                i += 1
        out.append({"pos": m.start(), "conds": conds, "groups": groups,
                    "act": m.group(2), "text": m.group(0)})
    return out


blocks = parse_blocks(baf)
for i, b in enumerate(blocks):
    b["i"] = i
# The B, C, flirt and place-dialogue (IS#WD) blocks also name the story globals (they wait for a ready scene), but
# they are talk blocks, not story blocks (group-gate.py checks them).
story = [b for b in blocks if ("IS#Story" in b["text"] or "EM#Story" in b["text"])
         and "IS#TalkB" not in b["text"] and "IS#TalkC" not in b["text"] and "IS#WD" not in b["text"] and "IS#FlirtTalk" not in b["text"]]


def sets(b, n, v):
    return 'SetGlobal("IS#Story%d","GLOBAL",%d)' % (n, v) in b["act"]


raise_b, start_b, drop_b, cross_b = {}, {}, {}, {}
for b in story:
    if "StartDialog" in b["act"]:
        for n in range(1, 9):
            if IS % (n, "1") in b["conds"]:
                start_b.setdefault(n, []).append(b)
        continue
    for n in range(1, 9):
        if sets(b, n, 1):
            raise_b.setdefault(n, []).append(b)
        if sets(b, n, 3):
            (cross_b if EMS % n in b["conds"] else drop_b).setdefault(n, []).append(b)
    if not any(sets(b, n, v) for n in range(1, 9) for v in (1, 3)):
        fail("story_once: a script block names IS#Story or EM#Story but neither raises, drops nor starts a scene:\n" + b["text"].strip())

if re.search(r'SetGlobal\("EM#Story', baf) or re.search(r'SetGlobal\("EM#Story', dlg):
    fail("story_once: something writes EM#Story (it is the Evelyn build's)")

# --- story_raise -------------------------------------------------------------
cities = ["%s%s" % (pre, c) for c in ("0100", "0200", "0300", "0600", "0700", "0800", "1100", "1300")]
S6 = ['Global("IS#Story6","GLOBAL",2)', 'Global("IS#Story6","GLOBAL",3)']
S7 = ['Global("IS#Story7","GLOBAL",2)', 'Global("IS#Story7","GLOBAL",3)']
TABLE = {
    1: (['Global("CHAPTER","GLOBAL",3)'], []),
    2: (['Global("CHAPTER","GLOBAL",4)'], []),
    3: (['Global("CHAPTER","GLOBAL",5)'], []),
    4: (['Global("CHAPTER","GLOBAL",5)'], [['AreaCheck("%s")' % c for c in cities]]),
    5: (['Global("CHAPTER","GLOBAL",6)', 'GlobalGT("Teth","GLOBAL",0)'], []),
    6: (['Global("CHAPTER","GLOBAL",7)'],
        [['!InParty(%s)' % ELARA, 'Global("ED#ElaraTalk9","GLOBAL",2)'],
         ['!InParty("IS#ISOL")', 'Global("IS#Talk9","GLOBAL",2)'],
         ['!InParty("EM#EVELY")', 'Global("EM#Talk9","GLOBAL",2)']]),
    7: (['GlobalGT("SarevokBehavior","GLOBAL",0)'], [S6]),
    8: (['Global("EnteredElderCity","GLOBAL",1)'], [S6, S7]),
}
for n in range(1, 9):
    bl = raise_b.get(n, [])
    if len(bl) != (2 if n == 6 else 1):
        fail("story_raise: %d raise blocks for scene %d (want %d)" % (len(bl), n, 2 if n == 6 else 1))
        continue
    want, wgroups = TABLE[n]
    variants = [(want, wgroups)]
    if n == 6:
        # The second way in: the palace event is near, no talk 9 needed.
        variants = [(want, wgroups), (['Global("CHAPTER","GLOBAL",7)', 'GlobalGT("SarevokBehavior","GLOBAL",0)'], [])]
    for b in bl:
        # Which variant is this block? The one whose group count matches.
        v = [x for x in variants if len(x[1]) == len(b["groups"])]
        if not v:
            fail("story_raise: scene %d raise block has %d OR groups" % (n, len(b["groups"])))
            continue
        want, wgroups = v[0]
        need = list(BG1) + ['InParty(Myself)', 'InParty(%s)' % ELARA, '!InParty("EM#EVELY")',
                           IS % (n, "0"), '!' + EMS % n] + want
        need += ['!' + IS % (k, "1") for k in range(1, n)]
        for c in need:
            if c not in b["conds"]:
                fail("story_raise: scene %d raise block lacks %s" % (n, c))
        got = sorted(sorted(g) for g in b["groups"])
        if got != sorted(sorted(g) for g in wgroups):
            fail("story_raise: scene %d raise block has OR groups %s, want %s" % (n, got, sorted(sorted(g) for g in wgroups)))
        extra = [c for c in b["conds"] if c not in need]
        if extra:
            fail("story_raise: scene %d raise block has conditions outside the table: %s" % (n, extra))
    if n == 6 and len(set(len(b["groups"]) for b in bl)) != 2:
        fail("story_raise: scene 6 needs one raise block with the three talk 9 groups and one without")

# Scene 7 cannot raise while scene 6 is 0 or 1; scene 8 not while 6 or 7 is.
for n, ks in ((7, (6,)), (8, (6, 7))):
    for b in raise_b.get(n, []):
        for k in ks:
            if sorted(sorted(g) for g in b["groups"] if any("IS#Story%d" % k in x for x in g)) != [sorted(['Global("IS#Story%d","GLOBAL",2)' % k, 'Global("IS#Story%d","GLOBAL",3)' % k])]:
                fail("story_ch7_order: scene %d can be raised while scene %d is 0 or 1" % (n, k))

# --- story_once --------------------------------------------------------------
SAFE = ["InParty(Myself)", "InParty(%s)" % ELARA, "!InParty(\"EM#EVELY\")",
        "IsValidForPartyDialogue(Myself)", "IsValidForPartyDialogue(%s)" % ELARA,
        "IsValidForPartyDialogue(Player1)", "CombatCounter(0)", "!See([ENEMY])",
        '!Global("ED#ElaraTalk9","GLOBAL",1)', '!Global("IS#Talk9","GLOBAL",1)'] + list(BG1)
# Evelyn is out of the party in this build, so her talk 9 (which stays 1 if she left with it
# ready) must not hold a scene back: no EM#Talk9 check in any start block.
for n in range(1, 9):
    bl = start_b.get(n, [])
    if len(bl) != 1:
        fail("story_once: %d start blocks for scene %d (want 1)" % (len(bl), n))
        continue
    b = bl[0]
    for c in SAFE + [IS % (n, "1"), '!' + EMS % n]:
        if c not in b["conds"]:
            fail("story_once: scene %d start block lacks %s" % (n, c))
    if any("EM#Talk9" in x for x in b["conds"] + [y for g in b["groups"] for y in g]):
        fail("story_once: scene %d start block reads EM#Talk9 (Evelyn is out of the party; her talk 9 can stay 1)" % n)
    # Scene 4 starts only in a city area and scene 5 only in Candlekeep, as in the raise and as Evelyn's build.
    if n == 4 and not any(sorted(g) == sorted('AreaCheck("%s")' % c for c in cities) for g in b["groups"]):
        fail("story_once: scene 4 start block lacks the city area OR list")
    if n == 5 and not any(len(g) >= 1 and all(re.match(r'AreaCheck\("%s26\d\d"\)$' % pre, x) for x in g) for g in b["groups"]):
        fail("story_once: scene 5 start block lacks the Candlekeep area OR list")
    if n not in (4, 5) and any(any("AreaCheck" in x for x in g) for g in b["groups"]):
        fail("story_once: scene %d start block has an area check (only scenes 4 and 5 do)" % n)
    if "StartDialogNoSet(Player1)" not in b["act"] and "StartDialogueNoSet(Player1)" not in b["act"]:
        fail("story_once: scene %d start block does not use StartDialogueNoSet(Player1)" % n)

states = {}
for m in re.finditer(r"^IF (?:WEIGHT #-?\d+ (?:/\*.*?\*/\s*)?)?~([^~]*)~ THEN BEGIN (\d+)[^\n]*\n(.*?)^END", dlg, re.M | re.S):
    states[int(m.group(2))] = (m.group(1), m.group(3))
if elarj is not None:
    for n in range(1, 9):
        st = [k for k, (t, _) in states.items() if re.search(r'(?<!!)Global\("IS#Story%d","GLOBAL",1\)' % n, t)]
        if len(st) != 1:
            fail("story_once: %d start states for scene %d in %s (want 1)" % (len(st), n, join))
            continue
        t, body = states[st[0]]
        for c in list(BG1) + ['!' + EMS % n, '!Global("IS#Talk9","GLOBAL",1)', 'InParty("ED#ELARA")', '!InParty("EM#EVELY")']:
            if c not in t:
                fail("story_once: the start state of scene %d lacks %s" % (n, c))
        # Every transition of the start state carries the action.
        trs = re.split(r"(?m)^\s+(?=IF ~)", body)
        trs = [x for x in trs if x.startswith("IF ~")]
        if not trs or not all('SetGlobal("IS#Story%d","GLOBAL",2)' % n in x for x in trs):
            fail("story_once: a transition of the start state of scene %d does not set IS#Story%d 2" % (n, n))
    # The only writers of 2 are the start states; of 1 and 3 the script.
    if re.search(r'SetGlobal\("IS#Story\d","GLOBAL",[13]\)', dlg):
        fail("story_once: the join file sets IS#Story to 1 or 3 (only the script does)")
if re.search(r'SetGlobal\("IS#Story\d","GLOBAL",2\)', baf):
    fail("story_once: the script sets IS#Story to 2 (only the dialogue does)")

# --- story_drop --------------------------------------------------------------
DROP = {1: 3, 2: 4, 3: 5, 4: 5, 5: 6}
for n in range(1, 9):
    bl = drop_b.get(n, [])
    if n in DROP:
        if len(bl) != 1:
            fail("story_drop: %d chapter drop blocks for scene %d (want 1)" % (len(bl), n))
        else:
            want = [IS % (n, "1"), 'GlobalGT("CHAPTER","GLOBAL",%d)' % DROP[n]]
            if sorted(bl[0]["conds"]) != sorted(want) or bl[0]["groups"]:
                fail("story_drop: scene %d drop block is %s, want %s" % (n, bl[0]["conds"], want))
    elif bl:
        fail("story_drop: scene %d has a drop block (it never drops on the chapter)" % n)
    cl = cross_b.get(n, [])
    if len(cl) != 1:
        fail("story_drop: %d Evelyn-played drop blocks for scene %d (want 1)" % (len(cl), n))
    else:
        want = [IS % (n, "1"), EMS % n]
        if sorted(cl[0]["conds"]) != sorted(want) or cl[0]["groups"]:
            fail("story_drop: scene %d Evelyn-played drop block is %s, want %s" % (n, cl[0]["conds"], want))

# --- story_ch7_order ---------------------------------------------------------
for n in (6, 7, 8):
    bl = raise_b.get(n, [])
    for b in bl:
        for k in range(1, n):
            if '!' + IS % (k, "1") not in b["conds"]:
                fail("story_ch7_order: scene %d is raised while scene %d may be ready" % (n, k))
        if any(sets(b, k, 3) for k in range(1, 9)):
            fail("story_ch7_order: scene %d raise block also drops a scene" % n)
for n, bl in start_b.items():
    for b in bl:
        for t9 in ('!Global("ED#ElaraTalk9","GLOBAL",1)', '!Global("IS#Talk9","GLOBAL",1)'):
            if t9 not in b["conds"]:
                fail("story_ch7_order: scene %d starts while a talk 9 may be ready (no %s)" % (n, t9))

# --- story_top ---------------------------------------------------------------
others = [b for b in blocks if b not in story]
if story and others:
    last_story = max(b["i"] for b in story)
    first_other = min(b["i"] for b in others)
    if last_story > first_other:
        fail("story_top: a story block (block %d) comes after another block of IS#ISOL.baf (block %d)" % (last_story, first_other))
if len(story) != 8 * 3 + 5 + 1:
    fail("story_top: %d story blocks in IS#ISOL.baf (want 30: 9 raise, 8 start, 5 chapter drops, 8 Evelyn-played drops)" % len(story))

# --- story_text --------------------------------------------------------------
tra = rd(os.path.join(repo, "IS_Isolde", "tra", "english", "bg1_group.tra"))
src = rd(os.path.join(repo, "IS_Isolde", "bg1", "dlg", "story.d"))
if tra is None or src is None:
    fail("story_text: bg1_group.tra or bg1/dlg/story.d is missing")
else:
    defined = [int(x) for x in re.findall(r"^@(\d+)\s*=", tra, re.M)]
    mine = [x for x in defined if 10500 <= x <= 10799]
    used = sorted({int(x) for x in re.findall(r"@(\d+)", re.sub(r"//[^\n]*", "", src))})
    for x in used:
        if x not in defined:
            fail("story_text: story.d uses @%d, which bg1_group.tra does not define" % x)
        elif not 10500 <= x <= 10799:
            fail("story_text: story.d uses @%d, outside @10500-@10799" % x)
    for x in mine:
        if x not in used:
            fail("story_text: @%d is defined but never used" % x)
    clean = re.sub(r"//[^\n]*", "", src)
    for n in range(1, 9):
        base = 10500 + 30 * (n - 1)
        if not re.search(r"story%d\b[^\n]*\n\s*@%d\b" % (n, base), clean):
            fail("story_text: story%d does not open with @%d" % (n, base))
        if not any(base <= x < base + 30 for x in used):
            fail("story_text: scene %d uses no text in @%d-@%d" % (n, base, base + 29))
        # 2-3 player replies per scene
        reps = re.findall(r"^\s*(?:\+\+|\+ ~[^~]*~ \+)\s*@(\d+)", clean, re.M)
        mine_r = [r for r in reps if base <= int(r) < base + 30]
        if len(mine_r) not in (2, 3):
            fail("story_text: scene %d has %d player replies (want 2 or 3)" % (n, len(mine_r)))
    if re.search(r"==\s*~?[\w#]+~?\s+(?:IF\s+~[^~]*~\s+THEN\s+)?~", clean) or re.search(r"\+\+\s*~", clean):
        fail("story_text: story.d has hardcoded text")

no_elara_bare()
if not failed:
    print("story-gate: all checks passed")
sys.exit(failed)
