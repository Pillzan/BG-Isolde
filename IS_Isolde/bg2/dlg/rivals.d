// Isolde and Elara as rivals in Shadows of Amn: six banters, only while both
// of them romance the player (IS#I2RomActive 1 and ED#E2RomActive 1). Text:
// rivals.tra (@7000-@7059). Compiled with EVALUATE_BUFFER from lib/bg2.tpa,
// inside the check for ED#E2B.DLG, after elara.d.
//
// Sharp but affectionate: nobody threatens anybody, nobody leaves, and no
// romance global changes. Isolde opens 1, 3 and 5 in her banter file IS#I2B;
// Elara opens 2, 4 and 6, appended to her banter file ED#E2B. Her script name
// is %is_elara_dv% (ED#E2 on BG2:EE, ED#ELARA on EET).
//
//   IS#I2BRival       banters played, 0-6
//   IS#I2BRivalTimer  real-time delay between them (%is_banter_delay% s),
//                     restarted by every opening line; a timer that was never
//                     set counts as expired, so the first one may play at once
//
// A banter track of its own: it never touches the friendship banters
// (IS#I2BElara), the joined-talk counters or the jokes.

// --- 1 (Isolde opens): how Elara looks at <CHARNAME> ---
CHAIN IF ~Global("IS#I2BRival","GLOBAL",0)
Global("ED#E2RomActive","GLOBAL",1)
Global("IS#I2RomActive","GLOBAL",1)
IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
RealGlobalTimerExpired("IS#I2BRivalTimer","GLOBAL")~ THEN ~IS#I2B~ is_i2_rival1
  @7000 DO ~%is_i2_rival_next%~
  == ~ED#E2B~ @7001
  == ~IS#I2B~ @7002
  == ~ED#E2B~ @7003
  == ~IS#I2B~ @7004
  == ~ED#E2B~ @7005
  == ~IS#I2B~ @7006
  == ~ED#E2B~ @7007
  == ~IS#I2B~ @7008
  == ~ED#E2B~ @7009
EXIT

// --- 2 (Elara opens): the watch ---
CHAIN IF ~Global("IS#I2BRival","GLOBAL",1)
Global("ED#E2RomActive","GLOBAL",1)
Global("IS#I2RomActive","GLOBAL",1)
IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
RealGlobalTimerExpired("IS#I2BRivalTimer","GLOBAL")~ THEN ~ED#E2B~ is_i2_rival2
  @7010 DO ~%is_i2_rival_next%~
  == ~IS#I2B~ @7011
  == ~ED#E2B~ @7012
  == ~IS#I2B~ @7013
  == ~ED#E2B~ @7014
  == ~IS#I2B~ @7015
  == ~ED#E2B~ @7016
  == ~IS#I2B~ @7017
  == ~ED#E2B~ @7018
  == ~IS#I2B~ @7019
EXIT

// --- 3 (Isolde opens): the healing potion ---
CHAIN IF ~Global("IS#I2BRival","GLOBAL",2)
Global("ED#E2RomActive","GLOBAL",1)
Global("IS#I2RomActive","GLOBAL",1)
IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
RealGlobalTimerExpired("IS#I2BRivalTimer","GLOBAL")~ THEN ~IS#I2B~ is_i2_rival3
  @7020 DO ~%is_i2_rival_next%~
  == ~ED#E2B~ @7021
  == ~IS#I2B~ @7022
  == ~ED#E2B~ @7023
  == ~IS#I2B~ @7024
  == ~ED#E2B~ @7025
  == ~IS#I2B~ @7026
  == ~ED#E2B~ @7027
  == ~IS#I2B~ @7028
  == ~ED#E2B~ @7029
EXIT

// --- 4 (Elara opens): oaths and patience ---
CHAIN IF ~Global("IS#I2BRival","GLOBAL",3)
Global("ED#E2RomActive","GLOBAL",1)
Global("IS#I2RomActive","GLOBAL",1)
IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
RealGlobalTimerExpired("IS#I2BRivalTimer","GLOBAL")~ THEN ~ED#E2B~ is_i2_rival4
  @7030 DO ~%is_i2_rival_next%~
  == ~IS#I2B~ @7031
  == ~ED#E2B~ @7032
  == ~IS#I2B~ @7033
  == ~ED#E2B~ @7034
  == ~IS#I2B~ @7035
  == ~ED#E2B~ @7036
  == ~IS#I2B~ @7037
  == ~ED#E2B~ @7038
  == ~IS#I2B~ @7039
EXIT

// --- 5 (Isolde opens): a cut on Elara's hand ---
CHAIN IF ~Global("IS#I2BRival","GLOBAL",4)
Global("ED#E2RomActive","GLOBAL",1)
Global("IS#I2RomActive","GLOBAL",1)
IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
RealGlobalTimerExpired("IS#I2BRivalTimer","GLOBAL")~ THEN ~IS#I2B~ is_i2_rival5
  @7040 DO ~%is_i2_rival_next%~
  == ~ED#E2B~ @7041
  == ~IS#I2B~ @7042
  == ~ED#E2B~ @7043
  == ~IS#I2B~ @7044
  == ~ED#E2B~ @7045
  == ~IS#I2B~ @7046
  == ~ED#E2B~ @7047
  == ~IS#I2B~ @7048
  == ~ED#E2B~ @7049
EXIT

// --- 6 (Elara opens): grudging respect ---
CHAIN IF ~Global("IS#I2BRival","GLOBAL",5)
Global("ED#E2RomActive","GLOBAL",1)
Global("IS#I2RomActive","GLOBAL",1)
IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
RealGlobalTimerExpired("IS#I2BRivalTimer","GLOBAL")~ THEN ~ED#E2B~ is_i2_rival6
  @7050 DO ~%is_i2_rival_next%~
  == ~IS#I2B~ @7051
  == ~ED#E2B~ @7052
  == ~IS#I2B~ @7053
  == ~ED#E2B~ @7054
  == ~IS#I2B~ @7055
  == ~ED#E2B~ @7056
  == ~IS#I2B~ @7057
  == ~ED#E2B~ @7058
  == ~IS#I2B~ @7059
EXIT
