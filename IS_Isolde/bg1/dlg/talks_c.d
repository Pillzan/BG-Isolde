// Isolde's nine talks C with the player, appended to IS#ISOLJ.
//
// IS#TalkC counts them: even = waiting for the timer, odd = talk ready (talk
// n is 2n-1), 18 = all nine done. Her override script (bg1/baf/IS#ISOL.baf)
// raises it on the same timer as the old talks (bg1/dlg/talks.d) and the B
// talks (bg1/dlg/talks_group.d), only when no old talk and no B talk is ready
// and every old and B talk the current chapter allows has played, and starts
// the dialogue; every opening reply below makes the counter even again and
// restarts IS#TalkTimer. The talks have no flirt reply and write none of
// IS#Talk, IS#TalkB, IS#Flirt or IS#FlirtEnd. C1-C2 can come in any chapter,
// C3-C4 need CHAPTER 3+, C5-C6 CHAPTER 5+, C7-C8 CHAPTER 6+, C9 CHAPTER 7 and only after her Chapter 7 talk 9 (IS#Talk9 2), all gated by the raise blocks.
// Text: bg1_talks_c.tra @10800-@10979, 20 numbers per talk. Compiled with
// EVALUATE_BUFFER (%is_talk_delay% from lib/config.tpa).
//
// Each state carries the gates of the script blocks (CHAPTER below 8,
// SOD_fromimport 0) like talks.d does, since a player who clicks her uses this
// file directly.

APPEND ~IS#ISOLJ~

// --- Talk C1: how people laugh at funerals ---

IF ~Global("IS#TalkC","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkc1
  SAY @10800
  IF ~~ THEN REPLY @10801 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc1_a
  IF ~~ THEN REPLY @10802 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc1_b
  IF ~~ THEN REPLY @10803 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc1_c
END

IF ~~ THEN BEGIN talkc1_a
  SAY @10804 = @10807
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc1_b
  SAY @10805 = @10807
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc1_c
  SAY @10806 = @10807
  IF ~~ THEN EXIT
END

// --- Talk C2: funeral bread ---

IF ~Global("IS#TalkC","GLOBAL",3) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkc2
  SAY @10820
  IF ~~ THEN REPLY @10821 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc2_a
  IF ~~ THEN REPLY @10822 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc2_b
  IF ~~ THEN REPLY @10823 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc2_c
END

IF ~~ THEN BEGIN talkc2_a
  SAY @10824 = @10827
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc2_b
  SAY @10825 = @10827
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc2_c
  SAY @10826 = @10827
  IF ~~ THEN EXIT
END

// --- Talk C3: the dead who do not stay dead ---

IF ~Global("IS#TalkC","GLOBAL",5) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkc3
  SAY @10840
  IF ~~ THEN REPLY @10841 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc3_a
  IF ~~ THEN REPLY @10842 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc3_b
  IF ~~ THEN REPLY @10843 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc3_c
END

IF ~~ THEN BEGIN talkc3_a
  SAY @10844 = @10847
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc3_b
  SAY @10845 = @10847
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc3_c
  SAY @10846 = @10847
  IF ~~ THEN EXIT
END

// --- Talk C4: ghosts who do not know ---

IF ~Global("IS#TalkC","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkc4
  SAY @10860
  IF ~~ THEN REPLY @10861 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc4_a
  IF ~~ THEN REPLY @10862 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc4_b
  IF ~~ THEN REPLY @10863 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc4_c
END

IF ~~ THEN BEGIN talkc4_a
  SAY @10864 = @10867
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc4_b
  SAY @10865 = @10867
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc4_c
  SAY @10866 = @10867
  IF ~~ THEN EXIT
END

// --- Talk C5: a city that forgets its dead ---

IF ~Global("IS#TalkC","GLOBAL",9) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkc5
  SAY @10880
  IF ~~ THEN REPLY @10881 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc5_a
  IF ~~ THEN REPLY @10882 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc5_b
  IF ~~ THEN REPLY @10883 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc5_c
END

IF ~~ THEN BEGIN talkc5_a
  SAY @10884 = @10887
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc5_b
  SAY @10885 = @10887
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc5_c
  SAY @10886 = @10887
  IF ~~ THEN EXIT
END

// --- Talk C6: the first laugh ---

IF ~Global("IS#TalkC","GLOBAL",11) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkc6
  SAY @10900
  IF ~~ THEN REPLY @10901 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc6_a
  IF ~~ THEN REPLY @10902 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc6_b
  IF ~~ THEN REPLY @10903 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc6_c
END

IF ~~ THEN BEGIN talkc6_a
  SAY @10904 = @10907
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc6_b
  SAY @10905 = @10907
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc6_c
  SAY @10906 = @10907
  IF ~~ THEN EXIT
END

// --- Talk C7: looking back on the road ---

IF ~Global("IS#TalkC","GLOBAL",13) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkc7
  SAY @10920
  IF ~~ THEN REPLY @10921 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc7_a
  IF ~~ THEN REPLY @10922 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc7_b
  IF ~~ THEN REPLY @10923 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc7_c
END

IF ~~ THEN BEGIN talkc7_a
  SAY @10924
  IF ~Global("IS#BT","GLOBAL",10)~ THEN GOTO talkc7_bt
  IF ~!Global("IS#BT","GLOBAL",10)~ THEN GOTO talkc7_end
END

IF ~~ THEN BEGIN talkc7_b
  SAY @10925
  IF ~Global("IS#BT","GLOBAL",10)~ THEN GOTO talkc7_bt
  IF ~!Global("IS#BT","GLOBAL",10)~ THEN GOTO talkc7_end
END

IF ~~ THEN BEGIN talkc7_c
  SAY @10926
  IF ~Global("IS#BT","GLOBAL",10)~ THEN GOTO talkc7_bt
  IF ~!Global("IS#BT","GLOBAL",10)~ THEN GOTO talkc7_end
END

IF ~~ THEN BEGIN talkc7_bt
  SAY @10928 = @10927
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc7_end
  SAY @10927
  IF ~~ THEN EXIT
END

// --- Talk C8: what the road has taken and given ---

IF ~Global("IS#TalkC","GLOBAL",15) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkc8
  SAY @10940
  IF ~~ THEN REPLY @10941 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc8_a
  IF ~~ THEN REPLY @10942 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc8_b
  IF ~~ THEN REPLY @10943 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc8_c
END

IF ~~ THEN BEGIN talkc8_a
  SAY @10944 = @10947
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc8_b
  SAY @10945 = @10947
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc8_c
  SAY @10946 = @10947
  IF ~~ THEN EXIT
END

// --- Talk C9: the Bhaal blood, lived with ---

IF ~Global("IS#TalkC","GLOBAL",17) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0) Global("CHAPTER","GLOBAL",7) Global("IS#Talk9","GLOBAL",2)~ THEN BEGIN talkc9
  SAY @10960
  IF ~~ THEN REPLY @10961 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc9_a
  IF ~~ THEN REPLY @10962 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc9_b
  IF ~~ THEN REPLY @10963 DO ~IncrementGlobal("IS#TalkC","GLOBAL",1) RealSetGlobalTimer("IS#TalkTimer","GLOBAL",%is_talk_delay%)~ GOTO talkc9_c
END

IF ~~ THEN BEGIN talkc9_a
  SAY @10964 = @10967
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc9_b
  SAY @10965 = @10967
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc9_c
  SAY @10966 = @10967
  IF ~~ THEN EXIT
END

END
