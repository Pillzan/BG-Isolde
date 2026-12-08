// Life arc, stages 3, 4 and 5 (Shadows of Amn): seven banters with the player in
// IS#I2B (her SoA banter file, created by banters.d, which is compiled first) and
// eleven with companions in the companions' own banter files. Text:
// tra/english/bg2_arc.tra @7600-@8099 (the two Elara friendship banters are in
// elara.d, @8100-@8119). Compiled with EVALUATE_BUFFER (%is_dv% is
// her script name: IS#I2 on BG2:EE, IS#ISOL on EET).
//
// Player banters: the counter IS#Arc picks the banter (floors in IS#I2.BCS: 20 at
// chapter 2, 30 at chapter 4 once banter 22 has played, 40 at chapter 6 once
// banter 31 has played). Each state needs its
// exact value and raises it by one, so they play in order. Every opening also
// needs the real-time timer IS#ArcTimer, which the previous banter (or the last
// banter of the earlier stage) set to %is_banter_delay% seconds, so a save that
// starts a stage late never plays two in a row. The quiet-moment guards are those
// of her BG1 and SoD arc banters. Nothing here reads IS#Arc below 20.
//
// Variants: no line touches Aldren, her quest (IS#I2Quest) or the romance, so
// the banters hold for every outcome and every romance state, and no opener reads
// them (arc_open_free).
//
// Stage 5 (IS#Arc 40-41, planning a future for the first time): her first plan for
// her own life, and nothing in it is shared with the player, so the two banters
// hold for every romance state; they read neither the romance nor the quest.
// Facts they keep: Wenna and her grandson (stage 3), Tobin's family (stage 3-4).
//
// Companion banters: CHAINs that never touch IS#Arc. They need the stage to be
// reached (GlobalGT 19 for stage 3, 29 for stage 4, so the floor has risen) and
// their own played-once global IS#ArcB<Name><n>. The companions open, so each CHAIN
// lives in the companion's banter file (INTERDIA.2DA, BG2:EE and EET alike):
// BKELDOR, BVALYGA, BNALIA (stage 3), BANOMEN, BCERND, BMAZZY (stage 4), BHAERDA,
// BJAN, BMINSC, BVALYGA (a second one), BAERIE (stage 5). Stage 5 has no
// Viconia, Edwin or Imoen (she already has a banter with each, banters.d) and no
// Yoshimo (he leaves the party before the stage's floor, Chapter 6, can lift);
// they are Haer'Dalis, Jan, Minsc, Valygar and Aerie instead. Each stage 5 line
// holds whether or not the player banters 40-41 have played.
// Keldorn: an old comrade, no family. Anomen: no rank (knight or squire), so it
// holds on both paths. Valygar: no ancestry. Nalia: no word of her house.

APPEND ~IS#I2B~

// --- Stage 3 (IS#Arc 20-22): home in Athkatla, old friends who have aged ------
IF ~IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
!StateCheck("%is_dv%",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")
Global("IS#Arc","GLOBAL",20)~ THEN BEGIN is_arc3_1
  SAY @7600
  IF ~~ THEN DO ~SetGlobal("IS#Arc","GLOBAL",21) RealSetGlobalTimer("IS#ArcTimer","GLOBAL",%is_banter_delay%)~ GOTO is_arc3_1_q
END

IF ~~ THEN BEGIN is_arc3_1_q
  SAY @7601 = @7602
  IF ~~ THEN REPLY @7603 GOTO is_arc3_1_a
  IF ~~ THEN REPLY @7604 GOTO is_arc3_1_b
  IF ~~ THEN REPLY @7605 GOTO is_arc3_1_c
END

IF ~~ THEN BEGIN is_arc3_1_a SAY @7606 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc3_1_b SAY @7607 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc3_1_c SAY @7608 IF ~~ THEN EXIT END

IF ~IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
!StateCheck("%is_dv%",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")
Global("IS#Arc","GLOBAL",21)~ THEN BEGIN is_arc3_2
  SAY @7610
  IF ~~ THEN DO ~SetGlobal("IS#Arc","GLOBAL",22) RealSetGlobalTimer("IS#ArcTimer","GLOBAL",%is_banter_delay%)~ GOTO is_arc3_2_q
END

IF ~~ THEN BEGIN is_arc3_2_q
  SAY @7611 = @7612
  IF ~~ THEN REPLY @7613 GOTO is_arc3_2_a
  IF ~~ THEN REPLY @7614 GOTO is_arc3_2_b
  IF ~~ THEN REPLY @7615 GOTO is_arc3_2_c
END

IF ~~ THEN BEGIN is_arc3_2_a SAY @7616 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc3_2_b SAY @7617 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc3_2_c SAY @7618 IF ~~ THEN EXIT END

IF ~IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
!StateCheck("%is_dv%",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")
Global("IS#Arc","GLOBAL",22)~ THEN BEGIN is_arc3_3
  SAY @7620
  IF ~~ THEN DO ~SetGlobal("IS#Arc","GLOBAL",23) RealSetGlobalTimer("IS#ArcTimer","GLOBAL",%is_banter_delay%)~ GOTO is_arc3_3_q
END

IF ~~ THEN BEGIN is_arc3_3_q
  SAY @7621 = @7622
  IF ~~ THEN REPLY @7623 GOTO is_arc3_3_a
  IF ~~ THEN REPLY @7624 GOTO is_arc3_3_b
  IF ~~ THEN REPLY @7625 GOTO is_arc3_3_c
END

IF ~~ THEN BEGIN is_arc3_3_a SAY @7626 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc3_3_b SAY @7627 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc3_3_c SAY @7628 IF ~~ THEN EXIT END

// --- Stage 4 (IS#Arc 30-31): the half-elf's lifespan, who she will outlive -----
IF ~IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
!StateCheck("%is_dv%",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")
Global("IS#Arc","GLOBAL",30)~ THEN BEGIN is_arc4_1
  SAY @7650
  IF ~~ THEN DO ~SetGlobal("IS#Arc","GLOBAL",31) RealSetGlobalTimer("IS#ArcTimer","GLOBAL",%is_banter_delay%)~ GOTO is_arc4_1_q
END

IF ~~ THEN BEGIN is_arc4_1_q
  SAY @7651 = @7652
  IF ~~ THEN REPLY @7653 GOTO is_arc4_1_a
  IF ~~ THEN REPLY @7654 GOTO is_arc4_1_b
  IF ~~ THEN REPLY @7655 GOTO is_arc4_1_c
END

IF ~~ THEN BEGIN is_arc4_1_a SAY @7656 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc4_1_b SAY @7657 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc4_1_c SAY @7658 IF ~~ THEN EXIT END

IF ~IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
!StateCheck("%is_dv%",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")
Global("IS#Arc","GLOBAL",31)~ THEN BEGIN is_arc4_2
  SAY @7660
  IF ~~ THEN DO ~SetGlobal("IS#Arc","GLOBAL",32) RealSetGlobalTimer("IS#ArcTimer","GLOBAL",%is_banter_delay%)~ GOTO is_arc4_2_q
END

IF ~~ THEN BEGIN is_arc4_2_q
  SAY @7661 = @7662
  IF ~~ THEN REPLY @7663 GOTO is_arc4_2_a
  IF ~~ THEN REPLY @7664 GOTO is_arc4_2_b
  IF ~~ THEN REPLY @7665 GOTO is_arc4_2_c
END

IF ~~ THEN BEGIN is_arc4_2_a SAY @7666 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc4_2_b SAY @7667 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc4_2_c SAY @7668 IF ~~ THEN EXIT END

// --- Stage 5 (IS#Arc 40-41): planning a future for the first time ----------------
IF ~IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
!StateCheck("%is_dv%",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")
Global("IS#Arc","GLOBAL",40)~ THEN BEGIN is_arc5_1
  SAY @7900
  IF ~~ THEN DO ~SetGlobal("IS#Arc","GLOBAL",41) RealSetGlobalTimer("IS#ArcTimer","GLOBAL",%is_banter_delay%)~ GOTO is_arc5_1_q
END

IF ~~ THEN BEGIN is_arc5_1_q
  SAY @7901 = @7902
  IF ~~ THEN REPLY @7903 GOTO is_arc5_1_a
  IF ~~ THEN REPLY @7904 GOTO is_arc5_1_b
  IF ~~ THEN REPLY @7905 GOTO is_arc5_1_c
END

IF ~~ THEN BEGIN is_arc5_1_a SAY @7906 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc5_1_b SAY @7907 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc5_1_c SAY @7908 IF ~~ THEN EXIT END

IF ~IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
!StateCheck("%is_dv%",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")
Global("IS#Arc","GLOBAL",41)~ THEN BEGIN is_arc5_2
  SAY @7910
  IF ~~ THEN DO ~SetGlobal("IS#Arc","GLOBAL",42) RealSetGlobalTimer("IS#ArcTimer","GLOBAL",%is_banter_delay%)~ GOTO is_arc5_2_q
END

IF ~~ THEN BEGIN is_arc5_2_q
  SAY @7911 = @7912
  IF ~~ THEN REPLY @7913 GOTO is_arc5_2_a
  IF ~~ THEN REPLY @7914 GOTO is_arc5_2_b
  IF ~~ THEN REPLY @7915 GOTO is_arc5_2_c
END

IF ~~ THEN BEGIN is_arc5_2_a SAY @7916 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc5_2_b SAY @7917 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc5_2_c SAY @7918 IF ~~ THEN EXIT END

END

// --- Stage 3, Keldorn: sitting with an old comrade (Keldorn opens; no family) --
CHAIN IF ~InParty("%is_dv%")
IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
GlobalGT("IS#Arc","GLOBAL",19)
Global("IS#ArcBKeldorn1","GLOBAL",0)~ THEN ~BKELDOR~ is_arc3_keldorn
  @7700 DO ~SetGlobal("IS#ArcBKeldorn1","GLOBAL",1)~
  == ~IS#I2B~ @7701
  == ~BKELDOR~ @7702
  == ~IS#I2B~ @7703
  == ~BKELDOR~ @7704
  == ~IS#I2B~ @7705
EXIT

// --- Stage 3, Valygar: being known in a city (Valygar opens; no ancestry) --
CHAIN IF ~InParty("%is_dv%")
IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
GlobalGT("IS#Arc","GLOBAL",19)
Global("IS#ArcBValygar1","GLOBAL",0)~ THEN ~BVALYGA~ is_arc3_valygar
  @7720 DO ~SetGlobal("IS#ArcBValygar1","GLOBAL",1)~
  == ~IS#I2B~ @7721
  == ~BVALYGA~ @7722
  == ~IS#I2B~ @7723
  == ~BVALYGA~ @7724
  == ~IS#I2B~ @7725
  == ~BVALYGA~ @7726
EXIT

// --- Stage 3, Nalia: a jar of plums (Nalia opens; no word of her house) --
CHAIN IF ~InParty("%is_dv%")
IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
GlobalGT("IS#Arc","GLOBAL",19)
Global("IS#ArcBNalia1","GLOBAL",0)~ THEN ~BNALIA~ is_arc3_nalia
  @7740 DO ~SetGlobal("IS#ArcBNalia1","GLOBAL",1)~
  == ~IS#I2B~ @7741
  == ~BNALIA~ @7742
  == ~IS#I2B~ @7743
  == ~BNALIA~ @7744
  == ~IS#I2B~ @7745
EXIT

// --- Stage 4, Anomen: a short life and a long one (Anomen opens; no rank, so it holds for a knight and a squire) --
CHAIN IF ~InParty("%is_dv%")
IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
GlobalGT("IS#Arc","GLOBAL",29)
Global("IS#ArcBAnomen1","GLOBAL",0)~ THEN ~BANOMEN~ is_arc4_anomen
  @7760 DO ~SetGlobal("IS#ArcBAnomen1","GLOBAL",1)~
  == ~IS#I2B~ @7761
  == ~BANOMEN~ @7762
  == ~IS#I2B~ @7763
  == ~BANOMEN~ @7764
  == ~IS#I2B~ @7765
  == ~BANOMEN~ @7766
EXIT

// --- Stage 4, Cernd: the yew (Cernd opens) --
CHAIN IF ~InParty("%is_dv%")
IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
GlobalGT("IS#Arc","GLOBAL",29)
Global("IS#ArcBCernd1","GLOBAL",0)~ THEN ~BCERND~ is_arc4_cernd
  @7780 DO ~SetGlobal("IS#ArcBCernd1","GLOBAL",1)~
  == ~IS#I2B~ @7781
  == ~BCERND~ @7782
  == ~IS#I2B~ @7783
  == ~BCERND~ @7784
  == ~IS#I2B~ @7785
EXIT

// --- Stage 4, Mazzy: the back of the room and the wall (Mazzy opens) --
CHAIN IF ~InParty("%is_dv%")
IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
GlobalGT("IS#Arc","GLOBAL",29)
Global("IS#ArcBMazzy1","GLOBAL",0)~ THEN ~BMAZZY~ is_arc4_mazzy
  @7800 DO ~SetGlobal("IS#ArcBMazzy1","GLOBAL",1)~
  == ~IS#I2B~ @7801
  == ~BMAZZY~ @7802
  == ~IS#I2B~ @7803
  == ~BMAZZY~ @7804
  == ~IS#I2B~ @7805
EXIT

// --- Stage 5, Haer'Dalis: the chorus (Haer'Dalis opens) --
CHAIN IF ~InParty("%is_dv%")
IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
GlobalGT("IS#Arc","GLOBAL",39)
Global("IS#ArcBHaerdalis1","GLOBAL",0)~ THEN ~BHAERDA~ is_arc5_haerdalis
  @7940 DO ~SetGlobal("IS#ArcBHaerdalis1","GLOBAL",1)~
  == ~IS#I2B~ @7941
  == ~BHAERDA~ @7942
  == ~IS#I2B~ @7943
  == ~BHAERDA~ @7944
  == ~IS#I2B~ @7945
  == ~BHAERDA~ @7946
EXIT

// --- Stage 5, Jan: a plan or a scheme (Jan opens) --
CHAIN IF ~InParty("%is_dv%")
IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
GlobalGT("IS#Arc","GLOBAL",39)
Global("IS#ArcBJan1","GLOBAL",0)~ THEN ~BJAN~ is_arc5_jan
  @7960 DO ~SetGlobal("IS#ArcBJan1","GLOBAL",1)~
  == ~IS#I2B~ @7961
  == ~BJAN~ @7962
  == ~IS#I2B~ @7963
  == ~BJAN~ @7964
  == ~IS#I2B~ @7965
  == ~BJAN~ @7966
EXIT

// --- Stage 5, Minsc: a sunflower seed (Minsc opens) --
CHAIN IF ~InParty("%is_dv%")
IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
GlobalGT("IS#Arc","GLOBAL",39)
Global("IS#ArcBMinsc2","GLOBAL",0)~ THEN ~BMINSC~ is_arc5_minsc
  @7980 DO ~SetGlobal("IS#ArcBMinsc2","GLOBAL",1)~
  == ~IS#I2B~ @7981
  == ~BMINSC~ @7982
  == ~IS#I2B~ @7983
  == ~BMINSC~ @7984
  == ~IS#I2B~ @7985
  == ~BMINSC~ @7986
EXIT

// --- Stage 5, Valygar: a cabin with a window (Valygar opens; second banter, no ancestry) --
CHAIN IF ~InParty("%is_dv%")
IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
GlobalGT("IS#Arc","GLOBAL",39)
Global("IS#ArcBValygar2","GLOBAL",0)~ THEN ~BVALYGA~ is_arc5_valygar
  @8000 DO ~SetGlobal("IS#ArcBValygar2","GLOBAL",1)~
  == ~IS#I2B~ @8001
  == ~BVALYGA~ @8002
  == ~IS#I2B~ @8003
  == ~BVALYGA~ @8004
  == ~IS#I2B~ @8005
  == ~BVALYGA~ @8006
  == ~IS#I2B~ @8007
EXIT

// --- Stage 5, Aerie: a list with two lines (Aerie opens) --
CHAIN IF ~InParty("%is_dv%")
IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
GlobalGT("IS#Arc","GLOBAL",39)
Global("IS#ArcBAerie1","GLOBAL",0)~ THEN ~BAERIE~ is_arc5_aerie
  @8020 DO ~SetGlobal("IS#ArcBAerie1","GLOBAL",1)~
  == ~IS#I2B~ @8021
  == ~BAERIE~ @8022
  == ~IS#I2B~ @8023
  == ~BAERIE~ @8024
  == ~IS#I2B~ @8025
  == ~BAERIE~ @8026
EXIT
