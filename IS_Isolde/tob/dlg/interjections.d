// Isolde's interjections into vanilla Throne of Bhaal conversations: ten moments
// of the main plot (IS#I25I1-10). Text: tob_interjections.tra, @8800-@8890, one
// line each (interjection N uses @8800 + 10*(N-1)).
//
// INTERJECT_COPY_TRANS (I_C_T) inserts her line after the given state and
// copies that state's original transitions, so the vanilla conversation
// continues unchanged. Her lines become states of IS#I25J (her ToB joined
// dialogue, created by IS#I25.d, which lib/tob.tpa compiles first; on EET,
// EET_end later merges it into IS#I2J and remaps every EXTERN). The vanilla
// state only gains one transition into hers. Each fires once (WeiDU sets the
// named global IS#I25I1-10) and only while she is in the party and able to
// talk (IsValidForPartyDialogue on her script name, %is_dv%: IS#I2 on BG2:EE,
// IS#ISOL on EET).
//
// Every state below was decompiled from BG2:EE (DIALOG.BIF) and checked: all of
// its transitions are plain GOTO / EXTERN / player replies with no action (no
// Enemy(), EscapeArea(), ActionOverride, item gives, journal entries,
// StartCutScene or SetGlobal), so the copies in her state can never run
// anything on her. tools/tests/tob-ict-gate.py asserts this on the installed
// game. The unsafe neighbours were left alone, for example GROMNIR 6-7
// (cutscene, Enemy(), journal), YAGA01 1/3/5 (SetGlobal, EscapeArea()), SENDAI
// 14-16 (cutscenes, journal, Kill), ABAZIGAL 2 (Enemy()), BALTH 25 (Enemy(),
// journal), FINSOL01 3 (cutscene), FINMEL01 0 (SetGlobal) and 2-3 (Enemy()),
// ILLASERA 8 (Enemy()). Elara Dawnshield
// (ED_Elara) hooks none of these dialogues, so no I_C_T chains.
//
// The lines hold at any IS#Arc stage, any romance state and any quest outcome:
// they say nothing about Aldren, her nightly count of the party, or whether she
// has put it down (stage 6, tob/dlg/arc.d).
//
// Staging notes (cutscene scripts of BG2:EE decompiled and traced): the Solar's
// "education" visits (CUT217A, CUT235A) set Player2-6 to SEQ_SLEEP, and the whole
// Melissan scene (CUT243A: Player2-6 PlayDeadInterruptible until CUT243E/F wake
// them with SEQ_AWAKE; SOLAR 59-67, MELISS01) is the PC's private vision with the
// companions lying down. None of those states is hooked. At the Throne
// (CUT233B/D start FINMEL01, CUT233G starts FINSOL01) the party is jumped to
// standing points facing north with no PlayDead or sleep sequence, and the vanilla
// FINSOL01 itself has companion branches (state 27), so FINMEL01 1 and FINSOL01 15
// are spoken with her standing there. Balthazar's talk (BALTH) starts from his
// script in Amkethran, not from a cutscene.

// 1. GROMNIR 4: Saradush, Gromnir's keep: he will "never meet with this
//    Bhaalspawn", Melissan wants Bhaalspawn turned against Bhaalspawn
//    (EXTERN SARMEL01 33).
I_C_T ~GROMNIR~ 4 IS#I25I1
  == ~IS#I25J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8800
END

// 2. SARMEL01 64: Melissan, after Saradush has fallen to Yaga-Shura: "everyone
//    I tried to protect for so long, all dead" (four player replies, GOTO
//    67/66/66/65, no actions). Reached only after the city's destruction.
I_C_T ~SARMEL01~ 64 IS#I25I2
  == ~IS#I25J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8810
END

// 3. YAGA01 2: the siege camp, Yaga-Shura with his heart already quenched
//    (YagaShuraHeart 1, set after Nyalee put it out): "here you are! Ha ha"
//    (GOTO 3; the SetGlobal is in state 3, not copied).
I_C_T ~YAGA01~ 2 IS#I25I3
  == ~IS#I25J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8820
END

// 4. SENDAI 13: Sendai in her enclave: her army "falling helplessly before your
//    might", "you would have made a great ally" (GOTO 14; the cutscene is in
//    state 14, not copied).
I_C_T ~SENDAI~ 13 IS#I25I4
  == ~IS#I25J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8830
END

// 5. ABAZIGAL 1: Abazigal in his enclave: "Only a dragon is worthy of
//    containing the Lord of Murder's immortal essence" (three player replies,
//    GOTO 2; the Enemy() is in state 2, not copied).
I_C_T ~ABAZIGAL~ 1 IS#I25I5
  == ~IS#I25J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8840
END

// 6. BALTH 29: Balthazar in the monastery: "our mere presence brings death...
//    we are slaves to our father's tainted blood" (GOTO 30).
I_C_T ~BALTH~ 29 IS#I25I6
  == ~IS#I25J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8850
END

// 7. BALTH 20: Balthazar: "Melissan is the puppet master pulling your strings
//    in this staged production" (two player replies, GOTO 21, no actions). Her
//    reveal as the players first hear it; same talk as hook 6, a few exchanges
//    earlier.
I_C_T ~BALTH~ 20 IS#I25I7
  == ~IS#I25J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8860
END

// 8. FINSOL01 15: the Solar at the Throne after Melissan's fall: "You... would be
//    made a mortal... free to continue your life with a destiny of your own
//    choosing" (one player reply, GOTO 16, no actions).
I_C_T ~FINSOL01~ 15 IS#I25I8
  == ~IS#I25J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8870
END

// 9. FINMEL01 1: Melissan (Amelyssan) at the Throne of Bhaal: "this place is
//    mine to rule as I wish" (six player replies, GOTO 2/3/4; Enemy() is in
//    states 2 and 3, SetGlobal in state 0, none copied).
I_C_T ~FINMEL01~ 1 IS#I25I9
  == ~IS#I25J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8880
END

// 10. ILLASERA 6: the first of the Five the party meets, in the elven forest:
//     "I have been chosen to perform this deed. You cannot resist us." (four
//     player replies, GOTO 8; the Enemy() is in state 8, not copied).
I_C_T ~ILLASERA~ 6 IS#I25I10
  == ~IS#I25J~ IF ~IsValidForPartyDialogue("%is_dv%")~ THEN @8890
END
