// Siege of Dragonspear: Isolde's eight banters with Elara Dawnshield (ED_Elara).
// Compiled by lib/sod.tpa with EVALUATE_BUFFER, only if ED#ELARB.DLG exists.
// They have their own counter, IS#BElaraSoD (0 -> 8), independent of how
// far the BG1 series in elara.d (IS#BElara 0-8) got: a BG1 series that stalled
// must not keep these from playing. They share the BG1 banter timer
// (IS#BElaraTimer, %is_banter_delay% s, restarted by every opening line,
// %is_sod_banter_next%).
// Isolde opens the first, in IS#ISOLB; Elara opens the second, so it is
// appended to her banter file ED#ELARB, with the same SoD gate her own SoD
// banters use (CHAPTER above 7), and below 13. They alternate: the banters
// Isolde opens are in IS#ISOLB, those Elara opens are appended to ED#ELARB.
// Text in tra/english/sod.tra (@850-@865, @900-@958). Elara's script name is
// %is_elara_dv% (ED#ELARA).
//
// Both talk about the parley with Caelar at the Winding Water (BD1000), so
// both need GlobalGT("bd_plot","GLOBAL",174): BDCAELAR sets bd_plot 170 when
// the parley starts, and BDBENCE/BDCORWIJ set 175 once it is over.
//
// The first two are about the parley. The other six follow the campaign by
// bd_plot (read from SoD's scripts: BD2000 sets 280 when the crusaders retreat
// from Boareskyr Bridge, BD3000 300 on the party's arrival in the coalition
// camp, BD4000 406 at the start of the siege, BD4300 480 inside Dragonspear
// Castle, BD4400 500 when the Hells begin, BD4300 586 once the party is back
// from Avernus; BDBENCE sets 591 at Skie's body, which is the end of the
// quiet), together with CHAPTER. They are in order, one counter value each, so
// a banter whose scene was skipped is never waited for: the gates are lower
// bounds only (the last has an upper one, 591, because nothing follows it).
// Text @900-@958; Isolde opens 3, 5 and 7, Elara opens 4, 6 and 8.
//   IS#BElaraSoD 2  the tabard after Boareskyr Bridge   CHAPTER 9+,  bd_plot > 279
//   IS#BElaraSoD 3  sleeping in the camp (Elara)        CHAPTER 10+, bd_plot > 300
//   IS#BElaraSoD 4  where to lie                        CHAPTER 11+, bd_plot > 405
//   IS#BElaraSoD 5  the castle's halls (Elara)          CHAPTER 11+, bd_plot > 479
//   IS#BElaraSoD 6  Avernus                             CHAPTER 12,  bd_plot > 500
//   IS#BElaraSoD 7  the last night (Elara)              CHAPTER 12,  bd_plot 586-590
//
// Naming: the labels is_sod_b_elara9 and is_sod_b_elara10 are kept from the
// time the two continued the BG1 series; they are guarded by IS#BElaraSoD 0
// and 1.

// --- 9 (Isolde opens): the parley ----------------------------------------------------
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",13)
GlobalGT("bd_plot","GLOBAL",174)
IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
Global("IS#BElaraSoD","GLOBAL",0)
RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")~ THEN ~IS#ISOLB~ is_sod_b_elara9
  @850 DO ~%is_sod_banter_next%~
  == ~ED#ELARB~ @851
  == ~IS#ISOLB~ @852
  == ~ED#ELARB~ @853
  == ~IS#ISOLB~ @854
  == ~ED#ELARB~ @855
  == ~IS#ISOLB~ @856
EXIT

// --- 10 (Elara opens): the rites -----------------------------------------------------
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",13)
GlobalGT("bd_plot","GLOBAL",174)
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
Global("IS#BElaraSoD","GLOBAL",1)
RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")~ THEN ~ED#ELARB~ is_sod_b_elara10
  @860 DO ~%is_sod_banter_next%~
  == ~IS#ISOLB~ @861
  == ~ED#ELARB~ @862
  == ~IS#ISOLB~ @863
  == ~ED#ELARB~ @864
  == ~IS#ISOLB~ @865
EXIT

// --- 11 (Isolde opens): the tabard, after Boareskyr Bridge ----------------------------
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",8) GlobalLT("CHAPTER","GLOBAL",13)
GlobalGT("bd_plot","GLOBAL",279)
IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
Global("IS#BElaraSoD","GLOBAL",2)
RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")~ THEN ~IS#ISOLB~ is_sod_b_elara11
  @900 DO ~%is_sod_banter_next%~
  == ~ED#ELARB~ @901
  == ~IS#ISOLB~ @902
  == ~ED#ELARB~ @903
  == ~IS#ISOLB~ @904
  == ~ED#ELARB~ @905
  == ~IS#ISOLB~ @906
  == ~ED#ELARB~ @907
  == ~IS#ISOLB~ @908
EXIT

// --- 12 (Elara opens): sleeping in a war camp -----------------------------------------
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",9) GlobalLT("CHAPTER","GLOBAL",13)
GlobalGT("bd_plot","GLOBAL",300)
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
Global("IS#BElaraSoD","GLOBAL",3)
RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")~ THEN ~ED#ELARB~ is_sod_b_elara12
  @910 DO ~%is_sod_banter_next%~
  == ~IS#ISOLB~ @911
  == ~ED#ELARB~ @912
  == ~IS#ISOLB~ @913
  == ~ED#ELARB~ @914
  == ~IS#ISOLB~ @915
  == ~ED#ELARB~ @916
  == ~IS#ISOLB~ @917
EXIT

// --- 13 (Isolde opens): where to lie ---------------------------------------------------
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",10) GlobalLT("CHAPTER","GLOBAL",13)
GlobalGT("bd_plot","GLOBAL",405)
IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
Global("IS#BElaraSoD","GLOBAL",4)
RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")~ THEN ~IS#ISOLB~ is_sod_b_elara13
  @920 DO ~%is_sod_banter_next%~
  == ~ED#ELARB~ @921
  == ~IS#ISOLB~ @922
  == ~ED#ELARB~ @923
  == ~IS#ISOLB~ @924
  == ~ED#ELARB~ @925
  == ~IS#ISOLB~ @926
  == ~ED#ELARB~ @927
  == ~IS#ISOLB~ @928
EXIT

// --- 14 (Elara opens): the halls of Dragonspear Castle ------------------------------------
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",10) GlobalLT("CHAPTER","GLOBAL",13)
GlobalGT("bd_plot","GLOBAL",479)
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
Global("IS#BElaraSoD","GLOBAL",5)
RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")~ THEN ~ED#ELARB~ is_sod_b_elara14
  @930 DO ~%is_sod_banter_next%~
  == ~IS#ISOLB~ @931
  == ~ED#ELARB~ @932
  == ~IS#ISOLB~ @933
  == ~ED#ELARB~ @934
  == ~IS#ISOLB~ @935
  == ~ED#ELARB~ @936
  == ~IS#ISOLB~ @937
EXIT

// --- 15 (Isolde opens): Avernus -----------------------------------------------------------
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",11) GlobalLT("CHAPTER","GLOBAL",13)
GlobalGT("bd_plot","GLOBAL",500)
IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
Global("IS#BElaraSoD","GLOBAL",6)
RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")~ THEN ~IS#ISOLB~ is_sod_b_elara15
  @940 DO ~%is_sod_banter_next%~
  == ~ED#ELARB~ @941
  == ~IS#ISOLB~ @942
  == ~ED#ELARB~ @943
  == ~IS#ISOLB~ @944
  == ~ED#ELARB~ @945
  == ~IS#ISOLB~ @946
  == ~ED#ELARB~ @947
  == ~IS#ISOLB~ @948
EXIT

// --- 16 (Elara opens): the last night -----------------------------------------------------
// Only between the party's return from Avernus (bd_plot 586) and Skie's body (591).
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",11) GlobalLT("CHAPTER","GLOBAL",13)
GlobalGT("bd_plot","GLOBAL",585)
GlobalLT("bd_plot","GLOBAL",591)
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
Global("IS#BElaraSoD","GLOBAL",7)
RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")~ THEN ~ED#ELARB~ is_sod_b_elara16
  @950 DO ~%is_sod_banter_next%~
  == ~IS#ISOLB~ @951
  == ~ED#ELARB~ @952
  == ~IS#ISOLB~ @953
  == ~ED#ELARB~ @954
  == ~IS#ISOLB~ @955
  == ~ED#ELARB~ @956
  == ~IS#ISOLB~ @957
  == ~ED#ELARB~ @958
EXIT
