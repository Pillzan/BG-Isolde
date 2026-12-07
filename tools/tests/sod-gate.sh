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

# --- SoD banters and interjections (bg1/dlg/sod_banters.d, sod_elara.d,
# sod_interjections.d) ------------------------------------------------------

# sod_interjections OUTDIR JOIN: six I_C_T lines into SoD scenes. For each
# (scene file, state, global, phrase): the decompiled scene has, in that state,
# a transition guarded by Global(<global>,0), InParty("IS#ISOL") and
# IsValidForPartyDialogue("IS#ISOL") that sets the global to 1 and goes
# EXTERN to JOIN (IS#ISOLJ on BG:EE, IS#I2J on EET: the file EET_end merges
# join files into), and JOIN has a state with her line.
sod_interjections() {
  r=$(perl -e '
    my ($o, $join) = @ARGV;
    sub slurp { my $f = shift; open my $h, "<", $f or return undef; local $/; my $t = <$h>; return $t }
    sub states { my $t = shift; my %s;
      while ($t =~ /THEN BEGIN (\w+)\n(.*?)(?=^IF |\z)/msg) { $s{$1} = $2 } return %s }
    my $jt = slurp("$o/$join.d");
    print "nojoin\n" and exit unless defined $jt;
    my %js = states($jt);
    my @spec = (
      ["BDLIIA", 2, "IS#SoDI1", "A poison that clever"],
      ["BDCAELAR", 26, "IS#SoDI2", "She is not lying"],
      ["BDBENCE", 55, "IS#SoDI3", "Fire in a camp"],
      ["BDCAELAR", 50, "IS#SoDI4", "Everyone who ever filled a mass grave"],
      ["BDHEPHER", 19, "IS#SoDI5", "A soul paid for a soul"],
      ["BDBENCE", 6, "IS#SoDI6", "I have laid out a great many dead"]);
    for my $s (@spec) {
      my ($d, $n, $g, $phrase) = @$s;
      my $t = slurp("$o/$d.d");
      if (!defined $t) { print "missing $d.d\n"; next }
      my %st = states($t);
      if (!defined $st{$n}) { print "nostate $d $n\n"; next }
      # The inserted transition: trigger lines up to its THEN.
      my ($tr, $to);
      while ($st{$n} =~ /IF ~([^~]*)~ THEN DO ~([^~]*)~ EXTERN ~\Q$join\E~ (\d+)/g) {
        my ($t1, $act, $k) = ($1, $2, $3);
        next unless $t1 =~ /Global\("\Q$g\E","GLOBAL",0\)/;
        next unless $act =~ /SetGlobal\("\Q$g\E","GLOBAL",1\)/;
        ($tr, $to) = ($t1, $k);
        last;
      }
      if (!defined $tr) { print "notrans $d $n $g\n"; next }
      print "trigger $d $n $g\n" unless $tr =~ /InParty\("IS#ISOL"\)/ && $tr =~ /IsValidForPartyDialogue\("IS#ISOL"\)/;
      print "noline $d $n $g\n" unless defined $js{$to} && $js{$to} =~ /\Q$phrase\E/;
      print "ok $g\n";
    }' "$1" "$2" 2>&1)
  echo "$r" | grep -q '^nojoin' && { fail "SoD interjections: $2.d was not decompiled"; return; }
  for g in 1 2 3 4 5 6; do
    echo "$r" | grep -q "^ok IS#SoDI$g\$" || fail "SoD interjection IS#SoDI$g: $(echo "$r" | grep -i "IS#SoDI$g\|^missing\|^nostate" | head -3 | tr '\n' ' ')"
  done
  echo "$r" | grep -q '^trigger ' && fail "SoD interjection without InParty and IsValidForPartyDialogue for IS#ISOL: $(echo "$r" | grep '^trigger ')"
}

# sod_banters OUTDIR ELARA STYLE: the five banters with SoD companions (guard
# IS#SoDB<Name>) and, when ELARA is 1, the two with Elara (own counter IS#BElaraSoD 0 and 1, independent of the BG1 series IS#BElara).
# The companions answer from their SoD join files: STYLE bd is BG:EE's
# (BDRASAAJ, BDBAELOJ, BDMINSCJ, BDDORNJ, BDNEERAJ), STYLE eet is EET's own
# BDDIALOG.2DA (RASAADJ, BAELOTHJ, MINSCJ, DORNJ, NEERAJ: BDDORNJ and the like
# are empty stubs there, whose lines nobody speaks).
# Each opening state, wherever it is (IS#ISOLB, the companion's banter file,
# ED#ELARB), starts when the companions can talk and see each other, in SoD
# only (CHAPTER above 7 and below 13), once, and sets its counter.
sod_banters() {
  style=$3
  r=$(perl -e '
    my ($o, $elara, $style) = @ARGV;
    my %text;
    for my $f (glob("$o/*.d")) { open my $h, "<", $f or next; local $/; $text{$f} = <$h> }
    # name, phrase of the opening line, trigger regexes, action regex
    my $sod = qr/GlobalGT\("CHAPTER","GLOBAL",7\)[^~]*GlobalLT\("CHAPTER","GLOBAL",13\)|GlobalLT\("CHAPTER","GLOBAL",13\)[^~]*GlobalGT\("CHAPTER","GLOBAL",7\)/s;
    my @spec;
    for my $c (["Rasaad", "RASAAD", "You were awake before the sentries"],
               ["Baeloth", "BAELOTH", "Baeloth. You have spent a quarter"],
               ["Minsc", "MINSC", "Minsc, how is Boo"],
               ["Dorn", "IS#ISOL", "You spent the night kneeling over crusaders"],
               ["Neera", "IS#ISOL", "Priestess! Question!"]) {
      my ($n, $who, $phrase) = @$c;
      my $other = $who;   # the one the opener must see: the companion, or her
      push @spec, [$n, $phrase, [qr/Global\("IS#SoDB$n","GLOBAL",0\)/, qr/IsValidForPartyDialogue\("$other"\)/, qr/See\("$other"\)/, $sod],
                   qr/SetGlobal\("IS#SoDB$n","GLOBAL",1\)/];
    }
    if ($elara) {
      push @spec, ["Elara9", "You have been quiet since the parley", [qr/Global\("IS#BElaraSoD","GLOBAL",0\)/, qr/IsValidForPartyDialogue\("ED#ELARA"\)/, qr/See\("ED#ELARA"\)/, $sod, qr/GlobalGT\("bd_plot","GLOBAL",174\)/i],
                   qr/IncrementGlobal\("IS#BElaraSoD","GLOBAL",1\)/];
      push @spec, ["Elara10", "may I ask you to teach me something", [qr/Global\("IS#BElaraSoD","GLOBAL",1\)/, qr/IsValidForPartyDialogue\("IS#ISOL"\)/, qr/See\("IS#ISOL"\)/, $sod, qr/GlobalGT\("bd_plot","GLOBAL",174\)/i],
                   qr/IncrementGlobal\("IS#BElaraSoD","GLOBAL",1\)/];
    }
    # The answer of the companion is in the SoD join file.
    my %join = $style eq "eet"
      ? (Rasaad => "RASAADJ", Baeloth => "BAELOTHJ", Minsc => "MINSCJ", Dorn => "DORNJ", Neera => "NEERAJ")
      : (Rasaad => "BDRASAAJ", Baeloth => "BDBAELOJ", Minsc => "BDMINSCJ", Dorn => "BDDORNJ", Neera => "BDNEERAJ");
    my %reply = (Rasaad => "The dawn exercises", Baeloth => "one must look glorious in battle", Minsc => "Boo is thinking, priestess",
                 Dorn => "They carried the Shining Lady", Neera => "I haven\x27t named him yet");
    for my $n (sort keys %join) {
      my $t = $text{"$o/$join{$n}.d"};
      print "nojoin $n $join{$n}\n" and next unless defined $t;
      my $ok = 0;
      while ($t =~ /SAY #\d+ \/\* ~([^~]*)~ \*\//g) { $ok = 1 if index($1, $reply{$n}) >= 0 }
      print "noreply $n $join{$n}\n" unless $ok;
      print "reply $n\n" if $ok;
    }
    for my $s (@spec) {
      my ($n, $phrase, $trig, $act) = @$s; my $found = 0;
      for my $f (keys %text) {
        while ($text{$f} =~ /^IF ~([^~]*)~ THEN BEGIN \w+\n\s*SAY #\d+ \/\* ~([^~]*)~ \*\/(.*?)(?=^IF |\z)/msg) {
          my ($tr, $say, $body) = ($1, $2, $3);
          next unless index($say, $phrase) >= 0;
          $found = 1;
          my @bad = grep { $tr !~ $_ } @$trig;
          print "badtrigger $n ", scalar(@bad), "\n" if @bad;
          print "noaction $n\n" unless $body =~ $act;
          print "ok $n\n" unless @bad || $body !~ $act;
        }
      }
      print "missing $n\n" unless $found;
    }' "$1" "$2" "$3" 2>&1)
  for n in Rasaad Baeloth Minsc Dorn Neera; do
    echo "$r" | grep -q "^ok $n\$" || fail "SoD banter $n: $(echo "$r" | grep " $n\$\| $n " | head -3 | tr '\n' ' ')"
    echo "$r" | grep -q "^reply $n\$" || fail "SoD banter $n: the companion's answer is not in the SoD join file ($style): $(echo "$r" | grep "^no[a-z]* $n " | tr '\n' ' ')"
  done
  if [ "$2" = 1 ]; then
    for n in Elara9 Elara10; do
      echo "$r" | grep -q "^ok $n\$" || fail "SoD banter $n: $(echo "$r" | grep " $n\$\| $n " | head -3 | tr '\n' ' ')"
    done
  fi
}

# sod_dangling OUTDIR: every transfer in the decompiled dialogues (EXTERN ~FILE~
# STATE in any form, "+ cond + @n EXTERN ..." included, and GOTO STATE) names a
# state that exists. The states of every decompiled file are collected into a
# set (their numbers need not be contiguous); targets in files that were not
# decompiled are not checked. Fails when it checked nothing.
sod_dangling() {
  r=$(perl -e '
    my %set; my %txt;
    for my $f (glob("$ARGV[0]/*.d")) {
      (my $b = $f) =~ s{.*/}{}; $b =~ s/\.d$//i; $b = uc $b;
      open my $h, "<", $f or next; local $/; my $t = <$h>;
      $t =~ s{/\*.*?\*/}{}gs;           # SAY and REPLY texts are in comments
      $txt{$b} = $t;
      $set{$b}{$1} = 1 while $t =~ /THEN BEGIN (\w+)/g;
    }
    my ($checked, $bad) = (0, 0);
    for my $b (sort keys %txt) {
      my $t = $txt{$b};
      while ($t =~ /EXTERN\s+~([^~]+)~\s+(\w+)/g) {
        my ($to, $s) = (uc $1, $2);
        next unless exists $set{$to};
        $checked++;
        if (!$set{$to}{$s}) { print "dangling $b: EXTERN ~$to~ $s\n"; $bad++ }
      }
      while ($t =~ /\bGOTO\s+(\w+)/g) {
        my $s = $1; $checked++;
        if (!$set{$b}{$s}) { print "dangling $b: GOTO $s\n"; $bad++ }
      }
    }
    print "checked $checked\n";' "$1" 2>&1)
  echo "$r" | grep '^dangling' | head -10 | while read -r l; do echo "check: $l"; done
  echo "$r" | grep -q '^dangling' && FAILED=1
  n=$(echo "$r" | sed -n 's/^checked //p')
  [ "${n:-0}" -gt 100 ] || fail "dangling-transfer check examined only ${n:-0} transfers"
  echo "sod_dangling: $n transfers checked"
}
