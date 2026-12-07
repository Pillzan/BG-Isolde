// Isolde's banters with Elara Dawnshield in Throne of Bhaal (the ED_Elara mod,
// its ToB component). Text: tob_banters.tra. Compiled only if ED#E25B.DLG
// exists (lib/tob.tpa), with EVALUATE_BUFFER, after banters.d has created
// IS#I25B.
//
// Four banters in a fixed order, alternating who opens. Isolde's openings live
// in her banter file IS#I25B, Elara's are appended to Elara's ToB banter file
// ED#E25B, so each fires when the engine picks the one who speaks first.
// Elara's script name is ED#E2.
//
//   IS#I25BElara       banters played, 0-4
//   IS#I25BElaraTimer  real-time delay between them (%is_banter_delay% s),
//                      restarted by every opening line
//
// A banter track of its own: it never touches the joined-talk counters or
// IS#I25Timer (tob/baf/IS#I225.baf). No banter changes a romance, quest or
// faith global; they only read them.
//
// Flavour: IS#I25End (how Aldren's story ended: 1 at peace, 2 died a mortal
// man, 3 laid to rest in ToB, 4 spared again, 0 not ended); both romances with
// the player active = IS#I2RomActive 1 and ED#E2RomActive 1.

// --- 1 (Isolde opens): the end of the road --------------------------------------
CHAIN IF ~IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
Global("IS#I25BElara","GLOBAL",0)
RealGlobalTimerExpired("IS#I25BElaraTimer","GLOBAL")~ THEN ~IS#I25B~ is_i25_elara1
  @6120 DO ~%is_i25_banter_next%~
  == ~ED#E25B~ @6121
  == ~IS#I25B~ @6122
  == ~ED#E25B~ @6123
  == ~IS#I25B~ @6124
EXIT

// --- 2 (Elara opens): Aldren ----------------------------------------------------
// One short exchange for how his story ended: IS#I25End when it is set, and
// while it is still 0 (the ToB follow-up has not run) the SoA outcome in
// IS#I2Quest, as friendship talk 5 does (tob/dlg/talks.d). Five exclusive
// branches, in this order:
//   at rest      IS#I25End 1 or 3; End 0 and quest 10
//   died         End 2 and quest 12; End 0, quest 12 and the letter (Ald 2/3)
//   lives        End 2 and not quest 12 (the vision); End 0, quest 12, no letter
//   spared       IS#I25End 4; End 0 and quest 13
//   not ended    End 0 and the quest unresolved (below 10, or 11)
CHAIN IF ~IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
Global("IS#I25BElara","GLOBAL",1)
RealGlobalTimerExpired("IS#I25BElaraTimer","GLOBAL")~ THEN ~ED#E25B~ is_i25_elara2
  @6130 DO ~%is_i25_banter_next%~
  == ~IS#I25B~ @6131
  == ~ED#E25B~ IF ~Global("IS#I25End","GLOBAL",1)~ THEN @6132
  == ~IS#I25B~ IF ~Global("IS#I25End","GLOBAL",1)~ THEN @6133
  == ~ED#E25B~ IF ~Global("IS#I25End","GLOBAL",1)~ THEN @6134
  == ~IS#I25B~ IF ~Global("IS#I25End","GLOBAL",1)~ THEN @6135
  == ~ED#E25B~ IF ~Global("IS#I25End","GLOBAL",3)~ THEN @6132
  == ~IS#I25B~ IF ~Global("IS#I25End","GLOBAL",3)~ THEN @6133
  == ~ED#E25B~ IF ~Global("IS#I25End","GLOBAL",3)~ THEN @6134
  == ~IS#I25B~ IF ~Global("IS#I25End","GLOBAL",3)~ THEN @6135
  == ~ED#E25B~ IF ~Global("IS#I25End","GLOBAL",0) Global("IS#I2Quest","GLOBAL",10)~ THEN @6132
  == ~IS#I25B~ IF ~Global("IS#I25End","GLOBAL",0) Global("IS#I2Quest","GLOBAL",10)~ THEN @6133
  == ~ED#E25B~ IF ~Global("IS#I25End","GLOBAL",0) Global("IS#I2Quest","GLOBAL",10)~ THEN @6134
  == ~IS#I25B~ IF ~Global("IS#I25End","GLOBAL",0) Global("IS#I2Quest","GLOBAL",10)~ THEN @6135
  == ~ED#E25B~ IF ~Global("IS#I25End","GLOBAL",2) Global("IS#I2Quest","GLOBAL",12)~ THEN @6136
  == ~IS#I25B~ IF ~Global("IS#I25End","GLOBAL",2) Global("IS#I2Quest","GLOBAL",12)~ THEN @6137
  == ~ED#E25B~ IF ~Global("IS#I25End","GLOBAL",2) Global("IS#I2Quest","GLOBAL",12)~ THEN @6138
  == ~IS#I25B~ IF ~Global("IS#I25End","GLOBAL",2) Global("IS#I2Quest","GLOBAL",12)~ THEN @6139
  == ~ED#E25B~ IF ~OR(2) Global("IS#I25Ald","GLOBAL",2) Global("IS#I25Ald","GLOBAL",3) Global("IS#I25End","GLOBAL",0) Global("IS#I2Quest","GLOBAL",12)~ THEN @6136
  == ~IS#I25B~ IF ~OR(2) Global("IS#I25Ald","GLOBAL",2) Global("IS#I25Ald","GLOBAL",3) Global("IS#I25End","GLOBAL",0) Global("IS#I2Quest","GLOBAL",12)~ THEN @6137
  == ~ED#E25B~ IF ~OR(2) Global("IS#I25Ald","GLOBAL",2) Global("IS#I25Ald","GLOBAL",3) Global("IS#I25End","GLOBAL",0) Global("IS#I2Quest","GLOBAL",12)~ THEN @6138
  == ~IS#I25B~ IF ~OR(2) Global("IS#I25Ald","GLOBAL",2) Global("IS#I25Ald","GLOBAL",3) Global("IS#I25End","GLOBAL",0) Global("IS#I2Quest","GLOBAL",12)~ THEN @6139
  == ~ED#E25B~ IF ~Global("IS#I25End","GLOBAL",2) !Global("IS#I2Quest","GLOBAL",12)~ THEN @6171
  == ~IS#I25B~ IF ~Global("IS#I25End","GLOBAL",2) !Global("IS#I2Quest","GLOBAL",12)~ THEN @6172
  == ~ED#E25B~ IF ~Global("IS#I25End","GLOBAL",2) !Global("IS#I2Quest","GLOBAL",12)~ THEN @6173
  == ~IS#I25B~ IF ~Global("IS#I25End","GLOBAL",2) !Global("IS#I2Quest","GLOBAL",12)~ THEN @6174
  == ~ED#E25B~ IF ~Global("IS#I25End","GLOBAL",0) Global("IS#I2Quest","GLOBAL",12) !Global("IS#I25Ald","GLOBAL",2) !Global("IS#I25Ald","GLOBAL",3)~ THEN @6171
  == ~IS#I25B~ IF ~Global("IS#I25End","GLOBAL",0) Global("IS#I2Quest","GLOBAL",12) !Global("IS#I25Ald","GLOBAL",2) !Global("IS#I25Ald","GLOBAL",3)~ THEN @6172
  == ~ED#E25B~ IF ~Global("IS#I25End","GLOBAL",0) Global("IS#I2Quest","GLOBAL",12) !Global("IS#I25Ald","GLOBAL",2) !Global("IS#I25Ald","GLOBAL",3)~ THEN @6173
  == ~IS#I25B~ IF ~Global("IS#I25End","GLOBAL",0) Global("IS#I2Quest","GLOBAL",12) !Global("IS#I25Ald","GLOBAL",2) !Global("IS#I25Ald","GLOBAL",3)~ THEN @6174
  == ~ED#E25B~ IF ~Global("IS#I25End","GLOBAL",4)~ THEN @6140
  == ~IS#I25B~ IF ~Global("IS#I25End","GLOBAL",4)~ THEN @6141
  == ~ED#E25B~ IF ~Global("IS#I25End","GLOBAL",4)~ THEN @6142
  == ~IS#I25B~ IF ~Global("IS#I25End","GLOBAL",4)~ THEN @6143
  == ~ED#E25B~ IF ~Global("IS#I25End","GLOBAL",0) Global("IS#I2Quest","GLOBAL",13)~ THEN @6140
  == ~IS#I25B~ IF ~Global("IS#I25End","GLOBAL",0) Global("IS#I2Quest","GLOBAL",13)~ THEN @6141
  == ~ED#E25B~ IF ~Global("IS#I25End","GLOBAL",0) Global("IS#I2Quest","GLOBAL",13)~ THEN @6142
  == ~IS#I25B~ IF ~Global("IS#I25End","GLOBAL",0) Global("IS#I2Quest","GLOBAL",13)~ THEN @6143
  == ~ED#E25B~ IF ~OR(2) GlobalLT("IS#I2Quest","GLOBAL",10) Global("IS#I2Quest","GLOBAL",11) Global("IS#I25End","GLOBAL",0)~ THEN @6144
  == ~IS#I25B~ IF ~OR(2) GlobalLT("IS#I2Quest","GLOBAL",10) Global("IS#I2Quest","GLOBAL",11) Global("IS#I25End","GLOBAL",0)~ THEN @6145
  == ~ED#E25B~ IF ~OR(2) GlobalLT("IS#I2Quest","GLOBAL",10) Global("IS#I2Quest","GLOBAL",11) Global("IS#I25End","GLOBAL",0)~ THEN @6146
  == ~IS#I25B~ IF ~OR(2) GlobalLT("IS#I2Quest","GLOBAL",10) Global("IS#I2Quest","GLOBAL",11) Global("IS#I25End","GLOBAL",0)~ THEN @6147
EXIT

// --- 3 (Isolde opens): the day after --------------------------------------------
CHAIN IF ~IsValidForPartyDialogue("%is_elara_dv%")
See("%is_elara_dv%")
Global("IS#I25BElara","GLOBAL",2)
RealGlobalTimerExpired("IS#I25BElaraTimer","GLOBAL")~ THEN ~IS#I25B~ is_i25_elara3
  @6150 DO ~%is_i25_banter_next%~
  == ~ED#E25B~ @6151
  == ~IS#I25B~ @6152
  == ~ED#E25B~ @6153
  == ~IS#I25B~ @6154
  == ~ED#E25B~ @6155
  == ~IS#I25B~ @6156
EXIT

// --- 4 (Elara opens): before the end --------------------------------------------
// If both romance the player (IS#I2RomActive 1 and ED#E2RomActive 1) they talk
// about what comes after the Throne for the three of them (SoA banter 6 already
// settled the sharing): warm and dry, never a rivalry, and nothing ends.
// Otherwise Elara asks for letters. No global changes but the counter.
CHAIN IF ~IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
Global("IS#I25BElara","GLOBAL",3)
RealGlobalTimerExpired("IS#I25BElaraTimer","GLOBAL")~ THEN ~ED#E25B~ is_i25_elara4
  @6160 DO ~%is_i25_banter_next%~
  == ~IS#I25B~ @6161
  == ~ED#E25B~ IF ~Global("IS#I2RomActive","GLOBAL",1) Global("ED#E2RomActive","GLOBAL",1)~ THEN @6162
  == ~IS#I25B~ IF ~Global("IS#I2RomActive","GLOBAL",1) Global("ED#E2RomActive","GLOBAL",1)~ THEN @6163
  == ~ED#E25B~ IF ~Global("IS#I2RomActive","GLOBAL",1) Global("ED#E2RomActive","GLOBAL",1)~ THEN @6164
  == ~IS#I25B~ IF ~Global("IS#I2RomActive","GLOBAL",1) Global("ED#E2RomActive","GLOBAL",1)~ THEN @6165
  == ~ED#E25B~ IF ~Global("IS#I2RomActive","GLOBAL",1) Global("ED#E2RomActive","GLOBAL",1)~ THEN @6166
  == ~ED#E25B~ IF ~OR(2) !Global("IS#I2RomActive","GLOBAL",1) !Global("ED#E2RomActive","GLOBAL",1)~ THEN @6167
  == ~IS#I25B~ IF ~OR(2) !Global("IS#I2RomActive","GLOBAL",1) !Global("ED#E2RomActive","GLOBAL",1)~ THEN @6168
  == ~ED#E25B~ IF ~OR(2) !Global("IS#I2RomActive","GLOBAL",1) !Global("ED#E2RomActive","GLOBAL",1)~ THEN @6169
  == ~IS#I25B~ IF ~OR(2) !Global("IS#I2RomActive","GLOBAL",1) !Global("ED#E2RomActive","GLOBAL",1)~ THEN @6170
EXIT
