// Life arc, stage 1 (BG1): four banters with the player in IS#ISOLB, her banter
// file (created by banters.d, which is compiled first), and four with
// companions that open in the companions' own banter files. Text:
// tra/english/bg1_arc.tra @7300-@7499. Compiled with EVALUATE_BUFFER (the
// companions' file names differ on EET: %is_dlg_BMINSC%).
//
// Player banters: the counter IS#Arc (floors in her override scripts) picks the
// banter. Each state needs its exact value and raises it by one, so they play in
// order. They are spaced by chapter (banters 2-4 need CHAPTER 2+, 3+, 5+) and by
// the real-time timer IS#ArcTimer (%is_banter_delay% s, set by each opening), so
// a save that starts the arc late never plays two in a row. Gated like her other
// BG1 banters (CHAPTER below 8, SOD_fromimport 0); the SoD floor (IS#Arc 10)
// keeps them out of SoD in any case. They do not read the romance or the quest:
// the arc plays for every player. Like Elara's arc, each opening state speaks the
// first line, raises the counter and moves on to the question and the replies.
//
// Companion banters: each opens when the engine picks the companion, needs
// GlobalGT("IS#Arc","GLOBAL",-1) (always true: stage 1 has no floor, the gate
// marks it as an arc banter) and its own played-once global IS#ArcB<Name><n>.
// They never change IS#Arc. Banter files and script names: BKHALI, BMINSC,
// BDYNAH, BAJANT (is_dlg_ names; BMINSC is BMINSC_ on EET).

APPEND ~IS#ISOLB~

IF ~IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
!StateCheck("IS#ISOL",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")
Global("IS#Arc","GLOBAL",0)~ THEN BEGIN is_arc1_1
  SAY @7300
  IF ~~ THEN DO ~SetGlobal("IS#Arc","GLOBAL",1) RealSetGlobalTimer("IS#ArcTimer","GLOBAL",%is_banter_delay%)~ GOTO is_arc1_1_q
END

IF ~~ THEN BEGIN is_arc1_1_q
  SAY @7301 = @7302
  IF ~~ THEN REPLY @7303 GOTO is_arc1_1_a
  IF ~~ THEN REPLY @7304 GOTO is_arc1_1_b
  IF ~~ THEN REPLY @7305 GOTO is_arc1_1_c
END

IF ~~ THEN BEGIN is_arc1_1_a SAY @7306 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc1_1_b SAY @7307 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc1_1_c SAY @7308 IF ~~ THEN EXIT END

IF ~IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
!StateCheck("IS#ISOL",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")
GlobalGT("CHAPTER","GLOBAL",1)
Global("IS#Arc","GLOBAL",1)~ THEN BEGIN is_arc1_2
  SAY @7310
  IF ~~ THEN DO ~SetGlobal("IS#Arc","GLOBAL",2) RealSetGlobalTimer("IS#ArcTimer","GLOBAL",%is_banter_delay%)~ GOTO is_arc1_2_q
END

IF ~~ THEN BEGIN is_arc1_2_q
  SAY @7311 = @7312
  IF ~~ THEN REPLY @7313 GOTO is_arc1_2_a
  IF ~~ THEN REPLY @7314 GOTO is_arc1_2_b
  IF ~~ THEN REPLY @7315 GOTO is_arc1_2_c
END

IF ~~ THEN BEGIN is_arc1_2_a SAY @7316 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc1_2_b SAY @7317 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc1_2_c SAY @7318 IF ~~ THEN EXIT END

IF ~IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
!StateCheck("IS#ISOL",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")
GlobalGT("CHAPTER","GLOBAL",2)
Global("IS#Arc","GLOBAL",2)~ THEN BEGIN is_arc1_3
  SAY @7320
  IF ~~ THEN DO ~SetGlobal("IS#Arc","GLOBAL",3) RealSetGlobalTimer("IS#ArcTimer","GLOBAL",%is_banter_delay%)~ GOTO is_arc1_3_q
END

IF ~~ THEN BEGIN is_arc1_3_q
  SAY @7321 = @7322
  IF ~~ THEN REPLY @7323 GOTO is_arc1_3_a
  IF ~~ THEN REPLY @7324 GOTO is_arc1_3_b
  IF ~~ THEN REPLY @7325 GOTO is_arc1_3_c
END

IF ~~ THEN BEGIN is_arc1_3_a SAY @7326 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc1_3_b SAY @7327 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc1_3_c SAY @7328 IF ~~ THEN EXIT END

IF ~IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
!StateCheck("IS#ISOL",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")
GlobalGT("CHAPTER","GLOBAL",4)
Global("IS#Arc","GLOBAL",3)~ THEN BEGIN is_arc1_4
  SAY @7330
  IF ~~ THEN DO ~SetGlobal("IS#Arc","GLOBAL",4) RealSetGlobalTimer("IS#ArcTimer","GLOBAL",%is_banter_delay%)~ GOTO is_arc1_4_q
END

IF ~~ THEN BEGIN is_arc1_4_q
  SAY @7331 = @7332
  IF ~~ THEN REPLY @7333 GOTO is_arc1_4_a
  IF ~~ THEN REPLY @7334 GOTO is_arc1_4_b
  IF ~~ THEN REPLY @7335 GOTO is_arc1_4_c
END

IF ~~ THEN BEGIN is_arc1_4_a SAY @7336 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc1_4_b SAY @7337 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc1_4_c SAY @7338 IF ~~ THEN EXIT END

END

// --- Khalid: a lullaby (Khalid opens) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
GlobalGT("IS#Arc","GLOBAL",-1)
Global("IS#ArcBKhalid1","GLOBAL",0)~ THEN ~%is_dlg_BKHALI%~ is_arc1_khalid
  @7340 DO ~SetGlobal("IS#ArcBKhalid1","GLOBAL",1)~
  == ~IS#ISOLB~ @7341
  == ~%is_dlg_BKHALI%~ @7342
  == ~IS#ISOLB~ @7343
  == ~%is_dlg_BKHALI%~ @7344
  == ~IS#ISOLB~ @7345
  == ~%is_dlg_BKHALI%~ @7346
  == ~IS#ISOLB~ @7347
EXIT

// --- Minsc and Boo: the graveyard cat (Minsc opens) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
GlobalGT("IS#Arc","GLOBAL",-1)
Global("IS#ArcBMinsc1","GLOBAL",0)~ THEN ~%is_dlg_BMINSC%~ is_arc1_minsc
  @7360 DO ~SetGlobal("IS#ArcBMinsc1","GLOBAL",1)~
  == ~IS#ISOLB~ @7361
  == ~%is_dlg_BMINSC%~ @7362
  == ~IS#ISOLB~ @7363
  == ~%is_dlg_BMINSC%~ @7364
  == ~IS#ISOLB~ @7365
EXIT

// --- Dynaheir: chosen or choosing (Dynaheir opens) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
GlobalGT("IS#Arc","GLOBAL",-1)
Global("IS#ArcBDynaheir1","GLOBAL",0)~ THEN ~%is_dlg_BDYNAH%~ is_arc1_dynaheir
  @7380 DO ~SetGlobal("IS#ArcBDynaheir1","GLOBAL",1)~
  == ~IS#ISOLB~ @7381
  == ~%is_dlg_BDYNAH%~ @7382
  == ~IS#ISOLB~ @7383
  == ~%is_dlg_BDYNAH%~ @7384
  == ~IS#ISOLB~ @7385
EXIT

// --- Ajantis: a slight in the market (Ajantis opens) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
GlobalGT("IS#Arc","GLOBAL",-1)
Global("IS#ArcBAjantis1","GLOBAL",0)~ THEN ~%is_dlg_BAJANT%~ is_arc1_ajantis
  @7400 DO ~SetGlobal("IS#ArcBAjantis1","GLOBAL",1)~
  == ~IS#ISOLB~ @7401
  == ~%is_dlg_BAJANT%~ @7402
  == ~IS#ISOLB~ @7403
  == ~%is_dlg_BAJANT%~ @7404
  == ~IS#ISOLB~ @7405
EXIT
