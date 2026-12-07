// EET only: Isolde's SoA reunion after Siege of Dragonspear, appended to IS#I2.
// Compiled in the same COMPILE as bg2/dlg/IS#I2.d (lib/bg2.tpa), so it can GOTO
// that file's states (reunion, reunion_offer). Text: bg2_eet.tra.
//
// On EET case 1 of the spawn (bg2/baf/eet_spawn.baf) moves the creature she was
// in BG1 and SoD to the Graveyard District and sets IS#I2Reunion 1. The game
// already knows they travelled together, so the first meeting's "have we met"
// question is never asked: these states carry WEIGHTs below it and branch on
// IS#EETParting, set at the arrest or the end of SoD (bg2/baf/eet_arrest.baf,
// bg2/baf/eet_parting.baf):
//   below 2  parted after BG1 (1), or not recorded (0): SoA's own reunion
//   2        left behind in SoD (at the Ducal Palace in chapter 7, or at a
//            camp): she heard the news where she waited
//   3        with the party when SoD ended: split up at the arrest, she went
//            south to Athkatla's Graveyard District (her chapter 13 farewell,
//            sod.tra @720)
// Each sets IS#I2Met 1. After that IS#I2's meet_again_reunion takes over.
//
// With IS#FlirtEnd 1 (BG1 talk 9, bg1/dlg/talk9.d) each variant remembers it in
// one line (bg1_flirt.tra); replies and effects are the same either way.

APPEND ~IS#I2~

// --- Variant 1: parted after BG1 ---
IF WEIGHT #-3 ~Global("IS#I2Met","GLOBAL",0)
Global("IS#I2Reunion","GLOBAL",1)
GlobalLT("IS#EETParting","GLOBAL",2)~ THEN BEGIN is_eet_parted
  SAY @1100
  IF ~!Global("IS#FlirtEnd","GLOBAL",1)~ THEN DO ~SetGlobal("IS#I2Met","GLOBAL",1)~ GOTO reunion
  IF ~Global("IS#FlirtEnd","GLOBAL",1)~ THEN DO ~SetGlobal("IS#I2Met","GLOBAL",1)~ GOTO is_eet_parted_flirt
END

// IS#I2's reunion state with the BG1 line after her greeting: she recognises the
// player first (@1104), then remembers.
IF ~~ THEN BEGIN is_eet_parted_flirt
  SAY @1104 = @4300
  IF ~~ THEN REPLY @1105 GOTO reunion_home
  IF ~~ THEN REPLY @1106 GOTO reunion_aldren
END

// --- Variant 2: left behind in SoD ---
IF WEIGHT #-2 ~Global("IS#I2Met","GLOBAL",0)
Global("IS#I2Reunion","GLOBAL",1)
Global("IS#EETParting","GLOBAL",2)~ THEN BEGIN is_eet_behind
  SAY @4100
  IF ~~ THEN REPLY @4101 DO ~SetGlobal("IS#I2Met","GLOBAL",1)~ GOTO is_eet_behind_taken
  IF ~~ THEN REPLY @4102 DO ~SetGlobal("IS#I2Met","GLOBAL",1)~ GOTO is_eet_behind_south
END

IF ~~ THEN BEGIN is_eet_behind_taken
  SAY @4103
  IF ~~ THEN GOTO is_eet_behind_south
END

IF ~~ THEN BEGIN is_eet_behind_south
  SAY @4104 = @1109
  IF ~!Global("IS#FlirtEnd","GLOBAL",1)~ THEN GOTO reunion_offer
  IF ~Global("IS#FlirtEnd","GLOBAL",1)~ THEN GOTO is_eet_sod_flirt
END

// --- Variant 3: with the party when SoD ended ---
IF WEIGHT #-1 ~Global("IS#I2Met","GLOBAL",0)
Global("IS#I2Reunion","GLOBAL",1)
Global("IS#EETParting","GLOBAL",3)~ THEN BEGIN is_eet_arrest
  SAY @4110
  IF ~~ THEN REPLY @4111 DO ~SetGlobal("IS#I2Met","GLOBAL",1)~ GOTO is_eet_arrest_taken
  IF ~~ THEN REPLY @4112 DO ~SetGlobal("IS#I2Met","GLOBAL",1)~ GOTO is_eet_arrest_south
END

IF ~~ THEN BEGIN is_eet_arrest_taken
  SAY @4113
  IF ~~ THEN GOTO is_eet_arrest_south
END

IF ~~ THEN BEGIN is_eet_arrest_south
  SAY @4114 = @1109
  IF ~!Global("IS#FlirtEnd","GLOBAL",1)~ THEN GOTO reunion_offer
  IF ~Global("IS#FlirtEnd","GLOBAL",1)~ THEN GOTO is_eet_sod_flirt
END

// Variants 2 and 3: the BG1 line before the join offer.
IF ~~ THEN BEGIN is_eet_sod_flirt
  SAY @4301
  IF ~~ THEN GOTO reunion_offer
END

END
