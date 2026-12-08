#!/usr/bin/env python3
"""The SoA interjections IS#I2I9-29 (bg2/dlg/interjections.d): ten main-plot
moments (9-18) and eleven side-quest moments (19-29).

Usage: soa-ict-gate.py OUTDIR TRA_FILE

OUTDIR holds the decompiled .d files of the hooked vanilla dialogues and
IS#I2J.d, her SoA join file. Each interjection must

  - sit in exactly the vanilla dialogue and state named in HOOKS, and only there;
  - be a transition that checks IsValidForPartyDialogue("IS#I2") (EET: "IS#ISOL") and the played-once
    global IS#I2I<n> at 0, sets it to 1, and goes EXTERN into IS#I2J;
  - have no vanilla action in the hooked state: none of its other transitions
    (the copies that I_C_T keeps) has a DO part, so Enemy(), EscapeArea(), item
    gives, journal entries and cutscenes can never move to her;
  - lead into a state of IS#I2J whose own transitions have no DO part (the copy
    carries no action at all);
  - have its text in the tra file at @8200 + 10 * (n - 9) for 9-18 and
    @8350 + 10 * (n - 19) for 19-29, 15 to 120 words.

Prints "check: ..." lines and exits 1 on failure.
"""
import os
import re
import sys

out, tra = sys.argv[1:3]
bad = []

# n: (dialogue, state, tra number)
HOOKS = {
    9: ("GAELAN", 24, 8200),
    10: ("ARAN", 12, 8210),
    11: ("PPIRENI1", 2, 8220),
    12: ("PPSAEM", 9, 8230),
    13: ("PPIRENI1", 10, 8240),
    14: ("UDSILVER", 10, 8250),
    15: ("UDPHAE01", 13, 8260),
    16: ("UDARDUL", 10, 8270),
    17: ("SUELHAN", 3, 8280),
    18: ("SUELLE", 20, 8290),
    # Side quests (tra @8350-@8499).
    19: ("UHMAY01", 12, 8350),
    20: ("SHAGHO02", 7, 8360),
    21: ("KPCAPT01", 7, 8370),
    22: ("FUAGNON", 6, 8380),
    23: ("INSPECT", 9, 8390),
    24: ("TRSKIN01", 1, 8400),
    25: ("FIRKRA01", 5, 8410),
    26: ("SAHKNG01", 36, 8420),
    27: ("LESTER", 1, 8430),
    28: ("SCSAIN", 3, 8440),
    29: ("HMELVIN", 4, 8450),
}


def states(name):
    """{label: [transition text, ...]} of a decompiled dialogue (comments removed)."""
    p = os.path.join(out, name + ".d")
    if not os.path.exists(p):
        bad.append("%s.d was not decompiled" % name)
        return {}
    t = re.sub(r"/\*.*?\*/", "", open(p, encoding="latin-1").read(), flags=re.S)
    res = {}
    for label, body in re.findall(
            r"^IF (?:WEIGHT #-?\d+\s*)?~[^~]*~ THEN BEGIN (\d+)[^\n]*\n(.*?)^END$", t, re.M | re.S):
        res[label] = [" ".join(x.split()) for x in re.split(r"(?m)^\s+(?=IF ~|\+ )", body)
                      if x.lstrip().startswith(("IF ~", "+ "))]
    return res


isolde = states("IS#I2J")
cache = {}
for n, (dlg, state, num) in HOOKS.items():
    g = "IS#I2I%d" % n
    if dlg not in cache:
        cache[dlg] = states(dlg)
    st = cache[dlg]
    mine = [(lab, tr) for lab, trs in st.items() for tr in trs if 'SetGlobal("%s","GLOBAL",1)' % g in tr]
    if len(mine) != 1:
        bad.append("%s: %d transitions set %s in %s, expected 1" % (g, len(mine), g, dlg))
        continue
    lab, tr = mine[0]
    if lab != str(state):
        bad.append("%s: hooked in %s state %s, expected state %d" % (g, dlg, lab, state))
    m = re.match(r'IF ~([^~]*)~ THEN DO ~([^~]*)~ EXTERN ~IS#I2J~ (\d+)$', tr)
    if not m:
        bad.append("%s: the transition into IS#I2J is not 'IF ~..~ THEN DO ~..~ EXTERN ~IS#I2J~ n': %s" % (g, tr))
        continue
    cond, act, target = m.groups()
    # Her script name is IS#I2 in BG2:EE and IS#ISOL on EET.
    if 'Global("%s","GLOBAL",0)' % g not in cond:
        bad.append('%s: transition lacks Global("%s","GLOBAL",0)' % (g, g))
    if not re.search(r'IsValidForPartyDialogue\("IS#(I2|ISOL)"\)', cond):
        bad.append('%s: transition lacks IsValidForPartyDialogue("IS#I2") / ("IS#ISOL")' % g)
    if act.split() != ['SetGlobal("%s","GLOBAL",1)' % g]:
        bad.append("%s: the transition's action is not just SetGlobal(%s, 1): %s" % (g, g, act))
    # No vanilla action in the hooked state (the copies of its transitions).
    for t2 in st[lab]:
        if t2 == tr:
            continue
        if re.search(r"\bDO ~", t2):
            bad.append("%s: %s state %s has a transition with an action: %s" % (g, dlg, lab, t2))
    # The state the transition leads to in her join file has no action either.
    if target not in isolde:
        bad.append("%s: IS#I2J has no state %s" % (g, target))
    else:
        for t2 in isolde[target]:
            if re.search(r"\bDO ~", t2):
                bad.append("%s: her IS#I2J state %s has a transition with an action: %s" % (g, target, t2))
        if not isolde[target]:
            bad.append("%s: her IS#I2J state %s has no transitions" % (g, target))
    # The global is used in this dialogue only.
    for other in cache:
        if other != dlg and any(g in tr for trs in cache[other].values() for tr in trs):
            bad.append("%s also appears in %s" % (g, other))

# Texts.
tt = open(tra, encoding="utf-8").read()
for n, (dlg, state, num) in HOOKS.items():
    m = re.search(r"^@%d\s*=\s*~(.*?)~" % num, tt, re.M | re.S)
    if not m:
        bad.append("IS#I2I%d: %s has no @%d" % (n, os.path.basename(tra), num))
        continue
    w = len(m.group(1).split())
    if not 15 <= w <= 120:
        bad.append("IS#I2I%d: @%d has %d words, want 15 to 120" % (n, num, w))
nums = sorted(int(x) for x in re.findall(r"^@(\d+)\s*=", tt, re.M))
for x in nums:
    if (8200 <= x <= 8499) and x not in [h[2] for h in HOOKS.values()]:
        bad.append("@%d is in the interjection range but belongs to no reaction" % x)

for b in bad:
    print("check: " + b)
sys.exit(1 if bad else 0)
