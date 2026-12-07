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
gate_blocks() {
  [ -f "$1" ] || { fail "$3: $1 was not decompiled"; return; }
  r=$(/usr/bin/awk -v re="$2" -v g1="$CH8" -v g2="$SOD0" '
    function done_block() {
      if (inblk && index(tolower(blk), tolower(re)) > 0) {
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
  gate_ict_transitions 8 'IS#I(Bassilus|Brage|Mulahey|Korax|Ulcaster|Davaeorn|Neb|Sarevok)' "$@"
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
