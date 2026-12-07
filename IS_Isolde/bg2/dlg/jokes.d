// The eleven romance jokes, appended to her joined dialogue: IS#I2J (Shadows
// of Amn, lib/bg2.tpa) and IS#I25J (Throne of Bhaal, lib/tob.tpa), whichever
// %is_joke_dlg% names. Text: tra/english/bg2_jokes.tra. Compiled with
// EVALUATE_BUFFER. The override script (IS#I2.baf, IS#I225.baf) sets
// IS#JokeNow 1 and starts the dialogue; IS#Joke counts the jokes heard, so
// they play in order, once each, across both campaigns. Every reply runs
// %is_joke_next% and nothing else: jokes never touch the romance.
//
// On EET, EET_end merges IS#I25J into IS#I2J, which then holds each joke twice.
// The two copies are identical, so the first (SoA's) serves both campaigns.

APPEND ~%is_joke_dlg%~

IF ~Global("IS#JokeNow","GLOBAL",1)
    Global("IS#Joke","GLOBAL",0)~ THEN BEGIN is_joke1
  SAY @4400
  IF ~~ THEN REPLY @4401 DO ~%is_joke_next%~ GOTO is_joke1_a
  IF ~~ THEN REPLY @4403 DO ~%is_joke_next%~ GOTO is_joke1_b
END

IF ~~ THEN BEGIN is_joke1_a
  SAY @4402
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_joke1_b
  SAY @4404
  IF ~~ THEN EXIT
END

IF ~Global("IS#JokeNow","GLOBAL",1)
    Global("IS#Joke","GLOBAL",1)~ THEN BEGIN is_joke2
  SAY @4410
  IF ~~ THEN REPLY @4411 DO ~%is_joke_next%~ GOTO is_joke2_a
  IF ~~ THEN REPLY @4413 DO ~%is_joke_next%~ GOTO is_joke2_b
END

IF ~~ THEN BEGIN is_joke2_a
  SAY @4412
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_joke2_b
  SAY @4414
  IF ~~ THEN EXIT
END

IF ~Global("IS#JokeNow","GLOBAL",1)
    Global("IS#Joke","GLOBAL",2)~ THEN BEGIN is_joke3
  SAY @4420
  IF ~~ THEN REPLY @4421 DO ~%is_joke_next%~ GOTO is_joke3_a
  IF ~~ THEN REPLY @4423 DO ~%is_joke_next%~ GOTO is_joke3_b
END

IF ~~ THEN BEGIN is_joke3_a
  SAY @4422
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_joke3_b
  SAY @4424
  IF ~~ THEN EXIT
END

IF ~Global("IS#JokeNow","GLOBAL",1)
    Global("IS#Joke","GLOBAL",3)~ THEN BEGIN is_joke4
  SAY @4430
  IF ~~ THEN REPLY @4431 DO ~%is_joke_next%~ GOTO is_joke4_a
  IF ~~ THEN REPLY @4433 DO ~%is_joke_next%~ GOTO is_joke4_b
END

IF ~~ THEN BEGIN is_joke4_a
  SAY @4432
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_joke4_b
  SAY @4434
  IF ~~ THEN EXIT
END

IF ~Global("IS#JokeNow","GLOBAL",1)
    Global("IS#Joke","GLOBAL",4)~ THEN BEGIN is_joke5
  SAY @4440
  IF ~~ THEN REPLY @4441 DO ~%is_joke_next%~ GOTO is_joke5_a
  IF ~~ THEN REPLY @4443 DO ~%is_joke_next%~ GOTO is_joke5_b
END

IF ~~ THEN BEGIN is_joke5_a
  SAY @4442
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_joke5_b
  SAY @4444
  IF ~~ THEN EXIT
END

IF ~Global("IS#JokeNow","GLOBAL",1)
    Global("IS#Joke","GLOBAL",5)~ THEN BEGIN is_joke6
  SAY @4450
  IF ~~ THEN REPLY @4451 DO ~%is_joke_next%~ GOTO is_joke6_a
  IF ~~ THEN REPLY @4453 DO ~%is_joke_next%~ GOTO is_joke6_b
END

IF ~~ THEN BEGIN is_joke6_a
  SAY @4452
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_joke6_b
  SAY @4454
  IF ~~ THEN EXIT
END

IF ~Global("IS#JokeNow","GLOBAL",1)
    Global("IS#Joke","GLOBAL",6)~ THEN BEGIN is_joke7
  SAY @4460
  IF ~~ THEN REPLY @4461 DO ~%is_joke_next%~ GOTO is_joke7_a
  IF ~~ THEN REPLY @4463 DO ~%is_joke_next%~ GOTO is_joke7_b
END

IF ~~ THEN BEGIN is_joke7_a
  SAY @4462
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_joke7_b
  SAY @4464
  IF ~~ THEN EXIT
END

IF ~Global("IS#JokeNow","GLOBAL",1)
    Global("IS#Joke","GLOBAL",7)~ THEN BEGIN is_joke8
  SAY @4470
  IF ~~ THEN REPLY @4471 DO ~%is_joke_next%~ GOTO is_joke8_a
  IF ~~ THEN REPLY @4473 DO ~%is_joke_next%~ GOTO is_joke8_b
END

IF ~~ THEN BEGIN is_joke8_a
  SAY @4472
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_joke8_b
  SAY @4474
  IF ~~ THEN EXIT
END

IF ~Global("IS#JokeNow","GLOBAL",1)
    Global("IS#Joke","GLOBAL",8)~ THEN BEGIN is_joke9
  SAY @4480
  IF ~~ THEN REPLY @4481 DO ~%is_joke_next%~ GOTO is_joke9_a
  IF ~~ THEN REPLY @4483 DO ~%is_joke_next%~ GOTO is_joke9_b
END

IF ~~ THEN BEGIN is_joke9_a
  SAY @4482
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_joke9_b
  SAY @4484
  IF ~~ THEN EXIT
END

IF ~Global("IS#JokeNow","GLOBAL",1)
    Global("IS#Joke","GLOBAL",9)~ THEN BEGIN is_joke10
  SAY @4490
  IF ~~ THEN REPLY @4491 DO ~%is_joke_next%~ GOTO is_joke10_a
  IF ~~ THEN REPLY @4493 DO ~%is_joke_next%~ GOTO is_joke10_b
END

IF ~~ THEN BEGIN is_joke10_a
  SAY @4492
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_joke10_b
  SAY @4494
  IF ~~ THEN EXIT
END

IF ~Global("IS#JokeNow","GLOBAL",1)
    Global("IS#Joke","GLOBAL",10)~ THEN BEGIN is_joke11
  SAY @4500
  IF ~~ THEN REPLY @4501 DO ~%is_joke_next%~ GOTO is_joke11_a
  IF ~~ THEN REPLY @4503 DO ~%is_joke_next%~ GOTO is_joke11_b
END

IF ~~ THEN BEGIN is_joke11_a
  SAY @4502
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_joke11_b
  SAY @4504
  IF ~~ THEN EXIT
END

END
