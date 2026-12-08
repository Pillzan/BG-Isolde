// Life arc, stage 2 (SoD): she counts the dead after the battles. Two banters
// with the player in IS#ISOLB at IS#Arc 10 and 11, and one with Jaheira, the
// SoD companion she has no SoD banter with (the other nine have one). Text:
// tra/english/sod.tra @7500-@7599. Compiled by lib/sod.tpa with
// EVALUATE_BUFFER after bg1/dlg/sod_banters.d.
//
// Player banters: the counter IS#Arc picks the banter, as in bg1/dlg/arc.d. The
// floor to 10 is raised in the SoD area scripts (bg1/baf/sod_move.baf) once an
// Isolde who has travelled with the party sees SoD, so an Isolde who skipped
// stage 1 starts here. SoD conditions as her other SoD banters: CHAPTER above 7
// and below 13 (on EET chapters from 13 are SoA's). The second needs chapter 10
// or later, and both the real-time timer IS#ArcTimer that every opening sets
// (%is_banter_delay% s), so a save that starts the arc late never plays two in
// a row. They do not read the romance or the quest. Same quiet-moment guards as
// the BG1 arc banters (no combat, no enemy in sight, not asleep).
//
// Jaheira: Isolde opens (IS#ISOLB); Jaheira answers from her SoD join file
// (%is_sod_j_JAHEIRA%: BDJAHEIJ on BG:EE, JAHEIRAJ on EET). Gate
// GlobalGT("IS#Arc","GLOBAL",9) (the stage has begun), played once by
// IS#ArcBJaheira1; it never changes IS#Arc. No line assumes anything about
// Khalid or the cycle (her other banters with her) or her SoD state.

APPEND ~IS#ISOLB~

IF ~IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
!StateCheck("IS#ISOL",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
GlobalGT("CHAPTER","GLOBAL",7)
GlobalLT("CHAPTER","GLOBAL",13)
RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")
Global("IS#Arc","GLOBAL",10)~ THEN BEGIN is_arc2_1
  SAY @7500
  IF ~~ THEN DO ~SetGlobal("IS#Arc","GLOBAL",11) RealSetGlobalTimer("IS#ArcTimer","GLOBAL",%is_banter_delay%)~ GOTO is_arc2_1_q
END

IF ~~ THEN BEGIN is_arc2_1_q
  SAY @7501 = @7502
  IF ~~ THEN REPLY @7503 GOTO is_arc2_1_a
  IF ~~ THEN REPLY @7504 GOTO is_arc2_1_b
  IF ~~ THEN REPLY @7505 GOTO is_arc2_1_c
END

IF ~~ THEN BEGIN is_arc2_1_a SAY @7506 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc2_1_b SAY @7507 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc2_1_c SAY @7508 IF ~~ THEN EXIT END

IF ~IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
!StateCheck("IS#ISOL",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
GlobalGT("CHAPTER","GLOBAL",7)
GlobalLT("CHAPTER","GLOBAL",13)
RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")
GlobalGT("CHAPTER","GLOBAL",9)
Global("IS#Arc","GLOBAL",11)~ THEN BEGIN is_arc2_2
  SAY @7510
  IF ~~ THEN DO ~SetGlobal("IS#Arc","GLOBAL",12) RealSetGlobalTimer("IS#ArcTimer","GLOBAL",%is_banter_delay%)~ GOTO is_arc2_2_q
END

IF ~~ THEN BEGIN is_arc2_2_q
  SAY @7511 = @7512
  IF ~~ THEN REPLY @7513 GOTO is_arc2_2_a
  IF ~~ THEN REPLY @7514 GOTO is_arc2_2_b
  IF ~~ THEN REPLY @7515 GOTO is_arc2_2_c
END

IF ~~ THEN BEGIN is_arc2_2_a SAY @7516 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc2_2_b SAY @7517 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc2_2_c SAY @7518 IF ~~ THEN EXIT END

END

// --- Jaheira: the stone (Isolde opens) ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
IsValidForPartyDialogue("JAHEIRA")
See("JAHEIRA")
CombatCounter(0)
!See([ENEMY])
GlobalGT("IS#Arc","GLOBAL",9)
Global("IS#ArcBJaheira1","GLOBAL",0)~ THEN ~IS#ISOLB~ is_arc2_jaheira
  @7520 DO ~SetGlobal("IS#ArcBJaheira1","GLOBAL",1)~
  == ~%is_sod_j_JAHEIRA%~ @7521
  == ~IS#ISOLB~ @7522
  == ~%is_sod_j_JAHEIRA%~ @7523
  == ~IS#ISOLB~ @7524
  == ~%is_sod_j_JAHEIRA%~ @7525
  == ~IS#ISOLB~ @7526
  == ~%is_sod_j_JAHEIRA%~ @7527
EXIT
