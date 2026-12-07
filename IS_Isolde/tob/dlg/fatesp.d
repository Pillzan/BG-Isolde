// The Fate Spirit (FATESP.DLG) in the pocket plane: one more name in the list
// of state 6, which leads to the vanilla state 8 ("As you wish."). AR4500.BCS
// then creates her (tob/baf/ar4500.baf), and her ToB override script starts
// her greeting (IS#I25P). Offered only while she is alive, not in the pocket
// plane, not in the party and never asked for (IS#I2Summoned 0; the ToB script
// sets it to 2 once she is in a ToB party, so no second copy is ever made).
EXTEND_BOTTOM ~FATESP~ 6
  IF ~!Dead("%is_dv%")
!InMyArea("%is_dv%")
!InParty("%is_dv%")
Global("IS#I2Summoned","GLOBAL",0)~ THEN REPLY @5010 DO ~SetGlobal("IS#I2Summoned","GLOBAL",1)~ GOTO 8
END
