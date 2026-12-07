// Siege of Dragonspear: Isolde's interjections in SoD scenes the party cannot
// miss. Compiled by lib/sod.tpa with EVALUATE_BUFFER. Her lines go into her
// SoD join file %is_sod_join% (BDDIALOG.2DA row): IS#ISOLJ on BG:EE, IS#I2J on
// EET (lib/eet.tpa explains why). Text in tra/english/sod.tra (@880-@885).
//
// INTERJECT_COPY_TRANS inserts her line after the state and copies the state's
// transitions, so the scene goes on unchanged; on a state with replies, she
// speaks before the player answers. Each plays once (IS#SoDI1-IS#SoDI6) and only
// while she is in the party and can talk. The scenes are not the ones Elara
// interjects into (BDLIIA 9, BDBENCE 32 and 68, BDSTONEH 16, BDCAELAR 46,
// BDHEPHER 16); where both mods speak in one dialogue file they use different
// states. State numbers were read from the decompiled dialogues of BG:EE with
// SoD and of EET; they are the same on both.

// 1. Ducal Palace (bd0103), chapter 7: after the assassins' attack Liia Jannath
//    says the blades were coated with a mystic poison, but that she believes
//    she can save Imoen. Both ways through the opening lead here.
I_C_T ~BDLIIA~ 2 IS#SoDI1
  == ~%is_sod_join%~ IF ~InParty("IS#ISOL") IsValidForPartyDialogue("IS#ISOL")~ THEN @880
END

// 2. The parley with Caelar at the Winding Water (bd1000), chapter 8: she tells
//    of the Dragonspear dead who are taken to the Nine Hells and cannot die.
//    Almost every answer in the talk comes through this state.
I_C_T ~BDCAELAR~ 26 IS#SoDI2
  == ~%is_sod_join%~ IF ~InParty("IS#ISOL") IsValidForPartyDialogue("IS#ISOL")~ THEN @881
END

// 3. The coalition camp (bd3000), chapter 9: Corporal Duncan announces that the
//    crusade attacks and the northern edge of the camp is on fire.
I_C_T ~BDBENCE~ 55 IS#SoDI3
  == ~%is_sod_join%~ IF ~InParty("IS#ISOL") IsValidForPartyDialogue("IS#ISOL")~ THEN @882
END

// 4. Dragonspear's vault (bd4300), chapters 11-12: Caelar greets the party at
//    the end of her long journey ("all of them worthwhile").
I_C_T ~BDCAELAR~ 50 IS#SoDI4
  == ~%is_sod_join%~ IF ~InParty("IS#ISOL") IsValidForPartyDialogue("IS#ISOL")~ THEN @883
END

// 5. Avernus (bd4700): Hephernaan reveals the secret of Caelar's crusade, her
//    uncle Aun Argent, who gave himself to Belhifet in her place. Reached from
//    every answer to Belhifet's arrival.
I_C_T ~BDHEPHER~ 19 IS#SoDI5
  == ~%is_sod_join%~ IF ~InParty("IS#ISOL") IsValidForPartyDialogue("IS#ISOL")~ THEN @884
END

// 6. Skie's death: Corporal Duncan comes upon the hero over her body. State 6
//    opens his accusation, before the player answers (Elara's line is at the
//    arrest itself, state 68).
I_C_T ~BDBENCE~ 6 IS#SoDI6
  == ~%is_sod_join%~ IF ~InParty("IS#ISOL") IsValidForPartyDialogue("IS#ISOL")~ THEN @885
END
