# Sourced by bg1-checks.sh and eet-checks.sh (not run on its own).
#
# BG1-only content must stop after chapter 7: on EET the party can return to BG1
# areas in SoD, SoA and ToB. Every talk raise block and talk start block of
# Isolde's script, every block of "The Body Trade" in it (quest, creature
# creation and talk start), Corlen's talk-start blocks, her spawn block (and
# the Candlekeep relocation block, if installed), the BG1 I_C_T transitions
# and her BG1 banters must carry GlobalLT("CHAPTER","GLOBAL",8) and
# Global("SOD_fromimport","GLOBAL",0): SoD begins in chapter 7, and BDSODTRN
# sets SOD_fromimport 1 (BG:EE with SoD and EET).
#
# Needs the caller's fail() and decompiled .baf and .d files.

CH8='GlobalLT("CHAPTER","GLOBAL",8)'
SOD0='Global("SOD_fromimport","GLOBAL",0)'

# gate_blocks FILE.baf TEXT LABEL: every IF..END block of FILE that contains
# TEXT (case-insensitive) must contain both gates; at least one must match.
# The one SoD block of IS#ISOL.BCS, the follow-up to the BG1 flirt (IS#SoDFlirt
# with CHAPTER above 7), is not BG1 content; sod-gate.sh sod_flirt checks it.
SOD_TALK='Global("IS#SoDFlirt","GLOBAL",0)'
gate_blocks() {
  [ -f "$1" ] || { fail "$3: $1 was not decompiled"; return; }
  r=$(/usr/bin/awk -v re="$2" -v g1="$CH8" -v g2="$SOD0" -v sod="$SOD_TALK" '
    function done_block() {
      if (inblk && index(tolower(blk), tolower(re)) > 0 &&
          !(index(blk, sod) > 0 && index(blk, "GlobalGT(\"CHAPTER\",\"GLOBAL\",7)") > 0)) {
        n++
        if (index(tolower(blk), tolower(g1)) == 0 || index(tolower(blk), tolower(g2)) == 0) bad++
      }
      inblk = 0; blk = ""
    }
    /^IF/ { done_block(); inblk = 1 }
    inblk { blk = blk $0 "\n" }
    /^END/ { done_block() }
    END { printf "%d %d\n", n, bad }' "$1")
  n=${r% *}; bad=${r#* }
  [ "$n" -gt 0 ] || fail "$3: no block contains $2 (nothing to check)"
  [ "$bad" = 0 ] || fail "$3: $bad of $n blocks lack $CH8 or $SOD0"
}

# gate_ict_transitions N REGEX FILE...: the vanilla (or her own) transition
# that holds an I_C_T trigger. N of them, whose global matches REGEX, must be
# found, each with both gates.
gate_ict_transitions() {
  n_want=$1; re=$2; shift 2
  r=$(perl -0777 -e '
    my $re = shift;
    for my $f (@ARGV) { open my $h, "<", $f or next; local $/; my $x = <$h>;
      while ($x =~ /IF ~([^~]*)~\s*THEN DO ~SetGlobal\("($re)","GLOBAL",1\)/gi) {
        my ($t, $g) = ($1, lc $2); $seen{$g} = 1;
        $bad{$g} = 1 unless $t =~ /GlobalLT\("CHAPTER","GLOBAL",8\)/i && $t =~ /Global\("SOD_fromimport","GLOBAL",0\)/i;
      } }
    print scalar(keys %seen), " ", join(",", sort keys %bad), "\n"' "$re" "$@" 2>&1)
  n=${r%% *}; bad=${r#* }
  [ "$n" = "$n_want" ] || fail "I_C_T $re: found $n of $n_want transitions"
  [ -z "$bad" ] || fail "I_C_T transitions without $CH8 and $SOD0: $bad"
}

# gate_all OUTDIR SPAWN_BAF ICT_FILE...: the script blocks and the BG1
# interjections. OUTDIR holds IS#ISOL.baf, IS#BTLDR.baf and the decompiled
# dialogues; ICT_FILE are the decompiled interjected BG1 dialogues.
gate_all() {
  gate_blocks "$1/IS#ISOL.baf" 'IncrementGlobal("IS#Talk"' "IS#ISOL.BCS talk raise"
  gate_blocks "$1/IS#ISOL.baf" 'StartDialog' "IS#ISOL.BCS talk start (friendship and quest)"
  gate_blocks "$1/IS#ISOL.baf" 'IS#BT' "IS#ISOL.BCS Body Trade blocks"
  gate_blocks "$1/IS#BTLDR.baf" 'StartDialog' "IS#BTLDR.BCS talk start"
  gate_blocks "$2" 'CreateCreature("IS#ISOL"' "Isolde spawn block"
  shift 2
  gate_ict_transitions 19 'IS#I(Bassilus|Brage|Mulahey|Korax|Ulcaster|Davaeorn|Neb|Sarevok|Nimbul|Winski|Gorion|Angelo|Ender|Cythan|Prism|Eltan|Arkion|Arkion4|Mutamin)' "$@"
}

# gate_ict_actions OUTDIR JOIN: the main-story interjections must not move any
# vanilla action to Isolde. JOIN is the join file that holds her lines (IS#ISOLJ,
# or IS#I2J after EET_end). For each of the eight dialogues, the state of JOIN
# that its interjection transition leads to has no transition with an action.
# The one exception is Duke Eltan: her line is in DELTAN2 state 1 (the Harbor
# Master's building), whose only action sets the global EltanMove, harmless
# whoever runs it. So plain I_C_T: her state must set EltanMove 2 and nothing
# else, and the vanilla transition of state 1 still sets it too. DELTAN2 state 0
# (the rescue: items, journal, DestroySelf()) must be untouched, with its two
# vanilla transitions and no added one.
#
# One more transition is allowed in her states: Elara's own interjection. When
# Elara (v0.10 and later) is installed first, she has an I_C_T on the same
# vanilla state (WINSKI, ANGELO, ENDER, CYTHAN, PRISM and DELTAN2, her
# ED#ElaraI<Name> globals), so the state already holds her transition when
# Isolde's I_C_T copies the state's transitions into her own state. That is
# normal I_C_T chaining: Isolde speaks, then Elara's line follows, and Elara's
# played-once SetGlobal runs on whoever speaks, which is harmless. Accepted is
# exactly that transition: the trigger Global("ED#ElaraI<Name>","GLOBAL",0), the
# single action SetGlobal("ED#ElaraI<Name>","GLOBAL",1), an EXTERN into Elara's
# join file, and an identical transition in the vanilla state itself. Every other
# action is still an error.
gate_ict_actions() {
  python3 -I - "$1" "$2" <<'EOF2' || fail "main-story interjections: vanilla actions"
import re, sys, os
out, join = sys.argv[1], sys.argv[2]
bad = []
def states(name):
    p = os.path.join(out, name + ".d")
    if not os.path.exists(p):
        bad.append("%s.d was not decompiled" % name); return {}
    t = re.sub(r'/\*.*?\*/', '', open(p, encoding="latin-1").read(), flags=re.S)
    return {label: [x for x in re.split(r"(?m)^\s+(?=IF ~)", body) if x.startswith("IF ~")]
            for label, body in re.findall(r"^IF (?:WEIGHT #-?\d+\s*)?~[^~]*~ THEN BEGIN (\d+)[^\n]*\n(.*?)^END$", t, re.M | re.S)}
isolde = states(join)
for dlg, g in (("NIMBUL", "Nimbul"), ("WINSKI", "Winski"), ("GORION3", "Gorion"), ("ANGELO", "Angelo"),
               ("ENDER", "Ender"), ("CYTHAN", "Cythan"), ("PRISM", "Prism"), ("DELTAN2", "Eltan")):
    st = states(dlg)
    hits = [x for trs in st.values() for x in trs if 'SetGlobal("IS#I%s","GLOBAL",1)' % g in x]
    if len(hits) != 1:
        bad.append("%s has %d transitions into her IS#I%s line, expected 1" % (dlg, len(hits), g)); continue
    ek = "ED#ElaraI" + ("Cythandria" if g == "Cythan" else g)
    def elara(x, ek=ek):
        """Elara's played-once interjection transition (see the header)."""
        c = " ".join(x.split())
        return (re.search(r'^IF ~[^~]*Global\("%s","GLOBAL",0\)[^~]*~ THEN DO ~SetGlobal\("%s","GLOBAL",1\) ?~ EXTERN ~(ED#ELARJ|ED#E2J)~ \d+$' % (ek, ek), c) is not None
                and 'IsValidForPartyDialogue("ED#ELARA")' in c)
    ev = [" ".join(x.split()) for trs in st.values() for x in trs if elara(x)]
    m = re.search(r'EXTERN ~(IS#ISOLJ|IS#I2J)~ (\d+)', hits[0])
    if not m or m.group(2) not in isolde:
        bad.append("%s: the interjection does not lead into %s" % (dlg, join)); continue
    if dlg == "DELTAN2":
        allowed = ['SetGlobal("EltanMove","GLOBAL",2)']
        got = [" ".join(re.findall(r'\bDO ~(.*?)~', x, re.S)).split() for x in isolde[m.group(2)] if not elara(x)]
        if got != [allowed]:
            bad.append("DELTAN2: her state %s of %s must have one transition that only sets EltanMove 2, has %s" % (m.group(2), join, got))
    for x in isolde[m.group(2)]:
        if elara(x):
            if " ".join(x.split()) not in ev:
                bad.append("%s: her state %s of %s has an Elara transition that the vanilla dialogue does not: %s" % (dlg, m.group(2), join, " ".join(x.split())))
        elif re.search(r'\bDO ~', x) and dlg != "DELTAN2":
            bad.append("%s: her state %s of %s has an action: %s" % (dlg, m.group(2), join, " ".join(x.split())))
st = states("DELTAN2")
eltan = st.get("0", [])
if len(eltan) != 2:
    bad.append("DELTAN2 state 0 has %d transitions, expected the 2 vanilla ones" % len(eltan))
for x in eltan:
    if "IS#" in x or "EXTERN" in x:
        bad.append("DELTAN2 state 0 was changed: %s" % " ".join(x.split()))
    for a in ('GiveItemCreate("MISC55",LastTalkedToBy', 'GiveItemCreate("SCRL2R",LastTalkedToBy', 'AddJournalEntry(', 'DestroySelf()'):
        if x.count(a) != 1:
            bad.append("DELTAN2 state 0: a transition has %s %d times: %s" % (a, x.count(a), " ".join(x.split())))
harbor = st.get("1", [])
mine = [x for x in harbor if 'SetGlobal("IS#IEltan","GLOBAL",1)' in x]
vanilla = [x for x in harbor if x not in mine and 'SetGlobal("ED#ElaraIEltan","GLOBAL",1)' not in x]
if len(mine) != 1:
    bad.append("DELTAN2 state 1 has %d transitions into her line, expected 1" % len(mine))
if len(vanilla) != 1 or 'SetGlobal("EltanMove","GLOBAL",2)' not in vanilla[0] or "EXTERN" in vanilla[0]:
    bad.append("DELTAN2 state 1: the vanilla transition no longer just sets EltanMove 2: %s" % [" ".join(x.split()) for x in vanilla])
for label, trs in isolde.items():
    if any('"MISC55"' in x or '"SCRL2R"' in x for x in trs):
        bad.append("%s state %s hands out Eltan's items" % (join, label))
for b in bad:
    print("check: " + b)
sys.exit(1 if bad else 0)
EOF2
}

# gate_korax OUTDIR JOIN: Korax's interjection must not copy his actions.
# KORAX state 0 is the player's choice, and its replies run Enemy() and
# EscapeArea() (states 1, 2 and 3 run Enemy(), EscapeArea(), SetGlobalTimer,
# ChangeEnemyAlly and ApplySpell on Korax himself). Plain I_C_T would copy those
# actions into her state, where she would run them. So her state (the one that
# the IS#IKorax transition of KORAX 0 leads to in JOIN) has no action of any
# kind and its replies go to KORAX 1, 2 and 3, which still run them on Korax.
# Her three REPLY strrefs equal KORAX 0's vanilla ones, in order (they differ on
# BG:EE and EET), and her transition is the last of state 0.
# KORAX 0 itself keeps its three vanilla replies and their actions.
gate_korax() {
  python3 -I - "$1" "$2" <<'EOF2' || fail "Korax interjection: copies Korax's actions"
import re, sys, os
out, join = sys.argv[1], sys.argv[2]
bad = []
def states(name):
    p = os.path.join(out, name + ".d")
    if not os.path.exists(p):
        bad.append("%s.d was not decompiled" % name); return {}
    t = re.sub(r'/\*.*?\*/', '', open(p, encoding="latin-1").read(), flags=re.S)
    return {label: [x for x in re.split(r"(?m)^\s+(?=IF ~)", body) if x.startswith("IF ~")]
            for label, body in re.findall(r"^IF (?:WEIGHT #-?\d+\s*)?~[^~]*~ THEN BEGIN (\d+)[^\n]*\n(.*?)^END$", t, re.M | re.S)}
korax, isolde = states("KORAX"), states(join)
hits = [x for x in korax.get("0", []) if 'SetGlobal("IS#IKorax","GLOBAL",1)' in x]
vanilla = [x for x in korax.get("0", []) if x not in hits]
if len(hits) != 1:
    bad.append("KORAX state 0 has %d transitions into her line, expected 1" % len(hits))
else:
    m = re.search(r'EXTERN ~(?:IS#ISOLJ|IS#I2J)~ (\d+)', hits[0])
    if not m or m.group(1) not in isolde:
        bad.append("KORAX 0: the interjection does not lead into %s" % join)
    else:
        trs = isolde[m.group(1)]
        for x in trs:
            c = " ".join(x.split())
            if re.search(r'\bDO ~', c) or re.search(r'Enemy\(|EscapeArea\(|ChangeEnemyAlly\(|ApplySpell\(', c):
                bad.append("her state %s of %s has an action: %s" % (m.group(1), join, c))
        mine = re.findall(r'REPLY #(\d+)', " ".join(trs))
        want = re.findall(r'REPLY #(\d+)', " ".join(vanilla))
        if mine != want or len(want) != 3:
            bad.append("her replies %s must be KORAX 0's vanilla reply strrefs %s, in order" % (mine, want))
        if korax["0"][-1] is not hits[0]:
            bad.append("KORAX 0: her transition is not the last one (I_C_T adds at the bottom)")
        goto = sorted(re.findall(r'EXTERN ~KORAX~ (\d+)', " ".join(trs)))
        if goto != ["1", "2", "3"] or len(trs) != 3:
            bad.append("her state %s of %s must have three replies, to KORAX 1, 2 and 3, has %s" % (m.group(1), join, [" ".join(x.split()) for x in trs]))
body = " ".join(" ".join(vanilla).split())
if len(vanilla) != 3 or body.count("Enemy()") != 1 or body.count("EscapeArea()") != 1:
    bad.append("KORAX state 0 lost its three vanilla replies with Enemy() and EscapeArea(): %s" % body)
if "Enemy()" not in " ".join(" ".join(korax.get("1", [])).split()) or "EscapeArea()" not in " ".join(" ".join(korax.get("2", [])).split()):
    bad.append("KORAX states 1 and 2 no longer run Enemy() and EscapeArea() themselves")
for b in bad:
    print("check: " + b)
sys.exit(1 if bad else 0)
EOF2
}

# gate_elara_bt FILE...: her two Elara lines in The Body Trade (IS#BTElaraLdr in
# IS#BTLDR.d, IS#BTElaraBury in the join file IS#ISOLJ.d, or IS#I2J.d after
# EET_end), only when the Elara mod was there.
gate_elara_bt() {
  gate_ict_transitions 2 'IS#BTElara(Ldr|Bury)' "$@"
}

# gate_banters N FILE...: her BG1 banters (globals IS#BImoen, IS#BXzar,
# IS#BJaheira, IS#BViconia and IS#BElara 0-7 (the two SoD banters with
# Elara use IS#BElaraSoD and need the opposite: SoD), in IS#ISOLB, the companions'
# banter files and ED#ELARB) must stop in SoD, as her talks do: each opening
# state carries both gates. IS#ISOLB is her banter file in SoD too
# (BDBANTER.2DA), and Imoen is in the party in SoD's prologue. N is 12 with
# the Elara mod, else 4.
gate_banters() {
  n_want=$1; shift
  r=$(perl -0777 -e '
    for my $f (@ARGV) { open my $h, "<", $f or next; local $/; my $x = <$h>;
      while ($x =~ /^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN/mg) {
        my $t = $1;
        next unless $t =~ /(?<!!)Global\("IS#B(Imoen|Xzar|Jaheira|Viconia|Elara)","GLOBAL",([0-7])\)/i;
        my $g = lc "$1$2"; $seen{$g} = 1;
        $bad{$g} = 1 unless $t =~ /GlobalLT\("CHAPTER","GLOBAL",8\)/i && $t =~ /Global\("SOD_fromimport","GLOBAL",0\)/i;
      } }
    print scalar(keys %seen), " ", join(",", sort keys %bad), "\n"' "$@" 2>&1)
  n=${r%% *}; bad=${r#* }
  [ "$n" = "$n_want" ] || fail "BG1 banters: found $n of $n_want opening states"
  [ -z "$bad" ] || fail "BG1 banters without $CH8 and $SOD0: $bad"
}

# gate_talk_states FILE: the dialogue states of her BG1 talks (IS#Talk odd,
# 1-15) and of the quest talks (IS#BTTalk 1-9) carry both gates in their own
# triggers. The script blocks that start them are gated, but a player who
# clicks her uses her join file directly, and a talk left ready (odd) at the
# end of BG1 would otherwise play in SoD, and on EET (where EET_end merges
# IS#ISOLJ into IS#I2J, the join file of SoD, SoA and ToB) later still.
# FILE is the join file that holds them: IS#ISOLJ, or IS#I2J after EET_end.
gate_talk_states() {
  [ -f "$1" ] || { fail "BG1 talk states: $1 was not decompiled"; return; }
  r=$(perl -0777 -ne '
    while (/^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN/mg) {
      my $t = $1;
      next unless ($t =~ /(?<!!)Global\("IS#Talk","GLOBAL",(\d+)\)/i && $1 % 2) || $t =~ /(?<!!)Global\("IS#BTTalk","GLOBAL",\d+\)/i;
      $n++;
      unless ($t =~ /GlobalLT\("CHAPTER","GLOBAL",8\)/i && $t =~ /Global\("SOD_fromimport","GLOBAL",0\)/i) { $bad++; ($k = $t) =~ s/\s+/ /g; push @b, $k }
    }
    print +($n + 0), " ", +($bad + 0), " ", join(" | ", @b), "\n"' "$1" 2>&1)
  n=${r%% *}; r=${r#* }; bad=${r%% *}; what=${r#* }
  [ "$n" = 21 ] || fail "BG1 talk states: found $n of 21 (8 talks, 13 quest talks) in $(basename "$1")"
  [ "$bad" = 0 ] || fail "BG1 talk states without $CH8 and $SOD0 ($bad): $what"
}

# gate_destroy FILE.baf: a never-recruited BG1 Isolde leaves once BG1 is over
# (chapter 8 on). On EET SoA creates another IS#ISOL (bg2/spawn.baf); on BG:EE
# the chapter never passes 7 in BG1 areas, and with SoD only an Isolde who was
# in the party is moved. The block (it is not the first one: The Body Trade's
# blocks are put on top of the script) is !InPartyAllowDead(Myself),
# IS#Joined 0, CHAPTER > 7 -> DestroySelf().
gate_destroy() {
  python3 -I - "$1" <<'EOF2' || fail "IS#ISOL.BCS: no block !InPartyAllowDead/IS#Joined 0/CHAPTER > 7 -> DestroySelf()"
import re, sys
t = open(sys.argv[1], encoding="latin-1").read()
ok = False
for m in re.finditer(r"^IF\n(.*?)^THEN\n(.*?)^END", t, re.M | re.S):
    tr = sorted(l.strip().lower() for l in m.group(1).splitlines() if l.strip())
    ac = [l.strip().lower() for l in m.group(2).splitlines() if l.strip() and not l.strip().startswith("RESPONSE")]
    if tr == sorted(['!inpartyallowdead(myself)', 'global("is#joined","global",0)', 'globalgt("chapter","global",7)']) and ac == ["destroyself()"]:
        ok = True
sys.exit(0 if ok else 1)
EOF2
}

# gate_flirt FILE: the BG1 flirt replies. Talks 1, 3, 7 and 8 (IS#Talk 1, 5,
# 13, 15) each have exactly one reply that increments IS#Flirt, with the
# counter and timer actions of its sibling replies, shown only while IS#FlirtEnd
# is 0 and talk 9 has not played (IS#Talk9 below 2). No other transition of the
# join file increments IS#Flirt. FILE is the join file that holds the talks.
gate_flirt() {
  [ -f "$1" ] || { fail "BG1 flirt replies: $1 was not decompiled"; return; }
  python3 -I - "$1" <<'EOF2' || fail "BG1 flirt replies in $(basename "$1")"
import re, sys
t = open(sys.argv[1], encoding="latin-1").read()
want = {1: "talk 1", 5: "talk 3", 13: "talk 7", 15: "talk 8"}
found = dict.fromkeys(want, 0)
bad = []
for st, label, body in re.findall(r"^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN (\S+)[^\n]*\n(.*?)^END$", t, re.M | re.S):
    m = re.search(r'(?<!!)Global\("IS#Talk","GLOBAL",(\d+)\)', st)
    talk = int(m.group(1)) if m else None
    for tr in re.split(r"(?m)^\s+(?=IF ~)", body):
        if 'IncrementGlobal("IS#Flirt","GLOBAL",1)' not in tr:
            continue
        if talk not in want:
            bad.append("state %s increments IS#Flirt and is not talk 1, 3, 7 or 8" % label)
            continue
        found[talk] += 1
        trig = re.match(r"IF ~([^~]*)~", tr).group(1)
        for c in ('Global("IS#FlirtEnd","GLOBAL",0)', 'GlobalLT("IS#Talk9","GLOBAL",2)'):
            if not re.search(r"(?<!!)" + re.escape(c), trig):
                bad.append("%s flirt reply lacks %s" % (want[talk], c))
        for a in ('IncrementGlobal("IS#Talk","GLOBAL",1)', 'RealSetGlobalTimer("IS#TalkTimer","GLOBAL",'):
            if a not in tr:
                bad.append("%s flirt reply lacks the action %s" % (want[talk], a))
for k, n in found.items():
    if n != 1:
        bad.append("%s has %d replies that increment IS#Flirt, expected 1" % (want[k], n))
for b in bad:
    print("check: " + b)
sys.exit(1 if bad else 0)
EOF2
}

# gate_talk9 BAF FILE: talk 9, on the Bhaal reveal (bg1/dlg/talk9.d). Every
# block of IS#ISOL.BCS that names IS#Talk9 (its timer, the block that makes it
# ready and the start block) is for chapter 7 only: CHAPTER above 6 and below
# 8, SOD_fromimport 0. The talk's opening state in the join file FILE carries
# the last two and is evaluated before every other talk state (the DLG next to
# FILE), so it goes before a ready ordinary or quest talk. IS#FlirtEnd is set
# in one state only (the peak, 1 or 2), and that state is reached only with
# IS#Flirt above 1.
gate_talk9() {
  [ -f "$1" ] && [ -f "$2" ] || { fail "BG1 talk 9: $1 or $2 was not decompiled"; return; }
  python3 -I - "$1" "$2" <<'EOF2' || fail "BG1 talk 9 in $(basename "$1") and $(basename "$2")"
import os, re, struct, sys
baf = open(sys.argv[1], encoding="latin-1").read()
t = open(sys.argv[2], encoding="latin-1").read()
bad = []
gt6 = 'GlobalGT("CHAPTER","GLOBAL",6)'
ch8 = 'GlobalLT("CHAPTER","GLOBAL",8)'
sod0 = 'Global("SOD_fromimport","GLOBAL",0)'
def lacks(trig, conds):
    return [c for c in conds if not re.search(r"(?<!!)" + re.escape(c), trig)]

# The newer talks' start block (IS#TalkB) waits while talk 9 is ready, so it names
# IS#Talk9 too (as !Global), but it is not a talk 9 block (group-gate.py checks
# it); the flirt blocks (IS#FlirtTalk, IS#F4Started) name IS#Talk9 and IS#FlirtEnd likewise. A block that sets IS#Talk9 or starts on it is one, whatever else it names.
blocks = [b for b in re.findall(r"^IF\n(.*?)^END", baf, re.M | re.S) if "IS#Talk9" in b and not (("IS#TalkB" in b or "IS#TalkC" in b or "IS#WD" in b or "IS#FlirtTalk" in b or "IS#F4Started" in b or "IS#Story" in b) and 'SetGlobal("IS#Talk9"' not in b and not re.search(r'(?<!!)Global\("IS#Talk9","GLOBAL",1\)', b))]
if not any('SetGlobal("IS#Talk9","GLOBAL",1)' in b for b in blocks):
    bad.append("no script block makes talk 9 ready")
if not any("StartDialog" in b for b in blocks):
    bad.append("no script block starts talk 9")
for b in blocks:
    miss = lacks(b.split("THEN")[0], (gt6, ch8, sod0))
    if miss:
        bad.append("a talk 9 script block lacks %s" % ", ".join(miss))
# Only the SoD follow-up block (CHAPTER above 7) reads IS#FlirtEnd.
if any("IS#FlirtEnd" in b and "IS#FlirtTalk" not in b and "IS#F4Started" not in b and 'GlobalGT("CHAPTER","GLOBAL",7)' not in b
       for b in re.findall(r"^IF\n(.*?)^END", baf, re.M | re.S)) or 'SetGlobal("IS#FlirtEnd"' in baf:
    bad.append("a BG1 block of the override script names IS#FlirtEnd")

# label -> (state trigger, [transitions]); a state without a trigger has "".
states = {}
for st, label, body in re.findall(r"^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN (\S+)[^\n]*\n(.*?)^END$", t, re.M | re.S):
    states[label] = (st.strip(), [x.strip() for x in re.split(r"(?m)^\s+(?=IF ~)", body) if x.strip().startswith("IF ~")])
opening = [l for l, (st, _) in states.items() if re.search(r'(?<!!)Global\("IS#Talk9","GLOBAL",1\)', st)]
if len(opening) != 1:
    bad.append("%d states open with IS#Talk9 1, expected 1" % len(opening))
else:
    miss = lacks(states[opening[0]][0], (ch8, sod0))
    if miss:
        bad.append("state talk9 lacks %s" % ", ".join(miss))

setters = [l for l, (_, trs) in states.items() if any('SetGlobal("IS#FlirtEnd"' in x for x in trs)]
if len(setters) != 1:
    bad.append("IS#FlirtEnd is set in %d states, expected 1 (talk9_peak)" % len(setters))
else:
    peak = setters[0]
    vals = sorted(v for x in states[peak][1] for v in re.findall(r'SetGlobal\("IS#FlirtEnd","GLOBAL",(\d+)\)', x))
    if vals != ["1", "2"]:
        bad.append("talk9_peak sets IS#FlirtEnd to %s, expected 1 and 2" % vals)
    def into(label):
        return [(l, x) for l, (_, trs) in states.items() for x in trs if re.search(r"GOTO %s(?!\w)" % re.escape(label), x)]
    head = peak
    # A multi-line SAY decompiles to a chain of plain "IF ~~ THEN GOTO" states.
    while True:
        e = into(head)
        if len(e) == 1 and not states[e[0][0]][0] and len(states[e[0][0]][1]) == 1 and re.match(r"IF ~~ THEN GOTO ", e[0][1]):
            head = e[0][0]
            continue
        break
    if states[head][0]:
        bad.append("talk9_peak has a state trigger: it can be opened directly")
    if not e:
        bad.append("nothing leads to talk9_peak")
    for l, x in e:
        trig = re.match(r"IF ~([^~]*)~", x).group(1)
        if lacks(trig, ('GlobalGT("IS#Flirt","GLOBAL",1)',)):
            bad.append("state %s reaches talk9_peak without IS#Flirt above 1" % l)

# Evaluation order of the entry states, from the DLG: lower trigger index first.
dlg = os.path.splitext(sys.argv[2])[0] + ".DLG"
d = open(dlg, "rb").read()
n, off = struct.unpack_from("<II", d, 8)
trig_off, trig_n = struct.unpack_from("<II", d, 0x18)
def text(i):
    o, l = struct.unpack_from("<II", d, trig_off + i * 8)
    return d[o:o + l].decode("latin-1")
order = []
for k in range(n):
    ti = struct.unpack_from("<i", d, off + k * 16 + 12)[0]
    if ti >= 0:
        order.append((ti, text(ti)))
order.sort()
first9 = next((ti for ti, s in order if 'Global("IS#Talk9","GLOBAL",1)' in s), None)
others = [ti for ti, s in order if re.search(r'(?<!!)Global\("IS#(Talk|BTTalk)","GLOBAL",', s)]
if first9 is None or not others or first9 > min(others):
    bad.append("state talk9 is not evaluated before the other talks (WEIGHT)")
for b in bad:
    print("check: " + b)
sys.exit(1 if bad else 0)
EOF2
}
