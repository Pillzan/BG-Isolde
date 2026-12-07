// Aldren's follow-up in Throne of Bhaal and the ToB reconciliation. Compiled
// after IS#I25.d and talks.d (IS#I25J must exist) with EVALUATE_BUFFER: the
// end-of-branch, "against her wish" and reconciliation actions come from
// lib/tob.tpa. Text: tob_aldren.tra.
//
// Creates IS#ALDT ("Aldren" in the pocket plane, Acceptance only) and appends
// Isolde's talks to IS#I25J.
//
// IS#I25Ald: 0 not started, odd = a step is ready, even = waiting, 20 = done.
// The override script (tob/baf/IS#I225.baf) readies step 1 after friendship
// talk 2. One branch per SoA outcome (IS#I2Quest), with exclusive triggers:
//
//   Rest (10)          step 1: a sign that he is at peace (after a rest).
//                      IS#I25End 1, IS#Faith 1.
//   Mortality (12)     step 1: the letter with news of his death (-> 2);
//                      step 3: the rite she says for him. IS#I25End 2.
//   Acceptance (13)    step 1: IS#ALDT in the pocket plane (created by
//                      IS#I225, which starts nothing itself). Lay to rest:
//                      IS#I25End 3, IS#Faith 1. Spare again: IS#I25End 4,
//                      against her wish. Call him out (or attack him): the
//                      fight, IS#I25End 3, IS#Faith 1.
//   Unresolved (< 10   step 1: a vision told as a dream (after a rest). Her
//    or 11)            wish (IS#I2Wish) is fixed first if it is 0, as in SoA,
//                      then the short choice: Rest (IS#Faith 1, IS#I25End 3),
//                      Mortality (IS#Faith 2, IS#I25End 2) or Acceptance
//                      (IS#Faith 3, IS#I25End 4). Rest or Mortality against
//                      her wish, and Acceptance always, are against her wish.
//
// Every branch ends with IS#I25Ald 20, a restarted IS#I25Timer and Final
// Mercy +5 in place of whichever mace she carries (the end macro). Every
// choice against her wish sets IS#I2Against 1 and readies the reconciliation
// (IS#I25Recon 2 and IS#I2Rested 0: the script raises it after a delay and a
// rest); the script also freezes an active romance until then.
//
// The ToB reconciliation (IS#I25Recon 1): one opening per outcome; warm
// answers reconcile (IS#I25Recon 3) and end the freeze, cold ones put it off
// (IS#I25Recon 2, IS#I2Rested 0) until after another delay and rest.

// =============================================================================
// Isolde's talks (IS#I25J)
// =============================================================================
APPEND ~IS#I25J~

// --- Rest: a sign that he is at peace ------------------------------------------
IF ~Global("IS#I25Ald","GLOBAL",1)
Global("IS#I2Quest","GLOBAL",10)~ THEN BEGIN is_ald_rest
  SAY @5800
  IF ~~ THEN REPLY @5801 DO ~SetGlobal("IS#Faith","GLOBAL",1) SetGlobal("IS#I25End","GLOBAL",1) %is_i25_ald_done%~ GOTO is_ald_rest_a
  IF ~~ THEN REPLY @5802 DO ~SetGlobal("IS#Faith","GLOBAL",1) SetGlobal("IS#I25End","GLOBAL",1) %is_i25_ald_done%~ GOTO is_ald_rest_b
  IF ~~ THEN REPLY @5803 DO ~SetGlobal("IS#Faith","GLOBAL",1) SetGlobal("IS#I25End","GLOBAL",1) %is_i25_ald_done%~ GOTO is_ald_rest_c
END

IF ~~ THEN BEGIN is_ald_rest_a
  SAY @5804 = @5807
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_ald_rest_b
  SAY @5805 = @5807
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_ald_rest_c
  SAY @5806 = @5807
  IF ~~ THEN EXIT
END

// --- Mortality, step 1: the letter ------------------------------------------------
// SoA can reach Mortality against her wish (IS#I2Wish 1): then her grief does
// not claim it was what she asked for.
IF ~Global("IS#I25Ald","GLOBAL",1)
Global("IS#I2Quest","GLOBAL",12)~ THEN BEGIN is_ald_mort1
  SAY @5820
  IF ~Global("IS#I2Wish","GLOBAL",2)~ THEN GOTO is_ald_mort1_wish
  IF ~!Global("IS#I2Wish","GLOBAL",2)~ THEN GOTO is_ald_mort1_other
END

IF ~~ THEN BEGIN is_ald_mort1_other
  SAY @5836
  IF ~~ THEN REPLY @5822 DO ~SetGlobal("IS#I25Ald","GLOBAL",2) RealSetGlobalTimer("IS#I25Timer","GLOBAL",%is_tob_talk_delay%)~ GOTO is_ald_mort1_a
  IF ~~ THEN REPLY @5823 DO ~SetGlobal("IS#I25Ald","GLOBAL",2) RealSetGlobalTimer("IS#I25Timer","GLOBAL",%is_tob_talk_delay%)~ GOTO is_ald_mort1_b
  IF ~~ THEN REPLY @5824 DO ~SetGlobal("IS#I25Ald","GLOBAL",2) RealSetGlobalTimer("IS#I25Timer","GLOBAL",%is_tob_talk_delay%)~ GOTO is_ald_mort1_c
  IF ~~ THEN REPLY @5825 DO ~SetGlobal("IS#I25Ald","GLOBAL",2) RealSetGlobalTimer("IS#I25Timer","GLOBAL",%is_tob_talk_delay%)~ GOTO is_ald_mort1_d
END

IF ~~ THEN BEGIN is_ald_mort1_wish
  SAY @5821
  IF ~~ THEN REPLY @5822 DO ~SetGlobal("IS#I25Ald","GLOBAL",2) RealSetGlobalTimer("IS#I25Timer","GLOBAL",%is_tob_talk_delay%)~ GOTO is_ald_mort1_a
  IF ~~ THEN REPLY @5823 DO ~SetGlobal("IS#I25Ald","GLOBAL",2) RealSetGlobalTimer("IS#I25Timer","GLOBAL",%is_tob_talk_delay%)~ GOTO is_ald_mort1_b
  IF ~~ THEN REPLY @5824 DO ~SetGlobal("IS#I25Ald","GLOBAL",2) RealSetGlobalTimer("IS#I25Timer","GLOBAL",%is_tob_talk_delay%)~ GOTO is_ald_mort1_c
  IF ~~ THEN REPLY @5825 DO ~SetGlobal("IS#I25Ald","GLOBAL",2) RealSetGlobalTimer("IS#I25Timer","GLOBAL",%is_tob_talk_delay%)~ GOTO is_ald_mort1_d
END

IF ~~ THEN BEGIN is_ald_mort1_a SAY @5826 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_ald_mort1_b SAY @5827 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_ald_mort1_c SAY @5828 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_ald_mort1_d SAY @5829 IF ~~ THEN EXIT END

// --- Mortality, step 2 (IS#I25Ald 3): the rite she says for him ------------------
IF ~Global("IS#I25Ald","GLOBAL",3)
Global("IS#I2Quest","GLOBAL",12)~ THEN BEGIN is_ald_mort2
  SAY @5830
  IF ~~ THEN REPLY @5831 DO ~SetGlobal("IS#I25End","GLOBAL",2) %is_i25_ald_done%~ GOTO is_ald_mort2_rite
  IF ~~ THEN REPLY @5832 DO ~SetGlobal("IS#I25End","GLOBAL",2) %is_i25_ald_done%~ GOTO is_ald_mort2_rite
  IF ~~ THEN REPLY @5833 DO ~SetGlobal("IS#I25End","GLOBAL",2) %is_i25_ald_done%~ GOTO is_ald_mort2_rite
END

IF ~~ THEN BEGIN is_ald_mort2_rite
  SAY @5834 = @5835
  IF ~~ THEN EXIT
END

// --- Unresolved: the vision -------------------------------------------------------
// Two openings: she never found him (IS#I2Quest below 3), or she found him and
// left with nothing settled (3-9, or 11: the rite never done). Then her wish
// is fixed if it is still 0 (the higher of IS#WishRest and IS#WishLife, ties
// to Rest), and she says it.
IF ~Global("IS#I25Ald","GLOBAL",1)
GlobalLT("IS#I2Quest","GLOBAL",3)~ THEN BEGIN is_ald_v0
  SAY @5860 = @5862
  IF ~Global("IS#I2Wish","GLOBAL",0)
!GlobalsLT("IS#WishRest","IS#WishLife")~ THEN DO ~SetGlobal("IS#I2Wish","GLOBAL",1)~ GOTO is_ald_v_rest
  IF ~Global("IS#I2Wish","GLOBAL",0)
GlobalsLT("IS#WishRest","IS#WishLife")~ THEN DO ~SetGlobal("IS#I2Wish","GLOBAL",2)~ GOTO is_ald_v_life
  IF ~Global("IS#I2Wish","GLOBAL",1)~ THEN GOTO is_ald_v_rest
  IF ~GlobalGT("IS#I2Wish","GLOBAL",1)~ THEN GOTO is_ald_v_life
END

IF ~Global("IS#I25Ald","GLOBAL",1)
GlobalGT("IS#I2Quest","GLOBAL",2)
OR(2)
  GlobalLT("IS#I2Quest","GLOBAL",10)
  Global("IS#I2Quest","GLOBAL",11)~ THEN BEGIN is_ald_v1
  SAY @5861 = @5862
  IF ~Global("IS#I2Wish","GLOBAL",0)
!GlobalsLT("IS#WishRest","IS#WishLife")~ THEN DO ~SetGlobal("IS#I2Wish","GLOBAL",1)~ GOTO is_ald_v_rest
  IF ~Global("IS#I2Wish","GLOBAL",0)
GlobalsLT("IS#WishRest","IS#WishLife")~ THEN DO ~SetGlobal("IS#I2Wish","GLOBAL",2)~ GOTO is_ald_v_life
  IF ~Global("IS#I2Wish","GLOBAL",1)~ THEN GOTO is_ald_v_rest
  IF ~GlobalGT("IS#I2Wish","GLOBAL",1)~ THEN GOTO is_ald_v_life
END

// She wishes for Rest: Mortality and Acceptance go against it.
IF ~~ THEN BEGIN is_ald_v_rest
  SAY @5863
  IF ~~ THEN REPLY @5865 DO ~SetGlobal("IS#Faith","GLOBAL",1) SetGlobal("IS#I25End","GLOBAL",3) %is_i25_ald_done%~ GOTO is_ald_v_rest_rest
  IF ~~ THEN REPLY @5866 DO ~SetGlobal("IS#Faith","GLOBAL",2) SetGlobal("IS#I25End","GLOBAL",2) %is_i25_against% %is_i25_ald_done%~ GOTO is_ald_v_rest_mort
  IF ~~ THEN REPLY @5867 DO ~SetGlobal("IS#Faith","GLOBAL",3) SetGlobal("IS#I25End","GLOBAL",4) %is_i25_against% %is_i25_ald_done%~ GOTO is_ald_v_acc
END

// She wishes for Mortality: Rest and Acceptance go against it.
IF ~~ THEN BEGIN is_ald_v_life
  SAY @5864
  IF ~~ THEN REPLY @5865 DO ~SetGlobal("IS#Faith","GLOBAL",1) SetGlobal("IS#I25End","GLOBAL",3) %is_i25_against% %is_i25_ald_done%~ GOTO is_ald_v_life_rest
  IF ~~ THEN REPLY @5866 DO ~SetGlobal("IS#Faith","GLOBAL",2) SetGlobal("IS#I25End","GLOBAL",2) %is_i25_ald_done%~ GOTO is_ald_v_life_mort
  IF ~~ THEN REPLY @5867 DO ~SetGlobal("IS#Faith","GLOBAL",3) SetGlobal("IS#I25End","GLOBAL",4) %is_i25_against% %is_i25_ald_done%~ GOTO is_ald_v_acc
END

IF ~~ THEN BEGIN is_ald_v_rest_rest
  SAY @5868 = @5870
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_ald_v_life_rest
  SAY @5869 = @5870
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_ald_v_life_mort
  SAY @5871 = @5873
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_ald_v_rest_mort
  SAY @5872 = @5873
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_ald_v_acc
  SAY @5874 = @5875
  IF ~~ THEN EXIT
END

// =============================================================================
// The ToB reconciliation (IS#I25Recon 1). One opening per outcome, with
// exclusive triggers, each true to how the story reached it:
//   spared again (IS#I25End 4): after Aldren's scene (IS#I2Quest 13, where she
//     argued for rest) or the vision with a wish for Rest: @5983; the vision
//     with a wish for Mortality (IS#I2Wish 2): @5995
//   Rest against her wish (IS#I25End 1 or 3, IS#I2Wish 2), except after
//     Aldren's scene, where rest was what she argued for: @5981
//   Mortality against her wish (IS#I25End 2, IS#I2Wish 1): alive after the
//     vision @5982; dead after the SoA outcome, the letter and the rite
//     (IS#I2Quest 12) @5994
//   anything else, such as a reconciliation carried over from SoA: the
//     general opening @5980.
// The same four replies.
// =============================================================================
IF ~Global("IS#I25Recon","GLOBAL",1)
Global("IS#I25End","GLOBAL",4)
OR(2)
  Global("IS#I2Quest","GLOBAL",13)
  !Global("IS#I2Wish","GLOBAL",2)~ THEN BEGIN is_rc_acc
  SAY @5983
%is_i25_recon_replies%END

IF ~Global("IS#I25Recon","GLOBAL",1)
Global("IS#I25End","GLOBAL",4)
!Global("IS#I2Quest","GLOBAL",13)
Global("IS#I2Wish","GLOBAL",2)~ THEN BEGIN is_rc_acc_life
  SAY @5995
%is_i25_recon_replies%END

IF ~Global("IS#I25Recon","GLOBAL",1)
Global("IS#I2Wish","GLOBAL",2)
!Global("IS#I2Quest","GLOBAL",13)
OR(2)
  Global("IS#I25End","GLOBAL",1)
  Global("IS#I25End","GLOBAL",3)~ THEN BEGIN is_rc_rest
  SAY @5981
%is_i25_recon_replies%END

IF ~Global("IS#I25Recon","GLOBAL",1)
Global("IS#I2Wish","GLOBAL",1)
Global("IS#I25End","GLOBAL",2)
!Global("IS#I2Quest","GLOBAL",12)~ THEN BEGIN is_rc_mort
  SAY @5982
%is_i25_recon_replies%END

IF ~Global("IS#I25Recon","GLOBAL",1)
Global("IS#I2Wish","GLOBAL",1)
Global("IS#I25End","GLOBAL",2)
Global("IS#I2Quest","GLOBAL",12)~ THEN BEGIN is_rc_mort_dead
  SAY @5994
%is_i25_recon_replies%END

IF ~Global("IS#I25Recon","GLOBAL",1)
Global("IS#I25End","GLOBAL",0)~ THEN BEGIN is_rc_any0
  SAY @5980
%is_i25_recon_replies%END

IF ~Global("IS#I25Recon","GLOBAL",1)
OR(2)
  !Global("IS#I2Wish","GLOBAL",2)
  Global("IS#I2Quest","GLOBAL",13)
OR(2)
  Global("IS#I25End","GLOBAL",1)
  Global("IS#I25End","GLOBAL",3)~ THEN BEGIN is_rc_any1
  SAY @5980
%is_i25_recon_replies%END

IF ~Global("IS#I25Recon","GLOBAL",1)
!Global("IS#I2Wish","GLOBAL",1)
Global("IS#I25End","GLOBAL",2)~ THEN BEGIN is_rc_any2
  SAY @5980
%is_i25_recon_replies%END

IF ~~ THEN BEGIN is_rc_w1
  SAY @5988
  IF ~Global("IS#I2RomActive","GLOBAL",1)~ THEN GOTO is_rc_rom
  IF ~!Global("IS#I2RomActive","GLOBAL",1)~ THEN GOTO is_rc_friend
END

IF ~~ THEN BEGIN is_rc_w2
  SAY @5989
  IF ~Global("IS#I2RomActive","GLOBAL",1)~ THEN GOTO is_rc_rom
  IF ~!Global("IS#I2RomActive","GLOBAL",1)~ THEN GOTO is_rc_friend
END

IF ~~ THEN BEGIN is_rc_rom
  SAY @5992
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_rc_friend
  SAY @5993
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_rc_c1
  SAY @5990
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_rc_c2
  SAY @5991
  IF ~~ THEN EXIT
END

END // APPEND IS#I25J

// =============================================================================
// Acceptance: "Aldren" in the pocket plane (IS#ALDT). IS#I225 creates him once
// in AR4500; his script (tob/baf/aldt.baf) opens this scene when the party is
// in sight, nothing hostile is, and Isolde can talk. Isolde argues for Rest.
// =============================================================================
BEGIN ~IS#ALDT~

CHAIN IF ~Global("IS#I25Ald","GLOBAL",1)
InParty("%is_dv%")
IsValidForPartyDialogue("%is_dv%")~ THEN ~IS#ALDT~ is_aldt_open
  @5920
  == ~IS#I25J~ @5921
  == ~IS#ALDT~ @5922
  == ~IS#I25J~ @5923
  == ~IS#ALDT~ @5924
END
  IF ~~ THEN REPLY @5925 EXTERN ~IS#ALDT~ is_aldt_rest
  IF ~~ THEN REPLY @5926 EXTERN ~IS#ALDT~ is_aldt_spare
  IF ~~ THEN REPLY @5927 EXTERN ~IS#ALDT~ is_aldt_fight

APPEND ~IS#ALDT~

// Isolde is not here or cannot talk: he waits.
IF ~Global("IS#I25Ald","GLOBAL",1)
OR(2)
  !InParty("%is_dv%")
  !IsValidForPartyDialogue("%is_dv%")~ THEN BEGIN is_aldt_wait
  SAY @5935
  IF ~~ THEN EXIT
END

// The choice is made: he is leaving, one way or another.
IF ~!Global("IS#I25Ald","GLOBAL",1)~ THEN BEGIN is_aldt_done
  SAY @5936
  IF ~~ THEN EXIT
END

END // APPEND IS#ALDT

// Lay him to rest: Isolde's rite. His script fades him out afterwards.
CHAIN ~IS#ALDT~ is_aldt_rest
  @5928
  == ~IS#I25J~ @5929
END
  IF ~~ THEN DO ~SetGlobal("IS#Faith","GLOBAL",1) SetGlobal("IS#I25End","GLOBAL",3) %is_i25_ald_done%~ EXIT

// Spare him again: against her wish. IS#Faith stays as it is. His script sends
// him away afterwards.
CHAIN ~IS#ALDT~ is_aldt_spare
  @5930
  == ~IS#I25J~ @5931
END
  IF ~~ THEN DO ~SetGlobal("IS#I25End","GLOBAL",4) %is_i25_against% %is_i25_ald_done%~ EXIT

// Call out the thing wearing him: the fight. His last line is his own, so the
// transition is his and Enemy() turns him.
CHAIN ~IS#ALDT~ is_aldt_fight
  @5932
  == ~IS#I25J~ @5933
  == ~IS#ALDT~ @5934
END
  IF ~~ THEN DO ~SetGlobal("IS#AldtFight","LOCALS",1) SetGlobal("IS#Faith","GLOBAL",1) SetGlobal("IS#I25End","GLOBAL",3) %is_i25_ald_done% Enemy()~ EXIT
