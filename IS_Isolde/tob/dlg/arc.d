// Life arc, stage 6 (Throne of Bhaal): she stops counting the party every night.
// Three banters with the player appended to IS#I25B (her ToB banter file, created
// by banters.d, which is compiled first; on EET it is the same file, row IS#ISOL of
// 25BANTER.2DA) and three with companions in the companions' own ToB banter files
// (INTERDIA.2DA, 25FILE column: BKELDO25, BEDWIN25, BMINSC25). Text:
// tra/english/tob_arc.tra @8500-@8596. Compiled with EVALUATE_BUFFER (%is_dv% is
// her script name: IS#I2 on BG2:EE, IS#ISOL on EET).
//
// Player banters: the counter IS#Arc picks the banter (floor 50 in IS#I225.BCS;
// IS#I2.BCS never sets it above 40). Each state needs its exact value and raises it
// by one, so they play in order. Every opening also needs the real-time timer
// IS#ArcTimer, which the previous banter set to %is_banter_delay% seconds, so a
// save that reaches the stage late never plays two in a row. The quiet-moment
// guards are those of her SoA arc banters. Nothing here reads IS#Arc below 50.
//
// Variants: none of the openers reads the romance, so they play for every romance
// state (active, dormant, frozen, ended, never begun, lost in the rivalry) and
// every outcome of her quest (none of the text touches it). The one exception is
// the closing line of banter 3: an active romance with the player
// (IS#I2RomActive 1, not frozen by an act of the player's, IS#I2RomFreeze 0) and
// no open rivalry (IS#RivFreeze 0, which stays 0 without Elara's ToB component)
// gets a closing line of its own; every other case gets the plain one. Both lines
// are a good night and nothing more.
//
// Companion banters: CHAINs that never touch IS#Arc. They need her to have put the
// count down (GlobalGT 52: banter 3, the last, has played and raised the counter
// to 53) and their own played-once global IS#ArcB<Name><n>. The companions open, so
// each CHAIN lives in the companion's ToB banter file. Keldorn: the roll of a
// camp, no family and no order; Edwin: no history beyond what he says; Minsc: Boo.
// None assumes who else is in the party, so every one holds in any party.

APPEND ~IS#I25B~

// --- Banter 1 (IS#Arc 50): the count goes wrong --------------------------------
IF ~IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
!StateCheck("%is_dv%",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")
Global("IS#Arc","GLOBAL",50)~ THEN BEGIN is_arc6_1
  SAY @8500
  IF ~~ THEN DO ~SetGlobal("IS#Arc","GLOBAL",51) RealSetGlobalTimer("IS#ArcTimer","GLOBAL",%is_banter_delay%)~ GOTO is_arc6_1_q
END

IF ~~ THEN BEGIN is_arc6_1_q
  SAY @8501 = @8502
  IF ~~ THEN REPLY @8503 GOTO is_arc6_1_a
  IF ~~ THEN REPLY @8504 GOTO is_arc6_1_b
  IF ~~ THEN REPLY @8505 GOTO is_arc6_1_c
END

IF ~~ THEN BEGIN is_arc6_1_a SAY @8506 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc6_1_b SAY @8507 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc6_1_c SAY @8508 IF ~~ THEN EXIT END

// --- Banter 2 (IS#Arc 51): listening instead -----------------------------------
IF ~IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
!StateCheck("%is_dv%",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")
Global("IS#Arc","GLOBAL",51)~ THEN BEGIN is_arc6_2
  SAY @8510
  IF ~~ THEN DO ~SetGlobal("IS#Arc","GLOBAL",52) RealSetGlobalTimer("IS#ArcTimer","GLOBAL",%is_banter_delay%)~ GOTO is_arc6_2_q
END

IF ~~ THEN BEGIN is_arc6_2_q
  SAY @8511 = @8512
  IF ~~ THEN REPLY @8513 GOTO is_arc6_2_a
  IF ~~ THEN REPLY @8514 GOTO is_arc6_2_b
  IF ~~ THEN REPLY @8515 GOTO is_arc6_2_c
END

IF ~~ THEN BEGIN is_arc6_2_a SAY @8516 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc6_2_b SAY @8517 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc6_2_c SAY @8518 IF ~~ THEN EXIT END

// --- Banter 3 (IS#Arc 52): she puts the count down -----------------------------
IF ~IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
!StateCheck("%is_dv%",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
RealGlobalTimerExpired("IS#ArcTimer","GLOBAL")
Global("IS#Arc","GLOBAL",52)~ THEN BEGIN is_arc6_3
  SAY @8520
  IF ~~ THEN DO ~SetGlobal("IS#Arc","GLOBAL",53) RealSetGlobalTimer("IS#ArcTimer","GLOBAL",%is_banter_delay%)~ GOTO is_arc6_3_q
END

IF ~~ THEN BEGIN is_arc6_3_q
  SAY @8521 = @8522
  IF ~~ THEN REPLY @8523 GOTO is_arc6_3_a
  IF ~~ THEN REPLY @8524 GOTO is_arc6_3_b
  IF ~~ THEN REPLY @8525 GOTO is_arc6_3_c
END

// Every answer ends the same way: one closing line for an active romance, one
// for every other case (friendship, a romance that has ended, is dormant or
// frozen, or was never begun, and the rivalry with Elara).
IF ~~ THEN BEGIN is_arc6_3_a SAY @8526
  IF ~Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2RomFreeze","GLOBAL",0)
Global("IS#RivFreeze","GLOBAL",0)~ THEN GOTO is_arc6_3_rom
  IF ~OR(3)
!Global("IS#I2RomActive","GLOBAL",1)
!Global("IS#I2RomFreeze","GLOBAL",0)
!Global("IS#RivFreeze","GLOBAL",0)~ THEN GOTO is_arc6_3_oth
END
IF ~~ THEN BEGIN is_arc6_3_b SAY @8527
  IF ~Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2RomFreeze","GLOBAL",0)
Global("IS#RivFreeze","GLOBAL",0)~ THEN GOTO is_arc6_3_rom
  IF ~OR(3)
!Global("IS#I2RomActive","GLOBAL",1)
!Global("IS#I2RomFreeze","GLOBAL",0)
!Global("IS#RivFreeze","GLOBAL",0)~ THEN GOTO is_arc6_3_oth
END
IF ~~ THEN BEGIN is_arc6_3_c SAY @8528
  IF ~Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2RomFreeze","GLOBAL",0)
Global("IS#RivFreeze","GLOBAL",0)~ THEN GOTO is_arc6_3_rom
  IF ~OR(3)
!Global("IS#I2RomActive","GLOBAL",1)
!Global("IS#I2RomFreeze","GLOBAL",0)
!Global("IS#RivFreeze","GLOBAL",0)~ THEN GOTO is_arc6_3_oth
END
IF ~~ THEN BEGIN is_arc6_3_rom SAY @8529 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_arc6_3_oth SAY @8530 IF ~~ THEN EXIT END

END

// --- Keldorn (Keldorn opens): the roll ---
CHAIN IF ~InParty("%is_dv%")
IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
GlobalGT("IS#Arc","GLOBAL",52)
Global("IS#ArcBKeldorn2","GLOBAL",0)~ THEN ~BKELDO25~ is_arc6_keldorn
  @8550 DO ~SetGlobal("IS#ArcBKeldorn2","GLOBAL",1)~
  == ~IS#I25B~ @8551
  == ~BKELDO25~ @8552
  == ~IS#I25B~ @8553
  == ~BKELDO25~ @8554
  == ~IS#I25B~ @8555
EXIT

// --- Edwin (Edwin opens): what is worth counting ---
CHAIN IF ~InParty("%is_dv%")
IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
GlobalGT("IS#Arc","GLOBAL",52)
Global("IS#ArcBEdwin1","GLOBAL",0)~ THEN ~BEDWIN25~ is_arc6_edwin
  @8570 DO ~SetGlobal("IS#ArcBEdwin1","GLOBAL",1)~
  == ~IS#I25B~ @8571
  == ~BEDWIN25~ @8572
  == ~IS#I25B~ @8573
  == ~BEDWIN25~ @8574
  == ~IS#I25B~ @8575
  == ~BEDWIN25~ @8576
EXIT

// --- Minsc (Minsc opens): a hand is a better count ---
CHAIN IF ~InParty("%is_dv%")
IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
GlobalGT("IS#Arc","GLOBAL",52)
Global("IS#ArcBMinsc3","GLOBAL",0)~ THEN ~BMINSC25~ is_arc6_minsc
  @8590 DO ~SetGlobal("IS#ArcBMinsc3","GLOBAL",1)~
  == ~IS#I25B~ @8591
  == ~BMINSC25~ @8592
  == ~IS#I25B~ @8593
  == ~BMINSC25~ @8594
  == ~IS#I25B~ @8595
  == ~BMINSC25~ @8596
EXIT
