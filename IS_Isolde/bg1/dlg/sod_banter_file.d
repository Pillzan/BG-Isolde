// Creates an empty banter file named %is_sod_bfile% (no states). Compiled by
// lib/sod.tpa with EVALUATE_BUFFER, only when the game has no such DLG, so that
// bg1/dlg/sod_banters.d can CHAIN into it. SoD games name BDDORNB and BDNEERAB
// in BDBANTER.2DA for Dorn and Neera but ship no such files: SoD's own
// banters are scripted (bdbanNNN area scripts), not dialogue files.
BEGIN ~%is_sod_bfile%~
