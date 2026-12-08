// Isolde's eight newer talks with the player, appended to IS#ISOLJ.
//
// IS#TalkB counts them: even = waiting for the timer, odd = talk ready (talk
// n is 2n-1), 16 = all eight done. Her override script (bg1/baf/IS#ISOL.baf)
// raises it, on the same timer as the old talks (bg1/dlg/talks.d) but never
// before them, and starts the dialogue; every opening reply below makes the
// counter even again and restarts IS#TalkTimer. The talks have no flirt reply
// and write none of IS#Talk, IS#Flirt or IS#FlirtEnd. Talk 2 is about Elara and
// talk 4 about Evelyn: the script raises them only once ED#ElaraTalkTimerStarted
// or EM#TalkTimerStarted says that person has been in the party, and skips them
// otherwise (so they are skipped for good when the other mod is not installed).
// Text: bg1_group.tra @10000-@10199, 20 numbers per talk. Compiled with
// EVALUATE_BUFFER (%is_talk_delay% from lib/config.tpa).
//
// Each state carries the gates of the script blocks (CHAPTER below 8,
// SOD_fromimport 0) like talks.d does, since a player who clicks her uses this
// file directly.

APPEND ~IS#ISOLJ~

// --- Talk B1: how she chooses a road ---

IF ~Global("IS#TalkB","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkb1
  SAY @10000
  IF ~~ THEN REPLY @10001 DO ~IncrementGlobal("IS#TalkB","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkb1_a
  IF ~~ THEN REPLY @10002 DO ~IncrementGlobal("IS#TalkB","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkb1_b
  IF ~~ THEN REPLY @10003 DO ~IncrementGlobal("IS#TalkB","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkb1_c
END

IF ~~ THEN BEGIN talkb1_a
  SAY @10004 = @10007
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb1_b
  SAY @10005 = @10007
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb1_c
  SAY @10006 = @10007
  IF ~~ THEN EXIT
END

// --- Talk B2: Elara ---

IF ~Global("IS#TalkB","GLOBAL",3) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkb2
  SAY @10020
  IF ~~ THEN REPLY @10021 DO ~IncrementGlobal("IS#TalkB","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkb2_a
  IF ~~ THEN REPLY @10022 DO ~IncrementGlobal("IS#TalkB","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkb2_b
  IF ~~ THEN REPLY @10023 DO ~IncrementGlobal("IS#TalkB","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkb2_c
END

IF ~~ THEN BEGIN talkb2_a
  SAY @10024 = @10027
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb2_b
  SAY @10025 = @10027
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb2_c
  SAY @10026 = @10027
  IF ~~ THEN EXIT
END

// --- Talk B3: funeral customs of the Sword Coast ---

IF ~Global("IS#TalkB","GLOBAL",5) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkb3
  SAY @10040
  IF ~~ THEN REPLY @10041 DO ~IncrementGlobal("IS#TalkB","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkb3_a
  IF ~~ THEN REPLY @10042 DO ~IncrementGlobal("IS#TalkB","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkb3_b
  IF ~~ THEN REPLY @10043 DO ~IncrementGlobal("IS#TalkB","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkb3_c
END

IF ~~ THEN BEGIN talkb3_a
  SAY @10044 = @10047
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb3_b
  SAY @10045 = @10047
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb3_c
  SAY @10046 = @10047
  IF ~~ THEN EXIT
END

// --- Talk B4: Evelyn ---

IF ~Global("IS#TalkB","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkb4
  SAY @10060
  IF ~~ THEN REPLY @10061 DO ~IncrementGlobal("IS#TalkB","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkb4_a
  IF ~~ THEN REPLY @10062 DO ~IncrementGlobal("IS#TalkB","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkb4_b
  IF ~~ THEN REPLY @10063 DO ~IncrementGlobal("IS#TalkB","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkb4_c
END

IF ~~ THEN BEGIN talkb4_a
  SAY @10064 = @10067
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb4_b
  SAY @10065 = @10067
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb4_c
  SAY @10066 = @10067
  IF ~~ THEN EXIT
END

// --- Talk B5: a prayer for strangers ---

IF ~Global("IS#TalkB","GLOBAL",9) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkb5
  SAY @10080
  IF ~~ THEN REPLY @10081 DO ~IncrementGlobal("IS#TalkB","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkb5_a
  IF ~~ THEN REPLY @10082 DO ~IncrementGlobal("IS#TalkB","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkb5_b
  IF ~~ THEN REPLY @10083 DO ~IncrementGlobal("IS#TalkB","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkb5_c
END

IF ~~ THEN BEGIN talkb5_a
  SAY @10084 = @10087
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb5_b
  SAY @10085 = @10087
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb5_c
  SAY @10086 = @10087
  IF ~~ THEN EXIT
END

// --- Talk B6: the night she almost left the priesthood ---

IF ~Global("IS#TalkB","GLOBAL",11) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkb6
  SAY @10100
  IF ~~ THEN REPLY @10101 DO ~IncrementGlobal("IS#TalkB","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkb6_a
  IF ~~ THEN REPLY @10102 DO ~IncrementGlobal("IS#TalkB","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkb6_b
  IF ~~ THEN REPLY @10103 DO ~IncrementGlobal("IS#TalkB","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkb6_c
END

IF ~~ THEN BEGIN talkb6_a
  SAY @10104 = @10107
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb6_b
  SAY @10105 = @10107
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb6_c
  SAY @10106 = @10107
  IF ~~ THEN EXIT
END

// --- Talk B7: the closest thing to family ---

IF ~Global("IS#TalkB","GLOBAL",13) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkb7
  SAY @10120
  IF ~~ THEN REPLY @10121 DO ~IncrementGlobal("IS#TalkB","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkb7_a
  IF ~~ THEN REPLY @10122 DO ~IncrementGlobal("IS#TalkB","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkb7_b
  IF ~~ THEN REPLY @10123 DO ~IncrementGlobal("IS#TalkB","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkb7_c
END

IF ~~ THEN BEGIN talkb7_a
  SAY @10124 = @10127
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb7_b
  SAY @10125 = @10127
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb7_c
  SAY @10126 = @10127
  IF ~~ THEN EXIT
END

// --- Talk B8: the grave she would choose ---

IF ~Global("IS#TalkB","GLOBAL",15) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkb8
  SAY @10140
  IF ~~ THEN REPLY @10141 DO ~IncrementGlobal("IS#TalkB","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkb8_a
  IF ~~ THEN REPLY @10142 DO ~IncrementGlobal("IS#TalkB","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkb8_b
  IF ~~ THEN REPLY @10143 DO ~IncrementGlobal("IS#TalkB","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkb8_c
END

IF ~~ THEN BEGIN talkb8_a
  SAY @10144 = @10147
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb8_b
  SAY @10145 = @10147
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb8_c
  SAY @10146 = @10147
  IF ~~ THEN EXIT
END

END
