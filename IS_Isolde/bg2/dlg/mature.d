// Optional component 4 (lib/mature.tpa). Player-facing strings live in
// bg2_romance_mature.tra, which is kept out of the repository. The override
// script queues one scene (IS#MaturePending = scene number); only the opening
// state needs a trigger. Every scene is for a male protagonist.
// Generated from the scene document; keep the state names stable.
APPEND ~IS#I2J~

// 1. Stay a Little Longer
IF ~Global("IS#MaturePending","GLOBAL",1)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)
GlobalGT("Chapter","GLOBAL",%is_mature_soa_min%)
GlobalLT("Chapter","GLOBAL",%is_ch_8%)
Global("IS#I2Inv3","GLOBAL",1)
GlobalGT("IS#I2Rom","GLOBAL",31)
Gender(Player1,MALE)~ THEN BEGIN is_mature_1_open_0
  SAY @7310
  IF ~~ THEN GOTO is_mature_1_open_1
END

IF ~~ THEN BEGIN is_mature_1_open_1
  SAY @7311
  IF ~~ THEN REPLY @7312 DO ~SetGlobal("IS#Mature1","GLOBAL",2) SetGlobal("IS#MaturePending","GLOBAL",0)~ GOTO is_mature_1_body_0
  IF ~~ THEN REPLY @7313 DO ~SetGlobal("IS#Mature1","GLOBAL",3) SetGlobal("IS#MaturePending","GLOBAL",0)~ GOTO is_mature_1_decline
  IF ~~ THEN REPLY @7300 DO ~SetGlobal("IS#MaturePending","GLOBAL",0)~ EXIT
END

IF ~~ THEN BEGIN is_mature_1_body_0
  SAY @7314
  IF ~~ THEN GOTO is_mature_1_body_1
END

IF ~~ THEN BEGIN is_mature_1_body_1
  SAY @7315
  IF ~~ THEN REPLY @7316 GOTO is_mature_1_body_2
END

IF ~~ THEN BEGIN is_mature_1_body_2
  SAY @7317
  IF ~~ THEN GOTO is_mature_1_body_3
END

IF ~~ THEN BEGIN is_mature_1_body_3
  SAY @7318
  IF ~~ THEN GOTO is_mature_1_body_4
END

IF ~~ THEN BEGIN is_mature_1_body_4
  SAY @7319
  IF ~~ THEN REPLY @7320 GOTO is_mature_1_body_5
END

IF ~~ THEN BEGIN is_mature_1_body_5
  SAY @7321
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_mature_1_decline
  SAY @7322
  IF ~~ THEN EXIT
END

// 2. A Second Dance
IF ~Global("IS#MaturePending","GLOBAL",2)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)
GlobalGT("Chapter","GLOBAL",%is_mature_soa_min%)
GlobalLT("Chapter","GLOBAL",%is_ch_8%)
Global("IS#I2Inv3","GLOBAL",1)
GlobalGT("IS#I2Rom","GLOBAL",55)
%is_mature_inn%
Gender(Player1,MALE)~ THEN BEGIN is_mature_2_open_0
  SAY @7330
  IF ~~ THEN GOTO is_mature_2_open_1
END

IF ~~ THEN BEGIN is_mature_2_open_1
  SAY @7331
  IF ~~ THEN REPLY @7332 DO ~SetGlobal("IS#Mature2","GLOBAL",2) SetGlobal("IS#MaturePending","GLOBAL",0)~ GOTO is_mature_2_body_0
  IF ~~ THEN REPLY @7333 DO ~SetGlobal("IS#Mature2","GLOBAL",3) SetGlobal("IS#MaturePending","GLOBAL",0)~ GOTO is_mature_2_decline
  IF ~~ THEN REPLY @7300 DO ~SetGlobal("IS#MaturePending","GLOBAL",0)~ EXIT
END

IF ~~ THEN BEGIN is_mature_2_body_0
  SAY @7334
  IF ~~ THEN GOTO is_mature_2_body_1
END

IF ~~ THEN BEGIN is_mature_2_body_1
  SAY @7335
  IF ~~ THEN GOTO is_mature_2_body_2
END

IF ~~ THEN BEGIN is_mature_2_body_2
  SAY @7336
  IF ~~ THEN GOTO is_mature_2_body_3
END

IF ~~ THEN BEGIN is_mature_2_body_3
  SAY @7337
  IF ~~ THEN REPLY @7338 GOTO is_mature_2_body_4
END

IF ~~ THEN BEGIN is_mature_2_body_4
  SAY @7339
  IF ~~ THEN GOTO is_mature_2_body_5
END

IF ~~ THEN BEGIN is_mature_2_body_5
  SAY @7340
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_mature_2_decline
  SAY @7341
  IF ~~ THEN EXIT
END

// 4. Leave It Unwritten
IF ~Global("IS#MaturePending","GLOBAL",4)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)
GlobalGT("Chapter","GLOBAL",%is_mature_soa_min%)
GlobalLT("Chapter","GLOBAL",%is_ch_8%)
Global("IS#I2Inv3","GLOBAL",1)
GlobalGT("IS#I2Rom","GLOBAL",57)
Gender(Player1,MALE)~ THEN BEGIN is_mature_4_open_0
  SAY @7360
  IF ~~ THEN REPLY @7361 DO ~SetGlobal("IS#Mature4","GLOBAL",2) SetGlobal("IS#MaturePending","GLOBAL",0)~ GOTO is_mature_4_body_0
  IF ~~ THEN REPLY @7362 DO ~SetGlobal("IS#Mature4","GLOBAL",3) SetGlobal("IS#MaturePending","GLOBAL",0)~ GOTO is_mature_4_decline
  IF ~~ THEN REPLY @7300 DO ~SetGlobal("IS#MaturePending","GLOBAL",0)~ EXIT
END

IF ~~ THEN BEGIN is_mature_4_body_0
  SAY @7363
  IF ~~ THEN REPLY @7364 GOTO is_mature_4_body_1
END

IF ~~ THEN BEGIN is_mature_4_body_1
  SAY @7365
  IF ~~ THEN GOTO is_mature_4_body_2
END

IF ~~ THEN BEGIN is_mature_4_body_2
  SAY @7366
  IF ~~ THEN GOTO is_mature_4_body_3
END

IF ~~ THEN BEGIN is_mature_4_body_3
  SAY @7367
  IF ~~ THEN GOTO is_mature_4_body_4
END

IF ~~ THEN BEGIN is_mature_4_body_4
  SAY @7368
  IF ~~ THEN REPLY @7369 GOTO is_mature_4_body_5
END

IF ~~ THEN BEGIN is_mature_4_body_5
  SAY @7370
  IF ~~ THEN GOTO is_mature_4_body_6
END

IF ~~ THEN BEGIN is_mature_4_body_6
  SAY @7371
  IF ~~ THEN GOTO is_mature_4_body_7
END

IF ~~ THEN BEGIN is_mature_4_body_7
  SAY @7372
  IF ~~ THEN REPLY @7373 GOTO is_mature_4_body_8
END

IF ~~ THEN BEGIN is_mature_4_body_8
  SAY @7374
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_mature_4_decline
  SAY @7375
  IF ~~ THEN EXIT
END

// 6. A Private Arrangement
IF ~Global("IS#MaturePending","GLOBAL",6)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)
GlobalGT("Chapter","GLOBAL",%is_mature_soa_min%)
GlobalLT("Chapter","GLOBAL",%is_ch_8%)
Global("IS#I2Inv3","GLOBAL",1)
GlobalGT("IS#I2Rom","GLOBAL",45)
Global("IS#I2Inv4","GLOBAL",1)
%is_mature_inn%
Gender(Player1,MALE)~ THEN BEGIN is_mature_6_open_0
  SAY @7400
  IF ~~ THEN GOTO is_mature_6_open_1
END

IF ~~ THEN BEGIN is_mature_6_open_1
  SAY @7401
  IF ~~ THEN REPLY @7402 DO ~SetGlobal("IS#Mature6","GLOBAL",2) SetGlobal("IS#MaturePending","GLOBAL",0)~ GOTO is_mature_6_body_0
  IF ~~ THEN REPLY @7403 DO ~SetGlobal("IS#Mature6","GLOBAL",3) SetGlobal("IS#MaturePending","GLOBAL",0)~ GOTO is_mature_6_decline
  IF ~~ THEN REPLY @7300 DO ~SetGlobal("IS#MaturePending","GLOBAL",0)~ EXIT
END

IF ~~ THEN BEGIN is_mature_6_body_0
  SAY @7404
  IF ~~ THEN GOTO is_mature_6_body_1
END

IF ~~ THEN BEGIN is_mature_6_body_1
  SAY @7405
  IF ~~ THEN GOTO is_mature_6_body_2
END

IF ~~ THEN BEGIN is_mature_6_body_2
  SAY @7406
  IF ~~ THEN GOTO is_mature_6_body_3
END

IF ~~ THEN BEGIN is_mature_6_body_3
  SAY @7407
  IF ~~ THEN GOTO is_mature_6_body_4
END

IF ~~ THEN BEGIN is_mature_6_body_4
  SAY @7408
  IF ~~ THEN REPLY @7409 GOTO is_mature_6_body_5
END

IF ~~ THEN BEGIN is_mature_6_body_5
  SAY @7410
  IF ~~ THEN GOTO is_mature_6_body_6
END

IF ~~ THEN BEGIN is_mature_6_body_6
  SAY @7411
  IF ~~ THEN GOTO is_mature_6_body_7
END

IF ~~ THEN BEGIN is_mature_6_body_7
  SAY @7412
  IF ~~ THEN REPLY @7413 GOTO is_mature_6_body_8
END

IF ~~ THEN BEGIN is_mature_6_body_8
  SAY @7414
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_mature_6_decline
  SAY @7415
  IF ~~ THEN EXIT
END

END
