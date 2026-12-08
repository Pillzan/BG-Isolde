// Isolde and Elara as rivals in Throne of Bhaal: the choice talk. Compiled with
// EVALUATE_BUFFER from lib/tob.tpa, inside the check for ED#E25B.DLG, after
// elara.d (IS#I25J and Elara's ED#E25J must exist). Text: rivals.tra
// (@7150-@7219 the choice talk, @7100-@7149 and @7220-@7249 the banters below).
// Her script name is %is_elara_dv% (not needed in the choice talk: the
// speakers are the two join files).
//
// While both ToB romances are active both freeze (IS#RivFreeze 1, blocks in
// tob/baf/IS#I225.baf and rivals_elara.baf). Isolde's script makes IS#RivTalk 1
// and starts the talk: Isolde opens, Elara speaks once, Isolde asks (the third
// ask says there is no fourth), then the player answers:
//
//   Elara     IS#RivChoice 1, Isolde's romance ends (IS#I2RomActive 5)
//   Isolde    IS#RivChoice 2, Elara's romance ends (ED#E2RomActive 2)
//   Neither   IS#RivChoice 3, both end
//   Not yet   IS#RivDefer +1, IS#RivTalk 2 (back to 1 at the next rest); only
//             while IS#RivDefer is below 2
//
// Every answer unfreezes (IS#RivFreeze 0) and sets IS#RivTalk 3 (done) or 2; the
// three choices also
// restart IS#I25BRivalTimer, so the closing banter waits a delay.
// The one who ends says a short farewell and stays. IS#I2RomOther 2: the
// other-romance talk is settled. IS#I25Rom is_i25_rom_done (22): her ToB
// romance items are over. Elara's own side (her talks) reads
// ED#E2RomActive 2 as ended. IS#I2RomActive 5 = ended by the rivalry choice.
//
// On EET, EET_end merges ED#E25J into ED#E2J and rewrites every EXTERN into it.

// The talk's first state (the only one with this trigger). It comes after the
// friendship and romance talks: one that is ready at the same time is played
// first, and this one follows (it stays ready until answered).
CHAIN IF ~Global("IS#RivTalk","GLOBAL",1)
InParty("%is_elara_dv%")
IsValidForPartyDialogue("%is_elara_dv%")~ THEN ~IS#I25J~ is_riv_choice
  @7150
  == ~ED#E25J~ @7151
END
  IF ~Global("IS#RivDefer","GLOBAL",0)~ EXTERN ~IS#I25J~ is_riv_ask0
  IF ~Global("IS#RivDefer","GLOBAL",1)~ EXTERN ~IS#I25J~ is_riv_ask1
  IF ~Global("IS#RivDefer","GLOBAL",2)~ EXTERN ~IS#I25J~ is_riv_ask2

APPEND ~IS#I25J~

// Isolde asks. One state per ask (IS#RivDefer 0, 1, 2); the third has no
// "not yet" reply.
IF ~~ THEN BEGIN is_riv_ask0
  SAY @7152
  IF ~~ THEN REPLY @7155 DO ~SetGlobal("IS#RivChoice","GLOBAL",1) SetGlobal("IS#I2RomActive","GLOBAL",5) SetGlobal("IS#I25Rom","GLOBAL",%is_i25_rom_done%) SetGlobal("IS#RivFreeze","GLOBAL",0) SetGlobal("IS#RivTalk","GLOBAL",3) SetGlobal("IS#I2RomOther","GLOBAL",2) RealSetGlobalTimer("IS#I25BRivalTimer","GLOBAL",%is_banter_delay%)~ GOTO is_riv_f_elara
  IF ~~ THEN REPLY @7156 DO ~SetGlobal("IS#RivChoice","GLOBAL",2) SetGlobal("ED#E2RomActive","GLOBAL",2) SetGlobal("IS#RivFreeze","GLOBAL",0) SetGlobal("IS#RivTalk","GLOBAL",3) SetGlobal("IS#I2RomOther","GLOBAL",2) RealSetGlobalTimer("IS#I25BRivalTimer","GLOBAL",%is_banter_delay%)~ EXTERN ~ED#E25J~ is_riv_f_isolde
  IF ~~ THEN REPLY @7157 DO ~SetGlobal("IS#RivChoice","GLOBAL",3) SetGlobal("ED#E2RomActive","GLOBAL",2) SetGlobal("IS#I2RomActive","GLOBAL",5) SetGlobal("IS#I25Rom","GLOBAL",%is_i25_rom_done%) SetGlobal("IS#RivFreeze","GLOBAL",0) SetGlobal("IS#RivTalk","GLOBAL",3) SetGlobal("IS#I2RomOther","GLOBAL",2) RealSetGlobalTimer("IS#I25BRivalTimer","GLOBAL",%is_banter_delay%)~ GOTO is_riv_f_neither
  IF ~GlobalLT("IS#RivDefer","GLOBAL",2)~ THEN REPLY @7158 DO ~IncrementGlobal("IS#RivDefer","GLOBAL",1) SetGlobal("IS#RivTalk","GLOBAL",2) SetGlobal("IS#I2Rested","GLOBAL",0)~ GOTO is_riv_notyet
END

IF ~~ THEN BEGIN is_riv_ask1
  SAY @7153
  IF ~~ THEN REPLY @7155 DO ~SetGlobal("IS#RivChoice","GLOBAL",1) SetGlobal("IS#I2RomActive","GLOBAL",5) SetGlobal("IS#I25Rom","GLOBAL",%is_i25_rom_done%) SetGlobal("IS#RivFreeze","GLOBAL",0) SetGlobal("IS#RivTalk","GLOBAL",3) SetGlobal("IS#I2RomOther","GLOBAL",2) RealSetGlobalTimer("IS#I25BRivalTimer","GLOBAL",%is_banter_delay%)~ GOTO is_riv_f_elara
  IF ~~ THEN REPLY @7156 DO ~SetGlobal("IS#RivChoice","GLOBAL",2) SetGlobal("ED#E2RomActive","GLOBAL",2) SetGlobal("IS#RivFreeze","GLOBAL",0) SetGlobal("IS#RivTalk","GLOBAL",3) SetGlobal("IS#I2RomOther","GLOBAL",2) RealSetGlobalTimer("IS#I25BRivalTimer","GLOBAL",%is_banter_delay%)~ EXTERN ~ED#E25J~ is_riv_f_isolde
  IF ~~ THEN REPLY @7157 DO ~SetGlobal("IS#RivChoice","GLOBAL",3) SetGlobal("ED#E2RomActive","GLOBAL",2) SetGlobal("IS#I2RomActive","GLOBAL",5) SetGlobal("IS#I25Rom","GLOBAL",%is_i25_rom_done%) SetGlobal("IS#RivFreeze","GLOBAL",0) SetGlobal("IS#RivTalk","GLOBAL",3) SetGlobal("IS#I2RomOther","GLOBAL",2) RealSetGlobalTimer("IS#I25BRivalTimer","GLOBAL",%is_banter_delay%)~ GOTO is_riv_f_neither
  IF ~GlobalLT("IS#RivDefer","GLOBAL",2)~ THEN REPLY @7158 DO ~IncrementGlobal("IS#RivDefer","GLOBAL",1) SetGlobal("IS#RivTalk","GLOBAL",2) SetGlobal("IS#I2Rested","GLOBAL",0)~ GOTO is_riv_notyet
END

IF ~~ THEN BEGIN is_riv_ask2
  SAY @7154
  IF ~~ THEN REPLY @7155 DO ~SetGlobal("IS#RivChoice","GLOBAL",1) SetGlobal("IS#I2RomActive","GLOBAL",5) SetGlobal("IS#I25Rom","GLOBAL",%is_i25_rom_done%) SetGlobal("IS#RivFreeze","GLOBAL",0) SetGlobal("IS#RivTalk","GLOBAL",3) SetGlobal("IS#I2RomOther","GLOBAL",2) RealSetGlobalTimer("IS#I25BRivalTimer","GLOBAL",%is_banter_delay%)~ GOTO is_riv_f_elara
  IF ~~ THEN REPLY @7156 DO ~SetGlobal("IS#RivChoice","GLOBAL",2) SetGlobal("ED#E2RomActive","GLOBAL",2) SetGlobal("IS#RivFreeze","GLOBAL",0) SetGlobal("IS#RivTalk","GLOBAL",3) SetGlobal("IS#I2RomOther","GLOBAL",2) RealSetGlobalTimer("IS#I25BRivalTimer","GLOBAL",%is_banter_delay%)~ EXTERN ~ED#E25J~ is_riv_f_isolde
  IF ~~ THEN REPLY @7157 DO ~SetGlobal("IS#RivChoice","GLOBAL",3) SetGlobal("ED#E2RomActive","GLOBAL",2) SetGlobal("IS#I2RomActive","GLOBAL",5) SetGlobal("IS#I25Rom","GLOBAL",%is_i25_rom_done%) SetGlobal("IS#RivFreeze","GLOBAL",0) SetGlobal("IS#RivTalk","GLOBAL",3) SetGlobal("IS#I2RomOther","GLOBAL",2) RealSetGlobalTimer("IS#I25BRivalTimer","GLOBAL",%is_banter_delay%)~ GOTO is_riv_f_neither
END

// Elara chosen: Isolde's farewell, one line from Elara.
IF ~~ THEN BEGIN is_riv_f_elara
  SAY @7160
  IF ~~ THEN EXTERN ~ED#E25J~ is_riv_f_elara2
END

// Isolde chosen: after Elara's farewell, one line from Isolde.
IF ~~ THEN BEGIN is_riv_f_isolde2
  SAY @7163
  IF ~~ THEN EXIT
END

// Neither: Isolde's farewell, then Elara's.
IF ~~ THEN BEGIN is_riv_f_neither
  SAY @7164
  IF ~~ THEN EXTERN ~ED#E25J~ is_riv_f_neither2
END

// Not yet.
IF ~~ THEN BEGIN is_riv_notyet
  SAY @7166
  IF ~~ THEN EXIT
END

END // APPEND IS#I25J

APPEND ~ED#E25J~

IF ~~ THEN BEGIN is_riv_f_elara2
  SAY @7161
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_riv_f_isolde
  SAY @7162
  IF ~~ THEN EXTERN ~IS#I25J~ is_riv_f_isolde2
END

IF ~~ THEN BEGIN is_riv_f_neither2
  SAY @7165
  IF ~~ THEN EXIT
END

END // APPEND ED#E25J

// =============================================================================
// The banters (tob/dlg, text @7100-@7149 and @7220-@7249). Same pattern as the
// SoA ones (bg2/dlg/rivals.d): a counter and a real-time timer of their own,
// never the friendship banters (IS#I25BElara) or the joined-talk tracks.
//
//   IS#I25BRival       banters played before the choice, 0-4
//   IS#I25BRivalTimer  real-time delay between them (%is_banter_delay% s),
//                      restarted by every opening line (%is_i25_rival_next%);
//                      a timer that was never set counts as expired
//   IS#I25BRivalEnd    closing banter: 0 not played, 1 played
//
// Before the choice (IS#RivChoice 0) while both romances are active: Isolde
// opens 1 and 3 in IS#I25B, Elara opens 2 and 4 in ED#E25B (script names
// %is_dv% and %is_elara_dv%). After the choice the ended romance is no longer 1
// (ED#E2RomActive 2, IS#I2RomActive 5), so the closing banter asks for
// IS#RivChoice 1-3 only; the one who was not chosen speaks first, and there is
// none for IS#RivChoice 4 (no answer, set in AR6200). No banter sets a romance
// or choice global.
// =============================================================================

// --- 1 (Isolde opens): whom a god keeps beside <CHARNAME> ---
CHAIN IF ~Global("IS#I25BRival","GLOBAL",0)
Global("IS#RivChoice","GLOBAL",0)
!Global("IS#RivTalk","GLOBAL",1)
Global("ED#E2RomActive","GLOBAL",1)
Global("IS#I2RomActive","GLOBAL",1)
IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
RealGlobalTimerExpired("IS#I25BRivalTimer","GLOBAL")~ THEN ~IS#I25B~ is_i25_rival1
  @7100 DO ~%is_i25_rival_next%~
  == ~ED#E25B~ @7101
  == ~IS#I25B~ @7102
  == ~ED#E25B~ @7103
  == ~IS#I25B~ @7104
  == ~ED#E25B~ @7105
  == ~IS#I25B~ @7106
  == ~ED#E25B~ @7107
  == ~IS#I25B~ @7108
  == ~ED#E25B~ @7109
EXIT

// --- 2 (Elara opens): Elara is afraid of losing ---
CHAIN IF ~Global("IS#I25BRival","GLOBAL",1)
Global("IS#RivChoice","GLOBAL",0)
!Global("IS#RivTalk","GLOBAL",1)
Global("ED#E2RomActive","GLOBAL",1)
Global("IS#I2RomActive","GLOBAL",1)
IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
RealGlobalTimerExpired("IS#I25BRivalTimer","GLOBAL")~ THEN ~ED#E25B~ is_i25_rival2
  @7110 DO ~%is_i25_rival_next%~
  == ~IS#I25B~ @7111
  == ~ED#E25B~ @7112
  == ~IS#I25B~ @7113
  == ~ED#E25B~ @7114
  == ~IS#I25B~ @7115
  == ~ED#E25B~ @7116
  == ~IS#I25B~ @7117
  == ~ED#E25B~ @7118
  == ~IS#I25B~ @7119
EXIT

// --- 3 (Isolde opens): Isolde is afraid too ---
CHAIN IF ~Global("IS#I25BRival","GLOBAL",2)
Global("IS#RivChoice","GLOBAL",0)
!Global("IS#RivTalk","GLOBAL",1)
Global("ED#E2RomActive","GLOBAL",1)
Global("IS#I2RomActive","GLOBAL",1)
IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
RealGlobalTimerExpired("IS#I25BRivalTimer","GLOBAL")~ THEN ~IS#I25B~ is_i25_rival3
  @7120 DO ~%is_i25_rival_next%~
  == ~ED#E25B~ @7121
  == ~IS#I25B~ @7122
  == ~ED#E25B~ @7123
  == ~IS#I25B~ @7124
  == ~ED#E25B~ @7125
  == ~IS#I25B~ @7126
  == ~ED#E25B~ @7127
  == ~IS#I25B~ @7128
  == ~ED#E25B~ @7129
EXIT

// --- 4 (Elara opens): a truce until <CHARNAME> decides ---
CHAIN IF ~Global("IS#I25BRival","GLOBAL",3)
Global("IS#RivChoice","GLOBAL",0)
!Global("IS#RivTalk","GLOBAL",1)
Global("ED#E2RomActive","GLOBAL",1)
Global("IS#I2RomActive","GLOBAL",1)
IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
RealGlobalTimerExpired("IS#I25BRivalTimer","GLOBAL")~ THEN ~ED#E25B~ is_i25_rival4
  @7130 DO ~%is_i25_rival_next%~
  == ~IS#I25B~ @7131
  == ~ED#E25B~ @7132
  == ~IS#I25B~ @7133
  == ~ED#E25B~ @7134
  == ~IS#I25B~ @7135
  == ~ED#E25B~ @7136
  == ~IS#I25B~ @7137
  == ~ED#E25B~ @7138
  == ~IS#I25B~ @7139
EXIT

// --- closing, IS#RivChoice 1 (Isolde opens): Elara was chosen; Isolde speaks first ---
CHAIN IF ~Global("IS#I25BRivalEnd","GLOBAL",0)
GlobalGT("IS#RivChoice","GLOBAL",0)
GlobalLT("IS#RivChoice","GLOBAL",4)
Global("IS#RivChoice","GLOBAL",1)
IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
RealGlobalTimerExpired("IS#I25BRivalTimer","GLOBAL")~ THEN ~IS#I25B~ is_i25_rival_end1
  @7220 DO ~%is_i25_rival_end%~
  == ~ED#E25B~ @7221
  == ~IS#I25B~ @7222
  == ~ED#E25B~ @7223
  == ~IS#I25B~ @7224
  == ~ED#E25B~ @7225
  == ~IS#I25B~ @7226
  == ~ED#E25B~ @7227
  == ~IS#I25B~ @7228
  == ~ED#E25B~ @7229
EXIT

// --- closing, IS#RivChoice 2 (Elara opens): Isolde was chosen; Elara speaks first ---
CHAIN IF ~Global("IS#I25BRivalEnd","GLOBAL",0)
GlobalGT("IS#RivChoice","GLOBAL",0)
GlobalLT("IS#RivChoice","GLOBAL",4)
Global("IS#RivChoice","GLOBAL",2)
IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
RealGlobalTimerExpired("IS#I25BRivalTimer","GLOBAL")~ THEN ~ED#E25B~ is_i25_rival_end2
  @7230 DO ~%is_i25_rival_end%~
  == ~IS#I25B~ @7231
  == ~ED#E25B~ @7232
  == ~IS#I25B~ @7233
  == ~ED#E25B~ @7234
  == ~IS#I25B~ @7235
  == ~ED#E25B~ @7236
  == ~IS#I25B~ @7237
  == ~ED#E25B~ @7238
  == ~IS#I25B~ @7239
EXIT

// --- closing, IS#RivChoice 3 (Isolde opens): neither; shared consolation ---
CHAIN IF ~Global("IS#I25BRivalEnd","GLOBAL",0)
GlobalGT("IS#RivChoice","GLOBAL",0)
GlobalLT("IS#RivChoice","GLOBAL",4)
Global("IS#RivChoice","GLOBAL",3)
IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
RealGlobalTimerExpired("IS#I25BRivalTimer","GLOBAL")~ THEN ~IS#I25B~ is_i25_rival_end3
  @7240 DO ~%is_i25_rival_end%~
  == ~ED#E25B~ @7241
  == ~IS#I25B~ @7242
  == ~ED#E25B~ @7243
  == ~IS#I25B~ @7244
  == ~ED#E25B~ @7245
  == ~IS#I25B~ @7246
  == ~ED#E25B~ @7247
  == ~IS#I25B~ @7248
  == ~ED#E25B~ @7249
EXIT
