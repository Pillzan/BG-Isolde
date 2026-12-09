#!/bin/sh
# Structural checks of the installed EET component (3), run by check-install.sh
# while the mod is installed:
#
#   tools/tests/check-install.sh GAME_DIR tools/tests/eet-files.txt tools/tests/eet-checks.sh
#
# Decompiles from GAME_DIR/override into a temporary folder (the game folder is
# only read) and asserts the EET paths: NPC table rows in every campaign's
# table, the creatures' script name and voice, the BG1 shield, Final Mercy's
# restriction to IS#ISOL, that "IS#I2" and "ED#E2" are never used as a script
# name, the BG1 "_" dialogues, IMOEN2, the BG1 spawn in the script named by
# BG4800.ARE, ToB chapter numbers, and that every EXTERN into her join files
# resolves, the SoD rejoin blocks in BD0101/BD7100/BD3000 and IS#ISOLP's SoD
# states (sod-gate.sh), the SoD to SoA move (eet-soa-gate.py) and ToB (eet-tob-gate.py). Exit 0 = pass; otherwise prints "check: <reason>" lines and exits 1.
# With IS_CHECK_KEEP=DIR the decompiled files are copied to DIR for review.
#
# EET_end state is read from WeiDU.log, never assumed: when EET_end is installed
# after IS_Isolde it has merged the join files of each row key into the SoA one
# (IS#I2J), so the BGDIALOG and 25DIALOG join columns are IS#I2J then. BDDIALOG's
# and PDIALOG's are IS#I2J either way.
set -u

REPO_DIR=$(cd "$(dirname "$0")/../.." && pwd)
GAME_DIR=${1:-}
[ -f "$GAME_DIR/chitin.key" ] || { echo "Usage: $0 GAME_DIR" >&2; exit 2; }
[ -f "$GAME_DIR/EET/EET.tp2" ] || { echo "check: $GAME_DIR is not an EET game (no EET/EET.tp2)"; exit 1; }
WEIDU="$REPO_DIR/tools/weidu/weidu"
OV="$GAME_DIR/override"
FILES_LIST="$REPO_DIR/tools/tests/eet-files.txt"

FAILED=0
fail() { echo "check: $1"; FAILED=1; }

# --- WeiDU.log: IS_Isolde component 3, and where EET_end stands ---------------
LOG="$GAME_DIR/WeiDU.log"
ISOLDE_LINE=$(grep -ni '^~IS_ISOLDE/IS_ISOLDE.TP2~ #[0-9]* #3 ' "$LOG" | head -1 | cut -d: -f1)
EETEND_LINE=$(grep -ni '^~EET_END/EET_END.TP2~' "$LOG" | tail -1 | cut -d: -f1)
[ -n "$ISOLDE_LINE" ] || { echo "check: WeiDU.log has no IS_Isolde component 3"; exit 1; }
EETEND_AFTER=0
if [ -n "$EETEND_LINE" ] && [ "$EETEND_LINE" -gt "$ISOLDE_LINE" ]; then EETEND_AFTER=1; fi
echo "eet-checks: EET_end installed after IS_Isolde: $EETEND_AFTER"

# --- NPC tables (row key IS#ISOL; no IS#I2 row anywhere) -----------------------
if [ "$EETEND_AFTER" = 1 ]; then J1=IS#I2J; J25=IS#I2J; else J1=IS#ISOLJ; J25=IS#I25J; fi
python3 -I - "$OV" "$J1" "$J25" <<'PYEOF' || FAILED=1
import sys, os
ov, j1, j25 = sys.argv[1:4]
want = {
    "BGDIALOG": ["IS#ISOLP", j1, "IS#ISOLD"],
    # SoD's join file is IS#I2J before and after EET_end (lib/eet.tpa).
    "BDDIALOG": ["IS#ISOLP", "IS#I2J", "IS#ISOLD"],
    "PDIALOG":  ["IS#I2P", "IS#I2J", "IS#I2D"],
    "25DIALOG": ["IS#I25P", j25, "IS#I2D"],
    "BGBANTER": ["IS#ISOLB"],
    "BDBANTER": ["IS#ISOLB"],
    "INTERDIA": ["IS#I2B"],
    "25BANTER": ["IS#I25B"],
}
bad = 0
for t, cols in want.items():
    p = os.path.join(ov, t + ".2DA")
    if not os.path.exists(p):
        print(f"check: override/{t}.2DA missing"); bad = 1; continue
    rows = [l.split() for l in open(p, encoding="latin-1").read().splitlines()[3:]]
    mine = [r for r in rows if r and r[0].upper() == "IS#ISOL"]
    i2 = [r for r in rows if r and r[0].upper() == "IS#I2"]
    if i2:
        print(f"check: {t}.2DA has an IS#I2 row: {' '.join(i2[0])}"); bad = 1
    if len(mine) != 1:
        print(f"check: {t}.2DA has {len(mine)} IS#ISOL rows (want 1)"); bad = 1; continue
    got = [c.upper() for c in mine[0][1:]]
    extra = got[len(cols):]
    if got[:len(cols)] != cols or any(c != "***" for c in extra):
        print(f"check: {t}.2DA row is '{' '.join(mine[0])}', want 'IS#ISOL {' '.join(cols)}' (rest ***)"); bad = 1
sys.exit(bad)
PYEOF

# --- Creatures: script name, voice, BG1 shield (SHLD03A) ---------------------
# BG1 Isolde has the BG1 column BGFEML7 (FEMALE7 on BG:EE, rewritten by
# lib/platform.tpa); her SoA and ToB creatures keep BG2's FEMALE1 (is_bg2_voice).
python3 -I - "$OV" <<'PYEOF' || FAILED=1
import sys, os, glob, struct
ov = sys.argv[1]
bad = 0
def cre(name):
    with open(os.path.join(ov, name), "rb") as f: return f.read()
def cstr(d, off, n): return d[off:off+n].split(b"\0", 1)[0].decode("latin-1")
lines = open(os.path.join(ov, "CHARSND.2DA"), encoding="latin-1").read().splitlines()
hdr = [h.upper() for h in lines[2].split()]
for v in ("BGFEML7", "FEMALE1"):
    if v not in hdr:
        print(f"check: CHARSND.2DA has no {v} column"); sys.exit(1)
for name, voice in (("IS#ISOL.CRE", "BGFEML7"), ("IS#I2.CRE", "FEMALE1"), ("IS#I2T.CRE", "FEMALE1")):
    col = hdr.index(voice) + 1
    d = cre(name)
    if cstr(d, 0x280, 32).upper() != "IS#ISOL":
        print(f"check: {name} script name is '{cstr(d, 0x280, 32)}', want IS#ISOL"); bad = 1
    checked = 0
    for l in lines[3:]:
        r = l.split()
        # Slot 74 (0x1cc) is the biography strref, not a sound.
        if len(r) <= col or not r[0].isdigit() or int(r[0]) >= 100 or int(r[0]) == 74: continue
        want = int(r[col]); got = struct.unpack_from("<i", d, 0xa4 + int(r[0]) * 4)[0]
        checked += 1
        if got != want:
            print(f"check: {name} sound slot {r[0]} is {got}, want {voice} {want}"); bad = 1
    if checked == 0:
        print(f"check: no CHARSND.2DA slot compared for {name} ({voice})"); bad = 1
for p in glob.glob(os.path.join(ov, "IS#*.CRE")):
    d = open(p, "rb").read()
    if cstr(d, 0x280, 32).upper() == "IS#I2":
        print(f"check: {os.path.basename(p)} uses script name IS#I2"); bad = 1
# Items: the BG1 Medium Shield SHLD03A, not BG2's SHLD03.
d = cre("IS#ISOL.CRE")
off, cnt = struct.unpack_from("<II", d, 0x2bc)
items = [cstr(d, off + i * 0x14, 8).upper() for i in range(cnt)]
if "SHLD03A" not in items or "SHLD03" in items:
    print(f"check: IS#ISOL.CRE items {items}: want SHLD03A and no SHLD03"); bad = 1
# Final Mercy: opcode 319 (script name) restricted to IS#ISOL, in every copy.
for n in ("IS#MERCY", "IS#MERC2", "IS#MERC3", "IS#MERC5"):
    d = open(os.path.join(ov, n + ".ITM"), "rb").read()
    off, = struct.unpack_from("<I", d, 0x6a)
    hdr_off, hdr_cnt = struct.unpack_from("<I", d, 0x64)[0], struct.unpack_from("<H", d, 0x68)[0]
    total = struct.unpack_from("<H", d, 0x70)[0]
    for h in range(hdr_cnt):
        total += struct.unpack_from("<H", d, hdr_off + h * 0x38 + 0x1e)[0]
    owners = []
    for i in range(total):
        o = off + i * 0x30
        op, = struct.unpack_from("<H", d, o)
        if op == 319:
            owners.append(cstr(d, o + 0x14, 8).upper())
    if owners != ["IS#ISOL"]:
        print(f"check: {n}.ITM opcode 319 owners are {owners}, want ['IS#ISOL']"); bad = 1
sys.exit(bad)
PYEOF

# --- Decompile the mod's and the patched vanilla BCS/DLG ----------------------
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
for x in chitin.key data lang; do ln -s "$GAME_DIR/$x" "$WORK/$x"; done
mkdir "$WORK/out"
PATCHED=$(sed -n 's/^# patched: *//p' "$FILES_LIST" | grep -iE '\.(BCS|DLG)$')
# EET_end recompiles files with lower-case extensions (IS#I2.dlg), so copy by
# case-insensitive name and give every copy an upper-case name.
copy_up() { # SOURCE-PATH -> out/NAME in upper case
  cp "$1" "$WORK/out/$(basename "$1" | tr '[:lower:]' '[:upper:]')"
}
find "$OV" -maxdepth 1 -type f \( -iname 'IS#*.BCS' -o -iname 'IS#*.DLG' \) | while read -r f; do copy_up "$f"; done
for f in $PATCHED; do
  g=$(find "$OV" -maxdepth 1 -type f -iname "$f" | head -1)
  [ -n "$g" ] && copy_up "$g" || fail "override/$f missing"
done
# EET's ToB start, which the mod does not patch: checked to never name her.
for f in AR4000.BCS; do
  g=$(find "$OV" -maxdepth 1 -type f -iname "$f" | head -1)
  [ -n "$g" ] && copy_up "$g" || fail "override/$f missing"
done
# BG4800's area script, named in the ARE header (0x94) as lib/shared.tpa reads it.
SPAWN_SCRIPT=$(python3 -I -c '
import sys; d = open(sys.argv[1], "rb").read()
print(d[0x94:0x9c].split(b"\0", 1)[0].decode("latin-1").upper())' "$OV/BG4800.ARE" 2>/dev/null)
[ -n "$SPAWN_SCRIPT" ] || fail "could not read the area script name of override/BG4800.ARE (or the ARE is not in override)"
# Companion files her SoD banters CHAIN into (where they exist): the SoD names,
# EET_end's merged BG1 names, and the banter files of Dorn, Neera, Corwin and
# Glint, and the join files of SoD's own companions.
for n in BDDORNB BDNEERAB BDCORWIB BDGLINTB BDCORWIJ BDGLINTJ BDVOGHIJ BDMKHIIJ BDRASAAJ BDBAELOJ BDMINSCJ BDDORNJ BDNEERAJ DORNJ NEERAJ RASAADJ BAELOTHJ MINSCJ JAHEIRAJ BDORN_ BNEERA_; do
  g=$(find "$OV" -maxdepth 1 -type f -iname "$n.DLG" | head -1)
  [ -n "$g" ] && copy_up "$g"
done
# Elara's ToB files the rivalry checks read (rivals-gate.py): her ToB script and
# join file, which EET_end merges into ED#E2J.
for n in ED#E225.BCS ED#E25J.DLG ED#E2J.DLG ED#E25B.DLG; do
  g=$(find "$OV" -maxdepth 1 -type f -iname "$n" | head -1)
  [ -n "$g" ] && copy_up "$g"
done
(cd "$WORK" && ls out | sed 's|^|out/|' | tr '\n' '\0' |
  xargs -0 "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom --out out >"$WORK/decompile.log" 2>&1)
for f in "$WORK"/out/*.BCS "$WORK"/out/*.DLG; do
  b=$(basename "$f"); s="${b%.*}"
  # An empty script (the dream scripts) decompiles to an empty .baf.
  case "$b" in *.BCS) d="$WORK/out/$s.baf"; t=-e ;; *) d="$WORK/out/$s.d"; t=-s ;; esac
  [ $t "$d" ] || { fail "could not decompile $b"; DECOMP_BAD=1; }
done
[ -z "${DECOMP_BAD:-}" ] || tail -5 "$WORK/decompile.log"
if [ -n "${IS_CHECK_KEEP:-}" ]; then
  mkdir -p "$IS_CHECK_KEEP" && cp "$WORK"/out/*.baf "$WORK"/out/*.d "$IS_CHECK_KEEP"/
fi
O="$WORK/out"

# --- "IS#I2" and "ED#E2" only as a resource name ---------------------------------
# Allowed: ChangeAIScript("IS#I2", SetDialog(ue)("IS#I2", CreateCreature("IS#I2"
# (the SoA creature file); never as a script name in a trigger or an action
# override. Elara's script name is ED#ELARA on EET: "ED#E2" is only ever a
# resource name there too.
for f in "$O"/*.baf "$O"/*.d; do
  for nm in 'IS#I2' 'ED#E2'; do
    hits=$(perl -pe 's/(ChangeAIScript|SetDialog(?:ue)?|CreateCreature)\("'"$nm"'"//gi' "$f" | grep -ci '"'"$nm"'"')
    [ "$hits" = 0 ] || fail "$(basename "$f") uses \"$nm\" as a script name ($hits lines)"
  done
done

. "$REPO_DIR/tools/tests/chapter-gate.sh"
. "$REPO_DIR/tools/tests/sod-gate.sh"
. "$REPO_DIR/tools/tests/arc-gate.sh"

# --- BG1 paths ------------------------------------------------------------------
has() { /usr/bin/grep -qiF "$2" "$1" 2>/dev/null || fail "$3"; }
hasnot() { ! /usr/bin/grep -qiF "$2" "$1" 2>/dev/null || fail "$3"; }
# Spawn block in BG4800's script (the Nashkel graveyard).
if [ -n "$SPAWN_SCRIPT" ]; then
  /usr/bin/awk '
    /^IF/ { a = b = 0 }
    index($0, "Global(\"IS#Spawned\",\"GLOBAL\",0)") { a = 1 }
    index($0, "CreateCreature(\"IS#ISOL\"") { b = 1 }
    /^END/ { if (a && b) found = 1 }
    END { exit !found }' "$O/$SPAWN_SCRIPT.baf" 2>/dev/null || fail "$SPAWN_SCRIPT.BCS (BG4800's script) has no spawn block"
fi
# The BG1 "_" dialogue gets the BG1 interjection.
has "$O/NEB_.d" "IS#INeb" "NEB_.DLG has no Isolde interjection"
# Imoen's BG1 script name.
has "$O/IS#ISOLB.d" "IsValidForPartyDialogue(\"IMOEN2\")" "IS#ISOLB.DLG does not use IMOEN2"
hasnot "$O/IS#ISOLB.d" "IsValidForPartyDialogue(\"Imoen\")" "IS#ISOLB.DLG still uses Imoen"
# BG1 areas: Candlekeep is BG26xx in the dismissal dialogue, never AR26xx.
cat "$O"/IS#ISOL*.d > "$WORK/isol.d"
has "$WORK/isol.d" "AreaCheck(\"BG2600\")" "IS#ISOL*.DLG have no BG2600 (Candlekeep) check"
hasnot "$WORK/isol.d" "AreaCheck(\"AR26" "IS#ISOL*.DLG check AR26xx instead of BG26xx"

# --- BG1 content closes after chapter 7 (the party can return to BG1 areas) ----
gate_all "$O" "$O/$SPAWN_SCRIPT.baf" "$O/BASSIL.d" "$O/BRAGE.d" "$O/MULAHE.d" "$O/KORAX.d" "$O/ULCAST.d" "$O/DAVAEO.d" "$O/NEB_.d" "$O/SAREVO.d" "$O/NIMBUL.d" "$O/WINSKI.d" "$O/GORION3.d" "$O/ANGELO.d" "$O/ENDER.d" "$O/CYTHAN.d" "$O/PRISM.d" "$O/DELTAN2.d" "$O/ARKION.d" "$O/MUTAMI.d"
gate_ict_actions "$O" "$J1"
gate_korax "$O" "$J1"
# Her BG1 talk states: in IS#ISOLJ, which EET_end merges into IS#I2J.
gate_talk_states "$O/$J1.d"
gate_flirt "$O/$J1.d"
gate_talk9 "$O/IS#ISOL.baf" "$O/$J1.d"
# Her eight new talks with the player (IS#TalkB, bg1/dlg/talks_group.d).
python3 -I "$REPO_DIR/tools/tests/group-gate.py" "$O" "$J1" || FAILED=1
# The eight story scenes with Elara (IS#Story, bg1/dlg/story.d); BG1 areas are BG<nnnn>.
python3 -I "$REPO_DIR/tools/tests/story-gate.py" "$O" "$J1" BG || FAILED=1
# Her four place dialogues (IS#WD, bg1/dlg/places.d).
python3 -I "$REPO_DIR/tools/tests/world-gate.py" "$O" "$J1" BG || FAILED=1
gate_destroy "$O/IS#ISOL.baf"
gate_banters 12 "$O/IS#ISOLB.d" "$O/BIMOEN.d" "$O/BXZAR.d" "$O/BJAHEI.d" "$O/BVICON.d" "$O/ED#ELARB.d"
gate_elara_bt "$O/IS#BTLDR.d" "$O/$J1.d"
# The Candlekeep relocation (relocate.baf) exists only when she starts in
# Candlekeep: check its source.
for g in "$CH8" "$SOD0"; do
  grep -qF "$g" "$REPO_DIR/IS_Isolde/bg1/baf/relocate.baf" || fail "bg1/baf/relocate.baf lacks $g"
done

# --- SoD rejoin and dismissal (lib/sod.tpa) -----------------------------------
sod_move_block "$O/BD0101.baf" BD0101 'Global("IS#SoDMoved","GLOBAL",0)' 1
sod_move_block "$O/BD7100.baf" BD7100 'GlobalLT("IS#SoDMoved","GLOBAL",3)' 3
sod_move_block "$O/BD3000.baf" BD3000 'GlobalLT("IS#SoDMoved","GLOBAL",4)' 4
sod_dialogue "$O/IS#ISOLP.d"
sod_flirt "$O/IS#ISOLP.d" "$O/IS#I2J.d" "$O/IS#ISOL.baf"

# --- ToB on EET (lib/tob.tpa, lib/eet.tpa): Fate Spirit, AR4500, IS#I225 -------
python3 -I "$REPO_DIR/tools/tests/eet-tob-gate.py" "$O" "$EETEND_AFTER" || FAILED=1

# --- ToB chapters: vanilla 9 is 21 on EET -----------------------------------------
has "$O/IS#I225.baf" "GlobalGT(\"Chapter\",\"GLOBAL\",21)" "IS#I225.BCS has no chapter 21 check"
hasnot "$O/IS#I225.baf" "GlobalGT(\"Chapter\",\"GLOBAL\",9)" "IS#I225.BCS still uses chapter 9"

# --- SoD banters and interjections (lib/sod.tpa) ---------------------------------
# Her SoD join file is IS#I2J before and after EET_end (lib/eet.tpa). The
# companions' own files differ with EET_end: before it BDDORNJ, after it
# EET_end has merged them into DORNJ, so both names are decompiled where they
# exist (the checks look for the lines by their text, wherever they ended up).
ELARA=0; [ -f "$O/ED#ELARB.d" ] && ELARA=1
# Elara's SoD join file on EET is ED#E2J (patched, so decompiled above).
sod_interjections "$O" IS#I2J "$([ "$ELARA" = 1 ] && echo ED#E2J)"
sod_banters "$O" "$ELARA" eet
# Life arc stage 2 (SoD): two player banters, IS#Arc 10-11, and one with Jaheira
# (EET's SoD join file for her is JAHEIRAJ).
arc_player_states "$O/IS#ISOLB.d" 10 2 'IsValidForPartyDialogue("IS#ISOL")' 'See("IS#ISOL")' '!StateCheck("IS#ISOL",STATE_SLEEPING)' 'CombatCounter(0)' '!See([ENEMY])' 'GlobalGT("CHAPTER","GLOBAL",7)' 'GlobalLT("CHAPTER","GLOBAL",13)' 'RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")' || FAILED=1
(AS_BASE=10; export AS_BASE; arc_spacing "$O/IS#ISOLB.d" 9) || FAILED=1
(ACB_SOD=1; ACB_HOST=1; ACB_QUIET=1; export ACB_SOD ACB_HOST ACB_QUIET; arc_companion_banters 9 "$O/IS#ISOLB.d" Jaheira 1) || FAILED=1
sod_arc_jaheira "$O" JAHEIRAJ

# --- Every transfer in the decompiled dialogues resolves -------------------------
# EXTERN ~FILE~ STATE (also the "+ cond + @n EXTERN" form) and GOTO STATE must
# name a state of the decompiled FILE; the states are collected into a set, so
# gaps in the numbering do not hide a missing one. With EET_end installed every
# transfer into her join files points into IS#I2J.
sod_dangling "$O"

# --- SoA remembers the BG1 flirt ------------------------------------------------
python3 -I "$REPO_DIR/tools/tests/soa-flirt-gate.py" talk1 "$O/IS#I2J.d" || FAILED=1
python3 -I "$REPO_DIR/tools/tests/soa-flirt-gate.py" reunion "$O/IS#I2.d" || FAILED=1

# --- Romance jokes (joke-gate.py): both campaigns ------------------------------
# EET_end merges IS#I25J into IS#I2J, so each joke is then there twice.
JOKES="$REPO_DIR/IS_Isolde/tra/english/bg2_jokes.tra"
if [ "$EETEND_AFTER" = 1 ]; then
  python3 -I "$REPO_DIR/tools/tests/joke-gate.py" dlg "$O/IS#I2J.d" "$JOKES" 2 || FAILED=1
else
  for f in IS#I2J IS#I25J; do
    python3 -I "$REPO_DIR/tools/tests/joke-gate.py" dlg "$O/$f.d" "$JOKES" 1 || FAILED=1
  done
fi
python3 -I "$REPO_DIR/tools/tests/joke-gate.py" baf "$O/IS#I2.baf" soa || FAILED=1
python3 -I "$REPO_DIR/tools/tests/joke-gate.py" baf "$O/IS#I225.baf" tob || FAILED=1

# --- Elara-Isolde rivalry (rivals-gate.py) --------------------------------------
python3 -I "$REPO_DIR/tools/tests/rivals-gate.py" dlg-soa "$O/IS#I2B.d" "$O/ED#E2B.d" || FAILED=1
# The SoA interjections IS#I2I9-29: main plot and side quests (their DLGs are in eet-files.txt).
python3 -I "$REPO_DIR/tools/tests/soa-ict-gate.py" "$O" "$REPO_DIR/IS_Isolde/tra/english/bg2_interjections.tra" || FAILED=1
# The ToB interjections IS#I25I1-10 (tob/dlg/interjections.d): their lines are states
# of her ToB join file ($J25: IS#I25J, or IS#I2J once EET_end has merged it).
python3 -I "$REPO_DIR/tools/tests/tob-ict-gate.py" "$O" "$REPO_DIR/IS_Isolde/tra/english/tob_interjections.tra" "$J25" || FAILED=1
# ToB: the freeze and the choice talk. Her ToB join file is IS#I25J (Elara's
# ED#E25J) until EET_end merges it into IS#I2J (ED#E2J).
python3 -I "$REPO_DIR/tools/tests/rivals-gate.py" baf-tob "$O/IS#I225.baf" "$O/ED#E225.baf" || FAILED=1
if [ "$EETEND_AFTER" = 1 ]; then
  python3 -I "$REPO_DIR/tools/tests/rivals-gate.py" dlg-tob "$O/IS#I2J.d" "$O/ED#E2J.d" IS#I2J ED#E2J "$O/IS#I225.baf" || FAILED=1
else
  python3 -I "$REPO_DIR/tools/tests/rivals-gate.py" dlg-tob "$O/IS#I25J.d" "$O/ED#E25J.d" IS#I25J ED#E25J "$O/IS#I225.baf" || FAILED=1
fi
# The ToB banters stay in IS#I25B and ED#E25B (EET_end leaves them alone).
python3 -I "$REPO_DIR/tools/tests/rivals-gate.py" banter-tob "$O/IS#I25B.d" "$O/ED#E25B.d" || FAILED=1
# The no-answer fallback above both mods' epilogue blocks in AR6200.
python3 -I "$REPO_DIR/tools/tests/rivals-gate.py" ar6200 "$O/AR6200.baf" || FAILED=1

# --- SoD to SoA (lib/eet.tpa): AR0800 spawn, arrest, K#TELBGT, reunion ----------
python3 -I "$REPO_DIR/tools/tests/eet-soa-gate.py" "$O" || FAILED=1

# --- Life-arc counter IS#Arc: floors 20/30/40 in IS#I2 (chapters +12), 50 in
# IS#I225 only, 10 in the three SoD area scripts ---
. "$REPO_DIR/tools/tests/arc-gate.sh"
# Life arc stage 1 (BG1 half of the EET install): her four player banters and the
# four companion banters; Minsc's BG1 file is BMINSC_ on EET.
arc_min_gate "$O/IS#ISOLB.d" 0 || FAILED=1
arc_player_states "$O/IS#ISOLB.d" 0 4 'IsValidForPartyDialogue("IS#ISOL")' 'See("IS#ISOL")' '!StateCheck("IS#ISOL",STATE_SLEEPING)' 'CombatCounter(0)' '!See([ENEMY])' "$CH8" "$SOD0" || FAILED=1
arc_spacing "$O/IS#ISOLB.d" 1 2 4 || FAILED=1
arc_open_free "$O/IS#ISOLB.d" || FAILED=1
arc_companion_banters -1 "$O/BKHALI.d" Khalid 1 "$O/BMINSC_.d" Minsc 1 "$O/BDYNAH.d" Dynaheir 1 "$O/BAJANT.d" Ajantis 1 || FAILED=1
arc_floor "$O/IS#I2.baf" 20 'GlobalGT("Chapter","GLOBAL",13)' || FAILED=1
arc_floor "$O/IS#I2.baf" 30 'GlobalGT("Chapter","GLOBAL",15)' 'GlobalGT("IS#Arc","GLOBAL",22)' || FAILED=1
arc_floor "$O/IS#I2.baf" 40 'GlobalGT("Chapter","GLOBAL",17)' 'GlobalGT("IS#Arc","GLOBAL",31)' || FAILED=1
arc_floor "$O/IS#I225.baf" 50 || FAILED=1
arc_no_set "$O/IS#I2.baf" 50 || FAILED=1
for v in 20 30 40; do arc_no_set "$O/IS#I225.baf" $v || FAILED=1; done
arc_floor "$O/BD0101.baf" 10 'BeenInParty("IS#ISOL")' || FAILED=1
arc_floor "$O/BD7100.baf" 10 'BeenInParty("IS#ISOL")' || FAILED=1
arc_floor "$O/BD3000.baf" 10 'BeenInParty("IS#ISOL")' || FAILED=1

# Life arc stages 3-4 (SoA half of the EET install; her script name is IS#ISOL):
# see bg2-checks.sh. Valygar, Nalia, Cernd and Mazzy are decompiled with the other patched files.
arc_min_gate "$O/IS#I2B.d" 20 || FAILED=1
arc_open_free "$O/IS#I2B.d" || FAILED=1
arc_player_states "$O/IS#I2B.d" 20 3 'IsValidForPartyDialogue("IS#ISOL")' 'See("IS#ISOL")' '!StateCheck("IS#ISOL",STATE_SLEEPING)' 'CombatCounter(0)' '!See([ENEMY])' 'RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")' || FAILED=1
arc_player_states "$O/IS#I2B.d" 30 2 'IsValidForPartyDialogue("IS#ISOL")' 'See("IS#ISOL")' '!StateCheck("IS#ISOL",STATE_SLEEPING)' 'CombatCounter(0)' '!See([ENEMY])' 'RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")' || FAILED=1
arc_timer "$O/IS#I2B.d" 20 3 || FAILED=1
arc_timer "$O/IS#I2B.d" 30 2 || FAILED=1
arc_player_states "$O/IS#I2B.d" 40 2 'IsValidForPartyDialogue("IS#ISOL")' 'See("IS#ISOL")' '!StateCheck("IS#ISOL",STATE_SLEEPING)' 'CombatCounter(0)' '!See([ENEMY])' 'RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")' || FAILED=1
arc_timer "$O/IS#I2B.d" 40 2 || FAILED=1
for f in BKELDOR BVALYGA BNALIA BANOMEN BCERND BMAZZY BHAERDA BJAN BMINSC BAERIE; do arc_min_gate "$O/$f.d" 20 || FAILED=1; done
(ACB_SOA=1; export ACB_SOA; arc_companion_banters 39 "$O/BHAERDA.d" Haerdalis 1 "$O/BJAN.d" Jan 1 "$O/BMINSC.d" Minsc 2 "$O/BVALYGA.d" Valygar 2 "$O/BAERIE.d" Aerie 1) || FAILED=1
(ACB_SOA=1; export ACB_SOA; arc_companion_banters 19 "$O/BKELDOR.d" Keldorn 1 "$O/BVALYGA.d" Valygar 1 "$O/BNALIA.d" Nalia 1) || FAILED=1
(ACB_SOA=1; export ACB_SOA; arc_companion_banters 29 "$O/BANOMEN.d" Anomen 1 "$O/BCERND.d" Cernd 1 "$O/BMAZZY.d" Mazzy 1) || FAILED=1
arc_soa_text "$REPO_DIR/IS_Isolde/tra/english/bg2_arc.tra" || FAILED=1
# Life arc stage 6 (ToB half of the EET install): her banters stay in IS#I25B, the
# companions' ToB banter files are patched in place (BKELDO25, BEDWIN25, BMINSC25).
arc_min_gate "$O/IS#I25B.d" 50 || FAILED=1
arc_open_free "$O/IS#I25B.d" || FAILED=1
arc_player_states "$O/IS#I25B.d" 50 3 'IsValidForPartyDialogue("IS#ISOL")' 'See("IS#ISOL")' '!StateCheck("IS#ISOL",STATE_SLEEPING)' 'CombatCounter(0)' '!See([ENEMY])' 'RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")' || FAILED=1
arc_timer "$O/IS#I25B.d" 50 3 || FAILED=1
for f in BKELDO25 BEDWIN25 BMINSC25; do arc_min_gate "$O/$f.d" 50 || FAILED=1; done
(ACB_SOA=1; export ACB_SOA; arc_companion_banters 52 "$O/BKELDO25.d" Keldorn 2 "$O/BEDWIN25.d" Edwin 1 "$O/BMINSC25.d" Minsc 3) || FAILED=1
arc_tob_text "$REPO_DIR/IS_Isolde/tra/english/tob_arc.tra" || FAILED=1
arc_tob_romance "$O/IS#I25B.d" || FAILED=1
arc_unique_globals "$O" || FAILED=1
# Elara banters 9 (Isolde opens) and 10 (Elara opens) of the IS#I2BElara track:
# never while both romances with the player are active.
for pair in "IS#I2B 8" "ED#E2B 9"; do
  set -- $pair
  /usr/bin/perl -0777 -e '
    local $/; my $t = <STDIN>; my $v = $ARGV[0]; my @m;
    while ($t =~ /^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN\b/mg) { my $x = $1; push @m, $x if $x =~ /(?<!!)Global\("IS#I2BElara","GLOBAL",$v\)/ }
    exit 1 unless @m == 1 && $m[0] =~ /OR\(2\)/ && index($m[0], q{!Global("IS#I2RomActive","GLOBAL",1)}) >= 0 && index($m[0], q{!Global("ED#E2RomActive","GLOBAL",1)}) >= 0' "$2" < "$O/$1.d" ||
    { echo "check: Elara banter $(($2 + 1)) ($1): not exactly one opening state gated off while both romances are active"; FAILED=1; }
done

# BG1 interjections never make her run the speaker's actions (Enemy(), LOCALS...),
# and I_C_T2 sits only on states whose transitions share their actions.
python3 -I "$REPO_DIR/tools/tests/ict-actions-check.py" "$O" "$REPO_DIR/IS_Isolde/bg1/dlg/interjections.d" IS#ISOLJ,IS#I2J || FAILED=1

[ "$FAILED" = 0 ] && echo "eet-checks: all checks passed"
exit $FAILED
