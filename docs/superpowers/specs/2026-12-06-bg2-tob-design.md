# Isolde Ashveil – Shadows of Amn and Throne of Bhaal

Design for adding Isolde to Baldur's Gate II: Enhanced Edition, both Shadows of Amn (SoA) and Throne of Bhaal (ToB), before her first public release.

## Intent

Isolde exists in BG:EE (v0.1.0, not yet released). Before the first release she gets her full story: a slow, mature romance, her personal quest "The Unquiet Dead" about her mentor Father Aldren, and her mace's growth from +1 to +5. The user wants it as rich in dialogue as Elara Dawnshield's BG2 and ToB components ("many dialogues, a real romance").

Her BG1 arc sets up the quest: Aldren died in a necromancer's crypt under Athkatla, and his body disappeared. In SoA she is home in Athkatla, and the truth is worse than she feared: Aldren still exists as an intelligent undead. He remembers everything, he still loves her like a daughter, and he does not want to die. The quest's heart is the conflict between her faith (undeath is the one thing she cannot forgive) and her love for the man who raised her. It is not about combat.

## Goals

- Isolde is recruitable in SoA and ToB in BG2:EE, in the same mod and download as the BG1 part.
- **Friendship track** in SoA and ToB for players who do not romance her.
- **Romance** in SoA and ToB, open to every player character, slow-burning and character-driven: trust, intellectual connection, dry flirting, her fear of losing someone she loves again, the protagonist's Bhaalspawn heritage and relationship with death, and her gradual willingness to accept happiness. She starts reluctant and slowly shows a more affectionate, playful and intimate side.
- **Personal quest "The Unquiet Dead"** in SoA, dialogue-driven, with three outcomes, and a follow-up in ToB.
- **Final Mercy** becomes +3 when the SoA quest ends and +5 in ToB.
- **Banters** with Elara Dawnshield (SoA and ToB, continuing their friendship) and with vanilla companions; **interjections** at story moments.
- **ToB:** the Fate Spirit can bring her, her own talks, an epilogue that depends on the quest, the romance and the player's last choice.

## Non-goals

- New areas or new art; voice acting or sounds; translations.
- EET support (later; nothing here should block it).
- Romance-conflict scenes that end anyone's romance.

## Anti-goals

- **Her romance never breaks because of other romances.** Any number of romances can run at once (vanilla, Elara, others). She may comment once, but nothing ends.
- **Her romance only ends if the player turns down every invitation** (see Romance). No single answer, quest outcome or rival romance ends it.
- **Quest consequences are real but always repairable.** A painful outcome can freeze the romance; a reconciliation is always possible.
- The quest never makes her leave the party, and dismissing her has no story consequences.
- Intimacy is implied and fades to black, as in the original BG2 romances.
- She is not a gothic caricature: warm, dry-humoured, pragmatic, reserved about her feelings. Death is natural to her; undeath is the crime.

## Constraints

- WeiDU v251 in `tools/weidu/`; macOS ARM64 for development. Test games: BG:EE and BG2:EE under `~/Library/Application Support/Steam/steamapps/common/`.
- Prefix `IS#` for every resource and global; resource names at most 8 characters; BG2 names must not collide with the BG1 ones (EET later).
- All text in `.tra` files; vanilla files are patched in place (`APPEND`, `EXTEND_TOP`, `CHAIN`, `I_C_T`), never replaced; creatures built with `CREATE CRE`.
- Verified in BG2:EE: Graveyard District `AR0800` with tomb and crypt areas `AR0801`–`AR0813`; banter files `BKELDOR`, `BJAHEIR`, `BMINSC`, `BIMOEN2`, `BAERIE`, `BANOMEN`, `BVICONI`, `BEDWIN`, `BKORGAN`, `BVALYGA`, `BNALIA`, `BHAERDA`, `BCERND`, `BMAZZY`, `BJAN`, `BNEERA`, `BDORN`, `BRASAAD`, `BHEXXAT` exist.
- Elara Dawnshield (separate mod, prefix `ED#`) is the technical reference for everything in BG2/ToB: component layout, talk engine, romance counters, ToB Fate Spirit pattern, epilogue blocks. Since Elara v0.3.1 her romance runs alongside others.

## Approaches

- **A. One installer, three components (chosen).** Component 0 BG1 (exists), component 1 SoA (`GAME_IS ~bg2ee~`), component 2 ToB (needs component 1). Logic in `lib/bg2.tpa` and `lib/tob.tpa`, content in `bg2/` and `tob/`, text in `tra/english/bg2_*.tra` and `tob_*.tra`. Same as Elara, so all proven code carries over.
- B. Separate mods for BG1 and BG2: duplicates the mace, portraits and text; rejected.
- C. New areas for the crypt: needs new art we do not have; rejected.

Quest scope, chosen by the user: **dialogue-driven** (like Elara's hearing): clues in the city, one existing crypt, one or two fights, and a long deciding conversation. Not a dungeon.

## Story

### Meeting her in SoA

*(Builder's call)* She is in the Graveyard District (`AR0800`), by a grave she tends while she searches for Aldren, open to recruitment from Chapter 2. As in Elara, the first dialogue lets the player say they travelled with her before (sets a global; the meeting plays as a reunion). Dismissal: wait here, or go back to the Graveyard District; re-recruit at any time.

Creature *(builder's call)*: Fighter/Cleric, same experience as Elara's SoA creature, so she arrives at a comparable power level; same stats and colours as BG1; Mace ★★★ or higher, War Hammer ★, Sword and Shield ★★; Final Mercy +1, plate or splint mail, shield, a few potions; a sensible memorized priest spell list.

### The Unquiet Dead (SoA)

1. **Clues.** Partway into SoA (gated on her friendship counter and Chapter), she hears that something walks the old crypts and speaks with Aldren's voice. One or two short scenes in the Graveyard District lead to a specific crypt.
2. **The crypt.** *(Builder's call)* one of `AR0801`–`AR0813` that vanilla uses little or not at all, chosen after checking its scripts and actors. One or two fights: the necromancer's leftover servants, and optionally the necromancer who raised Aldren. Existing undead creatures, no new art.
3. **Aldren.** A long conversation with Aldren (an intelligent undead, built with `CREATE CRE` on an existing animation). He is himself: gentle, funny, proud of her, and he does not want to die. Isolde and the player both speak.
4. **The choice** (the player decides, Isolde argues):
   - **Rest.** Isolde performs Jergal's rite and Aldren is laid to rest. Her faith in Jergal holds.
   - **Mortality.** They seek to return him to life, so he can die as a mortal man when his time comes. *(Builder's call)* this goes through a temple in the Temple District (a priest who can perform a true resurrection, paid in gold or a favour) and costs a short extra step. It pulls her faith towards Kelemvor, the god who judges the dead fairly.
   - **Acceptance.** Aldren stays as he is, hidden in his crypt, promising never to harm the living. Isolde is shaken; her faith wavers, and ToB returns to it.

   **Faith is narrative only** (decided by the user): one global (`IS#Faith`: Jergal, Kelemvor or doubt) that dialogue, ToB and the epilogue read. Her class, kit, spells and Turn Undead never change.
5. **Her wish** (decided by the user). Isolde only ever wishes for **Rest** or **Mortality**, never for Acceptance: keeping him undead always goes against her. Which of the two she hopes for is shaped by earlier answers: replies about faith, duty and letting go pull her towards Rest; replies about love, hope and second chances pull her towards Mortality. *(Builder's call)* friendship and romance talks before the quest raise one of two counters (`IS#WishRest`, `IS#WishLife`); the higher one decides, ties go to Rest. In the Aldren conversation she says what she hopes for, so the player chooses knowingly. Choosing against her wish (the other of the two, or Acceptance) has consequences (below).
6. **Reward.** Final Mercy becomes +3 in every outcome; its description and a blessing differ by outcome *(builder's call: e.g. bonus against undead or a once-a-day ability matching the outcome)*. Aftermath talks follow (2–3).

### Consequences and repair

- Going against her wish **freezes** the romance (and adds a cold note to friendship talks) until a **reconciliation talk**. That talk comes after the next rest following a set delay; if the player answers coldly, it comes back later. It always remains possible to repair, never ends the romance.
- Outcome and freeze are stored in globals that ToB reads.

### Romance (SoA)

- Starts from a reply in an early friendship talk, open to every player character. About **15–20 romance talks** through SoA, interleaved with friendship talks and the quest. Themes from the spec: trust, vulnerability, intellect, dry flirting, fear of losing someone again, the Bhaalspawn's relationship with death (Irenicus, the stolen soul), and accepting happiness.
- **Invitations.** At three or four points she offers to go further (a confession, a first kiss, a night together after a rest that fades to black, a quiet promise). Each invitation has a "not now / let's stay friends" reply.
- **Ending rule.** A declined invitation is set aside and the romance moves on to the next one; a set-aside invitation is offered again later (once more, after the following romance talk). The romance only ends when the player has declined **every** invitation, including the second offers. Nothing else ends it. *(Builder's call)* pending invitations carry over into ToB, where the remaining ToB invitations count too; a frozen romance (see Consequences) holds its pending invitations until the reconciliation.
- **Other romances.** Never block or end hers. If another romance is committed (vanilla `<Name>RomanceActive` 2, or Elara's `ED#E2RomActive` 1), she has **one** honest, dry talk about it, and the player can reassure her. Then everything goes on.
- Friendship track: about **10 friendship talks** for every player, romance or not.

### Throne of Bhaal

*(Builder's calls on the cases the SoA quest leaves open:)*

- **Quest never done in SoA** (a fourth state, "unresolved"). In ToB she tells the player that Aldren still waits in Athkatla and that she cannot go back now; the ToB follow-up becomes a short version of the choice (Rest, Mortality, Acceptance) through a dream or vision of Aldren. Final Mercy goes straight from +1 to +5 at its end.
- **Met first in ToB** (Fate Spirit, never met in SoA). Same as "unresolved" for the quest. ToB has its own romance-opening reply in an early ToB talk, so the romance is open to every player character in ToB as well.

- **Joining.** As Elara: if she is in the party at the end of SoA she comes along; otherwise the Fate Spirit can bring her (at the same experience as vanilla ToB joiners). A player who never met her in SoA can meet her there.
- **Talks.** About 7 friendship talks and, if the romance is active, 5–7 romance talks. Themes: Bhaal's children and death, what she wants afterwards, her god (Jergal, Kelemvor, or doubt), the Throne.
- **Aldren's follow-up**, one per SoA outcome *(builder's call on details)*:
  - Rest: she receives a sign that he is at peace; her faith is confirmed.
  - Mortality: Aldren lives his last days as an old man; news of his natural death, which she can finally grieve properly.
  - Acceptance: Aldren, or something wearing him, becomes a test; she must decide again, with the player.
- **Final Mercy +5** when the follow-up ends.
- **Epilogue** in several versions depending on outcome, faith, romance and the player's last choice (ascension or mortality).

### Banters and interjections

- **Elara:** about 6–8 SoA and 3–4 ToB banters, both opening, continuing their friendship; they can talk about the quest and about each other's romances with the player if both are active.
- **Vanilla companions** *(builder's call on the list)*: about 8 in SoA, for example Keldorn, Jaheira, Minsc, Imoen, Aerie, Anomen, Viconia, Edwin, Korgan; about 4 in ToB including Sarevok.
- **Interjections:** about 8 in SoA at moments about death and undeath (for example Bodhi and the vampires, the Graveyard District, the Unseeing Eye cult, Spellhold, Irenicus), each checked against decompiled vanilla dialogue states. *(Builder's call on the list.)*

## Left to the builder

- Exact areas, coordinates, CRE stats and spell lists, chosen after checking area data as for BG1.
- Talk counts within the ranges above, the global layout (mirroring Elara's `ED#E2*` structure) and delays in `lib/config.tpa`.
- Writing all dialogue in Isolde's voice, in English, in BG2's tone.
- Tests: `check-install.sh` for BG2 files plus structural checks (like Elara's `bg2-checks.sh`), install/uninstall/reinstall on BG2:EE, and an in-game checklist in `DEVELOPMENT.md`.
- Order of work: SoA first (meeting, friendship, quest, romance, banters, interjections), then ToB.
