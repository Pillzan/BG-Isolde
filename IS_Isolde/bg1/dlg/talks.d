// Isolde-initiated talks with the player, appended to IS#ISOLJ.
//
// IS#Talk counts talks: even = waiting for the timer, odd = talk ready.
// Her override script (bg1/baf/IS#ISOL.baf) makes it odd and starts the
// dialogue; every opening reply below makes it even again and restarts the
// timer (%is_talk_next%, lib/bg1.tpa). Compiled with EVALUATE_BUFFER.
//
// Every talk state also needs CHAPTER below 8 and SOD_fromimport 0 (see
// bg1/baf/IS#ISOL.baf): the script blocks that start a talk are gated, but a
// player who clicks her uses this file directly, and a talk left ready (odd)
// at the end of BG1 must not play in SoD, nor later on EET, where EET_end
// merges IS#ISOLJ into IS#I2J (the join file of SoD, SoA and ToB).
//
// Seeds for the planned BG2 romance (read nowhere in BG1):
//   IS#Warmth   +1 for each warm or tender reply (talks 3, 6, 7, 8)
//   IS#Promise  1 if the player promised to go to Athkatla with her (talk 8)
//
// Flirt track (text in bg1_flirt.tra): talks 1, 3, 7 and 8 have a fourth reply
// that adds 1 to IS#Flirt. It is hidden once the peak was answered
// (IS#FlirtEnd) or talk 9 has played (bg1/dlg/talk9.d).

APPEND ~IS#ISOLJ~

// --- Talk 1: fear of dying --------------------------------------------------
IF ~Global("IS#Talk","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talk1
  SAY @200
  IF ~~ THEN REPLY @201 DO ~%is_talk_next%~ GOTO talk1_everyone
  IF ~~ THEN REPLY @202 DO ~%is_talk_next%~ GOTO talk1_before
  IF ~~ THEN REPLY @203 DO ~%is_talk_next%~ GOTO talk1_later
  IF ~Global("IS#FlirtEnd","GLOBAL",0) GlobalLT("IS#Talk9","GLOBAL",2)~ THEN REPLY @4200 DO ~%is_talk_next% IncrementGlobal("IS#Flirt","GLOBAL",1)~ GOTO talk1_flirt
END

IF ~~ THEN BEGIN talk1_everyone
  SAY @204 = @205 = @208
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk1_before
  SAY @206 = @205 = @208
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk1_later
  SAY @207
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk1_flirt
  SAY @4201 = @208
  IF ~~ THEN EXIT
END

// --- Talk 2: the gravedigger's daughter --------------------------------------
IF ~Global("IS#Talk","GLOBAL",3) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talk2
  SAY @210
  IF ~~ THEN REPLY @211 DO ~%is_talk_next%~ GOTO talk2_grim
  IF ~~ THEN REPLY @212 DO ~%is_talk_next%~ GOTO talk2_father
  IF ~~ THEN REPLY @213 DO ~%is_talk_next%~ GOTO talk2_mother
END

IF ~~ THEN BEGIN talk2_grim
  SAY @214 = @217
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk2_father
  SAY @215 = @217
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk2_mother
  SAY @216 = @217
  IF ~~ THEN EXIT
END

// --- Talk 3: rain -------------------------------------------------------------
IF ~Global("IS#Talk","GLOBAL",5) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talk3
  SAY @220
  IF ~~ THEN REPLY @221 DO ~%is_talk_next%~ GOTO talk3_leave
  IF ~~ THEN REPLY @222 DO ~%is_talk_next% IncrementGlobal("IS#Warmth","GLOBAL",1)~ GOTO talk3_warm
  IF ~~ THEN REPLY @223 DO ~%is_talk_next%~ GOTO talk3_boots
  IF ~Global("IS#FlirtEnd","GLOBAL",0) GlobalLT("IS#Talk9","GLOBAL",2)~ THEN REPLY @4210 DO ~%is_talk_next% IncrementGlobal("IS#Flirt","GLOBAL",1)~ GOTO talk3_flirt
END

IF ~~ THEN BEGIN talk3_leave
  SAY @224 = @227
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk3_warm
  SAY @225 = @227
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk3_boots
  SAY @226
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk3_flirt
  SAY @4211 = @227
  IF ~~ THEN EXIT
END

// --- Talk 4 (Chapter 3+): Father Aldren -------------------------------------
IF ~Global("IS#Talk","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talk4
  SAY @230
  IF ~~ THEN REPLY @231 DO ~%is_talk_next%~ GOTO talk4_who
  IF ~~ THEN REPLY @232 DO ~%is_talk_next%~ GOTO talk4_family
  IF ~~ THEN REPLY @233 DO ~%is_talk_next%~ GOTO talk4_later
END

IF ~~ THEN BEGIN talk4_who
  SAY @234 = @235
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk4_family
  SAY @236 = @234 = @235
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk4_later
  SAY @237
  IF ~~ THEN EXIT
END

// --- Talk 5 (Chapter 3+): Gorion's rite ---------------------------------------
IF ~Global("IS#Talk","GLOBAL",9) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talk5
  SAY @240
  IF ~~ THEN REPLY @241 DO ~%is_talk_next%~ GOTO talk5_ran
  IF ~~ THEN REPLY @242 DO ~%is_talk_next%~ GOTO talk5_buried
  IF ~~ THEN REPLY @243 DO ~%is_talk_next%~ GOTO talk5_no
END

IF ~~ THEN BEGIN talk5_ran
  SAY @244 = @246
  IF ~~ THEN REPLY @247 GOTO talk5_rite
  IF ~~ THEN REPLY @248 GOTO talk5_another
END

IF ~~ THEN BEGIN talk5_buried
  SAY @245 = @246
  IF ~~ THEN REPLY @247 GOTO talk5_rite
  IF ~~ THEN REPLY @248 GOTO talk5_another
END

IF ~~ THEN BEGIN talk5_rite
  SAY @249
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk5_another
  SAY @250
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk5_no
  SAY @251
  IF ~~ THEN EXIT
END

// --- Talk 6 (Chapter 3+): the crypt -------------------------------------------
IF ~Global("IS#Talk","GLOBAL",11) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talk6
  SAY @260
  IF ~~ THEN REPLY @261 DO ~%is_talk_next%~ GOTO talk6_tell
  IF ~~ THEN REPLY @262 DO ~%is_talk_next% IncrementGlobal("IS#Warmth","GLOBAL",1)~ GOTO talk6_sit
  IF ~~ THEN REPLY @263 DO ~%is_talk_next%~ GOTO talk6_rest
END

IF ~~ THEN BEGIN talk6_tell
  SAY @264 = @265 = @266 = @269
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk6_sit
  SAY @267 = @264 = @265 = @266 = @269
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk6_rest
  SAY @268
  IF ~~ THEN EXIT
END

// --- Talk 7 (Chapter 5+): counting ----------------------------------------------
IF ~Global("IS#Talk","GLOBAL",13) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talk7
  SAY @270
  IF ~~ THEN REPLY @271 DO ~%is_talk_next%~ GOTO talk7_sweet
  IF ~~ THEN REPLY @272 DO ~%is_talk_next%~ GOTO talk7_aldren
  IF ~~ THEN REPLY @273 DO ~%is_talk_next% IncrementGlobal("IS#Warmth","GLOBAL",1)~ GOTO talk7_me
  IF ~Global("IS#FlirtEnd","GLOBAL",0) GlobalLT("IS#Talk9","GLOBAL",2)~ THEN REPLY @4220 DO ~%is_talk_next% IncrementGlobal("IS#Flirt","GLOBAL",1)~ GOTO talk7_flirt
END

IF ~~ THEN BEGIN talk7_sweet
  SAY @274 = @277
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk7_aldren
  SAY @275 = @277
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk7_me
  SAY @276 = @277
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk7_flirt
  SAY @4221 = @277
  IF ~~ THEN EXIT
END

// --- Talk 8 (Chapter 5+): what follows you -----------------------------------
IF ~Global("IS#Talk","GLOBAL",15) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talk8
  SAY @280
  IF ~~ THEN REPLY @281 DO ~%is_talk_next%~ GOTO talk8_afraid
  IF ~~ THEN REPLY @282 DO ~%is_talk_next%~ GOTO talk8_leave
  IF ~~ THEN REPLY @283 DO ~%is_talk_next%~ GOTO talk8_mean
  IF ~Global("IS#FlirtEnd","GLOBAL",0) GlobalLT("IS#Talk9","GLOBAL",2)~ THEN REPLY @4230 DO ~%is_talk_next% IncrementGlobal("IS#Flirt","GLOBAL",1)~ GOTO talk8_flirt
END

IF ~~ THEN BEGIN talk8_afraid
  SAY @284
  IF ~~ THEN GOTO talk8_athkatla
END

IF ~~ THEN BEGIN talk8_leave
  SAY @285
  IF ~~ THEN GOTO talk8_athkatla
END

IF ~~ THEN BEGIN talk8_mean
  SAY @286
  IF ~~ THEN GOTO talk8_athkatla
END

IF ~~ THEN BEGIN talk8_flirt
  SAY @4231
  IF ~~ THEN GOTO talk8_athkatla
END

IF ~~ THEN BEGIN talk8_athkatla
  SAY @287
  IF ~~ THEN REPLY @288 DO ~SetGlobal("IS#Promise","GLOBAL",1) IncrementGlobal("IS#Warmth","GLOBAL",1)~ GOTO talk8_yes
  IF ~~ THEN REPLY @289 GOTO talk8_see
END

IF ~~ THEN BEGIN talk8_yes
  SAY @290
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk8_see
  SAY @291
  IF ~~ THEN EXIT
END

END
