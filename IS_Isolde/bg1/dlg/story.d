// The eight story scenes with Elara Dawnshield, Isolde's build. Compiled by
// lib/bg1.tpa with EVALUATE_BUFFER, only if ED#ELARJ.DLG exists (Elara's mod is
// installed): Elara's lines are CHAINed into her join file. Started by
// bg1/baf/story.baf (StartDialogueNoSet(Player1) from IS#ISOL.BCS); text in
// bg1_group.tra @10500-@10799, scene n at @10500 + 30 * (n - 1).
//
// Each scene is a state of IS#ISOLJ that opens on IS#Story<n> 1 (and not on
// EM#Story<n> 2, the Evelyn build's scene), both BG1 gates (CHAPTER below 8,
// SOD_fromimport 0) and not while her own talk 9 is ready (IS#Talk9 1),
// and only with Elara in the party and Evelyn out of it (a click on Isolde
// after Elara left must not use the scene up). Its
// first transition sets IS#Story<n> 2, so a scene never plays twice, however
// the window is closed. WEIGHT #-1 puts it ahead of the ordinary talks and the
// quest talks; the script never starts a scene while any talk 9 is ready.
// Isolde speaks first (it is her dialogue), Elara answers, then the player
// picks one of three replies (scene 6 has a fourth opening line) and each
// reply gets three lines. The scenes write no other global: not IS#Talk,
// IS#Flirt or IS#FlirtEnd.

// --- Scene 1: the Nashkel mines ---

CHAIN IF WEIGHT #-1 ~Global("IS#Story1","GLOBAL",1) !Global("EM#Story1","GLOBAL",2) !Global("IS#Talk9","GLOBAL",1) InParty("%is_elara_dv%") !InParty("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN IS#ISOLJ is_story1
  @10500 DO ~SetGlobal("IS#Story1","GLOBAL",2)~
  == ED#ELARJ @10501
  == IS#ISOLJ @10502
END
  ++ @10503 EXTERN ED#ELARJ is_story1a
  ++ @10504 EXTERN IS#ISOLJ is_story1b
  ++ @10505 EXTERN IS#ISOLJ is_story1c

CHAIN ED#ELARJ is_story1a
  @10506
  == IS#ISOLJ @10507
  == ED#ELARJ @10508
EXIT

CHAIN IS#ISOLJ is_story1b
  @10509
  == ED#ELARJ @10510
  == IS#ISOLJ @10511
EXIT

CHAIN IS#ISOLJ is_story1c
  @10512
  == ED#ELARJ @10513
  == IS#ISOLJ @10514
EXIT

// --- Scene 2: Tazok's letters ---

CHAIN IF WEIGHT #-1 ~Global("IS#Story2","GLOBAL",1) !Global("EM#Story2","GLOBAL",2) !Global("IS#Talk9","GLOBAL",1) InParty("%is_elara_dv%") !InParty("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN IS#ISOLJ is_story2
  @10530 DO ~SetGlobal("IS#Story2","GLOBAL",2)~
  == ED#ELARJ @10531
  == IS#ISOLJ @10532
END
  ++ @10533 EXTERN ED#ELARJ is_story2a
  ++ @10534 EXTERN IS#ISOLJ is_story2b
  ++ @10535 EXTERN ED#ELARJ is_story2c

CHAIN ED#ELARJ is_story2a
  @10536
  == IS#ISOLJ @10537
  == ED#ELARJ @10538
EXIT

CHAIN IS#ISOLJ is_story2b
  @10539
  == ED#ELARJ @10540
  == IS#ISOLJ @10541
EXIT

CHAIN ED#ELARJ is_story2c
  @10542
  == IS#ISOLJ @10543
  == ED#ELARJ @10544
EXIT

// --- Scene 3: the Cloakwood mine ---

CHAIN IF WEIGHT #-1 ~Global("IS#Story3","GLOBAL",1) !Global("EM#Story3","GLOBAL",2) !Global("IS#Talk9","GLOBAL",1) InParty("%is_elara_dv%") !InParty("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN IS#ISOLJ is_story3
  @10560 DO ~SetGlobal("IS#Story3","GLOBAL",2)~
  == ED#ELARJ @10561
  == IS#ISOLJ @10562
END
  ++ @10563 EXTERN ED#ELARJ is_story3a
  ++ @10564 EXTERN IS#ISOLJ is_story3b
  ++ @10565 EXTERN ED#ELARJ is_story3c

CHAIN ED#ELARJ is_story3a
  @10566
  == IS#ISOLJ @10567
  == ED#ELARJ @10568
EXIT

CHAIN IS#ISOLJ is_story3b
  @10569
  == ED#ELARJ @10570
  == IS#ISOLJ @10571
EXIT

CHAIN ED#ELARJ is_story3c
  @10572
  == IS#ISOLJ @10573
  == ED#ELARJ @10574
EXIT

// --- Scene 4: first time in Baldur's Gate ---

CHAIN IF WEIGHT #-1 ~Global("IS#Story4","GLOBAL",1) !Global("EM#Story4","GLOBAL",2) !Global("IS#Talk9","GLOBAL",1) InParty("%is_elara_dv%") !InParty("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN IS#ISOLJ is_story4
  @10590 DO ~SetGlobal("IS#Story4","GLOBAL",2)~
  == ED#ELARJ @10591
  == IS#ISOLJ @10592
END
  ++ @10593 EXTERN ED#ELARJ is_story4a
  ++ @10594 EXTERN IS#ISOLJ is_story4b
  ++ @10595 EXTERN ED#ELARJ is_story4c

CHAIN ED#ELARJ is_story4a
  @10596
  == IS#ISOLJ @10597
  == ED#ELARJ @10598
EXIT

CHAIN IS#ISOLJ is_story4b
  @10599
  == ED#ELARJ @10600
  == IS#ISOLJ @10601
EXIT

CHAIN ED#ELARJ is_story4c
  @10602
  == IS#ISOLJ @10603
  == ED#ELARJ @10604
EXIT

// --- Scene 5: the arrest in Candlekeep ---

CHAIN IF WEIGHT #-1 ~Global("IS#Story5","GLOBAL",1) !Global("EM#Story5","GLOBAL",2) !Global("IS#Talk9","GLOBAL",1) InParty("%is_elara_dv%") !InParty("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN IS#ISOLJ is_story5
  @10620 DO ~SetGlobal("IS#Story5","GLOBAL",2)~
  == ED#ELARJ @10621
  == IS#ISOLJ @10622
END
  ++ @10623 EXTERN ED#ELARJ is_story5a
  ++ @10624 EXTERN IS#ISOLJ is_story5b
  ++ @10625 EXTERN ED#ELARJ is_story5c

CHAIN ED#ELARJ is_story5a
  @10626
  == IS#ISOLJ @10627
  == ED#ELARJ @10628
EXIT

CHAIN IS#ISOLJ is_story5b
  @10629
  == ED#ELARJ @10630
  == IS#ISOLJ @10631
EXIT

CHAIN ED#ELARJ is_story5c
  @10632
  == IS#ISOLJ @10633
  == ED#ELARJ @10634
EXIT

// --- Scene 6: the Bhaal reveal ---

CHAIN IF WEIGHT #-1 ~Global("IS#Story6","GLOBAL",1) !Global("EM#Story6","GLOBAL",2) !Global("IS#Talk9","GLOBAL",1) InParty("%is_elara_dv%") !InParty("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN IS#ISOLJ is_story6
  @10650 DO ~SetGlobal("IS#Story6","GLOBAL",2)~
  == ED#ELARJ @10651
  == IS#ISOLJ @10652
  == ED#ELARJ @10653
END
  ++ @10654 EXTERN ED#ELARJ is_story6a
  ++ @10655 EXTERN IS#ISOLJ is_story6b
  ++ @10656 EXTERN ED#ELARJ is_story6c

CHAIN ED#ELARJ is_story6a
  @10657
  == IS#ISOLJ @10658
  == ED#ELARJ @10659
EXIT

CHAIN IS#ISOLJ is_story6b
  @10660
  == ED#ELARJ @10661
  == IS#ISOLJ @10662
EXIT

CHAIN ED#ELARJ is_story6c
  @10663
  == IS#ISOLJ @10664
  == ED#ELARJ @10665
EXIT

// --- Scene 7: Sarevok unmasked ---

CHAIN IF WEIGHT #-1 ~Global("IS#Story7","GLOBAL",1) !Global("EM#Story7","GLOBAL",2) !Global("IS#Talk9","GLOBAL",1) InParty("%is_elara_dv%") !InParty("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN IS#ISOLJ is_story7
  @10680 DO ~SetGlobal("IS#Story7","GLOBAL",2)~
  == ED#ELARJ @10681
  == IS#ISOLJ @10682
END
  ++ @10683 EXTERN ED#ELARJ is_story7a
  ++ @10684 EXTERN IS#ISOLJ is_story7b
  ++ @10685 EXTERN ED#ELARJ is_story7c

CHAIN ED#ELARJ is_story7a
  @10686
  == IS#ISOLJ @10687
  == ED#ELARJ @10688
EXIT

CHAIN IS#ISOLJ is_story7b
  @10689
  == ED#ELARJ @10690
  == IS#ISOLJ @10691
EXIT

CHAIN ED#ELARJ is_story7c
  @10692
  == IS#ISOLJ @10693
  == ED#ELARJ @10694
EXIT

// --- Scene 8: before the last fight ---

CHAIN IF WEIGHT #-1 ~Global("IS#Story8","GLOBAL",1) !Global("EM#Story8","GLOBAL",2) !Global("IS#Talk9","GLOBAL",1) InParty("%is_elara_dv%") !InParty("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN IS#ISOLJ is_story8
  @10710 DO ~SetGlobal("IS#Story8","GLOBAL",2)~
  == ED#ELARJ @10711
  == IS#ISOLJ @10712
END
  ++ @10713 EXTERN ED#ELARJ is_story8a
  ++ @10714 EXTERN IS#ISOLJ is_story8b
  ++ @10715 EXTERN IS#ISOLJ is_story8c

CHAIN ED#ELARJ is_story8a
  @10716
  == IS#ISOLJ @10717
  == ED#ELARJ @10718
EXIT

CHAIN IS#ISOLJ is_story8b
  @10719
  == ED#ELARJ @10720
  == IS#ISOLJ @10721
EXIT

CHAIN IS#ISOLJ is_story8c
  @10722
  == ED#ELARJ @10723
  == IS#ISOLJ @10724
EXIT
