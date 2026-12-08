# Checks of the SoD to SoA move on EET (lib/eet.tpa, Task 8), run by
# eet-checks.sh on the decompiled files in DIR:
#
#   python3 -I eet-soa-gate.py DIR
#
# Prints "check: <reason>" lines and exits 1 on failure.
#  - AR0800.BCS (the Graveyard District): the spawn blocks, all guarded by
#    IS#I2Spawned 0 and setting it to 1: in the party (console only; she stays
#    in the party: SoA override script, Final Mercy swap, IS#EETMoved 2,
#    IS#I2Met 1, IS#I2Reunion 1, nothing that makes her leave), case 1
#    (BeenInParty, not in the party, alive: MoveGlobal only, IS#EETMoved 1),
#    case 2 (never in the party: CreateCreature("IS#I2"), then made global
#    with MakeGlobalOverride() for ToB), case 3 (dead: nothing else); then the
#    hand-over block once she is in AR0800 (IS#EETMoved 1 -> 3: LeaveParty,
#    DEFAULT cleared, override IS#I2, retry timer), one throttled retry block,
#    and her own fix-up in IS#I2.BCS (IS#EETMoved 3 -> 2 as the last action:
#    scripts, dialogue, EA, IS#MERCY swapped for IS#MERC2, IS#I2Reunion 1).
#    Case 1 also starts the real-time timer IS#EETLostTimer (at least 10 s);
#    one fallback block (IS#EETMoved 1, timer expired, she is alive, not in the
#    party and not in AR0800) takes the stranger path instead: IS#EETMoved 4,
#    IS#I2Reunion 1, CreateCreature("IS#I2") made global.
#  - IS#I2.BCS: the XP floor (300000) with XPLT(Myself), once (LOCALS).
#  - BDCUT61.BCS (the arrest): IS#EETParting 3 while she is in the party,
#    before any block makes the party leave.
#  - K#TELBGT.BCS (SoD to SoA): her leave-party blocks come before the first
#    DestroySelf block and can never stall the script (Continue(), or a
#    bounded counter); IS#EETParting 1/2 when 0 and she is not in the party
#    (block A's IS#EETParting 3 is not yet visible in the same pass). With
#    Elara's blocks present as well (ED#EETLeave/ED#EETWait), the two sets use
#    different counters and a simulation of the passes, in both orders of the
#    two sets, holds the transition for at most 30 passes per mod.
#  - IS#I2.DLG: the first meeting's "we travelled together" reply (it sets
#    IS#I2Reunion 1) needs IS#Spawned 0: a game that met her in BG1 and never
#    took her along does not offer it.
#  - IS#I2.DLG: three reunion states gated on IS#EETParting (below 2, 2, 3),
#    IS#I2Met 0 and IS#I2Reunion 1, evaluated before the first meeting, that
#    never lead to it ("have we met").
import os, re, sys

d = sys.argv[1]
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
# lost-Isolde timers, read as real seconds).
def has(xs, s): return any(x.lower().startswith(s.lower()) for x in xs)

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

# --- AR0800 ---------------------------------------------------------------
# Case 1 only moves her (she may still be in an unloaded SoD area, where
# object triggers and ActionOverride are not proven); the fix-ups wait for
# her in a second block, guarded by IS#EETMoved 1 and AreaCheckObject.
S0 = 'Global("IS#I2Spawned","GLOBAL",0)'
S1 = 'SetGlobal("IS#I2Spawned","GLOBAL",1)'
BIP, NBIP = 'BeenInParty("IS#ISOL")', '!BeenInParty("IS#ISOL")'
ND, DEAD = '!Dead("IS#ISOL")', 'Dead("IS#ISOL")'
IP, NIP = 'InParty("IS#ISOL")', '!InParty("IS#ISOL")'
M1, M2 = 'Global("IS#EETMoved","GLOBAL",1)', 'SetGlobal("IS#EETMoved","GLOBAL",2)'
t = read("AR0800.baf")
if t is not None:
    allb = blocks(t)
    bl = [b for b in allb if S0.lower() in low(b[0])]
    def find(trigs, among): return [b for b in among if sorted(low(b[0])) == sorted(low(trigs))]
    case0 = find([S0, IP], bl)
    case1 = find([S0, BIP, NIP, ND], bl)
    case2 = find([S0, NBIP, ND], bl)
    case3 = find([S0, DEAD], bl)
    if len(bl) != 4 or len(case0) != 1 or len(case1) != 1 or len(case2) != 1 or len(case3) != 1:
        fail(f"AR0800.BCS: want 4 IS#I2Spawned blocks (in the party, cases 1, 2, 3), found {len(bl)}: "
             f"in the party {len(case0)}, case 1 {len(case1)}, case 2 {len(case2)}, case 3 {len(case3)}")
    # In the party at SoA start (only by console: K#TELBGT makes her leave):
    # she stays in the party. No move, no copy, no out-of-party fix-up (that
    # one clears DEFAULT, sets NEUTRAL and her post dialogue, and makes her
    # leave); only her SoA override script, the sword, and the flags that
    # close every other spawn and fix-up block (IS#EETMoved 2) and skip the
    # reunion (IS#I2Met 1, IS#I2Reunion 1).
    for trig, acts in case0:
        for a in (M2, 'SetGlobal("IS#I2Met","GLOBAL",1)', 'SetGlobal("IS#I2Reunion","GLOBAL",1)',
                  'ActionOverride("IS#ISOL",ChangeAIScript("IS#I2",OVERRIDE))',
                  'ActionOverride("IS#ISOL",TakeItemReplace("IS#MERC2","IS#MERCY",Myself))'):
            if not has(acts, a): fail(f"AR0800.BCS: the in-party block lacks {a}")
        for a in ("moveglobal(", "createcreature(", "leaveparty", "setdialogue", "changeenemyally", 'changeaiscript("",'):
            if any(a in x for x in low(acts)): fail(f"AR0800.BCS: the in-party block must not {a}")
    for trig, acts in bl:
        if S1.lower() not in low(acts):
            fail(f"AR0800.BCS: block {trig} does not set IS#I2Spawned 1")
    for trig, acts in case1:
        for a in ('MoveGlobal("AR0800","IS#ISOL",[', 'SetGlobal("IS#EETMoved","GLOBAL",1)'):
            if not has(acts, a): fail(f"AR0800.BCS: case 1 lacks {a}")
        extra = [a for a in acts if not a.lower().startswith(("setglobal(", "moveglobal(", "continue(", "realsetglobaltimer(\"is#eetlosttimer\""))]
        if extra: fail(f"AR0800.BCS: case 1 does more than move her: {extra}")
        lt = [re.search(r",(\d+)\)$", re.sub(r",THREE_MINUTES\)$", ",15)", a)) for a in acts if a.lower().startswith('realsetglobaltimer("is#eetlosttimer","global",')]
        if len(lt) != 1 or not lt[0] or int(lt[0].group(1)) < 10:
            fail("AR0800.BCS: case 1 does not start IS#EETLostTimer (at least 10 s)")
    fix = find([M1, 'AreaCheckObject("AR0800","IS#ISOL")'], allb)
    if len(fix) != 1:
        fail(f"AR0800.BCS: want one fix-up block (IS#EETMoved 1, AreaCheckObject(\"AR0800\",\"IS#ISOL\")), found {len(fix)}")
    # The area block only switches her scripts (IS#EETMoved 3, at once, so it
    # fires once); her own IS#I2.BCS then does the fix-up and sets 2 last, so
    # nothing can see IS#EETMoved 2 before her dialogue is IS#I2.
    for trig, acts in fix:
        for a in ('SetGlobal("IS#EETMoved","GLOBAL",3)', 'ActionOverride("IS#ISOL",LeaveParty())',
                  'ActionOverride("IS#ISOL",ChangeAIScript("",DEFAULT))',
                  'ActionOverride("IS#ISOL",ChangeAIScript("IS#I2",OVERRIDE))'):
            if not has(acts, a): fail(f"AR0800.BCS: the fix-up block lacks {a}")
        if has(acts, M2): fail("AR0800.BCS: the fix-up block sets IS#EETMoved 2 itself (her own script must, last)")
    retry = area_handover("AR0800.BCS", allb, fix, "IS#EETMoved", "AR0800", "IS#I2", "IS#EETFixTimer")
    # Lost: she was moved (case 1) but is gone (left in SoD by BDPARTY's
    # EscapeArea, or destroyed when K#TELBGT's safety net ran out). Presence
    # based, after the timer: never a second Isolde beside a slow one.
    lost = find([M1, 'RealGlobalTimerExpired("IS#EETLostTimer","GLOBAL")', '!AreaCheckObject("AR0800","IS#ISOL")',
                 ND, '!InParty("IS#ISOL")'], allb)
    if len(lost) != 1:
        fail(f"AR0800.BCS: want one fallback block (IS#EETMoved 1, IS#EETLostTimer expired, !AreaCheckObject, !Dead, !InParty), found {len(lost)}")
    for trig, acts in lost:
        for a in ('SetGlobal("IS#EETMoved","GLOBAL",4)', 'SetGlobal("IS#I2Reunion","GLOBAL",1)',
                  'CreateCreature("IS#I2",[', 'ActionOverride("IS#ISOL",MakeGlobalOverride())'):
            if not has(acts, a): fail(f"AR0800.BCS: the fallback block lacks {a}")
        la = low(acts); cc = [i for i, a in enumerate(la) if a.startswith("createcreature(")]
        if 'setglobal("is#eetmoved","global",4)' in la and cc and la.index('setglobal("is#eetmoved","global",4)') > cc[0]:
            fail("AR0800.BCS: the fallback block creates her before it sets IS#EETMoved 4")
    if [b for b in allb if any("IS#EETMoved" in x for x in b[0]) and b not in fix and b not in retry and b not in lost]:
        fail("AR0800.BCS: another block reads IS#EETMoved")
    for trig, acts in case2:
        if not has(acts, 'CreateCreature("IS#I2",'): fail("AR0800.BCS: case 2 does not CreateCreature(\"IS#I2\")")
        # Made global at once, so ToB's AR4500 can MoveGlobal her (EET's Modder's Notes).
        if not has(acts, 'ActionOverride("IS#ISOL",MakeGlobalOverride())'):
            fail("AR0800.BCS: case 2 does not make her global (ActionOverride(\"IS#ISOL\",MakeGlobalOverride()))")
    for trig, acts in case3:
        if [a for a in low(acts) if a not in (S1.lower(), "continue()")]:
            fail(f"AR0800.BCS: case 3 (dead) does more than set IS#I2Spawned: {acts}")
    if [b for b in allb if any("xplt" in x for x in low(b[0]))]:
        fail("AR0800.BCS: an area-script XPLT is used (the XP floor belongs in IS#I2.BCS, XPLT(Myself))")

# --- Her own fix-up (bg2/baf/eet_fixup.baf), shared by SoA and ToB ----------
def self_fixup(fname, bl, flag, dlg, extra):
    """One block, trigger exactly flag 3: the resets on herself, the extra
    global, and flag 2 as the very last action, no Continue(); it comes
    before every StartDialog block."""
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
    # Component 4 scene starts (IS#MaturePending) sit on top (EXTEND_TOP) but need a
    # scene queued by a later rest or ToB talk, so they never run before these blocks.
    talk = [i for i, b in enumerate(bl) if any(a.lower().startswith("startdialog") for a in b[1])
            and not any("is#maturepending" in x.lower() for x in b[0])]
    if talk and talk[0] < hit[0]: fail(f"{fname}: a StartDialog block comes before the fix-up block")

# --- IS#I2.BCS: XP floor in her own script ---------------------------------
t = read("IS#I2.baf")
if t is not None:
    self_fixup("IS#I2.BCS", blocks(t), "IS#EETMoved", "IS#I2", 'SetGlobal("IS#I2Reunion","GLOBAL",1)')
    hit = [b for b in blocks(t) if sorted(low(b[0])) == sorted(low(['Global("IS#EETXPFloor","LOCALS",0)', 'XPLT(Myself,300000)']))
           and has(b[1], "ChangeStat(Myself,XP,300000,SET)") and has(b[1], 'SetGlobal("IS#EETXPFloor","LOCALS",1)')
           and "continue()" in low(b[1])]
    if len(hit) != 1:
        fail(f"IS#I2.BCS: want one XP floor block (IS#EETXPFloor LOCALS 0, XPLT(Myself,300000) -> ChangeStat SET, LOCALS 1, Continue()), found {len(hit)}")

# --- BDCUT61: IS#EETParting 3 at the arrest ---------------------------------
t = read("BDCUT61.baf")
if t is not None:
    bl = blocks(t)
    mine = [i for i, (tr, ac) in enumerate(bl) if 'InParty("IS#ISOL")'.lower() in low(tr)
            and 'SetGlobal("IS#EETParting","GLOBAL",3)'.lower() in low(ac)]
    leave = [i for i, (tr, ac) in enumerate(bl) if any("leaveparty()" in a for a in low(ac))]
    if len(mine) != 1:
        fail(f"BDCUT61.BCS: want one InParty(\"IS#ISOL\") block setting IS#EETParting 3, found {len(mine)}")
    elif leave and mine[0] > leave[0]:
        fail("BDCUT61.BCS: the IS#EETParting 3 block comes after a LeaveParty() block")
    elif not has(bl[mine[0]][1], "CutSceneId(Player1)"):
        fail("BDCUT61.BCS: the IS#EETParting 3 block has no CutSceneId(Player1)")

# --- K#TELBGT: she never reaches the destroy blocks ------------------------
# EET's K#TELBGT counts K#FrameDelay 0 -> 1 -> 2 -> 3 over its first passes
# (DisableAI off; items; rest) and destroys Player2-6 on the pass at 3. Her
# blocks must never stall it: block A (K#FrameDelay below 3, once) asks her to
# leave and lets the pass go on; block B (K#FrameDelay 3, last resort) holds
# the pass back, but only for a bounded number of passes (IS#EETWait).
# ED_Elara's component 3 puts the same two blocks into K#TELBGT (ED#EETLeave,
# ED#EETWait, InParty("ED#ELARA")) when it is installed: each mod's counters
# are its own, so with both installed the transition is held for at most 30
# passes per mod (a pass holds at most one block, since a held pass has no
# Continue()), whatever the order of the two sets. Simulated below.
def tel_mod(bl, who, pre):
    """Checks one mod's blocks in K#TELBGT (decompiled blocks bl); returns
    its block indexes (A, B) or None when the mod has no block in it."""
    IPm = f'InParty("{who}")'.lower()
    destroy = [i for i, (tr, ac) in enumerate(bl) if any("destroyself()" in a for a in low(ac))]
    mine = [i for i, (tr, ac) in enumerate(bl) if IPm in low(tr)]
    A = [i for i in mine if sorted(low(bl[i][0])) == sorted([IPm, 'GlobalLT("K#FrameDelay","LOCALS",3)'.lower(), f'Global("{pre}Leave","LOCALS",0)'.lower()])]
    B = [i for i in mine if IPm in low(bl[i][0]) and 'Global("K#FrameDelay","LOCALS",3)'.lower() in low(bl[i][0])
         and any(x.startswith(f'globallt("{pre}wait","locals",'.lower()) for x in low(bl[i][0]))]
    if len(A) != 1:
        fail(f"K#TELBGT.BCS: want one block A for {who} (InParty, K#FrameDelay < 3, {pre}Leave 0), found {len(A)}")
    else:
        ac = low(bl[A[0]][1])
        for a in (f'ActionOverride("{who}",LeaveParty())', f'SetGlobal("{pre}Leave","LOCALS",1)',
                  f'SetGlobal("{pre}Parting","GLOBAL",3)', "Continue()"):
            if a.lower() not in ac: fail(f"K#TELBGT.BCS: {who}'s block A lacks {a}")
    if len(B) != 1:
        fail(f"K#TELBGT.BCS: want one block B for {who} (InParty, K#FrameDelay 3, {pre}Wait below a limit), found {len(B)}")
    else:
        ac = low(bl[B[0]][1])
        for a in (f'ActionOverride("{who}",LeaveParty())', f'IncrementGlobal("{pre}Wait","LOCALS",1)'):
            if a.lower() not in ac: fail(f"K#TELBGT.BCS: {who}'s block B lacks {a}")
    for i in mine:
        if destroy and i > destroy[0]:
            fail(f"K#TELBGT.BCS: one of {who}'s blocks is after the first DestroySelf block")
        tr, ac = bl[i]
        if "continue()" not in low(ac) and not any(x.startswith(f'globallt("{pre}wait"'.lower()) for x in low(tr)):
            fail(f"K#TELBGT.BCS: block {tr} stops the pass without a bounded counter (softlock)")
        if any("destroyself" in a for a in low(ac)):
            fail(f"K#TELBGT.BCS: block {tr} destroys {who}")
    return (A[0], B[0]) if len(A) == 1 and len(B) == 1 else None

def tel_sim(bl, idx, limit_each=30):
    """Plays the passes of K#TELBGT for the blocks at idx (all in the party,
    LeaveParty() never works), in the order they have in bl and in the reverse
    order of the blocks of different mods. A mini evaluator for the triggers
    these blocks use. Returns the number of passes at K#FrameDelay 3 that a
    block of the mods held."""
    def evaluate(tr, loc):
        for t in tr:
            m = re.match(r'(!?)(\w+)\((.*)\)$', t)
            neg, fn, args = m.group(1), m.group(2).lower(), [a.strip('"') for a in m.group(3).split(",")] if m.group(3) else []
            if fn == "inparty": ok = True
            elif fn == "global": ok = loc.get(args[0], 0) == int(args[2])
            elif fn == "globallt": ok = loc.get(args[0], 0) < int(args[2])
            else: return None
            if ok == bool(neg): return False
        return True
    held, loc, frame = 0, {}, 0
    for p in range(200):
        loc["K#FrameDelay"] = min(frame, 3)
        pass_held = False
        for i in idx:
            tr, ac = bl[i]
            r = evaluate([re.sub(r"\s*//.*$", "", x).strip() for x in tr], loc)
            if r is None: fail(f"K#TELBGT.BCS: simulation cannot evaluate {tr}"); return None
            if not r: continue
            cont = False
            for a in ac:
                m = re.match(r'SetGlobal\("([^"]+)","LOCALS",(\d+)\)', a, re.I)
                if m: loc[m.group(1)] = int(m.group(2))
                m = re.match(r'IncrementGlobal\("([^"]+)","LOCALS",(\d+)\)', a, re.I)
                if m: loc[m.group(1)] = loc.get(m.group(1), 0) + int(m.group(2))
                if a.lower() == "continue()": cont = True
            if not cont:
                pass_held = True; break
        if loc["K#FrameDelay"] == 3 and pass_held: held += 1
        elif loc["K#FrameDelay"] == 3: return held   # the pass went on to the destroy blocks
        if frame < 3: frame += 1
    fail("K#TELBGT.BCS: the simulated transition never got past the hold blocks")
    return None

t = read("K#TELBGT.baf")
if t is not None:
    bl = blocks(t)
    mine = tel_mod(bl, "IS#ISOL", "IS#EET")
    P0 = 'Global("IS#EETParting","GLOBAL",0)'.lower()
    for v, met in ((2, 'Global("IS#SoDMet","GLOBAL",1)'), (1, '!Global("IS#SoDMet","GLOBAL",1)')):
        hit = [b for b in bl if sorted(low(b[0])) == sorted([P0, met.lower(), '!InParty("IS#ISOL")'.lower()])
               and f'SetGlobal("IS#EETParting","GLOBAL",{v})'.lower() in low(b[1]) and "continue()" in low(b[1])]
        if len(hit) != 1:
            fail(f"K#TELBGT.BCS: want one block IS#EETParting 0 + {met} + !InParty -> {v} (with Continue()), found {len(hit)}")
    # The mod's own set of two blocks, alone.
    if mine:
        n = tel_sim(bl, list(mine))
        if n is not None and not 0 < n <= 30:
            fail(f"K#TELBGT.BCS: the simulation holds the transition {n} passes (want 1 to 30)")
    # With ED_Elara component 3's blocks as well (the Elara test install).
    if any('InParty("ED#ELARA")'.lower() in low(tr) for tr, ac in bl):
        both = tel_mod(bl, "ED#ELARA", "ED#EET")
        if mine and both:
            ours, theirs = set(mine), set(both)
            words = " ".join(" ".join(bl[i][0] + bl[i][1]) for i in mine).lower()
            if "ed#eet" in words: fail("K#TELBGT.BCS: IS#ISOL's blocks use one of Elara's ED#EET names")
            words = " ".join(" ".join(bl[i][0] + bl[i][1]) for i in both).lower()
            if "is#eet" in words: fail("K#TELBGT.BCS: Elara's blocks use one of Isolde's IS#EET names")
            for order, idx in (("Isolde's set first", sorted(ours) + sorted(theirs)),
                               ("Elara's set first", sorted(theirs) + sorted(ours))):
                n = tel_sim(bl, idx)
                if n is not None and not 0 < n <= 60:
                    fail(f"K#TELBGT.BCS: with both mods ({order}) the simulation holds the transition {n} passes (want 1 to 60)")

# --- Dialogue helpers ------------------------------------------------------
def states(txt):
    st = {}
    for m in re.finditer(r"^IF (?:WEIGHT #(-?\d+) [^~]*)?~([^~]*)~ THEN BEGIN (\d+)(.*?)^END", txt, re.M | re.S):
        n = int(m.group(3))
        st[n] = {"w": int(m.group(1)) if m.group(1) else n, "t": m.group(2), "b": m.group(4), "n": n}
    return st
def reach(st, n):
    seen, todo = set(), [n]
    while todo:
        x = todo.pop()
        if x in seen or x not in st: continue
        seen.add(x); todo += [int(g) for g in re.findall(r"GOTO (\d+)", st[x]["b"])]
    return seen

# --- IS#I2: reunion variants ----------------------------------------------
t = read("IS#I2.d")
if t is not None:
    st = states(t)
    first = [s for s in st.values() if s["t"].strip() == 'Global("IS#I2Met","GLOBAL",0)']
    if len(first) != 1:
        fail("IS#I2.DLG: no single first-meeting state (IS#I2Met 0)")
    else:
        first = first[0]
        for g in ('GlobalLT("IS#EETParting","GLOBAL",2)', 'Global("IS#EETParting","GLOBAL",2)', 'Global("IS#EETParting","GLOBAL",3)'):
            hit = [s for s in st.values() if g in s["t"] and 'Global("IS#I2Met","GLOBAL",0)' in s["t"]
                   and 'Global("IS#I2Reunion","GLOBAL",1)' in s["t"]]
            if len(hit) != 1:
                fail(f"IS#I2.DLG: want one reunion state with {g}, IS#I2Met 0, IS#I2Reunion 1; found {len(hit)}"); continue
            s = hit[0]
            if s["w"] >= first["w"]:
                fail(f"IS#I2.DLG: reunion state {s['n']} ({g}) is evaluated after the first meeting")
            if first["n"] in reach(st, s["n"]):
                fail(f"IS#I2.DLG: reunion state {s['n']} ({g}) leads to the first meeting (have we met)")
            if not any("JoinParty()" in st[x]["b"] for x in reach(st, s["n"])):
                fail(f"IS#I2.DLG: reunion state {s['n']} ({g}) never offers JoinParty()")
        reps = re.findall(r"IF ~([^~]*)~ THEN REPLY #\d+ (?:/\*.*?\*/ )?DO ~([^~]*)~", first["b"])
        rr = [tr for tr, do in reps if 'SetGlobal("IS#I2Reunion","GLOBAL",1)' in do]
        if len(rr) != 1:
            fail(f"IS#I2.DLG: want one first-meeting reply setting IS#I2Reunion 1, found {len(rr)}")
        elif 'Global("IS#Spawned","GLOBAL",0)' not in rr[0]:
            fail(f"IS#I2.DLG: the first meeting's \"we travelled together\" reply is not gated on IS#Spawned 0 (trigger '{rr[0].strip()}')")
        n = len([s for s in st.values() if "IS#EETParting" in s["t"]])
        if n != 3:
            fail(f"IS#I2.DLG: {n} states are gated on IS#EETParting (want 3)")

for m in bad: print(f"check: {m}")
sys.exit(1 if bad else 0)
