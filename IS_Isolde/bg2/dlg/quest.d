// "The Unquiet Dead", Isolde's personal quest in Shadows of Amn. Compiled
// after IS#I2.d and friendship.d (IS#I2J must exist) with EVALUATE_BUFFER
// (%is_bg2_talk_delay% from lib/config.tpa). Text: bg2_quest.tra.
//
// Creates IS#ALDR (Father Aldren) and IS#NECR (Hollis Venn, the necromancer),
// appends the clue, reconciliation and aftermath talks to IS#I2J, and adds one
// reply (plus new states) to the Dawnmaster of Lathander (DAWNMAS); no vanilla
// state is changed.
//
// Globals:
//   IS#I2Clue     the clue talks: 1 talk 1 ready, 2 heard, 3 talk 2 (in AR0800)
//                 ready, 4 heard. Readied by IS#I2.BCS like any talk track.
//   IS#I2Quest    0 none, 1 clues heard, 2 crypt located, 3 Aldren met,
//                 10 Rest, 11 Mortality pending, 12 Mortality done, 13 Acceptance
//   IS#I2Wish     1 Rest, 2 Mortality: fixed when IS#I2Quest becomes 3, from
//                 IS#WishRest and IS#WishLife (the higher wins, ties go to Rest)
//   IS#I2Against  1 if the outcome went against her wish: Rest with wish 2,
//                 Mortality with wish 1, and Acceptance always
//   IS#Faith      1 Jergal (Rest), 2 Kelemvor (Mortality, set at the temple),
//                 3 doubt (Acceptance)
//   IS#I2Rested   0 when an outcome or a cold reconciliation answer is given;
//                 1 after the next rest (IS#I2.BCS and the dream script IS#I2D)
//   IS#I2Recon    reconciliation: 1 ready, 2 waiting after a cold answer,
//                 3 reconciled. Only IS#I2.BCS makes it 1.
//   IS#I2RomFreeze set by IS#I2.BCS (never here) while IS#I2Against 1, the
//                 romance is active and no reconciliation has happened; the
//                 warm reconciliation answers clear it.
//   IS#I2After    aftermath talks: even = waiting, odd = ready (1,3,5), 6 = done
//   IS#I2Crypt    1 once IS#I2.BCS has created Aldren, Venn and the undead
//                 in the crypt (AR0807)
//
// Every talk that ends here restarts IS#I2TalkTimer, so no other talk follows
// at once. The outcomes swap Final Mercy +1 for +3: TakePartyItem and
// DestroyItem remove IS#MERC2 wherever it is in the party (the speaker takes
// it, then destroys it), GiveItemCreate gives IS#MERC3 to Isolde.
//
// Nothing here makes Isolde leave the party. Aldren and Venn start their own
// dialogues (bg2/baf/aldr.baf, bg2/baf/necr.baf); Aldren waits while Isolde
// is not in the party or cannot talk.

// =============================================================================
// Clues (IS#I2J). Talk 1 anywhere in Athkatla's exteriors, talk 2 in the
// Graveyard District (AR0800); both readied by IS#I2.BCS.
// =============================================================================
APPEND ~IS#I2J~

IF ~Global("IS#I2Clue","GLOBAL",1)~ THEN BEGIN is_c1
  SAY @1720
  IF ~~ THEN REPLY @1721 DO ~SetGlobal("IS#I2Clue","GLOBAL",2) SetGlobal("IS#I2Quest","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_c1_a
  IF ~~ THEN REPLY @1722 DO ~SetGlobal("IS#I2Clue","GLOBAL",2) SetGlobal("IS#I2Quest","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_c1_b
  IF ~~ THEN REPLY @1723 DO ~SetGlobal("IS#I2Clue","GLOBAL",2) SetGlobal("IS#I2Quest","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_c1_c
END

IF ~~ THEN BEGIN is_c1_a
  SAY @1724 = @1727
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_c1_b
  SAY @1725 = @1727
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_c1_c
  SAY @1726 = @1727
  IF ~~ THEN EXIT
END

IF ~Global("IS#I2Clue","GLOBAL",3)~ THEN BEGIN is_c2
  SAY @1730
  IF ~~ THEN REPLY @1731 DO ~SetGlobal("IS#I2Clue","GLOBAL",4) SetGlobal("IS#I2Quest","GLOBAL",2) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ UNSOLVED_JOURNAL @1705 GOTO is_c2_a
  IF ~~ THEN REPLY @1732 DO ~SetGlobal("IS#I2Clue","GLOBAL",4) SetGlobal("IS#I2Quest","GLOBAL",2) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ UNSOLVED_JOURNAL @1705 GOTO is_c2_b
  IF ~~ THEN REPLY @1733 DO ~SetGlobal("IS#I2Clue","GLOBAL",4) SetGlobal("IS#I2Quest","GLOBAL",2) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ UNSOLVED_JOURNAL @1705 GOTO is_c2_c
END

IF ~~ THEN BEGIN is_c2_a
  SAY @1734 = @1737
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_c2_b
  SAY @1735 = @1737
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_c2_c
  SAY @1736 = @1737
  IF ~~ THEN EXIT
END

END // APPEND IS#I2J

// =============================================================================
// Hollis Venn, the necromancer (IS#NECR). Created in the crypt with Aldren;
// opens this talk himself when he sees the party (bg2/baf/necr.baf).
// The player fights him or lets him go (he walks out of the area). Once that
// is decided (IS#NecrDone, his LOCALS) a click only gets a parting word.
// =============================================================================
BEGIN ~IS#NECR~

CHAIN IF ~Global("IS#NecrDone","LOCALS",0)
IsValidForPartyDialogue("%is_dv%")~ THEN ~IS#NECR~ is_n1
  @1740
  == ~IS#I2J~ @1741
  == ~IS#NECR~ @1742
  == ~IS#I2J~ @1743
END
  IF ~~ THEN REPLY @1744 EXTERN ~IS#NECR~ is_n_fight
  IF ~~ THEN REPLY @1745 EXTERN ~IS#NECR~ is_n_spare
  IF ~~ THEN REPLY @1746 EXTERN ~IS#I2J~ is_n_hers

APPEND ~IS#NECR~

// Isolde cannot talk (asleep, held, out of sight): no talk, only the fight.
IF ~Global("IS#NecrDone","LOCALS",0)
!IsValidForPartyDialogue("%is_dv%")~ THEN BEGIN is_n_alone
  SAY @1751
  IF ~~ THEN DO ~SetGlobal("IS#NecrDone","LOCALS",1) Enemy()~ EXIT
END

IF ~~ THEN BEGIN is_n_fight
  SAY @1747
  IF ~~ THEN DO ~SetGlobal("IS#NecrDone","LOCALS",1) Enemy()~ EXIT
END

IF ~Global("IS#NecrDone","LOCALS",1)~ THEN BEGIN is_n_done
  SAY @1748
  IF ~~ THEN EXIT
END

END // APPEND IS#NECR

// The last line is Isolde's, so her state's transition sends Venn away.
CHAIN ~IS#NECR~ is_n_spare
  @1748
  == ~IS#I2J~ @1749
END
  IF ~~ THEN DO ~ActionOverride("IS#NECR",SetGlobal("IS#NecrDone","LOCALS",1))
ActionOverride("IS#NECR",EscapeArea())~ EXIT

APPEND ~IS#I2J~

IF ~~ THEN BEGIN is_n_hers
  SAY @1750
  IF ~~ THEN EXTERN ~IS#NECR~ is_n_fight
END

END // APPEND IS#I2J

// =============================================================================
// Father Aldren (IS#ALDR). Opens the meeting himself when the party is in
// sight, no enemy is, and Isolde can talk (bg2/baf/aldr.baf).
// =============================================================================
BEGIN ~IS#ALDR~

// --- The meeting (IS#I2Quest 2) -----------------------------------------------
CHAIN IF ~Global("IS#I2Quest","GLOBAL",2)
InParty("%is_dv%")
IsValidForPartyDialogue("%is_dv%")~ THEN ~IS#ALDR~ is_al_open
  @1760
  == ~IS#I2J~ @1761
  == ~IS#ALDR~ @1762
  == ~IS#I2J~ @1763
  == ~IS#ALDR~ @1764
END
  IF ~~ THEN REPLY @1765 GOTO is_al_what
  IF ~~ THEN REPLY @1766 EXTERN ~IS#I2J~ is_al_iso
  IF ~~ THEN REPLY @1767 GOTO is_al_hostile

APPEND ~IS#I2J~

IF ~~ THEN BEGIN is_al_iso
  SAY @1768
  IF ~~ THEN EXTERN ~IS#ALDR~ is_al_what
END

END // APPEND IS#I2J

APPEND ~IS#ALDR~

IF ~~ THEN BEGIN is_al_hostile
  SAY @1769
  IF ~~ THEN GOTO is_al_what
END

END // APPEND IS#ALDR

// What he is; then she says what she hopes for. IS#I2Quest becomes 3 here and
// IS#I2Wish is fixed (1 = Rest if IS#WishRest >= IS#WishLife, else 2).
CHAIN ~IS#ALDR~ is_al_what
  @1770
  == ~IS#I2J~ @1771
  == ~IS#ALDR~ @1772
  == ~IS#I2J~ @1773
  == ~IS#ALDR~ @1774
  == ~IS#I2J~ @1775
END
  IF ~!GlobalsLT("IS#WishRest","IS#WishLife")~ THEN DO ~SetGlobal("IS#I2Quest","GLOBAL",3) SetGlobal("IS#I2Wish","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ EXTERN ~IS#I2J~ is_al_wrest
  IF ~GlobalsLT("IS#WishRest","IS#WishLife")~ THEN DO ~SetGlobal("IS#I2Quest","GLOBAL",3) SetGlobal("IS#I2Wish","GLOBAL",2) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ EXTERN ~IS#I2J~ is_al_wlife

CHAIN ~IS#I2J~ is_al_wrest
  @1776
  == ~IS#ALDR~ @1777
  == ~IS#I2J~ @1778
EXTERN ~IS#ALDR~ is_al_choice

CHAIN ~IS#I2J~ is_al_wlife
  @1779
  == ~IS#ALDR~ @1780
  == ~IS#I2J~ @1778
EXTERN ~IS#ALDR~ is_al_choice

APPEND ~IS#ALDR~

// The choice. "Time to think" leaves IS#I2Quest at 3; clicking Aldren again
// (state is_al_back) offers the same four replies.
IF ~~ THEN BEGIN is_al_choice
  SAY @1781
  IF ~~ THEN REPLY @1782 GOTO is_al_rest
  IF ~~ THEN REPLY @1783 GOTO is_al_mort
  IF ~~ THEN REPLY @1784 GOTO is_al_acc
  IF ~~ THEN REPLY @1785 GOTO is_al_defer
END

IF ~Global("IS#I2Quest","GLOBAL",3)
InParty("%is_dv%")
IsValidForPartyDialogue("%is_dv%")~ THEN BEGIN is_al_back
  SAY @1786
  IF ~~ THEN REPLY @1782 GOTO is_al_rest
  IF ~~ THEN REPLY @1783 GOTO is_al_mort
  IF ~~ THEN REPLY @1784 GOTO is_al_acc
  IF ~~ THEN REPLY @1785 GOTO is_al_defer
END

IF ~~ THEN BEGIN is_al_defer
  SAY @1787
  IF ~~ THEN EXIT
END

// Isolde is not there, or cannot talk: he waits.
IF ~OR(2)
  Global("IS#I2Quest","GLOBAL",2)
  Global("IS#I2Quest","GLOBAL",3)
OR(2)
  !InParty("%is_dv%")
  !IsValidForPartyDialogue("%is_dv%")~ THEN BEGIN is_al_wait
  SAY @1802
  IF ~~ THEN EXIT
END

// Mortality pending: he waits for the Dawnmaster's priests. With Isolde there
// the player can always say the rite could not be had (the Dawnmaster dead,
// the temple hostile, or a change of heart) and choose again between Rest
// and Acceptance, so Mortality can never dead-end at 11.
IF ~Global("IS#I2Quest","GLOBAL",11)
InParty("%is_dv%")
IsValidForPartyDialogue("%is_dv%")~ THEN BEGIN is_al_dawn
  SAY @1803
  IF ~~ THEN REPLY @1937 EXIT
  IF ~~ THEN REPLY @1809 GOTO is_al_rechoose
END

IF ~Global("IS#I2Quest","GLOBAL",11)
OR(2)
  !InParty("%is_dv%")
  !IsValidForPartyDialogue("%is_dv%")~ THEN BEGIN is_al_dawn_alone
  SAY @1803
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_al_rechoose
  SAY @1808
  IF ~~ THEN REPLY @1782 GOTO is_al_rest
  IF ~~ THEN REPLY @1784 GOTO is_al_acc
  IF ~~ THEN REPLY @1937 EXIT
END

// Acceptance: he keeps his promise.
IF ~Global("IS#I2Quest","GLOBAL",13)~ THEN BEGIN is_al_kept
  SAY @1807
  IF ~~ THEN EXIT
END

END // APPEND IS#ALDR

// --- Rest: Jergal's rite. Against her wish if she hoped for Mortality. --------
// Aldren's script (aldr.baf) fades the screen and removes him afterwards.
// Rest and Acceptance can also be chosen after Mortality (from 11, state
// is_al_rechoose), so their transitions set the reconciliation state outright:
// against the wish, a fresh reconciliation (IS#I2Recon 0); with the wish,
// nothing against her (IS#I2Against 0) and no freeze left from Mortality.
CHAIN ~IS#ALDR~ is_al_rest
  @1788
  == ~IS#I2J~ IF ~Global("IS#I2Wish","GLOBAL",1)~ THEN @1789
  == ~IS#I2J~ IF ~Global("IS#I2Wish","GLOBAL",2)~ THEN @1790
  == ~IS#ALDR~ @1791
  == ~IS#I2J~ @1792
  == ~IS#ALDR~ @1793
END
  IF ~Global("IS#I2Wish","GLOBAL",2)~ THEN DO ~SetGlobal("IS#I2Quest","GLOBAL",10) SetGlobal("IS#Faith","GLOBAL",1) SetGlobal("IS#I2Against","GLOBAL",1) SetGlobal("IS#I2Rested","GLOBAL",0) SetGlobal("IS#I2Recon","GLOBAL",0) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%) TakePartyItem("IS#MERC2") DestroyItem("IS#MERC2") GiveItemCreate("IS#MERC3","%is_dv%",0,0,0) ActionOverride("%is_dv%",EquipMostDamagingMelee())~ SOLVED_JOURNAL @1707 EXIT
  IF ~!Global("IS#I2Wish","GLOBAL",2)~ THEN DO ~SetGlobal("IS#I2Quest","GLOBAL",10) SetGlobal("IS#Faith","GLOBAL",1) SetGlobal("IS#I2Against","GLOBAL",0) SetGlobal("IS#I2RomFreeze","GLOBAL",0) SetGlobal("IS#I2Recon","GLOBAL",0) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%) TakePartyItem("IS#MERC2") DestroyItem("IS#MERC2") GiveItemCreate("IS#MERC3","%is_dv%",0,0,0) ActionOverride("%is_dv%",EquipMostDamagingMelee())~ SOLVED_JOURNAL @1707 EXIT

// --- Mortality: to the Dawnmaster of Lathander. Against her wish if she -------
// hoped for Rest. Final Mercy and IS#Faith change at the temple (DAWNMAS).
CHAIN ~IS#ALDR~ is_al_mort
  @1794
  == ~IS#I2J~ IF ~Global("IS#I2Wish","GLOBAL",2)~ THEN @1795
  == ~IS#I2J~ IF ~Global("IS#I2Wish","GLOBAL",1)~ THEN @1796
  == ~IS#I2J~ @1797
  == ~IS#ALDR~ @1798
END
  IF ~Global("IS#I2Wish","GLOBAL",1)~ THEN DO ~SetGlobal("IS#I2Quest","GLOBAL",11) SetGlobal("IS#I2Against","GLOBAL",1) SetGlobal("IS#I2Rested","GLOBAL",0) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ UNSOLVED_JOURNAL @1706 EXIT
  IF ~!Global("IS#I2Wish","GLOBAL",1)~ THEN DO ~SetGlobal("IS#I2Quest","GLOBAL",11) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ UNSOLVED_JOURNAL @1706 EXIT

// --- Acceptance: he stays as he is. Always against her wish. ------------------
CHAIN ~IS#ALDR~ is_al_acc
  @1799
  == ~IS#I2J~ @1800
  == ~IS#ALDR~ @1801
END
  IF ~~ THEN DO ~SetGlobal("IS#I2Quest","GLOBAL",13) SetGlobal("IS#Faith","GLOBAL",3) SetGlobal("IS#I2Against","GLOBAL",1) SetGlobal("IS#I2Rested","GLOBAL",0) SetGlobal("IS#I2Recon","GLOBAL",0) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%) TakePartyItem("IS#MERC2") DestroyItem("IS#MERC2") GiveItemCreate("IS#MERC3","%is_dv%",0,0,0) ActionOverride("%is_dv%",EquipMostDamagingMelee())~ SOLVED_JOURNAL @1709 EXIT

// --- Mortality done: a living man says goodbye and leaves the crypt. ---------
// Started by aldr.baf when the party next sees him (IS#I2Quest 12).
CHAIN IF ~Global("IS#I2Quest","GLOBAL",12)~ THEN ~IS#ALDR~ is_al_alive
  @1804
  == ~IS#I2J~ IF ~InParty("%is_dv%") IsValidForPartyDialogue("%is_dv%")~ THEN @1805
  == ~IS#ALDR~ @1806
END
  IF ~~ THEN DO ~DestroySelf()~ EXIT

// =============================================================================
// The temple step (Mortality): one reply added to the Dawnmaster's opening
// state, offered only while IS#I2Quest is 11 and Isolde can talk. The rite
// costs 5000 gold (the amount is also named in bg2_quest.tra @1813 and @1815)
// or Isolde's vow of service. Her vow (@1814) has a reluctant version (@1939)
// when she had wished for Rest (IS#I2Wish 1) and the player chose Mortality.
// =============================================================================
EXTEND_BOTTOM ~DAWNMAS~ 0
  IF ~Global("IS#I2Quest","GLOBAL",11)
InParty("%is_dv%")
IsValidForPartyDialogue("%is_dv%")~ THEN REPLY @1810 EXTERN ~DAWNMAS~ is_dm1
END

CHAIN ~DAWNMAS~ is_dm1
  @1811
  == ~IS#I2J~ @1812
  == ~DAWNMAS~ @1813
  == ~IS#I2J~ IF ~!Global("IS#I2Wish","GLOBAL",1)~ THEN @1814
  == ~IS#I2J~ IF ~Global("IS#I2Wish","GLOBAL",1)~ THEN @1939
END
  IF ~PartyGoldGT(4999)~ THEN REPLY @1815 EXTERN ~DAWNMAS~ is_dm_gold
  IF ~~ THEN REPLY @1816 EXTERN ~DAWNMAS~ is_dm_vow
  IF ~~ THEN REPLY @1817 EXTERN ~DAWNMAS~ is_dm_later

APPEND ~DAWNMAS~

// The Dawnmaster takes the gold (his own transition, so it goes to him).
IF ~~ THEN BEGIN is_dm_gold
  SAY @1818
  IF ~~ THEN DO ~TakePartyGold(5000) DestroyGold(5000)~ GOTO is_dm_done
END

IF ~~ THEN BEGIN is_dm_vow
  SAY @1819
  IF ~~ THEN GOTO is_dm_done
END

IF ~~ THEN BEGIN is_dm_later
  SAY @1823
  IF ~~ THEN EXIT
END

END // APPEND DAWNMAS

CHAIN ~DAWNMAS~ is_dm_done
  @1820
  == ~IS#I2J~ @1821
  == ~DAWNMAS~ @1822
END
  IF ~~ THEN DO ~SetGlobal("IS#I2Quest","GLOBAL",12) SetGlobal("IS#Faith","GLOBAL",2) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%) TakePartyItem("IS#MERC2") DestroyItem("IS#MERC2") GiveItemCreate("IS#MERC3","%is_dv%",0,0,0) ActionOverride("%is_dv%",EquipMostDamagingMelee())~ SOLVED_JOURNAL @1708 EXIT

// =============================================================================
// Reconciliation (IS#I2J, IS#I2Recon 1). Readied by IS#I2.BCS once the outcome
// went against her wish (IS#I2Against 1), the talk timer has expired and the
// party has rested. One opening per outcome; the same four replies. Warm:
// reconciled (IS#I2Recon 3) and the romance thaws (IS#I2RomFreeze 0). Cold:
// IS#I2Recon 2 and IS#I2Rested 0, so the talk comes back after another delay
// and rest. Every reply restarts the timer.
// =============================================================================
APPEND ~IS#I2J~

IF ~Global("IS#I2Recon","GLOBAL",1)
Global("IS#I2Quest","GLOBAL",10)~ THEN BEGIN is_r_rest
  SAY @1830
  IF ~~ THEN REPLY @1833 DO ~SetGlobal("IS#I2Recon","GLOBAL",3) SetGlobal("IS#I2RomFreeze","GLOBAL",0) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_r_w1
  IF ~~ THEN REPLY @1834 DO ~SetGlobal("IS#I2Recon","GLOBAL",3) SetGlobal("IS#I2RomFreeze","GLOBAL",0) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_r_w2
  IF ~~ THEN REPLY @1835 DO ~SetGlobal("IS#I2Recon","GLOBAL",2) SetGlobal("IS#I2Rested","GLOBAL",0) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_r_c1
  IF ~~ THEN REPLY @1836 DO ~SetGlobal("IS#I2Recon","GLOBAL",2) SetGlobal("IS#I2Rested","GLOBAL",0) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_r_c2
END

IF ~Global("IS#I2Recon","GLOBAL",1)
Global("IS#I2Quest","GLOBAL",11)~ THEN BEGIN is_r_mort_wait
  SAY @1938
  IF ~~ THEN REPLY @1833 DO ~SetGlobal("IS#I2Recon","GLOBAL",3) SetGlobal("IS#I2RomFreeze","GLOBAL",0) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_r_w1
  IF ~~ THEN REPLY @1834 DO ~SetGlobal("IS#I2Recon","GLOBAL",3) SetGlobal("IS#I2RomFreeze","GLOBAL",0) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_r_w2
  IF ~~ THEN REPLY @1835 DO ~SetGlobal("IS#I2Recon","GLOBAL",2) SetGlobal("IS#I2Rested","GLOBAL",0) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_r_c1
  IF ~~ THEN REPLY @1836 DO ~SetGlobal("IS#I2Recon","GLOBAL",2) SetGlobal("IS#I2Rested","GLOBAL",0) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_r_c2
END

IF ~Global("IS#I2Recon","GLOBAL",1)
Global("IS#I2Quest","GLOBAL",12)~ THEN BEGIN is_r_mort
  SAY @1831
  IF ~~ THEN REPLY @1833 DO ~SetGlobal("IS#I2Recon","GLOBAL",3) SetGlobal("IS#I2RomFreeze","GLOBAL",0) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_r_w1
  IF ~~ THEN REPLY @1834 DO ~SetGlobal("IS#I2Recon","GLOBAL",3) SetGlobal("IS#I2RomFreeze","GLOBAL",0) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_r_w2
  IF ~~ THEN REPLY @1835 DO ~SetGlobal("IS#I2Recon","GLOBAL",2) SetGlobal("IS#I2Rested","GLOBAL",0) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_r_c1
  IF ~~ THEN REPLY @1836 DO ~SetGlobal("IS#I2Recon","GLOBAL",2) SetGlobal("IS#I2Rested","GLOBAL",0) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_r_c2
END

IF ~Global("IS#I2Recon","GLOBAL",1)
GlobalGT("IS#I2Quest","GLOBAL",12)~ THEN BEGIN is_r_acc
  SAY @1832
  IF ~~ THEN REPLY @1833 DO ~SetGlobal("IS#I2Recon","GLOBAL",3) SetGlobal("IS#I2RomFreeze","GLOBAL",0) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_r_w1
  IF ~~ THEN REPLY @1834 DO ~SetGlobal("IS#I2Recon","GLOBAL",3) SetGlobal("IS#I2RomFreeze","GLOBAL",0) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_r_w2
  IF ~~ THEN REPLY @1835 DO ~SetGlobal("IS#I2Recon","GLOBAL",2) SetGlobal("IS#I2Rested","GLOBAL",0) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_r_c1
  IF ~~ THEN REPLY @1836 DO ~SetGlobal("IS#I2Recon","GLOBAL",2) SetGlobal("IS#I2Rested","GLOBAL",0) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_r_c2
END

IF ~~ THEN BEGIN is_r_w1
  SAY @1837
  IF ~Global("IS#I2RomActive","GLOBAL",1)~ THEN GOTO is_r_rom
  IF ~!Global("IS#I2RomActive","GLOBAL",1)~ THEN GOTO is_r_friend
END

IF ~~ THEN BEGIN is_r_w2
  SAY @1838
  IF ~Global("IS#I2RomActive","GLOBAL",1)~ THEN GOTO is_r_rom
  IF ~!Global("IS#I2RomActive","GLOBAL",1)~ THEN GOTO is_r_friend
END

IF ~~ THEN BEGIN is_r_rom
  SAY @1841
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_r_friend
  SAY @1842
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_r_c1
  SAY @1839
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_r_c2
  SAY @1840
  IF ~~ THEN EXIT
END

// =============================================================================
// Aftermath (IS#I2J, IS#I2After 1, 3, 5): three talks per outcome, Rest (10),
// Mortality done (12) and Acceptance (13). Readied by IS#I2.BCS after the
// outcome (Mortality waits for the temple, 12) and, if the outcome went
// against her wish, after the reconciliation. Every reply makes IS#I2After
// even again and restarts the timer; 6 = done.
// =============================================================================

// --- Rest ---
IF ~Global("IS#I2After","GLOBAL",1)
Global("IS#I2Quest","GLOBAL",10)~ THEN BEGIN is_a_r1
  SAY @1850
  IF ~~ THEN REPLY @1851 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_r1a
  IF ~~ THEN REPLY @1852 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_r1b
  IF ~~ THEN REPLY @1853 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_r1c
END
IF ~~ THEN BEGIN is_a_r1a SAY @1854 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_a_r1b SAY @1855 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_a_r1c SAY @1856 IF ~~ THEN EXIT END

IF ~Global("IS#I2After","GLOBAL",3)
Global("IS#I2Quest","GLOBAL",10)~ THEN BEGIN is_a_r2
  SAY @1860
  IF ~~ THEN REPLY @1861 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_r2a
  IF ~~ THEN REPLY @1862 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_r2b
  IF ~~ THEN REPLY @1863 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_r2c
END
IF ~~ THEN BEGIN is_a_r2a SAY @1864 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_a_r2b SAY @1865 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_a_r2c SAY @1866 IF ~~ THEN EXIT END

IF ~Global("IS#I2After","GLOBAL",5)
Global("IS#I2Quest","GLOBAL",10)~ THEN BEGIN is_a_r3
  SAY @1870
  IF ~~ THEN REPLY @1871 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_r3a
  IF ~~ THEN REPLY @1872 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_r3b
  IF ~~ THEN REPLY @1873 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_r3c
END
IF ~~ THEN BEGIN is_a_r3a SAY @1874 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_a_r3b SAY @1875 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_a_r3c SAY @1876 IF ~~ THEN EXIT END

// --- Mortality (done) ---
IF ~Global("IS#I2After","GLOBAL",1)
Global("IS#I2Quest","GLOBAL",12)~ THEN BEGIN is_a_m1
  SAY @1880
  IF ~~ THEN REPLY @1881 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_m1a
  IF ~~ THEN REPLY @1882 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_m1b
  IF ~~ THEN REPLY @1883 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_m1c
END
IF ~~ THEN BEGIN is_a_m1a SAY @1884 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_a_m1b SAY @1885 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_a_m1c SAY @1886 IF ~~ THEN EXIT END

IF ~Global("IS#I2After","GLOBAL",3)
Global("IS#I2Quest","GLOBAL",12)~ THEN BEGIN is_a_m2
  SAY @1890
  IF ~~ THEN REPLY @1891 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_m2a
  IF ~~ THEN REPLY @1892 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_m2b
  IF ~~ THEN REPLY @1893 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_m2c
END
IF ~~ THEN BEGIN is_a_m2a SAY @1894 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_a_m2b SAY @1895 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_a_m2c SAY @1896 IF ~~ THEN EXIT END

IF ~Global("IS#I2After","GLOBAL",5)
Global("IS#I2Quest","GLOBAL",12)~ THEN BEGIN is_a_m3
  SAY @1900
  IF ~~ THEN REPLY @1901 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_m3a
  IF ~~ THEN REPLY @1902 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_m3b
  IF ~~ THEN REPLY @1903 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_m3c
END
IF ~~ THEN BEGIN is_a_m3a SAY @1904 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_a_m3b SAY @1905 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_a_m3c SAY @1906 IF ~~ THEN EXIT END

// --- Acceptance ---
IF ~Global("IS#I2After","GLOBAL",1)
GlobalGT("IS#I2Quest","GLOBAL",12)~ THEN BEGIN is_a_a1
  SAY @1910
  IF ~~ THEN REPLY @1911 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_a1a
  IF ~~ THEN REPLY @1912 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_a1b
  IF ~~ THEN REPLY @1913 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_a1c
END
IF ~~ THEN BEGIN is_a_a1a SAY @1914 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_a_a1b SAY @1915 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_a_a1c SAY @1916 IF ~~ THEN EXIT END

IF ~Global("IS#I2After","GLOBAL",3)
GlobalGT("IS#I2Quest","GLOBAL",12)~ THEN BEGIN is_a_a2
  SAY @1920
  IF ~~ THEN REPLY @1921 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_a2a
  IF ~~ THEN REPLY @1922 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_a2b
  IF ~~ THEN REPLY @1923 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_a2c
END
IF ~~ THEN BEGIN is_a_a2a SAY @1924 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_a_a2b SAY @1925 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_a_a2c SAY @1926 IF ~~ THEN EXIT END

IF ~Global("IS#I2After","GLOBAL",5)
GlobalGT("IS#I2Quest","GLOBAL",12)~ THEN BEGIN is_a_a3
  SAY @1930
  IF ~~ THEN REPLY @1931 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_a3a
  IF ~~ THEN REPLY @1932 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_a3b
  IF ~~ THEN REPLY @1933 DO ~IncrementGlobal("IS#I2After","GLOBAL",1) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_a_a3c
END
IF ~~ THEN BEGIN is_a_a3a SAY @1934 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_a_a3b SAY @1935 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN is_a_a3c SAY @1936 IF ~~ THEN EXIT END

END // APPEND IS#I2J
