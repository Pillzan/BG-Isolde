# Isolde Ashveil: notes for other mods (crossmod)

This file is for modders who want to write content that involves Isolde, for example a banter, a romance or an interjection from another companion. It describes the names you can rely on. The names are stable: a later version of Isolde will not rename them.

## Which names exist where

Isolde has one script name per game, and on EET one script name in every campaign. Her dialogue files differ per game. The table lists them as they are on disk **before `EET_end` runs**.

| | BG:EE (component 0) | BG2:EE (components 1, 2) | EET (component 3) |
|---|---|---|---|
| Script name | `IS#ISOL` | `IS#I2` | `IS#ISOL` in every campaign |
| First meeting, reunion | `IS#ISOL` | `IS#I2` | `IS#ISOL` (BG1), `IS#I2` (SoA) |
| Post (dismissed) | `IS#ISOLP` | `IS#I2P` (SoA), `IS#I25P` (ToB) | all of these |
| Joined (talks, interjections) | `IS#ISOLJ` | `IS#I2J` (SoA), `IS#I25J` (ToB) | all of these |
| Banter | `IS#ISOLB` | `IS#I2B` (SoA), `IS#I25B` (ToB) | all of these |

On BG:EE with Siege of Dragonspear merged, her SoD interjection states are in `IS#ISOLJ`, and so is her talk on the march (the follow-up to the Baldur's Gate flirt). Her SoD banters open from `IS#ISOLB` (Rasaad, Baeloth, Minsc, Voghiln, M'Khiin and half of the eight with Elara) or from another file: Dorn, Neera, Corwin and Glint from the companion's own (`BDDORNB`, `BDNEERAB`, `BDCORWIB`, `BDGLINTB`; each is created empty if the game has none), the other half of the Elara banters from Elara's banter file `ED#ELARB`. Four of her interjections have an Elara branch, spoken from Elara's SoD join file (`ED#ELARJ` on BG:EE, `ED#E2J` on EET). On EET the SoD interjection states are states of `IS#I2J` (her SoD join file there), added only on EET; they are not part of the names you can rely on, and nothing outside this mod should refer to them.

The creature resources are `IS#ISOL.CRE` (BG1), `IS#I2.CRE` (SoA) and `IS#I2T.CRE` (ToB, if she is summoned for the first time). On EET the script name of all of them is `IS#ISOL`, so `InParty("IS#ISOL")`, `Dead("IS#ISOL")` and `ActionOverride("IS#ISOL", ...)` work in every campaign. On BG2:EE (not EET) her script name is `IS#I2`.

## What `EET_end` does to the dialogue names

`EET_end` reads `CAMPAIGN.2DA` and merges the join dialogues that share a script name into the first one it finds, which for Isolde is `IS#I2J`:

- `IS#ISOLJ` and `IS#I25J` are appended to `IS#I2J`, each once.
- The join column of the dialogue tables (`BGDIALOG`, `BDDIALOG`, `PDIALOG`, `25DIALOG`) and every transfer into the merged files are rewritten to point at `IS#I2J`.
- The banter tables (`BGBANTER`, `BDBANTER`, `INTERDIA`, `25BANTER`) are not rewritten: `EET_end` only adds a row for a script name that a table lacks, copied from another table. Isolde has her own row in each (`IS#ISOLB`, `IS#ISOLB`, `IS#I2B`, `IS#I25B`), so her banter files keep their names.

So the names in the table are valid before `EET_end` runs, and only then. Your mod must install **before `EET_end`**. Then your `EXTERN`, `I_C_T`, `CHAIN` and `ADD_TRANS_TARGET` references to `IS#ISOLJ` and `IS#I25J` are rewritten together with ours. Reach BG1 content through `IS#ISOLJ`, never through `IS#I2J`: after the merge, its states sit in `IS#I2J` under other numbers. The state numbers of `IS#I2J`'s own SoA states stay as they are, so references to those are stable.

Isolde's own component 3 refuses to install if `EET_end` is already installed.

## Globals you can read

All globals use the `GLOBAL` scope. Read them, do not write them.

| Global | Game | Meaning |
|---|---|---|
| `IS#Spawned` | BG1 | 1 once she has been created in BG1 |
| `IS#Met` | BG1 | 1 after the first conversation |
| `IS#Joined` | BG1 | 1 once she has joined the party at least once |
| `IS#KickedOut` | BG1, SoD | 1 while she is dismissed and waiting |
| `IS#Talk` | BG1 | Friendship talk counter: even = waiting, odd = a talk is ready, 16 = all done |
| `IS#TalkB` | BG1 | Her eight talks of v0.8.0, beside `IS#Talk`: even = waiting, odd = a talk is ready, 16 = all eight done. Talk n is ready at 2n-1. The same talk timer as `IS#Talk` |
| `IS#Warmth` | BG1 | Warm replies the player picked in her talks: 0-4 |
| `IS#Promise` | BG1 | 1 if the player promised to go to Athkatla with her |
| `IS#Flirt` | BG1 | Flirting replies the player picked in her talks: 0-4 |
| `IS#FlirtTalk` | BG1 | Her four flirt conversations of v0.8.0: even = waiting, odd = one is ready (conversation n at 2n-1), 8 = all four done. It is not a count of flirt replies; `IS#Flirt` stays 0-4 and keeps its meaning |
| `IS#Flirt2` | BG1 | Times the player kept the flirt going in those conversations (once per conversation, not in the fourth): 0-3. A seed for later games; nothing in BG1 reads it |
| `IS#Talk9` | BG1 | The Chapter 7 talk: 0 not ready, 1 ready, 2 played |
| `IS#FlirtEnd` | BG1; read in SoD and, on EET, SoA | How the BG1 flirting ended: 0 never came to a head, 1 confirmed, 2 kept as friendship |
| `IS#BT` | BG1 | "The Body Trade": 0 no quest, 1-9 the stages, 10 done (see `DEVELOPMENT.md`) |
| `IS#BTLeader` | BG1 | Outcome: 0 the gang leader died in the fight, 1 handed to the Flaming Fist, 2 killed after surrender, 3 left tied |
| `IS#BElara2` | BG1 | Her five later banters with Elara (banters 9-13 in the sequence), once `IS#BElara` is 8: 0-5 |
| `IS#BTease` | BG1 | The tease with Elara: 0 not yet, 1 played. Needs `IS#BElara2` 5, Chapter 5 or later, `IS#Flirt` and `ED#ElaraFlirt` above 0, and neither `IS#FlirtEnd` nor `ED#ElaraFlirtEnd` 2 |
| `IS#Story1` to `IS#Story8` | BG1 | The eight story scenes with Elara: 0 not yet, 1 ready, 2 played, 3 dropped (the chapter moved on, or Evelyn's build played it). Scenes 1-8: the Nashkel mines, Tazok's letters, the Cloakwood mine, the first time in the city of Baldur's Gate, the arrest in Candlekeep, the Bhaal reveal, Sarevok unmasked, the Undercity |
| `IS#SoDMet` | SoD | 1 after the reunion in SoD, after any SoD dismissal, or if she was in the party when SoD began |
| `IS#SoDFlirt` | SoD | 1 once her follow-up to the BG1 flirting has been seen |
| `IS#SoDMoved` | SoD | 0 not placed, 1 Ducal Palace, 2-4 the camp where she was sent or waits |
| `IS#EETParting` | EET | How she left the BG1/SoD party: 1 parted after BG1, 2 left behind in SoD, 3 with the party when SoD ended |
| `IS#I2Spawned` | SoA | 1 once `AR0800` has dealt with her: created, moved there, or found dead. On EET also set when ToB's pocket plane brings the Isolde who exists |
| `IS#I2Reunion` | SoA, EET | 1 if she knows the player from before: on BG2:EE the player said they travelled with her in BG1; on EET it is also set when she was in the party in BG1/SoD, not merely met |
| `IS#I2Met` | SoA | 1 after the first conversation in SoA. On EET the ToB pocket plane (`eet_ar4500.baf`) also sets it for a BG1/SoD companion that SoA never met |
| `IS#I2KickedOut` | SoA | 1 while she is dismissed |
| `IS#I2Friend` | SoA | Friendship counter: even = waiting, odd = talk ready, 20 = all done |
| `IS#I2Rom` | SoA | Romance counter: even = waiting, odd = talk ready, 62 = SoA romance over |
| `IS#I2RomActive` | SoA | 0 not started, 1 active, 2 ended, 4 dormant (every SoA invitation declined twice), 5 ended by the rivalry choice with Elara (ToB) |
| `IS#I2BRival` | SoA | Rivalry banters with Elara played, 0-6 (both romances active, both in the party) |
| `IS#I2BRivalTimer` | SoA | Real-time delay between them |
| `IS#I2Quest` | SoA | "The Unquiet Dead": 0 none, 1 clues heard, 2 crypt located, 3 Aldren met, 10 Rest, 11 Mortality pending, 12 Mortality done, 13 Acceptance |
| `IS#Faith` | SoA | 1 Jergal, 2 Kelemvor, 3 doubt |
| `IS#I2Summoned` | ToB | 0 never, 1 once the Fate Spirit has been asked to bring her, 2 met in ToB or in a ToB party (she can no longer be summoned) |
| `IS#Joke` | SoA, ToB | Jokes of the romance heard: 0-11, one count for both campaigns |
| `IS#I25Friend` | ToB | ToB friendship talk counter: even = waiting, odd = ready, 14 = done |
| `IS#I25BRival` | ToB | Rivalry banters with Elara before the choice, 0-4 |
| `IS#I25BRivalTimer` | ToB | Real-time delay between them |
| `IS#I25BRivalEnd` | ToB | The closing banter after the choice: 0 not played, 1 played |
| `IS#RivFreeze` | ToB | 1 while both ToB romances (hers and Elara's) are frozen until the player chooses between them; only while both women are in the party |
| `IS#RivTalk` | ToB | The choice talk: 0 not ready, 1 ready, 2 waiting for a rest ("not yet"), 3 done |
| `IS#RivDefer` | ToB | "Not yet" answers given in the choice talk, 0-2 |
| `IS#RivTimer` | ToB | Real-time timer from the freeze to the first offer of the choice talk |
| `IS#RivRejoin` | ToB | Real-time pause (5 minutes) before a choice talk that is already ready (`IS#RivTalk` 1) starts, set when both women are back in the party and the freeze returns |
| `IS#RivChoice` | ToB | 0 none, 1 Elara, 2 Isolde, 3 neither, 4 no answer before the final battle (set in `AR6200`). The one not chosen ends her romance and stays in the party |
| `IS#I25Rom` | ToB | ToB romance counter: even = waiting, odd = ready, 22 = done |
| `IS#I25Ald` | ToB | Aldren's follow-up: 0 not started, 20 = done |
| `IS#I25End` | ToB | How Aldren's story ended: 1 at peace, 2 died a mortal man, 3 laid to rest, 4 spared again |

`IS#TalkB`, `IS#FlirtTalk`, `IS#Flirt2`, `IS#BElara2`, `IS#BTease` and `IS#Story1` to `IS#Story8` (v0.8.0) are stable names with the ranges above. `IS#Flirt` stays 0-4 and `IS#FlirtEnd` stays 0-2: the new flirt conversations never write either of them, and never write `IS#Talk` or `IS#Talk9`. A mod that wants to start its own BG1 talk with her should wait while `IS#Talk` or `IS#TalkB` is odd, or `IS#FlirtTalk` is odd, as her own blocks do. Her internal helpers `IS#FTimer`, `IS#FTimerStarted` and `IS#F4Started` are not part of the contract. The two talks about Elara and Evelyn (`IS#TalkB` 3 and 7) read `ED#ElaraTalkTimerStarted` and `EM#TalkTimerStarted` (that companion has been in the party) and are skipped, not delayed, when those are 0.

The story scenes are written to coexist with the Evelyn Marlowe mod's own version (`EM#Story1` to `EM#Story8`, same meanings), played when Evelyn is in the party instead of Isolde. The rule between the builds: a scene raises only while the other build's `Story<n>` is not 2, and a ready scene (1) drops to 3 as soon as the other build's value is 2, so each scene plays at most once per game and scenes 6-8 are never blocked by a scene the other build already played. The scenes need Isolde and Elara in the party and Evelyn not; scene 5 raises on `Teth` above 0 in Chapter 6, scene 7 on `SarevokBehavior` above 0 and scene 8 on `EnteredElderCity` 1. Scene 6 raises at the latest when Sarevok is unmasked (`SarevokBehavior` above 0), without waiting for the talk 9s; scenes 7 and 8 raise only after the earlier scene (6, and 7 for 8) is 2 or 3. Read these globals, do not write them.

Global names of one-time banters and interjections follow `IS#B<Name>` / `IS#I<Name>` (BG1), `IS#SoDB<Name>` (SoD), `IS#I2B<Name>` / `IS#I2I<n>` (SoA) and `IS#I25B<Name>` / `IS#I25I<n>` (ToB, the reactions to the main plot). The life-arc banters that a companion speaks to her are played once each: `IS#ArcB<Name><n>`, where `<n>` is unique to that banter across all games (Minsc has three, 1 in BG1, 2 in SoA and 3 in ToB). `IS#Arc` is her life-arc counter, read-only for other mods: 0-3 Baldur's Gate, 10-11 Siege of Dragonspear, 20-41 Shadows of Amn, 50-53 Throne of Bhaal (53 = the last arc banter has played); it only rises. The Elara banters are counted by `IS#BElara` (BG1), `IS#BElaraSoD` (the eight in SoD, a counter of their own, 0-8; the later six follow `bd_plot`) and `IS#I25BElara` (ToB).

For the full list and what each value means, read the source: the `.d` and `.baf` files under `IS_Isolde/bg1`, `bg2` and `tob`.

## Optional mature romance dialogue

Component 4 appends scenes to Isolde's joined dialogues IS#I2J and IS#I25J and puts blocks on top of her override scripts IS#I2 and IS#I225. It patches no other mod's files. It keeps `IS#MaturePending` (the queued scene: 1, 2, 4 or 6 in SoA, 3 or 5 in ToB) and `IS#Mature1` to `IS#Mature6` (2 played, 3 declined). It reads Elara's `ED#MaturePending`: while Elara has a scene queued, Isolde's scenes wait, so the two mods never offer two scenes on the same rest. Other mods should leave these globals alone.

## What this mod writes into Elara's resources

This applies only when the Elara Dawnshield mod is installed before Isolde (see the installation notes in `README.md`). The rivalry (banters, the choice in Throne of Bhaal, the freeze) plays only while both romances are active (`ED#E2RomActive` 1 and `IS#I2RomActive` 1), both women are in the party, and both are valid for party dialogue. The ToB freeze (`IS#RivFreeze` 1) holds only while both are in the party: if either leaves, it lifts and the romances go on, and it comes back when both are back and nothing was chosen. The rivalry is compiled only if `ED#E2B.DLG` (Shadows of Amn) or `ED#E25B.DLG` (Throne of Bhaal) exists; without Elara's ToB component the freeze and start blocks of `IS#I225.BCS` are compiled as `False()` and never fire.

- **`ED#E2RomActive`.** The ToB choice, and the missing answer in `AR6200`, set it to 2 ("ended by the player") for Elara when she is not chosen or when nobody is. Isolde's own value for the same is `IS#I2RomActive` 5 ("ended by the rivalry choice"). Both values give the friendship variant of the epilogue.
- **`ED#E225.BCS`.** Two changes. Two blocks are put on top of the script (`EXTEND_TOP`, `tob/baf/rivals_elara.baf`). The first sets `IS#RivFreeze` 0 when Isolde is not in the party (her own script does not run then, so Elara's lifts the freeze). The second holds Elara's `ED#E2TobRom` talk counter while `IS#RivFreeze` is 1, with the same rollback as her own block that drops a ready talk when `ED#E2RomActive` is above 1. And her three `ED#E2TobRom` raise blocks are patched in place (the script is decompiled and compiled again) so that each also requires `IS#RivFreeze` 0; the install stops if it does not find exactly three. While the freeze is on, Elara's ToB romance does not advance.
- **`AR6200.BCS`.** Isolde puts a block on top of the area script: if the choice is still open when the final battle begins, it sets `IS#RivChoice` 4, `ED#E2RomActive` 2, `IS#I2RomActive` 5, `IS#RivFreeze` 0 and `IS#RivTalk` 3, so both epilogues are the friendship variants. It does this only if both women are in the party at the Throne; if only one is, nothing changes and the one present keeps her romance epilogue.
- **Dialogue files.** Banters and the choice talk are appended to `ED#E2B.DLG` (SoA banters), `ED#E25B.DLG` (ToB banters) and `ED#E25J.DLG` (Elara's ToB join file: her side of the choice talk and her farewell) with `CHAIN` and `EXTERN`. On EET these references are rewritten by `EET_end` like all others, so install before `EET_end`.

The choice talk's own state lives in `IS#I25J` (`IS#I2J` on EET after `EET_end`): one state with trigger `IS#RivTalk` 1, then three ask states; Elara's lines are in `ED#E25J`. Choosing Elara leaves `ED#E2RomActive` at 1 and sets `IS#I2RomActive` to 5; choosing Isolde sets `ED#E2RomActive` to 2; neither sets both.

Do not write `IS#I2RomActive` or any of the `IS#Riv*` globals from another mod. If your mod changes Elara's `ED#E2RomActive`, a value above 1 stops the rivalry.
