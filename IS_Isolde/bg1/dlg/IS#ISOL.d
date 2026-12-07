// Isolde Ashveil - dialogue.
//
// IS#ISOL  : pre-recruitment dialogue (CRE dialog file)
// IS#ISOLP : post-dialogue, used while dismissed (PDIALOG.2DA POST_DIALOG_FILE)
// IS#ISOLJ : joined dialogue (talks and interjections are appended to it)
//
// Compiled with EVALUATE_BUFFER: %is_wait_*% and %is_candlekeep_check% come
// from lib/config.tpa and lib/bg1.tpa.
//
// Globals:
//   IS#Met        0 = never spoken to, 1 = first conversation done
//   IS#Joined     1 once she has joined the party (stops relocate.baf)
//   IS#KickedOut  0 = in party (or never joined), 1 = dismissed and waiting
//   IS#Relocated  1 = the party left Candlekeep without her and met her again
//                 at the waiting place (relocate.baf)
//
// State triggers are checked top-down, so the specific states come first.

// ---------------------------------------------------------------------------
// Pre-recruitment
// ---------------------------------------------------------------------------
BEGIN ~IS#ISOL~

// First meeting at the waiting place (the Nashkel graveyard).
IF ~Global("IS#Met","GLOBAL",0)
AreaCheck("%is_wait_area%")~ THEN BEGIN first_meeting_graves
  SAY @110
  IF ~~ THEN REPLY @112 DO ~SetGlobal("IS#Met","GLOBAL",1)~ GOTO about_necromancy
  IF ~~ THEN REPLY @113 DO ~SetGlobal("IS#Met","GLOBAL",1)~ GOTO about_jergal
  IF ~~ THEN REPLY @114 DO ~SetGlobal("IS#Met","GLOBAL",1)~ GOTO rebuffed
END

// First meeting anywhere else (Candlekeep, by the shrine of Oghma).
IF ~Global("IS#Met","GLOBAL",0)~ THEN BEGIN first_meeting
  SAY @111
  IF ~~ THEN REPLY @112 DO ~SetGlobal("IS#Met","GLOBAL",1)~ GOTO about_necromancy
  IF ~~ THEN REPLY @113 DO ~SetGlobal("IS#Met","GLOBAL",1)~ GOTO about_jergal
  IF ~~ THEN REPLY @114 DO ~SetGlobal("IS#Met","GLOBAL",1)~ GOTO rebuffed
END

IF ~~ THEN BEGIN about_necromancy
  SAY @115 = @116
  IF ~~ THEN GOTO recruitment_offer
END

IF ~~ THEN BEGIN about_jergal
  SAY @117 = @118
  IF ~~ THEN GOTO recruitment_offer
END

IF ~~ THEN BEGIN rebuffed
  SAY @119
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN recruitment_offer
  SAY @120
  IF ~~ THEN REPLY @121 GOTO accept
  IF ~~ THEN REPLY @122 GOTO ask_more
  IF ~~ THEN REPLY @123 GOTO decline
END

IF ~~ THEN BEGIN ask_more
  SAY @124 = @125
  IF ~~ THEN REPLY @121 GOTO accept
  IF ~~ THEN REPLY @123 GOTO decline
END

IF ~~ THEN BEGIN accept
  SAY @126
  IF ~~ THEN DO ~SetGlobal("IS#KickedOut","GLOBAL",0)
SetGlobal("IS#Joined","GLOBAL",1)
JoinParty()~ EXIT
END

IF ~~ THEN BEGIN decline
  SAY @127
  IF ~~ THEN EXIT
END

// Met in Candlekeep, the party left without her, and found her again here.
IF ~Global("IS#Met","GLOBAL",1)
Global("IS#Relocated","GLOBAL",1)
AreaCheck("%is_wait_area%")~ THEN BEGIN meet_again_after_candlekeep
  SAY @130
  IF ~~ THEN REPLY @121 GOTO accept
  IF ~~ THEN REPLY @123 GOTO decline
END

IF ~Global("IS#Met","GLOBAL",1)~ THEN BEGIN meet_again
  SAY @131
  IF ~~ THEN REPLY @121 GOTO accept
  IF ~~ THEN REPLY @123 GOTO decline
END

// ---------------------------------------------------------------------------
// Dismissal and re-recruitment
// ---------------------------------------------------------------------------
BEGIN ~IS#ISOLP~

// Dismissed inside Candlekeep: the area closes after the prologue, so the
// only way to part is to send her to the waiting place.
IF ~Global("IS#KickedOut","GLOBAL",0)
%is_candlekeep_check%~ THEN BEGIN dismissed_in_candlekeep
  SAY @140
  IF ~~ THEN REPLY @141 GOTO stay_in_party
  IF ~~ THEN REPLY @143 GOTO go_to_graves
END

IF ~Global("IS#KickedOut","GLOBAL",0)~ THEN BEGIN dismissed
  SAY @139
  IF ~~ THEN REPLY @141 GOTO stay_in_party
  IF ~~ THEN REPLY @142 GOTO wait_here
  IF ~~ THEN REPLY @143 GOTO go_to_graves
END

IF ~~ THEN BEGIN stay_in_party
  SAY @144
  IF ~~ THEN DO ~JoinParty()~ EXIT
END

IF ~~ THEN BEGIN wait_here
  SAY @145
  IF ~~ THEN DO ~SetGlobal("IS#KickedOut","GLOBAL",1)~ EXIT
END

IF ~~ THEN BEGIN go_to_graves
  SAY @146
  IF ~~ THEN DO ~SetGlobal("IS#KickedOut","GLOBAL",1)
MoveGlobal("%is_wait_area%",Myself,[%is_wait_x%.%is_wait_y%])~ EXIT
END

IF ~Global("IS#KickedOut","GLOBAL",1)~ THEN BEGIN rejoin_offer
  SAY @150
  IF ~~ THEN REPLY @151 DO ~SetGlobal("IS#KickedOut","GLOBAL",0)
SetGlobal("IS#Joined","GLOBAL",1)
JoinParty()~ EXIT
  IF ~~ THEN REPLY @152 GOTO keep_waiting
END

// bd_joined is SoD's own LOCALS flag of a dismissed companion; set back to 0
// here, as in bg1/dlg/sod.d: from the SoD rejoin offer, SoD's BDPARTY script
// would otherwise start this dialogue again and again. Unused outside SoD.
IF ~~ THEN BEGIN keep_waiting
  SAY @153
  IF ~~ THEN DO ~SetGlobal("bd_joined","LOCALS",0)~ EXIT
END

// ---------------------------------------------------------------------------
// Joined dialogue: talks (bg1/dlg/talks.d) and interjections
// (bg1/dlg/interjections.d) are appended to this file.
// ---------------------------------------------------------------------------
BEGIN ~IS#ISOLJ~
