// "The Body Trade": the quest NPCs' dialogues and Isolde's quest talks,
// appended to IS#ISOLJ. Compiled with EVALUATE_BUFFER (lib/bodytrade.tpa).
//
//   IS#BT      quest stage (0 none ... 10 done)
//   IS#BTTalk  Isolde's quest talk ready: 1 grave (sexton alive or dead),
//              2 the city still closed (once), 7 the carter dead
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
// Isolde's quest talks (IS#ISOLJ)
// =============================================================================
APPEND ~IS#ISOLJ~

// --- The robbed grave (IS#BTTalk 1) ------------------------------------------
// Raised when she reaches the sexton at the grave, or, if he is dead, when
// she is in Nashkel (the fallback in bg1/baf/bodytrade.baf). With him dead she
// finds the grave herself and reads the way north from the ruts; that journal
// entry (@6705) also carries the sexton's news, since his talk may never have
// happened.
IF ~Global("IS#BTTalk","GLOBAL",1) !Dead("IS#BTSEX")~ THEN BEGIN bt_grave
  SAY @6740 = @6741 = @6742
  IF ~~ THEN REPLY @6743 DO ~SetGlobal("IS#BT","GLOBAL",3) SetGlobal("IS#BTTalk","GLOBAL",0)~ UNSOLVED_JOURNAL @6702 GOTO bt_grave_aldren
  IF ~~ THEN REPLY @6744 DO ~SetGlobal("IS#BT","GLOBAL",3) SetGlobal("IS#BTTalk","GLOBAL",0)~ UNSOLVED_JOURNAL @6702 GOTO bt_grave_sure
  IF ~~ THEN REPLY @6745 DO ~SetGlobal("IS#BT","GLOBAL",3) SetGlobal("IS#BTTalk","GLOBAL",0)~ UNSOLVED_JOURNAL @6702 GOTO bt_grave_well
END

IF ~Global("IS#BTTalk","GLOBAL",1) Dead("IS#BTSEX")~ THEN BEGIN bt_grave_alone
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
IF ~Global("IS#BTTalk","GLOBAL",7)~ THEN BEGIN bt_car_dead
  SAY @6778 = @6779
  IF ~GlobalLT("Chapter","GLOBAL",5)~ THEN DO ~SetGlobal("IS#BT","GLOBAL",4) SetGlobal("IS#BTTalk","GLOBAL",0)~ UNSOLVED_JOURNAL @6708 EXIT
  IF ~GlobalGT("Chapter","GLOBAL",4)~ THEN DO ~SetGlobal("IS#BT","GLOBAL",4) SetGlobal("IS#BTTalk","GLOBAL",0)~ UNSOLVED_JOURNAL @6709 EXIT
END

// --- The city still closed (IS#BTTalk 2) -------------------------------------
// One line, played once (IS#BTWait), after the party leaves Beregost with the
// trail pointing to a city that opens only in Chapter 5.
IF ~Global("IS#BTTalk","GLOBAL",2)~ THEN BEGIN bt_wait
  SAY @6780
  IF ~~ THEN DO ~SetGlobal("IS#BTWait","GLOBAL",1) SetGlobal("IS#BTTalk","GLOBAL",0)~ EXIT
END

END
