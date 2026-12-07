// Isolde's romance in Shadows of Amn, appended to IS#I2J. Compiled after
// friendship.d and quest.d with EVALUATE_BUFFER (the is_i2_rom_next macro and
// the talk delay come from lib/bg2.tpa and lib/config.tpa). Text:
// bg2_romance.tra.
//
// Open to every player character: it starts from the romance reply in
// friendship talk 1 (bg2/dlg/friendship.d), which sets IS#I2RomActive 1 and
// IS#I2Rom 0. No gender, race or other-romance check anywhere. Other romances
// never block, hold or end it: if one is committed, she says so once (the
// "other romance" talk at the end of this file) and everything goes on.
//
// The override script (bg2/baf/IS#I2.baf) makes IS#I2Rom odd when the talk
// timer expires on the romance's turn, and starts the talk; every reply of a
// talk's or invitation's opening state makes it even again, restarts the timer
// and gives the next turn to the friendship track (is_i2_rom_next). The
// script then routes to the next talk; see the value map in IS#I2.baf.
//
//   Opening talks        IS#I2Rom 1, 3
//   Invitation 1         5 (19)   a confession that she likes the
//                                 protagonist's company more than she should
//   Stage 1 (trust)      9, 11, 13, 15
//   Invitation 2         17 (33)  a first kiss
//   Stage 2 (flirting,   23, 25, 27, 29
//            vulnerability)
//   Invitation 3         31 (47)  a night together after a rest, fading to
//                                 black; only once the quest is resolved
//   Stage 3 (after the   37, 39, 41, 43
//            quest)
//   Invitation 4         45 (59)  a quiet promise
//   Stage 4 (the future) 51, 53, 55, 57
// (Values in brackets: where the second offer comes if it is not made at the
// invitation's own value.)
//
// Each invitation has a first offer (IS#I2InvN 0: two accept replies set 1, a
// "not now" reply sets 2) and a second offer (IS#I2InvN 2: accept sets 1,
// decline sets 3). Invitations 1-3 have a second version of the second offer
// (is_m_iN2n) for when it comes after the next invitation and the player
// accepted that one (IS#I2Inv(N+1) 1): she reframes the question; same
// effects. Her lines never end the romance.
//
// Reactions: stage 2 talk 3 to whether she has met Aldren (IS#I2Quest < 3 or
// >= 3); stage 3 talk 2 and stage 4 talk 4 to the outcome (IS#I2Quest 10 Rest,
// 12 Mortality, 13 Acceptance; below 12 counts as Rest) and talk 2 also to an
// outcome against her wish (IS#I2Against, reconciled by then: the romance is
// frozen until the reconciliation); stage 3 talk 3 and stage 4 talk 2 to her
// faith (IS#Faith below 2 Jergal, 2 Kelemvor, above 2 doubt); stage 3 talk 4
// to whether Irenicus has taken the protagonist's soul (Chapter 5 or later:
// Spellhold is chapter 4). The opening talks raise IS#WishRest or IS#WishLife
// like friendship talks 1-5 (read by the quest when Aldren is met). Every
// branch is chosen by mutually exclusive triggers.

APPEND ~IS#I2J~

// --- Opening talk 1 (IS#I2Rom 1): why a priest of the dead ---------------
IF ~Global("IS#I2Rom","GLOBAL",1)
Global("IS#I2RomActive","GLOBAL",1)~ THEN BEGIN is_m_p1
  SAY @2330
  IF ~~ THEN REPLY @2331 DO ~%is_i2_rom_next% IncrementGlobal("IS#WishRest","GLOBAL",1)~ GOTO is_m_p1a
  IF ~~ THEN REPLY @2332 DO ~%is_i2_rom_next% IncrementGlobal("IS#WishLife","GLOBAL",1)~ GOTO is_m_p1b
  IF ~~ THEN REPLY @2333 DO ~%is_i2_rom_next%~ GOTO is_m_p1c
END

IF ~~ THEN BEGIN is_m_p1a
  SAY @2334 = @2337
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_p1b
  SAY @2335 = @2337
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_p1c
  SAY @2336 = @2337
  IF ~~ THEN EXIT
END

// --- Opening talk 2 (IS#I2Rom 3): remembered or let go --------------------
IF ~Global("IS#I2Rom","GLOBAL",3)
Global("IS#I2RomActive","GLOBAL",1)~ THEN BEGIN is_m_p2
  SAY @2350
  IF ~~ THEN REPLY @2351 DO ~%is_i2_rom_next% IncrementGlobal("IS#WishRest","GLOBAL",1)~ GOTO is_m_p2a
  IF ~~ THEN REPLY @2352 DO ~%is_i2_rom_next% IncrementGlobal("IS#WishLife","GLOBAL",1)~ GOTO is_m_p2b
  IF ~~ THEN REPLY @2353 DO ~%is_i2_rom_next%~ GOTO is_m_p2c
END

IF ~~ THEN BEGIN is_m_p2a
  SAY @2354 = @2357
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_p2b
  SAY @2355 = @2357
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_p2c
  SAY @2356 = @2357
  IF ~~ THEN EXIT
END

// --- Invitation 1: a confession -------------------------------------------
IF ~Global("IS#I2Rom","GLOBAL",5)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2Inv1","GLOBAL",0)~ THEN BEGIN is_m_i1
  SAY @2370
  IF ~~ THEN REPLY @2371 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv1","GLOBAL",1)~ GOTO is_m_i1a
  IF ~~ THEN REPLY @2372 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv1","GLOBAL",1)~ GOTO is_m_i1b
  IF ~~ THEN REPLY @2373 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv1","GLOBAL",2)~ GOTO is_m_i1c
END

IF ~OR(2)
  Global("IS#I2Rom","GLOBAL",5)
  Global("IS#I2Rom","GLOBAL",19)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2Inv1","GLOBAL",2)
!Global("IS#I2Inv2","GLOBAL",1)~ THEN BEGIN is_m_i12
  SAY @2380
  IF ~~ THEN REPLY @2381 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv1","GLOBAL",1)~ GOTO is_m_i12a
  IF ~~ THEN REPLY @2382 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv1","GLOBAL",3)~ GOTO is_m_i12b
END

// Second offer at the junction after invitation 2, when the player accepted
// that one: she reframes the question. Same effects as is_m_i12.
IF ~Global("IS#I2Rom","GLOBAL",19)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2Inv1","GLOBAL",2)
Global("IS#I2Inv2","GLOBAL",1)~ THEN BEGIN is_m_i12n
  SAY @2385
  IF ~~ THEN REPLY @2386 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv1","GLOBAL",1)~ GOTO is_m_i12na
  IF ~~ THEN REPLY @2387 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv1","GLOBAL",3)~ GOTO is_m_i12b
END

IF ~~ THEN BEGIN is_m_i1a
  SAY @2374
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_i1b
  SAY @2375
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_i1c
  SAY @2376
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_i12a
  SAY @2383
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_i12b
  SAY @2384
  IF ~~ THEN EXIT
END

// Accepted after the kiss (is_m_i12n): nothing left to stop pretending.
IF ~~ THEN BEGIN is_m_i12na
  SAY @2388
  IF ~~ THEN EXIT
END

// --- Stage 1, talk 1 (IS#I2Rom 9): the page of the living ---
IF ~Global("IS#I2Rom","GLOBAL",9)
Global("IS#I2RomActive","GLOBAL",1)~ THEN BEGIN is_m_s1a
  SAY @2400
  IF ~~ THEN REPLY @2401 DO ~%is_i2_rom_next%~ GOTO is_m_s1aa
  IF ~~ THEN REPLY @2402 DO ~%is_i2_rom_next%~ GOTO is_m_s1ab
  IF ~~ THEN REPLY @2403 DO ~%is_i2_rom_next%~ GOTO is_m_s1ac
END

IF ~~ THEN BEGIN is_m_s1aa
  SAY @2404 = @2407
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s1ab
  SAY @2405 = @2407
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s1ac
  SAY @2406 = @2407
  IF ~~ THEN EXIT
END

// --- Stage 1, talk 2 (IS#I2Rom 11): sparring ---
IF ~Global("IS#I2Rom","GLOBAL",11)
Global("IS#I2RomActive","GLOBAL",1)~ THEN BEGIN is_m_s1b
  SAY @2420
  IF ~~ THEN REPLY @2421 DO ~%is_i2_rom_next%~ GOTO is_m_s1ba
  IF ~~ THEN REPLY @2422 DO ~%is_i2_rom_next%~ GOTO is_m_s1bb
  IF ~~ THEN REPLY @2423 DO ~%is_i2_rom_next%~ GOTO is_m_s1bc
END

IF ~~ THEN BEGIN is_m_s1ba
  SAY @2424 = @2427
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s1bb
  SAY @2425 = @2427
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s1bc
  SAY @2426 = @2427
  IF ~~ THEN EXIT
END

// --- Stage 1, talk 3 (IS#I2Rom 13): the dream of digging ---
IF ~Global("IS#I2Rom","GLOBAL",13)
Global("IS#I2RomActive","GLOBAL",1)~ THEN BEGIN is_m_s1c
  SAY @2440
  IF ~~ THEN REPLY @2441 DO ~%is_i2_rom_next%~ GOTO is_m_s1ca
  IF ~~ THEN REPLY @2442 DO ~%is_i2_rom_next%~ GOTO is_m_s1cb
  IF ~~ THEN REPLY @2443 DO ~%is_i2_rom_next%~ GOTO is_m_s1cc
END

IF ~~ THEN BEGIN is_m_s1ca
  SAY @2444 = @2447
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s1cb
  SAY @2445 = @2447
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s1cc
  SAY @2446 = @2447
  IF ~~ THEN EXIT
END

// --- Stage 1, talk 4 (IS#I2Rom 15): why she chose Jergal ---
IF ~Global("IS#I2Rom","GLOBAL",15)
Global("IS#I2RomActive","GLOBAL",1)~ THEN BEGIN is_m_s1d
  SAY @2460
  IF ~~ THEN REPLY @2461 DO ~%is_i2_rom_next%~ GOTO is_m_s1da
  IF ~~ THEN REPLY @2462 DO ~%is_i2_rom_next%~ GOTO is_m_s1db
  IF ~~ THEN REPLY @2463 DO ~%is_i2_rom_next%~ GOTO is_m_s1dc
END

IF ~~ THEN BEGIN is_m_s1da
  SAY @2464 = @2467
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s1db
  SAY @2465 = @2467
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s1dc
  SAY @2466 = @2467
  IF ~~ THEN EXIT
END

// --- Invitation 2: a first kiss -------------------------------------------
IF ~Global("IS#I2Rom","GLOBAL",17)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2Inv2","GLOBAL",0)~ THEN BEGIN is_m_i2
  SAY @2480
  IF ~~ THEN REPLY @2481 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv2","GLOBAL",1)~ GOTO is_m_i2a
  IF ~~ THEN REPLY @2482 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv2","GLOBAL",1)~ GOTO is_m_i2b
  IF ~~ THEN REPLY @2483 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv2","GLOBAL",2)~ GOTO is_m_i2c
END

IF ~OR(2)
  Global("IS#I2Rom","GLOBAL",17)
  Global("IS#I2Rom","GLOBAL",33)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2Inv2","GLOBAL",2)
!Global("IS#I2Inv3","GLOBAL",1)~ THEN BEGIN is_m_i22
  SAY @2490
  IF ~~ THEN REPLY @2491 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv2","GLOBAL",1)~ GOTO is_m_i22a
  IF ~~ THEN REPLY @2492 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv2","GLOBAL",3)~ GOTO is_m_i22b
END

// Second offer at the junction after invitation 3, when the player accepted
// that one: she reframes the question. Same effects as is_m_i22.
IF ~Global("IS#I2Rom","GLOBAL",33)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2Inv2","GLOBAL",2)
Global("IS#I2Inv3","GLOBAL",1)~ THEN BEGIN is_m_i22n
  SAY @2495
  IF ~~ THEN REPLY @2496 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv2","GLOBAL",1)~ GOTO is_m_i22a
  IF ~~ THEN REPLY @2497 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv2","GLOBAL",3)~ GOTO is_m_i22b
END

IF ~~ THEN BEGIN is_m_i2a
  SAY @2484
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_i2b
  SAY @2485
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_i2c
  SAY @2486
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_i22a
  SAY @2493
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_i22b
  SAY @2494
  IF ~~ THEN EXIT
END

// --- Stage 2, talk 1 (IS#I2Rom 23): after the kiss ---
// Stage 2 can come after the night together (IS#I2Inv3 1) when the kiss was
// first declined and accepted only at its second offer; talks 1 and 3 then
// open with a version that knows it (@2508, @2549), same replies.
IF ~Global("IS#I2Rom","GLOBAL",23)
Global("IS#I2RomActive","GLOBAL",1)
!Global("IS#I2Inv3","GLOBAL",1)~ THEN BEGIN is_m_s2a
  SAY @2500
  IF ~~ THEN REPLY @2501 DO ~%is_i2_rom_next%~ GOTO is_m_s2aa
  IF ~~ THEN REPLY @2502 DO ~%is_i2_rom_next%~ GOTO is_m_s2ab
  IF ~~ THEN REPLY @2503 DO ~%is_i2_rom_next%~ GOTO is_m_s2ac
END

IF ~Global("IS#I2Rom","GLOBAL",23)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2Inv3","GLOBAL",1)~ THEN BEGIN is_m_s2a_late
  SAY @2508
  IF ~~ THEN REPLY @2501 DO ~%is_i2_rom_next%~ GOTO is_m_s2aa
  IF ~~ THEN REPLY @2502 DO ~%is_i2_rom_next%~ GOTO is_m_s2ab
  IF ~~ THEN REPLY @2503 DO ~%is_i2_rom_next%~ GOTO is_m_s2ac
END

IF ~~ THEN BEGIN is_m_s2aa
  SAY @2504 = @2507
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s2ab
  SAY @2505 = @2507
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s2ac
  SAY @2506 = @2507
  IF ~~ THEN EXIT
END

// --- Stage 2, talk 2 (IS#I2Rom 25): the arithmetic of a half-elf ---
IF ~Global("IS#I2Rom","GLOBAL",25)
Global("IS#I2RomActive","GLOBAL",1)~ THEN BEGIN is_m_s2b
  SAY @2520
  IF ~~ THEN REPLY @2521 DO ~%is_i2_rom_next%~ GOTO is_m_s2ba
  IF ~~ THEN REPLY @2522 DO ~%is_i2_rom_next%~ GOTO is_m_s2bb
  IF ~~ THEN REPLY @2523 DO ~%is_i2_rom_next%~ GOTO is_m_s2bc
END

IF ~~ THEN BEGIN is_m_s2ba
  SAY @2524 = @2527
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s2bb
  SAY @2525 = @2527
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s2bc
  SAY @2526 = @2527
  IF ~~ THEN EXIT
END

// --- Stage 2, talk 3 (IS#I2Rom 27): the buckles (before or after meeting Aldren) ---
IF ~Global("IS#I2Rom","GLOBAL",27)
Global("IS#I2RomActive","GLOBAL",1)
!Global("IS#I2Inv3","GLOBAL",1)~ THEN BEGIN is_m_s2c
  SAY @2540
  IF ~~ THEN REPLY @2541 DO ~%is_i2_rom_next%~ GOTO is_m_s2ca
  IF ~~ THEN REPLY @2542 DO ~%is_i2_rom_next%~ GOTO is_m_s2cb
  IF ~~ THEN REPLY @2543 DO ~%is_i2_rom_next%~ GOTO is_m_s2cc
END

IF ~Global("IS#I2Rom","GLOBAL",27)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2Inv3","GLOBAL",1)~ THEN BEGIN is_m_s2c_late
  SAY @2549
  IF ~~ THEN REPLY @2541 DO ~%is_i2_rom_next%~ GOTO is_m_s2ca
  IF ~~ THEN REPLY @2542 DO ~%is_i2_rom_next%~ GOTO is_m_s2cb
  IF ~~ THEN REPLY @2543 DO ~%is_i2_rom_next%~ GOTO is_m_s2cc
END

IF ~~ THEN BEGIN is_m_s2ca
  SAY @2544
  IF ~GlobalLT("IS#I2Quest","GLOBAL",3)~ THEN GOTO is_m_s2c_0
  IF ~GlobalGT("IS#I2Quest","GLOBAL",2)~ THEN GOTO is_m_s2c_1
END

IF ~~ THEN BEGIN is_m_s2cb
  SAY @2545
  IF ~GlobalLT("IS#I2Quest","GLOBAL",3)~ THEN GOTO is_m_s2c_0
  IF ~GlobalGT("IS#I2Quest","GLOBAL",2)~ THEN GOTO is_m_s2c_1
END

IF ~~ THEN BEGIN is_m_s2cc
  SAY @2546
  IF ~GlobalLT("IS#I2Quest","GLOBAL",3)~ THEN GOTO is_m_s2c_0
  IF ~GlobalGT("IS#I2Quest","GLOBAL",2)~ THEN GOTO is_m_s2c_1
END

IF ~~ THEN BEGIN is_m_s2c_0
  SAY @2547
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s2c_1
  SAY @2548
  IF ~~ THEN EXIT
END

// --- Stage 2, talk 4 (IS#I2Rom 29): Jergal gave murder away ---
IF ~Global("IS#I2Rom","GLOBAL",29)
Global("IS#I2RomActive","GLOBAL",1)~ THEN BEGIN is_m_s2d
  SAY @2560
  IF ~~ THEN REPLY @2561 DO ~%is_i2_rom_next%~ GOTO is_m_s2da
  IF ~~ THEN REPLY @2562 DO ~%is_i2_rom_next%~ GOTO is_m_s2db
  IF ~~ THEN REPLY @2563 DO ~%is_i2_rom_next%~ GOTO is_m_s2dc
END

IF ~~ THEN BEGIN is_m_s2da
  SAY @2564 = @2567
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s2db
  SAY @2565 = @2567
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s2dc
  SAY @2566 = @2567
  IF ~~ THEN EXIT
END

// --- Invitation 3: a night together, after a rest. Started by the script
// only after a rest (IS#I2RomNight 1). ---
IF ~Global("IS#I2Rom","GLOBAL",31)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2Inv3","GLOBAL",0)
Global("IS#I2RomNight","GLOBAL",1)~ THEN BEGIN is_m_i3
  SAY @2580
  IF ~~ THEN REPLY @2581 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv3","GLOBAL",1)~ GOTO is_m_i3a
  IF ~~ THEN REPLY @2582 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv3","GLOBAL",1)~ GOTO is_m_i3b
  IF ~~ THEN REPLY @2583 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv3","GLOBAL",2)~ GOTO is_m_i3c
END

IF ~OR(2)
  Global("IS#I2Rom","GLOBAL",31)
  Global("IS#I2Rom","GLOBAL",47)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2Inv3","GLOBAL",2)
Global("IS#I2RomNight","GLOBAL",1)
!Global("IS#I2Inv4","GLOBAL",1)~ THEN BEGIN is_m_i32
  SAY @2590
  IF ~~ THEN REPLY @2591 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv3","GLOBAL",1)~ GOTO is_m_i32a
  IF ~~ THEN REPLY @2592 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv3","GLOBAL",3)~ GOTO is_m_i32b
END

// Second offer at the junction after invitation 4, when the player accepted
// that one: she reframes the question. Same effects as is_m_i32.
IF ~Global("IS#I2Rom","GLOBAL",47)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2Inv3","GLOBAL",2)
Global("IS#I2RomNight","GLOBAL",1)
Global("IS#I2Inv4","GLOBAL",1)~ THEN BEGIN is_m_i32n
  SAY @2595
  IF ~~ THEN REPLY @2591 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv3","GLOBAL",1)~ GOTO is_m_i32a
  IF ~~ THEN REPLY @2592 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv3","GLOBAL",3)~ GOTO is_m_i32b
END

IF ~~ THEN BEGIN is_m_i3a
  SAY @2584
  IF ~~ THEN GOTO is_m_night
END

IF ~~ THEN BEGIN is_m_i3b
  SAY @2585
  IF ~~ THEN GOTO is_m_night
END

IF ~~ THEN BEGIN is_m_i3c
  SAY @2587
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_i32a
  SAY @2593
  IF ~~ THEN GOTO is_m_night
END

// The night itself is implied only: one line, then a fade to black and back
// that nothing interrupts (as in Elara Dawnshield's romance).
IF ~~ THEN BEGIN is_m_night
  SAY @2586
  IF ~~ THEN DO ~SetInterrupt(FALSE)
FadeToColor([20.0],0)
Wait(3)
FadeFromColor([20.0],0)
SetInterrupt(TRUE)~ EXIT
END

IF ~~ THEN BEGIN is_m_i32b
  SAY @2594
  IF ~~ THEN EXIT
END

// --- Stage 3, talk 1 (IS#I2Rom 37): the morning after ---
IF ~Global("IS#I2Rom","GLOBAL",37)
Global("IS#I2RomActive","GLOBAL",1)~ THEN BEGIN is_m_s3a
  SAY @2610
  IF ~~ THEN REPLY @2611 DO ~%is_i2_rom_next%~ GOTO is_m_s3aa
  IF ~~ THEN REPLY @2612 DO ~%is_i2_rom_next%~ GOTO is_m_s3ab
  IF ~~ THEN REPLY @2613 DO ~%is_i2_rom_next%~ GOTO is_m_s3ac
END

IF ~~ THEN BEGIN is_m_s3aa
  SAY @2614 = @2617
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s3ab
  SAY @2615 = @2617
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s3ac
  SAY @2616 = @2617
  IF ~~ THEN EXIT
END

// --- Stage 3, talk 2 (IS#I2Rom 39): Aldren, and room for happiness. One
// opening per outcome; the closing line reacts to an outcome against her wish. ---
IF ~Global("IS#I2Rom","GLOBAL",39)
Global("IS#I2RomActive","GLOBAL",1)
GlobalLT("IS#I2Quest","GLOBAL",12)~ THEN BEGIN is_m_s3b_rest
  SAY @2630
  IF ~~ THEN REPLY @2633 DO ~%is_i2_rom_next%~ GOTO is_m_s3ba
  IF ~~ THEN REPLY @2634 DO ~%is_i2_rom_next%~ GOTO is_m_s3bb
  IF ~~ THEN REPLY @2635 DO ~%is_i2_rom_next%~ GOTO is_m_s3bc
END

IF ~Global("IS#I2Rom","GLOBAL",39)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2Quest","GLOBAL",12)~ THEN BEGIN is_m_s3b_mort
  SAY @2631
  IF ~~ THEN REPLY @2633 DO ~%is_i2_rom_next%~ GOTO is_m_s3ba
  IF ~~ THEN REPLY @2634 DO ~%is_i2_rom_next%~ GOTO is_m_s3bb
  IF ~~ THEN REPLY @2635 DO ~%is_i2_rom_next%~ GOTO is_m_s3bc
END

IF ~Global("IS#I2Rom","GLOBAL",39)
Global("IS#I2RomActive","GLOBAL",1)
GlobalGT("IS#I2Quest","GLOBAL",12)~ THEN BEGIN is_m_s3b_acc
  SAY @2632
  IF ~~ THEN REPLY @2633 DO ~%is_i2_rom_next%~ GOTO is_m_s3ba
  IF ~~ THEN REPLY @2634 DO ~%is_i2_rom_next%~ GOTO is_m_s3bb
  IF ~~ THEN REPLY @2635 DO ~%is_i2_rom_next%~ GOTO is_m_s3bc
END

IF ~~ THEN BEGIN is_m_s3ba
  SAY @2636
  IF ~GlobalGT("IS#I2Against","GLOBAL",0)~ THEN GOTO is_m_s3b_0
  IF ~GlobalLT("IS#I2Against","GLOBAL",1)~ THEN GOTO is_m_s3b_1
END

IF ~~ THEN BEGIN is_m_s3bb
  SAY @2637
  IF ~GlobalGT("IS#I2Against","GLOBAL",0)~ THEN GOTO is_m_s3b_0
  IF ~GlobalLT("IS#I2Against","GLOBAL",1)~ THEN GOTO is_m_s3b_1
END

IF ~~ THEN BEGIN is_m_s3bc
  SAY @2638
  IF ~GlobalGT("IS#I2Against","GLOBAL",0)~ THEN GOTO is_m_s3b_0
  IF ~GlobalLT("IS#I2Against","GLOBAL",1)~ THEN GOTO is_m_s3b_1
END

IF ~~ THEN BEGIN is_m_s3b_0
  SAY @2639
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s3b_1
  SAY @2640
  IF ~~ THEN EXIT
END

// --- Stage 3, talk 3 (IS#I2Rom 41): a happy priest. One opening per faith. ---
IF ~Global("IS#I2Rom","GLOBAL",41)
Global("IS#I2RomActive","GLOBAL",1)
GlobalLT("IS#Faith","GLOBAL",2)~ THEN BEGIN is_m_s3c_jergal
  SAY @2660
  IF ~~ THEN REPLY @2663 DO ~%is_i2_rom_next%~ GOTO is_m_s3ca
  IF ~~ THEN REPLY @2664 DO ~%is_i2_rom_next%~ GOTO is_m_s3cb
  IF ~~ THEN REPLY @2665 DO ~%is_i2_rom_next%~ GOTO is_m_s3cc
END

IF ~Global("IS#I2Rom","GLOBAL",41)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#Faith","GLOBAL",2)~ THEN BEGIN is_m_s3c_kelemvor
  SAY @2661
  IF ~~ THEN REPLY @2663 DO ~%is_i2_rom_next%~ GOTO is_m_s3ca
  IF ~~ THEN REPLY @2664 DO ~%is_i2_rom_next%~ GOTO is_m_s3cb
  IF ~~ THEN REPLY @2665 DO ~%is_i2_rom_next%~ GOTO is_m_s3cc
END

IF ~Global("IS#I2Rom","GLOBAL",41)
Global("IS#I2RomActive","GLOBAL",1)
GlobalGT("IS#Faith","GLOBAL",2)~ THEN BEGIN is_m_s3c_doubt
  SAY @2662
  IF ~~ THEN REPLY @2663 DO ~%is_i2_rom_next%~ GOTO is_m_s3ca
  IF ~~ THEN REPLY @2664 DO ~%is_i2_rom_next%~ GOTO is_m_s3cb
  IF ~~ THEN REPLY @2665 DO ~%is_i2_rom_next%~ GOTO is_m_s3cc
END

IF ~~ THEN BEGIN is_m_s3ca
  SAY @2666 = @2669
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s3cb
  SAY @2667 = @2669
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s3cc
  SAY @2668 = @2669
  IF ~~ THEN EXIT
END

// --- Stage 3, talk 4 (IS#I2Rom 43): Irenicus, the soul and death. One
// opening before and one after Spellhold (Chapter 5 or later). ---
IF ~Global("IS#I2Rom","GLOBAL",43)
Global("IS#I2RomActive","GLOBAL",1)
GlobalLT("Chapter","GLOBAL",%is_ch_5%)~ THEN BEGIN is_m_s3d_before
  SAY @2690
  IF ~~ THEN REPLY @2692 DO ~%is_i2_rom_next%~ GOTO is_m_s3da
  IF ~~ THEN REPLY @2693 DO ~%is_i2_rom_next%~ GOTO is_m_s3db
  IF ~~ THEN REPLY @2694 DO ~%is_i2_rom_next%~ GOTO is_m_s3dc
END

IF ~Global("IS#I2Rom","GLOBAL",43)
Global("IS#I2RomActive","GLOBAL",1)
GlobalGT("Chapter","GLOBAL",%is_ch_4%)~ THEN BEGIN is_m_s3d_after
  SAY @2691
  IF ~~ THEN REPLY @2692 DO ~%is_i2_rom_next%~ GOTO is_m_s3da
  IF ~~ THEN REPLY @2693 DO ~%is_i2_rom_next%~ GOTO is_m_s3db
  IF ~~ THEN REPLY @2694 DO ~%is_i2_rom_next%~ GOTO is_m_s3dc
END

IF ~~ THEN BEGIN is_m_s3da
  SAY @2695 = @2698
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s3db
  SAY @2696 = @2698
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s3dc
  SAY @2697 = @2698
  IF ~~ THEN EXIT
END

// --- Invitation 4: a quiet promise ----------------------------------------
IF ~Global("IS#I2Rom","GLOBAL",45)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2Inv4","GLOBAL",0)~ THEN BEGIN is_m_i4
  SAY @2720
  IF ~~ THEN REPLY @2721 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv4","GLOBAL",1)~ GOTO is_m_i4a
  IF ~~ THEN REPLY @2722 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv4","GLOBAL",1)~ GOTO is_m_i4b
  IF ~~ THEN REPLY @2723 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv4","GLOBAL",2)~ GOTO is_m_i4c
END

IF ~OR(2)
  Global("IS#I2Rom","GLOBAL",45)
  Global("IS#I2Rom","GLOBAL",59)
Global("IS#I2RomActive","GLOBAL",1)
Global("IS#I2Inv4","GLOBAL",2)~ THEN BEGIN is_m_i42
  SAY @2730
  IF ~~ THEN REPLY @2731 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv4","GLOBAL",1)~ GOTO is_m_i42a
  IF ~~ THEN REPLY @2732 DO ~%is_i2_rom_next% SetGlobal("IS#I2Inv4","GLOBAL",3)~ GOTO is_m_i42b
END

IF ~~ THEN BEGIN is_m_i4a
  SAY @2724
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_i4b
  SAY @2725
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_i4c
  SAY @2726
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_i42a
  SAY @2733
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_i42b
  SAY @2734
  IF ~~ THEN EXIT
END

// --- Stage 4, talk 1 (IS#I2Rom 51): afterwards ---
IF ~Global("IS#I2Rom","GLOBAL",51)
Global("IS#I2RomActive","GLOBAL",1)~ THEN BEGIN is_m_s4a
  SAY @2740
  IF ~~ THEN REPLY @2741 DO ~%is_i2_rom_next%~ GOTO is_m_s4aa
  IF ~~ THEN REPLY @2742 DO ~%is_i2_rom_next%~ GOTO is_m_s4ab
  IF ~~ THEN REPLY @2743 DO ~%is_i2_rom_next%~ GOTO is_m_s4ac
END

IF ~~ THEN BEGIN is_m_s4aa
  SAY @2744 = @2747
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s4ab
  SAY @2745 = @2747
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s4ac
  SAY @2746 = @2747
  IF ~~ THEN EXIT
END

// --- Stage 4, talk 2 (IS#I2Rom 53): stubbornly alive (closing reacts to her faith) ---
IF ~Global("IS#I2Rom","GLOBAL",53)
Global("IS#I2RomActive","GLOBAL",1)~ THEN BEGIN is_m_s4b
  SAY @2760
  IF ~~ THEN REPLY @2761 DO ~%is_i2_rom_next%~ GOTO is_m_s4ba
  IF ~~ THEN REPLY @2762 DO ~%is_i2_rom_next%~ GOTO is_m_s4bb
  IF ~~ THEN REPLY @2763 DO ~%is_i2_rom_next%~ GOTO is_m_s4bc
END

IF ~~ THEN BEGIN is_m_s4ba
  SAY @2764
  IF ~GlobalLT("IS#Faith","GLOBAL",2)~ THEN GOTO is_m_s4b_0
  IF ~Global("IS#Faith","GLOBAL",2)~ THEN GOTO is_m_s4b_1
  IF ~GlobalGT("IS#Faith","GLOBAL",2)~ THEN GOTO is_m_s4b_2
END

IF ~~ THEN BEGIN is_m_s4bb
  SAY @2765
  IF ~GlobalLT("IS#Faith","GLOBAL",2)~ THEN GOTO is_m_s4b_0
  IF ~Global("IS#Faith","GLOBAL",2)~ THEN GOTO is_m_s4b_1
  IF ~GlobalGT("IS#Faith","GLOBAL",2)~ THEN GOTO is_m_s4b_2
END

IF ~~ THEN BEGIN is_m_s4bc
  SAY @2766
  IF ~GlobalLT("IS#Faith","GLOBAL",2)~ THEN GOTO is_m_s4b_0
  IF ~Global("IS#Faith","GLOBAL",2)~ THEN GOTO is_m_s4b_1
  IF ~GlobalGT("IS#Faith","GLOBAL",2)~ THEN GOTO is_m_s4b_2
END

IF ~~ THEN BEGIN is_m_s4b_0
  SAY @2767
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s4b_1
  SAY @2768
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s4b_2
  SAY @2769
  IF ~~ THEN EXIT
END

// --- Stage 4, talk 3 (IS#I2Rom 55): the dance ---
IF ~Global("IS#I2Rom","GLOBAL",55)
Global("IS#I2RomActive","GLOBAL",1)~ THEN BEGIN is_m_s4c
  SAY @2780
  IF ~~ THEN REPLY @2781 DO ~%is_i2_rom_next%~ GOTO is_m_s4ca
  IF ~~ THEN REPLY @2782 DO ~%is_i2_rom_next%~ GOTO is_m_s4cb
  IF ~~ THEN REPLY @2783 DO ~%is_i2_rom_next%~ GOTO is_m_s4cc
END

IF ~~ THEN BEGIN is_m_s4ca
  SAY @2784 = @2787
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s4cb
  SAY @2785 = @2787
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s4cc
  SAY @2786 = @2787
  IF ~~ THEN EXIT
END

// --- Stage 4, talk 4 (IS#I2Rom 57): the page of the living (closing reacts to the quest) ---
IF ~Global("IS#I2Rom","GLOBAL",57)
Global("IS#I2RomActive","GLOBAL",1)~ THEN BEGIN is_m_s4d
  SAY @2800
  IF ~~ THEN REPLY @2801 DO ~%is_i2_rom_next%~ GOTO is_m_s4da
  IF ~~ THEN REPLY @2802 DO ~%is_i2_rom_next%~ GOTO is_m_s4db
  IF ~~ THEN REPLY @2803 DO ~%is_i2_rom_next%~ GOTO is_m_s4dc
END

IF ~~ THEN BEGIN is_m_s4da
  SAY @2804
  IF ~GlobalLT("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_m_s4d_0
  IF ~Global("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_m_s4d_1
  IF ~GlobalGT("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_m_s4d_2
END

IF ~~ THEN BEGIN is_m_s4db
  SAY @2805
  IF ~GlobalLT("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_m_s4d_0
  IF ~Global("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_m_s4d_1
  IF ~GlobalGT("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_m_s4d_2
END

IF ~~ THEN BEGIN is_m_s4dc
  SAY @2806
  IF ~GlobalLT("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_m_s4d_0
  IF ~Global("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_m_s4d_1
  IF ~GlobalGT("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_m_s4d_2
END

IF ~~ THEN BEGIN is_m_s4d_0
  SAY @2807
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s4d_1
  SAY @2808
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_s4d_2
  SAY @2809
  IF ~~ THEN EXIT
END

// --- The "other romance" talk (IS#I2RomOther 1). Every reply only sets
// IS#I2RomOther 2 and restarts the timer; no other romance global changes.
// On EET this state is for SoA only (lib/platform.tpa, the SoA-only trigger): ToB's own other-romance
// talk (tob/dlg/talks.d) shares the counter value, and EET_end puts it after
// this one in IS#I2J. ---
IF ~Global("IS#I2RomOther","GLOBAL",1)%is_soa_only%~ THEN BEGIN is_m_o
  SAY @2310
  IF ~~ THEN REPLY @2311 DO ~SetGlobal("IS#I2RomOther","GLOBAL",2) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_m_oa
  IF ~~ THEN REPLY @2312 DO ~SetGlobal("IS#I2RomOther","GLOBAL",2) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_m_ob
  IF ~~ THEN REPLY @2313 DO ~SetGlobal("IS#I2RomOther","GLOBAL",2) RealSetGlobalTimer("IS#I2TalkTimer","GLOBAL",%is_bg2_talk_delay%)~ GOTO is_m_oc
END

IF ~~ THEN BEGIN is_m_oa
  SAY @2314 = @2317
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_ob
  SAY @2315 = @2317
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_m_oc
  SAY @2316 = @2317
  IF ~~ THEN EXIT
END

END
