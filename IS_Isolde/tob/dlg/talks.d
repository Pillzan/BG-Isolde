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
// her opening (@5301) adds that Aldren still waits in Athkatla and she cannot
// go back now.
// Each opening also holds the ToB romance-opening reply, offered only while
// IS#I2RomActive is 0. It leads to the stub state is_t_romstart, which sets
// nothing; the romance component fills it.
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
  IF ~Global("IS#I2RomActive","GLOBAL",0)~ THEN REPLY @5310 DO ~%is_i25_friend_next%~ GOTO is_t_romstart
END

IF ~Global("IS#I25Friend","GLOBAL",1)
OR(2)
GlobalLT("IS#I2Quest","GLOBAL",10)
Global("IS#I2Quest","GLOBAL",11)~ THEN BEGIN is_t1_open
  SAY @5301
  IF ~~ THEN REPLY @5302 DO ~%is_i25_friend_next%~ GOTO is_t1_a
  IF ~~ THEN REPLY @5303 DO ~%is_i25_friend_next%~ GOTO is_t1_b
  IF ~~ THEN REPLY @5304 DO ~%is_i25_friend_next%~ GOTO is_t1_c
  IF ~Global("IS#I2RomActive","GLOBAL",0)~ THEN REPLY @5310 DO ~%is_i25_friend_next%~ GOTO is_t_romstart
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

// ToB romance opening: a stub. One plain line, sets nothing.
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
  IF ~GlobalLT("IS#I2Quest","GLOBAL",3)~ THEN GOTO is_t5_lost
  IF ~GlobalGT("IS#I2Quest","GLOBAL",2)
GlobalLT("IS#I2Quest","GLOBAL",10)~ THEN GOTO is_t5_open
  IF ~Global("IS#I2Quest","GLOBAL",10)~ THEN GOTO is_t5_rest
  IF ~Global("IS#I2Quest","GLOBAL",11)~ THEN GOTO is_t5_pending
  IF ~Global("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_t5_mortal
  IF ~GlobalGT("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_t5_accept
END

IF ~~ THEN BEGIN is_t5_b
  SAY @5395
  IF ~GlobalLT("IS#I2Quest","GLOBAL",3)~ THEN GOTO is_t5_lost
  IF ~GlobalGT("IS#I2Quest","GLOBAL",2)
GlobalLT("IS#I2Quest","GLOBAL",10)~ THEN GOTO is_t5_open
  IF ~Global("IS#I2Quest","GLOBAL",10)~ THEN GOTO is_t5_rest
  IF ~Global("IS#I2Quest","GLOBAL",11)~ THEN GOTO is_t5_pending
  IF ~Global("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_t5_mortal
  IF ~GlobalGT("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_t5_accept
END

IF ~~ THEN BEGIN is_t5_c
  SAY @5396
  IF ~GlobalLT("IS#I2Quest","GLOBAL",3)~ THEN GOTO is_t5_lost
  IF ~GlobalGT("IS#I2Quest","GLOBAL",2)
GlobalLT("IS#I2Quest","GLOBAL",10)~ THEN GOTO is_t5_open
  IF ~Global("IS#I2Quest","GLOBAL",10)~ THEN GOTO is_t5_rest
  IF ~Global("IS#I2Quest","GLOBAL",11)~ THEN GOTO is_t5_pending
  IF ~Global("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_t5_mortal
  IF ~GlobalGT("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_t5_accept
END

IF ~~ THEN BEGIN is_t5_lost
  SAY @5397 = @5403
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_t5_open
  SAY @5398 = @5403
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_t5_rest
  SAY @5399 = @5403
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_t5_pending
  SAY @5400 = @5403
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_t5_mortal
  SAY @5401 = @5403
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_t5_accept
  SAY @5402 = @5403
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
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_t6_b
  SAY @5425 = @5427
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_t6_c
  SAY @5426 = @5427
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
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_t7_b
  SAY @5445 = @5447
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_t7_c
  SAY @5446 = @5447
  IF ~~ THEN EXIT
END

END
