// "The Body Trade": the quest NPCs' dialogues and Isolde's quest talks,
// appended to IS#ISOLJ. Compiled with EVALUATE_BUFFER (lib/bodytrade.tpa).
//
//   IS#BT      quest stage (0 none ... 10 done)
//   IS#BTTalk  Isolde's quest talk ready: 1 grave (sexton alive or dead)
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

END
