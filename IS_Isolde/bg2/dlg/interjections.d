// Isolde's interjections into vanilla SoA conversations: eight at moments
// about death and undeath (IS#I2I1-8) and ten on main-plot moments (IS#I2I9-18,
// at the end of this file). Text: bg2_interjections.tra.
//
// INTERJECT_COPY_TRANS (I_C_T) inserts her line after the given state and
// copies that state's original transitions, so the vanilla conversation
// continues unchanged, including any vanilla or other mod's interjection
// that hangs off the same state. Her lines become states of IS#I2J (her
// joined dialogue); the vanilla state only gains one transition into them.
// Each fires once (WeiDU sets the named global IS#I2I1-18) and only while she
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
