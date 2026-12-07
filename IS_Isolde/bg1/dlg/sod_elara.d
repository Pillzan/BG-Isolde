// Siege of Dragonspear: Isolde's two banters with Elara Dawnshield (ED_Elara).
// Compiled by lib/sod.tpa with EVALUATE_BUFFER, only if ED#ELARB.DLG exists.
// They have their own counter, IS#BElaraSoD (0 -> 1 -> 2), independent of how
// far the BG1 series in elara.d (IS#BElara 0-8) got: a BG1 series that stalled
// must not keep these two from playing. They share the BG1 banter timer
// (IS#BElaraTimer, %is_banter_delay% s, restarted by every opening line,
// %is_sod_banter_next%).
// Isolde opens the first, in IS#ISOLB; Elara opens the second, so it is
// appended to her banter file ED#ELARB, with the same SoD gate her own SoD
// banters use (CHAPTER above 7), and below 13. Text in tra/english/sod.tra
// (@850-@865). Elara's script name is %is_elara_dv% (ED#ELARA).
//
// Both talk about the parley with Caelar at the Winding Water (BD1000), so
// both need GlobalGT("bd_plot","GLOBAL",174): BDCAELAR sets bd_plot 170 when
// the parley starts, and BDBENCE/BDCORWIJ set 175 once it is over.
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
