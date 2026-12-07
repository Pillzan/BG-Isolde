# Sourced by sod-checks.sh and eet-checks.sh (not run on its own).
#
# Siege of Dragonspear rejoin and dismissal (lib/sod.tpa): the rejoin blocks in
# the scripts of the three SoD areas, and the SoD states of IS#ISOLP.
#
# Needs the caller's fail() and decompiled .baf and .d files.

# sod_move_block FILE.baf AREA GUARD VALUE: FILE has one IF..END block with the
# rejoin triggers, GUARD and the chapter 13 stop, whose actions MoveGlobal her
# to AREA and set IS#SoDMoved to VALUE.
sod_move_block() {
  [ -f "$1" ] || { fail "SoD rejoin block: $1 was not decompiled"; return; }
  /usr/bin/awk -v area="$2" -v guard="$3" -v value="$4" '
    function has(s) { return index(tolower(blk), tolower(s)) > 0 }
    /^IF/ { blk = "" }
    { blk = blk $0 "\n" }
    /^END/ {
      if (has("BeenInParty(\"IS#ISOL\")") && has("!InParty(\"IS#ISOL\")") &&
          has("!Dead(\"IS#ISOL\")") && has(guard) &&
          has("GlobalLT(\"CHAPTER\",\"GLOBAL\",13)") &&
          has("MoveGlobal(\"" area "\",\"IS#ISOL\",") &&
          has("SetGlobal(\"IS#SoDMoved\",\"GLOBAL\"," value ")")) found++
    }
    END { exit found == 1 ? 0 : 1 }' "$1" ||
    fail "$(basename "$1"): no single SoD rejoin block (MoveGlobal to $2, $3, IS#SoDMoved $4, CHAPTER < 13)"
}

# sod_dialogue FILE.d: IS#ISOLP's SoD states.
#  - a reunion state (IS#SoDMet 0, CHAPTER above 7) offers JoinParty();
#  - the state that closes the rejoin from CHAPTER 13 has no JoinParty() and is
#    evaluated before every state that can lead to JoinParty();
#  - the chapter 8+ dismissal offers the camp of each bd_npc_camp_chapter
#    (2 BD1000, 3 BD7100, 4 BD3000) and moves her there;
#  - in chapter 12 in the SoD areas that close behind the party (BD4100,
#    BD4300, BD4400-BD4700) one earlier state refuses the dismissal: no reply,
#    one transition that rejoins her (JoinParty()), no MoveGlobal;
#  - the chapter 8+ dismissal moves her to BD3000 only at
#    bd_npc_camp_chapter 4 (chapter 10; from chapter 11 BD4000's NOTRAVEL
#    keeps the party from the camp).
sod_dialogue() {
  [ -f "$1" ] || { fail "IS#ISOLP: $1 was not decompiled"; return; }
  r=$(perl -0777 -ne '
    # Each state: weight (trigger order), trigger, body up to the next state.
    my @st;
    while (/^IF (?:WEIGHT #(-?\d+) [^~]*)?~([^~]*)~ THEN BEGIN (\d+)(.*?)^END/msg) {
      push @st, { w => $1, t => $2, n => $3, b => $4 };
    }
    my %byn = map { $_->{n} => $_ } @st;
    # States reachable from a state by GOTO, and whether one joins the party.
    my %memo;
    sub joins { my ($n, $seen) = @_; my $s = $byn{$n} or return 0;
      return 1 if $s->{b} =~ /JoinParty\(\)/;
      for my $g ($s->{b} =~ /GOTO (\d+)/g) { next if $seen->{$g}++; return 1 if joins($g, $seen) }
      return 0 }
    my @trig = grep { $_->{t} =~ /\S/ } @st;
    my ($reunion) = grep { $_->{t} =~ /Global\("IS#SoDMet","GLOBAL",0\)/ && $_->{t} =~ /GlobalGT\("CHAPTER","GLOBAL",7\)/ && joins($_->{n}, {}) } @trig;
    my ($closed) = grep { $_->{t} =~ /^\s*GlobalGT\("CHAPTER","GLOBAL",12\)\s*$/ } @trig;
    print "reunion ", ($reunion ? "ok" : "missing"), "\n";
    if (!$closed) { print "closed missing\n"; exit }
    print "closed ", (joins($closed->{n}, {}) ? "joins" : "ok"), "\n";
    # Trigger order: WeiDU prints WEIGHT only when it differs from the state
    # order; without one, the weight is the state number.
    my $w = sub { defined $_[0]->{w} ? $_[0]->{w} : $_[0]->{n} };
    my @before = grep { $_ != $closed && $w->($_) <= $w->($closed) && joins($_->{n}, {}) } @trig;
    my ($march) = grep { $_->{t} =~ /Global\("IS#KickedOut","GLOBAL",0\)/ && $_->{t} =~ /GlobalGT\("CHAPTER","GLOBAL",7\)/ && $_->{t} !~ /AreaCheck/i } @trig;
    my $camps = "ok";
    for my $c ([2, "BD1000"], [3, "BD7100"], [4, "BD3000"]) {
      my ($n, $a) = @$c;
      my ($g) = $march ? $march->{b} =~ /IF ~\s*Global\("bd_npc_camp_chapter","GLOBAL",$n\)\s*!AreaCheck\("$a"\)\s*~ THEN REPLY #\d+[^\n]*GOTO (\d+)/i : ();
      $camps = "bad $a" unless defined $g && $byn{$g} && $byn{$g}{b} =~ /MoveGlobal\("$a",Myself,/i && $byn{$g}{b} =~ /SetGlobal\("IS#SoDMoved","GLOBAL",$n\)/;
    }
    print "camps $camps\n";
    print "order ", (@before ? "bad " . join(",", map { $_->{n} } @before) : "ok"), "\n";
    # Areas that close behind the party in chapter 12 (DEVELOPMENT.md, "SoD
    # areas that close behind the party"): one state for exactly these, with
    # CHAPTER > 11 (in chapters 10-11 the party comes back to BD4100/BD4300,
    # so "wait here" stays there), before the chapter 8+ dismissal. She
    # refuses to leave, as vanilla companions do in BD4700: no reply, every
    # transition rejoins her, nothing moves her (BD3000, the last camp, is out
    # of reach from chapter 11 on).
    my @shut = qw(BD4100 BD4300 BD4400 BD4500 BD4600 BD4601 BD4700);
    my @cs = grep { $_->{t} =~ /Global\("IS#KickedOut","GLOBAL",0\)/ && $_->{t} =~ /GlobalGT\("CHAPTER","GLOBAL",11\)/
                    && $_->{t} =~ /AreaCheck\(/i } @trig;
    my $shut = "ok";
    if (@cs != 1) { $shut = "want one closed-area dismissal state, found " . scalar(@cs) }
    else {
      my $c = $cs[0];
      my @got = sort map { uc } $c->{t} =~ /AreaCheck\("([^"]+)"\)/gi;
      my ($or) = $c->{t} =~ /OR\((\d+)\)/;
      $shut = "areas " . join(",", @got) unless join(",", @got) eq join(",", sort @shut) && defined $or && $or == @shut && $c->{t} !~ /!AreaCheck/i;
      $shut = "not before the chapter 8+ dismissal" if $shut eq "ok" && !($march && $w->($c) < $w->($march));
      my @tr = $c->{b} =~ /^\s*IF ~[^~]*~ THEN/mg;
      $shut = "a reply (she must refuse to leave)" if $shut eq "ok" && $c->{b} =~ /\bREPLY\b/;
      $shut = "want one transition, found " . scalar(@tr) if $shut eq "ok" && @tr != 1;
      $shut = "does not rejoin her (JoinParty() ... EXIT)" if $shut eq "ok" && $c->{b} !~ /JoinParty\(\)[^~]*~\s*EXIT/;
      $shut = "moves her" if $shut eq "ok" && $c->{b} =~ /MoveGlobal\(|GOTO/;
    }
    print "shut $shut\n";
    # BD3000 only at bd_npc_camp_chapter 4: from chapter 11 (5) the party
    # cannot travel back to the camp.
    my $c3 = "ok";
    if ($march) {
      while ($march->{b} =~ /IF ~([^~]*)~ THEN REPLY #\d+[^\n]*GOTO (\d+)/g) {
        my ($t, $g) = ($1, $2);
        next unless $byn{$g} && $byn{$g}{b} =~ /MoveGlobal\("BD3000"/i;
        $c3 = "BD3000 reply without bd_npc_camp_chapter 4" unless $t =~ /^\s*Global\("bd_npc_camp_chapter","GLOBAL",4\)/;
      }
    }
    print "camp3000 $c3\n";
  ' "$1")
  echo "$r" | grep -q '^reunion ok' || fail "IS#ISOLP: no reunion state (IS#SoDMet 0, CHAPTER > 7) that offers JoinParty()"
  echo "$r" | grep -q '^closed ok' || fail "IS#ISOLP: no chapter 13 state without JoinParty() ($(echo "$r" | grep '^closed'))"
  echo "$r" | grep -q '^camps ok' || fail "IS#ISOLP: chapter 8+ dismissal does not send her to each camp ($(echo "$r" | grep '^camps'))"
  echo "$r" | grep -q '^camp3000 ok' || fail "IS#ISOLP: chapter 8+ dismissal ($(echo "$r" | grep '^camp3000'))"
  echo "$r" | grep -q '^shut ok' || fail "IS#ISOLP: dismissal in SoD areas that close behind the party ($(echo "$r" | grep '^shut'))"
  echo "$r" | grep -q '^closed missing' || echo "$r" | grep -q '^order ok' ||
    fail "IS#ISOLP: states that can join are evaluated before the chapter 13 state ($(echo "$r" | grep '^order'))"
}
