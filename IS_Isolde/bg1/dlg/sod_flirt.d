// Siege of Dragonspear: the follow-up to the BG1 flirt track, for an Isolde who
// is in the party. One talk on the march, started by bg1/baf/IS#ISOL.baf
// (chapters 8-12, IS#FlirtEnd 1, IS#SoDFlirt 0). Appended to her SoD join file
// %is_sod_join% (IS#ISOLJ on BG:EE, IS#I2J on EET). The reunion variant in
// bg1/dlg/sod.d sets IS#SoDFlirt too, so the player sees one of the two, never
// both. No WEIGHT: the other states of the join file need chapter 7 or lower,
// or a SoA or ToB counter that is 0 in SoD. Text in bg1_flirt.tra.

APPEND ~%is_sod_join%~

IF ~Global("IS#FlirtEnd","GLOBAL",1)
Global("IS#SoDFlirt","GLOBAL",0)
GlobalGT("CHAPTER","GLOBAL",7)
GlobalLT("CHAPTER","GLOBAL",13)~ THEN BEGIN is_sod_flirt
  SAY @4281 = @4282
  IF ~~ THEN REPLY @4283 DO ~SetGlobal("IS#SoDFlirt","GLOBAL",1)~ GOTO is_sod_flirt_yes
  IF ~~ THEN REPLY @4284 DO ~SetGlobal("IS#SoDFlirt","GLOBAL",1)~ GOTO is_sod_flirt_later
END

IF ~~ THEN BEGIN is_sod_flirt_yes
  SAY @4285
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN is_sod_flirt_later
  SAY @4286
  IF ~~ THEN EXIT
END

END
