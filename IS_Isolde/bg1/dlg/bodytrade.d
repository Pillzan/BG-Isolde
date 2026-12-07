// "The Body Trade": the quest NPCs' dialogues and Isolde's quest talks,
// appended to IS#ISOLJ. Compiled with EVALUATE_BUFFER (lib/bodytrade.tpa).
//
//   IS#BT      quest stage (0 none ... 10 done)
//   IS#BTTalk  Isolde's quest talk ready: 1 grave (sexton alive or dead),
//              2 the city still closed (once), 3 the ledger, 4 the bodies,
//              5 the end, 6 waiting for the ledger (no talk), 7 the carter
//              dead, 8 the fence's note (or his body, without it), 9 the
//              dockhands' answer (the fence dead, his note lost)
//
// Every transition that changes IS#BT writes a journal entry that says where
// to go next. Quest talks never touch IS#Talk or IS#TalkTimer (the friendship
// talks); their start block (bg1/baf/bodytrade.baf) runs before the
// friendship one.

// =============================================================================
// Nashkel: the sexton (IS#BTSEX), created by Isolde's script (IS#BT 1)
// =============================================================================
BEGIN ~IS#BTSEX~

IF ~Global("IS#BT","GLOBAL",1)~ THEN BEGIN sx_start
  SAY @6710 = @6711
  IF ~~ THEN REPLY @6712 DO ~SetGlobal("IS#BT","GLOBAL",2)~ UNSOLVED_JOURNAL @6701 GOTO sx_living
  IF ~~ THEN REPLY @6713 DO ~SetGlobal("IS#BT","GLOBAL",2)~ UNSOLVED_JOURNAL @6701 GOTO sx_living
  IF ~~ THEN REPLY @6714 DO ~SetGlobal("IS#BT","GLOBAL",2)~ UNSOLVED_JOURNAL @6701 GOTO sx_refuse
END

// Back at his grave: points the party to it, and walks there again if he was
// cut short (for example by the party leaving the area).
IF ~GlobalGT("IS#BT","GLOBAL",1)~ THEN BEGIN sx_after
  SAY @6721
  IF ~~ THEN DO ~MoveToPoint([%is_bt_grave_x%.%is_bt_grave_y%])~ EXIT
END

CHAIN ~IS#BTSEX~ sx_refuse
  @6715
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL")~ THEN @6716
EXTERN ~IS#BTSEX~ sx_living

CHAIN ~IS#BTSEX~ sx_living
  @6717
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL")~ THEN @6718
  == ~IS#BTSEX~ @6719 = @6720
END
  IF ~~ THEN DO ~MoveToPoint([%is_bt_grave_x%.%is_bt_grave_y%])~ EXIT

// =============================================================================
// Beregost: the carter (IS#BTCAR), created by Isolde's script (IS#BT 3)
// =============================================================================
// Three ways in, no fail state: asking kindly, paying 25 gold, or letting
// Isolde lean on him (only with her in the party). All three end in his story
// (ca_story), whose last transitions set IS#BT 4 and write the journal, with
// the gates-later note below Chapter 5.
BEGIN ~IS#BTCAR~

IF ~Global("IS#BT","GLOBAL",3)~ THEN BEGIN ca_start
  SAY @6761
  IF ~~ THEN REPLY @6762 GOTO ca_kind
  IF ~PartyGoldGT(24)~ THEN REPLY @6763 DO ~TakePartyGold(25)~ GOTO ca_gold
  IF ~IsValidForPartyDialogue("IS#ISOL")~ THEN REPLY @6764 EXTERN ~IS#ISOLJ~ bt_car_press
END

IF ~~ THEN BEGIN ca_kind
  SAY @6765
  IF ~~ THEN GOTO ca_story
END

IF ~~ THEN BEGIN ca_gold
  SAY @6766
  IF ~~ THEN GOTO ca_story
END

IF ~~ THEN BEGIN ca_closed
  SAY @6775
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ca_open
  SAY @6776
  IF ~~ THEN EXIT
END

// After his story.
IF ~GlobalGT("IS#BT","GLOBAL",3)~ THEN BEGIN ca_after
  SAY @6777
  IF ~~ THEN EXIT
END

CHAIN ~IS#ISOLJ~ bt_car_press
  @6767
  == ~IS#BTCAR~ @6768
EXTERN ~IS#BTCAR~ ca_story

CHAIN ~IS#BTCAR~ ca_story
  @6769 = @6770 = @6771
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL")~ THEN @6772
  == ~IS#BTCAR~ @6773
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL")~ THEN @6774
END
  IF ~GlobalLT("Chapter","GLOBAL",5)~ THEN DO ~SetGlobal("IS#BT","GLOBAL",4)~ UNSOLVED_JOURNAL @6706 EXTERN ~IS#BTCAR~ ca_closed
  IF ~GlobalGT("Chapter","GLOBAL",4)~ THEN DO ~SetGlobal("IS#BT","GLOBAL",4)~ UNSOLVED_JOURNAL @6707 EXTERN ~IS#BTCAR~ ca_open

// =============================================================================
// The Docks of Baldur's Gate: the fence (IS#BTFEN), created by Isolde's script
// (IS#BT 4, Chapter 5+)
// =============================================================================
// Four ways in, no fail state: a bluff (posing as buyers), a bribe of 100
// gold, a threat, or Isolde's own threat (only with her in the party). All
// end in fn_address, whose transition sets IS#BT 5 and IS#BTTalked 1 (which
// lets Corlen surrender later) and writes the journal.
BEGIN ~IS#BTFEN~

IF ~Global("IS#BT","GLOBAL",4)~ THEN BEGIN fn_start
  SAY @6800 = @6801
  IF ~~ THEN REPLY @6802 GOTO fn_bluff
  IF ~PartyGoldGT(99)~ THEN REPLY @6803 DO ~TakePartyGold(100)~ GOTO fn_bribe
  IF ~~ THEN REPLY @6804 GOTO fn_threat
  IF ~IsValidForPartyDialogue("IS#ISOL")~ THEN REPLY @6805 EXTERN ~IS#ISOLJ~ bt_fen_press
END

IF ~~ THEN BEGIN fn_bluff
  SAY @6806
  IF ~~ THEN GOTO fn_address
END

IF ~~ THEN BEGIN fn_bribe
  SAY @6807
  IF ~~ THEN GOTO fn_address
END

IF ~~ THEN BEGIN fn_threat
  SAY @6808
  IF ~~ THEN GOTO fn_address
END

// After he gave up the address through talk. (If the party got it from his
// note instead, he never talked: fn_after_note says nothing of the sort.)
IF ~GlobalGT("IS#BT","GLOBAL",4) Global("IS#BTTalked","GLOBAL",1)~ THEN BEGIN fn_after
  SAY @6815
  IF ~~ THEN EXIT
END

IF ~GlobalGT("IS#BT","GLOBAL",4) Global("IS#BTTalked","GLOBAL",0)~ THEN BEGIN fn_after_note
  SAY @6901
  IF ~~ THEN EXIT
END

CHAIN ~IS#ISOLJ~ bt_fen_press
  @6809
  == ~IS#BTFEN~ @6810
EXTERN ~IS#BTFEN~ fn_address

CHAIN ~IS#BTFEN~ fn_address
  @6811 = @6812
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL")~ THEN @6813
  == ~IS#BTFEN~ IF ~IsValidForPartyDialogue("IS#ISOL")~ THEN @6814
END
  IF ~~ THEN DO ~SetGlobal("IS#BT","GLOBAL",5) SetGlobal("IS#BTTalked","GLOBAL",1)~ UNSOLVED_JOURNAL @6790 EXIT

// =============================================================================
// The hideout (AR1312): Corlen (IS#BTLDR), created with his men by Isolde's
// script (IS#BT 6). His own script (bg1/baf/IS#BTLDR.baf) opens this talk on
// sight, and the surrender talk once he has given up (IS#BT 7).
// =============================================================================
BEGIN ~IS#BTLDR~

IF ~Global("IS#BT","GLOBAL",6)~ THEN BEGIN ld_start
  SAY @6830
  IF ~~ THEN GOTO ld_talk
END

// Elara Dawnshield's hideout line is interjected here (bodytrade_elara.d).
IF ~~ THEN BEGIN ld_talk
  SAY @6831
  IF ~~ THEN REPLY @6832 GOTO ld_fight
  IF ~~ THEN REPLY @6833 GOTO ld_scoff
  IF ~~ THEN REPLY @6834 GOTO ld_fight
END

IF ~~ THEN BEGIN ld_scoff
  SAY @6839
  IF ~~ THEN GOTO ld_fight
END

// After the fight: surrendered (IS#BTLeader 0, the choice still to make) or
// left tied up (IS#BTLeader 3).
IF ~GlobalGT("IS#BT","GLOBAL",6)~ THEN BEGIN ld_after
  SAY @6840
  IF ~Global("IS#BTLeader","GLOBAL",0)~ THEN GOTO ld_yield
  IF ~GlobalGT("IS#BTLeader","GLOBAL",0)~ THEN GOTO ld_tied
END

// He hands over the ledger whatever the choice. From Chapter 7, when the
// Flaming Fist hunt the party, "leave him tied" replaces the Fist.
IF ~~ THEN BEGIN ld_yield
  SAY @6841
  IF ~GlobalLT("Chapter","GLOBAL",7)~ THEN REPLY @6842 DO ~SetGlobal("IS#BTLeader","GLOBAL",1) GiveItem("IS#LEDG",LastTalkedToBy(Myself))~ GOTO ld_fist
  IF ~~ THEN REPLY @6843 DO ~SetGlobal("IS#BTLeader","GLOBAL",2) GiveItem("IS#LEDG",LastTalkedToBy(Myself))~ GOTO ld_kill
  IF ~GlobalGT("Chapter","GLOBAL",6)~ THEN REPLY @6844 DO ~SetGlobal("IS#BTLeader","GLOBAL",3) GiveItem("IS#LEDG",LastTalkedToBy(Myself))~ GOTO ld_tiedup
END

IF ~~ THEN BEGIN ld_fist
  SAY @6845
  IF ~~ THEN DO ~DropInventory() DestroySelf()~ EXIT
END

IF ~~ THEN BEGIN ld_kill
  SAY @6846
  IF ~~ THEN DO ~Kill(Myself)~ EXIT
END

IF ~~ THEN BEGIN ld_tiedup
  SAY @6847
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ld_tied
  SAY @6848
  IF ~~ THEN EXIT
END

// The fight. The last line may be Isolde's, so the gang is turned hostile by
// name (ActionOverride), never by a bare Enemy() that she could run; his men
// follow IS#BTHostile in their own script (bg1/baf/IS#BTTHG.baf).
CHAIN ~IS#BTLDR~ ld_fight
  @6835
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL")~ THEN @6836
  == ~IS#BTLDR~ @6837
  == ~IS#ISOLJ~ IF ~IsValidForPartyDialogue("IS#ISOL")~ THEN @6838
END
  IF ~~ THEN DO ~SetGlobal("IS#BTHostile","GLOBAL",1) ActionOverride("IS#BTTHG",Enemy()) ActionOverride("IS#BTLDR",Enemy())~ UNSOLVED_JOURNAL @6793 EXIT

// =============================================================================
// Isolde's quest talks (IS#ISOLJ)
// =============================================================================
APPEND ~IS#ISOLJ~

// --- The robbed grave (IS#BTTalk 1) ------------------------------------------
// Raised when she reaches the sexton at the grave, or, if he is dead, when
// she is in Nashkel (the fallback in bg1/baf/bodytrade.baf). With him dead she
// finds the grave herself and reads the way north from the ruts; that journal
// entry (@6705) also carries the sexton's news, since his talk may never have
// happened.
IF ~Global("IS#BTTalk","GLOBAL",1) !Dead("IS#BTSEX") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN bt_grave
  SAY @6740 = @6741 = @6742
  IF ~~ THEN REPLY @6743 DO ~SetGlobal("IS#BT","GLOBAL",3) SetGlobal("IS#BTTalk","GLOBAL",0)~ UNSOLVED_JOURNAL @6702 GOTO bt_grave_aldren
  IF ~~ THEN REPLY @6744 DO ~SetGlobal("IS#BT","GLOBAL",3) SetGlobal("IS#BTTalk","GLOBAL",0)~ UNSOLVED_JOURNAL @6702 GOTO bt_grave_sure
  IF ~~ THEN REPLY @6745 DO ~SetGlobal("IS#BT","GLOBAL",3) SetGlobal("IS#BTTalk","GLOBAL",0)~ UNSOLVED_JOURNAL @6702 GOTO bt_grave_well
END

IF ~Global("IS#BTTalk","GLOBAL",1) Dead("IS#BTSEX") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN bt_grave_alone
  SAY @6750 = @6741 = @6742
  IF ~~ THEN REPLY @6743 DO ~SetGlobal("IS#BT","GLOBAL",3) SetGlobal("IS#BTTalk","GLOBAL",0)~ UNSOLVED_JOURNAL @6705 GOTO bt_grave_aldren
  IF ~~ THEN REPLY @6744 DO ~SetGlobal("IS#BT","GLOBAL",3) SetGlobal("IS#BTTalk","GLOBAL",0)~ UNSOLVED_JOURNAL @6705 GOTO bt_grave_sure
  IF ~~ THEN REPLY @6745 DO ~SetGlobal("IS#BT","GLOBAL",3) SetGlobal("IS#BTTalk","GLOBAL",0)~ UNSOLVED_JOURNAL @6705 GOTO bt_grave_well
END

IF ~~ THEN BEGIN bt_grave_aldren
  SAY @6746
  IF ~!Dead("IS#BTSEX")~ THEN GOTO bt_grave_carter
  IF ~Dead("IS#BTSEX")~ THEN GOTO bt_grave_north
END

IF ~~ THEN BEGIN bt_grave_sure
  SAY @6747
  IF ~!Dead("IS#BTSEX")~ THEN GOTO bt_grave_carter
  IF ~Dead("IS#BTSEX")~ THEN GOTO bt_grave_north
END

IF ~~ THEN BEGIN bt_grave_well
  SAY @6748
  IF ~!Dead("IS#BTSEX")~ THEN GOTO bt_grave_carter
  IF ~Dead("IS#BTSEX")~ THEN GOTO bt_grave_north
END

// The sexton told the party about the carter.
IF ~~ THEN BEGIN bt_grave_carter
  SAY @6749
  IF ~~ THEN EXIT
END

// Without the sexton, the ruts point the way.
IF ~~ THEN BEGIN bt_grave_north
  SAY @6751
  IF ~~ THEN EXIT
END

// --- Beregost: the carter dead before he talked (IS#BTTalk 7) ---------------
// Raised in AR3300 by bg1/baf/bodytrade.baf. She reads his purse instead and
// reasons out the same pointer: Baldur's Gate, a buyer, the Docks.
IF ~Global("IS#BTTalk","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN bt_car_dead
  SAY @6778 = @6779
  IF ~GlobalLT("Chapter","GLOBAL",5)~ THEN DO ~SetGlobal("IS#BT","GLOBAL",4) SetGlobal("IS#BTTalk","GLOBAL",0)~ UNSOLVED_JOURNAL @6708 EXIT
  IF ~GlobalGT("Chapter","GLOBAL",4)~ THEN DO ~SetGlobal("IS#BT","GLOBAL",4) SetGlobal("IS#BTTalk","GLOBAL",0)~ UNSOLVED_JOURNAL @6709 EXIT
END

// --- The city still closed (IS#BTTalk 2) -------------------------------------
// One line, played once (IS#BTWait), after the party leaves Beregost with the
// trail pointing to a city that opens only in Chapter 5.
IF ~Global("IS#BTTalk","GLOBAL",2) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN bt_wait
  SAY @6780
  IF ~~ THEN DO ~SetGlobal("IS#BTWait","GLOBAL",1) SetGlobal("IS#BTTalk","GLOBAL",0)~ EXIT
END


// --- The Docks: the fence's note, or his body without it (IS#BTTalk 8) ------
// Raised when the party has the note (any area), or once in AR1200 when the
// fence is dead and the note not yet taken (bg1/baf/bodytrade.baf).
IF ~Global("IS#BTTalk","GLOBAL",8) PartyHasItem("IS#BTNOT") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN bt_note
  SAY @6820 = @6821
  IF ~~ THEN DO ~SetGlobal("IS#BT","GLOBAL",5) SetGlobal("IS#BTTalk","GLOBAL",0)~ UNSOLVED_JOURNAL @6791 EXIT
END

IF ~Global("IS#BTTalk","GLOBAL",8) !PartyHasItem("IS#BTNOT") Dead("IS#BTFEN") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN bt_fen_dead
  SAY @6822
  IF ~~ THEN DO ~SetGlobal("IS#BTFenDead","GLOBAL",1) SetGlobal("IS#BTTalk","GLOBAL",0)~ UNSOLVED_JOURNAL @6792 EXIT
END

// The note was in the party's hands when the talk was raised, but the party no
// longer has it, and the fence is alive: IS#BT stays 4, so he still gives the
// address through his own talk.
IF ~Global("IS#BTTalk","GLOBAL",8) !PartyHasItem("IS#BTNOT") !Dead("IS#BTFEN") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN bt_fen_alive
  SAY @6902
  IF ~~ THEN DO ~SetGlobal("IS#BTTalk","GLOBAL",0)~ UNSOLVED_JOURNAL @6904 EXIT
END

// --- The Docks: the dockhands' answer (IS#BTTalk 9) ------------------------
// Raised on a return to AR1200 with the fence dead, IS#BT still 4 and no note
// in the party (bg1/baf/bodytrade.baf). IS#BTTalked stays 0, as on the note
// path: Corlen does not yield.
IF ~Global("IS#BTTalk","GLOBAL",9) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN bt_fen_asked
  SAY @6922
  IF ~~ THEN DO ~SetGlobal("IS#BT","GLOBAL",5) SetGlobal("IS#BTTalk","GLOBAL",0)~ UNSOLVED_JOURNAL @6923 EXIT
END

// --- The ledger (IS#BTTalk 3) -------------------------------------------------
// Raised once the gang is beaten and Corlen is dead or dealt with. Without the
// ledger she sends the party to search for it (IS#BTTalk 6, no talk; her
// script raises 3 again once the party has it).
IF ~Global("IS#BTTalk","GLOBAL",3) PartyHasItem("IS#LEDG") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN bt_ledger
  SAY @6860 = @6861 = @6862 = @6863
  IF ~~ THEN REPLY @6864 GOTO bt_ledger_him
  IF ~~ THEN REPLY @6865 GOTO bt_ledger_quiet
  IF ~~ THEN REPLY @6866 GOTO bt_ledger_sorry
END

IF ~Global("IS#BTTalk","GLOBAL",3) !PartyHasItem("IS#LEDG") Global("IS#BTLeader","GLOBAL",0) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN bt_ledger_none
  SAY @6877
  IF ~~ THEN DO ~SetGlobal("IS#BTTalk","GLOBAL",6)~ UNSOLVED_JOURNAL @6794 EXIT
END

// Corlen handed the ledger over and is not on the floor to be searched
// (IS#BTLeader 1-3: the Fist took him, he was killed after yielding, or he was
// tied up), and the book is not in the party (lost, dropped, sold): she finds
// it again herself, so the quest never ends at IS#BTTalk 6 on these paths. Only
// when Corlen died in the fight (IS#BTLeader 0) is the ledger on his body.
IF ~Global("IS#BTTalk","GLOBAL",3) !PartyHasItem("IS#LEDG") GlobalGT("IS#BTLeader","GLOBAL",0) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN bt_ledger_handed
  SAY @6900
  IF ~~ THEN DO ~GiveItemCreate("IS#LEDG",Player1,0,0,0)~ GOTO bt_ledger
END

IF ~~ THEN BEGIN bt_ledger_him
  SAY @6867
  IF ~~ THEN GOTO bt_ledger_sold
END

IF ~~ THEN BEGIN bt_ledger_quiet
  SAY @6868
  IF ~~ THEN GOTO bt_ledger_sold
END

IF ~~ THEN BEGIN bt_ledger_sorry
  SAY @6869
  IF ~~ THEN GOTO bt_ledger_sold
END

// On to the bodies at once; IS#BTTalk 4 resumes there if the talk is cut off.
IF ~~ THEN BEGIN bt_ledger_sold
  SAY @6870
  IF ~~ THEN DO ~SetGlobal("IS#BTTalk","GLOBAL",4)~ GOTO bt_bodies
END

// --- The bodies (IS#BTTalk 4) -------------------------------------------------
// Bury them with her (a fade, 500 XP) or refuse (she does it alone, later).
// Both set IS#BT 8 and start the quest's own timer for the end talk.
IF ~Global("IS#BTTalk","GLOBAL",4) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN bt_bodies
  SAY @6871
  IF ~~ THEN REPLY @6872 GOTO bt_bury
  IF ~~ THEN REPLY @6873 GOTO bt_bury_no
END

IF ~~ THEN BEGIN bt_bury
  SAY @6874
  IF ~~ THEN GOTO bt_bury_thanks
END

// Elara Dawnshield's burial line is interjected here (bodytrade_elara.d).
IF ~~ THEN BEGIN bt_bury_thanks
  SAY @6875
  IF ~~ THEN DO ~SetGlobal("IS#BTBury","GLOBAL",1) SetGlobal("IS#BT","GLOBAL",8) SetGlobal("IS#BTTalk","GLOBAL",0) RealSetGlobalTimer("IS#BTTimer","GLOBAL",%is_talk_delay%) AddexperienceParty(500) SetInterrupt(FALSE) FadeToColor([20.0],0) Wait(3) FadeFromColor([20.0],0) SetInterrupt(TRUE)~ UNSOLVED_JOURNAL @6795 EXIT
END

IF ~~ THEN BEGIN bt_bury_no
  SAY @6876
  IF ~~ THEN DO ~SetGlobal("IS#BTBury","GLOBAL",2) SetGlobal("IS#BT","GLOBAL",8) SetGlobal("IS#BTTalk","GLOBAL",0) RealSetGlobalTimer("IS#BTTimer","GLOBAL",%is_talk_delay%)~ UNSOLVED_JOURNAL @6796 EXIT
END

// --- The end (IS#BTTalk 5) ----------------------------------------------------
// Raised by her script when IS#BTTimer runs out or the party rests (IS#BT 9).
// A line for what became of Corlen (IS#BTLeader), one for the dead
// (IS#BTBury), then the way home to Athkatla and the reward.
IF ~Global("IS#BTTalk","GLOBAL",5) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN bt_end
  SAY @6880
  IF ~Global("IS#BTLeader","GLOBAL",0)~ THEN GOTO bt_end_dead
  IF ~Global("IS#BTLeader","GLOBAL",1)~ THEN GOTO bt_end_fist
  IF ~Global("IS#BTLeader","GLOBAL",2)~ THEN GOTO bt_end_killed
  IF ~Global("IS#BTLeader","GLOBAL",3)~ THEN GOTO bt_end_tied
END

IF ~~ THEN BEGIN bt_end_dead
  SAY @6881
  IF ~Global("IS#BTBury","GLOBAL",1)~ THEN GOTO bt_end_buried
  IF ~Global("IS#BTBury","GLOBAL",2)~ THEN GOTO bt_end_alone
END

IF ~~ THEN BEGIN bt_end_fist
  SAY @6882
  IF ~Global("IS#BTBury","GLOBAL",1)~ THEN GOTO bt_end_buried
  IF ~Global("IS#BTBury","GLOBAL",2)~ THEN GOTO bt_end_alone
END

IF ~~ THEN BEGIN bt_end_killed
  SAY @6883
  IF ~Global("IS#BTBury","GLOBAL",1)~ THEN GOTO bt_end_buried
  IF ~Global("IS#BTBury","GLOBAL",2)~ THEN GOTO bt_end_alone
END

IF ~~ THEN BEGIN bt_end_tied
  SAY @6884
  IF ~Global("IS#BTBury","GLOBAL",1)~ THEN GOTO bt_end_buried
  IF ~Global("IS#BTBury","GLOBAL",2)~ THEN GOTO bt_end_alone
END

IF ~~ THEN BEGIN bt_end_buried
  SAY @6885
  IF ~~ THEN GOTO bt_end_home
END

IF ~~ THEN BEGIN bt_end_alone
  SAY @6886
  IF ~~ THEN GOTO bt_end_home
END

IF ~~ THEN BEGIN bt_end_home
  SAY @6887 = @6888
  IF ~~ THEN REPLY @6889 DO ~SetGlobal("IS#BT","GLOBAL",10) SetGlobal("IS#BTTalk","GLOBAL",0) GiveItemCreate("IS#JERG",Player1,0,0,0) AddexperienceParty(2500) TakePartyItemAll("IS#LEDG") DestroyItem("IS#LEDG")~ SOLVED_JOURNAL @6797 GOTO bt_end_hope
  IF ~~ THEN REPLY @6890 DO ~SetGlobal("IS#BT","GLOBAL",10) SetGlobal("IS#BTTalk","GLOBAL",0) GiveItemCreate("IS#JERG",Player1,0,0,0) AddexperienceParty(2500) TakePartyItemAll("IS#LEDG") DestroyItem("IS#LEDG")~ SOLVED_JOURNAL @6797 GOTO bt_end_write
END

IF ~~ THEN BEGIN bt_end_hope
  SAY @6891
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN bt_end_write
  SAY @6892
  IF ~~ THEN EXIT
END

END
