#!/usr/bin/env python3
# Checks of the romance jokes (bg2/dlg/jokes.d and the joke blocks of
# bg2/baf/IS#I2.baf and tob/baf/IS#I225.baf), run by bg2-checks.sh,
# tob-checks.sh and eet-checks.sh on decompiled files:
#
#   joke-gate.py dlg DLG.d bg2_jokes.tra COPIES
#   joke-gate.py baf SCRIPT.baf soa|tob
#
# COPIES is how often each joke is in the dialogue: 1, or 2 in the IS#I2J that
# EET_end builds from IS#I2J and IS#I25J. Both copies of a joke must then be
# identical, since the first one answers in both campaigns.
#
# Prints "check: <reason>" lines and exits 1 on failure.
import re, sys

bad = []
def fail(m):
    if m not in bad: bad.append(m)

NOW, JOKE = "IS#JokeNow", "IS#Joke"
def G(name, val): return 'Global("%s","GLOBAL",%d)' % (name, val)

def read(path):
    try:
        return open(path, encoding="latin-1").read()
    except OSError:
        print("check: jokes: %s was not decompiled" % path)
        sys.exit(1)

def check_dlg(path, tra_path, copies):
    t = read(path)
    tra = {int(n): s for n, s in re.findall(r"@(\d+)\s*=\s*~([^~]*)~", read(tra_path))}
    st = {}
    for trig, num, body in re.findall(r"^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN (\d+)[^\n]*\n(.*?)^END", t, re.M | re.S):
        say = re.match(r"\s*SAY (.*?)(?=^\s*IF ~|\Z)", body, re.M | re.S)
        trs = []
        for tt, rest in re.findall(r"^  IF ~(.*?)~ THEN(.*?)(?=^  IF ~|\Z)", body, re.M | re.S):
            do = re.search(r"DO ~(.*?)~", rest, re.S)
            goto = re.search(r"GOTO (\d+)", rest)
            rep = re.search(r"REPLY (#\d+(?:\s*/\*.*?\*/)?)", rest, re.S)
            trs.append({"trig": tt.strip(), "reply": rep.group(1) if rep else "",
                        "do": do.group(1).split() if do else [],
                        "goto": int(goto.group(1)) if goto else None, "exit": "EXIT" in rest})
        st[int(num)] = {"trig": trig.split(), "say": say.group(1) if say else "", "trs": trs}

    jokes = {n for n, s in st.items() if G(NOW, 1) in s["trig"]}
    if len(jokes) != 11 * copies:
        fail("%d joke states (IS#JokeNow 1), expected %d" % (len(jokes), 11 * copies))
    for k in range(11):
        base = 4400 + k * 10
        want = [tra.get(base + i) for i in range(5)]
        if None in want:
            fail("bg2_jokes.tra lacks strings @%d-@%d" % (base, base + 4)); continue
        mine = sorted(n for n in jokes if sorted(st[n]["trig"]) == sorted([G(NOW, 1), G(JOKE, k)]))
        if len(mine) != copies:
            fail("joke %d: %d states triggered by exactly IS#JokeNow 1 and IS#Joke %d, expected %d" % (k + 1, len(mine), k, copies))
        for n in mine:
            s = st[n]
            if want[0] not in s["say"]:
                fail("joke %d does not open with @%d" % (k + 1, base))
            if len(s["trs"]) != 2:
                fail("joke %d has %d replies, expected 2" % (k + 1, len(s["trs"]))); continue
            for i, tr in enumerate(s["trs"]):
                reply, answer = want[1 + 2 * i], want[2 + 2 * i]
                if tr["trig"] or reply not in tr["reply"]:
                    fail("joke %d: reply %d is not @%d, unconditional" % (k + 1, i + 1, base + 1 + 2 * i))
                do = tr["do"]
                if not (len(do) == 3 and do[0] == 'SetGlobal("%s","GLOBAL",0)' % NOW
                        and do[1] == 'IncrementGlobal("%s","GLOBAL",1)' % JOKE
                        and do[2].startswith('RealSetGlobalTimer("IS#JokeTimer","GLOBAL",')):
                    fail("joke %d: reply %d does not exactly clear IS#JokeNow, count IS#Joke and restart IS#JokeTimer (%s)" % (k + 1, i + 1, do))
                a = st.get(tr["goto"])
                if not a or answer not in a["say"] or a["trs"] != [{"trig": "", "reply": "", "do": [], "goto": None, "exit": True}]:
                    fail("joke %d: reply %d is not answered with @%d and EXIT" % (k + 1, i + 1, base + 2 + 2 * i))
    if copies == 1 and jokes:
        # Weight order: a ready talk's state must come before every joke, so a
        # click or a StartDialogue never gets a joke instead of a talk.
        # Component 4's scene openings (IS#MaturePending) are started only
        # while IS#JokeNow is 0, when no joke state can be true.
        later = [n for n, s in st.items() if s["trig"] and n not in jokes and n > min(jokes)
                 and re.search(r"IS#I2(5)?(Friend|Rom|After|Clue|Recon|Ald)", " ".join(s["trig"]))
                 and "IS#MaturePending" not in " ".join(s["trig"])]
        if later:
            fail("talk states %s come after the first joke state %d" % (later[:5], min(jokes)))

# The "talk ready" values of every track the joke's script knows.
SOA_READY = {"IS#I2Friend": range(1, 20, 2), "IS#I2Rom": range(1, 60, 2), "IS#I2After": (1, 3, 5),
             "IS#I2Recon": (1,), "IS#I2RomOther": (1,), "IS#I2Clue": (1, 3)}
TOB_READY = {"IS#I25Friend": range(1, 14, 2), "IS#I25Rom": range(1, 22, 2), "IS#I25Recon": (1,),
             "IS#I25Ald": (1, 3), "IS#I2RomOther": (1,)}
# SoA counters a ToB raise block still tests (left odd before the carry-over).
TOB_SOA = {"IS#I2Friend": range(1, 20, 2), "IS#I2Rom": range(1, 60, 2), "IS#I2After": (1, 3, 5)}

def check_baf(path, track):
    t = read(path)
    blocks = []
    for m in re.finditer(r"^IF\n(.*?)^THEN\n(.*?)^END", t, re.M | re.S):
        clean = lambda s: [x for x in (re.sub(r"\s*//.*$", "", l).strip() for l in s.splitlines()) if x]
        blocks.append((clean(m.group(1)), [a for a in clean(m.group(2)) if not a.startswith("RESPONSE")]))

    def ev1(term, c):
        m = re.match(r"(!?)(\w+)\((.*)\)$", term)
        neg, f, a = m.group(1) == "!", m.group(2), [x.strip().strip('"') for x in m.group(3).split(",")]
        if f == "Global": r = c["V"].get(a[0], 0) == int(a[2])
        elif f == "GlobalGT": r = c["V"].get(a[0], 0) > int(a[2])
        elif f == "GlobalLT": r = c["V"].get(a[0], 0) < int(a[2])
        elif f == "InParty": r = c["party"]
        elif f == "IsValidForPartyDialogue": r = c["valid"] != a[0]
        elif f == "CombatCounter": r = c["combat"] == int(a[0])
        elif f == "See": r = c["enemy"]
        elif f == "AreaCheck": r = c["area"] == a[0]
        elif f == "RealGlobalTimerExpired": r = a[0] in c["expired"]
        else: r = False
        return r != neg

    def ev(trig, c):
        i = 0
        while i < len(trig):
            m = re.match(r"OR\((\d+)\)$", trig[i])
            if m:
                n = int(m.group(1))
                if len(trig) < i + 1 + n:
                    fail("jokes: an OR(%d) has too few triggers" % n); return False
                if not any(ev1(x, c) for x in trig[i + 1:i + 1 + n]): return False
                i += 1 + n
            else:
                if not ev1(trig[i], c): return False
                i += 1
        return True

    def ctx(extra=None, **kw):
        c = {"V": {"IS#I2RomActive": 1, "IS#I2Inv3": 1}, "party": True, "valid": None, "combat": 0,
             "enemy": False, "area": "AR0020", "expired": {"IS#JokeTimer"}}
        c["V"].update(extra or {})
        c.update(kw)
        return c

    start = [i for i, b in enumerate(blocks) if 'SetGlobal("%s","GLOBAL",1)' % NOW in b[1]]
    if len(start) != 1:
        fail("%d blocks set IS#JokeNow 1, expected 1" % len(start)); return
    start = start[0]
    trig, acts = blocks[start]
    if start != len(blocks) - 1:
        fail("the joke start block is not the last block of the script")
    if not (len(acts) == 3 and acts[0] == 'SetGlobal("%s","GLOBAL",1)' % NOW
            and acts[1].startswith('RealSetGlobalTimer("IS#JokeLatch","GLOBAL",')
            and re.match(r"StartDialog(ue)?NoSet\(Player1\)$", acts[2])):
        fail("the joke start block's actions are %s" % acts)
    for need in ("InParty(Myself)", 'GlobalLT("%s","GLOBAL",11)' % JOKE,
                 'RealGlobalTimerExpired("IS#JokeTimer","GLOBAL")', G("IS#I2RomActive", 1), G("IS#I2RomFreeze", 0),
                 "IsValidForPartyDialogue(Myself)", "IsValidForPartyDialogue(Player1)", "CombatCounter(0)", "!See([ENEMY])"):
        if need not in trig: fail("the joke start block does not require %s" % need)
    ready = SOA_READY if track == "soa" else TOB_READY
    carried = {} if track == "soa" else TOB_SOA
    if not ev(trig, ctx()):
        fail("the joke start block is false for an accepted, unfrozen romance with nothing ready")
    never = [("11 jokes heard", ctx({JOKE: 11})), ("no romance", ctx({"IS#I2RomActive": 0})),
             ("an ended romance", ctx({"IS#I2RomActive": 2})), ("a dormant romance", ctx({"IS#I2RomActive": 4})),
             ("a frozen romance", ctx({"IS#I2RomFreeze": 1})), ("out of the party", ctx(party=False)),
             ("combat", ctx(combat=1)), ("an enemy in sight", ctx(enemy=True)),
             ("Isolde unable to talk", ctx(valid="Myself")), ("the player unable to talk", ctx(valid="Player1")),
             ("the joke timer running", ctx(expired=set()))]
    never += [("the night at %d" % v, ctx({"IS#I2Inv3": v})) for v in (0, 2, 3, 4)]
    if track == "soa":
        never += [("a Hell trial area (%s)" % a, ctx(area=a)) for a in ("AR2900", "AR2901", "AR2902", "AR2903", "AR2904", "AR2905")]
    if track == "tob":
        never.append(("the final battle's area", ctx(area="AR6200")))
        never += [("both nights declined (%d)" % v, ctx({"IS#I2Inv3": 4, "IS#I2Inv6": v})) for v in (0, 2, 3)]
        if not ev(trig, ctx({"IS#I2Inv3": 4, "IS#I2Inv6": 1})):
            fail("the joke start block does not accept the night of ToB invitation 6 (IS#I2Inv6 1)")
    for name, vals in list(ready.items()) + list(carried.items()):
        never += [("%s %d ready" % (name, v), ctx({name: v})) for v in vals]
    for what, c in never:
        if ev(trig, c): fail("the joke start block fires with %s" % what)

    timer = [b for b in blocks if any(a.startswith('RealSetGlobalTimer("IS#JokeTimer",') for a in b[1])]
    if len(timer) != 1:
        fail("%d blocks start IS#JokeTimer, expected 1" % len(timer))
    else:
        tt, ta = timer[0]
        for need in ("InParty(Myself)", G("IS#JokeTimerOn", 0), G("IS#I2RomActive", 1)):
            if need not in tt: fail("the block starting IS#JokeTimer does not require %s" % need)
        if 'SetGlobal("IS#JokeTimerOn","GLOBAL",1)' not in ta:
            fail("the block starting IS#JokeTimer does not set IS#JokeTimerOn 1")
        if not ev(tt, ctx()) or ev(tt, ctx({"IS#I2Inv3": 2})):
            fail("the block starting IS#JokeTimer does not follow the accepted night")

    # A latch left behind (the dialogue did not open) is cleared: at once when a
    # talk is ready or the romance freezes, else when IS#JokeLatch runs out,
    # and always above the blocks that raise or start a talk.
    clear = [i for i, b in enumerate(blocks) if 'SetGlobal("%s","GLOBAL",0)' % NOW in b[1]]
    if not clear:
        fail("nothing clears a left-over IS#JokeNow"); return
    for i in clear:
        if blocks[i][1] != ['SetGlobal("%s","GLOBAL",0)' % NOW, "Continue()"] or G(NOW, 1) not in blocks[i][0]:
            fail("a block clearing IS#JokeNow does more than clear it and Continue()")
    cleared = lambda c: any(ev(blocks[i][0], c) for i in clear)
    latched = lambda extra=None, expired=(): ctx(dict({NOW: 1}, **(extra or {})), expired=set(expired))
    if cleared(latched()):
        fail("IS#JokeNow is cleared while the joke is still being started")
    if not cleared(latched(expired=["IS#JokeLatch"])):
        fail("IS#JokeNow is not cleared when IS#JokeLatch runs out")
    if not cleared(latched({"IS#I2RomFreeze": 1})):
        fail("IS#JokeNow is not cleared when the romance freezes")
    if track == "tob" and not cleared(latched({"IS#RivFreeze": 1})):
        fail("IS#JokeNow is not cleared when the rivalry freezes")
    for name, vals in ready.items():
        for v in vals:
            if not cleared(latched({name: v})):
                fail("IS#JokeNow is not cleared when %s %d is ready" % (name, v))
    # A block that waits for IS#JokeNow 0 (component 4's scene starts) cannot
    # take a latched joke's place, wherever it is.
    talk = [i for i, b in enumerate(blocks) if i != start and "PartyRested()" not in b[0]
            and 'Global("IS#JokeNow","GLOBAL",0)' not in b[0]
            and (("IsValidForPartyDialogue(Myself)" in b[0] and any(a.startswith("StartDialog") for a in b[1]))
                 or any('RealGlobalTimerExpired("IS#I2%sTimer' % ("Talk" if track == "soa" else "5") in x for x in b[0]))]
    if talk and max(clear) > min(talk):
        fail("a block clearing IS#JokeNow comes after a block that raises or starts a talk")

if sys.argv[1] == "dlg":
    check_dlg(sys.argv[2], sys.argv[3], int(sys.argv[4]))
else:
    check_baf(sys.argv[2], sys.argv[3])
for b in bad: print("check: jokes: " + b)
sys.exit(1 if bad else 0)
