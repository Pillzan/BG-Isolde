// "The Body Trade": two lines for Elara Dawnshield (the ED_Elara mod).
// Compiled with EVALUATE_BUFFER only if both ED#ELARB.DLG and ED#ELARJ.DLG exist
// (lib/bodytrade.tpa),
// after bg1/dlg/bodytrade.d. Her lines go into her joined file ED#ELARJ; her
// script name is ED#ELARA. The two states are passed in by number
// (%is_bt_ldr_talk%, %is_bt_bury_thanks%), found by lib/bodytrade.tpa. Each
// line plays once (its own global) and only when she can speak; the original
// transitions follow unchanged. They carry the BG1 gates too (CHAPTER below 8,
// SOD_fromimport 0), like the quest itself.

// At the hideout, after Corlen introduces himself (IS#BTLDR, ld_talk).
INTERJECT_COPY_TRANS ~IS#BTLDR~ %is_bt_ldr_talk% IS#BTElaraLdr
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("%is_elara_dv%") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @6920
END

// After the burial, before the fade (IS#ISOLJ, bt_bury_thanks).
INTERJECT_COPY_TRANS ~IS#ISOLJ~ %is_bt_bury_thanks% IS#BTElaraBury
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("%is_elara_dv%") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @6921
END
