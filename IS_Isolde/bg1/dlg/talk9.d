// Talk 9: Isolde's answer to the Bhaal reveal, and the peak of the BG1 flirt
// track. Appended to IS#ISOLJ; compiled after talks.d (lib/bg1.tpa). Started
// by bg1/baf/IS#ISOL.baf in Chapter 7 (IS#Talk9 1). Text: bg1_flirt.tra.
//
// The reveal comes in Chapter 6. She may have joined late or been elsewhere,
// so she has heard of it rather than seen it. The WEIGHT puts this state
// before the ordinary talks and the quest talks: with talk 9 and another talk
// both ready, talk 9 plays. It does not need the other talks to be done.
//
// With IS#Promise 1 (talk 8) she comes back to Athkatla first. With IS#Flirt 2
// or more (talks.d) the talk goes on into the peak: IS#FlirtEnd 1 = confirmed,
// 2 = kept as friendship. Below 2 it ends as a friendship talk and the flag
// stays 0.

APPEND ~IS#ISOLJ~

IF WEIGHT #-1 ~Global("IS#Talk9","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talk9
  SAY @4250 = @4251
  IF ~~ THEN REPLY @4252 DO ~SetGlobal("IS#Talk9","GLOBAL",2)~ GOTO talk9_afraid
  IF ~~ THEN REPLY @4253 DO ~SetGlobal("IS#Talk9","GLOBAL",2)~ GOTO talk9_leave
  IF ~~ THEN REPLY @4254 DO ~SetGlobal("IS#Talk9","GLOBAL",2)~ GOTO talk9_god
END

IF ~~ THEN BEGIN talk9_afraid
  SAY @4255 = @4258
  IF ~Global("IS#Promise","GLOBAL",1)~ THEN GOTO talk9_promise
  IF ~!Global("IS#Promise","GLOBAL",1) GlobalGT("IS#Flirt","GLOBAL",1)~ THEN GOTO talk9_peak
  IF ~!Global("IS#Promise","GLOBAL",1) !GlobalGT("IS#Flirt","GLOBAL",1)~ THEN GOTO talk9_end
END

IF ~~ THEN BEGIN talk9_leave
  SAY @4256 = @4258
  IF ~Global("IS#Promise","GLOBAL",1)~ THEN GOTO talk9_promise
  IF ~!Global("IS#Promise","GLOBAL",1) GlobalGT("IS#Flirt","GLOBAL",1)~ THEN GOTO talk9_peak
  IF ~!Global("IS#Promise","GLOBAL",1) !GlobalGT("IS#Flirt","GLOBAL",1)~ THEN GOTO talk9_end
END

IF ~~ THEN BEGIN talk9_god
  SAY @4257 = @4258
  IF ~Global("IS#Promise","GLOBAL",1)~ THEN GOTO talk9_promise
  IF ~!Global("IS#Promise","GLOBAL",1) GlobalGT("IS#Flirt","GLOBAL",1)~ THEN GOTO talk9_peak
  IF ~!Global("IS#Promise","GLOBAL",1) !GlobalGT("IS#Flirt","GLOBAL",1)~ THEN GOTO talk9_end
END

IF ~~ THEN BEGIN talk9_promise
  SAY @4259
  IF ~GlobalGT("IS#Flirt","GLOBAL",1)~ THEN GOTO talk9_peak
  IF ~!GlobalGT("IS#Flirt","GLOBAL",1)~ THEN GOTO talk9_end
END

IF ~~ THEN BEGIN talk9_end
  SAY @4260
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk9_peak
  SAY @4261 = @4262
  IF ~~ THEN REPLY @4263 DO ~SetGlobal("IS#FlirtEnd","GLOBAL",1)~ GOTO talk9_yes
  IF ~~ THEN REPLY @4264 DO ~SetGlobal("IS#FlirtEnd","GLOBAL",2)~ GOTO talk9_friend
END

IF ~~ THEN BEGIN talk9_yes
  SAY @4265
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk9_friend
  SAY @4266
  IF ~~ THEN EXIT
END

END
