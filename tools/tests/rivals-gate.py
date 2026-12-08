#!/usr/bin/env python3
# Checks of the Elara-Isolde rivalry (bg2/dlg/rivals.d and later tob parts),
# run by bg2-checks.sh and eet-checks.sh on decompiled files:
#
#   rivals-gate.py dlg-soa IS#I2B.d ED#E2B.d
#
# dlg-soa: the six SoA openings (IS#I2BRival 0-5), who opens, their gates and
# counter, and that no banter sets a romance global.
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

mode = sys.argv[1] if len(sys.argv) > 1 else ""
if mode == "dlg-soa" and len(sys.argv) == 4:
    check_dlg_soa(sys.argv[2], sys.argv[3])
else:
    print("usage: rivals-gate.py dlg-soa IS#I2B.d ED#E2B.d"); sys.exit(2)
for b in bad: print("check: " + b)
sys.exit(1 if bad else 0)
