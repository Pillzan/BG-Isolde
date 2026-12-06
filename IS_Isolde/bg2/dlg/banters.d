// Isolde's banters with the vanilla SoA companions. Text: bg2_banters.tra.
//
// IS#I2B is her banter file (registered in INTERDIA.2DA by lib/bg2.tpa); this
// file creates it. Banters that open with a companion's line are appended to
// that companion's own banter file instead, so they fire when the engine picks
// that companion. Each banter plays once, guarded by its own IS#I2B<Name>
// global, and only while both can talk (InParty, IsValidForPartyDialogue, See).
// The banters with Elara Dawnshield are in elara.d.
//
// Companion banter files and script names (INTERDIA.2DA, BG2:EE):
//   BKELDOR Keldorn   BJAHEIR Jaheira   BMINSC  Minsc     BIMOEN2 Imoen2
//   BAERIE  Aerie     BANOMEN Anomen    BVICONI Viconia   BEDWIN  Edwin
//   BKORGAN Korgan

BEGIN ~IS#I2B~

// --- 1. Keldorn: the bluntest pen (Keldorn opens) -----------------------------
// His last lines depend on the quest: still searching (IS#I2Quest below 10) or
// resolved (10 Rest, 11/12 Mortality, 13 Acceptance).
CHAIN IF ~InParty("IS#I2")
IsValidForPartyDialogue("IS#I2")
See("IS#I2")
Global("IS#I2BKeldorn","GLOBAL",0)~ THEN ~BKELDOR~ is_i2_keldorn
  @3500 DO ~SetGlobal("IS#I2BKeldorn","GLOBAL",1)~
  == ~IS#I2B~ @3501
  == ~BKELDOR~ @3502
  == ~IS#I2B~ @3503
  == ~BKELDOR~ IF ~GlobalLT("IS#I2Quest","GLOBAL",10)~ THEN @3504
  == ~IS#I2B~ IF ~GlobalLT("IS#I2Quest","GLOBAL",10)~ THEN @3505
  == ~BKELDOR~ IF ~GlobalLT("IS#I2Quest","GLOBAL",10)~ THEN @3506
  == ~BKELDOR~ IF ~GlobalGT("IS#I2Quest","GLOBAL",9)~ THEN @3507
  == ~IS#I2B~ IF ~GlobalGT("IS#I2Quest","GLOBAL",9)~ THEN @3508
  == ~BKELDOR~ IF ~GlobalGT("IS#I2Quest","GLOBAL",9)~ THEN @3509
EXIT

// --- 2. Jaheira: the words over Khalid (Isolde opens) --------------------------
CHAIN IF ~InParty("Jaheira")
IsValidForPartyDialogue("Jaheira")
See("Jaheira")
Global("IS#I2BJaheira","GLOBAL",0)~ THEN ~IS#I2B~ is_i2_jaheira
  @3530 DO ~SetGlobal("IS#I2BJaheira","GLOBAL",1)~
  == ~BJAHEIR~ @3531
  == ~IS#I2B~ @3532
  == ~BJAHEIR~ @3533
  == ~IS#I2B~ @3534
  == ~BJAHEIR~ @3535
  == ~IS#I2B~ @3536
EXIT

// --- 3. Minsc: Dynaheir's name (Minsc opens) -----------------------------------
CHAIN IF ~InParty("IS#I2")
IsValidForPartyDialogue("IS#I2")
See("IS#I2")
Global("IS#I2BMinsc","GLOBAL",0)~ THEN ~BMINSC~ is_i2_minsc
  @3560 DO ~SetGlobal("IS#I2BMinsc","GLOBAL",1)~
  == ~IS#I2B~ @3561
  == ~BMINSC~ @3562
  == ~IS#I2B~ @3563
  == ~BMINSC~ @3564
  == ~IS#I2B~ @3565
  == ~BMINSC~ @3566
  == ~IS#I2B~ @3567
EXIT

// --- 4. Imoen: half a soul (Imoen opens) ---------------------------------------
// Imoen rejoins only after Spellhold, so her soul is already taken.
CHAIN IF ~InParty("IS#I2")
IsValidForPartyDialogue("IS#I2")
See("IS#I2")
Global("IS#I2BImoen","GLOBAL",0)~ THEN ~BIMOEN2~ is_i2_imoen
  @3590 DO ~SetGlobal("IS#I2BImoen","GLOBAL",1)~
  == ~IS#I2B~ @3591
  == ~BIMOEN2~ @3592
  == ~IS#I2B~ @3593
  == ~BIMOEN2~ @3594
  == ~IS#I2B~ @3595
  == ~BIMOEN2~ @3596
  == ~IS#I2B~ @3597
EXIT

// --- 5. Aerie: a goodbye to her wings (Isolde opens) ---------------------------
CHAIN IF ~InParty("Aerie")
IsValidForPartyDialogue("Aerie")
See("Aerie")
Global("IS#I2BAerie","GLOBAL",0)~ THEN ~IS#I2B~ is_i2_aerie
  @3620 DO ~SetGlobal("IS#I2BAerie","GLOBAL",1)~
  == ~BAERIE~ @3621
  == ~IS#I2B~ @3622
  == ~BAERIE~ @3623
  == ~IS#I2B~ @3624
  == ~BAERIE~ @3625
  == ~IS#I2B~ @3626
  == ~BAERIE~ @3627
EXIT

// --- 6. Anomen: counting the dead (Anomen opens) -------------------------------
// Before his knighthood test: he still calls himself a squire.
CHAIN IF ~InParty("IS#I2")
IsValidForPartyDialogue("IS#I2")
See("IS#I2")
Global("AnomenIsKnight","GLOBAL",0)
Global("IS#I2BAnomen","GLOBAL",0)~ THEN ~BANOMEN~ is_i2_anomen
  @3650 DO ~SetGlobal("IS#I2BAnomen","GLOBAL",1)~
  == ~IS#I2B~ @3651
  == ~BANOMEN~ @3652
  == ~IS#I2B~ @3653
  == ~BANOMEN~ @3654
  == ~IS#I2B~ @3655
  == ~BANOMEN~ @3656
  == ~IS#I2B~ @3657
EXIT

// --- 7. Viconia: remembering and forgetting (Viconia opens) --------------------
CHAIN IF ~InParty("IS#I2")
IsValidForPartyDialogue("IS#I2")
See("IS#I2")
Global("IS#I2BViconia","GLOBAL",0)~ THEN ~BVICONI~ is_i2_viconia
  @3680 DO ~SetGlobal("IS#I2BViconia","GLOBAL",1)~
  == ~IS#I2B~ @3681
  == ~BVICONI~ @3682
  == ~IS#I2B~ @3683
  == ~BVICONI~ @3684
  == ~IS#I2B~ @3685
  == ~BVICONI~ @3686
  == ~IS#I2B~ @3687
EXIT

// --- 8. Edwin: lichdom (Edwin opens) -------------------------------------------
CHAIN IF ~InParty("IS#I2")
IsValidForPartyDialogue("IS#I2")
See("IS#I2")
Global("IS#I2BEdwin","GLOBAL",0)~ THEN ~BEDWIN~ is_i2_edwin
  @3710 DO ~SetGlobal("IS#I2BEdwin","GLOBAL",1)~
  == ~IS#I2B~ @3711
  == ~BEDWIN~ @3712
  == ~IS#I2B~ @3713
  == ~BEDWIN~ @3714
  == ~IS#I2B~ @3715
  == ~BEDWIN~ @3716
EXIT

// --- 9. Korgan: the seating plan (Isolde opens) --------------------------------
CHAIN IF ~InParty("Korgan")
IsValidForPartyDialogue("Korgan")
See("Korgan")
Global("IS#I2BKorgan","GLOBAL",0)~ THEN ~IS#I2B~ is_i2_korgan
  @3740 DO ~SetGlobal("IS#I2BKorgan","GLOBAL",1)~
  == ~BKORGAN~ @3741
  == ~IS#I2B~ @3742
  == ~BKORGAN~ @3743
  == ~IS#I2B~ @3744
  == ~BKORGAN~ @3745
  == ~IS#I2B~ @3746
EXIT
