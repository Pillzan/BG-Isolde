// Isolde's four small place dialogues, appended to IS#ISOLJ (text:
// bg1_places.tra @11000-@11079, 20 numbers per place). Started by the raise and
// start blocks at the end of bg1/baf/IS#ISOL.baf: a raise block sets IS#WD<Name> to
// 1 on the first visit of the place, a start block runs StartDialogueNoSet(Player1)
// while the party is in that place and it is safe to talk. Every opening reply
// sets IS#WD<Name> to 2 (so it never plays twice, even if the player closes the
// window) and restarts IS#WTimer (%is_w_gap2% seconds).
//
//   IS#WDCandle  the Candlekeep catacombs (AR2619), Chapter 6-7
//   IS#WDUnder   the maze and the Undercity (AR0123, AR0125), Chapter 7
//   IS#WDUlgoth  Ulgoth's Beard (AR1000)
//   IS#WDBaldur  Balduran's Isle (AR2000)
//   0 not yet, 1 ready, 2 done (BG prefix instead of AR on EET)
//
// Each state carries the BG1 gates (CHAPTER below 8, SOD_fromimport 0): a player
// who clicks her uses this file directly. These dialogues never touch IS#Talk,
// IS#TalkB, IS#TalkC, IS#Flirt or IS#FlirtEnd. Compiled with EVALUATE_BUFFER.

APPEND ~IS#ISOLJ~

// --- Candlekeep catacombs ---

IF ~Global("IS#WDCandle","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN I_cat
  SAY @11000
  IF ~~ THEN REPLY @11001 DO ~SetGlobal("IS#WDCandle","GLOBAL",2) RealSetGlobalTimer("IS#WTimer","GLOBAL",%is_w_gap2%)~ GOTO I_cat_a
  IF ~~ THEN REPLY @11002 DO ~SetGlobal("IS#WDCandle","GLOBAL",2) RealSetGlobalTimer("IS#WTimer","GLOBAL",%is_w_gap2%)~ GOTO I_cat_b
  IF ~~ THEN REPLY @11003 DO ~SetGlobal("IS#WDCandle","GLOBAL",2) RealSetGlobalTimer("IS#WTimer","GLOBAL",%is_w_gap2%)~ GOTO I_cat_c
END

IF ~~ THEN BEGIN I_cat_a
  SAY @11004 = @11007
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN I_cat_b
  SAY @11005 = @11007
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN I_cat_c
  SAY @11006 = @11007
  IF ~~ THEN EXIT
END

// --- The maze and the Undercity ---

IF ~Global("IS#WDUnder","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN I_und
  SAY @11020
  IF ~~ THEN REPLY @11021 DO ~SetGlobal("IS#WDUnder","GLOBAL",2) RealSetGlobalTimer("IS#WTimer","GLOBAL",%is_w_gap2%)~ GOTO I_und_a
  IF ~~ THEN REPLY @11022 DO ~SetGlobal("IS#WDUnder","GLOBAL",2) RealSetGlobalTimer("IS#WTimer","GLOBAL",%is_w_gap2%)~ GOTO I_und_b
  IF ~~ THEN REPLY @11023 DO ~SetGlobal("IS#WDUnder","GLOBAL",2) RealSetGlobalTimer("IS#WTimer","GLOBAL",%is_w_gap2%)~ GOTO I_und_c
END

IF ~~ THEN BEGIN I_und_a
  SAY @11024 = @11027
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN I_und_b
  SAY @11025 = @11027
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN I_und_c
  SAY @11026 = @11027
  IF ~~ THEN EXIT
END

// --- Ulgoth's Beard ---

IF ~Global("IS#WDUlgoth","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN I_ulg
  SAY @11040
  IF ~~ THEN REPLY @11041 DO ~SetGlobal("IS#WDUlgoth","GLOBAL",2) RealSetGlobalTimer("IS#WTimer","GLOBAL",%is_w_gap2%)~ GOTO I_ulg_a
  IF ~~ THEN REPLY @11042 DO ~SetGlobal("IS#WDUlgoth","GLOBAL",2) RealSetGlobalTimer("IS#WTimer","GLOBAL",%is_w_gap2%)~ GOTO I_ulg_b
  IF ~~ THEN REPLY @11043 DO ~SetGlobal("IS#WDUlgoth","GLOBAL",2) RealSetGlobalTimer("IS#WTimer","GLOBAL",%is_w_gap2%)~ GOTO I_ulg_c
END

IF ~~ THEN BEGIN I_ulg_a
  SAY @11044 = @11047
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN I_ulg_b
  SAY @11045 = @11047
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN I_ulg_c
  SAY @11046 = @11047
  IF ~~ THEN EXIT
END

// --- Balduran's Isle ---

IF ~Global("IS#WDBaldur","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN I_bal
  SAY @11060
  IF ~~ THEN REPLY @11061 DO ~SetGlobal("IS#WDBaldur","GLOBAL",2) RealSetGlobalTimer("IS#WTimer","GLOBAL",%is_w_gap2%)~ GOTO I_bal_a
  IF ~~ THEN REPLY @11062 DO ~SetGlobal("IS#WDBaldur","GLOBAL",2) RealSetGlobalTimer("IS#WTimer","GLOBAL",%is_w_gap2%)~ GOTO I_bal_b
  IF ~~ THEN REPLY @11063 DO ~SetGlobal("IS#WDBaldur","GLOBAL",2) RealSetGlobalTimer("IS#WTimer","GLOBAL",%is_w_gap2%)~ GOTO I_bal_c
END

IF ~~ THEN BEGIN I_bal_a
  SAY @11064 = @11067
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN I_bal_b
  SAY @11065 = @11067
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN I_bal_c
  SAY @11066 = @11067
  IF ~~ THEN EXIT
END

END
