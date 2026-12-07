// Banters between Isolde and Elara Dawnshield (the ED_Elara mod).
// Compiled only if ED#ELARB.DLG exists (lib/bg1.tpa), with EVALUATE_BUFFER.
//
// Eight banters in a fixed order; they alternate who opens. Isolde's
// openings live in her banter file IS#ISOLB, Elara's openings are appended
// to Elara's banter file ED#ELARB, so each fires when the engine picks the
// one who speaks first.
//
//   IS#BElara       banters played, 0-8
//   IS#BElaraTimer  real-time delay between them (%is_banter_delay% s),
//                   restarted by every opening line (%is_banter_next%)
//
// Banters 1-4 can happen any time, 5-8 need CHAPTER 3+. Elara's script name
// is ED#ELARA.
//
// Every banter opening also needs CHAPTER below 8 and SOD_fromimport 0: on
// EET the party can return to BG1 areas in SoD, SoA and ToB, and BG1 content
// closes after chapter 7. SoD begins in chapter 7, and BDSODTRN sets
// SOD_fromimport 1 (BG:EE with SoD and on EET). IS#ISOLB is her banter file in
// SoD too (BDBANTER.2DA), and Imoen is in the party in SoD's prologue.

// --- 1 (Isolde opens): what Elara prays for ---------------------------------
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
Global("IS#BElara","GLOBAL",0)
RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")~ THEN ~IS#ISOLB~ is_elara1
  @400 DO ~%is_banter_next%~
  == ~ED#ELARB~ @401
  == ~IS#ISOLB~ @402
  == ~ED#ELARB~ @403
  == ~IS#ISOLB~ @404
  == ~ED#ELARB~ @405
  == ~IS#ISOLB~ @406
EXIT

// --- 2 (Elara opens): the black wardrobe ---------------------------------------
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
Global("IS#BElara","GLOBAL",1)
RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")~ THEN ~ED#ELARB~ is_elara2
  @410 DO ~%is_banter_next%~
  == ~IS#ISOLB~ @411
  == ~ED#ELARB~ @412
  == ~IS#ISOLB~ @413
  == ~ED#ELARB~ @414
  == ~IS#ISOLB~ @415
  == ~ED#ELARB~ @416
  == ~IS#ISOLB~ @417
EXIT

// --- 3 (Isolde opens): courage ----------------------------------------------
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
Global("IS#BElara","GLOBAL",2)
RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")~ THEN ~IS#ISOLB~ is_elara3
  @420 DO ~%is_banter_next%~
  == ~ED#ELARB~ @421
  == ~IS#ISOLB~ @422
  == ~ED#ELARB~ @423
  == ~IS#ISOLB~ @424
  == ~ED#ELARB~ @425
  == ~IS#ISOLB~ @426
  == ~ED#ELARB~ @427
EXIT

// --- 4 (Elara opens): prayers for enemies -------------------------------------
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
Global("IS#BElara","GLOBAL",3)
RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")~ THEN ~ED#ELARB~ is_elara4
  @430 DO ~%is_banter_next%~
  == ~IS#ISOLB~ @431
  == ~ED#ELARB~ @432
  == ~IS#ISOLB~ @433
  == ~ED#ELARB~ @434
  == ~IS#ISOLB~ @435
  == ~ED#ELARB~ @436
  == ~IS#ISOLB~ @437
EXIT

// --- 5 (Isolde opens, Chapter 3+): fathers ----------------------------------
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
GlobalGT("CHAPTER","GLOBAL",2)
Global("IS#BElara","GLOBAL",4)
RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")~ THEN ~IS#ISOLB~ is_elara5
  @440 DO ~%is_banter_next%~
  == ~ED#ELARB~ @441
  == ~IS#ISOLB~ @442
  == ~ED#ELARB~ @443
  == ~IS#ISOLB~ @444
  == ~ED#ELARB~ @445
  == ~IS#ISOLB~ @446
  == ~ED#ELARB~ @447
EXIT

// --- 6 (Elara opens, Chapter 3+): fear ----------------------------------------
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
GlobalGT("CHAPTER","GLOBAL",2)
Global("IS#BElara","GLOBAL",5)
RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")~ THEN ~ED#ELARB~ is_elara6
  @450 DO ~%is_banter_next%~
  == ~IS#ISOLB~ @451
  == ~ED#ELARB~ @452
  == ~IS#ISOLB~ @453
  == ~ED#ELARB~ @454
  == ~IS#ISOLB~ @455
  == ~ED#ELARB~ @456
  == ~IS#ISOLB~ @457
EXIT

// --- 7 (Isolde opens, Chapter 3+): Athkatla ---------------------------------
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
GlobalGT("CHAPTER","GLOBAL",2)
Global("IS#BElara","GLOBAL",6)
RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")~ THEN ~IS#ISOLB~ is_elara7
  @460 DO ~%is_banter_next%~
  == ~ED#ELARB~ @461
  == ~IS#ISOLB~ @462
  == ~ED#ELARB~ @463
  == ~IS#ISOLB~ @464
  == ~ED#ELARB~ @465
  == ~IS#ISOLB~ @466
EXIT

// --- 8 (Elara opens, Chapter 3+): the stew -------------------------------------
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
GlobalGT("CHAPTER","GLOBAL",2)
Global("IS#BElara","GLOBAL",7)
RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")~ THEN ~ED#ELARB~ is_elara8
  @470 DO ~%is_banter_next%~
  == ~IS#ISOLB~ @471
  == ~ED#ELARB~ @472
  == ~IS#ISOLB~ @473
  == ~ED#ELARB~ @474
  == ~IS#ISOLB~ @475
  == ~ED#ELARB~ @476
  == ~IS#ISOLB~ @477
EXIT
