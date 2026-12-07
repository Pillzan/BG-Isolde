// Banters between Isolde and vanilla companions.
//
// IS#ISOLB is Isolde's banter file (registered in INTERDIA.2DA). Banters
// that open with a companion's line are appended to that companion's own
// banter file instead, so they fire when the engine picks that companion.
// Each banter plays once, guarded by its own IS#B<Name> global.
//
// Every banter opening also needs CHAPTER below 8 and SOD_fromimport 0: on
// EET the party can return to BG1 areas in SoD, SoA and ToB, and BG1 content
// closes after chapter 7. SoD begins in chapter 7, and BDSODTRN sets
// SOD_fromimport 1 (BG:EE with SoD and on EET). IS#ISOLB is her banter file in
// SoD too (BDBANTER.2DA), and Imoen is in the party in SoD's prologue.
// The banters with Elara Dawnshield are in elara.d.
//
// Companion banter files and script names (INTERDIA.2DA, BG:EE):
//   BIMOEN IMOEN   BXZAR XZAR   BJAHEI JAHEIRA   BVICON VICONIA

BEGIN ~IS#ISOLB~

// --- Imoen: the spooky mace (Isolde opens) -----------------------------------
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("%is_imoen%")
See("%is_imoen%")
Global("IS#BImoen","GLOBAL",0)~ THEN ~IS#ISOLB~ is_imoen
  @500 DO ~SetGlobal("IS#BImoen","GLOBAL",1)~
  == ~%is_dlg_BIMOEN%~ @501
  == ~IS#ISOLB~ @502
  == ~%is_dlg_BIMOEN%~ @503
  == ~IS#ISOLB~ @504
  == ~%is_dlg_BIMOEN%~ @505
EXIT

// --- Xzar: counting bones (Xzar opens) -----------------------------------------
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
Global("IS#BXzar","GLOBAL",0)~ THEN ~%is_dlg_BXZAR%~ is_xzar
  @510 DO ~SetGlobal("IS#BXzar","GLOBAL",1)~
  == ~IS#ISOLB~ @511
  == ~%is_dlg_BXZAR%~ @512
  == ~IS#ISOLB~ @513
  == ~%is_dlg_BXZAR%~ @514
EXIT

// --- Jaheira: the dead and the balance (Jaheira opens) -------------------------
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
Global("IS#BJaheira","GLOBAL",0)~ THEN ~%is_dlg_BJAHEI%~ is_jaheira
  @520 DO ~SetGlobal("IS#BJaheira","GLOBAL",1)~
  == ~IS#ISOLB~ @521
  == ~%is_dlg_BJAHEI%~ @522
  == ~IS#ISOLB~ @523
  == ~%is_dlg_BJAHEI%~ @524
EXIT

// --- Viconia: the Pitiless One (Isolde opens) --------------------------------
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("Viconia")
See("Viconia")
Global("IS#BViconia","GLOBAL",0)~ THEN ~IS#ISOLB~ is_viconia
  @530 DO ~SetGlobal("IS#BViconia","GLOBAL",1)~
  == ~%is_dlg_BVICON%~ @531
  == ~IS#ISOLB~ @532
  == ~%is_dlg_BVICON%~ @533
  == ~IS#ISOLB~ @534
  == ~%is_dlg_BVICON%~ @535
EXIT
