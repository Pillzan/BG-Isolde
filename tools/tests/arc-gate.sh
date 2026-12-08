# Sourced by bg1-checks.sh, sod-checks.sh, bg2-checks.sh, tob-checks.sh and eet-checks.sh: the life-arc
# counter IS#Arc (DEVELOPMENT.md, globals table). Stage floors raise the counter
# only: one block per floor, GlobalLT("IS#Arc","GLOBAL",S) leading to a single
# SetGlobal("IS#Arc","GLOBAL",S) with no Continue(). Each function prints
# "check: ..." and returns non-zero on failure.

# arc_floor FILE VALUE REQUIRED...: exactly one block of the decompiled .baf
# FILE is the floor for VALUE (a GlobalLT line, one SetGlobal of IS#Arc to
# VALUE, no Continue()) and contains each REQUIRED string.
arc_floor() {
  af_file=$1; af_val=$2; shift 2
  [ -f "$af_file" ] || { echo "check: IS#Arc floor $af_val: $af_file was not decompiled"; return 1; }
  /usr/bin/awk -v v="$af_val" -v req="$(printf '%s\t' "$@")" '
    BEGIN { nr = split(req, r, "\t"); if (r[nr] == "") nr-- }
    /^IF/ { blk = ""; nset = 0; cont = 0; lt = 0; for (i = 1; i <= nr; i++) got[i] = 0 }
    { t = $0; sub(/[ \t]*\/\/.*$/, "", t); gsub(/^[ \t]+|[ \t]+$/, "", t)
      if (t == "GlobalLT(\"IS#Arc\",\"GLOBAL\"," v ")") lt = 1
      if (index(t, "SetGlobal(\"IS#Arc\"")) { nset++; if (t == "SetGlobal(\"IS#Arc\",\"GLOBAL\"," v ")") ok = 1; else ok = 0 }
      if (index(t, "Continue()")) cont = 1
      for (i = 1; i <= nr; i++) if (index($0, r[i])) got[i] = 1 }
    /^END/ { good = lt && nset == 1 && ok && !cont; for (i = 1; i <= nr; i++) if (!got[i]) good = 0
             if (good) found++ }
    END { exit found == 1 ? 0 : 1 }' "$af_file" ||
    { echo "check: $(basename "$af_file"): no single IS#Arc floor $af_val block (GlobalLT, one SetGlobal, no Continue, with: $*)"; return 1; }
}

# arc_no_set FILE VALUE: nothing in FILE sets IS#Arc to VALUE.
arc_no_set() {
  ! /usr/bin/grep -qF "SetGlobal(\"IS#Arc\",\"GLOBAL\",$2)" "$1" ||
    { echo "check: $(basename "$1") sets IS#Arc to $2 (that floor belongs elsewhere)"; return 1; }
}

# arc_min_gate FILE.d MIN: no state or transition of the banter file reads an
# IS#Arc value below MIN (a banter of an earlier stage must not fire in a game
# whose arc starts at that game's floor).
arc_min_gate() {
  [ -f "$1" ] || { echo "check: IS#Arc gate: $1 was not decompiled"; return 1; }
  /usr/bin/awk -v min="$2" '
    { s = $0
      while (match(s, /Global(GT|LT)?\("IS#Arc","GLOBAL",-?[0-9]+\)/)) {
        # SetGlobal(...) and IncrementGlobal(...) end in "Global(": not a read.
        pre = (RSTART > 1) ? substr(s, RSTART - 1, 1) : ""
        m = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH)
        if (pre ~ /[A-Za-z]/) continue
        n = m; sub(/^.*,/, "", n); sub(/\)$/, "", n)
        if (m ~ /^Global\(/ && n + 0 < min) bad = 1
        if (m ~ /^GlobalGT\(/ && n + 1 < min) bad = 1
      } }
    END { exit bad }' "$1" ||
    { echo "check: $(basename "$1") has a state that fires with IS#Arc below $2"; return 1; }
}

# arc_player_states FILE.d START COUNT REQUIRED...: the positive check for arc
# banters with the player. For each i in 0..COUNT-1 the decompiled dialogue
# FILE has exactly one state whose trigger reads Global("IS#Arc","GLOBAL",START+i)
# and contains each REQUIRED string, and that state's own block (its transitions)
# has exactly one SetGlobal of IS#Arc, to START+i+1. (arc_min_gate only checks
# the IS#Arc reads that exist; this proves the four states themselves exist.)
arc_player_states() {
  aps_file=$1; aps_start=$2; aps_count=$3; shift 3
  [ -f "$aps_file" ] || { echo "check: IS#Arc states: $aps_file was not decompiled"; return 1; }
  APS_REQ=$(printf '%s\t' "$@") /usr/bin/perl -0777 -e '
    my ($start, $count) = @ARGV[0, 1]; my @req = grep { length } split /\t/, $ENV{APS_REQ};
    local $/; my $t = <STDIN>; my $bad = 0;
    my @states;
    while ($t =~ /^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN\b(.*?)^END\b/mgs) { push @states, [$1, $2]; }
    for my $i (0 .. $count - 1) {
      my $v = $start + $i; my $n = $v + 1;
      my @m = grep { $_->[0] =~ /(?<!!)Global\("IS#Arc","GLOBAL",$v\)/ } @states;
      if (@m != 1) { print "check: IS#Arc $v: found " . scalar(@m) . " opening states, want 1\n"; $bad = 1; next }
      my ($trig, $body) = @{$m[0]};
      for my $r (@req) { next if index($trig, $r) >= 0; print "check: IS#Arc $v: trigger lacks $r\n"; $bad = 1 }
      my @sets = $body =~ /SetGlobal\("IS#Arc","GLOBAL",(-?\d+)\)/g;
      unless (@sets == 1 && $sets[0] == $n) { print "check: IS#Arc $v: state sets IS#Arc to (" . join(",", @sets) . "), want exactly $n\n"; $bad = 1 }
    }
    exit $bad' "$aps_start" "$aps_count" < "$aps_file" ||
    { echo "check: $(basename "$aps_file"): IS#Arc banter states $aps_start..$((aps_start + aps_count - 1)) are not all present and each raising by one"; return 1; }
}

# arc_open_free FILE.d: no opening state of the decompiled banter file FILE
# that reads IS#Arc also reads the romance (IS#I2RomActive, IS#I2RomFreeze,
# IS#RivFreeze) or the quest outcome (IS#I2Quest): an arc banter must still
# play after a romance has ended, is dormant or frozen, or is lost in the ToB
# rivalry, and whatever the outcome of her quest. Variants belong inside the
# dialogue.
arc_open_free() {
  [ -f "$1" ] || { echo "check: arc openers: $1 was not decompiled"; return 1; }
  /usr/bin/perl -0777 -e '
    local $/; my $t = <STDIN>; my $bad = 0;
    while ($t =~ /^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN\b/mg) {
      my $trig = $1;
      next unless $trig =~ /IS#Arc/;
      if ($trig =~ /IS#(?:I2RomActive|I2RomFreeze|RivFreeze|I2Quest)/) { print "check: an arc banter opens on the romance or her quest: ", join(" ", split /\s+/, $trig), "\n"; $bad = 1 } }
    exit $bad' < "$1" ||
    { echo "check: $(basename "$1"): an arc banter opener reads the romance or her quest"; return 1; }
}

# arc_spacing FILE.d CHAPTER...: the player banters IS#Arc 0..N-1 are spaced by
# chapter: banter i (i >= 1) has GlobalGT("CHAPTER","GLOBAL",CHAPTER[i-1]) in its
# trigger, and every banter has the real-time timer gate. With AS_BASE=N in the
# environment the banters are IS#Arc N..N+len (a later stage, SoD: AS_BASE=10).
arc_spacing() {
  as_file=$1; shift
  [ -f "$as_file" ] || { echo "check: IS#Arc spacing: $as_file was not decompiled"; return 1; }
  AS_BASE=${AS_BASE:-0} AS_CH=$(printf '%s\t' "$@") /usr/bin/perl -0777 -e '
    my @ch = grep { length } split /\t/, $ENV{AS_CH}; my $base = $ENV{AS_BASE}; local $/; my $t = <STDIN>; my $bad = 0;
    my %trig;
    while ($t =~ /^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN\b/mg) { my $x = $1; $trig{$1} = $x if $x =~ /(?<!!)Global\("IS#Arc","GLOBAL",(\d+)\)/ }
    for my $i (0 .. @ch) {
      my $x = $trig{$base + $i}; next unless defined $x;
      print "check: IS#Arc $i: no RealGlobalTimerExpired(\"IS#ArcTimer\")\n", $bad = 1 unless $x =~ /RealGlobalTimerExpired\("IS#ArcTimer","GLOBAL"\)/;
      next if $i == 0;
      my $c = $ch[$i - 1];
      print "check: IS#Arc $i: no GlobalGT(CHAPTER,$c)\n", $bad = 1 unless $x =~ /GlobalGT\("CHAPTER","GLOBAL",$c\)/;
    }
    exit $bad' < "$as_file" ||
    { echo "check: $(basename "$as_file"): IS#Arc banters are not spaced by chapter and timer"; return 1; }
}

# arc_companion_banters GATE FILE.d NAME N ...: each companion arc banter is a
# state of the decompiled FILE.d with an opening trigger that has
# Global("IS#ArcB<NAME><N>","GLOBAL",0), GlobalGT("IS#Arc","GLOBAL",GATE), her
# party and chapter gates, and a SetGlobal of its own global to 1. Nothing in
# FILE.d sets IS#Arc (companion banters never change the counter). Arguments
# after GATE are triples FILE NAME N. With ACB_SOD=1 in the environment the
# banters are SoD's: CHAPTER above 7 and below 13 instead of below 8 and
# SOD_fromimport 0. With ACB_HOST=1 the file also holds player banters that
# raise IS#Arc (IS#ISOLB, where Isolde opens the banter): then only the
# banter's opening state is checked for not touching the counter. With ACB_QUIET=1
# the trigger also needs CombatCounter(0) and !See([ENEMY]) (the quiet moment).
arc_companion_banters() {
  acb_gate=$1; shift; acb_bad=0
  while [ $# -ge 3 ]; do
    acb_f=$1; acb_n=$2; acb_k=$3; shift 3
    if [ ! -f "$acb_f" ]; then echo "check: $acb_n: $acb_f was not decompiled"; acb_bad=1; continue; fi
    ACB_QUIET=${ACB_QUIET:-0} ACB_SOA=${ACB_SOA:-0} ACB_DV=${ACB_DV:-IS#ISOL} ACB_SOD=${ACB_SOD:-0} ACB_HOST=${ACB_HOST:-0} ACB_N="IS#ArcB$acb_n$acb_k" ACB_G=$acb_gate /usr/bin/perl -0777 -e '
      local $/; my $t = <STDIN>; my $n = $ENV{ACB_N}; my $g = $ENV{ACB_G}; my $bad = 0; my @m;
      while ($t =~ /^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN\b/mg) { my $x = $1; push @m, $x if $x =~ /(?<!!)Global\("\Q$n\E","GLOBAL",0\)/ }
      if (@m != 1) { print "check: $n: found " . scalar(@m) . " opening states, want 1\n"; exit 1 }
      my $open; while ($t =~ /^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN\b(.*?)^END\b/mgs) { $open = $2 if $1 =~ /(?<!!)Global\("\Q$n\E","GLOBAL",0\)/ }
      my $dv = $ENV{ACB_DV} || "IS#ISOL";
      my @gates = $ENV{ACB_SOA} ? ("InParty(\"$dv\")")
                : $ENV{ACB_SOD} ? ("GlobalGT(\"CHAPTER\",\"GLOBAL\",7)", "GlobalLT(\"CHAPTER\",\"GLOBAL\",13)")
                                : ("GlobalLT(\"CHAPTER\",\"GLOBAL\",8)", "Global(\"SOD_fromimport\",\"GLOBAL\",0)");
      for my $r ("GlobalGT(\"IS#Arc\",\"GLOBAL\",$g)", "IsValidForPartyDialogue(\"$dv\")", "See(\"$dv\")", @gates, ($ENV{ACB_QUIET} ? ("CombatCounter(0)", "!See([ENEMY])") : ())) {
        next if index($m[0], $r) >= 0; print "check: $n: trigger lacks $r\n"; $bad = 1 }
      unless ($t =~ /SetGlobal\("\Q$n\E","GLOBAL",1\)/) { print "check: $n: never set to 1\n"; $bad = 1 }
      if ($ENV{ACB_HOST} ? (defined $open && $open =~ /SetGlobal\("IS#Arc"/) : $t =~ /SetGlobal\("IS#Arc"/) { print "check: a companion banter sets IS#Arc\n"; $bad = 1 }
      exit $bad' < "$acb_f" || acb_bad=1
  done
  [ "$acb_bad" = 0 ] || { echo "check: IS#Arc companion banters are missing or ungated"; return 1; }
}

# arc_timer FILE.d START COUNT: for each of the player banters IS#Arc
# START..START+COUNT-1 the opening state's trigger reads the real-time timer
# RealGlobalTimerExpired("IS#ArcTimer","GLOBAL") and the state's own block
# restarts it with RealSetGlobalTimer("IS#ArcTimer",...), so the next banter of
# the stage (or the next stage) waits for the timer the previous one set.
arc_timer() {
  at_file=$1; at_start=$2; at_count=$3
  [ -f "$at_file" ] || { echo "check: IS#Arc timer: $at_file was not decompiled"; return 1; }
  /usr/bin/perl -0777 -e '
    my ($start, $count) = @ARGV[0, 1]; local $/; my $t = <STDIN>; my $bad = 0; my @states;
    while ($t =~ /^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN\b(.*?)^END\b/mgs) { push @states, [$1, $2] }
    for my $v ($start .. $start + $count - 1) {
      my @m = grep { $_->[0] =~ /(?<!!)Global\("IS#Arc","GLOBAL",$v\)/ } @states;
      if (@m != 1) { print "check: IS#Arc $v: found " . scalar(@m) . " opening states, want 1\n"; $bad = 1; next }
      unless ($m[0][0] =~ /RealGlobalTimerExpired\("IS#ArcTimer","GLOBAL"\)/) { print "check: IS#Arc $v: no RealGlobalTimerExpired(\"IS#ArcTimer\")\n"; $bad = 1 }
      # (the decompiler writes the delay as a name, SIX_HOURS for 1800, or as a number)
      unless ($m[0][1] =~ /RealSetGlobalTimer\("IS#ArcTimer","GLOBAL",[A-Z_0-9]+\)/) { print "check: IS#Arc $v: the state does not restart IS#ArcTimer\n"; $bad = 1 }
    }
    exit $bad' "$at_start" "$at_count" < "$at_file" ||
    { echo "check: $(basename "$at_file"): IS#Arc banters $at_start..$((at_start + at_count - 1)) are not all gated and restarted by IS#ArcTimer"; return 1; }
}

# arc_soa_text FILE.tra: the SoA arc text (bg2_arc.tra) stays off the subjects
# that Isolde's talks own (Aldren and the crypt night, her father's tally) and
# off vanilla states that differ between games: Anomen's rank (knight, squire)
# and Valygar's Lavok ancestry (Lavok, Planar Sphere). Whole words, case
# ignored, comment lines skipped.
arc_soa_text() {
  [ -f "$1" ] || { echo "check: $1 missing"; return 1; }
  ast_bad=0
  for w in Aldren crypt tally knight squire Lavok Planar Sphere; do
    ! /usr/bin/grep -v '^//' "$1" | /usr/bin/grep -qiw -- "$w" || { echo "check: bg2_arc.tra mentions \"$w\""; ast_bad=1; }
  done
  return $ast_bad
}

# arc_tob_text FILE.tra: the ToB arc text (tob_arc.tra) stays inside @8500-@8799
# and off the subjects Isolde's talks own and the vanilla states that differ
# between games (see arc_soa_text), and has no mature-scene wording.
arc_tob_text() {
  [ -f "$1" ] || { echo "check: $1 missing"; return 1; }
  att_bad=0
  /usr/bin/awk '/^@[0-9]+ *=/ { n = substr($1, 2) + 0; if (n < 8500 || n > 8799) { print "check: tob_arc.tra: @" n " is outside @8500-@8799"; bad = 1 } } END { exit bad }' "$1" || att_bad=1
  for w in Aldren crypt tally knight squire Lavok Planar Sphere rain; do
    ! /usr/bin/grep -v '^//' "$1" | /usr/bin/grep -qiw -- "$w" || { echo "check: tob_arc.tra mentions \"$w\""; att_bad=1; }
  done
  return $att_bad
}

# arc_tob_romance FILE.d: in the decompiled IS#I25B, the last player banter (IS#Arc 52) has a
# romance variant: a transition that needs both Global("IS#I2RomActive","GLOBAL",1)
# and Global("IS#RivFreeze","GLOBAL",0) (and an unfrozen romance), and a fallback
# transition to a state of its own that is its exact complement (OR(3) of the three
# negations), so the engine's transition order cannot matter. The opener itself reads neither.
arc_tob_romance() {
  [ -f "$1" ] || { echo "check: $1 was not decompiled"; return 1; }
  /usr/bin/perl -0777 -e '
    local $/; my $t = <STDIN>; my ($n, $m) = (0, 0);
    while ($t =~ /^\s*IF ~([^~]*)~ THEN (?:REPLY [^\n]*?)?(?:DO ~[^~]*~ )?GOTO/mg) { my $c = $1;
      $n++ if $c =~ /(?<!!)Global\("IS#I2RomActive","GLOBAL",1\)/ && $c =~ /(?<!!)Global\("IS#RivFreeze","GLOBAL",0\)/ && $c =~ /(?<!!)Global\("IS#I2RomFreeze","GLOBAL",0\)/;
      $m++ if $c =~ /OR\(3\)/ && $c =~ /!Global\("IS#I2RomActive","GLOBAL",1\)/ && $c =~ /!Global\("IS#RivFreeze","GLOBAL",0\)/ && $c =~ /!Global\("IS#I2RomFreeze","GLOBAL",0\)/ }
    exit($n >= 3 && $m >= 3 ? 0 : 1)' < "$1" ||
    { echo "check: $(basename "$1"): the stage 6 romance variant (IS#I2RomActive 1, IS#RivFreeze 0, IS#I2RomFreeze 0 on three replies, each with the exclusive OR(3) fallback) is missing"; return 1; }
}

# arc_unique_globals DIR [FILE.d ...]: every played-once companion global
# IS#ArcB<Name><n> is set to 1 in exactly one place across the .d files of DIR
# (all of them, or the listed ones; decompiled DLGs or the mod sources). A
# global shared by two games' banters would silence the later one.
arc_unique_globals() {
  aug_dir=$1; shift
  [ $# -gt 0 ] || set -- "$aug_dir"/*.d
  aug_dup=$(/usr/bin/grep -ho 'SetGlobal("IS#ArcB[A-Za-z]*[0-9]*","GLOBAL",1)' "$@" 2>/dev/null | /usr/bin/sort | /usr/bin/uniq -d)
  aug_n=$(/usr/bin/grep -ho 'SetGlobal("IS#ArcB[A-Za-z]*[0-9]*","GLOBAL",1)' "$@" 2>/dev/null | /usr/bin/wc -l)
  [ "$aug_n" -gt 0 ] || { echo "check: no IS#ArcB globals found in $aug_dir (arc_unique_globals)"; return 1; }
  [ -z "$aug_dup" ] || { echo "check: IS#ArcB global set in more than one place:"; echo "$aug_dup"; return 1; }
}
