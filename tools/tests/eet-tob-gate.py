# Checks of Throne of Bhaal on EET (lib/tob.tpa, lib/eet.tpa; Task 9), run by
# eet-checks.sh on the decompiled files in DIR:
#
#   python3 -I eet-tob-gate.py DIR [MERGED]
#
# MERGED is 1 (the default) when EET_end is installed after the mod, so her ToB
# join file IS#I25J is part of IS#I2J, and 0 before EET_end (IS#I25J stands alone).
#
# Prints "check: <reason>" lines and exits 1 on failure.
#  - FATESP.DLG, state 6: exactly one reply that sets IS#I2Summoned 1 (alive,
#    not in the party, not in the pocket plane, IS#I2Summoned 0; GOTO the
#    "As you wish" state that AddXP2DA's and leaves), and exactly one reply for
#    Dead("IS#ISOL") that goes to the vanilla "dead" state, the one EET's own
#    Dead() replies go to. Nothing else in FATESP names her (EET's list has no
#    entry for her: no double entry).
#  - AR4000.BCS: EET's ToB start never names her.
#  - AR4500.BCS: the creature case (she exists: IS#I2Spawned 1 or
#    BeenInParty, alive, not in the party: MoveGlobal, IS#EETTobMoved 1), the
#    stranger case (IS#I2Spawned 0, !BeenInParty: CreateCreature("IS#I2T")),
#    both guarded by IS#I2Summoned 1 and IS#I2SpawnPlane 0 and setting it to 1;
#    the fix-up block once she stands in AR4500 (IS#EETTobMoved 1 -> 3:
#    DEFAULT cleared, ChangeAIScript("IS#I225",OVERRIDE)), and IS#I2Met 1 for
#    a BG1/SoD companion (BeenInParty) so IS#I25P greets her as known.
#    The creature case starts IS#EETTobLostTimer (at least 10 s); one fallback
#    block (IS#EETTobMoved 1, timer expired, she is alive, not in the party
#    and not in AR4500) creates IS#I2T instead, after IS#EETTobMoved 4.
#  - IS#I225.BCS (EET): every SoA talk state of IS#I2J that a ready (odd)
#    SoA counter would let play on a click in ToB (EET_end makes IS#I2J her
#    ToB join file; IS#I2Friend, IS#I2Rom, IS#I2After, IS#I2Clue, IS#I2Recon)
#    is closed by a Continue() block above the first StartDialog block that
#    brings that counter back by one, and none of those blocks touches a
#    counter ToB raises or reads as its own (IS#I2RomOther, IS#I25...). The
#    other-romance talk (IS#I2RomOther 1) exists in SoA (IS#I2TalkTimer) and in
#    ToB (IS#I25Timer): SoA's is SoA-only (Chapter below 20), ToB's has no gate.
#  - IS#I225.BCS: her own fix-up (IS#EETTobMoved 3 -> 2 as the last action:
#    scripts, SetDialogue("IS#I25P"), talked-to 0, EA, specifics, bd_joined,
#    IS#MERCY -> IS#MERC2, IS#I2Spawned 1), above the greeting.
#  - IS#I225.BCS: the ToB XP floor (2500000, as EET's XP_ToB block: InParty,
#    XPLT(Myself), once per LOCALS), and a hold block for IS#EETTobMoved 1
#    above the summoned greeting, so she cannot greet with her SoA dialogue
#    before AR4500 has fixed her up.
#  - IS#I2.BCS: the ToB override switch at chapter 19, one block in the party and
#    one out of it, above every block that can start a dialogue (EET's
#    25DIALOG.2DA has no override column, so these blocks are the mechanism on
#    EET).
import os, re, sys

d = sys.argv[1]
merged = (sys.argv[2] if len(sys.argv) > 2 else "1") == "1"
bad = []
def fail(m): bad.append(m)
def read(name):
    p = os.path.join(d, name)
    if not os.path.exists(p):
        fail(f"{name} was not decompiled"); return None
    return open(p, encoding="latin-1").read()

def blocks(txt):
    out = []
    for m in re.finditer(r"^IF\n(.*?)^THEN\n(.*?)^END", txt, re.M | re.S):
        clean = lambda s: [re.sub(r"\s*//.*$", "", l).strip() for l in s.splitlines()]
        trig = [l for l in clean(m.group(1)) if l]
        acts = [l for l in clean(m.group(2)) if l and not l.startswith("RESPONSE")]
        out.append((trig, acts))
    return out

def low(xs): return [x.lower() for x in xs]
# WeiDU decompiles a timer length by GTIMES.IDS: 15 is THREE_MINUTES (the
# lost-Elara timers, read as real seconds).
def has(xs, s): return any(x.lower().startswith(s.lower()) for x in xs)
def same(xs, ys): return sorted(low(xs)) == sorted(low(ys))

def self_fixup(fname, bl, flag, dlg, extra):
    """As in eet-soa-gate.py: one block, trigger exactly flag 3, the resets on
    herself, the extra global, flag 2 as the very last action, no Continue()."""
    hit = [i for i, b in enumerate(bl) if [x.lower() for x in b[0]] == [f'Global("{flag}","GLOBAL",3)'.lower()]]
    if len(hit) != 1:
        fail(f"{fname}: want one fix-up block ({flag} 3), found {len(hit)}"); return
    acts = bl[hit[0]][1]
    for a in ('ChangeAIScript("",CLASS)', 'ChangeAIScript("",RACE)', 'ChangeAIScript("",GENERAL)',
              'ChangeAIScript("",DEFAULT)', f'SetDialogue("{dlg}")', 'SetNumTimesTalkedTo(0)',
              'SetGlobal("bd_joined","LOCALS",0)', 'ChangeSpecifics(Myself,', 'ChangeEnemyAlly(Myself,NEUTRAL)',
              'TakeItemReplace("IS#MERC2","IS#MERCY",Myself)', extra):
        if not has(acts, a): fail(f"{fname}: the fix-up block ({flag} 3) lacks {a}")
    if not acts or acts[-1].lower() != f'SetGlobal("{flag}","GLOBAL",2)'.lower():
        fail(f"{fname}: the fix-up block's last action is not SetGlobal(\"{flag}\",\"GLOBAL\",2)")
    if "continue()" in low(acts): fail(f"{fname}: the fix-up block continues")

def area_handover(fname, allb, fix, flag, area, script, timer):
    """The area block that hands her over (flag 1 -> 3) queues
    ChangeAIScript(<script>,OVERRIDE) first and starts the retry timer; one
    retry block (flag 3, she stands in the area, alive, the real-time timer
    expired) restarts the timer and re-issues the OVERRIDE and DEFAULT
    changes, OVERRIDE first. Returns the retry blocks."""
    ov = f'ActionOverride("IS#ISOL",ChangeAIScript("{script}",OVERRIDE))'.lower()
    df = 'ActionOverride("IS#ISOL",ChangeAIScript("",DEFAULT))'.lower()
    for trig, acts in fix:
        ao = [a for a in low(acts) if a.startswith("actionoverride(")]
        if not ao or ao[0] != ov: fail(f"{fname}: the hand-over block does not queue {ov} first")
        if not any(a.startswith(f'realsetglobaltimer("{timer}","global",'.lower()) for a in low(acts)):
            fail(f"{fname}: the hand-over block does not start the retry timer {timer}")
    want = [f'Global("{flag}","GLOBAL",3)', f'AreaCheckObject("{area}","IS#ISOL")', '!Dead("IS#ISOL")',
            f'RealGlobalTimerExpired("{timer}","GLOBAL")']
    retry = [b for b in allb if sorted(low(b[0])) == sorted(low(want))]
    if len(retry) != 1:
        fail(f"{fname}: want one throttled retry block ({flag} 3, AreaCheckObject, !Dead, {timer} expired), found {len(retry)}")
    for trig, acts in retry:
        la = low(acts)
        if not any(a.startswith(f'realsetglobaltimer("{timer}","global",'.lower()) for a in la):
            fail(f"{fname}: the retry block does not restart {timer}")
        ao = [a for a in la if a.startswith("actionoverride(")]
        if not ao or ao[0] != ov or df not in ao:
            fail(f"{fname}: the retry block must re-issue {ov} first and {df}")
        if any(f'setglobal("{flag}",'.lower() in a for a in la): fail(f"{fname}: the retry block changes {flag}")
    return retry

E = "IS#ISOL"
SUM0, SUM1 = 'Global("IS#I2Summoned","GLOBAL",0)', 'Global("IS#I2Summoned","GLOBAL",1)'
SP0, SP1 = 'Global("IS#I2SpawnPlane","GLOBAL",0)', 'SetGlobal("IS#I2SpawnPlane","GLOBAL",1)'

# --- FATESP, state 6 ---------------------------------------------------------
t = read("FATESP.d")
if t is not None:
    states = {}
    for m in re.finditer(r"^IF ~(.*?)~ THEN BEGIN (\d+)(.*?)^END", t, re.M | re.S):
        states[int(m.group(2))] = m.group(3)
    s6 = states.get(6)
    if s6 is None:
        fail("FATESP.DLG has no state 6")
    else:
        reps = []
        for m in re.finditer(r"^\s*IF ~(.*?)~ THEN REPLY #\d+.*?(?:DO ~(.*?)~\s*)?(?:GOTO (\d+)|EXIT)", s6, re.M | re.S):
            reps.append(([l.strip() for l in m.group(1).splitlines() if l.strip()],
                         [l.strip() for l in (m.group(2) or "").splitlines() if l.strip()],
                         int(m.group(3)) if m.group(3) else None))
        mine = [r for r in reps if any(E.lower() in x.lower() or "is#i2summoned" in x.lower() for x in r[0] + r[1])]
        summon = [r for r in mine if 'SetGlobal("IS#I2Summoned","GLOBAL",1)'.lower() in low(r[1])]
        dead = [r for r in mine if 'Dead("IS#ISOL")'.lower() in low(r[0])]
        if len(summon) != 1:
            fail(f"FATESP.DLG state 6: want exactly one reply setting IS#I2Summoned 1, found {len(summon)}")
        for tr, ac, g in summon:
            want = ['!Dead("IS#ISOL")', '!InParty("IS#ISOL")', '!InMyArea("IS#ISOL")', SUM0]
            if not same(tr, want): fail(f"FATESP.DLG: the summon reply's trigger is {tr}, want {want}")
            if g != 8: fail(f"FATESP.DLG: the summon reply goes to {g}, want 8 (As you wish)")
        # Vanilla "dead" state: where EET's own Dead() replies go.
        vdead = {r[2] for r in reps if r not in mine and any(re.match(r'dead\("[^"]+"\)$', x.lower()) for x in r[0])}
        if len(dead) != 1:
            fail(f"FATESP.DLG state 6: want exactly one Dead(\"IS#ISOL\") reply, found {len(dead)}")
        for tr, ac, g in dead:
            if not same(tr, [SUM0, 'Dead("IS#ISOL")']): fail(f"FATESP.DLG: the dead reply's trigger is {tr}")
            if len(vdead) != 1 or g not in vdead: fail(f"FATESP.DLG: the dead reply goes to {g}, EET's dead replies go to {sorted(vdead)}")
        if len(mine) != len(summon) + len(dead):
            fail(f"FATESP.DLG state 6: {len(mine)} replies name her, want 2")
    others = "".join(v for k, v in states.items() if k != 6)
    if E.lower() in others.lower() or "is#i2summoned" in others.lower():
        fail("FATESP.DLG: a state other than 6 names her")

# --- AR4000: EET's ToB start does not handle her ----------------------------
t = read("AR4000.baf")
if t is not None and "is#" in t.lower():
    fail("AR4000.BCS names an IS# resource or global")

# --- AR4500 --------------------------------------------------------------------
M1, M2 = 'Global("IS#EETTobMoved","GLOBAL",1)', 'SetGlobal("IS#EETTobMoved","GLOBAL",2)'
t = read("AR4500.baf")
if t is not None:
    allb = blocks(t)
    mine = [b for b in allb if any("is#" in x.lower() for x in b[0] + b[1])]
    creature = [b for b in mine if same(b[0], [SUM1, SP0, "OR(2)", 'Global("IS#I2Spawned","GLOBAL",1)',
                                               'BeenInParty("IS#ISOL")', '!Dead("IS#ISOL")', '!InParty("IS#ISOL")'])]
    stranger = [b for b in mine if same(b[0], [SUM1, SP0, 'Global("IS#I2Spawned","GLOBAL",0)',
                                               '!BeenInParty("IS#ISOL")', '!Dead("IS#ISOL")'])]
    fix = [b for b in mine if same(b[0], [M1, 'AreaCheckObject("AR4500","IS#ISOL")'])]
    met = [b for b in mine if same(b[0], [M1, 'BeenInParty("IS#ISOL")', 'Global("IS#I2Met","GLOBAL",0)'])
           and has(b[1], 'SetGlobal("IS#I2Met","GLOBAL",1)') and "continue()" in low(b[1])]
    if len(met) != 1: fail(f"AR4500.BCS: want one block giving a BG1/SoD companion IS#I2Met 1, found {len(met)}")
    if len(creature) != 1: fail(f"AR4500.BCS: want one creature-case block, found {len(creature)}")
    if len(stranger) != 1: fail(f"AR4500.BCS: want one stranger-case block, found {len(stranger)}")
    if len(fix) != 1: fail(f"AR4500.BCS: want one fix-up block (IS#EETTobMoved 1, AreaCheckObject), found {len(fix)}")
    area_handover("AR4500.BCS", allb, fix, "IS#EETTobMoved", "AR4500", "IS#I225", "IS#EETTobFixTimer")
    lost = [b for b in mine if same(b[0], [M1, 'RealGlobalTimerExpired("IS#EETTobLostTimer","GLOBAL")',
                                           '!AreaCheckObject("AR4500","IS#ISOL")', '!Dead("IS#ISOL")', '!InParty("IS#ISOL")'])]
    if len(lost) != 1: fail(f"AR4500.BCS: want one fallback block (IS#EETTobMoved 1, IS#EETTobLostTimer expired, !AreaCheckObject, !Dead, !InParty), found {len(lost)}")
    for tr, ac in lost:
        la = low(ac); cc = [i for i, a in enumerate(la) if a.startswith('createcreature("is#i2t",[2059.1218],')]
        st4 = 'setglobal("is#eettobmoved","global",4)'
        if not cc: fail("AR4500.BCS: the fallback block does not CreateCreature(\"IS#I2T\",[2059.1218],...)")
        if st4 not in la: fail("AR4500.BCS: the fallback block does not set IS#EETTobMoved 4")
        elif cc and la.index(st4) > cc[0]: fail("AR4500.BCS: the fallback block creates IS#I2T before it sets IS#EETTobMoved 4")
    for tr, ac in creature:
        lt = [re.search(r",(\d+)\)$", re.sub(r",THREE_MINUTES\)$", ",15)", a)) for a in ac if a.lower().startswith('realsetglobaltimer("is#eettoblosttimer","global",')]
        if len(lt) != 1 or not lt[0] or int(lt[0].group(1)) < 10:
            fail("AR4500.BCS: the creature case does not start IS#EETTobLostTimer (at least 10 s)")
    if len(mine) != 6: fail(f"AR4500.BCS: {len(mine)} blocks name IS# resources, want 6")
    for tr, ac in creature:
        for a in ('MoveGlobal("AR4500","IS#ISOL",[2059.1218])', SP1, 'SetGlobal("IS#EETTobMoved","GLOBAL",1)'):
            if not has(ac, a): fail(f"AR4500.BCS: the creature case lacks {a}")
        if has(ac, "CreateCreature("): fail("AR4500.BCS: the creature case creates a creature")
    for tr, ac in stranger:
        for a in ('CreateCreature("IS#I2T",[2059.1218],', SP1):
            if not has(ac, a): fail(f"AR4500.BCS: the stranger case lacks {a}")
    # The area block only switches her scripts (IS#EETTobMoved 3 at once);
    # IS#I225 does the fix-up on herself and sets 2 last.
    for tr, ac in fix:
        for a in ('SetGlobal("IS#EETTobMoved","GLOBAL",3)',
                  'ActionOverride("IS#ISOL",ChangeAIScript("",DEFAULT))',
                  'ActionOverride("IS#ISOL",ChangeAIScript("IS#I225",OVERRIDE))'):
            if not has(ac, a): fail(f"AR4500.BCS: the fix-up block lacks {a}")
        if has(ac, M2): fail("AR4500.BCS: the fix-up block sets IS#EETTobMoved 2 itself (her own script must, last)")
    if [b for b in allb if 'CreateCreature("IS#I2T"'.lower() in " ".join(low(b[1])) and b not in stranger and b not in lost]:
        fail("AR4500.BCS: IS#I2T is created outside the stranger case")

# --- IS#I225: XP floor and the hold block ------------------------------------
t = read("IS#I225.baf")
if t is not None:
    bl = blocks(t)
    xp = [b for b in bl if same(b[0], ['Global("IS#EETTobXP","LOCALS",0)', "InParty(Myself)", "XPLT(Myself,2500000)"])
          and has(b[1], "ChangeStat(Myself,XP,2500000,SET)") and has(b[1], 'SetGlobal("IS#EETTobXP","LOCALS",1)')
          and "continue()" in low(b[1])]
    if len(xp) != 1:
        fail(f"IS#I225.BCS: want one ToB XP floor block (IS#EETTobXP LOCALS 0, InParty, XPLT(Myself,2500000)), found {len(xp)}")
    self_fixup("IS#I225.BCS", bl, "IS#EETTobMoved", "IS#I25P", 'SetGlobal("IS#I2Spawned","GLOBAL",1)')
    fx = [i for i, b in enumerate(bl) if same(b[0], ['Global("IS#EETTobMoved","GLOBAL",3)'])]
    hold = [i for i, b in enumerate(bl) if same(b[0], [M1])]
    greet = [i for i, b in enumerate(bl) if SUM1.lower() in low(b[0]) and has(b[1], "StartDialog")]
    if len(hold) != 1:
        fail(f"IS#I225.BCS: want one hold block (IS#EETTobMoved 1), found {len(hold)}")
    elif not greet or hold[0] > greet[0]:
        fail("IS#I225.BCS: the hold block does not come before the summoned greeting")
    elif "continue()" in low(bl[hold[0]][1]):
        fail("IS#I225.BCS: the hold block continues to the blocks below")
    if fx and greet and fx[0] > greet[0]:
        fail("IS#I225.BCS: the fix-up block does not come before the summoned greeting")

# --- SoA talks do not play in ToB (EET_end: IS#I2J is her ToB join file) ------
# Every SoA counter value that opens an IS#I2J state is closed above the first
# StartDialog block of IS#I225: an odd value (a ready talk) is brought back to
# the even one below (IS#I2Recon 1 and IS#I2Clue 1/3 as well). IS#I2RomOther 1
# is shared with ToB's other-romance talk (IS#I25's own state follows SoA's in
# the merged file), so SoA's state is SoA-only instead.
SOA_COUNTERS = ("IS#I2Friend", "IS#I2Rom", "IS#I2After", "IS#I2Clue", "IS#I2Recon")
t, t225 = read("IS#I2J.d"), read("IS#I225.baf")
if t is not None and t225 is not None:
    allst = {int(m.group(2)): (m.group(1), m.group(3)) for m in re.finditer(
        r"^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN (\d+)(.*?)^END", t, re.M | re.S)}
    terms = set()
    for trig, body in allst.values():
        for m in re.finditer(r'(?<!!)Global\("([^"]+)","GLOBAL",(\d+)\)', trig):
            if m.group(1).lower() in [c.lower() for c in SOA_COUNTERS]:
                terms.add((m.group(1), m.group(0)))
    if len(terms) < 40:
        fail(f"IS#I2J.DLG: only {len(terms)} SoA talk triggers found (want the friendship, clue, reconciliation, after-hearing and romance states)")
    bl = blocks(t225)
    # Component 4 scene starts (IS#MaturePending) sit on top (EXTEND_TOP) but need a
    # scene queued by a later rest or ToB talk, so they never run before these blocks.
    first_talk = min([i for i, b in enumerate(bl) if any(a.lower().startswith("startdialog") for a in b[1])
            and not any("is#maturepending" in x.lower() for x in b[0])] or [len(bl)])
    for name, term in sorted(terms):
        ok = [b for b in bl[:first_talk] if term.lower() in low(b[0])
              and any(a.lower().startswith(f'incrementglobal("{name.lower()}","global",-1)') for a in b[1])
              and "continue()" in low(b[1])]
        if not ok: fail(f"IS#I225.BCS: no block above the talk start brings the SoA state {term} back by one")
    # No block closes anything but the SoA counters that open IS#I2J states.
    for i, b in enumerate(bl[:first_talk]):
        for a in b[1]:
            m = re.match(r'(?:Increment|Set)Global\("([^"]+)"', a, re.I)
            if m and m.group(1).lower() in ("is#i2romother", "is#i25friend", "is#i25rom", "is#i25ald", "is#i25recon"):
                fail(f"IS#I225.BCS: block {i} above the talk start changes {m.group(1)}, a counter ToB reads")
    def lt20(trig): return 'globallt("chapter","global",20)' in trig.lower()
    soa = [n for n, (trig, body) in allst.items() if 'Global("IS#I2RomOther","GLOBAL",1)' in trig and "IS#I2TalkTimer" in body]
    if merged:
        tobst = {n: v for n, v in allst.items()}
    else:
        t25 = read("IS#I25J.d") or ""
        tobst = {int(m.group(2)): (m.group(1), m.group(3)) for m in re.finditer(
            r"^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN (\d+)(.*?)^END", t25, re.M | re.S)}
    tob = [n for n, (trig, body) in tobst.items() if 'Global("IS#I2RomOther","GLOBAL",1)' in trig and "IS#I25Timer" in body]
    if len(soa) != 1 or len(tob) != 1:
        fail(f"IS#I2J.DLG: want an SoA and a ToB other-romance state (IS#I2RomOther 1), found {len(soa)} and {len(tob)}")
    for n in soa:
        if not lt20(allst[n][0]): fail(f"IS#I2J.DLG: SoA's other-romance state {n} is not SoA-only (GlobalLT(\"Chapter\",\"GLOBAL\",20))")
    for n in tob:
        if lt20(tobst[n][0]): fail(f"ToB's other-romance state {n} is gated to SoA")

# --- IS#I2: the ToB switch at chapter 19 -------------------------------------
# EET's 25DIALOG.2DA has no override column, so IS#I225 reaches a carried-in or
# a moved Isolde only through these two blocks (in the party: also her ToB
# joined dialogue; out of it: the script only). They sit above every block
# that can start a dialogue, so no SoA talk can start in ToB first.
t = read("IS#I2.baf")
if t is not None:
    bl = blocks(t)
    sw_in = [i for i, b in enumerate(bl) if same(b[0], ['GlobalGT("Chapter","GLOBAL",19)', "InParty(Myself)"])
             and has(b[1], 'ChangeAIScript("IS#I225",OVERRIDE)')
             and (has(b[1], 'SetDialogue("IS#I25J")') or has(b[1], 'SetDialogue("IS#I2J")'))]  # EET_end merges IS#I25J into IS#I2J
    sw_out = [i for i, b in enumerate(bl) if same(b[0], ['GlobalGT("Chapter","GLOBAL",19)', "!InParty(Myself)"])
              and has(b[1], 'ChangeAIScript("IS#I225",OVERRIDE)')]
    if len(sw_in) != 1 or len(sw_out) != 1:
        fail(f"IS#I2.BCS: want one ToB switch block in the party and one out of it (Chapter > 19), found {len(sw_in)} and {len(sw_out)}")
    else:
        # Component 4 scene starts (IS#MaturePending) sit on top (EXTEND_TOP) but need a
        # scene queued by a later rest or ToB talk, so they never run before these blocks.
        first_talk = min([i for i, b in enumerate(bl) if any(a.lower().startswith("startdialog") for a in b[1])
                and not any("is#maturepending" in x.lower() for x in b[0])] or [len(bl)])
        if max(sw_in[0], sw_out[0]) > first_talk:
            fail("IS#I2.BCS: the ToB switch does not come before the first StartDialog block")
        for i in (sw_in[0], sw_out[0]):
            if "continue()" in low(bl[i][1]):
                fail("IS#I2.BCS: a ToB switch block continues")

for m in bad: print(f"check: {m}")
sys.exit(1 if bad else 0)
