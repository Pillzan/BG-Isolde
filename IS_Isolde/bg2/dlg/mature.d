// Optional component 4 (lib/mature.tpa). Player-facing strings live in
// bg2_romance_mature.tra, which is kept out of the repository. The override
// script queues one scene (IS#MaturePending = scene number); only the opening
// state needs a trigger. Every scene is for a male protagonist.
// Generated from the scene document; keep the state names stable.
APPEND ~IS#I2J~

// 1. Stay a Little Longer
IF ~Global("IS#MaturePending","GLOBAL",1)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2RomFreeze","GLOBAL",0)
Global("IS#RivFreeze","GLOBAL",0)
GlobalGT("Chapter","GLOBAL",%is_mature_soa_min%)
GlobalLT("Chapter","GLOBAL",%is_ch_8%)
Global("IS#I2Inv3","GLOBAL",1)
GlobalGT("IS#I2Rom","GLOBAL",31)
Gender(Player1,MALE)~ THEN BEGIN is_mature_1_open_0
  SAY @9010
  IF ~~ THEN GOTO is_mature_1_open_1
END

IF ~~ THEN BEGIN is_mature_1_open_1
  SAY @9011
  IF ~~ THEN REPLY @9012 DO ~SetGlobal("IS#Mature1","GLOBAL",2) SetGlobal("IS#MaturePending","GLOBAL",0)~ GOTO is_mature_1_body_0
  IF ~~ THEN REPLY @9013 DO ~SetGlobal("IS#Mature1","GLOBAL",3) SetGlobal("IS#MaturePending","GLOBAL",0)~ GOTO is_mature_1_decline
  IF ~~ THEN REPLY @9000 DO ~SetGlobal("IS#MaturePending","GLOBAL",0)~ EXIT
END

IF ~~ THEN BEGIN is_mature_1_body_0
  SAY @9014
  IF ~~ THEN GOTO is_mature_1_body_1
END

IF ~~ THEN BEGIN is_mature_1_body_1
  SAY @9015
  IF ~~ THEN REPLY @9016 GOTO is_mature_1_body_2
END

IF ~~ THEN BEGIN is_mature_1_body_2
  SAY @9017
  IF ~~ THEN GOTO is_mature_1_body_3
END

IF ~~ THEN BEGIN is_mature_1_body_3
  SAY @9018
  IF ~~ THEN GOTO is_mature_1_body_4
END

IF ~~ THEN BEGIN is_mature_1_body_4
  SAY @9019
  IF ~~ THEN REPLY @9020 GOTO is_mature_1_body_5
END

IF ~~ THEN BEGIN is_mature_1_body_5
  SAY @9021
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_mature_1_decline
  SAY @9022
  IF ~~ THEN EXIT
END

// 2. A Second Dance
IF ~Global("IS#MaturePending","GLOBAL",2)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2RomFreeze","GLOBAL",0)
Global("IS#RivFreeze","GLOBAL",0)
GlobalGT("Chapter","GLOBAL",%is_mature_soa_min%)
GlobalLT("Chapter","GLOBAL",%is_ch_8%)
Global("IS#I2Inv3","GLOBAL",1)
GlobalGT("IS#I2Rom","GLOBAL",55)
%is_mature_inn%
Gender(Player1,MALE)~ THEN BEGIN is_mature_2_open_0
  SAY @9030
  IF ~~ THEN GOTO is_mature_2_open_1
END

IF ~~ THEN BEGIN is_mature_2_open_1
  SAY @9031
  IF ~~ THEN REPLY @9032 DO ~SetGlobal("IS#Mature2","GLOBAL",2) SetGlobal("IS#MaturePending","GLOBAL",0)~ GOTO is_mature_2_body_0
  IF ~~ THEN REPLY @9033 DO ~SetGlobal("IS#Mature2","GLOBAL",3) SetGlobal("IS#MaturePending","GLOBAL",0)~ GOTO is_mature_2_decline
  IF ~~ THEN REPLY @9000 DO ~SetGlobal("IS#MaturePending","GLOBAL",0)~ EXIT
END

IF ~~ THEN BEGIN is_mature_2_body_0
  SAY @9034
  IF ~~ THEN GOTO is_mature_2_body_1
END

IF ~~ THEN BEGIN is_mature_2_body_1
  SAY @9035
  IF ~~ THEN GOTO is_mature_2_body_2
END

IF ~~ THEN BEGIN is_mature_2_body_2
  SAY @9036
  IF ~~ THEN GOTO is_mature_2_body_3
END

IF ~~ THEN BEGIN is_mature_2_body_3
  SAY @9037
  IF ~~ THEN REPLY @9038 GOTO is_mature_2_body_4
END

IF ~~ THEN BEGIN is_mature_2_body_4
  SAY @9039
  IF ~~ THEN GOTO is_mature_2_body_5
END

IF ~~ THEN BEGIN is_mature_2_body_5
  SAY @9040
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_mature_2_decline
  SAY @9041
  IF ~~ THEN EXIT
END

// 4. Leave It Unwritten
IF ~Global("IS#MaturePending","GLOBAL",4)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2RomFreeze","GLOBAL",0)
Global("IS#RivFreeze","GLOBAL",0)
GlobalGT("Chapter","GLOBAL",%is_mature_soa_min%)
GlobalLT("Chapter","GLOBAL",%is_ch_8%)
Global("IS#I2Inv3","GLOBAL",1)
GlobalGT("IS#I2Rom","GLOBAL",57)
Gender(Player1,MALE)~ THEN BEGIN is_mature_4_open_0
  SAY @9060
  IF ~~ THEN REPLY @9061 DO ~SetGlobal("IS#Mature4","GLOBAL",2) SetGlobal("IS#MaturePending","GLOBAL",0)~ GOTO is_mature_4_body_0
  IF ~~ THEN REPLY @9062 DO ~SetGlobal("IS#Mature4","GLOBAL",3) SetGlobal("IS#MaturePending","GLOBAL",0)~ GOTO is_mature_4_decline
  IF ~~ THEN REPLY @9000 DO ~SetGlobal("IS#MaturePending","GLOBAL",0)~ EXIT
END

IF ~~ THEN BEGIN is_mature_4_body_0
  SAY @9063
  IF ~~ THEN REPLY @9064 GOTO is_mature_4_body_1
END

IF ~~ THEN BEGIN is_mature_4_body_1
  SAY @9065
  IF ~~ THEN GOTO is_mature_4_body_2
END

IF ~~ THEN BEGIN is_mature_4_body_2
  SAY @9066
  IF ~~ THEN GOTO is_mature_4_body_3
END

IF ~~ THEN BEGIN is_mature_4_body_3
  SAY @9067
  IF ~~ THEN GOTO is_mature_4_body_4
END

IF ~~ THEN BEGIN is_mature_4_body_4
  SAY @9068
  IF ~~ THEN REPLY @9069 GOTO is_mature_4_body_5
END

IF ~~ THEN BEGIN is_mature_4_body_5
  SAY @9070
  IF ~~ THEN GOTO is_mature_4_body_6
END

IF ~~ THEN BEGIN is_mature_4_body_6
  SAY @9071
  IF ~~ THEN GOTO is_mature_4_body_7
END

IF ~~ THEN BEGIN is_mature_4_body_7
  SAY @9072
  IF ~~ THEN REPLY @9073 GOTO is_mature_4_body_8
END

IF ~~ THEN BEGIN is_mature_4_body_8
  SAY @9074
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_mature_4_decline
  SAY @9075
  IF ~~ THEN EXIT
END

// 6. A Private Arrangement
IF ~Global("IS#MaturePending","GLOBAL",6)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2RomFreeze","GLOBAL",0)
Global("IS#RivFreeze","GLOBAL",0)
GlobalGT("Chapter","GLOBAL",%is_mature_soa_min%)
GlobalLT("Chapter","GLOBAL",%is_ch_8%)
Global("IS#I2Inv3","GLOBAL",1)
GlobalGT("IS#I2Rom","GLOBAL",45)
Global("IS#I2Inv4","GLOBAL",1)
%is_mature_inn%
Gender(Player1,MALE)~ THEN BEGIN is_mature_6_open_0
  SAY @9100
  IF ~~ THEN GOTO is_mature_6_open_1
END

IF ~~ THEN BEGIN is_mature_6_open_1
  SAY @9101
  IF ~~ THEN REPLY @9102 DO ~SetGlobal("IS#Mature6","GLOBAL",2) SetGlobal("IS#MaturePending","GLOBAL",0)~ GOTO is_mature_6_body_0
  IF ~~ THEN REPLY @9103 DO ~SetGlobal("IS#Mature6","GLOBAL",3) SetGlobal("IS#MaturePending","GLOBAL",0)~ GOTO is_mature_6_decline
  IF ~~ THEN REPLY @9000 DO ~SetGlobal("IS#MaturePending","GLOBAL",0)~ EXIT
END

IF ~~ THEN BEGIN is_mature_6_body_0
  SAY @9104
  IF ~~ THEN GOTO is_mature_6_body_1
END

IF ~~ THEN BEGIN is_mature_6_body_1
  SAY @9105
  IF ~~ THEN GOTO is_mature_6_body_2
END

IF ~~ THEN BEGIN is_mature_6_body_2
  SAY @9106
  IF ~~ THEN GOTO is_mature_6_body_3
END

IF ~~ THEN BEGIN is_mature_6_body_3
  SAY @9107
  IF ~~ THEN GOTO is_mature_6_body_4
END

IF ~~ THEN BEGIN is_mature_6_body_4
  SAY @9108
  IF ~~ THEN REPLY @9109 GOTO is_mature_6_body_5
END

IF ~~ THEN BEGIN is_mature_6_body_5
  SAY @9110
  IF ~~ THEN GOTO is_mature_6_body_6
END

IF ~~ THEN BEGIN is_mature_6_body_6
  SAY @9111
  IF ~~ THEN GOTO is_mature_6_body_7
END

IF ~~ THEN BEGIN is_mature_6_body_7
  SAY @9112
  IF ~~ THEN REPLY @9113 GOTO is_mature_6_body_8
END

IF ~~ THEN BEGIN is_mature_6_body_8
  SAY @9114
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_mature_6_decline
  SAY @9115
  IF ~~ THEN EXIT
END

END
