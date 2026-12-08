#!/usr/bin/env python3
# Checks of the Elara-Isolde rivalry (bg2/dlg/rivals.d and later tob parts),
# run by bg2-checks.sh and eet-checks.sh on decompiled files:
#
#   rivals-gate.py dlg-soa IS#I2B.d ED#E2B.d
#
#   rivals-gate.py baf-tob IS#I225.baf ED#E225.baf
#   rivals-gate.py dlg-tob IS_JOIN.d ED_JOIN.d IS_JOIN_NAME ED_JOIN_NAME
#
# dlg-soa: the six SoA openings (IS#I2BRival 0-5), who opens, their gates and
# counter, and that no banter sets a romance global.
#
# baf-tob: the RIVALRY blocks of IS#I225 (unfreeze, unfreeze-away, rollback,
# freeze-ready, freeze, ready, re-offer, start, in that order; freeze-ready sets
# IS#RivRejoin to is_riv_rejoin_delay and the start block needs it expired, above every block that raises IS#I25Rom), the
# rollback on top of ED#E225, and the joke start block's IS#RivFreeze 0.
#
#   rivals-gate.py banter-tob IS#I25B.d ED#E25B.d   (IS#I2B.d ED#E2B.d on EET after EET_end)
#
# baf-noelara IS#I225.baf: run by hand on a scratch install without Elara's ToB
# component (DEVELOPMENT.md, "Rivalry with Elara"): the freeze and start blocks
# hold False().
#
# dlg-tob: the choice talk in IS#I25J (IS#I2J on EET after EET_end) and Elara's
# join file (ED#E25J, ED#E2J after EET_end): one state with trigger
# IS#RivTalk 1, three answers with exactly the table's actions, "not yet" only
# below two deferrals, every transfer into her file resolves, and nothing else
# sets IS#RivChoice.
#
# banter-tob: the four ToB banters before the choice (IS#I25BRival 0-3, Isolde
# opens 0 and 2, Elara 1 and 3) and the three closing openings (IS#I25BRivalEnd 0:
# RivChoice 1 Isolde opens, 2 Elara opens, 3 Isolde opens; none for 4).
#
#   rivals-gate.py ar6200 AR6200.baf
#
# ar6200: the no-answer fallback in the decompiled AR6200 script: one block with
# exactly IS#RivChoice 0 and both romances active, setting IS#RivChoice 4,
# ED#E2RomActive 2, IS#I2RomActive 5, IS#RivFreeze 0 and IS#RivTalk 3 (the choice talk is closed), no Continue(), above every
# TextScreen("ED#EP*") and TextScreen("IS#EP*") block; and the epilogue blocks
# that need a romance (IS#EP4*/5*, ED#EP3/4/7/8) all need it active (1), the others
# need it not 1, so the four outcomes are: Elara chosen, Isolde chosen, neither
# and no answer, each ending in a friendship epilogue for the loser.
#
# Prints "check: rivals: <reason>" lines and exits 1 on failure.
import os, re, sys

bad = []
def fail(m):
    if m not in bad: bad.append(m)

def read(path):
    try:
        return open(path, encoding="latin-1").read()
    except OSError:
        print("check: rivals: %s was not decompiled" % path)
        sys.exit(1)

def openings(text):
    """{n: [(trigger, body)]} for the states whose trigger reads IS#I2BRival n."""
    res = {}
    for trig, body in re.findall(r"^IF (?:WEIGHT #-?\d+ (?:/\*.*?\*/\s*)?)?~([^~]*)~ THEN BEGIN \d+[^\n]*\n(.*?)^END", text, re.M | re.S):
        m = re.search(r'Global\("IS#I2BRival","GLOBAL",(\d+)\)', trig)
        if m:
            res.setdefault(int(m.group(1)), []).append((trig, body))
    return res

def check_dlg_soa(isolde_path, elara_path):
    files = {"IS#I2B": read(isolde_path), "ED#E2B": read(elara_path)}
    ops = {f: openings(t) for f, t in files.items()}
    total = sum(len(v) for o in ops.values() for v in o.values())
    if total == 0:
        fail("rivals: 0 SoA openings"); return
    if total != 6:
        fail("rivals: %d SoA openings (IS#I2BRival n), expected 6" % total)
    partner = {"IS#I2B": r'IsValidForPartyDialogue\("(?:ED#E2|ED#ELARA)"\)',
               "ED#E2B": r'IsValidForPartyDialogue\("(?:IS#I2|IS#ISOL)"\)'}
    for n in range(6):
        f = "IS#I2B" if n % 2 == 0 else "ED#E2B"
        other = "ED#E2B" if f == "IS#I2B" else "IS#I2B"
        if ops[other].get(n):
            fail("rivals: opening %d is in %s, expected %s only" % (n, other, f))
        found = ops[f].get(n, [])
        if len(found) != 1:
            fail("rivals: %d openings for IS#I2BRival %d in %s, expected 1" % (len(found), n, f)); continue
        trig, body = found[0]
        for need in ('Global("ED#E2RomActive","GLOBAL",1)', 'Global("IS#I2RomActive","GLOBAL",1)',
                     'RealGlobalTimerExpired("IS#I2BRivalTimer","GLOBAL")'):
            if need not in trig:
                fail("rivals: opening %d in %s lacks %s" % (n, f, need))
        if not re.search(partner[f], trig):
            fail("rivals: opening %d in %s lacks IsValidForPartyDialogue for the other woman" % (n, f))
        do = re.search(r"DO ~(.*?)~", body, re.S)
        if not do or 'IncrementGlobal("IS#I2BRival","GLOBAL",1)' not in do.group(1):
            fail("rivals: opening %d in %s does not increment IS#I2BRival in its first action" % (n, f))
    for f, t in files.items():
        if re.search(r'(?:SetGlobal|IncrementGlobal)\("[^"]*RomActive"', t):
            fail("rivals: %s sets a *RomActive global" % f)

def blocks(path):
    """[(conditions, actions)] of a decompiled script, comments dropped."""
    clean = lambda s: [x for x in (re.sub(r"\s*//.*$", "", l).strip() for l in s.splitlines()) if x]
    return [(clean(m.group(1)), [a for a in clean(m.group(2)) if not a.startswith("RESPONSE")])
            for m in re.finditer(r"^IF\n(.*?)^THEN\n(.*?)^END", read(path), re.M | re.S)]

def G(name, val): return 'Global("%s","GLOBAL",%d)' % (name, val)

def check_baf_tob(isolde_path, elara_path):
    bl = blocks(isolde_path)
    ODD = [G("IS#I25Rom", v) for v in range(1, 22, 2)]
    def find(pred):
        return [i for i, (c, a) in enumerate(bl) if pred(c, a)]
    def orlist(c, items):
        for i, x in enumerate(c):
            m = re.match(r"OR\((\d+)\)$", x)
            if m and int(m.group(1)) == len(items) and sorted(c[i + 1:i + 1 + len(items)]) == sorted(items):
                return True
        return False
    elara_dv = r'"(?:ED#E2|ED#ELARA)"'
    cfg = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "IS_Isolde", "lib", "config.tpa"), encoding="latin-1").read()
    m = re.search(r"^OUTER_SET\s+is_riv_rejoin_delay\s*=\s*(\d+)", cfg, re.M)
    # WeiDU decompiles a timer length by GTIMES.IDS (300 is a named value).
    TIMES = {"ONE_HOUR": "300"}
    REJOIN = m.group(1) if m else "?"
    if not m:
        fail("rivals: lib/config.tpa has no is_riv_rejoin_delay")
    preds = [
        ("unfreeze", lambda c, a: G("IS#RivFreeze", 1) in c and orlist(c, ["!" + G("ED#E2RomActive", 1), "!" + G("IS#I2RomActive", 1)])
                                  and a == ['SetGlobal("IS#RivFreeze","GLOBAL",0)', 'SetGlobal("IS#RivTalk","GLOBAL",0)']),
        # Isolde's script runs only while she is in the party: her block lifts the
        # freeze for Elara's absence only (Elara's script lifts it for hers).
        ("unfreeze-away", lambda c, a: G("IS#RivFreeze", 1) in c and "InParty(Myself)" in c and "!InParty(Myself)" not in c
                                  and any('!InParty("%s")' % e in c for e in ("ED#E2", "ED#ELARA")) and len(c) == 3
                                  and a == ['SetGlobal("IS#RivFreeze","GLOBAL",0)']),
        ("rollback", lambda c, a: G("IS#RivFreeze", 1) in c and orlist(c, ODD) and a == ['IncrementGlobal("IS#I25Rom","GLOBAL",-1)']),
        # Both women back with the choice talk already ready (IS#RivTalk 1): the
        # same freeze, plus the rejoin pause (IS#RivRejoin, the config delay) before
        # the start block may fire. Above the plain freeze block, which it would match.
        ("freeze-ready", lambda c, a: all(x in c for x in (G("IS#RivChoice", 0), G("IS#RivFreeze", 0), G("IS#RivTalk", 1), G("ED#E2RomActive", 1), G("IS#I2RomActive", 1)))
                                and len(a) == 2 and a[0] == 'SetGlobal("IS#RivFreeze","GLOBAL",1)'
                                and re.sub(r",(\w+)\)$", lambda m: ",%s)" % TIMES.get(m.group(1), m.group(1)), a[1]) == 'RealSetGlobalTimer("IS#RivRejoin","GLOBAL",%s)' % REJOIN),
        ("freeze", lambda c, a: all(x in c for x in (G("IS#RivChoice", 0), G("IS#RivFreeze", 0), G("ED#E2RomActive", 1), G("IS#I2RomActive", 1)))
                                and G("IS#RivTalk", 1) not in c
                                and G("IS#RivFreeze", 1).replace("Global", "SetGlobal").replace(",1)", ",1)") in a
                                and any(x.startswith('RealSetGlobalTimer("IS#RivTimer","GLOBAL",') for x in a)),
        ("ready", lambda c, a: G("IS#RivFreeze", 1) in c and G("IS#RivTalk", 0) in c
                               and 'RealGlobalTimerExpired("IS#RivTimer","GLOBAL")' in c and a == ['SetGlobal("IS#RivTalk","GLOBAL",1)']),
        ("re-offer", lambda c, a: G("IS#RivTalk", 2) in c and G("IS#I2Rested", 1) in c and a == ['SetGlobal("IS#RivTalk","GLOBAL",1)']),
        ("start", lambda c, a: G("IS#RivTalk", 1) in c and G("IS#RivFreeze", 1) in c and "InParty(Myself)" in c
                               and any(re.fullmatch(r"InParty\(%s\)" % elara_dv, x) for x in c)
                               and "IsValidForPartyDialogue(Myself)" in c and "IsValidForPartyDialogue(Player1)" in c
                               and any(re.fullmatch(r"IsValidForPartyDialogue\(%s\)" % elara_dv, x) for x in c)
                               and "CombatCounter(0)" in c and "!See([ENEMY])" in c and '!AreaCheck("AR6200")' in c
                               and 'RealGlobalTimerExpired("IS#RivRejoin","GLOBAL")' in c
                               and a in (["StartDialogueNoSet(Player1)"], ["StartDialogNoSet(Player1)"])),
    ]
    idx = []
    for name, pr in preds:
        f = find(pr)
        if len(f) != 1:
            fail("rivals: no freeze block (%s)" % ("no %s block in IS#I225" % name if not f else "%d %s blocks in IS#I225, expected 1" % (len(f), name))); return
        idx.append(f[0])
    if idx != sorted(idx):
        fail("rivals: the eight RIVALRY blocks of IS#I225 are not in order unfreeze, unfreeze-away, rollback, freeze-ready, freeze, ready, re-offer, start")
    names = [n for n, _ in preds]
    # The freeze means both women are present, in a build that installs the rivalry:
    # the install-time switch (is_riv_on) expands to nothing here, to False() when
    # Elara's ToB component is missing (checked on a scratch install by hand).
    for nm in ("freeze", "start"):
        c = bl[idx[names.index(nm)]][0]
        if not ("InParty(Myself)" in c and any('InParty("%s")' % e in c for e in ("ED#E2", "ED#ELARA"))):
            fail("rivals: the %s block of IS#I225 does not need both women in the party" % nm)
        if "False()" in c:
            fail("rivals: the %s block of IS#I225 holds False() in a build with Elara's ToB component" % nm)
    night = find(lambda c, a: 'SetGlobal("IS#I2RomNight","GLOBAL",1)' in a and "PartyRested()" in c)
    if len(night) != 1:
        fail("rivals: %d night invitation blocks, expected 1" % len(night))
    elif G("IS#RivFreeze", 0) not in bl[night[0]][0]:
        fail("rivals: the night invitation block lacks IS#RivFreeze 0")
    raises = find(lambda c, a: 'IncrementGlobal("IS#I25Rom","GLOBAL",1)' in a)
    if not raises:
        fail("rivals: no block of IS#I225 raises IS#I25Rom")
    elif idx[-1] > min(raises):
        fail("rivals: a RIVALRY block is below a block that raises IS#I25Rom")
    joke = find(lambda c, a: 'SetGlobal("IS#JokeNow","GLOBAL",1)' in a and any(x.startswith('RealGlobalTimerExpired("IS#JokeTimer"') for x in c))
    if len(joke) != 1:
        fail("rivals: %d joke start blocks, expected 1" % len(joke))
    elif G("IS#RivFreeze", 0) not in bl[joke[0]][0]:
        fail("rivals: the joke start block lacks IS#RivFreeze 0")
    eb = blocks(elara_path)
    if not eb:
        fail("rivals: ED#E225 has no blocks"); return
    c, a = eb[0]
    if not (G("IS#RivFreeze", 1) in c and "InParty(Myself)" in c and len(c) == 3
            and any('!InParty("%s")' % i in c for i in ("IS#I2", "IS#ISOL"))
            and a == ['SetGlobal("IS#RivFreeze","GLOBAL",0)']):
        fail("rivals: the first block of ED#E225 is not the unfreeze for Isolde's absence (IS#RivFreeze 1, InParty(Myself), !InParty Isolde)")
    c, a = eb[1] if len(eb) > 1 else ([], [])
    if not (G("IS#RivFreeze", 1) in c and orlist(c, [G("ED#E2TobRom", v) for v in (1, 3, 5, 7, 9)])
            and a == ['IncrementGlobal("ED#E2TobRom","GLOBAL",-1)']):
        fail("rivals: the second block of ED#E225 is not the IS#RivFreeze rollback")
    raises = [b for b in eb if 'IncrementGlobal("ED#E2TobRom","GLOBAL",1)' in b[1]]
    if len(raises) != 3:
        fail("rivals: %d ED#E225 blocks raise ED#E2TobRom, expected 3" % len(raises))
    for c, a in raises:
        if G("IS#RivFreeze", 0) not in c:
            fail("rivals: an ED#E225 block that raises ED#E2TobRom lacks IS#RivFreeze 0")
    for i, (c, a) in enumerate(eb):
        if i and 'IncrementGlobal("ED#E2TobRom","GLOBAL",1)' in a: break
    else:
        fail("rivals: no block of ED#E225 raises ED#E2TobRom")

def states(text):
    """{number: (trigger, [(cond, is_reply, do, target)])} of a decompiled dialogue."""
    res = {}
    for trig, num, body in re.findall(r"^IF (?:WEIGHT #-?\d+ (?:/\*.*?\*/\s*)?)?~([^~]*)~ THEN BEGIN (\d+)[^\n]*\n(.*?)^END", text, re.M | re.S):
        trs = []
        for cond, rest in re.findall(r"^  IF ~([^~]*)~ THEN(.*?)(?=^  IF ~|\Z)", body, re.M | re.S):
            do = re.search(r"DO ~([^~]*)~", rest, re.S)
            tg = re.search(r"(GOTO \d+|EXTERN ~[^~]+~ \d+|EXIT)", rest)
            trs.append((cond.strip(), "REPLY" in rest.split("DO")[0].split("~")[0] or bool(re.match(r"\s*REPLY", rest)),
                        do.group(1) if do else "", tg.group(1) if tg else ""))
        res[int(num)] = (trig.strip(), trs)
    return res

def check_dlg_tob(is_path, ed_path, is_name, ed_name, baf_path=None):
    ist, est = states(read(is_path)), states(read(ed_path))
    talk = [n for n, (t, _) in ist.items() if G("IS#RivTalk", 1) in t]
    if len(talk) != 1:
        fail("rivals: %d states with trigger IS#RivTalk 1 in %s, expected 1" % (len(talk), is_name)); return
    # The answers also restart IS#I25BRivalTimer (the closing banter waits a
    # delay after the choice); its delay decompiles to a number or a name (SIX_HOURS).
    TIMER = 'RealSetGlobalTimer("IS#I25BRivalTimer","GLOBAL",N)'
    sets = lambda do: sorted(re.sub(r'(RealSetGlobalTimer\("IS#I25BRivalTimer","GLOBAL",)\w+\)', r'\1N)', x.strip()) for x in do.split("\n") if x.strip())
    want = {
        1: [("IS#RivChoice", 1), ("IS#I2RomActive", 5), ("IS#I25Rom", 22), ("IS#RivFreeze", 0), ("IS#RivTalk", 3), ("IS#I2RomOther", 2)],
        2: [("IS#RivChoice", 2), ("ED#E2RomActive", 2), ("IS#RivFreeze", 0), ("IS#RivTalk", 3), ("IS#I2RomOther", 2)],
        3: [("IS#RivChoice", 3), ("ED#E2RomActive", 2), ("IS#I2RomActive", 5), ("IS#I25Rom", 22), ("IS#RivFreeze", 0), ("IS#RivTalk", 3), ("IS#I2RomOther", 2)],
    }
    ask = {}  # state -> {choice: n replies}, defer replies
    for n, (t, trs) in ist.items():
        got = {}
        for cond, rep, do, tg in trs:
            m = re.search(r'SetGlobal\("IS#RivChoice","GLOBAL",(\d)\)', do)
            if not m: continue
            ch = int(m.group(1))
            got[ch] = got.get(ch, 0) + 1
            exp = sorted(['SetGlobal("%s","GLOBAL",%d)' % kv for kv in want.get(ch, [])] + [TIMER])
            if not rep or sets(do) != exp:
                fail("rivals: the reply that sets IS#RivChoice %d in state %d of %s has wrong actions" % (ch, n, is_name))
        if got:
            ask[n] = (got, [x for x in trs if "IS#RivDefer" in x[2]])
    if not ask:
        fail("rivals: no reply sets IS#RivChoice"); return
    full = [n for n, (g, d) in ask.items() if g == {1: 1, 2: 1, 3: 1}]
    if len(full) != len(ask) or len(ask) != 3:
        fail("rivals: %d states answer the choice (each with the replies 1, 2 and 3 once), expected 3 (one per ask)" % len(ask))
    withdefer = [n for n, (g, d) in ask.items() if d]
    if len(withdefer) != 2:
        fail("rivals: %d ask states have a not-yet reply, expected 2 (the third offer has none)" % len(withdefer))
    for n, (g, d) in ask.items():
        for cond, rep, do, tg in d:
            if len(d) != 1 or "GlobalLT(\"IS#RivDefer\",\"GLOBAL\",2)" not in cond or "RivChoice" in do or not rep:
                fail("rivals: the not-yet reply in state %d is wrong" % n)
            if sets(do) != sorted(['IncrementGlobal("IS#RivDefer","GLOBAL",1)', 'SetGlobal("IS#RivTalk","GLOBAL",2)', 'SetGlobal("IS#I2Rested","GLOBAL",0)']):
                fail("rivals: the not-yet reply in state %d has wrong actions" % n)
    # nothing else sets the choice or Elara's romance for this talk
    isr = read(is_path)
    in_ask = sum(len(re.findall(r'SetGlobal\("IS#RivChoice"', x[2])) for n in ask for x in ist[n][1])
    if len(re.findall(r'SetGlobal\("IS#RivChoice"', isr)) != in_ask:
        fail("rivals: a state outside the choice talk sets IS#RivChoice")
    in_ask_ed = sum(len(re.findall(r'SetGlobal\("ED#E2RomActive"', x[2])) for n in ask for x in ist[n][1])
    if len(re.findall(r'SetGlobal\("ED#E2RomActive"', isr)) != in_ask_ed:
        fail("rivals: a state outside the choice talk sets ED#E2RomActive in %s" % is_name)
    if "IS#RivChoice" in read(ed_path) and re.search(r'SetGlobal\("IS#RivChoice"', read(ed_path)):
        fail("rivals: %s sets IS#RivChoice" % ed_name)
    # transfers
    for src, txt, tname, tst in ((is_name, isr, ed_name, est), (ed_name, read(ed_path), is_name, ist)):
        for nm, n in re.findall(r'EXTERN ~([^~]+)~ (\d+)', txt):
            if nm == tname and int(n) not in tst:
                fail("rivals: %s has an EXTERN into %s state %s that does not exist" % (src, tname, n))
    # the opening needs Elara in the party and able to talk
    trig = ist[talk[0]][0]
    if not re.search(r'InParty\("(?:ED#E2|ED#ELARA)"\)', trig) or not re.search(r'IsValidForPartyDialogue\("(?:ED#E2|ED#ELARA)"\)', trig):
        fail("rivals: the choice talk's opening lacks InParty and IsValidForPartyDialogue for Elara")
    # the start block's conditions imply the opening's trigger (the talk always opens when it starts)
    if baf_path:
        sb = [c for c, a in blocks(baf_path) if a in (["StartDialogueNoSet(Player1)"], ["StartDialogNoSet(Player1)"]) and G("IS#RivTalk", 1) in c]
        if len(sb) != 1:
            fail("rivals: %d start blocks for the choice talk in IS#I225, expected 1" % len(sb))
        else:
            norm = lambda x: re.sub(r'"(?:ED#ELARA)"', '"ED#E2"', x.strip())
            have = {norm(x) for x in sb[0]}
            for x in (l.strip() for l in trig.splitlines() if l.strip()):
                if norm(x) not in have:
                    fail("rivals: the opening condition %s of the choice talk is not in the start block's conditions" % x)
    # the talk's own path: opening -> Elara's line -> the three asks
    t_trs = ist[talk[0]][1]
    ext = [re.match(r"EXTERN ~([^~]+)~ (\d+)", x[3]) for x in t_trs]
    if len(t_trs) != 1 or not ext[0] or ext[0].group(1) != ed_name or int(ext[0].group(2)) not in est:
        fail("rivals: the opening does not hand over to one state of %s" % ed_name); return
    el = est[int(ext[0].group(2))][1]
    tgt = sorted(int(re.match(r"EXTERN ~[^~]+~ (\d+)", x[3]).group(1)) for x in el if x[3].startswith("EXTERN"))
    if tgt != sorted(ask):
        fail("rivals: Elara's line does not lead to exactly the three ask states")

def check_banter_tob(is_path, ed_path):
    files = {"IS": read(is_path), "ED": read(ed_path)}
    partner = {"IS": r'IsValidForPartyDialogue\("(?:ED#E2|ED#ELARA)"\)', "ED": r'IsValidForPartyDialogue\("(?:IS#I2|IS#ISOL)"\)'}
    st = {k: [(t, b) for t, b in re.findall(r"^IF (?:WEIGHT #-?\d+ (?:/\*.*?\*/\s*)?)?~([^~]*)~ THEN BEGIN \d+[^\n]*\n(.*?)^END", v, re.M | re.S)] for k, v in files.items()}
    def first_do(body):
        m = re.search(r"DO ~(.*?)~", body, re.S)
        return m.group(1) if m else ""
    total = sum(1 for k in st for t, b in st[k] if re.search(r'Global\("IS#I25BRival(?:End)?","GLOBAL",\d+\)', t))
    if total == 0:
        fail("rivals: 0 ToB openings"); return
    def gate(f, trig, label):
        for need in ('Global("ED#E2RomActive","GLOBAL",1)', 'Global("IS#I2RomActive","GLOBAL",1)'):
            if need not in trig and label.startswith("banter"):
                fail("rivals: %s in %s lacks %s" % (label, f, need))
        if 'RealGlobalTimerExpired("IS#I25BRivalTimer","GLOBAL")' not in trig:
            fail("rivals: %s in %s lacks the IS#I25BRivalTimer check" % (label, f))
        if not re.search(partner[f], trig):
            fail("rivals: %s in %s lacks IsValidForPartyDialogue for the other woman" % (label, f))
    for n in range(4):
        f, other = ("IS", "ED") if n % 2 == 0 else ("ED", "IS")
        g = 'Global("IS#I25BRival","GLOBAL",%d)' % n
        if any(g in t for t, b in st[other]):
            fail("rivals: ToB banter %d is in the %s file, expected the %s file only" % (n + 1, other, f))
        found = [(t, b) for t, b in st[f] if g in t]
        if len(found) != 1:
            fail("rivals: %d ToB openings for IS#I25BRival %d in the %s file, expected 1" % (len(found), n, f)); continue
        trig, body = found[0]
        lab = "banter %d" % (n + 1)
        if 'Global("IS#RivChoice","GLOBAL",0)' not in trig:
            fail("rivals: %s lacks IS#RivChoice 0" % lab)
        if '!Global("IS#RivTalk","GLOBAL",1)' not in trig:
            fail("rivals: %s lacks !Global IS#RivTalk 1 (the choice talk is pending)" % lab)
        gate(f, trig, lab)
        do = first_do(body)
        if 'IncrementGlobal("IS#I25BRival","GLOBAL",1)' not in do or 'RealSetGlobalTimer("IS#I25BRivalTimer","GLOBAL",' not in do:
            fail("rivals: %s does not raise IS#I25BRival and restart IS#I25BRivalTimer in its first action" % lab)
    # the closing banter: who opens depends on who was not chosen
    who = {1: "IS", 2: "ED", 3: "IS"}
    seen = {}
    for f in st:
        for trig, body in st[f]:
            if 'Global("IS#I25BRivalEnd","GLOBAL",0)' not in trig:
                continue
            m = re.findall(r'Global\("IS#RivChoice","GLOBAL",([0-4])\)', trig)
            ch = int(m[0]) if len(m) == 1 else None
            if ch is None or ch == 0:
                fail("rivals: a closing opening in the %s file has no single IS#RivChoice value 1-3" % f); continue
            seen.setdefault(ch, []).append(f)
            if 'GlobalGT("IS#RivChoice","GLOBAL",0)' not in trig or 'GlobalLT("IS#RivChoice","GLOBAL",4)' not in trig:
                fail("rivals: the closing opening for IS#RivChoice %d lacks GlobalGT 0 and GlobalLT 4" % ch)
            if re.search(r'Global\("(?:ED#E2|IS#I2)RomActive","GLOBAL",1\)', trig):
                fail("rivals: the closing opening for IS#RivChoice %d requires a RomActive 1 (the ended romance is 2 or 5)" % ch)
            gate(f, trig, "closing banter")
            if 'SetGlobal("IS#I25BRivalEnd","GLOBAL",1)' not in first_do(body):
                fail("rivals: the closing opening for IS#RivChoice %d does not set IS#I25BRivalEnd 1 in its first action" % ch)
    for ch in (1, 2, 3):
        if seen.get(ch) != [who[ch]]:
            fail("rivals: closing openings for IS#RivChoice %d are in %s, expected [%s]" % (ch, seen.get(ch), who[ch]))
    for k, v in files.items():
        if re.search(r'SetGlobal\("(?:IS#RivChoice|IS#RivFreeze|IS#RivTalk)"|(?:SetGlobal|IncrementGlobal)\("[^"]*RomActive"', v):
            fail("rivals: the %s banter file sets a rivalry choice or romance global" % k)
    n = sum(v.count('SetGlobal("IS#I25BRivalEnd","GLOBAL",1)') for v in files.values())
    if n != 3:
        fail("rivals: IS#I25BRivalEnd is set %d times, expected 3" % n)

def check_ar6200(path):
    bl = blocks(path)
    shown = lambda a: re.findall(r'TextScreen\("((?:IS|ED)#EP\w+)"\)', " ".join(a))
    fb = [i for i, (c, a) in enumerate(bl) if 'SetGlobal("IS#RivChoice","GLOBAL",4)' in a]
    if len(fb) != 1:
        fail("rivals: %d no-answer blocks in AR6200, expected 1" % len(fb)); return
    fc, fa = bl[fb[0]]
    want_c = {G("IS#RivChoice", 0), G("ED#E2RomActive", 1), G("IS#I2RomActive", 1)}
    # both women must be at the Throne: the fallback ends a romance only for a pair
    for e in ("ED#E2", "ED#ELARA"):
        if 'InParty("%s")' % e in fc:
            want_c.add('InParty("%s")' % e)
    for i in ("IS#I2", "IS#ISOL"):
        if 'InParty("%s")' % i in fc:
            want_c.add('InParty("%s")' % i)
    if sorted(x for x in fc if x.startswith("InParty(")) not in (['InParty("ED#E2")', 'InParty("IS#I2")'], ['InParty("ED#ELARA")', 'InParty("IS#I2")'],
                                                                   ['InParty("ED#E2")', 'InParty("IS#ISOL")'], ['InParty("ED#ELARA")', 'InParty("IS#ISOL")']):
        fail("rivals: the no-answer block of AR6200 does not need Isolde and Elara, one InParty each, in the party")
    if fb[0] != 0:
        fail("rivals: the no-answer block is block %d of AR6200, expected block 0" % fb[0])
    want_a = {'SetGlobal("IS#RivChoice","GLOBAL",4)', 'SetGlobal("ED#E2RomActive","GLOBAL",2)',
              'SetGlobal("IS#I2RomActive","GLOBAL",5)', 'SetGlobal("IS#RivFreeze","GLOBAL",0)',
              'SetGlobal("IS#RivTalk","GLOBAL",3)'}
    if set(fc) != want_c or len(fc) != 5:
        fail("rivals: the no-answer block of AR6200 has conditions %s" % fc)
    if set(fa) != want_a or len(fa) != 5:
        fail("rivals: the no-answer block of AR6200 has actions %s" % fa)
    eps = {}
    for i, (c, a) in enumerate(bl):
        for n in shown(a):
            eps.setdefault(n, []).append((i, c))
    isol = ["IS#EP1", "IS#EP2", "IS#EP3", "IS#EP4A", "IS#EP4B", "IS#EP4C", "IS#EP5A", "IS#EP5B", "IS#EP5C"]
    # Elara's v0.4.0 has ED#EP1-4 only; EP5-8 (the collector, v0.5.0 on) are
    # checked where they exist.
    elar = ["ED#EP%d" % n for n in range(1, 9)]
    for n in isol + elar:
        if n in elar[4:] and n not in eps:
            continue
        if len(eps.get(n, [])) != 1:
            fail("rivals: %d AR6200 blocks show %s, expected 1" % (len(eps.get(n, [])), n)); continue
        i, c = eps[n][0]
        if i < fb[0]:
            fail("rivals: the %s block is above the no-answer block" % n)
        g = G("IS#I2RomActive", 1) if n.startswith("IS#") else G("ED#E2RomActive", 1)
        romance = n[:6] in ("IS#EP4", "IS#EP5") or n in ("ED#EP3", "ED#EP4", "ED#EP7", "ED#EP8")
        if romance and g not in c:
            fail("rivals: the %s block does not need %s" % (n, g))
        if not romance and "!" + g not in c:
            fail("rivals: the %s block does not need !%s" % (n, g))
    if any("Continue()" in x for x in fa):
        fail("rivals: the no-answer block of AR6200 has Continue()")
    if any(i < fb[0] and shown(a2) for i, (c2, a2) in enumerate(bl)):
        fail("rivals: an epilogue block is above the no-answer block")

def check_baf_noelara(path):
    """IS#I225 decompiled from an install without Elara's ToB component: the freeze
    and start blocks hold False(), so the rivalry never fires and nothing freezes."""
    bl = blocks(path)
    fz = [c for c, a in bl if 'SetGlobal("IS#RivFreeze","GLOBAL",1)' in a and any(x.startswith('RealSetGlobalTimer("IS#RivTimer"') for x in a)]
    st = [c for c, a in bl if a in (["StartDialogueNoSet(Player1)"], ["StartDialogNoSet(Player1)"]) and G("IS#RivTalk", 1) in c]
    if len(fz) != 1 or len(st) != 1:
        fail("rivals: %d freeze and %d start blocks in IS#I225, expected 1 and 1" % (len(fz), len(st))); return
    for nm, c in (("freeze", fz[0]), ("start", st[0])):
        if "False()" not in c:
            fail("rivals: without Elara's ToB component the %s block of IS#I225 has no False()" % nm)

mode = sys.argv[1] if len(sys.argv) > 1 else ""
if mode == "dlg-soa" and len(sys.argv) == 4:
    check_dlg_soa(sys.argv[2], sys.argv[3])
elif mode == "baf-tob" and len(sys.argv) == 4:
    check_baf_tob(sys.argv[2], sys.argv[3])
elif mode == "baf-noelara" and len(sys.argv) == 3:
    check_baf_noelara(sys.argv[2])
elif mode == "banter-tob" and len(sys.argv) == 4:
    check_banter_tob(sys.argv[2], sys.argv[3])
elif mode == "dlg-tob" and len(sys.argv) in (6, 7):
    check_dlg_tob(*sys.argv[2:7])
elif mode == "ar6200" and len(sys.argv) == 3:
    check_ar6200(sys.argv[2])
else:
    print("usage: rivals-gate.py dlg-soa IS#I2B.d ED#E2B.d | baf-tob IS#I225.baf ED#E225.baf | baf-noelara IS#I225.baf | dlg-tob IS.d ED.d IS_NAME ED_NAME [IS#I225.baf] | banter-tob IS.d ED.d | ar6200 AR6200.baf"); sys.exit(2)
for b in bad: print("check: " + b)
sys.exit(1 if bad else 0)
