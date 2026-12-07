// Isolde's banters with the vanilla companions in Throne of Bhaal. Text:
// tob_banters.tra.
//
// IS#I25B is her ToB banter file (registered in INTERDIA.2DA by lib/tob.tpa);
// this file creates it. Banters that open with a companion's line are
// appended to that companion's own ToB banter file instead, so they fire when
// the engine picks that companion. Each banter plays once, guarded by its own
// IS#I25B<Name> global, and only while both can talk (InParty,
// IsValidForPartyDialogue, See), as the SoA banters (bg2/dlg/banters.d).
// The banters with Elara Dawnshield are in elara.d. None of these changes a
// romance, quest or faith global.
//
// ToB banter files and script names (INTERDIA.2DA, BG2:EE):
//   BSAREV25 Sarevok   BIMOEN25 Imoen2   BVICON25 Viconia   BJAHEI25 Jaheira

BEGIN ~IS#I25B~

// --- 1. Sarevok: a priest of the dead and a man who came back (Sarevok opens) -
CHAIN IF ~InParty("%is_dv%")
IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
Global("IS#I25BSarevok","GLOBAL",0)~ THEN ~BSAREV25~ is_i25_sarevok
  @6200 DO ~SetGlobal("IS#I25BSarevok","GLOBAL",1)~
  == ~IS#I25B~ @6201
  == ~BSAREV25~ @6202
  == ~IS#I25B~ @6203
  == ~BSAREV25~ @6204
  == ~IS#I25B~ @6205
EXIT

// --- 2. Jaheira: the cycle (Isolde opens) ---------------------------------------
CHAIN IF ~InParty("Jaheira")
IsValidForPartyDialogue("Jaheira")
See("Jaheira")
Global("IS#I25BJaheira","GLOBAL",0)~ THEN ~IS#I25B~ is_i25_jaheira
  @6220 DO ~SetGlobal("IS#I25BJaheira","GLOBAL",1)~
  == ~BJAHEI25~ @6221
  == ~IS#I25B~ @6222
  == ~BJAHEI25~ @6223
  == ~IS#I25B~ @6224
  == ~BJAHEI25~ @6225
EXIT

// --- 3. Viconia: keeping and letting go (Viconia opens) -------------------------
// Her answer follows her faith: settled (IS#Faith below 3) or in doubt (3).
CHAIN IF ~InParty("%is_dv%")
IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
Global("IS#I25BViconia","GLOBAL",0)~ THEN ~BVICON25~ is_i25_viconia
  @6240 DO ~SetGlobal("IS#I25BViconia","GLOBAL",1)~
  == ~IS#I25B~ @6241
  == ~BVICON25~ @6242
  == ~IS#I25B~ IF ~GlobalLT("IS#Faith","GLOBAL",3)~ THEN @6243
  == ~IS#I25B~ IF ~GlobalGT("IS#Faith","GLOBAL",2)~ THEN @6247
  == ~BVICON25~ @6244
  == ~IS#I25B~ @6245
  == ~BVICON25~ @6246
EXIT

// --- 4. Imoen: mislaid, not dead (Imoen opens) ----------------------------------
CHAIN IF ~InParty("%is_dv%")
IsValidForPartyDialogue("%is_dv%")
See("%is_dv%")
Global("IS#I25BImoen","GLOBAL",0)~ THEN ~BIMOEN25~ is_i25_imoen
  @6260 DO ~SetGlobal("IS#I25BImoen","GLOBAL",1)~
  == ~IS#I25B~ @6261
  == ~BIMOEN25~ @6262
  == ~IS#I25B~ @6263
  == ~BIMOEN25~ @6264
  == ~IS#I25B~ @6265
  == ~BIMOEN25~ @6266
EXIT
