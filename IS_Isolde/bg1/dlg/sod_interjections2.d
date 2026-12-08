// Siege of Dragonspear: four more interjections in SoD scenes the party cannot
// miss, each spoken by Isolde and, if Elara Dawnshield (ED_Elara) is in the party
// and can talk, answered by Elara and Isolde again. Compiled by lib/sod.tpa with
// EVALUATE_BUFFER, after sod_interjections.d (IS#SoDI1-6). Text in
// tra/english/sod.tra (@886-@897).
//
// Her lines go into her SoD join file is_sod_join (IS#ISOLJ on BG:EE, IS#I2J
// on EET); Elara's lines are spoken from her own SoD join file
// is_elara_sod_join (ED#ELARJ on BG:EE, ED#E2J on EET; lib/platform.tpa).
// The variables is_sod_elara_7 to is_sod_elara_10 (used at the end of each chain
// below; they must not be written with percent signs in a comment, since the
// buffer is evaluated as a whole) hold the Elara part of each chain, which
// lib/sod.tpa sets only if ED#ELARB.DLG exists (without the mod the Elara join
// file may not either, and a chain naming it would not compile) and leaves
// empty otherwise. Elara's part is
// guarded by both being in the party and able to talk, so Isolde alone gives
// her one line, and Elara alone gives nothing here (Elara's own interjections,
// BDLIIA 9, BDBENCE 32 and 68, BDSTONEH 16, BDCAELAR 46 and BDHEPHER 16, are in
// her mod). Each plays once (IS#SoDI7-IS#SoDI10; IS#SoDI8B is the same scene's
// other state). The states are not any that either mod uses; they were read from
// the decompiled dialogues of BG:EE with SoD and of EET, the same numbers on
// both. Each is a scene the party reaches in every game: the speaker starts the
// dialogue himself (BDBENCE.BCS: bd_plot 200 in BD7100, 310 in BD3000, 480 in
// BD4300) or a cutscene does (BDCUT50: the Hells' bridge).

// 7. Bridgefort camp (bd7100), chapter 9: Corporal Duncan's briefing, that
//    Caelar's followers hold Boareskyr Bridge and have Bridgefort surrounded.
I_C_T ~BDBENCE~ 19 IS#SoDI7
  == ~%is_sod_join%~ IF ~InParty("IS#ISOL") IsValidForPartyDialogue("IS#ISOL")~ THEN @886
%is_sod_elara_7%END

// 8. Coalition camp (bd3000), chapter 10: Skie Silvershield has left the camp.
//    Corporal Duncan has two versions of the scene, with Corwin in the party
//    (33) and without (39); each sets IS#SoDI8 or IS#SoDI8B, and the scene
//    happens once, so only one of them plays.
I_C_T ~BDBENCE~ 33 IS#SoDI8
  == ~%is_sod_join%~ IF ~InParty("IS#ISOL") IsValidForPartyDialogue("IS#ISOL")~ THEN @889
%is_sod_elara_8%END
I_C_T ~BDBENCE~ 39 IS#SoDI8B
  == ~%is_sod_join%~ IF ~InParty("IS#ISOL") IsValidForPartyDialogue("IS#ISOL")~ THEN @889
%is_sod_elara_8%END

// 9. The vault of Dragonspear Castle (bd4300), chapter 11: the Fist at the
//    door, "Are you ready for the final battle?"
I_C_T ~BDBENCE~ 102 IS#SoDI9
  == ~%is_sod_join%~ IF ~InParty("IS#ISOL") IsValidForPartyDialogue("IS#ISOL")~ THEN @892
%is_sod_elara_9%END

// 10. The bridge in the Nine Hells (bd4500), chapter 12: Caelar, after Hephernaan
//     is unmasked: "I cannot stop now." (BDCUT50 starts the talk.)
I_C_T ~BDCAELAR~ 53 IS#SoDI10
  == ~%is_sod_join%~ IF ~InParty("IS#ISOL") IsValidForPartyDialogue("IS#ISOL")~ THEN @895
%is_sod_elara_10%END
