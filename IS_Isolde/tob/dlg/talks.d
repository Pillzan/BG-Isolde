// Isolde's friendship talks in Throne of Bhaal, appended to IS#I25J.
// Compiled after IS#I25.d (which creates IS#I25J) with EVALUATE_BUFFER: the
// end-of-talk actions come from lib/tob.tpa. Text: tob_talks.tra.
//
// IS#I25Friend counts talks: even = waiting for the timer, odd = talk ready,
// 14 = all done. The override script (tob/baf/IS#I225.baf) makes it odd and
// starts the dialogue; every reply of a talk's opening state makes it even
// again, restarts IS#I25Timer and gives the next turn to the romance
// (IS#I2RomTurn 0), so no talk can leave the counter odd once a reply is
// chosen.
//
//   Talk 1  IS#I25Friend 1   any time      Bhaal's children and death
//   Talk 2  IS#I25Friend 3   any time      what she wants afterwards
//   Talk 3  IS#I25Friend 5   any time      her god (IS#Faith)
//   Talk 4  IS#I25Friend 7   Chapter 9+    the Throne
//   Talk 5  IS#I25Friend 9   Chapter 9+    Aldren (IS#I2Quest)
//   Talk 6  IS#I25Friend 11  Chapter 10+   her own death, and yours
//   Talk 7  IS#I25Friend 13  Chapter 10+   before the Throne
//
// Talk 1 has two openings. While the SoA quest is unresolved (IS#I2Quest
// below 10, or 11: the rite never done; also when she was first met in ToB)
// her opening (@5301) adds that she left Aldren's story unfinished in Athkatla
// and cannot go back now.
// Each opening also holds the ToB romance-opening reply, offered only while
// IS#I2RomActive is 0, with no gender, race or other-romance check. It starts
// the ToB romance (is_i25_rom_start in lib/tob.tpa: IS#I2RomActive 1, the SoA
// invitations skipped) and leads to her answer, is_t_romstart. The romance
// itself is at the end of this file.
//
// Talk 5 follows Aldren's ToB follow-up first: how it ended (IS#I25End 1-4;
// 2 splits on IS#I2Quest 12, died a mortal man, or the vision's Mortality,
// alive), or the time between Mortality's letter and rite (IS#I25Ald 2/3).
// Only while nothing has happened in ToB (IS#I25End 0) does it fall back to
// the SoA outcome (lib/tob.tpa builds the transitions).
//
// Talks 5-7 end with a cold note (@5409, @5428, @5448) while a choice against
// her wish waits for the ToB reconciliation (IS#I2Against 1 and IS#I25Recon
// 1 or 2: is_i25_cold in lib/tob.tpa), as the SoA friendship talks do.
//
// Talk 3 reacts to IS#Faith (0 Jergal, as she was before SoA or when met in
// ToB; 1 Jergal; 2 Kelemvor; 3 doubt). Talk 5 reacts to IS#I2Quest (below 3
// never found him, 3-9 found and undecided, 10 Rest, 11 Mortality pending,
// 12 Mortality done, 13 Acceptance). Every branch is chosen by mutually
// exclusive triggers.

APPEND ~IS#I25J~

// --- Talk 1: Bhaal's children and death -------------------------------------
IF ~Global("IS#I25Friend","GLOBAL",1)
!GlobalLT("IS#I2Quest","GLOBAL",10)
!Global("IS#I2Quest","GLOBAL",11)~ THEN BEGIN is_t1
  SAY @5300
  IF ~~ THEN REPLY @5302 DO ~%is_i25_friend_next%~ GOTO is_t1_a
  IF ~~ THEN REPLY @5303 DO ~%is_i25_friend_next%~ GOTO is_t1_b
  IF ~~ THEN REPLY @5304 DO ~%is_i25_friend_next%~ GOTO is_t1_c
  IF ~Global("IS#I2RomActive","GLOBAL",0)~ THEN REPLY @5310 DO ~%is_i25_friend_next% %is_i25_rom_start%~ GOTO is_t_romstart
END

IF ~Global("IS#I25Friend","GLOBAL",1)
OR(2)
GlobalLT("IS#I2Quest","GLOBAL",10)
Global("IS#I2Quest","GLOBAL",11)~ THEN BEGIN is_t1_open
  SAY @5301
  IF ~~ THEN REPLY @5302 DO ~%is_i25_friend_next%~ GOTO is_t1_a
  IF ~~ THEN REPLY @5303 DO ~%is_i25_friend_next%~ GOTO is_t1_b
  IF ~~ THEN REPLY @5304 DO ~%is_i25_friend_next%~ GOTO is_t1_c
  IF ~Global("IS#I2RomActive","GLOBAL",0)~ THEN REPLY @5310 DO ~%is_i25_friend_next% %is_i25_rom_start%~ GOTO is_t_romstart
END

IF ~~ THEN BEGIN is_t1_a
  SAY @5305 = @5308
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_t1_b
  SAY @5306 = @5308
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_t1_c
  SAY @5307 = @5308
  IF ~~ THEN EXIT
END

// ToB romance opening: her answer. The reply has started the romance.
IF ~~ THEN BEGIN is_t_romstart
  SAY @5311
  IF ~~ THEN EXIT
END

// --- Talk 2: what she wants afterwards --------------------------------------
IF ~Global("IS#I25Friend","GLOBAL",3)~ THEN BEGIN is_t2
  SAY @5320
  IF ~~ THEN REPLY @5321 DO ~%is_i25_friend_next%~ GOTO is_t2_a
  IF ~~ THEN REPLY @5322 DO ~%is_i25_friend_next%~ GOTO is_t2_b
  IF ~~ THEN REPLY @5323 DO ~%is_i25_friend_next%~ GOTO is_t2_c
END

IF ~~ THEN BEGIN is_t2_a
  SAY @5324 = @5327
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_t2_b
  SAY @5325 = @5327
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_t2_c
  SAY @5326 = @5327
  IF ~~ THEN EXIT
END

// --- Talk 3: her god (reacts to her faith) ----------------------------------
IF ~Global("IS#I25Friend","GLOBAL",5)~ THEN BEGIN is_t3
  SAY @5340
  IF ~~ THEN REPLY @5341 DO ~%is_i25_friend_next%~ GOTO is_t3_a
  IF ~~ THEN REPLY @5342 DO ~%is_i25_friend_next%~ GOTO is_t3_b
  IF ~~ THEN REPLY @5343 DO ~%is_i25_friend_next%~ GOTO is_t3_c
END

IF ~~ THEN BEGIN is_t3_a
  SAY @5344
  IF ~Global("IS#Faith","GLOBAL",0)~ THEN GOTO is_t3_f0
  IF ~Global("IS#Faith","GLOBAL",1)~ THEN GOTO is_t3_f1
  IF ~Global("IS#Faith","GLOBAL",2)~ THEN GOTO is_t3_f2
  IF ~GlobalGT("IS#Faith","GLOBAL",2)~ THEN GOTO is_t3_f3
END

IF ~~ THEN BEGIN is_t3_b
  SAY @5345
  IF ~Global("IS#Faith","GLOBAL",0)~ THEN GOTO is_t3_f0
  IF ~Global("IS#Faith","GLOBAL",1)~ THEN GOTO is_t3_f1
  IF ~Global("IS#Faith","GLOBAL",2)~ THEN GOTO is_t3_f2
  IF ~GlobalGT("IS#Faith","GLOBAL",2)~ THEN GOTO is_t3_f3
END

IF ~~ THEN BEGIN is_t3_c
  SAY @5346
  IF ~Global("IS#Faith","GLOBAL",0)~ THEN GOTO is_t3_f0
  IF ~Global("IS#Faith","GLOBAL",1)~ THEN GOTO is_t3_f1
  IF ~Global("IS#Faith","GLOBAL",2)~ THEN GOTO is_t3_f2
  IF ~GlobalGT("IS#Faith","GLOBAL",2)~ THEN GOTO is_t3_f3
END

IF ~~ THEN BEGIN is_t3_f0
  SAY @5347 = @5351
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_t3_f1
  SAY @5348 = @5351
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_t3_f2
  SAY @5349 = @5351
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_t3_f3
  SAY @5350 = @5351
  IF ~~ THEN EXIT
END

// --- Talk 4: the Throne -----------------------------------------------------
IF ~Global("IS#I25Friend","GLOBAL",7)~ THEN BEGIN is_t4
  SAY @5370
  IF ~~ THEN REPLY @5371 DO ~%is_i25_friend_next%~ GOTO is_t4_a
  IF ~~ THEN REPLY @5372 DO ~%is_i25_friend_next%~ GOTO is_t4_b
  IF ~~ THEN REPLY @5373 DO ~%is_i25_friend_next%~ GOTO is_t4_c
END

IF ~~ THEN BEGIN is_t4_a
  SAY @5374 = @5377
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_t4_b
  SAY @5375 = @5377
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_t4_c
  SAY @5376 = @5377
  IF ~~ THEN EXIT
END

// --- Talk 5: Aldren (reacts to the quest) -----------------------------------
IF ~Global("IS#I25Friend","GLOBAL",9)~ THEN BEGIN is_t5
  SAY @5390
  IF ~~ THEN REPLY @5391 DO ~%is_i25_friend_next%~ GOTO is_t5_a
  IF ~~ THEN REPLY @5392 DO ~%is_i25_friend_next%~ GOTO is_t5_b
  IF ~~ THEN REPLY @5393 DO ~%is_i25_friend_next%~ GOTO is_t5_c
END

IF ~~ THEN BEGIN is_t5_a
  SAY @5394
%is_i25_t5_branch%END

IF ~~ THEN BEGIN is_t5_b
  SAY @5395
%is_i25_t5_branch%END

IF ~~ THEN BEGIN is_t5_c
  SAY @5396
%is_i25_t5_branch%END

IF ~~ THEN BEGIN is_t5_lost
  SAY @5397 = @5403
  IF ~%is_i25_cold%~ THEN GOTO is_t5_cold
  IF ~%is_i25_not_cold%~ THEN EXIT
END

IF ~~ THEN BEGIN is_t5_open
  SAY @5398 = @5403
  IF ~%is_i25_cold%~ THEN GOTO is_t5_cold
  IF ~%is_i25_not_cold%~ THEN EXIT
END

IF ~~ THEN BEGIN is_t5_rest
  SAY @5399 = @5403
  IF ~%is_i25_cold%~ THEN GOTO is_t5_cold
  IF ~%is_i25_not_cold%~ THEN EXIT
END

IF ~~ THEN BEGIN is_t5_pending
  SAY @5400 = @5403
  IF ~%is_i25_cold%~ THEN GOTO is_t5_cold
  IF ~%is_i25_not_cold%~ THEN EXIT
END

IF ~~ THEN BEGIN is_t5_mortal
  SAY @5401 = @5403
  IF ~%is_i25_cold%~ THEN GOTO is_t5_cold
  IF ~%is_i25_not_cold%~ THEN EXIT
END

IF ~~ THEN BEGIN is_t5_accept
  SAY @5402 = @5403
  IF ~%is_i25_cold%~ THEN GOTO is_t5_cold
  IF ~%is_i25_not_cold%~ THEN EXIT
END

// After Aldren's follow-up in ToB (tob/dlg/aldren.d), by how it ended.
IF ~~ THEN BEGIN is_t5_died
  SAY @5404 = @5403
  IF ~%is_i25_cold%~ THEN GOTO is_t5_cold
  IF ~%is_i25_not_cold%~ THEN EXIT
END

IF ~~ THEN BEGIN is_t5_lives
  SAY @5405 = @5403
  IF ~%is_i25_cold%~ THEN GOTO is_t5_cold
  IF ~%is_i25_not_cold%~ THEN EXIT
END

IF ~~ THEN BEGIN is_t5_laid
  SAY @5406 = @5403
  IF ~%is_i25_cold%~ THEN GOTO is_t5_cold
  IF ~%is_i25_not_cold%~ THEN EXIT
END

IF ~~ THEN BEGIN is_t5_letter
  SAY @5407 = @5403
  IF ~%is_i25_cold%~ THEN GOTO is_t5_cold
  IF ~%is_i25_not_cold%~ THEN EXIT
END

IF ~~ THEN BEGIN is_t5_spared
  SAY @5408 = @5403
  IF ~%is_i25_cold%~ THEN GOTO is_t5_cold
  IF ~%is_i25_not_cold%~ THEN EXIT
END

// Cold note: a choice against her wish not yet reconciled in ToB.
IF ~~ THEN BEGIN is_t5_cold
  SAY @5409
  IF ~~ THEN EXIT
END

// --- Talk 6: her own death, and yours ---------------------------------------
IF ~Global("IS#I25Friend","GLOBAL",11)~ THEN BEGIN is_t6
  SAY @5420
  IF ~~ THEN REPLY @5421 DO ~%is_i25_friend_next%~ GOTO is_t6_a
  IF ~~ THEN REPLY @5422 DO ~%is_i25_friend_next%~ GOTO is_t6_b
  IF ~~ THEN REPLY @5423 DO ~%is_i25_friend_next%~ GOTO is_t6_c
END

IF ~~ THEN BEGIN is_t6_a
  SAY @5424 = @5427
  IF ~%is_i25_cold%~ THEN GOTO is_t6_cold
  IF ~%is_i25_not_cold%~ THEN EXIT
END

IF ~~ THEN BEGIN is_t6_b
  SAY @5425 = @5427
  IF ~%is_i25_cold%~ THEN GOTO is_t6_cold
  IF ~%is_i25_not_cold%~ THEN EXIT
END

IF ~~ THEN BEGIN is_t6_c
  SAY @5426 = @5427
  IF ~%is_i25_cold%~ THEN GOTO is_t6_cold
  IF ~%is_i25_not_cold%~ THEN EXIT
END

IF ~~ THEN BEGIN is_t6_cold
  SAY @5428
  IF ~~ THEN EXIT
END

// --- Talk 7: before the Throne ----------------------------------------------
IF ~Global("IS#I25Friend","GLOBAL",13)~ THEN BEGIN is_t7
  SAY @5440
  IF ~~ THEN REPLY @5441 DO ~%is_i25_friend_next%~ GOTO is_t7_a
  IF ~~ THEN REPLY @5442 DO ~%is_i25_friend_next%~ GOTO is_t7_b
  IF ~~ THEN REPLY @5443 DO ~%is_i25_friend_next%~ GOTO is_t7_c
END

IF ~~ THEN BEGIN is_t7_a
  SAY @5444 = @5447
  IF ~%is_i25_cold%~ THEN GOTO is_t7_cold
  IF ~%is_i25_not_cold%~ THEN EXIT
END

IF ~~ THEN BEGIN is_t7_b
  SAY @5445 = @5447
  IF ~%is_i25_cold%~ THEN GOTO is_t7_cold
  IF ~%is_i25_not_cold%~ THEN EXIT
END

IF ~~ THEN BEGIN is_t7_c
  SAY @5446 = @5447
  IF ~%is_i25_cold%~ THEN GOTO is_t7_cold
  IF ~%is_i25_not_cold%~ THEN EXIT
END

IF ~~ THEN BEGIN is_t7_cold
  SAY @5448
  IF ~~ THEN EXIT
END

// =============================================================================
// THE ROMANCE IN THRONE OF BHAAL. Text: tob_talks.tra @5500-@5799.
//
// The override script (tob/baf/IS#I225.baf) makes IS#I25Rom odd when the timer
// expires on the romance's turn and starts the item; every reply of an item's
// opening state makes it even again, restarts the timer and gives the next
// turn to friendship (is_i25_rom_next), or, for a re-offer, goes back to 4
// (is_i25_reoffer_next). The value map is in IS#I225.baf.
//
//   Talk 1        IS#I25Rom 1    the Throne: her fear of losing you to it
//   Talk 2        3              what a priest of the dead wants from a long
//                                life (IS#Faith)
//   Re-offers     5              an SoA invitation declined once (IS#I2Inv1-4
//                                2), offered one last time: accept 1,
//                                decline 3; the lowest first
//   Invitation 5  7 (9)          a promise to stay
//   Talk 3        11             accepting happiness
//   Talk 4        13             making room: Aldren's ending (IS#I25End)
//   Talk 5        15             the last road
//   Invitation 6  17 (19)        the night before the final battle, after a
//                                rest (IS#I2RomNight 1), fading to black
//   Talk 6        21             the morning after
// (In brackets: the second offer, IS#I2InvN 2: accept 1, decline 3. First
// offers: two replies accept, 1, one declines, 2.)
//
// Her lines never end the romance; only the script's ending block does, and
// another romance never does. The other-romance talk (IS#I2RomOther 1) only
// says she has noticed. Every branch is chosen by mutually exclusive triggers.
// =============================================================================

// --- Talk 1 (IS#I25Rom 1): the Throne ----------------------------------------
IF ~Global("IS#I25Rom","GLOBAL",1)
Global("IS#I2RomActive","GLOBAL",1)~ THEN BEGIN is_r1
  SAY @5500
  IF ~~ THEN REPLY @5501 DO ~%is_i25_rom_next%~ GOTO is_r1_a
  IF ~~ THEN REPLY @5502 DO ~%is_i25_rom_next%~ GOTO is_r1_b
  IF ~~ THEN REPLY @5503 DO ~%is_i25_rom_next%~ GOTO is_r1_c
END

IF ~~ THEN BEGIN is_r1_a
  SAY @5504 = @5507
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_r1_b
  SAY @5505 = @5507
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_r1_c
  SAY @5506 = @5507
  IF ~~ THEN EXIT
END

// --- Talk 2 (IS#I25Rom 3): a long life (reacts to her faith) -----------------
IF ~Global("IS#I25Rom","GLOBAL",3)
Global("IS#I2RomActive","GLOBAL",1)~ THEN BEGIN is_r2
  SAY @5510
  IF ~~ THEN REPLY @5511 DO ~%is_i25_rom_next%~ GOTO is_r2_a
  IF ~~ THEN REPLY @5512 DO ~%is_i25_rom_next%~ GOTO is_r2_b
  IF ~~ THEN REPLY @5513 DO ~%is_i25_rom_next%~ GOTO is_r2_c
END

IF ~~ THEN BEGIN is_r2_a
  SAY @5514
  IF ~GlobalLT("IS#Faith","GLOBAL",2)~ THEN GOTO is_r2_f1
  IF ~Global("IS#Faith","GLOBAL",2)~ THEN GOTO is_r2_f2
  IF ~GlobalGT("IS#Faith","GLOBAL",2)~ THEN GOTO is_r2_f3
END

IF ~~ THEN BEGIN is_r2_b
  SAY @5515
  IF ~GlobalLT("IS#Faith","GLOBAL",2)~ THEN GOTO is_r2_f1
  IF ~Global("IS#Faith","GLOBAL",2)~ THEN GOTO is_r2_f2
  IF ~GlobalGT("IS#Faith","GLOBAL",2)~ THEN GOTO is_r2_f3
END

IF ~~ THEN BEGIN is_r2_c
  SAY @5516
  IF ~GlobalLT("IS#Faith","GLOBAL",2)~ THEN GOTO is_r2_f1
  IF ~Global("IS#Faith","GLOBAL",2)~ THEN GOTO is_r2_f2
  IF ~GlobalGT("IS#Faith","GLOBAL",2)~ THEN GOTO is_r2_f3
END

IF ~~ THEN BEGIN is_r2_f1
  SAY @5517
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_r2_f2
  SAY @5518
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_r2_f3
  SAY @5519
  IF ~~ THEN EXIT
END

// --- Re-offers (IS#I25Rom 5): an SoA invitation declined once, one last time.
// The first one still at 2 is offered; the script raises the next. ----------

// SoA invitation 1 (a confession).
IF ~Global("IS#I25Rom","GLOBAL",5)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2Inv1","GLOBAL",2)~ THEN BEGIN is_rr1
  SAY @5530
  IF ~~ THEN REPLY @5531 DO ~%is_i25_reoffer_next% SetGlobal("IS#I2Inv1","GLOBAL",1)~ GOTO is_rr1_y
  IF ~~ THEN REPLY @5532 DO ~%is_i25_reoffer_next% SetGlobal("IS#I2Inv1","GLOBAL",3)~ GOTO is_rr1_n
END

IF ~~ THEN BEGIN is_rr1_y
  SAY @5533
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_rr1_n
  SAY @5534
  IF ~~ THEN EXIT
END

// SoA invitation 2 (a first kiss).
IF ~Global("IS#I25Rom","GLOBAL",5)
Global("IS#I2RomActive","GLOBAL",1)
!Global("IS#I2Inv1","GLOBAL",2)
Global("IS#I2Inv2","GLOBAL",2)~ THEN BEGIN is_rr2
  SAY @5535
  IF ~~ THEN REPLY @5536 DO ~%is_i25_reoffer_next% SetGlobal("IS#I2Inv2","GLOBAL",1)~ GOTO is_rr2_y
  IF ~~ THEN REPLY @5537 DO ~%is_i25_reoffer_next% SetGlobal("IS#I2Inv2","GLOBAL",3)~ GOTO is_rr2_n
END

IF ~~ THEN BEGIN is_rr2_y
  SAY @5538
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_rr2_n
  SAY @5539
  IF ~~ THEN EXIT
END

// SoA invitation 3 (a night together).
IF ~Global("IS#I25Rom","GLOBAL",5)
Global("IS#I2RomActive","GLOBAL",1)
!Global("IS#I2Inv1","GLOBAL",2)
!Global("IS#I2Inv2","GLOBAL",2)
Global("IS#I2Inv3","GLOBAL",2)~ THEN BEGIN is_rr3
  SAY @5540
  IF ~~ THEN REPLY @5541 DO ~%is_i25_reoffer_next% SetGlobal("IS#I2Inv3","GLOBAL",1)~ GOTO is_rr3_y
  IF ~~ THEN REPLY @5542 DO ~%is_i25_reoffer_next% SetGlobal("IS#I2Inv3","GLOBAL",3)~ GOTO is_rr3_n
END

IF ~~ THEN BEGIN is_rr3_y
  SAY @5543
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_rr3_n
  SAY @5544
  IF ~~ THEN EXIT
END

// SoA invitation 4 (a quiet promise).
IF ~Global("IS#I25Rom","GLOBAL",5)
Global("IS#I2RomActive","GLOBAL",1)
!Global("IS#I2Inv1","GLOBAL",2)
!Global("IS#I2Inv2","GLOBAL",2)
!Global("IS#I2Inv3","GLOBAL",2)
Global("IS#I2Inv4","GLOBAL",2)~ THEN BEGIN is_rr4
  SAY @5545
  IF ~~ THEN REPLY @5546 DO ~%is_i25_reoffer_next% SetGlobal("IS#I2Inv4","GLOBAL",1)~ GOTO is_rr4_y
  IF ~~ THEN REPLY @5547 DO ~%is_i25_reoffer_next% SetGlobal("IS#I2Inv4","GLOBAL",3)~ GOTO is_rr4_n
END

IF ~~ THEN BEGIN is_rr4_y
  SAY @5548
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_rr4_n
  SAY @5549
  IF ~~ THEN EXIT
END

// --- Invitation 5 (IS#I25Rom 7, second offer 9): a promise to stay ----------
IF ~Global("IS#I25Rom","GLOBAL",7)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2Inv5","GLOBAL",0)~ THEN BEGIN is_ri5
  SAY @5550
  IF ~~ THEN REPLY @5551 DO ~%is_i25_rom_next% SetGlobal("IS#I2Inv5","GLOBAL",1)~ GOTO is_ri5_a
  IF ~~ THEN REPLY @5552 DO ~%is_i25_rom_next% SetGlobal("IS#I2Inv5","GLOBAL",1)~ GOTO is_ri5_b
  IF ~~ THEN REPLY @5553 DO ~%is_i25_rom_next% SetGlobal("IS#I2Inv5","GLOBAL",2)~ GOTO is_ri5_c
END

IF ~~ THEN BEGIN is_ri5_a
  SAY @5554
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_ri5_b
  SAY @5555
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_ri5_c
  SAY @5556
  IF ~~ THEN EXIT
END

IF ~Global("IS#I25Rom","GLOBAL",9)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2Inv5","GLOBAL",2)~ THEN BEGIN is_ri52
  SAY @5560
  IF ~~ THEN REPLY @5561 DO ~%is_i25_rom_next% SetGlobal("IS#I2Inv5","GLOBAL",1)~ GOTO is_ri52_a
  IF ~~ THEN REPLY @5562 DO ~%is_i25_rom_next% SetGlobal("IS#I2Inv5","GLOBAL",3)~ GOTO is_ri52_b
END

IF ~~ THEN BEGIN is_ri52_a
  SAY @5563
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_ri52_b
  SAY @5564
  IF ~~ THEN EXIT
END

// --- Talk 3 (IS#I25Rom 11): accepting happiness ------------------------------
IF ~Global("IS#I25Rom","GLOBAL",11)
Global("IS#I2RomActive","GLOBAL",1)~ THEN BEGIN is_r3
  SAY @5570
  IF ~~ THEN REPLY @5571 DO ~%is_i25_rom_next%~ GOTO is_r3_a
  IF ~~ THEN REPLY @5572 DO ~%is_i25_rom_next%~ GOTO is_r3_b
  IF ~~ THEN REPLY @5573 DO ~%is_i25_rom_next%~ GOTO is_r3_c
END

IF ~~ THEN BEGIN is_r3_a
  SAY @5574 = @5577
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_r3_b
  SAY @5575 = @5577
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_r3_c
  SAY @5576 = @5577
  IF ~~ THEN EXIT
END

// --- Talk 4 (IS#I25Rom 13): making room (reacts to Aldren's ToB ending, or
// to the SoA outcome while nothing has happened in ToB: is_i25_r4_branch) ----
IF ~Global("IS#I25Rom","GLOBAL",13)
Global("IS#I2RomActive","GLOBAL",1)~ THEN BEGIN is_r4
  SAY @5580
  IF ~~ THEN REPLY @5581 DO ~%is_i25_rom_next%~ GOTO is_r4_a
  IF ~~ THEN REPLY @5582 DO ~%is_i25_rom_next%~ GOTO is_r4_b
  IF ~~ THEN REPLY @5583 DO ~%is_i25_rom_next%~ GOTO is_r4_c
END

IF ~~ THEN BEGIN is_r4_a
  SAY @5584
%is_i25_r4_branch%END

IF ~~ THEN BEGIN is_r4_b
  SAY @5585
%is_i25_r4_branch%END

IF ~~ THEN BEGIN is_r4_c
  SAY @5586
%is_i25_r4_branch%END

IF ~~ THEN BEGIN is_r4_e0
  SAY @5587
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_r4_e1
  SAY @5588
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_r4_e2
  SAY @5589
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_r4_e4
  SAY @5590
  IF ~~ THEN EXIT
END

// --- Talk 5 (IS#I25Rom 15): the last road ------------------------------------
IF ~Global("IS#I25Rom","GLOBAL",15)
Global("IS#I2RomActive","GLOBAL",1)~ THEN BEGIN is_r5
  SAY @5600
  IF ~~ THEN REPLY @5601 DO ~%is_i25_rom_next%~ GOTO is_r5_a
  IF ~~ THEN REPLY @5602 DO ~%is_i25_rom_next%~ GOTO is_r5_b
  IF ~~ THEN REPLY @5603 DO ~%is_i25_rom_next%~ GOTO is_r5_c
END

IF ~~ THEN BEGIN is_r5_a
  SAY @5604 = @5607
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_r5_b
  SAY @5605 = @5607
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_r5_c
  SAY @5606 = @5607
  IF ~~ THEN EXIT
END

// --- Invitation 6 (IS#I25Rom 17, second offer 19): the night before the final
// battle. Started only by the script's night block after a rest, never in
// AR6200 (IS#I2RomNight 1). Fades to black. ------------------------------
IF ~Global("IS#I25Rom","GLOBAL",17)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2Inv6","GLOBAL",0)
Global("IS#I2RomNight","GLOBAL",1)~ THEN BEGIN is_ri6
  SAY @5610
  IF ~~ THEN REPLY @5611 DO ~%is_i25_rom_next% SetGlobal("IS#I2Inv6","GLOBAL",1)~ GOTO is_ri6_a
  IF ~~ THEN REPLY @5612 DO ~%is_i25_rom_next% SetGlobal("IS#I2Inv6","GLOBAL",1)~ GOTO is_ri6_b
  IF ~~ THEN REPLY @5613 DO ~%is_i25_rom_next% SetGlobal("IS#I2Inv6","GLOBAL",2)~ GOTO is_ri6_c
END

IF ~~ THEN BEGIN is_ri6_a
  SAY @5614 = @5617
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_ri6_b
  SAY @5615 = @5617
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_ri6_c
  SAY @5616
  IF ~~ THEN EXIT
END

IF ~Global("IS#I25Rom","GLOBAL",19)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2Inv6","GLOBAL",2)
Global("IS#I2RomNight","GLOBAL",1)~ THEN BEGIN is_ri62
  SAY @5620
  IF ~~ THEN REPLY @5621 DO ~%is_i25_rom_next% SetGlobal("IS#I2Inv6","GLOBAL",1)~ GOTO is_ri62_a
  IF ~~ THEN REPLY @5622 DO ~%is_i25_rom_next% SetGlobal("IS#I2Inv6","GLOBAL",3)~ GOTO is_ri62_b
END

IF ~~ THEN BEGIN is_ri62_a
  SAY @5623 = @5617
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_ri62_b
  SAY @5624
  IF ~~ THEN EXIT
END

// --- Talk 6 (IS#I25Rom 21): the morning after --------------------------------
IF ~Global("IS#I25Rom","GLOBAL",21)
Global("IS#I2RomActive","GLOBAL",1)~ THEN BEGIN is_r6
  SAY @5630
  IF ~~ THEN REPLY @5631 DO ~%is_i25_rom_next%~ GOTO is_r6_a
  IF ~~ THEN REPLY @5632 DO ~%is_i25_rom_next%~ GOTO is_r6_b
  IF ~~ THEN REPLY @5633 DO ~%is_i25_rom_next%~ GOTO is_r6_c
END

IF ~~ THEN BEGIN is_r6_a
  SAY @5634 = @5637
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_r6_b
  SAY @5635 = @5637
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_r6_c
  SAY @5636 = @5637
  IF ~~ THEN EXIT
END

// --- The other-romance talk (IS#I2RomOther 1). Every reply only sets
// IS#I2RomOther 2 and restarts the timer; no other romance global changes. ---
IF ~Global("IS#I2RomOther","GLOBAL",1)~ THEN BEGIN is_ro
  SAY @5650
  IF ~~ THEN REPLY @5651 DO ~%is_i25_romother_done%~ GOTO is_ro_a
  IF ~~ THEN REPLY @5652 DO ~%is_i25_romother_done%~ GOTO is_ro_b
  IF ~~ THEN REPLY @5653 DO ~%is_i25_romother_done%~ GOTO is_ro_c
END

IF ~~ THEN BEGIN is_ro_a
  SAY @5654 = @5657
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_ro_b
  SAY @5655 = @5657
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_ro_c
  SAY @5656 = @5657
  IF ~~ THEN EXIT
END

END
