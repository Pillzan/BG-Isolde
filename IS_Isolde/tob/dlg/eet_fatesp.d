// EET only, used by lib/tob.tpa instead of tob/dlg/fatesp.d. The Fate Spirit
// (FATESP.DLG) in the pocket plane: her name in the list of state 6, as EET's
// own entries are made (EET core v15.0), but with IS#I2Summoned only:
//   - alive, not in the party and not already in the pocket plane:
//     IS#I2Summoned 1 and state 8 ("As you wish"); AR4500 then moves the
//     Isolde who exists or creates IS#I2T (tob/baf/eet_ar4500.baf);
//   - dead: state 10, the vanilla answer that the one sought is dead (where
//     EET's own Dead() replies go). Nothing is set, as nothing can change.
// IS#I2Summoned keeps its meanings (0 never, 1 asked, 2 met in ToB or in a ToB
// party), which IS#I25P and IS#I225 rely on. EET's FATESP and AR4000 do not
// name her (tools/tests/eet-tob-gate.py).
EXTEND_BOTTOM ~FATESP~ 6
  IF ~Global("IS#I2Summoned","GLOBAL",0)
Dead("%is_dv%")~ THEN REPLY @5010 GOTO 10
  IF ~!Dead("%is_dv%")
!InParty("%is_dv%")
!InMyArea("%is_dv%")
Global("IS#I2Summoned","GLOBAL",0)~ THEN REPLY @5010 DO ~SetGlobal("IS#I2Summoned","GLOBAL",1)~ GOTO 8
END
