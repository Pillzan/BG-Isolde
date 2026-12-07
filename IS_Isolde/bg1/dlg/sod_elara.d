// Siege of Dragonspear: Isolde's two banters with Elara Dawnshield (ED_Elara).
// Compiled by lib/sod.tpa with EVALUATE_BUFFER, only if ED#ELARB.DLG exists.
// They continue the count of the BG1 banters in elara.d: IS#BElara 8 and 9
// (that file plays 0-7, from chapters 1 to 7), with the same real-time delay
// (%is_banter_delay% s, restarted by every opening line, %is_banter_next%).
// Isolde opens the first, in IS#ISOLB; Elara opens the second, so it is
// appended to her banter file ED#ELARB, with the same SoD gate her own SoD
// banters use (CHAPTER above 7), and below 13. Text in tra/english/sod.tra
// (@850-@865). Elara's script name is %is_elara_dv% (ED#ELARA).
//
// Both talk about the parley with Caelar at the Winding Water (BD1000), so
// both need GlobalGT("bd_plot","GLOBAL",174): BDCAELAR sets bd_plot 170 when
// the parley starts, and BDBENCE/BDCORWIJ set 175 once it is over.
//
// Naming: the labels is_sod_b_elara9 and is_sod_b_elara10 are the 9th and 10th
// banter of the IS#BElara series, which BG1's elara.d plays as 1-8
// (IS#BElara 0-7); they are guarded by IS#BElara 8 and 9.

// --- 9 (Isolde opens): the parley ----------------------------------------------------
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",13)
GlobalGT("bd_plot","GLOBAL",174)
IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
Global("IS#BElara","GLOBAL",8)
RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")~ THEN ~IS#ISOLB~ is_sod_b_elara9
  @850 DO ~%is_banter_next%~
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
Global("IS#BElara","GLOBAL",9)
RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")~ THEN ~ED#ELARB~ is_sod_b_elara10
  @860 DO ~%is_banter_next%~
  == ~IS#ISOLB~ @861
  == ~ED#ELARB~ @862
  == ~IS#ISOLB~ @863
  == ~ED#ELARB~ @864
  == ~IS#ISOLB~ @865
EXIT
