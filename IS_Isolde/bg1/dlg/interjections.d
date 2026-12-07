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

// Bassilus speaks to his undead "family".
I_C_T ~%is_dlg_BASSIL%~ 2 IS#IBassilus
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @600
END

// Brage solves the riddle and realises what he has done.
I_C_T ~%is_dlg_BRAGE%~ 2 IS#IBrage
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @610
END

// Mulahey, the kobold shaman behind the Nashkel mines, yields.
I_C_T ~%is_dlg_MULAHE%~ 3 IS#IMulahey
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @620
END

// Korax, the talking ghoul in the catacombs, asks to be friends.
I_C_T ~%is_dlg_KORAX%~ 0 IS#IKorax
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @630
END

// The ghost of Ulcaster asks for his school's lost tomes.
I_C_T ~%is_dlg_ULCAST%~ 4 IS#IUlcaster
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @640
END

// Davaeorn promises to bury the party in the Cloakwood mines.
I_C_T ~%is_dlg_DAVAEO%~ 0 IS#IDavaeorn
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
