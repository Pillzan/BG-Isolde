// Isolde's interjections into vanilla conversations.
//
// INTERJECT_COPY_TRANS (I_C_T) inserts her line after the given state and
// copies that state's original transitions, so the vanilla conversation
// continues unchanged. Each fires once (WeiDU sets the named global) and only
// while she is in the party and able to talk. The state numbers are the ones
// Elara Dawnshield's mod checked against the decompiled BG:EE dialogues; both
// mods can interject into the same state.

// Bassilus speaks to his undead "family".
I_C_T ~BASSIL~ 2 IS#IBassilus
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL")~ THEN @600
END

// Brage solves the riddle and realises what he has done.
I_C_T ~BRAGE~ 2 IS#IBrage
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL")~ THEN @610
END
