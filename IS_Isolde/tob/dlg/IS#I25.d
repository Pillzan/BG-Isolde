// Isolde Ashveil in Throne of Bhaal - post dialogue. Text: tob_isolde.tra.
//
// IS#I25P : summoning by the Fate Spirit (dialogue of IS#I2T.CRE) and, once
//           she has left a ToB party, dismissal and rejoining
//           (PDIALOG.2DA 25POST_DIALOG_FILE)
// IS#I25J : joined dialogue in ToB, created empty here; later files append
//           to it, so this file is compiled first.
//
// Globals: IS#I2Summoned (1 asked of the Fate Spirit, 2 met in ToB),
// IS#I2Met (1 = she has met the player before), IS#I2KickedOut (0 in party,
// 1 dismissed and waiting), IS#I2Quest (read only: 10, 12 and 13 = the SoA
// quest is resolved; anything else, including 11 = the rite never done, is
// unresolved), IS#I2RomActive (read only: 1 = the romance is active).
// Every opening state's trigger excludes the others. Dismissal changes only
// IS#I2KickedOut: never romance, quest or faith.

BEGIN ~IS#I25P~

// --- Summoned: she knows the player ------------------------------------------
// One line on the quest (resolved or not), one on the romance if it is active.
IF ~Global("IS#I2Summoned","GLOBAL",1)
Global("IS#I2Met","GLOBAL",1)~ THEN BEGIN summoned_known
  SAY @5020
  IF ~OR(3)
Global("IS#I2Quest","GLOBAL",10)
Global("IS#I2Quest","GLOBAL",12)
Global("IS#I2Quest","GLOBAL",13)~ THEN GOTO known_quest_done
  IF ~!Global("IS#I2Quest","GLOBAL",10)
!Global("IS#I2Quest","GLOBAL",12)
!Global("IS#I2Quest","GLOBAL",13)~ THEN GOTO known_quest_open
END

IF ~~ THEN BEGIN known_quest_open
  SAY @5021
  IF ~Global("IS#I2RomActive","GLOBAL",1)~ THEN GOTO known_romance
  IF ~!Global("IS#I2RomActive","GLOBAL",1)~ THEN GOTO known_offer
END

IF ~~ THEN BEGIN known_quest_done
  SAY @5022
  IF ~Global("IS#I2RomActive","GLOBAL",1)~ THEN GOTO known_romance
  IF ~!Global("IS#I2RomActive","GLOBAL",1)~ THEN GOTO known_offer
END

IF ~~ THEN BEGIN known_romance
  SAY @5023
  IF ~~ THEN GOTO known_offer
END

IF ~~ THEN BEGIN known_offer
  SAY @5024
  IF ~~ THEN REPLY @5025 GOTO summoned_join
  IF ~~ THEN REPLY @5026 GOTO summoned_wait
END

// --- Summoned: a stranger ----------------------------------------------------
IF ~Global("IS#I2Summoned","GLOBAL",1)
Global("IS#I2Met","GLOBAL",0)~ THEN BEGIN summoned_stranger
  SAY @5030 = @5031
  IF ~~ THEN REPLY @5032 GOTO summoned_join
  IF ~~ THEN REPLY @5026 GOTO summoned_wait
END

// --- Joining or waiting in the pocket plane ------------------------------------
IF ~~ THEN BEGIN summoned_join
  SAY @5033
  IF ~~ THEN DO ~SetGlobal("IS#I2Summoned","GLOBAL",2)
SetGlobal("IS#I2Met","GLOBAL",1)
SetGlobal("IS#I2KickedOut","GLOBAL",0)
JoinParty()~ EXIT
END

IF ~~ THEN BEGIN summoned_wait
  SAY @5034
  IF ~~ THEN DO ~SetGlobal("IS#I2Summoned","GLOBAL",2)
SetGlobal("IS#I2Met","GLOBAL",1)
SetGlobal("IS#I2KickedOut","GLOBAL",1)~ EXIT
END

// --- Dismissal ---------------------------------------------------------------
// The pocket plane is not offered where she already is in it, in Hell (AR4000)
// or at the Throne (AR6200).
IF ~!Global("IS#I2Summoned","GLOBAL",1)
Global("IS#I2KickedOut","GLOBAL",0)~ THEN BEGIN dismissed
  SAY @5040
  IF ~~ THEN REPLY @5041 GOTO stay_in_party
  IF ~~ THEN REPLY @5042 GOTO wait_here
  IF ~!AreaCheck("AR4500")
!AreaCheck("AR4000")
!AreaCheck("AR6200")~ THEN REPLY @5043 GOTO to_pocket_plane
END

IF ~~ THEN BEGIN stay_in_party
  SAY @5044
  IF ~~ THEN DO ~JoinParty()~ EXIT
END

IF ~~ THEN BEGIN wait_here
  SAY @5045
  IF ~~ THEN DO ~SetGlobal("IS#I2KickedOut","GLOBAL",1)~ EXIT
END

IF ~~ THEN BEGIN to_pocket_plane
  SAY @5046
  IF ~~ THEN DO ~SetGlobal("IS#I2KickedOut","GLOBAL",1)
CreateVisualEffectObject("SPDIMNDR",Myself)
Wait(2)
MoveBetweenAreas("AR4500",[1999.1218],0)~ EXIT
END

// --- Rejoining ---------------------------------------------------------------
IF ~!Global("IS#I2Summoned","GLOBAL",1)
Global("IS#I2KickedOut","GLOBAL",1)~ THEN BEGIN rejoin_offer
  SAY @5047
  IF ~~ THEN REPLY @5048 DO ~SetGlobal("IS#I2KickedOut","GLOBAL",0)
RealSetGlobalTimer("IS#I25Timer","GLOBAL",%is_tob_talk_delay%)
JoinParty()~ EXIT
  IF ~~ THEN REPLY @5049 GOTO keep_waiting
END

IF ~~ THEN BEGIN keep_waiting
  SAY @5050
  IF ~~ THEN EXIT
END

// ---------------------------------------------------------------------------
// Joined dialogue in ToB. Created empty here; later files append to it.
// ---------------------------------------------------------------------------
BEGIN ~IS#I25J~
