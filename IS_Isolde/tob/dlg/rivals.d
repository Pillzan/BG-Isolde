// Isolde and Elara as rivals in Throne of Bhaal: the choice talk. Compiled with
// EVALUATE_BUFFER from lib/tob.tpa, inside the check for ED#E25B.DLG, after
// elara.d (IS#I25J and Elara's ED#E25J must exist). Text: rivals.tra
// (@7150-@7219). Her script name is %is_elara_dv% (not needed here: the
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
// Every answer unfreezes (IS#RivFreeze 0) and sets IS#RivTalk 3 (done) or 2.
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
  IF ~~ THEN REPLY @7155 DO ~SetGlobal("IS#RivChoice","GLOBAL",1) SetGlobal("IS#I2RomActive","GLOBAL",5) SetGlobal("IS#I25Rom","GLOBAL",%is_i25_rom_done%) SetGlobal("IS#RivFreeze","GLOBAL",0) SetGlobal("IS#RivTalk","GLOBAL",3) SetGlobal("IS#I2RomOther","GLOBAL",2)~ GOTO is_riv_f_elara
  IF ~~ THEN REPLY @7156 DO ~SetGlobal("IS#RivChoice","GLOBAL",2) SetGlobal("ED#E2RomActive","GLOBAL",2) SetGlobal("IS#RivFreeze","GLOBAL",0) SetGlobal("IS#RivTalk","GLOBAL",3) SetGlobal("IS#I2RomOther","GLOBAL",2)~ EXTERN ~ED#E25J~ is_riv_f_isolde
  IF ~~ THEN REPLY @7157 DO ~SetGlobal("IS#RivChoice","GLOBAL",3) SetGlobal("ED#E2RomActive","GLOBAL",2) SetGlobal("IS#I2RomActive","GLOBAL",5) SetGlobal("IS#I25Rom","GLOBAL",%is_i25_rom_done%) SetGlobal("IS#RivFreeze","GLOBAL",0) SetGlobal("IS#RivTalk","GLOBAL",3) SetGlobal("IS#I2RomOther","GLOBAL",2)~ GOTO is_riv_f_neither
  IF ~GlobalLT("IS#RivDefer","GLOBAL",2)~ THEN REPLY @7158 DO ~IncrementGlobal("IS#RivDefer","GLOBAL",1) SetGlobal("IS#RivTalk","GLOBAL",2) SetGlobal("IS#I2Rested","GLOBAL",0)~ GOTO is_riv_notyet
END

IF ~~ THEN BEGIN is_riv_ask1
  SAY @7153
  IF ~~ THEN REPLY @7155 DO ~SetGlobal("IS#RivChoice","GLOBAL",1) SetGlobal("IS#I2RomActive","GLOBAL",5) SetGlobal("IS#I25Rom","GLOBAL",%is_i25_rom_done%) SetGlobal("IS#RivFreeze","GLOBAL",0) SetGlobal("IS#RivTalk","GLOBAL",3) SetGlobal("IS#I2RomOther","GLOBAL",2)~ GOTO is_riv_f_elara
  IF ~~ THEN REPLY @7156 DO ~SetGlobal("IS#RivChoice","GLOBAL",2) SetGlobal("ED#E2RomActive","GLOBAL",2) SetGlobal("IS#RivFreeze","GLOBAL",0) SetGlobal("IS#RivTalk","GLOBAL",3) SetGlobal("IS#I2RomOther","GLOBAL",2)~ EXTERN ~ED#E25J~ is_riv_f_isolde
  IF ~~ THEN REPLY @7157 DO ~SetGlobal("IS#RivChoice","GLOBAL",3) SetGlobal("ED#E2RomActive","GLOBAL",2) SetGlobal("IS#I2RomActive","GLOBAL",5) SetGlobal("IS#I25Rom","GLOBAL",%is_i25_rom_done%) SetGlobal("IS#RivFreeze","GLOBAL",0) SetGlobal("IS#RivTalk","GLOBAL",3) SetGlobal("IS#I2RomOther","GLOBAL",2)~ GOTO is_riv_f_neither
  IF ~GlobalLT("IS#RivDefer","GLOBAL",2)~ THEN REPLY @7158 DO ~IncrementGlobal("IS#RivDefer","GLOBAL",1) SetGlobal("IS#RivTalk","GLOBAL",2) SetGlobal("IS#I2Rested","GLOBAL",0)~ GOTO is_riv_notyet
END

IF ~~ THEN BEGIN is_riv_ask2
  SAY @7154
  IF ~~ THEN REPLY @7155 DO ~SetGlobal("IS#RivChoice","GLOBAL",1) SetGlobal("IS#I2RomActive","GLOBAL",5) SetGlobal("IS#I25Rom","GLOBAL",%is_i25_rom_done%) SetGlobal("IS#RivFreeze","GLOBAL",0) SetGlobal("IS#RivTalk","GLOBAL",3) SetGlobal("IS#I2RomOther","GLOBAL",2)~ GOTO is_riv_f_elara
  IF ~~ THEN REPLY @7156 DO ~SetGlobal("IS#RivChoice","GLOBAL",2) SetGlobal("ED#E2RomActive","GLOBAL",2) SetGlobal("IS#RivFreeze","GLOBAL",0) SetGlobal("IS#RivTalk","GLOBAL",3) SetGlobal("IS#I2RomOther","GLOBAL",2)~ EXTERN ~ED#E25J~ is_riv_f_isolde
  IF ~~ THEN REPLY @7157 DO ~SetGlobal("IS#RivChoice","GLOBAL",3) SetGlobal("ED#E2RomActive","GLOBAL",2) SetGlobal("IS#I2RomActive","GLOBAL",5) SetGlobal("IS#I25Rom","GLOBAL",%is_i25_rom_done%) SetGlobal("IS#RivFreeze","GLOBAL",0) SetGlobal("IS#RivTalk","GLOBAL",3) SetGlobal("IS#I2RomOther","GLOBAL",2)~ GOTO is_riv_f_neither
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
