// Isolde's interjections into vanilla SoA conversations, at moments about
// death and undeath. Text: bg2_interjections.tra.
//
// INTERJECT_COPY_TRANS (I_C_T) inserts her line after the given state and
// copies that state's original transitions, so the vanilla conversation
// continues unchanged, including any vanilla or other mod's interjection
// that hangs off the same state. Her lines become states of IS#I2J (her
// joined dialogue); the vanilla state only gains one transition into them.
// Each fires once (WeiDU sets the named global IS#I2I1-8) and only while she
// is in the party and able to talk. All are from Chapter 2 onward, where she
// can be in the party. State numbers were checked against the decompiled
// BG2:EE dialogues. Elara Dawnshield (ED_Elara) uses BODHI 0, GAELAN 26,
// ARAN 1, PPIRENI2 35, HENDAK 14, MARIA 5, HPRELATE 4 and PPSAEM2 0, none of
// which is used here.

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
