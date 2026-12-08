// Optional component 4 (lib/mature.tpa). Player-facing strings live in
// bg2_romance_mature.tra, which is kept out of the repository. The override
// script queues one scene (IS#MaturePending = scene number); only the opening
// state needs a trigger. Every scene is for a male protagonist.
// Generated from the scene document; keep the state names stable.
APPEND ~IS#I25J~

// 3. Your Turn to Ask
IF ~Global("IS#MaturePending","GLOBAL",3)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)
GlobalGT("Chapter","GLOBAL",%is_ch_7%)
!AreaCheck("AR6200")
OR(2)
!Global("ED#E2RomActive","GLOBAL",1)
!Global("IS#RivChoice","GLOBAL",0)
Global("IS#I2Inv6","GLOBAL",1)
Gender(Player1,MALE)~ THEN BEGIN is_mature_3_open_0
  SAY @7350
  IF ~~ THEN GOTO is_mature_3_open_1
END

IF ~~ THEN BEGIN is_mature_3_open_1
  SAY @7351
  IF ~~ THEN REPLY @7352 DO ~SetGlobal("IS#Mature3","GLOBAL",2) SetGlobal("IS#MaturePending","GLOBAL",0)~ GOTO is_mature_3_body_0
  IF ~~ THEN REPLY @7353 DO ~SetGlobal("IS#Mature3","GLOBAL",3) SetGlobal("IS#MaturePending","GLOBAL",0)~ GOTO is_mature_3_decline
END

IF ~~ THEN BEGIN is_mature_3_body_0
  SAY @7354
  IF ~~ THEN GOTO is_mature_3_body_1
END

IF ~~ THEN BEGIN is_mature_3_body_1
  SAY @7355
  IF ~~ THEN GOTO is_mature_3_body_2
END

IF ~~ THEN BEGIN is_mature_3_body_2
  SAY @7356
  IF ~~ THEN GOTO is_mature_3_body_3
END

IF ~~ THEN BEGIN is_mature_3_body_3
  SAY @7357
  IF ~~ THEN GOTO is_mature_3_body_4
END

IF ~~ THEN BEGIN is_mature_3_body_4
  SAY @7358
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_mature_3_decline
  SAY @7359
  IF ~~ THEN EXIT
END

// 5. A Small Indulgence
IF ~Global("IS#MaturePending","GLOBAL",5)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)
GlobalGT("Chapter","GLOBAL",%is_ch_7%)
!AreaCheck("AR6200")
OR(2)
!Global("ED#E2RomActive","GLOBAL",1)
!Global("IS#RivChoice","GLOBAL",0)
Global("IS#I2Inv5","GLOBAL",1)
Gender(Player1,MALE)~ THEN BEGIN is_mature_5_open_0
  SAY @7380
  IF ~~ THEN GOTO is_mature_5_open_1
END

IF ~~ THEN BEGIN is_mature_5_open_1
  SAY @7381
  IF ~~ THEN REPLY @7382 GOTO is_mature_5_open_2
END

IF ~~ THEN BEGIN is_mature_5_open_2
  SAY @7383
  IF ~~ THEN REPLY @7384 DO ~SetGlobal("IS#Mature5","GLOBAL",2) SetGlobal("IS#MaturePending","GLOBAL",0)~ GOTO is_mature_5_body_0
  IF ~~ THEN REPLY @7385 DO ~SetGlobal("IS#Mature5","GLOBAL",3) SetGlobal("IS#MaturePending","GLOBAL",0)~ GOTO is_mature_5_decline
  IF ~~ THEN REPLY @7300 DO ~SetGlobal("IS#MaturePending","GLOBAL",0)~ EXIT
END

IF ~~ THEN BEGIN is_mature_5_body_0
  SAY @7386
  IF ~~ THEN GOTO is_mature_5_body_1
END

IF ~~ THEN BEGIN is_mature_5_body_1
  SAY @7387
  IF ~~ THEN REPLY @7388 GOTO is_mature_5_body_2
END

IF ~~ THEN BEGIN is_mature_5_body_2
  SAY @7389
  IF ~~ THEN GOTO is_mature_5_body_3
END

IF ~~ THEN BEGIN is_mature_5_body_3
  SAY @7390
  IF ~~ THEN GOTO is_mature_5_body_4
END

IF ~~ THEN BEGIN is_mature_5_body_4
  SAY @7391
  IF ~~ THEN REPLY @7392 GOTO is_mature_5_body_5
END

IF ~~ THEN BEGIN is_mature_5_body_5
  SAY @7393
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_mature_5_decline
  SAY @7394
  IF ~~ THEN EXIT
END

END
