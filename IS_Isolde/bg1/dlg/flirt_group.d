// Isolde's four flirt conversations, appended to IS#ISOLJ (bg1/dlg).
//
// IS#FlirtTalk counts them: even = waiting, odd = ready (F n is 2n-1),
// 8 = all four done. Her override script (bg1/baf/IS#ISOL.baf) raises it on
// its own timer (IS#FTimer, %is_flirt_delay% s) and only when no ordinary
// talk is ready (IS#Talk and IS#TalkB even), and starts the dialogue.
//
//   F1  she lets the player lead her    IS#Flirt 1+, CHAPTER above 1
//       through a graveyard at night
//   F2  rain and a shared cloak         IS#Flirt 2+, CHAPTER above 2
//   F3  what does the player see in     IS#Flirt 3+, CHAPTER above 4
//       someone who tends the dead?
//   F1-F3 also need talk 9 not yet played (IS#Talk9 below 2) and
//   IS#FlirtEnd 0.
//   F4  a promise about Athkatla        IS#Talk9 2, IS#FlirtEnd 1, CHAPTER 7
//
// F1-F3 have a "keep going" reply, which adds 1 to IS#Flirt2 (0-3, a BG2
// seed, read nowhere in BG1), and a cooling reply. Neither writes the old
// flirt counter IS#Flirt, nor IS#FlirtEnd, nor IS#Talk9; the peak stays in
// talk9.d. F4 has no counter and does not name what is between them. Words,
// looks and a held hand only. Text: bg1_group.tra @10200-@10399, 40 numbers
// per conversation. Compiled with EVALUATE_BUFFER (%is_flirt_delay% from
// lib/config.tpa), after talks_group.d and talk9.d so that the talks come
// first in the file.

APPEND ~IS#ISOLJ~

// --- F1: she lets the player lead her through a graveyard at night 

IF ~Global("IS#FlirtTalk","GLOBAL",1) GlobalGT("IS#Flirt","GLOBAL",0) GlobalGT("CHAPTER","GLOBAL",1) GlobalLT("IS#Talk9","GLOBAL",2) Global("IS#FlirtEnd","GLOBAL",0) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN flirt1
  SAY @10200 = @10201
  IF ~~ THEN REPLY @10202 DO ~IncrementGlobal("IS#FlirtTalk","GLOBAL",1) RealSetGlobalTimer("IS#FTimer","GLOBAL",%is_flirt_delay%) IncrementGlobal("IS#Flirt2","GLOBAL",1)~ GOTO flirt1_a
  IF ~~ THEN REPLY @10203 DO ~IncrementGlobal("IS#FlirtTalk","GLOBAL",1) RealSetGlobalTimer("IS#FTimer","GLOBAL",%is_flirt_delay%)~ GOTO flirt1_b
END

IF ~~ THEN BEGIN flirt1_a
  SAY @10204 = @10205
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN flirt1_b
  SAY @10206 = @10207
  IF ~~ THEN EXIT
END

// --- F2: rain and a shared cloak ---------------------------------

IF ~Global("IS#FlirtTalk","GLOBAL",3) GlobalGT("IS#Flirt","GLOBAL",1) GlobalGT("CHAPTER","GLOBAL",2) GlobalLT("IS#Talk9","GLOBAL",2) Global("IS#FlirtEnd","GLOBAL",0) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN flirt2
  SAY @10240 = @10241
  IF ~~ THEN REPLY @10242 DO ~IncrementGlobal("IS#FlirtTalk","GLOBAL",1) RealSetGlobalTimer("IS#FTimer","GLOBAL",%is_flirt_delay%) IncrementGlobal("IS#Flirt2","GLOBAL",1)~ GOTO flirt2_a
  IF ~~ THEN REPLY @10243 DO ~IncrementGlobal("IS#FlirtTalk","GLOBAL",1) RealSetGlobalTimer("IS#FTimer","GLOBAL",%is_flirt_delay%)~ GOTO flirt2_b
END

IF ~~ THEN BEGIN flirt2_a
  SAY @10244 = @10245
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN flirt2_b
  SAY @10246 = @10247
  IF ~~ THEN EXIT
END

// --- F3: what the player sees in someone who tends the dead ------

IF ~Global("IS#FlirtTalk","GLOBAL",5) GlobalGT("IS#Flirt","GLOBAL",2) GlobalGT("CHAPTER","GLOBAL",4) GlobalLT("IS#Talk9","GLOBAL",2) Global("IS#FlirtEnd","GLOBAL",0) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN flirt3
  SAY @10280 = @10281
  IF ~~ THEN REPLY @10282 DO ~IncrementGlobal("IS#FlirtTalk","GLOBAL",1) RealSetGlobalTimer("IS#FTimer","GLOBAL",%is_flirt_delay%) IncrementGlobal("IS#Flirt2","GLOBAL",1)~ GOTO flirt3_a
  IF ~~ THEN REPLY @10283 DO ~IncrementGlobal("IS#FlirtTalk","GLOBAL",1) RealSetGlobalTimer("IS#FTimer","GLOBAL",%is_flirt_delay%)~ GOTO flirt3_b
END

IF ~~ THEN BEGIN flirt3_a
  SAY @10284 = @10285
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN flirt3_b
  SAY @10286 = @10287
  IF ~~ THEN EXIT
END

// --- F4: after the peak (Chapter 7): a promise about Athkatla -------------

IF ~Global("IS#FlirtTalk","GLOBAL",7) Global("IS#Talk9","GLOBAL",2) Global("IS#FlirtEnd","GLOBAL",1) Global("CHAPTER","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN flirt4
  SAY @10320 = @10321
  IF ~~ THEN REPLY @10322 DO ~IncrementGlobal("IS#FlirtTalk","GLOBAL",1)~ GOTO flirt4_a
  IF ~~ THEN REPLY @10323 DO ~IncrementGlobal("IS#FlirtTalk","GLOBAL",1)~ GOTO flirt4_b
END

IF ~~ THEN BEGIN flirt4_a
  SAY @10324 = @10325
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN flirt4_b
  SAY @10326 = @10327
  IF ~~ THEN EXIT
END

END
