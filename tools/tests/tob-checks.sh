#!/bin/sh
# Structural checks of the installed BG2:EE Throne of Bhaal component
# (component 2), run by check-install.sh while the mod is installed:
#
#   tools/tests/check-install.sh GAME_DIR tools/tests/tob-files.txt tools/tests/tob-checks.sh
#
# Decompiles the mod's ToB scripts and dialogues and the patched vanilla files
# from GAME_DIR/override into a temporary folder (the game folder is only
# read) and asserts that the pieces the in-game checklist relies on are there.
# Exit 0 = pass; otherwise prints "check: <reason>" lines and exits 1. Later
# tasks add assertions as they add files.
set -u

REPO_DIR=$(cd "$(dirname "$0")/../.." && pwd)
GAME_DIR=${1:-}
[ -f "$GAME_DIR/chitin.key" ] || { echo "Usage: $0 GAME_DIR" >&2; exit 2; }
WEIDU="$REPO_DIR/tools/weidu/weidu"
OVR="$GAME_DIR/override"

# WeiDU reads lang/ relative to the working folder, so decompile in a temporary
# folder that links to the game's key, data and lang (never written to).
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
for x in chitin.key data lang; do ln -s "$GAME_DIR/$x" "$WORK/$x"; done
mkdir "$WORK/out"

FAILED=0
has() { # FILE FIXED-STRING DESCRIPTION
  /usr/bin/grep -qF "$2" "$1" || { echo "check: $3"; FAILED=1; }
}
hasnot() { # FILE FIXED-STRING DESCRIPTION
  ! /usr/bin/grep -qF "$2" "$1" || { echo "check: $3"; FAILED=1; }
}

# --- Registration ----------------------------------------------------------
# PDIALOG.2DA: her row carries the SoA and the ToB columns (POST, JOIN, DREAM,
# 25POST, 25JOIN, 25DREAM, 25OVERRIDE), INTERDIA.2DA the SoA and ToB banters.
for f in PDIALOG.2DA INTERDIA.2DA; do
  [ -f "$OVR/$f" ] || { echo "check: override/$f missing"; exit 1; }
done
[ "$(/usr/bin/grep -c '^IS#I2[[:space:]]' "$OVR/PDIALOG.2DA")" = 1 ] ||
  { echo "check: PDIALOG.2DA does not have exactly one IS#I2 row"; FAILED=1; }
ROW=$(/usr/bin/grep '^IS#I2[[:space:]]' "$OVR/PDIALOG.2DA" | tr -d '\r' | awk '{$1=$1; print}')
[ "$ROW" = "IS#I2 IS#I2P IS#I2J IS#I2D IS#I25P IS#I25J IS#I2D IS#I225" ] ||
  { echo "check: PDIALOG.2DA IS#I2 row is \"$ROW\""; FAILED=1; }
ROW=$(/usr/bin/grep '^IS#I2[[:space:]]' "$OVR/INTERDIA.2DA" | tr -d '\r' | awk '{$1=$1; print}')
[ "$ROW" = "IS#I2 IS#I2B IS#I25B" ] ||
  { echo "check: INTERDIA.2DA IS#I2 row is \"$ROW\""; FAILED=1; }

# --- Summoned creature ------------------------------------------------------
# IS#I2.CRE raised to ToB (lib/tob.tpa): 2500000 XP like the vanilla ToB
# joiners (KELDOR14, JAHEI14), Fighter 13 / Cleric 13, THAC0 8, saves
# 5/7/6/5/8, 77 HP; same script name, ToB override script and post dialogue.
python3 -I "$REPO_DIR/tools/tests/cre.py" "$OVR/IS#I2T.CRE" xp=2500000 class=8 level=13 thac0=8 \
  saves=5/7/6/5/8 hp_max=77 script_name=IS#I2 dialog=IS#I25P override_script=IS#I225 \
  default_script= || { echo "check: IS#I2T.CRE fields wrong"; FAILED=1; }
[ "$(od -An -tu1 -j $((0x235)) -N1 "$OVR/IS#I2T.CRE" | tr -d ' ')" = 13 ] ||
  { echo "check: IS#I2T.CRE Cleric level is not 13"; FAILED=1; }
# Proficiencies (opcode 233, parameter 2 = WEAPPROF.2DA id): a multiclass
# Fighter gains a slot at levels 9 and 12, so the copy has two pips more than
# IS#I2.CRE (Mace 3, War Hammer 1, Sword and Shield Style 2).
python3 -I - "$OVR/IS#I2T.CRE" "$OVR/IS#I2.CRE" <<'PY' || FAILED=1
import struct, sys
def profs(path):
    d = open(path, "rb").read()
    off, n = struct.unpack_from("<II", d, 0x2c4)
    v2 = d[0x33] == 1
    out = {}
    for i in range(n):
        if v2:
            b = off + i * 0x108
            op = struct.unpack_from("<I", d, b + 0x8)[0]
            p1, p2 = struct.unpack_from("<II", d, b + 0x14)
        else:
            b = off + i * 0x30
            op = struct.unpack_from("<H", d, b)[0]
            p1, p2 = struct.unpack_from("<II", d, b + 0x4)
        if op == 233: out[p2] = out.get(p2, 0) + p1
    return out
t, base = profs(sys.argv[1]), profs(sys.argv[2])
want = {101: 4, 97: 2, 112: 2}
bad = []
if t != want: bad.append("IS#I2T.CRE proficiencies %s, expected Mace 4, War Hammer 2, Sword and Shield 2 %s" % (t, want))
if sum(t.values()) - sum(base.values()) != 2: bad.append("IS#I2T.CRE does not have two proficiency pips more than IS#I2.CRE (%s vs %s)" % (t, base))
for b in bad: print("check: " + b)
sys.exit(1 if bad else 0)
PY

# --- Final Mercy +5 ----------------------------------------------------------
# Enchantment 5, melee THAC0 bonus 5 and damage bonus 6 (1d6+6), the once-a-day ability kept,
# usable only by IS#I2 (opcode 319, parameter 2 = 11 for the script name).
python3 -I - "$OVR/IS#MERC5.ITM" <<'PY' || FAILED=1
import struct, sys
d = open(sys.argv[1], "rb").read()
bad = []
if struct.unpack_from("<i", d, 0x60)[0] != 5:
    bad.append("enchantment is not 5")
hoff, = struct.unpack_from("<I", d, 0x64)
hcnt, = struct.unpack_from("<H", d, 0x68)
fxoff, = struct.unpack_from("<I", d, 0x6a)
total, = struct.unpack_from("<H", d, 0x70)
types = []
for h in range(hcnt):
    o = hoff + h * 0x38
    types.append(d[o])
    total += struct.unpack_from("<H", d, o + 0x1e)[0]
    if d[o] == 1:
        if struct.unpack_from("<h", d, o + 0x14)[0] != 5:
            bad.append("melee THAC0 bonus is not 5")
        if struct.unpack_from("<h", d, o + 0x1a)[0] != 6:
            bad.append("melee damage bonus is not 6")
if 1 not in types:
    bad.append("no melee header")
if 3 not in types:
    bad.append("no once-a-day (magical) header")
fx = []
for i in range(total):
    o = fxoff + i * 0x30
    fx.append((struct.unpack_from("<H", d, o)[0], struct.unpack_from("<i", d, o + 8)[0],
               d[o + 0x14:o + 0x1c].split(b"\0", 1)[0].decode("ascii")))
if (319, 11, "IS#I2") not in fx:
    bad.append("no opcode 319 effect naming exactly IS#I2")
for b in bad:
    print("check: IS#MERC5.ITM " + b)
sys.exit(1 if bad else 0)
PY
# Its description states the damage the item deals: 1d6 +6.
has "$REPO_DIR/IS_Isolde/tra/english/tob_isolde.tra" "Damage: 1d6 +6" \
  "IS#MERC5 description (tob_isolde.tra @5001) does not say \"Damage: 1d6 +6\""
hasnot "$REPO_DIR/IS_Isolde/tra/english/tob_isolde.tra" "Damage: 1d6 +5" \
  "IS#MERC5 description (tob_isolde.tra @5001) still says \"Damage: 1d6 +5\""
# Her lifespan agrees with SoA (@2520: "a century past you"), and the mortal
# romance epilogue does not claim she never loses a mortal partner.
hasnot "$REPO_DIR/IS_Isolde/tra/english/tob_talks.tra" "hundred years" \
  "tob_talks.tra gives her a lifespan in hundreds of years (SoA @2520 says a century past you)"
hasnot "$REPO_DIR/IS_Isolde/tra/english/tob_epilogue.tra" "never had to learn what it was to lose them" \
  "tob_epilogue.tra @6503 says she never loses a mortal partner"
# Text continuity (review minors): talk 1 can play before Saradush; the rest
# latch means "a rest since", not "last night"; a re-offer can play at midday;
# the other romance need not be in the party; she keeps a ledger, not a score;
# Elara's own lines say "She", not "Elara"; banter 4 does not repeat SoA
# banter 6; EP5B does not make her relieved that <CHARNAME> escapes death.
TT="$REPO_DIR/IS_Isolde/tra/english"
hasnot "$TT/tob_talks.tra" "Saradush" "tob_talks.tra names Saradush, which talk 1 can precede"
hasnot "$TT/tob_aldren.tra" "of him last night" "@5800 claims Rest's sign was dreamed last night"
hasnot "$TT/tob_aldren.tra" "Father Aldren last night" "@5860/@5861 claim the vision came last night"
hasnot "$TT/tob_talks.tra" "glad to know. Sleep well" "@5544 (a re-offer, any time of day) says good night"
hasnot "$TT/tob_talks.tra" "in this company" "@5650 assumes the other romance is in the party"
hasnot "$TT/tob_talks.tra" "I do not keep score" "@5654 contradicts @5514 (she keeps score)"
hasnot "$TT/tob_banters.tra" "(Elara laughs.)" "Elara's own lines call her Elara"
hasnot "$TT/tob_banters.tra" "hums over a book" "@6165 refers to something never set up"
hasnot "$TT/tob_banters.tra" "We both love the same person" "Elara banter 4 repeats SoA banter 6"
hasnot "$TT/tob_epilogue.tra" "relieved by it" "@6506 makes her relieved that the one she loves escapes death"

# --- Scripts and dialogues ---------------------------------------------------
for f in IS#I25P.DLG IS#I25J.DLG FATESP.DLG IS#I225.BCS AR4500.BCS IS#I2.BCS IS#I2D.BCS IS#ALDT.DLG IS#ALDT.BCS; do
  if [ ! -f "$OVR/$f" ]; then
    # Aldren in ToB: report and go on, so the other checks still run.
    case $f in
      IS#ALDT.*) echo "check: override/$f missing"; FAILED=1; continue ;;
      *) echo "check: override/$f missing"; exit 1 ;;
    esac
  fi
  cp "$OVR/$f" "$WORK/out/"
  (cd "$WORK" && "$WEIDU" --use-lang en_US --out out --no-exit-pause "out/$f" >/dev/null 2>&1 </dev/null)
done
for f in IS#I25P.d FATESP.d IS#I225.baf AR4500.baf IS#I2.baf IS#I2D.baf; do
  [ -s "$WORK/out/$f" ] || { echo "check: could not decompile $f"; exit 1; }
done
for f in IS#ALDT.d IS#ALDT.baf; do
  [ -f "$WORK/out/$f" ] || : > "$WORK/out/$f"
done
# Her other dialogues (components 1 and 2), for the other-romance check below:
# only the one other-romance block may read a vanilla <Name>RomanceActive.
for f in IS#I2J.DLG IS#I2B.DLG IS#I2P.DLG IS#I25B.DLG; do
  [ -f "$OVR/$f" ] || continue
  cp "$OVR/$f" "$WORK/out/"
  (cd "$WORK" && "$WEIDU" --use-lang en_US --out out --no-exit-pause "out/$f" >/dev/null 2>&1 </dev/null)
done

# The ToB interjections IS#I25I1-10 (tob/dlg/interjections.d, tob_interjections.tra
# @8800-@8890): ten vanilla ToB dialogues each gain one I_C_T transition into her
# join file IS#I25J (tob-ict-gate.py checks the hooks, that no hooked state runs
# an action, and the texts).
ICT_DLGS="GROMNIR SARMEL01 YAGA01 SENDAI ABAZIGAL BALTH FINSOL01 FINMEL01 ILLASERA"
for f in $ICT_DLGS; do
  cp "$OVR/$f.DLG" "$WORK/out/" 2>/dev/null || { echo "check: override/$f.DLG missing"; FAILED=1; continue; }
  (cd "$WORK" && "$WEIDU" --use-lang en_US --out out --no-exit-pause "out/$f.DLG" >/dev/null 2>&1 </dev/null)
  [ -s "$WORK/out/$f.d" ] || { echo "check: could not decompile $f.DLG"; FAILED=1; }
done
python3 -I "$REPO_DIR/tools/tests/tob-ict-gate.py" "$WORK/out" "$REPO_DIR/IS_Isolde/tra/english/tob_interjections.tra" IS#I25J || FAILED=1

# Aldren in ToB (IS#ALDT.CRE): his own script, dialogue and script name;
# neutral and undead like IS#ALDR, but with no minimum-HP effect (opcode 208),
# so the optional fight can end.
if [ -f "$OVR/IS#ALDT.CRE" ]; then
  python3 -I "$REPO_DIR/tools/tests/cre.py" "$OVR/IS#ALDT.CRE" script_name=IS#ALDT dialog=IS#ALDT \
    override_script=IS#ALDT ea=128 general=4 small_portrait=IS#ALDRS large_portrait=IS#ALDRL >/dev/null ||
    { echo "check: IS#ALDT.CRE fields wrong"; FAILED=1; }
  python3 -I - "$OVR/IS#ALDT.CRE" <<'PY' || FAILED=1
import struct, sys
d = open(sys.argv[1], "rb").read()
off, cnt = struct.unpack_from("<II", d, 0x2c4)
v2 = d[0x33] == 1
ops = [struct.unpack_from("<I", d, off + i * 0x108 + 8)[0] if v2 else struct.unpack_from("<H", d, off + i * 0x30)[0]
       for i in range(cnt)]
if 208 in ops:
    print("check: IS#ALDT.CRE keeps the minimum-HP effect (opcode 208); the fight could never end")
    sys.exit(1)
PY
else
  echo "check: override/IS#ALDT.CRE missing"; FAILED=1
fi
# An empty dialogue decompiles to a bare BEGIN; check the file exists.
[ -f "$WORK/out/IS#I25J.d" ] || { echo "check: could not decompile IS#I25J.d"; exit 1; }

# Fate Spirit: one reply that asks for her, offered only while she is alive,
# not here, not in the party and never asked for.
python3 -I - "$WORK/out/FATESP.d" <<'PY' || FAILED=1
import re, sys
text = re.sub(r'/\*.*?\*/', '', open(sys.argv[1]).read(), flags=re.S)  # string comments hold ~
replies = re.findall(r'IF ~([^~]*)~ THEN REPLY [^~]*DO ~([^~]*)~', text)
mine = [t for t, a in replies if 'SetGlobal("IS#I2Summoned","GLOBAL",1)' in a]
bad = []
if len(mine) != 1:
    bad.append("FATESP has %d replies that set IS#I2Summoned 1, expected 1" % len(mine))
else:
    for g in ('!Dead("IS#I2")', '!InMyArea("IS#I2")', '!InParty("IS#I2")',
              'Global("IS#I2Summoned","GLOBAL",0)'):
        if g not in mine[0]:
            bad.append("FATESP reply is not guarded by " + g)
for b in bad:
    print("check: " + b)
sys.exit(1 if bad else 0)
PY

# Pocket plane: IS#I2T is created once, at the vanilla summoning point.
has "$WORK/out/AR4500.baf" 'Global("IS#I2Summoned","GLOBAL",1)' "AR4500 does not wait for IS#I2Summoned 1"
has "$WORK/out/AR4500.baf" 'Global("IS#I2SpawnPlane","GLOBAL",0)' "AR4500 has no IS#I2SpawnPlane guard"
has "$WORK/out/AR4500.baf" 'CreateCreature("IS#I2T",[1999.1218]' "AR4500 does not create IS#I2T at [1999.1218]"
has "$WORK/out/AR4500.baf" 'SetGlobal("IS#I2SpawnPlane","GLOBAL",1)' "AR4500 never sets IS#I2SpawnPlane"
# A v0.1.0 save carried into ToB: her ToB joined dialogue and script are set by
# her own switch block and, once, on the first pocket-plane visit.
has "$WORK/out/IS#I2.baf" 'SetDialogue("IS#I25J")' "IS#I2's ToB switch does not set her ToB joined dialogue"
has "$WORK/out/AR4500.baf" 'ActionOverride("IS#I2",SetDialogue("IS#I25J"))' "AR4500 does not give a carried-over Isolde her ToB dialogue"
has "$WORK/out/AR4500.baf" 'ActionOverride("IS#I2",ChangeAIScript("IS#I225",OVERRIDE))' "AR4500 does not give a carried-over Isolde her ToB script"
has "$WORK/out/AR4500.baf" 'ActionOverride("IS#I2",SetGlobal("IS#I2TobFix","GLOBAL",1))' "AR4500's ToB fix is not guarded by IS#I2TobFix"

# SoA script: a carried-over Isolde switches to the ToB script in Chapter 8+.
has "$WORK/out/IS#I2.baf" 'ChangeAIScript("IS#I225",OVERRIDE)' "IS#I2.BCS does not switch to IS#I225"
has "$WORK/out/IS#I2.baf" 'GlobalGT("Chapter","GLOBAL",7)' "IS#I2.BCS switch is not gated on Chapter > 7"

# ToB script safety blocks: in a ToB party IS#I2Summoned becomes 2, and a
# summoned copy still holding Final Mercy +1 after the quest is resolved
# swaps it for Final Mercy +3.
has "$WORK/out/IS#I225.baf" 'SetGlobal("IS#I2Summoned","GLOBAL",2)' "IS#I225 never sets IS#I2Summoned 2"
has "$WORK/out/IS#I225.baf" 'HasItem("IS#MERC2",Myself)' "IS#I225 does not look for IS#MERC2"
has "$WORK/out/IS#I225.baf" 'GiveItemCreate("IS#MERC3",Myself' "IS#I225 does not give IS#MERC3"
for q in 10 12 13; do
  has "$WORK/out/IS#I225.baf" "Global(\"IS#I2Quest\",\"GLOBAL\",$q)" "IS#I225 swap does not cover IS#I2Quest $q"
done
# The +1 -> +3 swap block only (other blocks, such as Aldren's unresolved
# follow-up, read IS#I2Quest 11 on purpose).
awk 'BEGIN{RS="\nEND\n"} /GiveItemCreate\("IS#MERC3"/' "$WORK/out/IS#I225.baf" > "$WORK/out/merc3.baf"
hasnot "$WORK/out/merc3.baf" 'Global("IS#I2Quest","GLOBAL",11)' "IS#I225 treats IS#I2Quest 11 (rite pending) as resolved"

# Post dialogue: exactly one opening state for a known Isolde (IS#I2Met 1) and
# one for a stranger (IS#I2Met 0); both lead to JoinParty(). Dismissal offers
# the pocket plane and touches nothing but IS#I2KickedOut.
python3 -I - "$WORK/out/IS#I25P.d" <<'PY' || FAILED=1
import re, sys
text = re.sub(r'/\*.*?\*/', '', open(sys.argv[1]).read(), flags=re.S)  # string comments hold ~
states = {}
for m in re.finditer(r'IF ~([^~]*)~ THEN BEGIN (\d+)(.*?)\nEND', text, re.S):
    states[int(m.group(2))] = (m.group(1), m.group(3))
def reaches_join(n, seen=None):
    seen = set() if seen is None else seen
    if n in seen or n not in states:
        return False
    seen.add(n)
    body = states[n][1]
    if "JoinParty()" in body:
        return True
    return any(reaches_join(int(g), seen) for g in re.findall(r'GOTO (\d+)', body))
known = [n for n, (t, _) in states.items() if 'Global("IS#I2Met","GLOBAL",1)' in t]
stranger = [n for n, (t, _) in states.items() if 'Global("IS#I2Met","GLOBAL",0)' in t]
bad = []
if len(known) != 1:
    bad.append("IS#I25P has %d known (IS#I2Met 1) states, expected 1" % len(known))
if len(stranger) != 1:
    bad.append("IS#I25P has %d stranger (IS#I2Met 0) states, expected 1" % len(stranger))
for n in known + stranger:
    if not reaches_join(n):
        bad.append("IS#I25P state %d cannot reach JoinParty()" % n)
for g in ('SetGlobal("IS#I2Summoned","GLOBAL",2)', 'SetGlobal("IS#I2Met","GLOBAL",1)',
          'MoveBetweenAreas("AR4500"', 'SetGlobal("IS#I2KickedOut","GLOBAL",1)'):
    if g not in text:
        bad.append("IS#I25P has no " + g)
for g in ('SetGlobal("IS#I2Rom', 'SetGlobal("IS#I2Quest', "IS#Faith", "DPLAYER2"):
    if g in text:
        bad.append("IS#I25P must not contain " + g)
for b in bad:
    print("check: " + b)
sys.exit(1 if bad else 0)
PY

# --- Talk engine, carry-over and every ToB track (IS#I225.BCS, IS#I25J) -------
# Static checks on the decompiled scripts and dialogues, then a simulation: the
# decompiled IS#I225.BCS runs block by block (first true block wins; Continue()
# blocks run and the scan goes on; the talk timer always expired), and so does
# IS#ALDT.BCS while Aldren stands in the pocket plane with the party. Every
# dialogue a script starts is played through the decompiled IS#I25J and
# IS#ALDT, CHAINs included. When nothing fires the simulated party rests, then
# visits the pocket plane (AR4500), then moves to the next chapter.
# The simulation covers the carry-over combinations of the SoA counters
# (IS#I2Friend, IS#I2Rom, IS#I2After left odd or even, the reconciliation and
# freeze states, the romance state and turn), the four branches of Aldren's
# follow-up (IS#I2Quest), her wish, every reply, and an attack on Aldren; it
# fails on any state where a talk stays ready and none can start.
python3 -I - "$WORK/out" <<'PY' || FAILED=1
import re, sys, os, itertools
d = sys.argv[1]
def rd(f):
    p = os.path.join(d, f)
    return open(p, encoding="latin-1").read() if os.path.exists(p) else ""
baf, abaf, i2d = rd("IS#I225.baf"), rd("IS#ALDT.baf"), rd("IS#I2D.baf")
dlg_raw, adlg_raw = rd("IS#I25J.d"), rd("IS#ALDT.d")
strip = lambda s: re.sub(r'/\*.*?\*/', '', s, flags=re.S)
bad = []
def fail(m):
    if m not in bad: bad.append(m)

FR, ALD, RC, END_, START = "IS#I25Friend", "IS#I25Ald", "IS#I25Recon", "IS#I25End", "IS#I2TobStart"
TIMER_NAME = "IS#I25Timer"
TIMER = 'RealSetGlobalTimer("%s","GLOBAL",' % TIMER_NAME
SAFE = ['InParty(Myself)', 'IsValidForPartyDialogue(Myself)', 'IsValidForPartyDialogue(Player1)', 'CombatCounter(0)', '!See([ENEMY])']
# Every ToB track that exists now, and the SoA counters the carry-over checks:
# their "talk ready" values. Task 4 adds the romance tracks here.
READY = {
    RC: [1],
    ALD: [1, 3],
    FR: list(range(1, 14, 2)),
    "IS#I2Friend": list(range(1, 20, 2)),
    "IS#I2Rom": list(range(1, 60, 2)),
    "IS#I2After": [1, 3, 5],
}
# The ToB romance (Task 4): IS#I25Rom odd = an item ready (talks, re-offers of
# SoA invitations, invitations 5 and 6), 22 = done; the "other romance" talk
# (IS#I2RomOther 1 ready, 2 said).
ROM, ROMO, NIGHT, RACT = "IS#I25Rom", "IS#I2RomOther", "IS#I2RomNight", "IS#I2RomActive"
ROM_DONE = 22
READY[ROMO] = [1]
READY[ROM] = list(range(1, ROM_DONE, 2))
INV = ["IS#I2Inv%d" % n for n in range(1, 7)]
VANILLA_ROM = ["AerieRomanceActive", "AnomenRomanceActive", "JaheiraRomanceActive", "ViconiaRomanceActive",
               "NeeraRomanceActive", "DornRomanceActive", "RasaadRomanceActive", "HexxatRomanceActive"]
SOA_ODD = ("IS#I2Friend", "IS#I2Rom", "IS#I2After")
SWAP = ['TakePartyItem("IS#MERC2")', 'TakePartyItem("IS#MERC3")', 'DestroyItem("IS#MERC2")', 'DestroyItem("IS#MERC3")',
        'GiveItemCreate("IS#MERC5","IS#I2",', 'EquipMostDamagingMelee()']

def parse(s):
    return [(n == '!', f, [x.strip().strip('"') for x in a.split(',')] if a.strip() else [])
            for n, f, a in re.findall(r'(!?)(\w+)\(([^()]*)\)', s)]
# ctx: party (in the party), area, rest (PartyRested this pass), me (the
# creature whose script or dialogue it is), neutral (that creature's allegiance).
def ev1(t, V, Lo, ctx):
    neg, f, a = t
    def g(n, scope="GLOBAL"):
        return (Lo if scope.upper() == "LOCALS" else V).get(n, 0)
    if f == 'Global': r = g(a[0], a[1]) == int(a[2])
    elif f == 'GlobalGT': r = g(a[0], a[1]) > int(a[2])
    elif f == 'GlobalLT': r = g(a[0], a[1]) < int(a[2])
    elif f == 'GlobalsLT': r = g(a[0]) < g(a[1])
    elif f == 'InParty': r = ctx.get('party', True) and a[0] not in ctx.get('away', ()) and (a[0] != 'Myself' or ctx.get('me', 'IS#I2') == 'IS#I2')
    elif f == 'IsValidForPartyDialogue': r = a[0] == 'Player1' or ctx.get('party', True)
    elif f == 'AreaCheck': r = ctx.get('area', 'X') == a[0]
    elif f == 'Allegiance': r = (a[1] == 'NEUTRAL') == ctx.get('neutral', True)
    elif f == 'See': r = a[0] == 'Player1'
    elif f in ('RealGlobalTimerExpired', 'True'): r = True
    elif f == 'CombatCounter': r = a == ['0']
    elif f == 'PartyRested': r = ctx.get('rest', False)
    elif f == 'Dead': r = a[0] in ctx.get('dead', ())
    else: r = False                                  # HasItem, ...
    return r != neg
def ev(ts, V, Lo, ctx):
    i = 0
    while i < len(ts):
        if ts[i][1] == 'OR':
            n = int(ts[i][2][0])
            if not any(ev1(t, V, Lo, ctx) for t in ts[i + 1:i + 1 + n]): return False
            i += 1 + n
        else:
            if not ev1(ts[i], V, Lo, ctx): return False
            i += 1
    return True
def run_actions(s, V, L, owner, eff, A):
    for neg, f, a in parse(s):
        if f in ('SetGlobal', 'IncrementGlobal'):
            st = L[owner] if a[1].upper() == 'LOCALS' else V
            st[a[0]] = int(a[2]) if f == 'SetGlobal' else st.get(a[0], 0) + int(a[2])
            if f == 'SetGlobal' and a[1].upper() == 'GLOBAL' and a[2] == '1' and a[0] in ('IS#I2RomFreeze', 'IS#I2Against'):
                V['_set_' + a[0]] = 1
        elif f == 'GiveItemCreate' and a[0] == 'IS#MERC5': eff['merc5'] += 1
        elif f.startswith('CreateCreature') and a[0] == 'IS#ALDT':
            eff['aldt'] += 1; A['exists'] = True; A['gone'] = False
            if A.get('attack'): A['neutral'] = False
            if A.get('attack') == 'kill':                # killed before his script ever runs
                A['gone'] = A['dead'] = True
        elif f == 'DestroySelf' and owner == 'IS#ALDT': A['gone'] = True
        elif f == 'Enemy' and owner == 'IS#ALDT': A['neutral'] = False
pos = lambda name, val, t: re.search(r'(?<![!tT])Global\("%s","GLOBAL",%d\)' % (name, val), t)

def blocks_of(text):
    return [(trig, parse(trig), act) for trig, act in re.findall(r'^IF\n(.*?)^THEN\n(.*?)^END', text, re.S | re.M)]
blocks, ablocks, i2d_blocks = blocks_of(baf), blocks_of(abaf), blocks_of(i2d)
OWNER = {'IS#I25J': 'IS#I2', 'IS#ALDT': 'IS#ALDT'}
S = {}
def read_states(fname, raw):
    text = strip(raw)
    for trig, num, body in re.findall(r'^IF (?:WEIGHT #-?\d+ )?~(.*?)~ THEN BEGIN (\d+)[^\n]*\n(.*?)^END', text, re.S | re.M):
        trs = []
        for tt, rest in re.findall(r'^  IF ~(.*?)~ THEN(.*?)(?=^  IF ~|\Z)', body, re.S | re.M):
            a = re.search(r'DO ~(.*?)~', rest, re.S)
            g = re.search(r'GOTO (\d+)', rest)
            x = re.search(r'EXTERN ~([^~]+)~ (\d+)', rest)
            nxt = (fname, int(g.group(1))) if g else ((x.group(1).upper(), int(x.group(2))) if x else None)
            trs.append({'trig': tt, 't': parse(tt), 'reply': 'REPLY #' in rest, 'act': a.group(1) if a else '',
                        'goto': nxt, 'exit': 'EXIT' in rest})
        S[(fname, int(num))] = {'trig': trig, 't': parse(trig), 'tr': trs, 'n': int(num), 'file': fname,
                                'key': (fname, int(num)), 'body': body}
read_states('IS#I25J', dlg_raw)
read_states('IS#ALDT', adlg_raw)
RAW = {int(n): body for n, body in re.findall(r'THEN BEGIN (\d+)[^\n]*\n(.*?)^END', dlg_raw, re.S | re.M)}
entries = [s for s in S.values() if s['file'] == 'IS#I25J' and s['trig'].strip()]
aentries = [s for s in S.values() if s['file'] == 'IS#ALDT' and s['trig'].strip()]
def reach(starts):
    seen, todo, out = set(), list(starts), []
    while todo:
        k = todo.pop()
        if k in seen or k not in S: continue
        seen.add(k); out.append(S[k])
        todo += [tr['goto'] for tr in S[k]['tr'] if tr['goto'] is not None]
    return out

# --- Friendship talks: 7 talks on IS#I25Friend 1,3,...,13 ---------------------
talk_entries = {}
for i, v in enumerate(READY[FR], 1):
    e = [s for s in entries if pos(FR, v, s['trig'])]
    talk_entries[v] = e
    if not e:
        fail("IS#I25J has no entry state for friendship talk %d (IS#I25Friend %d)" % (i, v)); continue
    for s in e:
        reps = [tr for tr in s['tr'] if tr['reply']]
        if len(reps) < 2 or len(reps) != len(s['tr']):
            fail("friendship talk %d entry state needs player replies only (at least two)" % i)
        for tr in reps:
            if 'IncrementGlobal("%s","GLOBAL",1)' % FR not in tr['act'] or TIMER not in tr['act'] \
                    or 'SetGlobal("IS#I2RomTurn","GLOBAL",0)' not in tr['act']:
                fail("a reply of friendship talk %d does not raise IS#I25Friend, restart IS#I25Timer and set IS#I2RomTurn 0" % i)
# Talk 1: two exclusive openings, the unresolved one with her Aldren line.
UNRES = ['GlobalLT("IS#I2Quest","GLOBAL",10)', 'Global("IS#I2Quest","GLOBAL",11)', 'OR(2)']
RES = ['!GlobalLT("IS#I2Quest","GLOBAL",10)', '!Global("IS#I2Quest","GLOBAL",11)']
t1 = talk_entries.get(1, [])
un = [s for s in t1 if all(x in s['trig'] for x in UNRES) and not any(x in s['trig'] for x in RES)]
rs = [s for s in t1 if all(x in s['trig'] for x in RES)]
if len(t1) != 2 or len(un) != 1 or len(rs) != 1:
    fail("talk 1 needs two openings: one for an unresolved quest (IS#I2Quest < 10 or 11), one for a resolved one")
elif 'Athkatla' not in RAW[un[0]['n']] or 'Athkatla' in RAW[rs[0]['n']]:
    fail("only the unresolved opening of talk 1 has her line that she left Aldren's story unfinished in Athkatla")
# Talk 1: the romance-opening reply, only while IS#I2RomActive 0, with no
# gender, race or other-romance check anywhere on its path. It starts the ToB
# romance: IS#I2RomActive 1, and SoA invitations 1-4 skipped (4).
NOCHECK = re.compile(r'Gender|Race|Class|Kit|RomanceActive|ED#E2Rom|IS#I2RomOther')
for s in t1:
    rom = [tr for tr in s['tr'] if tr['reply'] and RACT in tr['trig']]
    if len(rom) != 1 or not re.fullmatch(r'\s*Global\("IS#I2RomActive","GLOBAL",0\)\s*', rom[0]['trig']):
        fail("each opening of talk 1 needs one romance-opening reply gated on IS#I2RomActive 0 only"); continue
    a = rom[0]['act']
    need = ['SetGlobal("%s","GLOBAL",1)' % RACT] + ['SetGlobal("%s","GLOBAL",4)' % x for x in INV[:4]]
    if not all(x in a for x in need):
        fail("the romance-opening reply of talk 1 must set IS#I2RomActive 1 and SoA invitations 1-4 to 4")
    path = reach([rom[0]['goto']]) if rom[0]['goto'] else []
    if NOCHECK.search(s['trig'] + rom[0]['trig'] + "".join(tr['trig'] for st in path for tr in st['tr'])):
        fail("the romance-opening reply of talk 1 checks gender, race or another romance")
# Talk 3 reacts to IS#Faith 0, 1, 2 and 3; talk 5 to every quest outcome.
for v, conds, what in ((5, ['Global("IS#Faith","GLOBAL",0)', 'Global("IS#Faith","GLOBAL",1)',
                            'Global("IS#Faith","GLOBAL",2)', 'GlobalGT("IS#Faith","GLOBAL",2)'], "IS#Faith"),
                       (9, ['GlobalLT("IS#I2Quest","GLOBAL",3)', 'Global("IS#I2Quest","GLOBAL",10)',
                            'Global("IS#I2Quest","GLOBAL",11)', 'Global("IS#I2Quest","GLOBAL",12)',
                            'GlobalGT("IS#I2Quest","GLOBAL",12)'], "IS#I2Quest")):
    txt = "".join(s['body'] for s in reach([s['key'] for s in talk_entries.get(v, [])]))
    for c in conds:
        if c not in txt:
            fail("friendship talk %d does not branch on %s" % ((v + 1) // 2, c))

# --- Aldren's follow-up: static checks -----------------------------------------
# Each branch is gated on its IS#I2Quest values. Isolde's own talks (IS#I25J)
# cover Rest (10), Mortality (12) and the unresolved vision (< 10 or 11);
# Acceptance (13) is Aldren's scene in the pocket plane (IS#ALDT).
UNRESOLVED = lambda q: q < 10 or q == 11
for q in range(14):
    V = {"IS#I2Quest": q, ALD: 1}
    e = [s for s in entries if ev(s['t'], V, {}, {})]
    if len(e) != (0 if q == 13 else 1):
        fail("IS#I2Quest %d: IS#I25J has %d entry states for IS#I25Ald 1, expected %d" % (q, len(e), 0 if q == 13 else 1))
    elif e:
        ends = set()
        for s in reach([e[0]['key']]):
            for tr in s['tr']:
                ends |= {int(x) for x in re.findall(r'SetGlobal\("%s","GLOBAL",(\d+)\)' % END_, tr['act'])}
        want = {10: {1}, 12: set()}.get(q, {2, 3, 4})
        if ends != want:
            fail("IS#I2Quest %d: the IS#I25Ald 1 talk sets IS#I25End %s, expected %s" % (q, sorted(ends), sorted(want)))
    V[ALD] = 3
    e = [s for s in entries if ev(s['t'], V, {}, {})]
    if len(e) != (1 if q == 12 else 0):
        fail("IS#I2Quest %d: IS#I25J has %d entry states for IS#I25Ald 3" % (q, len(e)))
    elif e:
        ends = {int(x) for s in reach([e[0]['key']]) for tr in s['tr']
                for x in re.findall(r'SetGlobal\("%s","GLOBAL",(\d+)\)' % END_, tr['act'])}
        if ends != {2}:
            fail("Mortality's second talk (IS#I25Ald 3) must set IS#I25End 2, sets %s" % sorted(ends))
ae = [s for s in aentries if ev(s['t'], {ALD: 1, "IS#I2Quest": 13}, {}, {'party': True})]
if len(ae) != 1:
    fail("IS#ALDT has %d entry states for IS#I25Ald 1 with Isolde present, expected 1" % len(ae))
else:
    ends = {int(x) for s in reach([ae[0]['key']]) for tr in s['tr']
            for x in re.findall(r'SetGlobal\("%s","GLOBAL",(\d+)\)' % END_, tr['act'])}
    if ends != {3, 4}:
        fail("the pocket-plane scene (IS#ALDT) must end in IS#I25End 3 or 4, sets %s" % sorted(ends))
if len([s for s in aentries if ev(s['t'], {ALD: 1, "IS#I2Quest": 13}, {}, {'party': False})]) != 1:
    fail("IS#ALDT needs one entry state for IS#I25Ald 1 while Isolde cannot talk")
# The raise blocks that start the follow-up: exactly one true for each quest
# value, only after friendship talk 2 (IS#I25Friend 4 or more); Rest and the
# vision wait for a rest, Acceptance for the pocket plane.
start_ald = [(t, p) for t, p, a in blocks if re.search(r'SetGlobal\("%s","GLOBAL",1\)' % ALD, a)]
for q in range(14):
    base = {"IS#I2Quest": q, ALD: 0, FR: 4, "IS#I2Rested": 1, START: 1, "Chapter": 8}
    on = [t for t, p in start_ald if ev(p, base, {}, {'area': 'AR4500'})]
    if len(on) != 1:
        fail("IS#I2Quest %d: %d blocks start Aldren's follow-up, expected 1" % (q, len(on)))
    if any(ev(p, dict(base, **{FR: 2}), {}, {'area': 'AR4500'}) for t, p in start_ald):
        fail("IS#I2Quest %d: Aldren's follow-up can start before friendship talk 2" % q)
    if (q == 10 or UNRESOLVED(q)) and any(ev(p, dict(base, **{"IS#I2Rested": 0}), {}, {'area': 'AR4500'}) for t, p in start_ald):
        fail("IS#I2Quest %d: Aldren's follow-up does not wait for a rest (IS#I2Rested 1)" % q)
    if q == 13 and any(ev(p, base, {}, {'area': 'X'}) for t, p in start_ald):
        fail("Acceptance's follow-up does not wait for the pocket plane (AR4500)")
# IS#ALDT is created once, only in the pocket plane, only for Acceptance.
mk = [(t, a) for t, p, a in blocks if re.search(r'CreateCreature\w*\("IS#ALDT"', a)]
if len(mk) != 1:
    fail("IS#I225.BCS has %d blocks creating IS#ALDT, expected 1" % len(mk))
else:
    t, a = mk[0]
    for need in ('AreaCheck("AR4500")', 'Global("IS#I25AldT","GLOBAL",0)', 'Global("IS#I2Quest","GLOBAL",13)', 'Global("%s","GLOBAL",1)' % ALD,
                 'CombatCounter(0)', '!See([ENEMY])'):
        if need not in t: fail("the block creating IS#ALDT is not guarded by " + need)
    if 'SetGlobal("IS#I25AldT","GLOBAL",1)' not in a: fail("the block creating IS#ALDT does not set IS#I25AldT 1")
if re.search(r'CreateCreature\w*\("IS#ALDT"', rd("AR4500.baf") + abaf):
    fail("IS#ALDT must be created by IS#I225.BCS only")
# Aldren killed before his own script could end the follow-up: IS#I225 ends
# it for him, or IS#I25Ald would stay 1 and block every track for good.
fb = [(t, a) for t, p, a in blocks if 'Dead("IS#ALDT")' in t and 'SetGlobal("%s","GLOBAL",20)' % ALD in a]
if len(fb) != 1 or not all(x in fb[0][0] for x in ('Global("%s","GLOBAL",1)' % ALD, 'Global("IS#I2Quest","GLOBAL",13)',
                                                   'Global("IS#I25AldT","GLOBAL",1)')) \
        or not all(x in fb[0][1] for x in ('SetGlobal("%s","GLOBAL",3)' % END_, 'SetGlobal("IS#Faith","GLOBAL",1)')):
    fail("IS#I225.BCS has no fallback ending (IS#I25End 3, IS#Faith 1) for an IS#ALDT killed while IS#I25Ald is 1")
# Mortality's letter: "exactly what I asked for" only when she wished for
# Mortality (IS#I2Wish 2); SoA can reach 12 against her wish.
def path_text(start, V, r=0):
    out, k = "", start
    for _ in range(30):
        st = S.get(k)
        if not st: break
        if st['file'] == 'IS#I25J': out += RAW.get(st['n'], "")
        reps = [tr for tr in st['tr'] if tr['reply'] and ev(tr['t'], V, {}, {})]
        tt = reps or [tr for tr in st['tr'] if ev(tr['t'], V, {}, {})]
        if not tt: break
        tr = tt[r % len(tt)] if reps else tt[0]
        if tr['goto'] is None: break
        k = tr['goto']
    return out
for w in (0, 1, 2):
    V = {ALD: 1, "IS#I2Quest": 12, "IS#I2Wish": w}
    e = [s for s in entries if ev(s['t'], V, {}, {})]
    if len(e) == 1:
        said = 'exactly what I asked for' in path_text(e[0]['key'], V)
        if said != (w == 2):
            fail("Mortality's letter with IS#I2Wish %d %s she got exactly what she asked for" % (w, "says" if said else "does not say"))
# Friendship talk 5 follows Aldren's follow-up: the ending (IS#I25End) first,
# the time between the letter and the rite (IS#I25Ald 2/3), and the SoA
# outcome (IS#I2Quest) only while nothing happened in ToB.
def t5_end(V, r):
    st = talk_entries.get(9, [None])[0]
    if not st: return None
    k = st['key']
    for _ in range(30):
        cur = S[k]
        reps = [tr for tr in cur['tr'] if tr['reply'] and ev(tr['t'], V, {}, {})]
        tt = reps or [tr for tr in cur['tr'] if ev(tr['t'], V, {}, {})]
        if len(tt) != 1 and not reps: return "dead end %d" % cur['n']
        tr = tt[r % len(tt)] if reps else tt[0]
        if tr['goto'] is None: return cur['n']
        k = tr['goto']
if talk_entries.get(9):
    T5 = lambda q, e, a, r=0: t5_end({FR: 9, "IS#I2Quest": q, END_: e, ALD: a}, r)
    soa = {q: T5(q, 0, 0) for q in range(14)}
    for q in range(14):
        for e in range(5):
            for a in ((0, 20) if e else (0, 2, 3)):
                for r in range(3):
                    got = T5(q, e, a, r)
                    if isinstance(got, str): fail("talk 5 (quest %d, end %d): %s" % (q, e, got))
    if any(isinstance(x, str) for x in soa.values()): pass
    elif True:
        for e in range(1, 5):
            groups = {}
            for q in range(14):
                groups.setdefault(e == 2 and q == 12, set()).add(T5(q, e, 20))
            for g in groups.values():
                if len(g) != 1: fail("talk 5 with IS#I25End %d still depends on the SoA quest outcome" % e)
            allowed = {1: {soa[10]}, 4: {soa[13]}}.get(e, set())
            for q in range(14):
                if T5(q, e, 20) in set(soa.values()) - allowed:
                    fail("talk 5 with IS#I25End %d (quest %d) uses an SoA-outcome line that contradicts it" % (e, q))
        if T5(12, 2, 20) == T5(3, 2, 20):
            fail("talk 5 says the same after Mortality's death (quest 12) as after the vision's Mortality (he lives)")
        between = {T5(12, 0, 2), T5(12, 0, 3)}
        if len(between) != 1 or between & set(soa.values()) or between & {T5(12, 2, 20)}:
            fail("talk 5 between the letter and the rite (IS#I25Ald 2/3) needs its own line")
# Romance talk 4 follows the same order: Aldren's ToB ending, the time between
# Mortality's letter and rite, then the SoA outcome while IS#I25End is 0. Only
# an outcome still open (quest below 10, or 11) calls his story unfinished.
R4_LINES = {'e0': 'his story unfinished', 'e1': 'He is at rest now', 'e2': 'or will have it',
            'e4': 'still down there in the dark'}
r4 = [s for s in entries if 'Global("%s","GLOBAL",13)' % ROM in s['trig']]
if len(r4) != 1: fail("romance talk 4 (IS#I25Rom 13) has %d entry states" % len(r4))
else:
    for q in range(14):
        for e in range(5):
            for a in ((0, 20) if e else (0, 2, 3)):
                if e == 0 and a in (2, 3): want = 'e2'
                elif e == 0: want = {10: 'e1', 12: 'e2', 13: 'e4'}.get(q, 'e0')
                else: want = {1: 'e1', 2: 'e2', 3: 'e1', 4: 'e4'}[e]
                for r in range(3):
                    V = {ROM: 13, RACT: 1, "IS#I2Quest": q, END_: e, ALD: a}
                    k, got = r4[0]['key'], None
                    for _ in range(30):
                        cur = S[k]
                        reps = [tr for tr in cur['tr'] if tr['reply'] and ev(tr['t'], V, {}, {})]
                        tt = reps or [tr for tr in cur['tr'] if ev(tr['t'], V, {}, {})]
                        if len(tt) != 1 and not reps: got = "%d true transitions in state %d" % (len(tt), cur['n']); break
                        tr = tt[r % len(tt)] if reps else tt[0]
                        if tr['goto'] is None: got = RAW.get(cur['n'], ""); break
                        k = tr['goto']
                    if got is None or R4_LINES[want] not in got:
                        fail("romance talk 4 (quest %d, IS#I25End %d, IS#I25Ald %d) does not end on the %s line%s" % (
                            q, e, a, want, (": " + got) if got and 'true transitions' in got else ""))

# Every end of the follow-up sets IS#I25Ald 20 and swaps the mace for IS#MERC5,
# in dialogue and in script; IS#MERC5 is given nowhere else.
acts = [(tr['act'], "%s state %d" % (s['file'], s['n'])) for s in S.values() for tr in s['tr']] + \
       [(a, "IS#I225.BCS") for t, p, a in blocks] + [(a, "IS#ALDT.BCS") for t, p, a in ablocks]
ends = 0
for a, where in acts:
    done = 'SetGlobal("%s","GLOBAL",20)' % ALD in a
    if done:
        ends += 1
        miss = [x for x in SWAP if x not in a]
        if miss: fail("%s ends Aldren's follow-up without %s" % (where, miss[0]))
        if TIMER not in a and where != "IS#ALDT.BCS": fail("%s ends Aldren's follow-up without restarting IS#I25Timer" % where)
    elif 'IS#MERC5' in a:
        fail("%s gives IS#MERC5 without ending Aldren's follow-up" % where)
    # Against her wish: spare again or Acceptance (IS#I25End 4) always is; a
    # reconciliation follows every "against" choice; Rest's sign never is.
    if 'SetGlobal("%s","GLOBAL",4)' % END_ in a and 'SetGlobal("IS#I2Against","GLOBAL",1)' not in a:
        fail("%s keeps Aldren as he is (IS#I25End 4) without setting IS#I2Against 1" % where)
    if 'SetGlobal("%s","GLOBAL",1)' % END_ in a and 'IS#I2Against' in a:
        fail("%s: Rest's sign (IS#I25End 1) changes IS#I2Against" % where)
    if 'SetGlobal("IS#I2Against","GLOBAL",1)' in a and not ('SetGlobal("%s","GLOBAL",2)' % RC in a and 'SetGlobal("IS#I2Rested","GLOBAL",0)' in a):
        fail("%s sets IS#I2Against 1 without readying the reconciliation (IS#I25Recon 2, IS#I2Rested 0)" % where)
    # Her wish is only ever Rest (1) or Mortality (2): no reply offers
    # Acceptance as what she wants.
    for w in re.findall(r'SetGlobal\("IS#I2Wish","GLOBAL",(\d+)\)', a):
        if int(w) not in (1, 2): fail("%s sets IS#I2Wish %s: she only ever wishes for Rest (1) or Mortality (2)" % (where, w))
if ends < 4:
    fail("only %d places end Aldren's follow-up (IS#I25Ald 20); every branch needs one" % ends)
# The ToB reconciliation: one opening for every quest, outcome and wish, and
# its first line true to how the story got there (see aldren.d); warm answers
# (IS#I25Recon 3, the freeze ends) and cold ones (IS#I25Recon 2, a new rest).
for q in range(14):
    for e_ in range(5):
        for w in range(3):
            m = [s for s in entries if ev(s['t'], {RC: 1, END_: e_, "IS#I2Wish": w, "IS#I2Quest": q}, {}, {})]
            if len(m) != 1:
                fail("IS#I2Quest %d, IS#I25End %d, IS#I2Wish %d: %d reconciliation openings (IS#I25Recon 1), expected 1" % (q, e_, w, len(m)))
                continue
            if e_ == 4:
                want = 'you left him as he is' if (w == 2 and q != 13) else 'or something with his face is'
            elif e_ in (1, 3) and w == 2 and q != 13:
                want = 'gave him the ledger instead'
            elif e_ == 2 and w == 1:
                want = 'one more winter' if q == 12 else 'He has a heartbeat'
            else:
                want = 'We never finished talking about Father Aldren'
            if want not in RAW.get(m[0]['n'], ""):
                fail("reconciliation opening for IS#I2Quest %d, IS#I25End %d, IS#I2Wish %d does not say %r" % (q, e_, w, want))
# IS#I25Ald: every value a script or dialogue tests is one that something
# sets (no dead triggers), and the ready values are exactly the odd ones set.
ald_set, ald_tested = {0}, set()
for t, p, a in blocks + ablocks:
    ald_tested |= {int(x) for x in re.findall(r'Global\("%s","GLOBAL",(\d+)\)' % ALD, t)}
    ald_set |= {int(x) for x in re.findall(r'SetGlobal\("%s","GLOBAL",(\d+)\)' % ALD, a)}
for s in S.values():
    ald_tested |= {int(x) for x in re.findall(r'Global\("%s","GLOBAL",(\d+)\)' % ALD, s['trig'] + "".join(tr['trig'] for tr in s['tr']))}
    for tr in s['tr']:
        ald_set |= {int(x) for x in re.findall(r'SetGlobal\("%s","GLOBAL",(\d+)\)' % ALD, tr['act'])}
if re.search(r'IncrementGlobal\("%s"' % ALD, baf + abaf + dlg_raw + adlg_raw):
    fail("IS#I25Ald is incremented somewhere; the value check below assumes SetGlobal only")
if ald_tested - ald_set:
    fail("IS#I25Ald %s is tested but never set (dead trigger)" % sorted(ald_tested - ald_set))
if sorted(v for v in ald_set if v % 2) != READY[ALD]:
    fail("IS#I25Ald ready values set %s, but the scheduler lists %s" % (sorted(v for v in ald_set if v % 2), READY[ALD]))
# Friendship talks walked through every reply: each state without replies has
# exactly one true transition, and talks 5-7 end with her cold note exactly
# while a choice against her wish waits for the reconciliation (IS#I2Against
# 1, IS#I25Recon 1 or 2), as in SoA. Talks 1-4 never have it.
COLD = {9: 'what was chosen for him', 11: 'still angry with you about Aldren', 13: 'We still owe each other a conversation'}
def walk1(st, V, r):
    out = ""
    for _ in range(30):
        out += RAW.get(st['n'], "") if st['file'] == 'IS#I25J' else ""
        reps = [tr for tr in st['tr'] if tr['reply'] and ev(tr['t'], V, {}, {})]
        tt = reps or [tr for tr in st['tr'] if ev(tr['t'], V, {}, {})]
        if not reps and len(tt) != 1: return out, "state %d has %d true transitions" % (st['n'], len(tt))
        tr = tt[r % len(tt)] if reps else tt[0]
        if tr['goto'] is None: return out, None
        st = S[tr['goto']]
    return out, "loops"
for v in READY[FR]:
    extra = [{}]
    if v == 9: extra = [{"IS#I2Quest": q, END_: e, ALD: a} for q in (0, 5, 10, 11, 12, 13) for e in range(5) for a in (0, 2, 20)]
    if v == 5: extra = [{"IS#Faith": f} for f in range(4)]
    if v == 1: extra = [{"IS#I2Quest": q} for q in (0, 10, 11)]
    for x in extra:
        for ag in (0, 1):
            for rc in range(4):
                V = dict(x, **{FR: v, "IS#I2Against": ag, RC: rc})
                es = [s for s in talk_entries.get(v, []) if ev(s['t'], V, {}, {})]
                if len(es) != 1:
                    fail("friendship talk %d (%s): %d opening states" % ((v + 1) // 2, V, len(es))); continue
                for r in range(4):
                    txt, err = walk1(es[0], V, r)
                    if err: fail("friendship talk %d (%s): %s" % ((v + 1) // 2, V, err)); continue
                    cold = v in COLD and ag == 1 and rc in (1, 2)
                    said = any(c in txt for c in COLD.values())
                    if said != cold:
                        fail("friendship talk %d with IS#I2Against %d, IS#I25Recon %d %s the cold note" % ((v + 1) // 2, ag, rc, "has" if said else "lacks"))
                    elif cold and COLD[v] not in txt:
                        fail("friendship talk %d ends with another talk's cold note" % ((v + 1) // 2))
# The vision: her wish is only ever Rest (1) or Mortality (2), fixed from
# IS#WishRest and IS#WishLife when still 0 (ties to Rest), and she says that
# wish; the choice matching it is not against her wish, the other two (and
# Acceptance always) are. She never asks for Acceptance.
WISH_TEXT = {1: 'I knew it the moment I saw his face: rest', 2: 'I want him alive'}
for q in (0, 5, 11):
    for w0 in (0, 1, 2):
        for wr, wl in ((0, 0), (1, 2), (3, 1)):
            for r in range(3):
                V = {ALD: 1, "IS#I2Quest": q, "IS#I2Wish": w0, "IS#WishRest": wr, "IS#WishLife": wl}
                es = [s for s in entries if ev(s['t'], V, {}, {})]
                if len(es) != 1: fail("the vision (quest %d) has %d opening states" % (q, len(es))); continue
                st, txt, L_ = es[0], "", {'IS#I2': {}, 'IS#ALDT': {}}
                eff_, A_ = {'merc5': 0, 'aldt': 0}, {'exists': False}
                for _ in range(30):
                    txt += RAW.get(st['n'], "")
                    reps = [tr for tr in st['tr'] if tr['reply'] and ev(tr['t'], V, {}, {})]
                    tt = reps or [tr for tr in st['tr'] if ev(tr['t'], V, {}, {})]
                    if not reps and len(tt) != 1: fail("vision state %d has %d true transitions" % (st['n'], len(tt))); break
                    tr = tt[r % len(tt)] if reps else tt[0]
                    run_actions(tr['act'], V, L_, 'IS#I2', eff_, A_)
                    if tr['goto'] is None: break
                    st = S[tr['goto']]
                w = V.get("IS#I2Wish", 0)
                ww = w0 if w0 in (1, 2) else (1 if wr >= wl else 2)
                name = "the vision (quest %d, wish %d, rest %d, life %d, reply %d)" % (q, w0, wr, wl, r)
                if w != ww: fail("%s: IS#I2Wish %d, expected %d" % (name, w, ww)); continue
                if WISH_TEXT[w] not in txt or WISH_TEXT[3 - w] in txt: fail("%s: she does not say her wish (%d)" % (name, w))
                e = V.get(END_, 0)
                against = e == 4 or (e == 3 and w == 2) or (e == 2 and w == 1)
                if bool(V.get('_set_IS#I2Against')) != against:
                    fail("%s: IS#I25End %d %s IS#I2Against" % (name, e, "does not set" if against else "sets"))
rec = [s for s in entries if pos(RC, 1, s['trig'])]
for s in rec:
    reps = [tr for tr in s['tr'] if tr['reply']]
    warm = [tr for tr in reps if 'SetGlobal("%s","GLOBAL",3)' % RC in tr['act'] and 'SetGlobal("IS#I2RomFreeze","GLOBAL",0)' in tr['act']]
    cold = [tr for tr in reps if 'SetGlobal("%s","GLOBAL",2)' % RC in tr['act'] and 'SetGlobal("IS#I2Rested","GLOBAL",0)' in tr['act']]
    if not warm or not cold or len(warm) + len(cold) != len(s['tr']) or any(TIMER not in tr['act'] for tr in reps):
        fail("reconciliation state %d needs warm and cold replies only, each restarting IS#I25Timer" % s['n'])
# The rest latch: in ToB any rest counts, recorded by IS#I225.BCS and by the
# dream script IS#I2D, whether or not an outcome went against her wish.
if not any('PartyRested()' in t and 'Global("%s","GLOBAL",1)' % START in t and 'IS#I2Against' not in t
           and 'SetGlobal("IS#I2Rested","GLOBAL",1)' in a for t, p, a in blocks):
    fail("IS#I225.BCS does not record every rest in ToB (PartyRested, IS#I2TobStart 1 -> IS#I2Rested 1)")
if not any('Global("%s","GLOBAL",1)' % START in t and 'SetGlobal("IS#I2Rested","GLOBAL",1)' in a for t, p, a in i2d_blocks):
    fail("the dream script IS#I2D does not record a rest in ToB (IS#I2TobStart 1 -> IS#I2Rested 1)")

# --- ToB romance: static checks -------------------------------------------------
def sets(a, name):
    return {int(x) for x in re.findall(r'SetGlobal\("%s","GLOBAL",(-?\d+)\)' % re.escape(name), a)}
posv = lambda name, t: {int(x) for x in re.findall(r'(?<![!tT])Global\("%s","GLOBAL",(\d+)\)' % re.escape(name), t)}
rom_entries = [s for s in entries if posv(ROM, s['trig'])]
ROM_NEXT = ['IncrementGlobal("%s","GLOBAL",1)' % ROM, TIMER, 'SetGlobal("IS#I2RomTurn","GLOBAL",1)']
# Every ready value has exactly one entry state for any state of the
# invitations (the re-offer value picks the first SoA invitation at 2).
for v in READY[ROM]:
    if not any(v in posv(ROM, s['trig']) for s in rom_entries):
        fail("IS#I25J has no romance entry state for IS#I25Rom %d" % v)
# Invitations: each offer has accept and decline replies. ToB invitations 5
# and 6: first offer (0: accept 1, decline 2), second offer (2: accept 1,
# decline 3). SoA invitations 1-4: one re-offer (2: accept 1, decline 3).
for n in range(1, 7):
    inv, offers = INV[n - 1], {}
    for s in rom_entries:
        for x in posv(inv, s['trig']):
            reps = [tr for tr in s['tr'] if tr['reply']]
            got = set().union(*[sets(tr['act'], inv) for tr in reps]) if reps else set()
            offers.setdefault(x, []).append((s, got, reps))
    want = {0: {1, 2}, 2: {1, 3}} if n >= 5 else {2: {1, 3}}
    for x, w in want.items():
        if x not in offers:
            fail("invitation %d has no %s (IS#I2Inv%d %d entry state)" % (n, "first offer" if x == 0 else ("second offer" if n >= 5 else "re-offer"), n, x))
        for s, got, reps in offers.get(x, []):
            if got != w or any(len(sets(tr['act'], inv)) != 1 for tr in reps) or len(reps) != len(s['tr']):
                fail("invitation %d (IS#I2Inv%d %d, state %d) needs accept and decline replies only, setting %s" % (n, n, x, s['n'], sorted(w)))
            for tr in reps:
                if TIMER not in tr['act'] or 'SetGlobal("IS#I2RomTurn","GLOBAL",1)' not in tr['act'] or \
                        not ('IncrementGlobal("%s","GLOBAL",1)' % ROM in tr['act'] or sets(tr['act'], ROM)):
                    fail("a reply of invitation %d does not move IS#I25Rom on, restart IS#I25Timer and give the turn away" % n)
    if set(offers) - set(want):
        fail("invitation %d is offered at IS#I2Inv%d %s" % (n, n, sorted(set(offers) - set(want))))
# Every romance talk's replies move IS#I25Rom on, restart the timer and give
# the next turn to friendship.
for s in rom_entries:
    for tr in s['tr']:
        if not tr['reply'] or any(posv(x, s['trig']) for x in INV): continue
        if not all(x in tr['act'] for x in ROM_NEXT):
            fail("a reply of romance state %d does not raise IS#I25Rom, restart IS#I25Timer and set IS#I2RomTurn 1" % s['n'])
# The night invitation (6): its states need the night latch; only blocks that
# run on a rest, never in AR6200 (the final battle), set the latch and start it.
inv6_vals = set().union(*[posv(ROM, s['trig']) for s in rom_entries if posv(INV[5], s['trig'])] or [set()])
for s in rom_entries:
    if posv(INV[5], s['trig']) and 'Global("%s","GLOBAL",1)' % NIGHT not in s['trig']:
        fail("invitation 6 state %d does not need the night latch (IS#I2RomNight 1)" % s['n'])
nights = [(i, t, a) for i, (t, p, a) in enumerate(blocks) if 'SetGlobal("%s","GLOBAL",1)' % NIGHT in a]
if not nights:
    fail("IS#I225.BCS has no night block for invitation 6 (PartyRested, IS#I2RomNight 1)")
for i, t, a in nights:
    if not all(x in t for x in ['PartyRested()', '!AreaCheck("AR6200")'] + SAFE) or posv(ROM, t) != inv6_vals \
            or not re.search(r'StartDialog(ue)?NoSet\(Player1\)', a):
        fail("the night block must need a rest, not AR6200, the party-dialogue conditions and IS#I25Rom %s" % sorted(inv6_vals))
rest_rec = [i for i, (t, p, a) in enumerate(blocks) if 'PartyRested()' in t and 'SetGlobal("IS#I2Rested","GLOBAL",1)' in a]
if nights and rest_rec and nights[0][0] > rest_rec[0]:
    fail("the night block must sit above the rest record (PartyRested is an event)")
for t, p, a in blocks:
    if re.search(r'StartDialog(ue)?NoSet', a) and NIGHT not in a and posv(ROM, t) & inv6_vals:
        fail("a start block other than the night block starts invitation 6")
# Freeze while a romance item is ready: it goes back to waiting (odd - 1).
for v in range(ROM_DONE + 1):
    for fz in (0, 1):
        on = [a for t, p, a in blocks if 'IncrementGlobal("%s","GLOBAL",-1)' % ROM in a
              and ev(p, {"IS#I2RomFreeze": fz, ROM: v, RACT: 1, START: 1}, {}, {})]
        if bool(on) != (fz == 1 and v % 2 == 1):
            fail("freeze safety: IS#I25Rom %d with IS#I2RomFreeze %d %s back" % (v, fz, "is not set" if not on else "is wrongly set"))
# The ending: IS#I2RomActive 2 in exactly one place, a block that requires no
# invitation accepted and every one declined twice or skipped (3 or 4).
endings = [(t, p, a, w) for t, p, a, w in [(t, p, a, "IS#I225.BCS") for t, p, a in blocks] +
           [(s['trig'], s['t'], tr['act'], "IS#I25J") for s in S.values() for tr in s['tr']]
           if 'SetGlobal("%s","GLOBAL",2)' % RACT in a]
if len(endings) != 1 or endings[0][3] != "IS#I225.BCS":
    fail("IS#I2RomActive 2 must be set in exactly one IS#I225.BCS block (found %d)" % len(endings))
else:
    t, p, a, w = endings[0]
    for x in INV:
        if '!Global("%s","GLOBAL",1)' % x not in t:
            fail("the ending block does not require %s not 1" % x)
    for combo in itertools.product(range(5), repeat=6):
        V = dict(zip(INV, combo)); V[RACT] = 1
        if ev(p, V, {}, {}) != all(c in (3, 4) for c in combo):
            fail("the ending block is %s for invitations %s" % ("true" if ev(p, V, {}, {}) else "false", combo)); break
    if sets(a, ROM) != {ROM_DONE}:
        fail("the ending block must set IS#I25Rom %d (done)" % ROM_DONE)
# Other romances: only the one other-romance block in each of her scripts reads
# a vanilla <Name>RomanceActive, and no dialogue does.
for f in sorted(os.listdir(d)):
    if not f.upper().startswith("IS#I2"): continue
    if f.endswith(".baf"):
        rb = [(t, a) for t, p, a in blocks_of(rd(f)) if 'RomanceActive' in t + a]
        if len(rb) > 1 or any('SetGlobal("%s","GLOBAL",1)' % ROMO not in a or 'Global("%s","GLOBAL",0)' % ROMO not in t for t, a in rb):
            fail("%s reads <Name>RomanceActive outside the one other-romance block" % f)
    elif f.endswith(".d") and 'RomanceActive' in strip(rd(f)):
        fail("%s reads <Name>RomanceActive" % f)
ob = [p for t, p, a in blocks if 'RomanceActive' in t]
if len(ob) != 1:
    fail("IS#I225.BCS needs one other-romance block (found %d)" % len(ob))
else:
    base = {RACT: 1, ROMO: 0, "IS#I2RomFreeze": 0, START: 1}
    for n in VANILLA_ROM + ["ED#E2RomActive"]:
        if not ev(ob[0], dict(base, **{n: 1 if n.startswith("ED#") else 2}), {}, {}):
            fail("the other-romance block does not cover %s" % n)
    if ev(ob[0], base, {}, {}) or ev(ob[0], dict(base, **{ROMO: 2, "AerieRomanceActive": 2}), {}, {}):
        fail("the other-romance block fires with no other romance, or a second time")
ostates = [s for s in entries if 1 in posv(ROMO, s['trig'])]
if len(ostates) != 1 or any(sets(tr['act'], ROMO) != {2} or TIMER not in tr['act'] for tr in ostates[0]['tr'] if tr['reply']):
    fail("IS#I25J needs one other-romance talk whose replies set IS#I2RomOther 2 and restart IS#I25Timer")
# Carry-over: SoA invitations at 0 skipped (4), a dormant romance (4) active
# again from the re-offers (IS#I25Rom 4), a pending SoA "other romance" talk
# offered again in ToB (IS#I2RomOther 1 -> 0).
for x in INV[:4]:
    if not any(posv(x, t) == {0} and sets(a, x) == {4} for t, p, a in blocks if 'Global("%s","GLOBAL",0)' % START in t):
        fail("no carry-over block skips %s at 0 (-> 4)" % x)
if not any(posv(RACT, t) == {4} and sets(a, RACT) == {1} and sets(a, ROM) == {4}
           for t, p, a in blocks if 'Global("%s","GLOBAL",0)' % START in t):
    fail("no carry-over block wakes a dormant romance (IS#I2RomActive 4 -> 1, IS#I25Rom 4)")

# --- Scheduler ----------------------------------------------------------------
carry = [(t, a) for t, p, a in blocks if 'Global("%s","GLOBAL",0)' % START in t]
if not carry or not any('SetGlobal("%s","GLOBAL",1)' % START in a for t, a in carry):
    fail("no carry-over block guarded by IS#I2TobStart 0 that sets it to 1")
for t, p, a in blocks:
    if 'SetGlobal("%s","GLOBAL",1)' % START in a and 'Global("%s","GLOBAL",0)' % START not in t:
        fail("IS#I2TobStart is set outside a block guarded by IS#I2TobStart 0")
    touches = [x for x in SOA_ODD + (RC,) if re.search(r'(Set|Increment)Global\("%s"' % x, a)]
    # Outside the carry-over, IS#I25Recon only goes from waiting (2) to ready (1).
    if touches == [RC] and 'Global("%s","GLOBAL",2)' % RC in t and \
            re.findall(r'(?:Set|Increment)Global\("%s","GLOBAL",-?\d+\)' % RC, a) == ['SetGlobal("%s","GLOBAL",1)' % RC]:
        touches = []
    if touches and 'Global("%s","GLOBAL",0)' % START not in t:
        fail("a block changing %s is not part of the carry-over (IS#I2TobStart 0)" % "/".join(touches))
    # IS#I2RomOther changes only in the other-romance block (0 -> 1) and in
    # the carry-over (an SoA talk left ready, 1 -> 0, is offered again).
    if re.search(r'(Set|Increment)Global\("IS#I2RomOther"', a):
        ok = (sets(a, ROMO) == {1} and posv(ROMO, t) == {0} and 'RomanceActive' in t) or \
             ('Global("%s","GLOBAL",0)' % START in t and posv(ROMO, t) == {1} and sets(a, ROMO) == {0})
        if not ok or 'IncrementGlobal("%s"' % ROMO in a:
            fail("IS#I225.BCS changes IS#I2RomOther outside the other-romance block and the carry-over")
last_carry = max((i for i, (t, p, a) in enumerate(blocks) if 'Global("%s","GLOBAL",0)' % START in t), default=-1)
if last_carry >= 0 and 'SetGlobal("%s","GLOBAL",1)' % START not in blocks[last_carry][2]:
    fail("the carry-over block setting IS#I2TobStart 1 must come after the other carry-over blocks")
# Raise blocks: outside the carry-over, a block that makes a track ready. Each
# requires every other track to have no talk ready. Their order in the script
# is the priority: reconciliation, Aldren, friendship.
raisers, order = 0, []
for i, (t, p, a) in enumerate(blocks):
    if 'Global("%s","GLOBAL",0)' % START in t: continue
    raised = set()
    for k, vals in READY.items():
        if re.search(r'IncrementGlobal\("%s","GLOBAL",1\)' % k, a): raised.add(k)
        for v in re.findall(r'SetGlobal\("%s","GLOBAL",(\d+)\)' % k, a):
            if int(v) in vals: raised.add(k)
    if not raised: continue
    raisers += 1
    order += [(i, k) for k in raised]
    name = "/".join(sorted(raised))
    # Acceptance's follow-up starts on any pocket-plane visit (AR4500), so a
    # timer still running there cannot make it miss every visit.
    acc = raised == {"IS#I25Ald"} and 'Global("IS#I2Quest","GLOBAL",13)' in t and 'AreaCheck("AR4500")' in t
    if not acc and 'RealGlobalTimerExpired("%s","GLOBAL")' % TIMER_NAME not in t:
        fail("a block raising %s does not wait for IS#I25Timer" % name)
    if 'InParty(Myself)' not in t:
        fail("a block raising %s does not require InParty(Myself)" % name)
    for k, vals in READY.items():
        if k in raised: continue
        missing = [v for v in vals if '!Global("%s","GLOBAL",%d)' % (k, v) not in t]
        if missing:
            fail("a block raising %s does not require %s not ready (missing %s)" % (name, k, missing[:4]))
if raisers < 3:
    fail("IS#I225.BCS has fewer than three raise blocks (friendship talks 1-3, 4-5, 6-7)")
rank = {RC: 0, ALD: 1, ROMO: 2, ROM: 3, FR: 4}
seq_r = [rank[k] for i, k in sorted(order) if k in rank]
if seq_r != sorted(seq_r) or set(seq_r) != {0, 1, 2, 3, 4}:
    fail("raise blocks are not in priority order: reconciliation, Aldren, other romance, romance, friendship")
fr = [t for t, p, a in blocks if re.search(r'IncrementGlobal\("%s","GLOBAL",1\)' % FR, a)]
waits = lambda t: {int(v) for v in re.findall(r'(?<!!)Global\("%s","GLOBAL",(\d+)\)' % FR, t)}
for vals, gate, what in (({0, 2, 4}, None, "talks 1-3 without a chapter gate"),
                         ({6, 8}, 'GlobalGT("Chapter","GLOBAL",8)', "talks 4-5 gated on Chapter >= 9"),
                         ({10, 12}, 'GlobalGT("Chapter","GLOBAL",9)', "talks 6-7 gated on Chapter >= 10")):
    m = [t for t in fr if waits(t) == vals]
    if len(m) != 1 or (gate is None and 'Chapter' in m[0]) or (gate and gate not in m[0]):
        fail("no single friendship raise block for %s" % what)
starts = [t for t, p, a in blocks if re.search(r'StartDialog(ue)?NoSet\(Player1\)', a)]
for k, what, vals in ((FR, "friendship talk", READY[FR]), (RC, "reconciliation", READY[RC]),
                      (ALD, "step of Aldren's follow-up", READY[ALD]), (ROMO, "other-romance talk", READY[ROMO]),
                      (ROM, "romance item", [v for v in READY[ROM] if v not in inv6_vals])):
    if not any(all(n in t for n in SAFE) and all(pos(k, v, t) for v in vals) for t in starts if k in t):
        fail("no block starts a ready %s (%s ready) under the party-dialogue conditions" % (what, k))
# The romance's raise blocks wait for its turn, an active romance and no freeze.
for t, p, a in blocks:
    if re.search(r'IncrementGlobal\("%s","GLOBAL",1\)' % ROM, a):
        for x in ('Global("IS#I2RomTurn","GLOBAL",0)', 'Global("%s","GLOBAL",1)' % RACT, 'Global("IS#I2RomFreeze","GLOBAL",0)'):
            if x not in t: fail("a romance raise block does not require " + x)
if not re.search(r'Global\("IS#I25TimerOn","GLOBAL",0\).*?THEN.*?RealSetGlobalTimer\("IS#I25Timer","GLOBAL",[^)]+\)', baf, re.S):
    fail("IS#I225.BCS never starts the first IS#I25Timer")
if not any('PartyRested()' in t and 'SetGlobal("IS#I2Rested","GLOBAL",1)' in a for t, p, a in blocks):
    fail("IS#I225.BCS never records a rest (PartyRested -> IS#I2Rested 1)")
if not any('Global("IS#I2RomTurn","GLOBAL",1)' in t and 'SetGlobal("IS#I2RomTurn","GLOBAL",0)' in a
           and 'Global("%s","GLOBAL",14)' % FR in t for t, p, a in blocks):
    fail("IS#I225.BCS never gives the turn back to the romance once the friendship talks are done")

# --- Simulation ---------------------------------------------------------------
def track_of(s, V):
    for k, name in ((FR, 'friend'), (ALD, 'ald'), (RC, 'recon'), (ROMO, 'romother'), (ROM, 'rom')):
        if pos(k, V.get(k, 0), s['trig']): return name, V.get(k, 0)
    return 'other', 0
def play(fname, V, L, ctx, pick, eff, A, log, visits):
    c = lambda f: dict(ctx, me=OWNER[f], neutral=A['neutral'] if f == 'IS#ALDT' else True)
    es = [s for s in S.values() if s['file'] == fname and s['trig'].strip() and ev(s['t'], V, L[OWNER[fname]], c(fname))]
    # The rivalry talk (IS#RivTalk 1, appended after every other talk) waits for
    # a talk that is ready at the same time: the engine takes the first state.
    if len(es) == 2 and sum(1 for s in es if pos("IS#RivTalk", 1, s['trig'])) == 1:
        es = [s for s in es if not pos("IS#RivTalk", 1, s['trig'])]
    if len(es) != 1:
        return "a talk was started with %d matching %s states (IS#I25Friend %d, IS#I25Ald %d, IS#I25Recon %d)" % (
            len(es), fname, V.get(FR, 0), V.get(ALD, 0), V.get(RC, 0))
    st = es[0]
    tr_, val = track_of(st, V)
    log.append((tr_, val, V["Chapter"], st['key'], V.get(FR, 0), V.get('_rested_tob', 0)))
    for depth in range(60):
        cc = c(st['file'])
        reps = [tr for tr in st['tr'] if tr['reply'] and ev(tr['t'], V, L[OWNER[st['file']]], cc)]
        if reps:
            k = visits.get(st['key'], 0); visits[st['key']] = k + 1
            tr = reps[(pick + k) % len(reps)]
        else:
            tt = [tr for tr in st['tr'] if ev(tr['t'], V, L[OWNER[st['file']]], cc)]
            if len(tt) != 1: return "%s state %d has %d true transitions" % (st['file'], st['n'], len(tt))
            tr = tt[0]
        run_actions(tr['act'], V, L, OWNER[st['file']], eff, A)
        if tr['goto'] is None: return None
        if tr['goto'][0] == 'ED#E25J':
            # Elara's side is not simulated. Her one line after the opening
            # leads to the ask state of the current IS#RivDefer (three, in
            # file order); her farewells end the talk.
            asks = sorted(k for k, s in S.items() if s['file'] == fname and any('IS#RivChoice' in x['act'] for x in s['tr']))
            if pos("IS#RivTalk", 1, st['trig']) and len(asks) == 3:
                st = S[asks[min(V.get("IS#RivDefer", 0), 2)]]
                continue
            return None
        if tr['goto'] not in S: return "%s state %d leads to a missing state %s" % (st['file'], st['n'], tr['goto'])
        st = S[tr['goto']]
    return "a talk loops"
def first(bl, V, Lo, ctx, L, owner, eff, A):
    for t, p, a in bl:
        if ev(p, V, Lo, ctx):
            if 'Continue()' in a:
                run_actions(a, V, L, owner, eff, A); continue
            return a
    return None
def run(V, pick, away=None, attack=None, limit=600):
    log, visits = [], {}
    L = {'IS#I2': {}, 'IS#ALDT': {}}
    eff = {'merc5': 0, 'aldt': 0}
    A = {'exists': False, 'gone': False, 'neutral': True, 'attack': attack}
    area, stage, rest_next = 'X', 0, False
    for n in range(limit):
        if V.get(RACT) == 2 and any(V.get(x, 0) == 1 for x in INV):
            return log, "the romance ended while an invitation is accepted (%s)" % [V.get(x, 0) for x in INV], eff
        party = not (away and away[0] <= n < away[1])
        rest, rest_next = rest_next and party, False
        if rest and V.get(START) == 1: V['_rested_tob'] = 1
        ctx = {'party': party, 'area': area if party else 'X', 'rest': rest, 'me': 'IS#I2',
               'dead': ('IS#ALDT',) if A.get('dead') else ()}
        fired = first(blocks, V, L['IS#I2'], ctx, L, 'IS#I2', eff, A)
        busy = fired is not None
        if fired is not None:
            if not party and re.search(r'StartDialog(ue)?NoSet', fired):
                return log, "a talk started while she was out of the party", eff
            before = (dict(V), eff['aldt'])
            run_actions(fired, V, L, 'IS#I2', eff, A)
            if re.search(r'StartDialog(ue)?NoSet\(Player1\)', fired):
                err = play('IS#I25J', V, L, ctx, pick, eff, A, log, visits)
                if err: return log, err, eff
            elif (dict(V), eff['aldt']) == before:
                return log, "a block fired without changing anything (IS#I25Friend %d, IS#I25Ald %d)" % (V.get(FR, 0), V.get(ALD, 0)), eff
        if eff['aldt'] > 1: return log, "IS#ALDT was created %d times" % eff['aldt'], eff
        # Aldren's script runs while he stands in the pocket plane with the party.
        if A['exists'] and not A['gone'] and party and area == 'AR4500':
            actx = dict(ctx, me='IS#ALDT', neutral=A['neutral'])
            fa = first(ablocks, V, L['IS#ALDT'], actx, L, 'IS#ALDT', eff, A)
            if fa is not None:
                busy = True
                run_actions(fa, V, L, 'IS#ALDT', eff, A)
                if re.search(r'StartDialog(ue)?NoSet\(Player1\)', fa):
                    err = play('IS#ALDT', V, L, actx, pick, eff, A, log, visits)
                    if err: return log, err, eff
            elif not A['neutral']:
                A['gone'] = True; busy = True              # the fight: the party kills him
        if busy: stage = 0; continue
        if not party: continue
        if stage == 0: rest_next, stage = True, 1
        elif stage == 1: area, stage = 'AR4500', 2
        else:
            area = 'X'
            if V["Chapter"] < 10: V["Chapter"] += 1; stage = 0
            else: return log, None, eff
    return log, "the script never settled", eff

COV = {}
def cov(k): COV[k] = COV.get(k, 0) + 1
def check_end(name, init, V, eff, log):
    q, wish0 = init["IS#I2Quest"], init.get("IS#I2Wish", 0)
    unres = UNRESOLVED(q)
    branch = {10: "rest", 12: "mortality", 13: "acceptance"}.get(q, "unresolved")
    cov("%s->End%d" % (branch, V.get(END_, 0)))
    for t in log:
        if t[0] == 'recon': cov("reconciliation talks")
    if V.get('_set_IS#I2Against'): cov("against her wish")
    if V.get('_set_IS#I2RomFreeze'): cov("romance frozen")
    if eff['aldt'] and V.get(END_) == 3 and not any(t[3][0] == 'IS#ALDT' for t in log): cov("acceptance attacked or killed")
    if V.get(ALD, 0) != 20: fail("%s: Aldren's follow-up ends at IS#I25Ald %d, not 20" % (name, V.get(ALD, 0))); return
    if eff['merc5'] != 1: fail("%s: IS#MERC5 given %d times, expected once" % (name, eff['merc5']))
    if eff['aldt'] != (1 if q == 13 else 0): fail("%s: IS#ALDT created %d times" % (name, eff['aldt']))
    e = V.get(END_, 0)
    want = {10: {1}, 12: {2}, 13: {3, 4}}.get(q, {2, 3, 4})
    if e not in want: fail("%s: IS#I25End %d, expected one of %s" % (name, e, sorted(want)))
    w = V.get("IS#I2Wish", 0)
    if unres:
        ww = wish0 if wish0 in (1, 2) else (1 if init.get("IS#WishRest", 0) >= init.get("IS#WishLife", 0) else 2)
        if w != ww: fail("%s: IS#I2Wish is %d before the vision's choice, expected %d" % (name, w, ww))
    against = e == 4 or (unres and ((e == 3 and w == 2) or (e == 2 and w == 1)))
    if V.get('_set_IS#I2Against', 0) != int(against):
        fail("%s: IS#I2Against %s on a choice %s her wish (IS#I25End %d, IS#I2Wish %d)" % (
            name, "set" if not against else "not set", "with" if not against else "against", e, w))
    fa = {1: 1, 3: 1, 4: 3 if unres else init["IS#Faith"], 2: 2 if unres else init["IS#Faith"]}.get(e)
    if fa is not None and V.get("IS#Faith", 0) != fa:
        fail("%s: IS#Faith %d after IS#I25End %d, expected %d" % (name, V.get("IS#Faith", 0), e, fa))
    # (Not when the rivalry choice has ended her romance first: IS#I2RomActive 5.)
    if against and init.get("IS#I2RomActive") == 1 and V.get("IS#RivChoice", 0) not in (1, 3) and not V.get('_set_IS#I2RomFreeze'):
        fail("%s: a choice against her wish with the romance active does not freeze it" % name)
    for t in log:
        if t[0] == 'ald' and t[1] == 1:
            if t[4] < 4: fail("%s: Aldren's follow-up started before friendship talk 2" % name)
            if (q == 10 or unres) and not t[5]: fail("%s: Aldren's follow-up started before a rest in ToB" % name)
    # An SoA choice against her wish not yet reconciled (IS#I2Against 1 and
    # IS#I2Recon below 3, 0 included) is carried over as a ready reconciliation.
    carried = init.get("IS#I2Against", 0) == 1 and init.get("IS#I2Recon", 0) < 3
    want_rc = 3 if against or carried else 0
    if V.get(RC, 0) != want_rc: fail("%s: ends at IS#I25Recon %d, expected %d" % (name, V.get(RC, 0), want_rc))
    if V.get(RC, 0) == 3 and V.get("IS#I2RomFreeze", 0): fail("%s: reconciled, but the romance is still frozen" % name)
    if carried and (not log or log[0][0] != 'recon'):
        fail("%s: the carried-over reconciliation is not the first ToB talk" % name)

def check_rom(name, init, V, log):
    act0, act = init.get(RACT, 0), V.get(RACT, 0)
    roms = [e for e in log if e[0] == 'rom']
    vals = [e[1] for e in roms]
    for e in roms:
        if (e[1] == 13 and e[2] < 9) or (e[1] in (15, 17, 19) and e[2] < 10):
            fail("%s: romance item %d played in Chapter %d" % (name, e[1], e[2]))
    plays = sum(1 for e in log if e[0] == 'romother')
    committed = any(V.get(n, 0) == 2 for n in VANILLA_ROM) or V.get("ED#E2RomActive", 0) == 1
    if plays > 1: fail("%s: the other-romance talk played %d times" % (name, plays))
    if init.get(ROMO, 0) == 2 and (plays or V.get(ROMO) != 2):
        fail("%s: the other-romance talk, already said in SoA, played again" % name)
    if plays and not committed: fail("%s: the other-romance talk played with no other romance" % name)
    if committed and init.get(ROMO, 0) != 2 and act == 1 and (plays != 1 or V.get(ROMO) != 2):
        fail("%s: another romance is committed, but the other-romance talk never played" % name)
    if plays: cov("other-romance talk")
    if act == 4: fail("%s: the romance is still dormant (IS#I2RomActive 4)" % name)
    if act == 0:
        if roms or V.get(ROM, 0): fail("%s: romance items played without a romance" % name)
        return
    cov("romance started in ToB" if act0 == 0 else ("romance woken from dormancy" if act0 == 4 else "romance carried over"))
    if V.get(ROM, 0) != ROM_DONE: fail("%s: the romance ends at IS#I25Rom %d, not %d" % (name, V.get(ROM, 0), ROM_DONE))
    invs = [V.get(x, 0) for x in INV]
    ended = act == 2
    if ended != (1 not in invs and all(x in (3, 4) for x in invs)):
        fail("%s: IS#I2RomActive %d with invitations %s" % (name, act, invs))
    if not ended and (invs[4] not in (1, 3) or invs[5] not in (1, 3)):
        fail("%s: a ToB invitation was never answered for good (%s)" % (name, invs))
    for n in range(4):
        i0 = init.get(INV[n], 0)
        exp = {0: {4}, 1: {1}, 2: {1, 3}, 3: {3}}[i0] if act0 != 0 else {4}
        if invs[n] not in exp: fail("%s: SoA invitation %d went from %d to %d" % (name, n + 1, i0, invs[n]))
    want = sum(1 for n in range(4) if init.get(INV[n], 0) == 2) if act0 != 0 else 0
    if vals.count(5) != want: fail("%s: %d re-offers of SoA invitations, expected %d" % (name, vals.count(5), want))
    rest = [v for v in vals if v != 5]
    if rest != sorted(set(rest)): fail("%s: romance items repeated or out of order: %s" % (name, vals))
    if act0 == 4 and (1 in vals or 3 in vals): fail("%s: a woken romance replayed the opening talks" % name)
    if invs[4] == 1 and invs[5] == 1:
        need = {7, 11, 13, 15, 17, 21} | (set() if act0 == 4 else {1, 3})
        if not need <= set(vals): fail("%s: every invitation accepted, but items %s never played" % (name, sorted(need - set(vals))))
        cov("romance: both ToB invitations accepted")
    if ended: cov("romance ended")
    if want: cov("SoA invitation re-offered")
    if 17 in vals or 19 in vals: cov("night invitation")

RECON = [(0, 0, 0), (1, 1, 1), (2, 1, 1), (1, 0, 1), (2, 0, 1), (3, 0, 1), (0, 1, 1), (0, 0, 1)]  # IS#I2Recon, IS#I2RomFreeze, IS#I2Against
QUEST = [0, 5, 10, 11, 12, 13]
WISH = [(0, 0, 0), (0, 1, 2), (0, 3, 1), (1, 0, 0), (2, 0, 0)]           # IS#I2Wish, IS#WishRest, IS#WishLife
combos = list(itertools.product([0, 7, 19, 20], [0, 13, 30, 59, 62], [0, 3, 5, 6], RECON, [0, 1, 4], [0, 1], [0, 1, 2]))
INVP = list(itertools.product(range(4), repeat=4))                       # SoA invitations 1-4: 0, 1, 2 or 3
OTHERS = [None, "AerieRomanceActive", "ED#E2RomActive", "HexxatRomanceActive", None]
riv_ended, riv_choice = 0, {}
for i, (f, r, af, (rc, fz, ag), act, turn, oth) in enumerate(combos):
    wi = WISH[i % len(WISH)]
    V = {"IS#Arc": 50, "IS#I2Friend": f, "IS#I2Rom": r, "IS#I2After": af, "IS#I2Recon": rc, "IS#I2RomFreeze": fz, "IS#I2Against": ag,
         "IS#I2RomActive": act, "IS#I2RomTurn": turn, "IS#I2RomOther": oth, "IS#I2Quest": QUEST[i % len(QUEST)],
         "IS#Faith": i % 4, "Chapter": 8, "IS#I2Summoned": 2, "IS#I2Met": 1, "IS#I2Rested": i % 2,
         "IS#I2Wish": wi[0], "IS#WishRest": wi[1], "IS#WishLife": wi[2]}
    V.update(zip(INV, INVP[(i * 37) % len(INVP)]))
    o = OTHERS[(i // 5) % len(OTHERS)]
    if o: V[o] = 1 if o.startswith("ED#") else 2
    init = dict(V)
    away = (10, 30) if i % 7 == 0 else None
    # The reply pick must not follow the quest (both cycle with i).
    log, err, eff = run(V, i // len(QUEST), away,
                        attack=None if i % 11 else ('attack' if (i // 11) % 2 else 'kill'))
    name = "carry-over %s" % {k: init[k] for k in ("IS#I2Friend", "IS#I2Rom", "IS#I2After", "IS#I2Recon", "IS#I2RomFreeze",
                                                    "IS#I2RomActive", "IS#I2RomTurn", "IS#I2Quest")}
    if err: fail("%s: %s" % (name, err)); continue
    stuck = [k for k, vals in READY.items() if V.get(k, 0) in vals]
    if stuck: fail("%s: ends with %s ready and no talk can start" % (name, stuck)); continue
    if V.get(START) != 1: fail("%s: IS#I2TobStart is not 1" % name)
    if V.get(FR) != 14: fail("%s: ends at IS#I25Friend %d, not 14" % (name, V.get(FR, 0)))
    for k in SOA_ODD:
        if V[k] != init[k] + init[k] % 2: fail("%s: %s went from %d to %d, not to the next even value" % (name, k, init[k], V[k]))
    if V["IS#I2RomTurn"] != 0: fail("%s: IS#I2RomTurn left at 1 after the last friendship talk" % name)
    seq = [e[1] for e in log if e[0] == 'friend']
    if seq != READY[FR]: fail("%s: friendship talks played %s, not 1,3,...,13 once each in order" % (name, seq))
    for e in log:
        if e[0] == 'friend' and ((e[1] in (7, 9) and e[2] < 9) or (e[1] in (11, 13) and e[2] < 10)):
            fail("%s: friendship talk %d played in Chapter %d" % (name, (e[1] + 1) // 2, e[2]))
    check_end(name, init, V, eff, log)
    # With Elara's romance active too, the player may end Isolde's romance in
    # the rivalry talk (IS#RivChoice 1 or 3: IS#I2RomActive 5, no more items).
    if V.get("IS#RivChoice", 0) in (1, 3):
        if V.get(RACT) != 5 or V.get(ROM) != ROM_DONE: fail("%s: the rivalry choice %d left IS#I2RomActive %d, IS#I25Rom %d" % (name, V["IS#RivChoice"], V.get(RACT, 0), V.get(ROM, 0)))
        riv_ended += 1
    else:
        check_rom(name, init, V, log)
    if V.get("IS#RivChoice", 0): riv_choice[V["IS#RivChoice"]] = riv_choice.get(V["IS#RivChoice"], 0) + 1
print("tob simulator: %d carry-over combinations" % len(combos))
print("tob simulator: rivalry choices %s" % riv_choice)
if len(riv_choice) != 3: fail("the simulator never played all three rivalry choices (%s)" % riv_choice)
# Every quest outcome, wish, faith and reply: a single path through every talk,
# talk 1's unresolved opening exactly when the quest is unresolved, and every
# branch of Aldren's follow-up (Acceptance also with an attack on Aldren).
runs = 0
for q in range(0, 14):
    for pick in range(6):
        for wi in WISH:
            for act in (0, 1):
                V = {"IS#Arc": 50, "IS#I2Quest": q, "IS#Faith": pick % 4, "Chapter": 8, "IS#I2Summoned": 2, "IS#I2RomActive": act,
                     "IS#I2Wish": wi[0], "IS#WishRest": wi[1], "IS#WishLife": wi[2]}
                init = dict(V)
                log, err, eff = run(V, pick, attack='attack' if pick == 5 else ('kill' if pick == 4 and act else None))
                runs += 1
                name = "quest %d, wish %s, pick %d, romance %d" % (q, wi, pick, act)
                if err: fail("%s: %s" % (name, err)); continue
                t1s = [e for e in log if e[0] == 'friend' and e[1] == 1]
                if t1s and un and (t1s[0][3] == un[0]['key']) != UNRESOLVED(q):
                    fail("quest %d: talk 1 used the wrong opening" % q)
                check_end(name, init, V, eff, log)
                check_rom(name, init, V, log)
print("tob simulator: %d quest and reply runs" % runs)
# A freeze that arrives while a romance item is ready (it cannot in play: a
# freeze comes from a choice in another talk). The item goes back to waiting,
# the reconciliation plays, and the romance resumes and finishes.
for v in READY[ROM]:
    for pick in (0, 5):
        V = {"IS#Arc": 50, "IS#I2Quest": 10, "IS#Faith": 1, "Chapter": 10, "IS#I2Summoned": 2, START: 1, "IS#I25TimerOn": 1,
             RACT: 1, ROM: v, "IS#I2RomFreeze": 1, RC: 2, "IS#I2Rested": 1, ALD: 20, END_: 1, FR: 14,
             INV[0]: 4, INV[1]: 4, INV[2]: 2 if v == 5 else 4, INV[3]: 4,
             INV[4]: 0 if v < 9 else (2 if v == 9 else (1 if pick == 0 else 3)),
             INV[5]: 0 if v < 19 else (2 if v == 19 else 1)}
        init = dict(V)
        log, err, eff = run(V, pick)
        name = "freeze at IS#I25Rom %d, pick %d" % (v, pick)
        if err: fail("%s: %s" % (name, err)); continue
        stuck = [k for k, vals in READY.items() if V.get(k, 0) in vals]
        if stuck: fail("%s: ends with %s ready" % (name, stuck)); continue
        if V.get("IS#I2RomFreeze") or V.get(RC) != 3: fail("%s: the freeze was never lifted" % name)
        if not log or log[0][0] != 'recon': fail("%s: the frozen romance item played before the reconciliation" % name)
        if V.get(ROM) != ROM_DONE: fail("%s: the romance ends at IS#I25Rom %d, not %d" % (name, V.get(ROM, 0), ROM_DONE))
        cov("frozen while a romance item was ready")
print("tob simulator: %d freeze runs" % (2 * len(READY[ROM])))
# Invitation 6 in the final battle's area (AR6200), where the night block never
# runs: it is never raised there (16, 18), and one left ready (17, 19) goes back
# to waiting, so no talk stays ready. Outside AR6200 it is raised again and
# starts on the next rest.
for b in blocks:
    t = b[0]
    if re.search(r'IncrementGlobal\("%s","GLOBAL",1\)' % ROM, b[2]) and posv(ROM, t) & {16, 18} \
            and '!AreaCheck("AR6200")' not in t:
        fail("the raise block for invitation 6 (IS#I25Rom %s) does not exclude AR6200" % sorted(posv(ROM, t)))
ar62 = 0
for v in (16, 17, 18, 19):
    V = {"IS#Arc": 50, "IS#I2Quest": 10, "IS#Faith": 1, "Chapter": 10, "IS#I2Summoned": 2, START: 1, "IS#I25TimerOn": 1,
         RACT: 1, ROM: v, "IS#I2RomFreeze": 0, RC: 0, "IS#I2Rested": 1, ALD: 20, END_: 1, FR: 14,
         INV[0]: 4, INV[1]: 4, INV[2]: 4, INV[3]: 4, INV[4]: 1, INV[5]: 0 if v < 18 else 2}
    L, eff, A = {'IS#I2': {}, 'IS#ALDT': {}}, {'merc5': 0, 'aldt': 0}, {'exists': False, 'gone': False, 'neutral': True}
    name = "invitation 6 at IS#I25Rom %d in AR6200" % v
    for area, want in (('AR6200', None), ('X', 'night')):
        started = None
        for n in range(20):
            ctx = {'party': True, 'area': area, 'rest': True, 'me': 'IS#I2'}
            fired = first(blocks, V, L['IS#I2'], ctx, L, 'IS#I2', eff, A)
            if fired is None: break
            run_actions(fired, V, L, 'IS#I2', eff, A)
            if re.search(r'StartDialog(ue)?NoSet', fired): started = fired; break
        ar62 += 1
        if area == 'AR6200':
            if started: fail("%s: a talk started there" % name)
            elif fired is not None: fail("%s: the script never settled" % name)
            stuck = [k for k, vals in READY.items() if V.get(k, 0) in vals]
            if stuck: fail("%s: ends with %s ready and no talk can start" % (name, stuck))
            if V.get(ROM) != v - v % 2: fail("%s: IS#I25Rom %d, expected %d" % (name, V.get(ROM, 0), v - v % 2))
        elif not started or V.get(NIGHT) != 1 or V.get(ROM) != v - v % 2 + 1:
            fail("%s: outside AR6200 the night invitation does not start on a rest (IS#I25Rom %d)" % (name, V.get(ROM, 0)))
    cov("invitation 6 in AR6200")
# The rivalry freeze means both women are present: with Elara's romance active
# and nothing chosen, the freeze comes only while both are in the party, and is
# lifted when one leaves (no one is frozen for good, no talk starts). Only
# with Elara's ToB component (the blocks are False() otherwise).
ELARA_DV = re.search(r'InParty\("(ED#E2|ED#ELARA)"\)', "".join(b[0] for b in blocks)).group(1)
if any('IS#RivFreeze' in b[0] and 'False()' not in b[0] for b in blocks):
    riv_away = 0
    for frz, talk in ((0, 0), (1, 0), (0, 1), (0, 2)):
        for party in (True, False):
          # False: Elara is away and Isolde present (her script runs).
          # Isolde away: her script does not run, Elara's block lifts the freeze
          # (checked by rivals-gate.py baf-tob on ED#E225).
            V = {"IS#Arc": 50, "IS#I2Quest": 10, "IS#Faith": 1, "Chapter": 10, "IS#I2Summoned": 2, START: 1, "IS#I25TimerOn": 1,
                 RACT: 1, ROM: 4, "IS#I2RomFreeze": 0, RC: 0, "IS#I2Rested": 0, ALD: 20, END_: 1, FR: 14,
                 "ED#E2RomActive": 1, "IS#RivFreeze": frz, "IS#RivTalk": talk,
                 INV[0]: 4, INV[1]: 4, INV[2]: 4, INV[3]: 4, INV[4]: 4, INV[5]: 4}
            L, eff, A = {'IS#I2': {}, 'IS#ALDT': {}}, {'merc5': 0, 'aldt': 0}, {'exists': False, 'gone': False, 'neutral': True}
            name = "rivalry freeze %d talk %d, %s" % (frz, talk, "both in the party" if party else "Elara away")
            started, fl = False, []
            for n in range(20):
                ctx = {'party': True, 'away': () if party else (ELARA_DV,), 'area': 'X', 'rest': False, 'me': 'IS#I2'}
                fired = first(blocks, V, L['IS#I2'], ctx, L, 'IS#I2', eff, A)
                if fired is None: break
                run_actions(fired, V, L, 'IS#I2', eff, A)
                fl.append(fired)
                if re.search(r'StartDialog(ue)?NoSet', fired): started = True; break
            if started and not party: fail("%s: a talk started" % name)
            if talk == 2:
                # a deferred talk waits for a rest: no start, no rejoin pause
                if started: fail("%s: a deferred talk started" % name)
            elif not started and party: fail("%s: the choice talk never started" % name)
            # A ready talk found unfrozen (a woman rejoined) sets the rejoin pause
            # before the start block, once; no other run sets it. (The simulator
            # counts every real timer as expired, so only the order is checked.)
            pause = [i for i, x in enumerate(fl) if "IS#RivRejoin" in x and "RealSetGlobalTimer" in x]
            if talk == 1 and frz == 0 and party:
                if len(pause) != 1 or not started or pause[0] > len(fl) - 2:
                    fail("%s: the rejoin pause is not set once, before the start block (%s)" % (name, pause))
            elif pause:
                fail("%s: the rejoin pause was set" % name)
            if talk == 2:
                # nothing else ends the freeze here, but the later blocks run on (the
                # ending block fires: no invitation was accepted); block 3 fired first
                if party and not (fl and 'RealSetGlobalTimer("IS#RivTimer"' in fl[0]): fail("%s: the plain freeze block did not fire first" % name)
            elif V.get("IS#RivFreeze") != (1 if party else 0): fail("%s: IS#RivFreeze ends at %d" % (name, V.get("IS#RivFreeze", 0)))
            if V.get("IS#RivChoice", 0) or V.get("ED#E2RomActive") != 1:
                fail("%s: a choice was made or Elara's romance changed (%s)" % (name, "; ".join(" ".join(x.split())[:80] for x in fl)))
            if not party: riv_away += 1
    cov("rivalry: one woman away, no freeze")
    print("tob simulator: %d rivalry presence runs" % (8 if riv_away else 0))
print("tob simulator: %d AR6200 runs" % ar62)
print("tob simulator coverage: " + ", ".join("%s %d" % kv for kv in sorted(COV.items())))

for b in bad[:40]:
    print("check: " + b)
if len(bad) > 40: print("check: ... and %d more" % (len(bad) - 40))
sys.exit(1 if bad else 0)
PY

# --- ToB banters (tob/dlg/banters.d, elara.d) ---------------------------------
# IS#I25B is her ToB banter file; the openings of Imoen, Viconia and Sarevok are
# appended to their own ToB banter files, Elara's to ED#E25B (the BG2:EE test
# game has ED_Elara installed). Elara's banters compile only if ED#E25B.DLG
# exists (lib/tob.tpa), otherwise a PRINT.
TPA="$REPO_DIR/IS_Isolde/lib/tob.tpa"
has "$TPA" 'FILE_EXISTS_IN_GAME ~ED#E25B.DLG~' "tob.tpa does not test for ED#E25B.DLG before the Elara banters"
has "$TPA" 'COMPILE EVALUATE_BUFFER ~IS_Isolde/tob/dlg/elara.d~' "tob.tpa does not compile tob/dlg/elara.d"
has "$TPA" 'COMPILE EVALUATE_BUFFER ~IS_Isolde/tob/dlg/banters.d~' "tob.tpa does not compile tob/dlg/banters.d"
has "$TPA" 'PRINT @6100' "tob.tpa has no PRINT @6100 when ED#E25B.DLG is missing"
has "$TPA" 'IS#I25BElaraTimer' "tob.tpa does not define the Elara banter timer"
mkdir -p "$WORK/van"
for f in IS#I25B ED#E25B BSAREV25 BIMOEN25 BVICON25 BJAHEI25 BKELDO25 BEDWIN25 BMINSC25; do
  cp "$OVR/$f.DLG" "$WORK/out/" 2>/dev/null || { echo "check: override/$f.DLG missing"; FAILED=1; continue; }
  (cd "$WORK" && "$WEIDU" --use-lang en_US --out out --no-exit-pause "out/$f.DLG" >/dev/null 2>&1 </dev/null)
  [ -s "$WORK/out/$f.d" ] || { echo "check: could not decompile $f.DLG"; FAILED=1; }
done
# The patched vanilla banter files only gain states and transitions: with
# comments dropped, every line of the vanilla decompilation is still there.
for f in BSAREV25 BIMOEN25 BVICON25 BJAHEI25; do
  (cd "$WORK" && "$WEIDU" --use-lang en_US --out van --no-exit-pause --biff-get "$f.DLG" >/dev/null 2>&1 </dev/null)
  (cd "$WORK" && "$WEIDU" --use-lang en_US --out van --no-exit-pause "van/$f.DLG" >/dev/null 2>&1 </dev/null)
  if [ -s "$WORK/van/$f.d" ] && [ -s "$WORK/out/$f.d" ]; then
    sed 's://.*$::; s:/\*.*\*/::' "$WORK/van/$f.d" > "$WORK/van/$f.v"
    sed 's://.*$::; s:/\*.*\*/::' "$WORK/out/$f.d" > "$WORK/van/$f.i"
    if diff "$WORK/van/$f.v" "$WORK/van/$f.i" | /usr/bin/grep -q '^<'; then
      echo "check: $f.DLG lost or changed vanilla lines"; FAILED=1
    fi
    cmp -s "$WORK/van/$f.v" "$WORK/van/$f.i" && { echo "check: $f.DLG gained nothing"; FAILED=1; }
  else
    echo "check: could not compare $f.DLG with the vanilla file"; FAILED=1
  fi
done
# Elara banter 2 tells how Aldren's story ended from IS#I25End and, while that
# is still 0, from IS#I2Quest, as friendship talk 5 does; "died" needs quest 12.
ELD="$REPO_DIR/IS_Isolde/tob/dlg/elara.d"
has "$ELD" 'Global("IS#I2Quest","GLOBAL",13)' "elara.d banter 2 does not read IS#I2Quest 13 while IS#I25End is 0"
has "$ELD" 'Global("IS#I2Quest","GLOBAL",10)' "elara.d banter 2 does not read IS#I2Quest 10 while IS#I25End is 0"
has "$ELD" '!Global("IS#I2Quest","GLOBAL",12)' "elara.d banter 2 does not tell a living Aldren from a dead one by IS#I2Quest 12"
hasnot "$REPO_DIR/IS_Isolde/tra/english/tob_banters.tra" 'They may take me back or not' "Elara banter 3 assumes her order has not yet decided"
python3 -I - "$WORK/out" <<'PY' || FAILED=1
import os, re, sys
out = sys.argv[1]
bad = []
def fail(m): bad.append(m)
def states(name):
    """Top-level (triggered) states of a decompiled DLG: [(trigger, body)]."""
    p = os.path.join(out, name + ".d")
    if not os.path.exists(p): return None
    t = open(p, encoding="latin-1").read()
    return [(m.group(1), m.group(0)) for m in
            re.finditer(r'^IF (?:WEIGHT #-?\d+ )?~(.*?)~ THEN BEGIN \d+.*?^END$', t, re.S | re.M)]
def text(name):
    p = os.path.join(out, name + ".d")
    return open(p, encoding="latin-1").read() if os.path.exists(p) else ""

FILES = "IS#I25B ED#E25B BSAREV25 BIMOEN25 BVICON25 BJAHEI25".split()
alltext = "".join(text(n) for n in FILES)
# Vanilla banters: (global suffix, opener's file, partner's script name). Each
# plays once: the opening state needs the partner in the party, able to talk
# and seen, and IS#I25B<Name> 0; the opening line sets it to 1, nothing else.
VANILLA = [("Sarevok", "BSAREV25", "IS#I2"), ("Jaheira", "IS#I25B", "Jaheira"),
           ("Imoen", "BIMOEN25", "IS#I2"), ("Viconia", "BVICON25", "IS#I2")]
for name, f, partner in VANILLA:
    g = 'Global("IS#I25B%s","GLOBAL",0)' % name
    st = [s for s in (states(f) or []) if g in s[0]]
    if len(st) != 1:
        fail("%s needs exactly one opening state guarded by %s (got %d)" % (f, g, len(st))); continue
    trig, body = st[0]
    for need in ('InParty("%s")' % partner, 'IsValidForPartyDialogue("%s")' % partner, 'See("%s")' % partner):
        if need not in trig: fail("%s banter %s: trigger lacks %s" % (f, name, need))
    if 'SetGlobal("IS#I25B%s","GLOBAL",1)' % name not in body:
        fail("%s banter %s: the opening line does not set IS#I25B%s to 1" % (f, name, name))
    n = alltext.count('SetGlobal("IS#I25B%s","GLOBAL",1)' % name)
    if n != 1: fail("IS#I25B%s is set %d times, expected once" % (name, n))
    # her side of the banter: the file must also hold a line of IS#I25B in the chain
    if f != "IS#I25B" and "EXTERN ~IS#I25B~" not in text(f):
        fail("%s banter %s never hands a line to IS#I25B" % (f, name))

# Elara: four banters in order, alternating who opens: Isolde (IS#I25B) at
# IS#I25BElara 0 and 2, Elara (ED#E25B) at 1 and 3. Each needs the real-time
# timer expired and the other one able to talk; the opening line raises the
# counter and restarts the timer.
for k in range(4):
    f, partner = ("IS#I25B", "ED#E2") if k % 2 == 0 else ("ED#E25B", "IS#I2")
    g = 'Global("IS#I25BElara","GLOBAL",%d)' % k
    st = [s for s in (states(f) or []) if g in s[0]]
    if len(st) != 1:
        fail("Elara banter %d: %s needs exactly one opening state guarded by %s (got %d)" % (k + 1, f, g, len(st))); continue
    trig, body = st[0]
    for need in ('IsValidForPartyDialogue("%s")' % partner, 'See("%s")' % partner,
                 'RealGlobalTimerExpired("IS#I25BElaraTimer","GLOBAL")'):
        if need not in trig: fail("Elara banter %d: trigger lacks %s" % (k + 1, need))
    if 'IncrementGlobal("IS#I25BElara","GLOBAL",1)' not in body or 'RealSetGlobalTimer("IS#I25BElaraTimer","GLOBAL",' not in body:
        fail("Elara banter %d: the opening line does not raise IS#I25BElara and restart IS#I25BElaraTimer" % (k + 1))
n = alltext.count('IncrementGlobal("IS#I25BElara","GLOBAL",1)')
if n != 4: fail("IS#I25BElara is raised %d times, expected 4 (once per banter)" % n)
# The fourth banter touches on both romances only while both are active, and
# no banter changes a romance, quest or faith global or a joined-talk track.
# (the branches are states of their own, so look at the whole files)
both = [t for t in (text("ED#E25B"), text("IS#I25B")) if 'Global("IS#I2RomActive","GLOBAL",1)' in t]
if not both or not all('Global("ED#E2RomActive","GLOBAL",1)' in t for t in both) or \
        not (states("ED#E25B") or []):
    fail("Elara banter 4 does not branch on both romances being active")
for k in ('SetGlobal("IS#I2RomActive"', 'SetGlobal("ED#E2RomActive"', 'SetGlobal("IS#Faith"', 'SetGlobal("IS#I2Quest"',
          'SetGlobal("IS#I25End"', "IS#I25Friend", 'IS#I25Rom"', 'IS#I25Timer"', "IS#I2BElara"):
    for f in ("IS#I25B", "ED#E25B"):
        if k in text(f): fail("%s touches %s" % (f, k))

# Branches walked through the compiled CHAINs. A CHAIN line with a condition
# becomes a transition; the engine takes the last true one, so every state
# lists the later lines bottom-up. Exclusivity: at every state all true
# conditional transitions belong to one branch (they carry one condition), and
# each walk says exactly its branch's lines.
ST = {}
for f in FILES:
    for m in re.finditer(r'^IF (?:WEIGHT #-?\d+ )?~(.*?)~ THEN BEGIN (\d+)[^\n]*\n(.*?)^END$', text(f), re.S | re.M):
        body = m.group(3)
        say = re.search(r'SAY #\d+ /\* ~(.*?)~ \*/', body, re.S)
        tb = re.sub(r'/\*.*?\*/', '', body, flags=re.S)
        trs = []
        for tt, rest in re.findall(r'^  IF ~(.*?)~ THEN(.*?)(?=^  IF ~|\Z)', tb, re.S | re.M):
            g = re.search(r'GOTO (\d+)', rest); x = re.search(r'EXTERN ~([^~]+)~ (\d+)', rest)
            nxt = (f, int(g.group(1))) if g else ((x.group(1).upper(), int(x.group(2))) if x else None)
            trs.append((" ".join(tt.split()), nxt))
        ST[(f, int(m.group(2)))] = (m.group(1), say.group(1) if say else "", trs)
def tv(t, V):
    def one(neg, fn, a):
        a = [x.strip().strip('"') for x in a.split(',')]
        cur = V.get(a[0], 0) if fn.startswith('Global') else None
        r = {'Global': lambda: cur == int(a[2]), 'GlobalGT': lambda: cur > int(a[2]),
             'GlobalLT': lambda: cur < int(a[2])}.get(fn, lambda: True)()
        return r != (neg == '!')
    ts = re.findall(r'(!?)(\w+)\(([^()]*)\)', t)
    i = 0
    while i < len(ts):
        if ts[i][1] == 'OR':
            n = int(ts[i][2])
            if not any(one(*x) for x in ts[i + 1:i + 1 + n]): return False
            i += 1 + n
        else:
            if not one(*ts[i]): return False
            i += 1
    return True
def walk(start, V, what):
    k, said = start, ""
    for _ in range(40):
        trig, say, trs = ST[k]
        said += say + "\n"
        true = [(t, n) for t, n in trs if tv(t, V)]
        conds = {t for t, n in true if t}
        if len(conds) > 1: fail("%s %s: two branches are true at %s state %d" % (what, V, k[0], k[1])); return said
        if not true: fail("%s %s: no true transition at %s state %d" % (what, V, k[0], k[1])); return said
        t, n = true[-1]
        if n is None: return said
        k = n
    fail("%s %s: loops" % (what, V)); return said
def opening(f, g):
    st = [k for k, v in ST.items() if k[0] == f and g in v[0]]
    return st[0] if len(st) == 1 else None
B2 = {'rest': 'Instead there is room in it', 'died': 'with his spectacles on', 'lives': 'in a temple garden somewhere',
      'spared': 'I have stopped trying to separate them', 'open': 'I have nothing yet'}
s2 = opening("ED#E25B", 'Global("IS#I25BElara","GLOBAL",1)')
if s2:
    for q in range(14):
        for e in range(5):
            for a in ((0, 2, 3) if e == 0 else (0, 20)):
                if e in (1, 3) or (e == 0 and q == 10): want = 'rest'
                elif (e == 2 and q == 12) or (e == 0 and q == 12 and a in (2, 3)): want = 'died'
                elif e == 2 or (e == 0 and q == 12): want = 'lives'
                elif e == 4 or (e == 0 and q == 13): want = 'spared'
                else: want = 'open'
                V = {"IS#I2Quest": q, "IS#I25End": e, "IS#I25Ald": a}
                said = walk(s2, V, "Elara banter 2")
                got = [b for b, m in B2.items() if m in said]
                if got != [want]: fail("Elara banter 2 %s says %s, expected %s" % (V, got, want))
else: fail("Elara banter 2: no single opening state in ED#E25B")
s4 = opening("ED#E25B", 'Global("IS#I25BElara","GLOBAL",3)')
if s4:
    # IS#I2RomActive 5 = ended by the rivalry choice: counts as no romance.
    for ia in (0, 1, 2, 4, 5):
        for ea in (0, 1, 2):
            V = {"IS#I2RomActive": ia, "ED#E2RomActive": ea}
            said = walk(s4, V, "Elara banter 4")
            both = ia == 1 and ea == 1
            got = ('Nobody knows how anything is done the first time' in said, 'I send ink blots to everyone' in said)
            if got != (both, not both): fail("Elara banter 4 %s: shared-romance lines %s, letters %s" % (V, got[0], got[1]))
else: fail("Elara banter 4: no single opening state in ED#E25B")
sv = opening("BVICON25", 'Global("IS#I25BViconia","GLOBAL",0)')
if sv:
    for fa in range(4):
        said = walk(sv, {"IS#Faith": fa}, "Viconia banter")
        got = ('Mine is a faith of letting go; yours' in said, 'These days I am less sure what it is' in said)
        if got != (fa < 3, fa == 3): fail("Viconia banter with IS#Faith %d: settled %s, doubt %s" % (fa, got[0], got[1]))

for b in bad: print("check: " + b)
sys.exit(1 if bad else 0)
PY

# --- Epilogues (AR6200) -------------------------------------------------------
# Nine TextScreen 2DAs, each in her large portrait IS#ISOLL, and blocks added on
# top of AR6200.BCS that are mutually exclusive and, with her in the party,
# exhaustive: no romance goes by IS#Faith (0 and 1 = EP1, 2 = EP2, 3 = EP3), an
# active romance by IS#Faith (A = 0 or 1, B = 2, C = 3) and PlayerChoseEssence
# (0 = EP4x, 1 = EP5x). IS#I2RomActive 2, 4 and 5 count as no romance. IS#EP4 and
# IS#EP5 without a suffix must not exist.
for n in IS#EP1 IS#EP2 IS#EP3 IS#EP4A IS#EP4B IS#EP4C IS#EP5A IS#EP5B IS#EP5C; do
  f="$OVR/$n.2DA"
  [ -f "$f" ] || { echo "check: override/$n.2DA missing"; FAILED=1; continue; }
  [ "$(sed -n 2p "$f" | tr -d '\r ')" = '*IS#ISOLL' ] || { echo "check: $n.2DA does not use IS#ISOLL as background"; FAILED=1; }
  /usr/bin/grep -qE '^DEFAULT[[:space:]]+71020[[:space:]]+[0-9]+[[:space:]]*$' "$f" ||
    { echo "check: $n.2DA DEFAULT row is not the vanilla title 71020 plus a text strref"; FAILED=1; }
done
for n in IS#EP4 IS#EP5; do
  [ ! -e "$OVR/$n.2DA" ] || { echo "check: override/$n.2DA must not exist (romance epilogues carry a suffix)"; FAILED=1; }
done
if [ -f "$OVR/AR6200.BCS" ]; then
  cp "$OVR/AR6200.BCS" "$WORK/out/"
  (cd "$WORK" && "$WEIDU" --use-lang en_US --out out --no-exit-pause "out/AR6200.BCS" >/dev/null 2>&1 </dev/null)
else
  echo "check: override/AR6200.BCS missing"; FAILED=1
fi
cat > "$WORK/epilogue-check.py" <<'PY'
import re, sys, os, itertools
path, ovr = sys.argv[1], sys.argv[2]
bad = []
def fail(m):
    if m not in bad: bad.append(m)
if not os.path.exists(path):
    print("check: AR6200.BCS could not be decompiled"); sys.exit(1)
raw = re.sub(r"//[^\n]*", "", open(path, encoding="latin-1").read())  # WeiDU adds // comments
blocks = [b for b in re.split(r'\nEND\s*\n?', raw + "\n") if "IF" in b]
mine = []
for b in blocks:
    m = re.search(r'TextScreen\("(IS#EP\w+)"\)', b)
    if m: mine.append((m.group(1), b))
if not mine: fail("AR6200.BCS has no block that shows an IS#EP epilogue")
if [n for n, _ in mine] != sorted(set(n for n, _ in mine), key=[n for n, _ in mine].index):
    fail("an epilogue is shown by two blocks")
if sorted(n for n, _ in mine) != sorted(["IS#EP1", "IS#EP2", "IS#EP3"] + ["IS#EP%d%s" % (a, c) for a in (4, 5) for c in "ABC"]):
    fail("AR6200.BCS shows %s, expected the nine epilogues" % sorted(n for n, _ in mine))
# Every block: top of the script, the end-bios trigger, her in the party, Bio 0,
# sets Bio 1, then TextScreen, SmallWait(1), Continue().
if not raw.lstrip().startswith("IF"): fail("AR6200.BCS does not start with an IS# block")
def parse(b):
    head, resp = b.split("THEN", 1)
    conds = []; lines = [l.strip() for l in head.split("\n") if l.strip() and l.strip() != "IF"]
    i = 0
    def one(l):
        neg = l.startswith("!")
        m = re.match(r'!?(Global|GlobalGT|GlobalLT|InParty)\((.*)\)$', l)
        if not m: fail("unparsed trigger %s" % l); return None
        a = [x.strip().strip('"') for x in m.group(2).split(",")]
        return (neg, m.group(1), a)
    out = []
    while i < len(lines):
        l = lines[i]
        mo = re.match(r'OR\((\d+)\)$', l)
        if mo:
            n = int(mo.group(1)); grp = [one(x) for x in lines[i + 1:i + 1 + n]]; i += n + 1
            out.append(("or", grp))
        else:
            out.append(("and", [one(l)])); i += 1
    return out, resp
def ev(c, st):
    neg, kind, a = c
    if kind == "InParty": v = st["party"] and a[0] == "IS#I2"
    else:
        cur = st.get((a[0], a[1]), 0); n = int(a[2])
        v = cur == n if kind == "Global" else cur > n if kind == "GlobalGT" else cur < n
    return (not v) if neg else v
def holds(conds, st):
    for k, g in conds:
        if k == "and":
            if not ev(g[0], st): return False
        elif not any(ev(c, st) for c in g): return False
    return True
parsed = {}
for n, b in mine:
    conds, resp = parse(b)
    parsed[n] = conds
    for need in ('Global("StartEndBios","AR6200",1)', 'InParty("IS#I2")', 'Global("IS#I2Bio","GLOBAL",0)'):
        if need not in b: fail("%s block lacks %s" % (n, need))
    if 'SetGlobal("IS#I2Bio","GLOBAL",1)' not in resp: fail("%s block does not set IS#I2Bio to 1" % n)
    rl = [l.strip() for l in resp.split("\n") if l.strip() and not l.strip().startswith("RESPONSE")]
    tail = [l for l in rl if not l.startswith("SetGlobal")]
    if tail != ['TextScreen("%s")' % n, "SmallWait(1)", "Continue()"]:
        fail("%s block does not end with TextScreen, SmallWait(1), Continue(): %s" % (n, tail))
def expected(faith, rom, ess):
    if rom == 1:
        return "IS#EP%d%s" % (5 if ess == 1 else 4, "A" if faith < 2 else "B" if faith == 2 else "C")
    return "IS#EP%d" % (1 if faith < 2 else faith)
count = 0
for faith, rom, ess, party, bio in itertools.product(range(4), (0, 1, 2, 4), (0, 1), (True, False), (0, 1)):
    st = {("StartEndBios", "AR6200"): 1, ("IS#I2Bio", "GLOBAL"): bio, ("IS#Faith", "GLOBAL"): faith,
          ("IS#I2RomActive", "GLOBAL"): rom, ("PlayerChoseEssence", "GLOBAL"): ess, "party": party}
    hit = [n for n, c in parsed.items() if holds(c, st)]
    want = [expected(faith, rom, ess)] if party and bio == 0 else []
    count += 1
    if hit != want:
        fail("epilogue blocks at Faith %d RomActive %d Essence %d party %s Bio %d: %s, expected %s" % (faith, rom, ess, party, bio, hit, want))
# Each 2DA shows a text of the right range (6500-6599 in tob_epilogue.tra).
for n in parsed:
    t = open(os.path.join(ovr, n + ".2DA"), encoding="latin-1").read() if os.path.exists(os.path.join(ovr, n + ".2DA")) else ""
    if not re.search(r'^DEFAULT\s+71020\s+\d+', t, re.M): fail("%s.2DA has no DEFAULT row with a text" % n)
for b in bad: print("check: " + b)
sys.exit(1 if bad else 0)
PY
python3 -I "$WORK/epilogue-check.py" "$WORK/out/AR6200.baf" "$OVR" || FAILED=1
# Mutation run: the checker above mirrors the BAF's own logic, so prove it
# catches mistakes. Each mutant of the decompiled AR6200 (two epilogues
# swapped, a faith value off by one, an IS#I2Bio guard dropped, a block's
# romance test inverted) must fail it.
if [ -f "$WORK/out/AR6200.baf" ]; then
  python3 -I - "$WORK/out/AR6200.baf" "$WORK/mut" <<'PY' || FAILED=1
import os, re, sys
src, outd = sys.argv[1], sys.argv[2]
os.makedirs(outd, exist_ok=True)
t = open(src, encoding="latin-1").read()
def once(s, old, new):
    i = s.find(old)
    return None if i < 0 else s[:i] + new + s[i + len(old):]
muts = {
    "swap": t.replace('TextScreen("IS#EP4B")', '@@').replace('TextScreen("IS#EP4C")', 'TextScreen("IS#EP4B")').replace('@@', 'TextScreen("IS#EP4C")'),
    "faith": once(t, 'Global("IS#Faith","GLOBAL",2)', 'Global("IS#Faith","GLOBAL",3)'),
    "bio": once(t, 'Global("IS#I2Bio","GLOBAL",0)\n', ''),
    "romance": once(t, '!Global("IS#I2RomActive","GLOBAL",1)', 'Global("IS#I2RomActive","GLOBAL",1)'),
}
for k, v in muts.items():
    if v is None or v == t: print("check: epilogue mutant %s could not be made" % k); sys.exit(1)
    open(os.path.join(outd, k + ".baf"), "w", encoding="latin-1").write(v)
PY
  for m in swap faith bio romance; do
    if [ -f "$WORK/mut/$m.baf" ] && python3 -I "$WORK/epilogue-check.py" "$WORK/mut/$m.baf" "$OVR" >/dev/null 2>&1; then
      echo "check: the epilogue checker passes the $m mutant of AR6200"; FAILED=1
    fi
  done
fi

# --- Romance jokes (joke-gate.py) -------------------------------------------
python3 -I "$REPO_DIR/tools/tests/joke-gate.py" dlg "$WORK/out/IS#I25J.d" "$REPO_DIR/IS_Isolde/tra/english/bg2_jokes.tra" 1 || FAILED=1
python3 -I "$REPO_DIR/tools/tests/joke-gate.py" baf "$WORK/out/IS#I225.baf" tob || FAILED=1

# --- Elara-Isolde rivalry (rivals-gate.py): ToB freeze and the choice talk ---------
# Elara's ToB files exist only with her ToB component (ED#E25B.DLG is the test
# lib/tob.tpa uses); without it the rivalry is not compiled and nothing is checked.
if [ -f "$OVR/ED#E25B.DLG" ]; then
  for f in ED#E25J.DLG ED#E225.BCS; do
    [ -f "$OVR/$f" ] || { echo "check: override/$f missing"; FAILED=1; continue; }
    cp "$OVR/$f" "$WORK/out/"
    (cd "$WORK" && "$WEIDU" --use-lang en_US --out out --no-exit-pause "out/$f" >/dev/null 2>&1 </dev/null)
  done
  python3 -I "$REPO_DIR/tools/tests/rivals-gate.py" baf-tob "$WORK/out/IS#I225.baf" "$WORK/out/ED#E225.baf" || FAILED=1
  python3 -I "$REPO_DIR/tools/tests/rivals-gate.py" dlg-tob "$WORK/out/IS#I25J.d" "$WORK/out/ED#E25J.d" IS#I25J ED#E25J "$WORK/out/IS#I225.baf" || FAILED=1
  python3 -I "$REPO_DIR/tools/tests/rivals-gate.py" banter-tob "$WORK/out/IS#I25B.d" "$WORK/out/ED#E25B.d" || FAILED=1
  # The no-answer fallback and the epilogue blocks in the decompiled AR6200.
  python3 -I "$REPO_DIR/tools/tests/rivals-gate.py" ar6200 "$WORK/out/AR6200.baf" || FAILED=1
fi

# --- Life-arc counter IS#Arc: the ToB floor 50 in IS#I225.BCS only; the SoA
# floors (20-40) are in IS#I2.BCS, which this script's ToB copy also runs on EET.
. "$REPO_DIR/tools/tests/arc-gate.sh"
arc_floor "$WORK/out/IS#I225.baf" 50 || FAILED=1
for v in 10 20 30 40; do arc_no_set "$WORK/out/IS#I225.baf" $v || FAILED=1; done
arc_no_set "$WORK/out/IS#I2.baf" 50 || FAILED=1
# Stage 6 (tob/dlg/arc.d, tob_arc.tra @8500-@8799): three player banters in IS#I25B
# (IS#Arc 50-52, each raising by one, timer-gated), three companion banters in the
# companions' own ToB banter files (Keldorn, Edwin, Minsc: gate above 52, after
# she has stopped counting), a romance variant in the last one.
arc_min_gate "$WORK/out/IS#I25B.d" 50 || FAILED=1
arc_open_free "$WORK/out/IS#I25B.d" || FAILED=1
arc_player_states "$WORK/out/IS#I25B.d" 50 3 'IsValidForPartyDialogue("IS#I2")' 'See("IS#I2")' '!StateCheck("IS#I2",STATE_SLEEPING)' 'CombatCounter(0)' '!See([ENEMY])' 'RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")' || FAILED=1
arc_timer "$WORK/out/IS#I25B.d" 50 3 || FAILED=1
for f in BKELDO25 BEDWIN25 BMINSC25; do arc_min_gate "$WORK/out/$f.d" 50 || FAILED=1; done
(ACB_SOA=1; ACB_DV=IS#I2; export ACB_SOA ACB_DV; arc_companion_banters 52 "$WORK/out/BKELDO25.d" Keldorn 2 "$WORK/out/BEDWIN25.d" Edwin 1 "$WORK/out/BMINSC25.d" Minsc 3) || FAILED=1
arc_tob_text "$REPO_DIR/IS_Isolde/tra/english/tob_arc.tra" || FAILED=1
arc_tob_romance "$WORK/out/IS#I25B.d" || FAILED=1
arc_unique_globals "$WORK/out" || FAILED=1

exit $FAILED
