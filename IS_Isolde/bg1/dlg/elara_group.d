// Five later banters between Isolde and Elara Dawnshield, and one tease about
// flirting with the player. Compiled by lib/bg1.tpa only if ED#ELARB.DLG
// exists (same ACTION_IF as elara.d), with EVALUATE_BUFFER.
//
//   IS#BElara2   banters 9-13 played, 0-5; banter n needs IS#BElara 8 (the
//                eight in elara.d are done) and IS#BElara2 n-9
//   IS#BTease    the tease, 0-1, plays after banter 13 (the friendship): both
//                of them flirt with the player (counters
//                ED#ElaraFlirt and IS#Flirt above 0, neither ended as "friend")
//   IS#BElaraTimer  the shared banter timer, restarted by every opening
//                (%is_banter2_next%, %is_tease_next%: lib/bg1.tpa)
//
// Banters 9-10 need CHAPTER 3+, 11-13 need CHAPTER 5+. The tease needs CHAPTER
// 5+ and opens from IS#ISOLB. They alternate who opens: Elara in 9, 11 and 13
// (her lines are appended to ED#ELARB), Isolde in 10 and the tease (IS#ISOLB).
// Every opening also needs CHAPTER below 8 and SOD_fromimport 0 (BG1 content
// closes after chapter 7; see elara.d). Elara's script name is %is_elara_dv%.
// The tease is light: nobody is hurt, nobody is jealous, nobody is asked to
// choose.

// --- 9 (Elara opens, Chapter 3+): sparring lessons ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
GlobalGT("CHAPTER","GLOBAL",2)
Global("IS#BElara","GLOBAL",8)
Global("IS#BElara2","GLOBAL",0)
RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")~ THEN ~ED#ELARB~ is_elara9
  @10400 DO ~%is_banter2_next%~
  == ~IS#ISOLB~ @10401
  == ~ED#ELARB~ @10402
  == ~IS#ISOLB~ @10403
  == ~ED#ELARB~ @10404
  == ~IS#ISOLB~ @10405
  == ~ED#ELARB~ @10406
  == ~IS#ISOLB~ @10407
EXIT

// --- 10 (Isolde opens, Chapter 3+): a burial prayer ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
GlobalGT("CHAPTER","GLOBAL",2)
Global("IS#BElara","GLOBAL",8)
Global("IS#BElara2","GLOBAL",1)
RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")~ THEN ~IS#ISOLB~ is_elara10
  @10410 DO ~%is_banter2_next%~
  == ~ED#ELARB~ @10411
  == ~IS#ISOLB~ @10412
  == ~ED#ELARB~ @10413
  == ~IS#ISOLB~ @10414
  == ~ED#ELARB~ @10415
  == ~IS#ISOLB~ @10416
EXIT

// --- 11 (Elara opens, Chapter 5+): a banner and a quiet cottage ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
GlobalGT("CHAPTER","GLOBAL",4)
Global("IS#BElara","GLOBAL",8)
Global("IS#BElara2","GLOBAL",2)
RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")~ THEN ~ED#ELARB~ is_elara11
  @10420 DO ~%is_banter2_next%~
  == ~IS#ISOLB~ @10421
  == ~ED#ELARB~ @10422
  == ~IS#ISOLB~ @10423
  == ~ED#ELARB~ @10424
  == ~IS#ISOLB~ @10425
  == ~ED#ELARB~ @10426
EXIT

// --- 12 (Isolde opens, Chapter 5+): a night watch ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
GlobalGT("CHAPTER","GLOBAL",4)
Global("IS#BElara","GLOBAL",8)
Global("IS#BElara2","GLOBAL",3)
RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")~ THEN ~IS#ISOLB~ is_elara12
  @10430 DO ~%is_banter2_next%~
  == ~ED#ELARB~ @10431
  == ~IS#ISOLB~ @10432
  == ~ED#ELARB~ @10433
  == ~IS#ISOLB~ @10434
  == ~ED#ELARB~ @10435
  == ~IS#ISOLB~ @10436
EXIT

// --- 13 (Elara opens, Chapter 5+): friends ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
GlobalGT("CHAPTER","GLOBAL",4)
Global("IS#BElara","GLOBAL",8)
Global("IS#BElara2","GLOBAL",4)
RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")~ THEN ~ED#ELARB~ is_elara13
  @10440 DO ~%is_banter2_next%~
  == ~IS#ISOLB~ @10441
  == ~ED#ELARB~ @10442
  == ~IS#ISOLB~ @10443
  == ~ED#ELARB~ @10444
  == ~IS#ISOLB~ @10445
  == ~ED#ELARB~ @10446
  == ~IS#ISOLB~ @10447
EXIT

// --- Tease (Isolde opens, after banter 13, Chapter 5+): the same name ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
GlobalGT("CHAPTER","GLOBAL",4)
Global("IS#BElara","GLOBAL",8)
Global("IS#BElara2","GLOBAL",5)
Global("IS#BTease","GLOBAL",0)
GlobalGT("ED#ElaraFlirt","GLOBAL",0)
GlobalGT("IS#Flirt","GLOBAL",0)
!Global("ED#ElaraFlirtEnd","GLOBAL",2)
!Global("IS#FlirtEnd","GLOBAL",2)
RealGlobalTimerExpired("IS#BElaraTimer","GLOBAL")~ THEN ~IS#ISOLB~ is_elara_tease
  @10450 DO ~%is_tease_next%~
  == ~ED#ELARB~ @10451
  == ~IS#ISOLB~ @10452
  == ~ED#ELARB~ @10453
  == ~IS#ISOLB~ @10454
  == ~ED#ELARB~ @10455
  == ~IS#ISOLB~ @10456
  == ~ED#ELARB~ @10457
  == ~IS#ISOLB~ @10458
EXIT
