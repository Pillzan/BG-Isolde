// Isolde Ashveil in Shadows of Amn - dialogue.
//
// IS#I2  : pre-recruitment dialogue in the Graveyard District (CRE dialog file)
// IS#I2P : post dialogue, used while dismissed (PDIALOG.2DA POST_DIALOG_FILE)
// IS#I2J : joined dialogue (talks, quest, romance and interjections are
//          appended to it by later files)
//
// Compiled with EVALUATE_BUFFER: %is_bg2_*% come from lib/config.tpa.
//
// Globals:
//   IS#I2Met        0 = never spoken to, 1 = first conversation done
//   IS#I2Reunion    1 = the player said they travelled with her in BG1
//   IS#I2KickedOut  0 = in party (or never joined), 1 = dismissed and waiting
//   Chapter         vanilla: 4 (Brynnlaw, Spellhold) and 5 (Underdark) have no
//                   way back, so "wait here" is not offered there
// Dismissing her changes nothing but IS#I2KickedOut; taking her back also
// restarts the talk timer IS#I2TalkTimer.

// ---------------------------------------------------------------------------
// Pre-recruitment
// ---------------------------------------------------------------------------
BEGIN ~IS#I2~

// On EET the "we travelled together" reply needs is_i2_not_met_bg1
// (lib/platform.tpa; empty on BG2:EE): an Isolde who joined in BG1 is moved
// here and greeted by bg2/dlg/eet_reunion.d, so this stranger never travelled
// with the player if BG1 spawned her.
IF ~Global("IS#I2Met","GLOBAL",0)~ THEN BEGIN first_meeting
  SAY @1100
  IF ~%is_i2_not_met_bg1%~ THEN REPLY @1101 DO ~SetGlobal("IS#I2Met","GLOBAL",1)
SetGlobal("IS#I2Reunion","GLOBAL",1)~ GOTO reunion
  IF ~~ THEN REPLY @1102 DO ~SetGlobal("IS#I2Met","GLOBAL",1)~ GOTO introduction
  IF ~~ THEN REPLY @1103 DO ~SetGlobal("IS#I2Met","GLOBAL",1)~ GOTO rebuffed
END

// --- Reunion: they travelled together on the Sword Coast ---
IF ~~ THEN BEGIN reunion
  SAY @1104
  IF ~~ THEN REPLY @1105 GOTO reunion_home
  IF ~~ THEN REPLY @1106 GOTO reunion_aldren
END

IF ~~ THEN BEGIN reunion_home
  SAY @1107
  IF ~~ THEN GOTO reunion_aldren
END

IF ~~ THEN BEGIN reunion_aldren
  SAY @1108 = @1109
  IF ~~ THEN GOTO reunion_offer
END

IF ~~ THEN BEGIN reunion_offer
  SAY @1110
  IF ~~ THEN REPLY @1111 GOTO accept_reunion
  IF ~~ THEN REPLY @1112 GOTO decline
END

// --- First meeting ---
IF ~~ THEN BEGIN introduction
  SAY @1113 = @1114
  IF ~~ THEN GOTO recruitment_offer
END

IF ~~ THEN BEGIN recruitment_offer
  SAY @1115
  IF ~~ THEN REPLY @1116 GOTO accept
  IF ~~ THEN REPLY @1112 GOTO decline
END

IF ~~ THEN BEGIN rebuffed
  SAY @1117
  IF ~~ THEN EXIT
END

// --- Joining or waiting ---
IF ~~ THEN BEGIN accept
  SAY @1118
  IF ~~ THEN DO ~SetGlobal("IS#I2KickedOut","GLOBAL",0)
JoinParty()~ EXIT
END

IF ~~ THEN BEGIN accept_reunion
  SAY @1119
  IF ~~ THEN DO ~SetGlobal("IS#I2KickedOut","GLOBAL",0)
JoinParty()~ EXIT
END

IF ~~ THEN BEGIN decline
  SAY @1120
  IF ~~ THEN EXIT
END

// --- Talking to her again before she has joined ---
IF ~Global("IS#I2Met","GLOBAL",1)
Global("IS#I2Reunion","GLOBAL",1)~ THEN BEGIN meet_again_reunion
  SAY @1122
  IF ~~ THEN REPLY @1111 GOTO accept_reunion
  IF ~~ THEN REPLY @1124 GOTO decline
END

IF ~Global("IS#I2Met","GLOBAL",1)
!Global("IS#I2Reunion","GLOBAL",1)~ THEN BEGIN meet_again
  SAY @1121
  IF ~~ THEN REPLY @1123 GOTO accept
  IF ~~ THEN REPLY @1124 GOTO decline
END

// ---------------------------------------------------------------------------
// Dismissal and re-recruitment
// ---------------------------------------------------------------------------
BEGIN ~IS#I2P~

IF ~Global("IS#I2KickedOut","GLOBAL",0)~ THEN BEGIN dismissed
  SAY @1130
  IF ~~ THEN REPLY @1131 GOTO stay_in_party
  IF ~!Global("Chapter","GLOBAL",%is_ch_4%)
!Global("Chapter","GLOBAL",%is_ch_5%)~ THEN REPLY @1132 GOTO wait_here
  IF ~~ THEN REPLY @1133 GOTO go_back
END

IF ~~ THEN BEGIN stay_in_party
  SAY @1135
  IF ~~ THEN DO ~JoinParty()~ EXIT
END

IF ~~ THEN BEGIN wait_here
  SAY @1136
  IF ~~ THEN DO ~SetGlobal("IS#I2KickedOut","GLOBAL",1)~ EXIT
END

IF ~~ THEN BEGIN go_back
  SAY @1137
  IF ~~ THEN DO ~SetGlobal("IS#I2KickedOut","GLOBAL",1)
MoveGlobal("%is_bg2_area%",Myself,[%is_bg2_x%.%is_bg2_y%])~ EXIT
END

// Rejoining restarts the talk timer (IS#I2.BCS), so no talk is raised the
// moment she is back in the party.
IF ~Global("IS#I2KickedOut","GLOBAL",1)~ THEN BEGIN rejoin_offer
  SAY @1140
  IF ~~ THEN REPLY @1141 DO ~SetGlobal("IS#I2KickedOut","GLOBAL",0)
RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)
JoinParty()~ EXIT
  IF ~~ THEN REPLY @1142 GOTO keep_waiting
END

IF ~~ THEN BEGIN keep_waiting
  SAY @1143
  IF ~~ THEN EXIT
END

// ---------------------------------------------------------------------------
// Joined dialogue. Created empty here; later files append to it, so this file
// must be compiled before them.
// ---------------------------------------------------------------------------
BEGIN ~IS#I2J~
