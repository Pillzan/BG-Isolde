// Siege of Dragonspear: Isolde's banters with SoD's companions. Compiled by
// lib/sod.tpa after bg1/dlg/banters.d has created IS#ISOLB (her banter file,
// BDBANTER.2DA row) and after bg1/dlg/sod_banter_file.d has created the banter
// files of Dorn and Neera where they were missing. Text in
// tra/english/sod.tra (@800-@845, @960-@997).
//
// Banters that open with Isolde's line live in IS#ISOLB; the companions' lines
// there are spoken from their SoD join files, the dialogue files they have
// while in the party (BDDIALOG.2DA; %is_sod_j_RASAAD% and the like,
// lib/platform.tpa: BDRASAAJ on BG:EE, RASAADJ on EET). Compiled with
// EVALUATE_BUFFER.
// Banters that open with a companion's line are CHAINed into the file that
// BDBANTER.2DA names for that companion (BDDORNB, BDNEERAB), so the engine
// plays them when it picks Dorn or Neera. Each banter plays once, guarded by
// its own IS#SoDB* global, and only in SoD: CHAPTER 8 to 12 (SoD's prologue is
// chapter 7; the arrest, chapter 13, ends the campaign, and on EET chapters
// from 13 are SoA's, whose banter tables never name these files).
// The banters with Elara Dawnshield are in sod_elara.d. The first five
// companions were chosen because Elara's SoD banters use Corwin, Glint,
// Voghiln and M'Khiin; the last four (text @960-@997) are with those four.
// Their join files have the same names on BG:EE and EET (BDCORWIJ, BDGLINTJ,
// BDVOGHIJ, BDMKHIIJ). Corwin and Glint open theirs, in BDCORWIB and BDGLINTB
// (created empty where missing, as Elara's mod does; lib/sod.tpa); Isolde
// opens the other two. SoD names Voghiln's script name VOGHILN and M'Khiin's
// MKHIIN.

// --- Rasaad: the hours they keep (Isolde opens) ----------------------------------
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("RASAAD")
See("RASAAD")
Global("IS#SoDBRasaad","GLOBAL",0)~ THEN ~IS#ISOLB~ is_sod_b_rasaad
  @800 DO ~SetGlobal("IS#SoDBRasaad","GLOBAL",1)~
  == ~%is_sod_j_RASAAD%~ @801
  == ~IS#ISOLB~ @802
  == ~%is_sod_j_RASAAD%~ @803
  == ~IS#ISOLB~ @804
  == ~%is_sod_j_RASAAD%~ @805
  == ~IS#ISOLB~ @806
EXIT

// --- Baeloth: the beautiful corpse (Isolde opens) ------------------------------------
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("BAELOTH")
See("BAELOTH")
Global("IS#SoDBBaeloth","GLOBAL",0)~ THEN ~IS#ISOLB~ is_sod_b_baeloth
  @810 DO ~SetGlobal("IS#SoDBBaeloth","GLOBAL",1)~
  == ~%is_sod_j_BAELOTH%~ @811
  == ~IS#ISOLB~ @812
  == ~%is_sod_j_BAELOTH%~ @813
  == ~IS#ISOLB~ @814
  == ~%is_sod_j_BAELOTH%~ @815
EXIT

// --- Minsc: Boo and the dead (Isolde opens) -------------------------------------------
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("MINSC")
See("MINSC")
Global("IS#SoDBMinsc","GLOBAL",0)~ THEN ~IS#ISOLB~ is_sod_b_minsc
  @820 DO ~SetGlobal("IS#SoDBMinsc","GLOBAL",1)~
  == ~%is_sod_j_MINSC%~ @821
  == ~IS#ISOLB~ @822
  == ~%is_sod_j_MINSC%~ @823
  == ~IS#ISOLB~ @824
  == ~%is_sod_j_MINSC%~ @825
EXIT

// --- Dorn: the shovel (Dorn opens) -----------------------------------------------------
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
Global("IS#SoDBDorn","GLOBAL",0)~ THEN ~BDDORNB~ is_sod_b_dorn
  @830 DO ~SetGlobal("IS#SoDBDorn","GLOBAL",1)~
  == ~IS#ISOLB~ @831
  == ~%is_sod_j_DORN%~ @832
  == ~IS#ISOLB~ @833
  == ~%is_sod_j_DORN%~ @834
  == ~IS#ISOLB~ @835
EXIT

// --- Neera: the rabbit (Neera opens) ----------------------------------------------------
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
Global("IS#SoDBNeera","GLOBAL",0)~ THEN ~BDNEERAB~ is_sod_b_neera
  @840 DO ~SetGlobal("IS#SoDBNeera","GLOBAL",1)~
  == ~IS#ISOLB~ @841
  == ~%is_sod_j_NEERA%~ @842
  == ~IS#ISOLB~ @843
  == ~%is_sod_j_NEERA%~ @844
  == ~IS#ISOLB~ @845
EXIT

// --- Corwin: the letters (Corwin opens, BDCORWIB) ---------------------------------------
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
Global("IS#SoDBCorwin","GLOBAL",0)~ THEN ~BDCORWIB~ is_sod_b_corwin
  @960 DO ~SetGlobal("IS#SoDBCorwin","GLOBAL",1)~
  == ~IS#ISOLB~ @961
  == ~BDCORWIJ~ @962
  == ~IS#ISOLB~ @963
  == ~BDCORWIJ~ @964
  == ~IS#ISOLB~ @965
  == ~BDCORWIJ~ @966
  == ~IS#ISOLB~ @967
EXIT

// --- Glint: the customers (Glint opens, BDGLINTB) ---------------------------------------
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
Global("IS#SoDBGlint","GLOBAL",0)~ THEN ~BDGLINTB~ is_sod_b_glint
  @970 DO ~SetGlobal("IS#SoDBGlint","GLOBAL",1)~
  == ~IS#ISOLB~ @971
  == ~BDGLINTJ~ @972
  == ~IS#ISOLB~ @973
  == ~BDGLINTJ~ @974
  == ~IS#ISOLB~ @975
  == ~BDGLINTJ~ @976
  == ~IS#ISOLB~ @977
EXIT

// --- Voghiln: the long verse (Isolde opens) ---------------------------------------------
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("VOGHILN")
See("VOGHILN")
Global("IS#SoDBVoghiln","GLOBAL",0)~ THEN ~IS#ISOLB~ is_sod_b_voghiln
  @980 DO ~SetGlobal("IS#SoDBVoghiln","GLOBAL",1)~
  == ~BDVOGHIJ~ @981
  == ~IS#ISOLB~ @982
  == ~BDVOGHIJ~ @983
  == ~IS#ISOLB~ @984
  == ~BDVOGHIJ~ @985
  == ~IS#ISOLB~ @986
  == ~BDVOGHIJ~ @987
EXIT

// --- M'Khiin: what goblins say (Isolde opens) -----------------------------------------------
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("MKHIIN")
See("MKHIIN")
Global("IS#SoDBMKhiin","GLOBAL",0)~ THEN ~IS#ISOLB~ is_sod_b_mkhiin
  @990 DO ~SetGlobal("IS#SoDBMKhiin","GLOBAL",1)~
  == ~BDMKHIIJ~ @991
  == ~IS#ISOLB~ @992
  == ~BDMKHIIJ~ @993
  == ~IS#ISOLB~ @994
  == ~BDMKHIIJ~ @995
  == ~IS#ISOLB~ @996
  == ~BDMKHIIJ~ @997
EXIT
