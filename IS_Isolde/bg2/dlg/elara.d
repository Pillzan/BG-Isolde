// Isolde's banters with Elara Dawnshield in Shadows of Amn (the ED_Elara mod,
// its SoA component). Text: bg2_banters.tra. Compiled only if ED#E2B.DLG
// exists (lib/bg2.tpa), with EVALUATE_BUFFER, after banters.d has created
// IS#I2B.
//
// Ten banters in a fixed order, continuing their BG1 friendship; they
// alternate who opens. Isolde's openings live in her banter file IS#I2B,
// Elara's openings are appended to Elara's SoA banter file ED#E2B, so each
// fires when the engine picks the one who speaks first. Elara's script name
// is ED#E2.
//
//   IS#I2BElara       banters played, 0-10
//   IS#I2BElaraTimer  real-time delay between them (%is_banter_delay% s),
//                     restarted by every opening line
//
// This is a banter track of its own: it never touches the joined-talk
// counters or IS#I2TalkTimer (bg2/baf/IS#I2.baf). Banters 1-6 can happen
// any time; 7 (faith after the quest) waits until the quest is resolved
// (IS#Faith set) or Chapter 4, so the sequence can never stall for good,
// and 8 follows it. 9 (a stone for the paupers' field, following banter 4) waits
// for Chapter 5 and 10 (an hour of being no use) follows it; neither plays while
// both romances with the player are active (IS#I2RomActive 1 and ED#E2RomActive
// 1), and neither touches Elara's standing in her order, so they hold for a squire
// (ED#E2Quest 2) and for a fallen paladin (3) alike.
//
// Flavour: ED#E2Quest 3 = Elara lost her hearing and fell; IS#I2Quest (the
// Unquiet Dead); IS#Faith (1 Jergal, 2 Kelemvor, 3 doubt); both romances with
// the player active = IS#I2RomActive 1 and ED#E2RomActive 1.

// --- 1 (Isolde opens): Athkatla, and something blue ---------------------------
CHAIN IF ~IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
Global("IS#I2BElara","GLOBAL",0)
RealGlobalTimerExpired("IS#I2BElaraTimer","GLOBAL")~ THEN ~IS#I2B~ is_i2_elara1
  @3300 DO ~%is_i2_banter_next%~
  == ~ED#E2B~ @3301
  == ~IS#I2B~ @3302
  == ~ED#E2B~ @3303
  == ~IS#I2B~ @3304
  == ~ED#E2B~ @3305
  == ~IS#I2B~ @3306
  == ~ED#E2B~ @3307
  == ~IS#I2B~ @3308
EXIT

// --- 2 (Elara opens): the order -------------------------------------------------
// Still a squire, or fallen after her hearing (ED#E2Quest 3).
CHAIN IF ~IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
Global("IS#I2BElara","GLOBAL",1)
RealGlobalTimerExpired("IS#I2BElaraTimer","GLOBAL")~ THEN ~ED#E2B~ is_i2_elara2
  @3320 DO ~%is_i2_banter_next%~
  == ~IS#I2B~ @3321
  == ~ED#E2B~ @3322
  == ~IS#I2B~ IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN @3323
  == ~ED#E2B~ IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN @3324
  == ~IS#I2B~ IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN @3325
  == ~IS#I2B~ IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN @3326
  == ~ED#E2B~ IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN @3327
  == ~IS#I2B~ IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN @3328
  == ~ED#E2B~ @3329
  == ~IS#I2B~ @3330
EXIT

// --- 3 (Isolde opens): the crypt ------------------------------------------------
// Before Aldren is found (IS#I2Quest 0-2), or after (3 and up).
CHAIN IF ~IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
Global("IS#I2BElara","GLOBAL",2)
RealGlobalTimerExpired("IS#I2BElaraTimer","GLOBAL")~ THEN ~IS#I2B~ is_i2_elara3
  @3340 DO ~%is_i2_banter_next%~
  == ~ED#E2B~ @3341
  == ~IS#I2B~ IF ~GlobalLT("IS#I2Quest","GLOBAL",3)~ THEN @3342
  == ~ED#E2B~ IF ~GlobalLT("IS#I2Quest","GLOBAL",3)~ THEN @3343
  == ~IS#I2B~ IF ~GlobalLT("IS#I2Quest","GLOBAL",3)~ THEN @3344
  == ~ED#E2B~ IF ~GlobalLT("IS#I2Quest","GLOBAL",3)~ THEN @3345
  == ~IS#I2B~ IF ~GlobalGT("IS#I2Quest","GLOBAL",2)~ THEN @3346
  == ~ED#E2B~ IF ~GlobalGT("IS#I2Quest","GLOBAL",2)~ THEN @3347
  == ~IS#I2B~ IF ~GlobalGT("IS#I2Quest","GLOBAL",2)~ THEN @3348
  == ~ED#E2B~ IF ~GlobalGT("IS#I2Quest","GLOBAL",2)~ THEN @3349
  == ~IS#I2B~ IF ~GlobalGT("IS#I2Quest","GLOBAL",2)~ THEN @3350
EXIT

// --- 4 (Elara opens): the paupers' field ---------------------------------------
CHAIN IF ~IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
Global("IS#I2BElara","GLOBAL",3)
RealGlobalTimerExpired("IS#I2BElaraTimer","GLOBAL")~ THEN ~ED#E2B~ is_i2_elara4
  @3360 DO ~%is_i2_banter_next%~
  == ~IS#I2B~ @3361
  == ~ED#E2B~ @3362
  == ~IS#I2B~ @3363
  == ~ED#E2B~ @3364
  == ~IS#I2B~ @3365
  == ~ED#E2B~ @3366
  == ~IS#I2B~ @3367
  == ~ED#E2B~ @3368
  == ~IS#I2B~ @3369
EXIT

// --- 5 (Isolde opens): letters home --------------------------------------------
CHAIN IF ~IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
Global("IS#I2BElara","GLOBAL",4)
RealGlobalTimerExpired("IS#I2BElaraTimer","GLOBAL")~ THEN ~IS#I2B~ is_i2_elara5
  @3380 DO ~%is_i2_banter_next%~
  == ~ED#E2B~ @3381
  == ~IS#I2B~ @3382
  == ~ED#E2B~ @3383
  == ~IS#I2B~ @3384
  == ~ED#E2B~ @3385
  == ~IS#I2B~ @3386
  == ~ED#E2B~ @3387
  == ~IS#I2B~ @3388
EXIT

// --- 6 (Elara opens): love, and each other's romances --------------------------
// If both romance the player (IS#I2RomActive 1 and ED#E2RomActive 1) they talk
// about sharing; nothing ends and no global changes but the counter.
// Otherwise Elara asks about love in general.
CHAIN IF ~IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
Global("IS#I2BElara","GLOBAL",5)
RealGlobalTimerExpired("IS#I2BElaraTimer","GLOBAL")~ THEN ~ED#E2B~ is_i2_elara6
  @3400 DO ~%is_i2_banter_next%~
  == ~IS#I2B~ @3401
  == ~ED#E2B~ IF ~Global("IS#I2RomActive","GLOBAL",1) Global("ED#E2RomActive","GLOBAL",1)~ THEN @3402
  == ~IS#I2B~ IF ~Global("IS#I2RomActive","GLOBAL",1) Global("ED#E2RomActive","GLOBAL",1)~ THEN @3403
  == ~ED#E2B~ IF ~Global("IS#I2RomActive","GLOBAL",1) Global("ED#E2RomActive","GLOBAL",1)~ THEN @3404
  == ~IS#I2B~ IF ~Global("IS#I2RomActive","GLOBAL",1) Global("ED#E2RomActive","GLOBAL",1)~ THEN @3405
  == ~ED#E2B~ IF ~Global("IS#I2RomActive","GLOBAL",1) Global("ED#E2RomActive","GLOBAL",1)~ THEN @3406
  == ~IS#I2B~ IF ~Global("IS#I2RomActive","GLOBAL",1) Global("ED#E2RomActive","GLOBAL",1)~ THEN @3407
  == ~ED#E2B~ IF ~OR(2) !Global("IS#I2RomActive","GLOBAL",1) !Global("ED#E2RomActive","GLOBAL",1)~ THEN @3410
  == ~IS#I2B~ IF ~OR(2) !Global("IS#I2RomActive","GLOBAL",1) !Global("ED#E2RomActive","GLOBAL",1)~ THEN @3411
  == ~ED#E2B~ IF ~OR(2) !Global("IS#I2RomActive","GLOBAL",1) !Global("ED#E2RomActive","GLOBAL",1)~ THEN @3412
  == ~IS#I2B~ IF ~OR(2) !Global("IS#I2RomActive","GLOBAL",1) !Global("ED#E2RomActive","GLOBAL",1)~ THEN @3413
  == ~ED#E2B~ IF ~OR(2) !Global("IS#I2RomActive","GLOBAL",1) !Global("ED#E2RomActive","GLOBAL",1)~ THEN @3414
  == ~IS#I2B~ IF ~OR(2) !Global("IS#I2RomActive","GLOBAL",1) !Global("ED#E2RomActive","GLOBAL",1)~ THEN @3415
  == ~ED#E2B~ IF ~OR(2) !Global("IS#I2RomActive","GLOBAL",1) !Global("ED#E2RomActive","GLOBAL",1)~ THEN @3416
  == ~IS#I2B~ IF ~OR(2) !Global("IS#I2RomActive","GLOBAL",1) !Global("ED#E2RomActive","GLOBAL",1)~ THEN @3417
EXIT

// --- 7 (Isolde opens): faith after the quest -----------------------------------
// Once the quest is resolved (IS#Faith 1 Jergal, 2 Kelemvor, 3 doubt) or, if it
// never is, from Chapter 4 (IS#Faith 0: she prays for time).
CHAIN IF ~IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
OR(2)
  GlobalGT("IS#Faith","GLOBAL",0)
  GlobalGT("Chapter","GLOBAL",%is_ch_3%)
Global("IS#I2BElara","GLOBAL",6)
RealGlobalTimerExpired("IS#I2BElaraTimer","GLOBAL")~ THEN ~IS#I2B~ is_i2_elara7
  @3420 DO ~%is_i2_banter_next%~
  == ~ED#E2B~ @3421
  == ~IS#I2B~ IF ~Global("IS#Faith","GLOBAL",1)~ THEN @3422
  == ~ED#E2B~ IF ~Global("IS#Faith","GLOBAL",1)~ THEN @3423
  == ~IS#I2B~ IF ~Global("IS#Faith","GLOBAL",1)~ THEN @3424
  == ~ED#E2B~ IF ~Global("IS#Faith","GLOBAL",1)~ THEN @3425
  == ~IS#I2B~ IF ~Global("IS#Faith","GLOBAL",2)~ THEN @3426
  == ~ED#E2B~ IF ~Global("IS#Faith","GLOBAL",2)~ THEN @3427
  == ~IS#I2B~ IF ~Global("IS#Faith","GLOBAL",2)~ THEN @3428
  == ~ED#E2B~ IF ~Global("IS#Faith","GLOBAL",2)~ THEN @3429
  == ~IS#I2B~ IF ~Global("IS#Faith","GLOBAL",2)~ THEN @3430
  == ~IS#I2B~ IF ~Global("IS#Faith","GLOBAL",3)~ THEN @3431
  == ~ED#E2B~ IF ~Global("IS#Faith","GLOBAL",3)~ THEN @3432
  == ~IS#I2B~ IF ~Global("IS#Faith","GLOBAL",3)~ THEN @3433
  == ~ED#E2B~ IF ~Global("IS#Faith","GLOBAL",3)~ THEN @3434
  == ~IS#I2B~ IF ~Global("IS#Faith","GLOBAL",3)~ THEN @3435
  == ~ED#E2B~ IF ~Global("IS#Faith","GLOBAL",3)~ THEN @3436
  == ~IS#I2B~ IF ~Global("IS#Faith","GLOBAL",0)~ THEN @3437
  == ~ED#E2B~ IF ~Global("IS#Faith","GLOBAL",0)~ THEN @3438
  == ~IS#I2B~ IF ~Global("IS#Faith","GLOBAL",0)~ THEN @3439
EXIT

// --- 8 (Elara opens): the stew, and after --------------------------------------
CHAIN IF ~IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
Global("IS#I2BElara","GLOBAL",7)
RealGlobalTimerExpired("IS#I2BElaraTimer","GLOBAL")~ THEN ~ED#E2B~ is_i2_elara8
  @3450 DO ~%is_i2_banter_next%~
  == ~IS#I2B~ @3451
  == ~ED#E2B~ @3452
  == ~IS#I2B~ @3453
  == ~ED#E2B~ @3454
  == ~IS#I2B~ @3455
  == ~ED#E2B~ @3456
  == ~IS#I2B~ @3457
  == ~ED#E2B~ @3458
  == ~IS#I2B~ @3459
EXIT

// --- 9 (Isolde opens): a stone for the paupers' field --------------------------
// Follows banter 4. Not while both romances with the player are active.
CHAIN IF ~IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
GlobalGT("Chapter","GLOBAL",%is_ch_4%)
Global("IS#I2BElara","GLOBAL",8)
RealGlobalTimerExpired("IS#I2BElaraTimer","GLOBAL")
OR(2)
  !Global("IS#I2RomActive","GLOBAL",1)
  !Global("ED#E2RomActive","GLOBAL",1)~ THEN ~IS#I2B~ is_i2_elara9
  @8100 DO ~%is_i2_banter_next%~
  == ~ED#E2B~ @8101
  == ~IS#I2B~ @8102
  == ~ED#E2B~ @8103
  == ~IS#I2B~ @8104
  == ~ED#E2B~ @8105
  == ~IS#I2B~ @8106
  == ~ED#E2B~ @8107
  == ~IS#I2B~ @8108
EXIT

// --- 10 (Elara opens): an hour of being no use ---------------------------------
// Not while both romances with the player are active.
CHAIN IF ~IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
Global("IS#I2BElara","GLOBAL",9)
RealGlobalTimerExpired("IS#I2BElaraTimer","GLOBAL")
OR(2)
  !Global("IS#I2RomActive","GLOBAL",1)
  !Global("ED#E2RomActive","GLOBAL",1)~ THEN ~ED#E2B~ is_i2_elara10
  @8110 DO ~%is_i2_banter_next%~
  == ~IS#I2B~ @8111
  == ~ED#E2B~ @8112
  == ~IS#I2B~ @8113
  == ~ED#E2B~ @8114
  == ~IS#I2B~ @8115
  == ~ED#E2B~ @8116
  == ~IS#I2B~ @8117
  == ~ED#E2B~ @8118
  == ~IS#I2B~ @8119
EXIT
