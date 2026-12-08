#!/usr/bin/env python3
"""Check that no interjection makes the companion run the speaker's actions.

Usage: ict-actions-check.py DIR D_FILE JOINED[,JOINED...]

DIR holds decompiled dialogues (NAME.d). D_FILE is the mod's interjection
source (I_C_T / I_C_T2 blocks); each block names a vanilla dialogue, a state
and the global WeiDU sets on the way in. JOINED lists the dialogue files the
companion's lines live in (on EET, EET_end may have merged one into another).

For every block:
- the vanilla state has exactly one transition that sets the block's global;
- no transition of the companion's chain (the states reached from it inside
  JOINED) runs Enemy(, Attack(, EscapeArea, DestroySelf, LeaveParty or sets a
  LOCALS variable. Plain I_C_T copies the vanilla state's actions onto her
  last line, where she would run them; I_C_T2 keeps them with the speaker;
- an I_C_T2 block sits on a state whose original transitions all run the same
  actions. I_C_T2 moves only the first transition's actions onto the way in,
  and the copied replies in her chain lose theirs, so a state whose replies
  set different values (MULAHE 3) must stay plain I_C_T.

A dialogue written as %..._dlg_NAME% is NAME_ when NAME_.d exists (the BG1
copy on EET), otherwise NAME. Exit 0 = pass.
"""
import os
import re
import sys

STATE = re.compile(r"IF\s+(?:WEIGHT\s+#-?\d+\s*)?~(?P<trig>[^~]*)~\s+THEN\s+BEGIN\s+(?P<label>\S+)", re.S)
TRANS = re.compile(
    r"IF\s+~(?P<cond>[^~]*)~\s+THEN\s+"
    r"(?P<reply>REPLY\s+(?:~[^~]*~|#\d+)\s*(?:\[[^\]]*\]\s*)?)?"
    r"(?:DO\s+~(?P<act>[^~]*)~\s*)?"
    r"(?:(?:UNSOLVED_|SOLVED_)?JOURNAL\s+(?:~[^~]*~|#\d+)\s*)?"
    r"(?:(?:GOTO\s+(?P<goto>\S+))|(?:EXTERN\s+~?(?P<ef>[^\s~]+)~?\s+(?P<el>\S+))|(?P<exit>EXIT))",
    re.S,
)
HOOK = re.compile(r"^(I_C_T2?|INTERJECT_COPY_TRANS2?)\s+~([^~]+)~\s+(\d+)\s+(\S+)", re.M)
HOSTILE = ("Enemy(", "Attack(", "EscapeArea", "DestroySelf", "LeaveParty", '"LOCALS"')
# Join files of the sibling NPC mods: their transitions are not original ones.
HELPERS = {"ED#ELARJ", "ED#E2J", "IS#ISOLJ", "IS#I2J", "EM#EVELJ"}


def squash(text):
    return re.sub(r"\s+", "", text)


def load(d):
    states = {}
    for f in os.listdir(d):
        if not f.lower().endswith(".d"):
            continue
        name = f[:-2].upper()
        text = open(os.path.join(d, f), encoding="latin-1").read()
        text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
        starts = [(s.start(), s.group("label")) for s in STATE.finditer(text)]
        for i, (pos, label) in enumerate(starts):
            end = starts[i + 1][0] if i + 1 < len(starts) else len(text)
            body = text[pos:end]
            edges = []
            for m in TRANS.finditer(body, STATE.match(body).end()):
                to = None
                if m.group("goto"):
                    to = (name, m.group("goto"))
                elif m.group("ef"):
                    to = (m.group("ef").upper(), m.group("el"))
                edges.append({"act": squash(m.group("act") or ""), "to": to})
            states[(name, label)] = edges
    return states


def resolve(d, raw):
    m = re.fullmatch(r"%\w+_dlg_(\w+)%", raw)
    if not m:
        return raw.upper()
    base = m.group(1).upper()
    return base + "_" if os.path.exists(os.path.join(d, base + "_.d")) else base


def main():
    d, src, joined = sys.argv[1], sys.argv[2], {j.upper() for j in sys.argv[3].split(",")}
    states = load(d)
    text = re.sub(r"//[^\n]*", "", open(src, encoding="latin-1").read())
    bad = 0

    def err(msg):
        nonlocal bad
        print("ict-actions: " + msg)
        bad = 1

    hooks = HOOK.findall(text)
    if not hooks:
        err(f"no I_C_T blocks found in {src}")
    for kind, raw, label, glob in hooks:
        dlg = resolve(d, raw)
        where = f"{kind} {dlg} {label} ({glob})"
        edges = states.get((dlg, label))
        if edges is None:
            err(f"{where}: state not found ({dlg}.d not decompiled?)")
            continue
        sets = squash(f'SetGlobal("{glob}","GLOBAL",1)')
        mine = [e for e in edges if sets in e["act"]]
        if len(mine) != 1:
            err(f"{where}: {len(mine)} transitions set the global, want 1")
            continue
        seen, todo, hits = set(), [mine[0]["to"]], set()
        while todo:
            node = todo.pop()
            if node is None or node in seen or node[0] not in joined or node not in states:
                continue
            seen.add(node)
            for e in states[node]:
                hits.update((node, h) for h in HOSTILE if h in e["act"])
                todo.append(e["to"])
        for node, h in sorted(hits):
            err(f"{where}: {node[0]} state {node[1]} runs {h} (copied from the speaker?)")
        if not seen:
            err(f"{where}: the interjection does not lead into {'/'.join(sorted(joined))}")
        if kind in ("I_C_T2", "INTERJECT_COPY_TRANS2"):
            orig = {e["act"] for e in edges if not (e["to"] and e["to"][0] in HELPERS) and e is not mine[0]}
            if len(orig) > 1:
                err(f"{where}: I_C_T2 on a state whose transitions run different actions: {sorted(orig)}")
    if not bad:
        print(f"ict-actions: {len(hooks)} interjections clean")
    return bad


if __name__ == "__main__":
    sys.exit(main())
