// Isolde's interjections into vanilla SoA conversations: eight at moments
// about death and undeath (IS#I2I1-8), ten on main-plot moments (IS#I2I9-18)
// and eleven on side moments (IS#I2I19-29), both at the end of this file.
// Text: bg2_interjections.tra.
//
// INTERJECT_COPY_TRANS (I_C_T) inserts her line after the given state and
// copies that state's original transitions, so the vanilla conversation
// continues unchanged, including any vanilla or other mod's interjection
// that hangs off the same state. Her lines become states of IS#I2J (her
// joined dialogue); the vanilla state only gains one transition into them.
// Each fires once (WeiDU sets the named global IS#I2I1-29) and only while she
// is in the party and able to talk. All are from Chapter 2 onward, where she
// can be in the party. State numbers were checked against the decompiled
// BG2:EE dialogues. Elara Dawnshield (ED_Elara) uses BODHI 0, GAELAN 26,
// ARAN 1, PPIRENI2 35, HENDAK 14, MARIA 5, HPRELATE 4 and PPSAEM2 0, none of
// which is used here (GAELAN, ARAN, BODHI and PPIRENI2 are shared files, never
// shared states, so no I_C_T chains onto Elara's).

// 1. BODHI 6: Bodhi's first offer in the Graveyard District: she will find
//    Imoen for 15,000 gold ("I would offer an alternative..."). Vanilla's
//    companions react through the state's own transitions, which are copied.
I_C_T ~BODHI~ 6 IS#I2I1
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @3900
END

// 2. GAAL 6: the Unseeing Eye's high priest: the faithless are "offered to the
//    Pit of the Faithless".
I_C_T ~GAAL~ 6 IS#I2I2
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @3910
END

// 3. PPIRENI2 33: Irenicus at Spellhold, facing the party and the freed
//    inmates: "I have the souls of both you and Imoen, and they have healed
//    Bodhi and myself." (Elara's interjection is at 35.)
I_C_T ~PPIRENI2~ 33 IS#I2I3
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @3920
END

// 4. LASSAL 3: Lassal, Bodhi's vampire, at the docks, tells Mook she will
//    come with him regardless ("Their death as written in the stars shall be
//    fulfilled tonight"), before Mook answers.
I_C_T ~LASSAL~ 3 IS#I2I4
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @3930
END

// 5. BODHI2 0: the raid on Bodhi's lair beneath the Graveyard District, for
//    the Shadow Thieves ("I had hoped it would not come to this").
I_C_T ~BODHI2~ 0 IS#I2I5
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @3940
END

// 6. KAMIR 8: Kamir, paladin of Helm, at his son's grave in the Graveyard
//    District: Stefan was slain while he was away on duty.
I_C_T ~KAMIR~ 8 IS#I2I6
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @3950
END

// 7. BHCRYPT 0: the Crypt King in his tomb in the Graveyard District
//    (AR0806, behind Door0806 in AR0800; his class script SHOUTDL2 starts
//    the talk when he sees the party): "You too will die for disturbing my
//    rest." He turns hostile at once (Enemy() EXIT, copied).
I_C_T ~BHCRYPT~ 0 IS#I2I7
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @3960
END

// 8. HLKANG 0: Kangaxx, his golden skull restored, rises as a demilich
//    ("Death shall rain upon the planes"), before he attacks.
I_C_T ~HLKANG~ 0 IS#I2I8
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @3970
END

// --- Main-plot moments (IS#I2I9-18; tra @8200-@8290, one line each) ---------
// Every state below was checked in the decompiled BG2:EE dialogue: all of its
// transitions are plain GOTO / EXTERN / player replies with no action (no
// Enemy(), EscapeArea(), ActionOverride, items, journal entries or cutscenes),
// so the copies in her state carry nothing that could misfire on her.
// tools/tests/soa-ict-gate.py asserts this on the installed game. The lines
// hold at any IS#Arc stage and at either romance state, and assume nothing
// about a quest outcome. She cannot be in Irenicus's dungeon (she joins in
// Chapter 2), and in Spellhold's capture scene (PPIRENI2 0-30) the player is
// alone, so neither is hooked; the arrival at Spellhold is.

// 9. GAELAN 24: Gaelan Bayle: the help "requires my friends to cross the Cowled
//    Wizards" (replies GOTO 25-27, no actions; his 20,000 gold is at 26, which
//    Elara uses).
I_C_T ~GAELAN~ 24 IS#I2I9
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8200
END

// 10. ARAN 12: Aran Linvail sends the party to the tombs beneath the Graveyard
//     District (her own district; GOTO 25).
I_C_T ~ARAN~ 12 IS#I2I10
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8210
END

// 11. PPIRENI1 2: Spellhold, Irenicus meets the party at the gate:
//     "you have been observed since you arrived on the isle" (GOTO 3).
I_C_T ~PPIRENI1~ 2 IS#I2I11
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8220
END

// 12. PPSAEM 9: Saemon on the voyage to Spellhold: squalls, reefs, pirates
//     (EXTERN PPBODHI3 8). Bodhi is aboard and in the scene; her line says so.
I_C_T ~PPSAEM~ 9 IS#I2I12
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8230
END

// 13. PPIRENI1 10: the tour of Spellhold: "young Dili ... was cast from her
//     family for her talents" (GOTO 11; state 11 externs into PPDILI).
I_C_T ~PPIRENI1~ 10 IS#I2I13
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8240
END

// 14. UDSILVER 10: Adalon, the silver dragon: "My charge is the elven ruins
//     above" (three replies, GOTO 11, no actions).
I_C_T ~UDSILVER~ 10 IS#I2I14
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8250
END

// 15. UDPHAE01 13: Phaere in Ust Natha: "Amongst the drow, only the strong
//     survive" (four replies, one only for a male player, GOTO 14-20, no
//     actions).
I_C_T ~UDPHAE01~ 13 IS#I2I15
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8260
END

// 16. UDARDUL 10: Matron Ardulace wants the blood of one of "the neighbor
//     races" (GOTO 11).
I_C_T ~UDARDUL~ 10 IS#I2I16
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8270
END

// 17. SUELHAN 3: Elhan in besieged Suldanessellar: the city's people must be
//     kept safe first (GOTO 4).
I_C_T ~SUELHAN~ 3 IS#I2I17
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8280
END

// 18. SUELLE 20: Queen Ellesime's image: Irenicus is drawing power from the
//     Tree of Life (one reply, GOTO 2, no action).
I_C_T ~SUELLE~ 20 IS#I2I18
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8290
END

// --- Side-quest moments (IS#I2I19-29; tra @8350-@8450, one line each) --------
// Same rule as above: each state was decompiled from BG2:EE (DIALOG.BIF) and
// every transition in it is a plain GOTO / EXTERN / player reply, so nothing
// in the copies can run Enemy(), EscapeArea(), ActionOverride, an item give, a
// journal entry or a cutscene. soa-ict-gate.py asserts the same on the
// installed game. None of these states is hooked by Elara Dawnshield (she
// hooks ARAN 1, BODHI 0, GAELAN 26, HENDAK 14, HPRELATE 4, MARIA 5, PPIRENI2 35
// and PPSAEM2 0), so no I_C_T chains and eet-checks needs no change. The lines
// hold at any IS#Arc stage and either romance state, and assume nothing about
// Aldren's fate, her quest outcome, Nalia, Anomen or Keldorn.

// 19. UHMAY01 12: Imnesvale (the Umar Hills): after "bodies found with the skins
//     inside out", the mayor says the ranger Merella has vanished (GOTO 134).
I_C_T ~UHMAY01~ 12 IS#I2I19
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8350
END

// 20. SHAGHO02 7: the ruined Temple of Amaunator in the Umar Hills: the ghost
//     guardians say the shade wolves defile their prophetess's bones
//     (EXTERN SHAGHO01 8, no action).
I_C_T ~SHAGHO02~ 7 IS#I2I20
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8360
END

// 21. KPCAPT01 7: Captain Arat outside the de'Arnise keep: "As would Lord
//     de'Arnise... if he still lives within" (three replies GOTO 1/8/47). Holds
//     whether or not Nalia is in the party; it does not say who is in the group.
I_C_T ~KPCAPT01~ 7 IS#I2I21
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8370
END

// 22. FUAGNON 6: the de'Arnise funeral, Agnon: bury him "under a calm tree, not
//     monuments" (GOTO 7). State 0 is the Nalia branch and is not hooked.
I_C_T ~FUAGNON~ 6 IS#I2I22
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8380
END

// 23. INSPECT 9: the Bridge District murders: the inspector says the killer
//     takes paupers in the alleys where they sleep (three replies GOTO 10-12).
I_C_T ~INSPECT~ 9 IS#I2I23
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8390
END

// 24. TRSKIN01 1: Trademeet, Raissa (a woman), reached from state 17 before the
//     restoration spell (Restored is still 0): "Peeled my skin from my
//     bones and... now I've put it back" (two replies GOTO 2/3).
I_C_T ~TRSKIN01~ 1 IS#I2I24
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8400
END

// 25. FIRKRA01 5: Lord Firkraag's offer of 10,000 gold for the Windspear Hills
//     (three replies GOTO 6/7/8).
I_C_T ~FIRKRA01~ 5 IS#I2I25
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8410
END

// 26. SAHKNG01 36: the Sahuagin king asks the party for the rebel leader's heart
//     (GOTO 37 or EXTERN JANJ 163 / NALIAJ 279 / IMOEN2J 21 on their triggers;
//     no action in any of them).
I_C_T ~SAHKNG01~ 36 IS#I2I26
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8420
END

// 27. LESTER 1: the Graveyard District: Lester's ghost complains of his cheap
//     funeral (GOTO 2). Not her own quest's tomb or Bodhi's vampires.
I_C_T ~LESTER~ 1 IS#I2I27
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8430
END

// 28. SCSAIN 3: the Temple of Lathander: Dawnbringer Sain wants the beauty of
//     dawn "in every nook and cranny" (two replies GOTO 4). Says nothing about
//     her quest's Dawnmaster, who may never have been asked.
I_C_T ~SCSAIN~ 3 IS#I2I28
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8440
END

// 29. HMELVIN 4: the Order of the Radiant Heart: squire Melvin says he was
//     "cleanin' fish" a week ago (replies GOTO 5/5/1). Nothing about knighthood.
//     (State 2, his greeting, comes before the fish line.)
I_C_T ~HMELVIN~ 4 IS#I2I29
  == ~IS#I2J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8450
END
