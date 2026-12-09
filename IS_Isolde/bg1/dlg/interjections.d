// Isolde's interjections into vanilla conversations.
//
// INTERJECT_COPY_TRANS (I_C_T) inserts her line after the given state and
// copies that state's original transitions, so the vanilla conversation
// continues unchanged. The copies run their actions from her line, so a state
// whose actions belong to the speaker is left alone (see DELTAN2). Each fires
// once (WeiDU sets the named global) and only
// while she is in the party and able to talk, and only in BG1 (chapter below 8
// and SOD_fromimport 0: on EET the party can return to these dialogues later,
// but they close after chapter 7). The state numbers are the ones
// Elara Dawnshield's mod checked against the decompiled BG:EE dialogues, or
// were checked the same way for this mod; both mods can interject into the
// same state.
//
// INTERJECT_COPY_TRANS2 (I_C_T2) keeps the copied actions with the speaker: he
// runs them on the way into her line. It moves only the first transition's
// actions, so it fits only states whose transitions all run the same actions;
// tools/tests/ict-actions-check.py checks that no line of hers runs Enemy(),
// Attack(), EscapeArea(), DestroySelf(), LeaveParty() or a LOCALS variable.

// Bassilus speaks to his undead "family".
I_C_T ~%is_dlg_BASSIL%~ 2 IS#IBassilus
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @600
END

// Brage solves the riddle and realises what he has done.
I_C_T ~%is_dlg_BRAGE%~ 2 IS#IBrage
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @610
END

// Mulahey, the kobold shaman behind the Nashkel mines, yields. Plain I_C_T:
// the two replies set CDMulahey to different values, which I_C_T2 would merge;
// the actions set an area and a global variable, harmless whoever runs them.
I_C_T ~%is_dlg_MULAHE%~ 3 IS#IMulahey
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @620
END

// Korax, the talking ghoul (area AR3500), asks to be
// friends. Not a plain I_C_T: KORAX state 0 is the player's choice, and its
// replies run Enemy() and EscapeArea() (decompiled; Elara's wave 1 skipped it
// for the same reason). I_C_T copies those replies with their actions into her
// state, so she would run them: Enemy() on Isolde, or EscapeArea() sending her
// away. KORAX states 1, 2 and 3 all run actions on Korax himself (Enemy(),
// EscapeArea(), and a timer, ChangeEnemyAlly and CHARM_KORAX), and AR3500 has no
// other ghoul or undead with a dialogue, so there is no safer state to hook.
// Instead the same hook is built by hand: a transition added at the bottom of
// KORAX 0 (where I_C_T adds its own, so chaining with other mods works the
// same) sends the party to her state, which shows the same three replies
// without any action and sends them to KORAX 1, 2 and 3. The reply strrefs are
// read from KORAX.DLG in lib/bg1.tpa (they differ: BG:EE #4634.., EET
// #204634..). KORAX 1-3 run the same actions on Korax, so the outcome of each
// reply is unchanged. tools/tests/chapter-gate.sh (gate_korax) checks this.
APPEND ~IS#ISOLJ~
IF ~~ THEN BEGIN IS#IKoraxLine
  SAY @630
  IF ~~ THEN REPLY #%is_korax_r1% EXTERN ~%is_dlg_KORAX%~ 1
  IF ~~ THEN REPLY #%is_korax_r2% EXTERN ~%is_dlg_KORAX%~ 2
  IF ~~ THEN REPLY #%is_korax_r3% EXTERN ~%is_dlg_KORAX%~ 3
END
END

EXTEND_BOTTOM ~%is_dlg_KORAX%~ 0
  IF ~Global("IS#IKorax","GLOBAL",0) IsValidForPartyDialogue("IS#ISOL") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN DO ~SetGlobal("IS#IKorax","GLOBAL",1)~ EXTERN ~IS#ISOLJ~ IS#IKoraxLine
END

// The ghost of Ulcaster asks for his school's lost tomes.
I_C_T ~%is_dlg_ULCAST%~ 4 IS#IUlcaster
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @640
END

// Davaeorn promises to bury the party in the Cloakwood mines. I_C_T2: the
// transition runs Enemy(), which must stay with Davaeorn.
I_C_T2 ~%is_dlg_DAVAEO%~ 0 IS#IDavaeorn
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @650
END

// Neb boasts of murdering children.
I_C_T ~%is_dlg_NEB%~ 2 IS#INeb
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @660
END

// Sarevok: "I'll kill you, just as I killed Gorion."
I_C_T ~%is_dlg_SAREVO%~ 11 IS#ISarevok
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @670
END

// Nimbul, the hired assassin, announces himself as Death.
// No actions on the transitions: plain I_C_T.
I_C_T ~%is_dlg_NIMBUL%~ 0 IS#INimbul
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @4600
END

// Winski Perorate on how he tutored Sarevok.
// No actions on the transitions: plain I_C_T.
I_C_T ~%is_dlg_WINSKI%~ 1 IS#IWinski
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @4610
END

// The false Gorion in the Candlekeep catacombs (ELMINS4 leads here). Its one
// transition passes on to TETHTO3 and has no action: plain I_C_T.
I_C_T ~%is_dlg_GORION3%~ 0 IS#IGorion
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @4620
END

// Angelo sits in judgement (FLAMC7 leads here). The replies of this state have
// no actions (the executions belong to later states): plain I_C_T.
I_C_T ~%is_dlg_ANGELO%~ 0 IS#IAngelo
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @4630
END

// Ender Sai, the prisoner in the bandit camp.
// No actions on the transitions: plain I_C_T.
I_C_T ~%is_dlg_ENDER%~ 0 IS#IEnder
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @4640
END

// Cythandria declares her devotion to Sarevok.
// No actions on the transitions: plain I_C_T.
I_C_T ~%is_dlg_CYTHAN%~ 1 IS#ICythan
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @4650
END

// Prism, carving his masterpiece in the emerald-eyed rock.
// No actions on the transitions: plain I_C_T.
I_C_T ~%is_dlg_PRISM%~ 0 IS#IPrism
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @4660
END

// Duke Eltan, safe in the Harbor Master's building. State 1's only action sets
// the global EltanMove, which is harmless whoever runs it: plain I_C_T.
// Not state 0 (the rescue): its transitions give the party items and then
// DestroySelf() at once, which risks cutting her line and the journal entry.
I_C_T ~%is_dlg_DELTAN2%~ 1 IS#IEltan
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @4670
END

// Side quests (@4680-@4699). Neither hook is Elara's or Evelyn's.

// Arkion, the necromancer of Baldur's Gate, pays for the body from the sewers
// ("A Corpse for Arkion"). I_C_T2: the transition takes the corpse, gives the
// gold and experience and writes the journal, which stay with Arkion. State 4
// is the same payment for more than one body; states 3 and 4 are the two
// ways the quest resolves, each with its own once-global.
I_C_T2 ~%is_dlg_ARKION%~ 3 IS#IArkion
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @4680 = @4681
END

I_C_T2 ~%is_dlg_ARKION%~ 4 IS#IArkion4
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @4680 = @4681
END

// Mutamin, the gnome with the basilisks and the petrified travellers. State 0
// is his greeting; its replies have no actions (the Enemy() is in state 1):
// plain I_C_T.
I_C_T ~%is_dlg_MUTAMI%~ 0 IS#IMutamin
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @4690 = @4691
END
