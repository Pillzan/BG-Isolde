"""Verify Isolde's opt-in scenes in decompiled, installed resources.

Usage: mature-gates.py OUT_DIR TOB MERGED
"""
from pathlib import Path
import re
import sys

out = Path(sys.argv[1])
tob, merged = int(sys.argv[2]), int(sys.argv[3])
SOA, TOB = (1, 2, 4, 6), (3, 5)
COMMON = ['Global("IS#I2RomActive","GLOBAL",1)', 'Global("IS#I2RomFreeze","GLOBAL",0)',
          'Global("IS#RivFreeze","GLOBAL",0)',
          'Gender(Player1,MALE)']
EXTRA = {
    1: ['Global("IS#I2Inv3","GLOBAL",1)', 'GlobalGT("IS#I2Rom","GLOBAL",31)'],
    2: ['Global("IS#I2Inv3","GLOBAL",1)', 'GlobalGT("IS#I2Rom","GLOBAL",55)', 'AreaCheck("AR0406")'],
    4: ['Global("IS#I2Inv3","GLOBAL",1)', 'GlobalGT("IS#I2Rom","GLOBAL",57)'],
    6: ['Global("IS#I2Inv3","GLOBAL",1)', 'Global("IS#I2Inv4","GLOBAL",1)', 'AreaCheck("AR0704")'],
    3: ['Global("IS#I2Inv6","GLOBAL",1)', '!AreaCheck("AR6200")', '!Global("IS#RivChoice","GLOBAL",0)'],
    5: ['Global("IS#I2Inv5","GLOBAL",1)', '!AreaCheck("AR6200")', '!Global("IS#RivChoice","GLOBAL",0)'],
}
failed = []


def norm(text):
    return re.sub(r'\s+', '', text).casefold()


def expect(text, tokens, label):
    for token in tokens:
        if norm(token) not in norm(text):
            failed.append(f"{label}: missing {token}")


def blocks(script):
    return re.findall(r'^IF\b.*?^END\b', script, re.M | re.S)


def openings(dialogue):
    return {m['id']: m for m in re.finditer(
        r'^IF (?:WEIGHT #-?\d+ [^~]*)?~(?P<trigger>.*?)~ THEN BEGIN (?P<id>\d+)\b(?P<body>.*?)^END\b',
        dialogue, re.M | re.S)}


def check(numbers, script, dialogue, label):
    bl = blocks(script)
    starts = [b for b in bl if 'StartDialogNoSet(Player1)' in b and 'IS#MaturePending' in b]
    if not starts:
        failed.append(f"{label}: no scene start block")
    for b in starts:
        expect(b, COMMON + ['Global("ED#MaturePending","GLOBAL",0)', 'Global("IS#JokeNow","GLOBAL",0)'], f"{label} start")
    states = openings(dialogue)
    for n in numbers:
        queue = [b for b in bl if f'SetGlobal("IS#MaturePending","GLOBAL",{n})' in b]
        if len(queue) != 1:
            failed.append(f"scene {n}: want one queue block, found {len(queue)}")
            continue
        expect(queue[0], COMMON + EXTRA[n] + ['Global("IS#MaturePending","GLOBAL",0)',
               'Global("ED#MaturePending","GLOBAL",0)', f'GlobalLT("IS#Mature{n}","GLOBAL",2)'],
               f"scene {n} queue")
        if n != 3:
            expect(queue[0], ['PartyRested()'], f"scene {n} queue")
        opening = [s for s in states.values() if f'Global("IS#MaturePending","GLOBAL",{n})' in s['trigger']]
        if len(opening) != 1:
            failed.append(f"scene {n}: want one opening state, found {len(opening)}")
            continue
        expect(opening[0]['trigger'], COMMON + EXTRA[n], f"scene {n} opening")
        for v in (2, 3):
            if f'SetGlobal("IS#Mature{n}","GLOBAL",{v})' not in dialogue:
                failed.append(f"scene {n}: no reply sets IS#Mature{n} to {v}")
    # A queued scene is dropped when Elara's is pending or the protagonist is not male.
    cancel = [b for b in bl if 'SetGlobal("IS#MaturePending","GLOBAL",0)' in b and 'GlobalGT("ED#MaturePending","GLOBAL",0)' in b]
    drop = [b for b in bl if 'SetGlobal("IS#MaturePending","GLOBAL",0)' in b and '!Global("IS#I2RomActive","GLOBAL",1)' in b]
    if not drop or not all('Global("IS#I2RomFreeze","GLOBAL",1)' in b.replace('!Global("IS#I2RomFreeze","GLOBAL",1)', '') for b in drop):
        failed.append(f"{label}: the drop block for a lost romance does not also drop on IS#I2RomFreeze 1")
    if not cancel or not any('!Gender(Player1,MALE)' in b for b in cancel):
        failed.append(f"{label}: no cancel block for Elara's pending scene and the protagonist")


soa_dialogue = (out / "IS#I2J.d").read_text()
check(SOA, (out / "IS#I2.baf").read_text(), soa_dialogue, "SoA")
if tob:
    tob_dialogue = soa_dialogue if merged else (out / "IS#I25J.d").read_text()
    check(TOB, (out / "IS#I225.baf").read_text(), tob_dialogue, "ToB")
for line in failed:
    print("check:", line)
if failed:
    sys.exit(1)
print(f"Verified {len(SOA) + (len(TOB) if tob else 0)} scenes.")
