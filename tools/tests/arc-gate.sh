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
        m = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH)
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
