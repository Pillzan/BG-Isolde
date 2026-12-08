// Optional component 4 (lib/mature.tpa). Player-facing strings live in
// bg2_romance_mature.tra, which is kept out of the repository. The override
// script queues one scene (IS#MaturePending = scene number); only the opening
// state needs a trigger. Every scene is for a male protagonist.
// Generated from the scene document; keep the state names stable.
APPEND ~IS#I25J~

// 3. Your Turn to Ask
IF ~Global("IS#MaturePending","GLOBAL",3)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2RomFreeze","GLOBAL",0)
Global("IS#RivFreeze","GLOBAL",0)
GlobalGT("Chapter","GLOBAL",%is_ch_7%)
!AreaCheck("AR6200")
OR(2)
!Global("ED#E2RomActive","GLOBAL",1)
!Global("IS#RivChoice","GLOBAL",0)
Global("IS#I2Inv6","GLOBAL",1)
Gender(Player1,MALE)~ THEN BEGIN is_mature_3_open_0
  SAY @9050
  IF ~~ THEN GOTO is_mature_3_open_1
END

IF ~~ THEN BEGIN is_mature_3_open_1
  SAY @9051
  IF ~~ THEN REPLY @9052 DO ~SetGlobal("IS#Mature3","GLOBAL",2) SetGlobal("IS#MaturePending","GLOBAL",0)~ GOTO is_mature_3_body_0
  IF ~~ THEN REPLY @9053 DO ~SetGlobal("IS#Mature3","GLOBAL",3) SetGlobal("IS#MaturePending","GLOBAL",0)~ GOTO is_mature_3_decline
END

IF ~~ THEN BEGIN is_mature_3_body_0
  SAY @9054
  IF ~~ THEN GOTO is_mature_3_body_1
END

IF ~~ THEN BEGIN is_mature_3_body_1
  SAY @9055
  IF ~~ THEN GOTO is_mature_3_body_2
END

IF ~~ THEN BEGIN is_mature_3_body_2
  SAY @9056
  IF ~~ THEN GOTO is_mature_3_body_3
END

IF ~~ THEN BEGIN is_mature_3_body_3
  SAY @9057
  IF ~~ THEN GOTO is_mature_3_body_4
END

IF ~~ THEN BEGIN is_mature_3_body_4
  SAY @9058
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_mature_3_decline
  SAY @9059
  IF ~~ THEN EXIT
END

// 5. A Small Indulgence
IF ~Global("IS#MaturePending","GLOBAL",5)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2RomFreeze","GLOBAL",0)
Global("IS#RivFreeze","GLOBAL",0)
GlobalGT("Chapter","GLOBAL",%is_ch_7%)
!AreaCheck("AR6200")
OR(2)
!Global("ED#E2RomActive","GLOBAL",1)
!Global("IS#RivChoice","GLOBAL",0)
Global("IS#I2Inv5","GLOBAL",1)
Gender(Player1,MALE)~ THEN BEGIN is_mature_5_open_0
  SAY @9080
  IF ~~ THEN GOTO is_mature_5_open_1
END

IF ~~ THEN BEGIN is_mature_5_open_1
  SAY @9081
  IF ~~ THEN REPLY @9082 GOTO is_mature_5_open_2
END

IF ~~ THEN BEGIN is_mature_5_open_2
  SAY @9083
  IF ~~ THEN REPLY @9084 DO ~SetGlobal("IS#Mature5","GLOBAL",2) SetGlobal("IS#MaturePending","GLOBAL",0)~ GOTO is_mature_5_body_0
  IF ~~ THEN REPLY @9085 DO ~SetGlobal("IS#Mature5","GLOBAL",3) SetGlobal("IS#MaturePending","GLOBAL",0)~ GOTO is_mature_5_decline
  IF ~~ THEN REPLY @9000 DO ~SetGlobal("IS#MaturePending","GLOBAL",0)~ EXIT
END

IF ~~ THEN BEGIN is_mature_5_body_0
  SAY @9086
  IF ~~ THEN GOTO is_mature_5_body_1
END

IF ~~ THEN BEGIN is_mature_5_body_1
  SAY @9087
  IF ~~ THEN REPLY @9088 GOTO is_mature_5_body_2
END

IF ~~ THEN BEGIN is_mature_5_body_2
  SAY @9089
  IF ~~ THEN GOTO is_mature_5_body_3
END

IF ~~ THEN BEGIN is_mature_5_body_3
  SAY @9090
  IF ~~ THEN GOTO is_mature_5_body_4
END

IF ~~ THEN BEGIN is_mature_5_body_4
  SAY @9091
  IF ~~ THEN REPLY @9092 GOTO is_mature_5_body_5
END

IF ~~ THEN BEGIN is_mature_5_body_5
  SAY @9093
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_mature_5_decline
  SAY @9094
  IF ~~ THEN EXIT
END

END
