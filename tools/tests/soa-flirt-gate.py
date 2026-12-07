#!/usr/bin/env python3
# SoA side of the BG1 flirt track, read from decompiled dialogues. Run by
# bg2-checks.sh and eet-checks.sh; prints "check: <reason>" lines and exits 1 on
# failure.
#
#   soa-flirt-gate.py talk1 IS#I2J.d   friendship talk 1 offers exactly two
#       romance-start replies (IS#I2RomActive 1), both only while IS#I2RomActive
#       is 0, with the same actions: the plain one with
#       !Global("IS#FlirtEnd","GLOBAL",1), and the one that remembers BG1 with
#       Global("IS#FlirtEnd","GLOBAL",1), answered by her own line. So exactly
#       one of them can be true.
#   soa-flirt-gate.py reunion IS#I2.d  (EET only) each of the three reunion
#       variants (IS#EETParting below 2, 2, 3) has a path with IS#FlirtEnd 1
#       that says the remembering line, and one without it that does not; both
#       offer the same replies with the same effects.
import re
import sys

mode, path = sys.argv[1], sys.argv[2]
try:
    t = open(path, encoding="latin-1").read()
except OSError:
    print(f"check: SoA flirt: {path} was not decompiled")
    sys.exit(1)
FE = 'Global("IS#FlirtEnd","GLOBAL",1)'
bad = []

# state number -> trigger, SAY text and transitions
st = {}
for trig, num, say, body in re.findall(
        r"~([^~]*)~ THEN BEGIN (\d+)[^\n]*\n\s*SAY ([^\n]*(?:\n(?!\s*IF ~)[^\n]*)*)\n(.*?)^END$", t, re.M | re.S):
    trs = []
    for x in re.split(r"(?m)^\s+(?=IF ~)", body):
        m = re.match(r"IF ~([^~]*)~ THEN (?:REPLY (#\d+) (?:/\*.*?\*/ )?)?(?:DO ~([^~]*)~ )?(.*)", " ".join(x.split()))
        if m:
            trs.append({"trig": m.group(1).strip(), "reply": m.group(2), "do": m.group(3) or "", "to": m.group(4)})
    st[num] = {"trig": " ".join(trig.split()), "say": " ".join(say.split()), "trs": trs}

def goto(tr):
    m = re.match(r"GOTO (\d+)", tr["to"])
    return m.group(1) if m else None

if mode == "talk1":
    talk = [s for s in st.values() if s["trig"] == 'Global("IS#I2Friend","GLOBAL",1)']
    if len(talk) != 1:
        bad.append(f"want one friendship talk 1 state, found {len(talk)}")
    else:
        rom = [x for x in talk[0]["trs"] if 'SetGlobal("IS#I2RomActive","GLOBAL",1)' in x["do"]]
        active0 = 'Global("IS#I2RomActive","GLOBAL",0)'
        plain = [x for x in rom if x["trig"].split() == [active0, "!" + FE]]
        flirt = [x for x in rom if x["trig"].split() == [active0, FE]]
        if len(rom) != 2 or len(plain) != 1 or len(flirt) != 1:
            bad.append("friendship talk 1: want one plain and one BG1-aware romance reply, found "
                       f"{[x['trig'] for x in rom]}")
        else:
            plain, flirt = plain[0], flirt[0]
            if plain["do"].split() != flirt["do"].split():
                bad.append("friendship talk 1: the two romance replies have different actions")
            if plain["reply"] == flirt["reply"] or goto(plain) == goto(flirt):
                bad.append("friendship talk 1: the BG1-aware reply has no text or answer of its own")
            a = st.get(goto(flirt))
            if not a or "It is rather shabbier than I pictured" not in a["say"] or \
                    [(x["trig"], x["do"], x["to"]) for x in a["trs"]] != [("", "", "EXIT")]:
                bad.append("friendship talk 1: the BG1-aware reply is not answered with @4311 and EXIT")

elif mode == "reunion":
    def walk(n, flirt):
        """Lines said and replies offered from state n with IS#FlirtEnd flirt."""
        says, replies, seen, todo = [], set(), set(), [n]
        while todo:
            x = todo.pop()
            if x in seen or x not in st:
                continue
            seen.add(x)
            says.append(st[x]["say"])
            for tr in st[x]["trs"]:
                if tr["trig"] == (("!" + FE) if flirt else FE):
                    continue
                if tr["reply"]:
                    replies.add((tr["reply"], tr["do"]))
                elif tr["do"]:
                    replies.add(("", tr["do"]))
                if goto(tr):
                    todo.append(goto(tr))
        return " ".join(says), replies
    for gate, line, other in (('GlobalLT("IS#EETParting","GLOBAL",2)', "I have not struck out what I said", 'We kept saying'),
                              ('Global("IS#EETParting","GLOBAL",2)', 'We kept saying', "I have not struck out what I said"),
                              ('Global("IS#EETParting","GLOBAL",3)', 'We kept saying', "I have not struck out what I said")):
        entry = [n for n, s in st.items() if gate in s["trig"] and "!" + gate not in s["trig"]]
        if len(entry) != 1:
            bad.append(f"reunion: want one state with {gate}, found {len(entry)}")
            continue
        with_say, with_rep = walk(entry[0], True)
        without_say, without_rep = walk(entry[0], False)
        if line not in with_say or other in with_say:
            bad.append(f"reunion {gate}: with IS#FlirtEnd 1 she does not say '{line}'")
        if line in without_say or other in without_say:
            bad.append(f"reunion {gate}: she remembers the flirt without IS#FlirtEnd 1")
        if with_rep != without_rep:
            bad.append(f"reunion {gate}: replies or effects differ with IS#FlirtEnd 1: "
                       f"{sorted(with_rep ^ without_rep)}")
        if not any(r for r, _ in with_rep if r):
            bad.append(f"reunion {gate}: no replies found")
else:
    sys.exit(f"usage: {sys.argv[0]} talk1|reunion FILE.d")
for b in bad:
    print("check: SoA flirt: " + b)
sys.exit(1 if bad else 0)
