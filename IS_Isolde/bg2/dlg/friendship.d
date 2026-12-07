// Isolde's friendship talks in Shadows of Amn, appended to IS#I2J.
// Compiled after IS#I2.d (which creates IS#I2J) with EVALUATE_BUFFER:
// %is_i2_friend_next% comes from lib/bg2.tpa. Text: bg2_friendship.tra.
//
// IS#I2Friend counts talks: even = waiting for the timer, odd = talk ready,
// 20 = all done. The override script (bg2/baf/IS#I2.baf) makes it odd and
// starts the dialogue; every reply of a talk's opening state makes it even
// again and restarts IS#I2TalkTimer (%is_i2_friend_next%), so no talk can
// leave the counter odd once a reply is chosen.
//
//   Talks 1-5  IS#I2Friend 1,3,5,7,9     any time
//   Talks 6-10 IS#I2Friend 11,13,...,19  only once IS#I2Quest >= 3 (Aldren met)
//
// Talks 1-5 each have one reply that raises IS#WishRest (faith, duty, letting
// go) and one that raises IS#WishLife (love, hope, second chances); the quest
// reads them to decide what she wishes for. Talk 5 is about what she would do
// if she found Aldren; if it plays after she has met him (IS#I2Quest >= 3) it
// looks back instead.
//
// Talks 6, 8 and 10 react to the quest (IS#I2Quest: below 10 undecided, 10
// Rest, 11 Mortality pending, 12 Mortality done, 13 Acceptance); talks 7 and 9
// react to her faith (IS#Faith: 0 or 1 Jergal, 2 Kelemvor, 3 doubt). While
// the quest's outcome went against her wish and she has not been reconciled
// (IS#I2Against 1 and IS#I2Recon < 3, bg2/dlg/quest.d) talks 6-10 end with a
// cold note, romance or not. Every branch is chosen by mutually exclusive
// triggers.
//
// Talk 1 also holds the romance-start reply: open to every player character
// (no gender, race, class or other-romance check), offered only while the
// romance has not started (IS#I2RomActive 0). It sets IS#I2RomActive 1 and
// IS#I2Rom 0 (the first romance talk waits for the timer) and, like the other
// replies, raises IS#I2Friend and restarts the timer. Her reaction, state
// is_f1_rom, is the start of the romance (text in bg2_romance.tra; the romance
// itself is bg2/dlg/romance.d).
//
// With IS#FlirtEnd 1 (EET: BG1 talk 9) another reply takes its place, with the
// same actions and her own answer, is_f1_rom_bg1 (bg1_flirt.tra); on BG2:EE the
// BG1 global is always 0. The flirt never starts the romance by itself.

APPEND ~IS#I2J~

// --- Talk 1: Athkatla, home; romance start ----------------------------------
IF ~Global("IS#I2Friend","GLOBAL",1)~ THEN BEGIN is_f1
  SAY @1300
  IF ~~ THEN REPLY @1301 DO ~%is_i2_friend_next% IncrementGlobal("IS#WishRest","GLOBAL",1)~ GOTO is_f1_rest
  IF ~~ THEN REPLY @1302 DO ~%is_i2_friend_next% IncrementGlobal("IS#WishLife","GLOBAL",1)~ GOTO is_f1_life
  IF ~~ THEN REPLY @1303 DO ~%is_i2_friend_next%~ GOTO is_f1_other
  IF ~Global("IS#I2RomActive","GLOBAL",0) !Global("IS#FlirtEnd","GLOBAL",1)~ THEN REPLY @1650 DO ~%is_i2_friend_next% SetGlobal("IS#I2RomActive","GLOBAL",1) SetGlobal("IS#I2Rom","GLOBAL",0)~ GOTO is_f1_rom
  IF ~Global("IS#I2RomActive","GLOBAL",0) Global("IS#FlirtEnd","GLOBAL",1)~ THEN REPLY @4310 DO ~%is_i2_friend_next% SetGlobal("IS#I2RomActive","GLOBAL",1) SetGlobal("IS#I2Rom","GLOBAL",0)~ GOTO is_f1_rom_bg1
END

IF ~~ THEN BEGIN is_f1_rest
  SAY @1304 = @1307
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_f1_life
  SAY @1305 = @1307
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_f1_other
  SAY @1306 = @1307
  IF ~~ THEN EXIT
END

// Romance start after the BG1 flirt (bg1_flirt.tra).
IF ~~ THEN BEGIN is_f1_rom_bg1
  SAY @4311
  IF ~~ THEN EXIT
END

// Romance start: her reaction (bg2_romance.tra). The replies only lead on.
IF ~~ THEN BEGIN is_f1_rom
  SAY @2300
  IF ~~ THEN REPLY @2301 GOTO is_f1_rom_a
  IF ~~ THEN REPLY @2302 GOTO is_f1_rom_b
END

IF ~~ THEN BEGIN is_f1_rom_a
  SAY @2303
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_f1_rom_b
  SAY @2304
  IF ~~ THEN EXIT
END

// --- Talk 2: her father's grave ---------------------------------------------
IF ~Global("IS#I2Friend","GLOBAL",3)~ THEN BEGIN is_f2
  SAY @1330
  IF ~~ THEN REPLY @1331 DO ~%is_i2_friend_next% IncrementGlobal("IS#WishRest","GLOBAL",1)~ GOTO is_f2_rest
  IF ~~ THEN REPLY @1332 DO ~%is_i2_friend_next% IncrementGlobal("IS#WishLife","GLOBAL",1)~ GOTO is_f2_life
  IF ~~ THEN REPLY @1333 DO ~%is_i2_friend_next%~ GOTO is_f2_other
END

IF ~~ THEN BEGIN is_f2_rest
  SAY @1334 = @1337
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_f2_life
  SAY @1335 = @1337
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_f2_other
  SAY @1336 = @1337
  IF ~~ THEN EXIT
END

// --- Talk 3: the elven mother who left --------------------------------------
IF ~Global("IS#I2Friend","GLOBAL",5)~ THEN BEGIN is_f3
  SAY @1360
  IF ~~ THEN REPLY @1361 DO ~%is_i2_friend_next% IncrementGlobal("IS#WishRest","GLOBAL",1)~ GOTO is_f3_rest
  IF ~~ THEN REPLY @1362 DO ~%is_i2_friend_next% IncrementGlobal("IS#WishLife","GLOBAL",1)~ GOTO is_f3_life
  IF ~~ THEN REPLY @1363 DO ~%is_i2_friend_next%~ GOTO is_f3_other
END

IF ~~ THEN BEGIN is_f3_rest
  SAY @1364 = @1367
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_f3_life
  SAY @1365 = @1367
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_f3_other
  SAY @1366 = @1367
  IF ~~ THEN EXIT
END

// --- Talk 4: Jergal's ledger ------------------------------------------------
IF ~Global("IS#I2Friend","GLOBAL",7)~ THEN BEGIN is_f4
  SAY @1390
  IF ~~ THEN REPLY @1391 DO ~%is_i2_friend_next% IncrementGlobal("IS#WishRest","GLOBAL",1)~ GOTO is_f4_rest
  IF ~~ THEN REPLY @1392 DO ~%is_i2_friend_next% IncrementGlobal("IS#WishLife","GLOBAL",1)~ GOTO is_f4_life
  IF ~~ THEN REPLY @1393 DO ~%is_i2_friend_next%~ GOTO is_f4_other
END

IF ~~ THEN BEGIN is_f4_rest
  SAY @1394 = @1397
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_f4_life
  SAY @1395 = @1397
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_f4_other
  SAY @1396 = @1397
  IF ~~ THEN EXIT
END

// --- Talk 5: what she would do if she found Aldren --------------------------
IF ~Global("IS#I2Friend","GLOBAL",9)
GlobalLT("IS#I2Quest","GLOBAL",3)~ THEN BEGIN is_f5
  SAY @1420
  IF ~~ THEN REPLY @1421 DO ~%is_i2_friend_next% IncrementGlobal("IS#WishRest","GLOBAL",1)~ GOTO is_f5_rest
  IF ~~ THEN REPLY @1422 DO ~%is_i2_friend_next% IncrementGlobal("IS#WishLife","GLOBAL",1)~ GOTO is_f5_life
  IF ~~ THEN REPLY @1423 DO ~%is_i2_friend_next%~ GOTO is_f5_other
END

IF ~~ THEN BEGIN is_f5_rest
  SAY @1424 = @1427
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_f5_life
  SAY @1425 = @1427
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_f5_other
  SAY @1426 = @1427
  IF ~~ THEN EXIT
END

// Talk 5 after she has met Aldren: she looks back on the rehearsals.
IF ~Global("IS#I2Friend","GLOBAL",9)
GlobalGT("IS#I2Quest","GLOBAL",2)~ THEN BEGIN is_f5_met
  SAY @1430
  IF ~~ THEN REPLY @1431 DO ~%is_i2_friend_next% IncrementGlobal("IS#WishRest","GLOBAL",1)~ GOTO is_f5_met_rest
  IF ~~ THEN REPLY @1432 DO ~%is_i2_friend_next% IncrementGlobal("IS#WishLife","GLOBAL",1)~ GOTO is_f5_met_life
  IF ~~ THEN REPLY @1433 DO ~%is_i2_friend_next%~ GOTO is_f5_met_other
END

IF ~~ THEN BEGIN is_f5_met_rest
  SAY @1434 = @1437
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_f5_met_life
  SAY @1435 = @1437
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_f5_met_other
  SAY @1436 = @1437
  IF ~~ THEN EXIT
END

// --- Talk 6: Aldren's lessons (quest) ---------------------------------------
IF ~Global("IS#I2Friend","GLOBAL",11)~ THEN BEGIN is_f6
  SAY @1450
  IF ~~ THEN REPLY @1451 DO ~%is_i2_friend_next%~ GOTO is_f6_a
  IF ~~ THEN REPLY @1452 DO ~%is_i2_friend_next%~ GOTO is_f6_b
  IF ~~ THEN REPLY @1453 DO ~%is_i2_friend_next%~ GOTO is_f6_c
END

IF ~~ THEN BEGIN is_f6_a
  SAY @1454
  IF ~GlobalLT("IS#I2Quest","GLOBAL",10)~ THEN GOTO is_f6_q3
  IF ~Global("IS#I2Quest","GLOBAL",10)~ THEN GOTO is_f6_q10
  IF ~Global("IS#I2Quest","GLOBAL",11)~ THEN GOTO is_f6_q11
  IF ~Global("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_f6_q12
  IF ~GlobalGT("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_f6_q13
END

IF ~~ THEN BEGIN is_f6_b
  SAY @1455
  IF ~GlobalLT("IS#I2Quest","GLOBAL",10)~ THEN GOTO is_f6_q3
  IF ~Global("IS#I2Quest","GLOBAL",10)~ THEN GOTO is_f6_q10
  IF ~Global("IS#I2Quest","GLOBAL",11)~ THEN GOTO is_f6_q11
  IF ~Global("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_f6_q12
  IF ~GlobalGT("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_f6_q13
END

IF ~~ THEN BEGIN is_f6_c
  SAY @1456
  IF ~GlobalLT("IS#I2Quest","GLOBAL",10)~ THEN GOTO is_f6_q3
  IF ~Global("IS#I2Quest","GLOBAL",10)~ THEN GOTO is_f6_q10
  IF ~Global("IS#I2Quest","GLOBAL",11)~ THEN GOTO is_f6_q11
  IF ~Global("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_f6_q12
  IF ~GlobalGT("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_f6_q13
END

IF ~~ THEN BEGIN is_f6_q3
  SAY @1457
  IF ~Global("IS#I2Against","GLOBAL",1) GlobalLT("IS#I2Recon","GLOBAL",3)~ THEN GOTO is_f6_cold
  IF ~OR(2) !Global("IS#I2Against","GLOBAL",1) GlobalGT("IS#I2Recon","GLOBAL",2)~ THEN EXIT
END

IF ~~ THEN BEGIN is_f6_q10
  SAY @1458
  IF ~Global("IS#I2Against","GLOBAL",1) GlobalLT("IS#I2Recon","GLOBAL",3)~ THEN GOTO is_f6_cold
  IF ~OR(2) !Global("IS#I2Against","GLOBAL",1) GlobalGT("IS#I2Recon","GLOBAL",2)~ THEN EXIT
END

IF ~~ THEN BEGIN is_f6_q11
  SAY @1459
  IF ~Global("IS#I2Against","GLOBAL",1) GlobalLT("IS#I2Recon","GLOBAL",3)~ THEN GOTO is_f6_cold
  IF ~OR(2) !Global("IS#I2Against","GLOBAL",1) GlobalGT("IS#I2Recon","GLOBAL",2)~ THEN EXIT
END

IF ~~ THEN BEGIN is_f6_q12
  SAY @1460
  IF ~Global("IS#I2Against","GLOBAL",1) GlobalLT("IS#I2Recon","GLOBAL",3)~ THEN GOTO is_f6_cold
  IF ~OR(2) !Global("IS#I2Against","GLOBAL",1) GlobalGT("IS#I2Recon","GLOBAL",2)~ THEN EXIT
END

IF ~~ THEN BEGIN is_f6_q13
  SAY @1461
  IF ~Global("IS#I2Against","GLOBAL",1) GlobalLT("IS#I2Recon","GLOBAL",3)~ THEN GOTO is_f6_cold
  IF ~OR(2) !Global("IS#I2Against","GLOBAL",1) GlobalGT("IS#I2Recon","GLOBAL",2)~ THEN EXIT
END

IF ~~ THEN BEGIN is_f6_cold
  SAY @1462
  IF ~~ THEN EXIT
END

// --- Talk 7: death, Bhaal and the protagonist (faith) -----------------------
IF ~Global("IS#I2Friend","GLOBAL",13)~ THEN BEGIN is_f7
  SAY @1490
  IF ~~ THEN REPLY @1491 DO ~%is_i2_friend_next%~ GOTO is_f7_a
  IF ~~ THEN REPLY @1492 DO ~%is_i2_friend_next%~ GOTO is_f7_b
  IF ~~ THEN REPLY @1493 DO ~%is_i2_friend_next%~ GOTO is_f7_c
END

IF ~~ THEN BEGIN is_f7_a
  SAY @1494
  IF ~GlobalLT("IS#Faith","GLOBAL",2)~ THEN GOTO is_f7_jergal
  IF ~Global("IS#Faith","GLOBAL",2)~ THEN GOTO is_f7_kelemvor
  IF ~GlobalGT("IS#Faith","GLOBAL",2)~ THEN GOTO is_f7_doubt
END

IF ~~ THEN BEGIN is_f7_b
  SAY @1495
  IF ~GlobalLT("IS#Faith","GLOBAL",2)~ THEN GOTO is_f7_jergal
  IF ~Global("IS#Faith","GLOBAL",2)~ THEN GOTO is_f7_kelemvor
  IF ~GlobalGT("IS#Faith","GLOBAL",2)~ THEN GOTO is_f7_doubt
END

IF ~~ THEN BEGIN is_f7_c
  SAY @1496
  IF ~GlobalLT("IS#Faith","GLOBAL",2)~ THEN GOTO is_f7_jergal
  IF ~Global("IS#Faith","GLOBAL",2)~ THEN GOTO is_f7_kelemvor
  IF ~GlobalGT("IS#Faith","GLOBAL",2)~ THEN GOTO is_f7_doubt
END

IF ~~ THEN BEGIN is_f7_jergal
  SAY @1497
  IF ~Global("IS#I2Against","GLOBAL",1) GlobalLT("IS#I2Recon","GLOBAL",3)~ THEN GOTO is_f7_cold
  IF ~OR(2) !Global("IS#I2Against","GLOBAL",1) GlobalGT("IS#I2Recon","GLOBAL",2)~ THEN EXIT
END

IF ~~ THEN BEGIN is_f7_kelemvor
  SAY @1498
  IF ~Global("IS#I2Against","GLOBAL",1) GlobalLT("IS#I2Recon","GLOBAL",3)~ THEN GOTO is_f7_cold
  IF ~OR(2) !Global("IS#I2Against","GLOBAL",1) GlobalGT("IS#I2Recon","GLOBAL",2)~ THEN EXIT
END

IF ~~ THEN BEGIN is_f7_doubt
  SAY @1499
  IF ~Global("IS#I2Against","GLOBAL",1) GlobalLT("IS#I2Recon","GLOBAL",3)~ THEN GOTO is_f7_cold
  IF ~OR(2) !Global("IS#I2Against","GLOBAL",1) GlobalGT("IS#I2Recon","GLOBAL",2)~ THEN EXIT
END

IF ~~ THEN BEGIN is_f7_cold
  SAY @1502
  IF ~~ THEN EXIT
END

// --- Talk 8: rain over the city (quest) -------------------------------------
IF ~Global("IS#I2Friend","GLOBAL",15)~ THEN BEGIN is_f8
  SAY @1530
  IF ~~ THEN REPLY @1531 DO ~%is_i2_friend_next%~ GOTO is_f8_a
  IF ~~ THEN REPLY @1532 DO ~%is_i2_friend_next%~ GOTO is_f8_b
  IF ~~ THEN REPLY @1533 DO ~%is_i2_friend_next%~ GOTO is_f8_c
END

IF ~~ THEN BEGIN is_f8_a
  SAY @1534
  IF ~GlobalLT("IS#I2Quest","GLOBAL",10)~ THEN GOTO is_f8_q3
  IF ~Global("IS#I2Quest","GLOBAL",10)~ THEN GOTO is_f8_q10
  IF ~Global("IS#I2Quest","GLOBAL",11)~ THEN GOTO is_f8_q11
  IF ~Global("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_f8_q12
  IF ~GlobalGT("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_f8_q13
END

IF ~~ THEN BEGIN is_f8_b
  SAY @1535
  IF ~GlobalLT("IS#I2Quest","GLOBAL",10)~ THEN GOTO is_f8_q3
  IF ~Global("IS#I2Quest","GLOBAL",10)~ THEN GOTO is_f8_q10
  IF ~Global("IS#I2Quest","GLOBAL",11)~ THEN GOTO is_f8_q11
  IF ~Global("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_f8_q12
  IF ~GlobalGT("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_f8_q13
END

IF ~~ THEN BEGIN is_f8_c
  SAY @1536
  IF ~GlobalLT("IS#I2Quest","GLOBAL",10)~ THEN GOTO is_f8_q3
  IF ~Global("IS#I2Quest","GLOBAL",10)~ THEN GOTO is_f8_q10
  IF ~Global("IS#I2Quest","GLOBAL",11)~ THEN GOTO is_f8_q11
  IF ~Global("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_f8_q12
  IF ~GlobalGT("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_f8_q13
END

IF ~~ THEN BEGIN is_f8_q3
  SAY @1537
  IF ~Global("IS#I2Against","GLOBAL",1) GlobalLT("IS#I2Recon","GLOBAL",3)~ THEN GOTO is_f8_cold
  IF ~OR(2) !Global("IS#I2Against","GLOBAL",1) GlobalGT("IS#I2Recon","GLOBAL",2)~ THEN EXIT
END

IF ~~ THEN BEGIN is_f8_q10
  SAY @1538
  IF ~Global("IS#I2Against","GLOBAL",1) GlobalLT("IS#I2Recon","GLOBAL",3)~ THEN GOTO is_f8_cold
  IF ~OR(2) !Global("IS#I2Against","GLOBAL",1) GlobalGT("IS#I2Recon","GLOBAL",2)~ THEN EXIT
END

IF ~~ THEN BEGIN is_f8_q11
  SAY @1539
  IF ~Global("IS#I2Against","GLOBAL",1) GlobalLT("IS#I2Recon","GLOBAL",3)~ THEN GOTO is_f8_cold
  IF ~OR(2) !Global("IS#I2Against","GLOBAL",1) GlobalGT("IS#I2Recon","GLOBAL",2)~ THEN EXIT
END

IF ~~ THEN BEGIN is_f8_q12
  SAY @1540
  IF ~Global("IS#I2Against","GLOBAL",1) GlobalLT("IS#I2Recon","GLOBAL",3)~ THEN GOTO is_f8_cold
  IF ~OR(2) !Global("IS#I2Against","GLOBAL",1) GlobalGT("IS#I2Recon","GLOBAL",2)~ THEN EXIT
END

IF ~~ THEN BEGIN is_f8_q13
  SAY @1541
  IF ~Global("IS#I2Against","GLOBAL",1) GlobalLT("IS#I2Recon","GLOBAL",3)~ THEN GOTO is_f8_cold
  IF ~OR(2) !Global("IS#I2Against","GLOBAL",1) GlobalGT("IS#I2Recon","GLOBAL",2)~ THEN EXIT
END

IF ~~ THEN BEGIN is_f8_cold
  SAY @1542
  IF ~~ THEN EXIT
END

// --- Talk 9: books (faith) --------------------------------------------------
IF ~Global("IS#I2Friend","GLOBAL",17)~ THEN BEGIN is_f9
  SAY @1570
  IF ~~ THEN REPLY @1571 DO ~%is_i2_friend_next%~ GOTO is_f9_a
  IF ~~ THEN REPLY @1572 DO ~%is_i2_friend_next%~ GOTO is_f9_b
  IF ~~ THEN REPLY @1573 DO ~%is_i2_friend_next%~ GOTO is_f9_c
END

IF ~~ THEN BEGIN is_f9_a
  SAY @1574
  IF ~GlobalLT("IS#Faith","GLOBAL",2)~ THEN GOTO is_f9_jergal
  IF ~Global("IS#Faith","GLOBAL",2)~ THEN GOTO is_f9_kelemvor
  IF ~GlobalGT("IS#Faith","GLOBAL",2)~ THEN GOTO is_f9_doubt
END

IF ~~ THEN BEGIN is_f9_b
  SAY @1575
  IF ~GlobalLT("IS#Faith","GLOBAL",2)~ THEN GOTO is_f9_jergal
  IF ~Global("IS#Faith","GLOBAL",2)~ THEN GOTO is_f9_kelemvor
  IF ~GlobalGT("IS#Faith","GLOBAL",2)~ THEN GOTO is_f9_doubt
END

IF ~~ THEN BEGIN is_f9_c
  SAY @1576
  IF ~GlobalLT("IS#Faith","GLOBAL",2)~ THEN GOTO is_f9_jergal
  IF ~Global("IS#Faith","GLOBAL",2)~ THEN GOTO is_f9_kelemvor
  IF ~GlobalGT("IS#Faith","GLOBAL",2)~ THEN GOTO is_f9_doubt
END

IF ~~ THEN BEGIN is_f9_jergal
  SAY @1577
  IF ~Global("IS#I2Against","GLOBAL",1) GlobalLT("IS#I2Recon","GLOBAL",3)~ THEN GOTO is_f9_cold
  IF ~OR(2) !Global("IS#I2Against","GLOBAL",1) GlobalGT("IS#I2Recon","GLOBAL",2)~ THEN EXIT
END

IF ~~ THEN BEGIN is_f9_kelemvor
  SAY @1578
  IF ~Global("IS#I2Against","GLOBAL",1) GlobalLT("IS#I2Recon","GLOBAL",3)~ THEN GOTO is_f9_cold
  IF ~OR(2) !Global("IS#I2Against","GLOBAL",1) GlobalGT("IS#I2Recon","GLOBAL",2)~ THEN EXIT
END

IF ~~ THEN BEGIN is_f9_doubt
  SAY @1579
  IF ~Global("IS#I2Against","GLOBAL",1) GlobalLT("IS#I2Recon","GLOBAL",3)~ THEN GOTO is_f9_cold
  IF ~OR(2) !Global("IS#I2Against","GLOBAL",1) GlobalGT("IS#I2Recon","GLOBAL",2)~ THEN EXIT
END

IF ~~ THEN BEGIN is_f9_cold
  SAY @1580
  IF ~~ THEN EXIT
END

// --- Talk 10: counting herself; Final Mercy (quest) -------------------------
// The second reply compares her with the woman on the Sword Coast only for a
// player who travelled with her there (IS#I2Reunion 1); otherwise with the
// woman met at the grave (@1651).
IF ~Global("IS#I2Friend","GLOBAL",19)~ THEN BEGIN is_f10
  SAY @1610
  IF ~~ THEN REPLY @1611 DO ~%is_i2_friend_next%~ GOTO is_f10_a
  IF ~Global("IS#I2Reunion","GLOBAL",1)~ THEN REPLY @1612 DO ~%is_i2_friend_next%~ GOTO is_f10_b
  IF ~!Global("IS#I2Reunion","GLOBAL",1)~ THEN REPLY @1651 DO ~%is_i2_friend_next%~ GOTO is_f10_b
  IF ~~ THEN REPLY @1613 DO ~%is_i2_friend_next%~ GOTO is_f10_c
END

IF ~~ THEN BEGIN is_f10_a
  SAY @1614
  IF ~GlobalLT("IS#I2Quest","GLOBAL",10)~ THEN GOTO is_f10_q3
  IF ~Global("IS#I2Quest","GLOBAL",10)~ THEN GOTO is_f10_q10
  IF ~Global("IS#I2Quest","GLOBAL",11)~ THEN GOTO is_f10_q11
  IF ~Global("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_f10_q12
  IF ~GlobalGT("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_f10_q13
END

IF ~~ THEN BEGIN is_f10_b
  SAY @1615
  IF ~GlobalLT("IS#I2Quest","GLOBAL",10)~ THEN GOTO is_f10_q3
  IF ~Global("IS#I2Quest","GLOBAL",10)~ THEN GOTO is_f10_q10
  IF ~Global("IS#I2Quest","GLOBAL",11)~ THEN GOTO is_f10_q11
  IF ~Global("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_f10_q12
  IF ~GlobalGT("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_f10_q13
END

IF ~~ THEN BEGIN is_f10_c
  SAY @1616
  IF ~GlobalLT("IS#I2Quest","GLOBAL",10)~ THEN GOTO is_f10_q3
  IF ~Global("IS#I2Quest","GLOBAL",10)~ THEN GOTO is_f10_q10
  IF ~Global("IS#I2Quest","GLOBAL",11)~ THEN GOTO is_f10_q11
  IF ~Global("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_f10_q12
  IF ~GlobalGT("IS#I2Quest","GLOBAL",12)~ THEN GOTO is_f10_q13
END

IF ~~ THEN BEGIN is_f10_q3
  SAY @1617
  IF ~Global("IS#I2Against","GLOBAL",1) GlobalLT("IS#I2Recon","GLOBAL",3)~ THEN GOTO is_f10_cold
  IF ~OR(2) !Global("IS#I2Against","GLOBAL",1) GlobalGT("IS#I2Recon","GLOBAL",2)~ THEN GOTO is_f10_warm
END

IF ~~ THEN BEGIN is_f10_q10
  SAY @1618
  IF ~Global("IS#I2Against","GLOBAL",1) GlobalLT("IS#I2Recon","GLOBAL",3)~ THEN GOTO is_f10_cold
  IF ~OR(2) !Global("IS#I2Against","GLOBAL",1) GlobalGT("IS#I2Recon","GLOBAL",2)~ THEN GOTO is_f10_warm
END

IF ~~ THEN BEGIN is_f10_q11
  SAY @1619
  IF ~Global("IS#I2Against","GLOBAL",1) GlobalLT("IS#I2Recon","GLOBAL",3)~ THEN GOTO is_f10_cold
  IF ~OR(2) !Global("IS#I2Against","GLOBAL",1) GlobalGT("IS#I2Recon","GLOBAL",2)~ THEN GOTO is_f10_warm
END

IF ~~ THEN BEGIN is_f10_q12
  SAY @1620
  IF ~Global("IS#I2Against","GLOBAL",1) GlobalLT("IS#I2Recon","GLOBAL",3)~ THEN GOTO is_f10_cold
  IF ~OR(2) !Global("IS#I2Against","GLOBAL",1) GlobalGT("IS#I2Recon","GLOBAL",2)~ THEN GOTO is_f10_warm
END

IF ~~ THEN BEGIN is_f10_q13
  SAY @1621
  IF ~Global("IS#I2Against","GLOBAL",1) GlobalLT("IS#I2Recon","GLOBAL",3)~ THEN GOTO is_f10_cold
  IF ~OR(2) !Global("IS#I2Against","GLOBAL",1) GlobalGT("IS#I2Recon","GLOBAL",2)~ THEN GOTO is_f10_warm
END

IF ~~ THEN BEGIN is_f10_cold
  SAY @1622
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_f10_warm
  SAY @1623
  IF ~~ THEN EXIT
END

END
