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
# baf-tob: the RIVALRY blocks of IS#I225 (unfreeze, rollback, freeze, ready,
# re-offer, start, in that order, above every block that raises IS#I25Rom), the
# rollback on top of ED#E225, and the joke start block's IS#RivFreeze 0.
#
# dlg-tob: the choice talk in IS#I25J (IS#I2J on EET after EET_end) and Elara's
# join file (ED#E25J, ED#E2J after EET_end): one state with trigger
# IS#RivTalk 1, three answers with exactly the table's actions, "not yet" only
# below two deferrals, every transfer into her file resolves, and nothing else
# sets IS#RivChoice.
#
# Prints "check: rivals: <reason>" lines and exits 1 on failure.
import re, sys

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
    for trig, body in re.findall(r"^IF (?:WEIGHT #-?\d+ )?~([^~]*)~ THEN BEGIN \d+[^\n]*\n(.*?)^END", text, re.M | re.S):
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
    preds = [
        ("unfreeze", lambda c, a: G("IS#RivFreeze", 1) in c and orlist(c, ["!" + G("ED#E2RomActive", 1), "!" + G("IS#I2RomActive", 1)])
                                  and a == ['SetGlobal("IS#RivFreeze","GLOBAL",0)', 'SetGlobal("IS#RivTalk","GLOBAL",0)']),
        ("rollback", lambda c, a: G("IS#RivFreeze", 1) in c and orlist(c, ODD) and a == ['IncrementGlobal("IS#I25Rom","GLOBAL",-1)']),
        ("freeze", lambda c, a: all(x in c for x in (G("IS#RivChoice", 0), G("IS#RivFreeze", 0), G("ED#E2RomActive", 1), G("IS#I2RomActive", 1)))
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
                               and a in (["StartDialogueNoSet(Player1)"], ["StartDialogNoSet(Player1)"])),
    ]
    idx = []
    for name, pr in preds:
        f = find(pr)
        if len(f) != 1:
            fail("rivals: no freeze block (%s)" % ("no %s block in IS#I225" % name if not f else "%d %s blocks in IS#I225, expected 1" % (len(f), name))); return
        idx.append(f[0])
    if idx != sorted(idx):
        fail("rivals: the six RIVALRY blocks of IS#I225 are not in order unfreeze, rollback, freeze, ready, re-offer, start")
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
    if not (G("IS#RivFreeze", 1) in c and orlist(c, [G("ED#E2TobRom", v) for v in (1, 3, 5, 7, 9)])
            and a == ['IncrementGlobal("ED#E2TobRom","GLOBAL",-1)']):
        fail("rivals: the first block of ED#E225 is not the IS#RivFreeze rollback")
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
    for trig, num, body in re.findall(r"^IF (?:WEIGHT #-?\d+ )?~([^~]*)~ THEN BEGIN (\d+)[^\n]*\n(.*?)^END", text, re.M | re.S):
        trs = []
        for cond, rest in re.findall(r"^  IF ~([^~]*)~ THEN(.*?)(?=^  IF ~|\Z)", body, re.M | re.S):
            do = re.search(r"DO ~([^~]*)~", rest, re.S)
            tg = re.search(r"(GOTO \d+|EXTERN ~[^~]+~ \d+|EXIT)", rest)
            trs.append((cond.strip(), "REPLY" in rest.split("DO")[0].split("~")[0] or bool(re.match(r"\s*REPLY", rest)),
                        do.group(1) if do else "", tg.group(1) if tg else ""))
        res[int(num)] = (trig.strip(), trs)
    return res

def check_dlg_tob(is_path, ed_path, is_name, ed_name):
    ist, est = states(read(is_path)), states(read(ed_path))
    talk = [n for n, (t, _) in ist.items() if G("IS#RivTalk", 1) in t]
    if len(talk) != 1:
        fail("rivals: %d states with trigger IS#RivTalk 1 in %s, expected 1" % (len(talk), is_name)); return
    sets = lambda do: sorted(x.strip() for x in do.split("\n") if x.strip())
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
            exp = sorted('SetGlobal("%s","GLOBAL",%d)' % kv for kv in want.get(ch, []))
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
    # the talk's own path: opening -> Elara's line -> the three asks
    t_trs = ist[talk[0]][1]
    ext = [re.match(r"EXTERN ~([^~]+)~ (\d+)", x[3]) for x in t_trs]
    if len(t_trs) != 1 or not ext[0] or ext[0].group(1) != ed_name or int(ext[0].group(2)) not in est:
        fail("rivals: the opening does not hand over to one state of %s" % ed_name); return
    el = est[int(ext[0].group(2))][1]
    tgt = sorted(int(re.match(r"EXTERN ~[^~]+~ (\d+)", x[3]).group(1)) for x in el if x[3].startswith("EXTERN"))
    if tgt != sorted(ask):
        fail("rivals: Elara's line does not lead to exactly the three ask states")

mode = sys.argv[1] if len(sys.argv) > 1 else ""
if mode == "dlg-soa" and len(sys.argv) == 4:
    check_dlg_soa(sys.argv[2], sys.argv[3])
elif mode == "baf-tob" and len(sys.argv) == 4:
    check_baf_tob(sys.argv[2], sys.argv[3])
elif mode == "dlg-tob" and len(sys.argv) == 6:
    check_dlg_tob(*sys.argv[2:6])
else:
    print("usage: rivals-gate.py dlg-soa IS#I2B.d ED#E2B.d | baf-tob IS#I225.baf ED#E225.baf | dlg-tob IS.d ED.d IS_NAME ED_NAME"); sys.exit(2)
for b in bad: print("check: " + b)
sys.exit(1 if bad else 0)
