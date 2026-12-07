# Isolde Ashveil: The Unquiet Dead (walkthrough)

> **Spoiler warning.** This walkthrough reveals the whole of Isolde's personal quest in Shadows of Amn and its ending in Throne of Bhaal: what happened to Father Aldren, every choice, every outcome and every epilogue. If you want to find it out in play, stop reading here.

This guide covers Isolde's personal quest, "The Unquiet Dead" (the Shadows of Amn component), and how it ends in the Throne of Bhaal component. Area codes are given in parentheses for modders.

**A note on timing.** Isolde's talks come one at a time, with a pause between them. The pause is a real-time timer. By default it is **45 minutes of play** in both Shadows of Amn and Throne of Bhaal (`is_bg2_talk_delay` and `is_tob_talk_delay`, 2700 seconds each, in `lib/config.tpa`). If you or your mod installer changed those values, every "45 minutes" below changes with them. Every talk you finish restarts the timer, so no two talks follow each other at once. A few quest steps skip the timer; they are noted below.

**When a talk can start.** A talk that is ready starts on its own only when all of these hold:

- Isolde is in the party.
- Both she and your main character can talk (awake, not held, not silenced and so on).
- There is no combat, and no enemy is in sight.

---

## Part 1: Shadows of Amn

### Before the quest: what she wishes for

From the moment she joins, some of your replies to her shape what she will hope for when she finally finds Aldren. The mod keeps two hidden counters: one for **Rest** (faith, duty, letting go) and one for **Mortality** (love, hope, second chances).

These replies raise them:

- **Friendship talks 1 to 5.** Each has one reply that leans towards Rest and one that leans towards life. In the first talk, for example, "Home is wherever the work is" counts for Rest, and "Home is people, not streets" counts for life. Her other replies count for neither (in talk 1 that includes the reply that starts the romance).
- **Romance opening talks 1 and 2**, if you start the romance. Again, one reply leans each way.

When you meet Aldren, the higher counter becomes her **wish**. A tie goes to Rest. After that moment the wish is fixed for the rest of Shadows of Amn.

You do not have to follow her wish. But the choice you make is measured against it (see "Choosing against her wish" below).

### Stage 1: Clue 1, a rumour in the city

**What happens.** Isolde stops you to pass on a chandler's rumour: something walks the old tombs after dark and talks in an old man's voice, quoting Jergal's ledger. She says that if it is anything at all, it will be in the Graveyard District, in the old tombs on the eastern paths.

**When it triggers.** All of these must be true:

- Chapter 2 or later.
- You have finished at least three of her friendship talks.
- The talk timer has run out (45 minutes after her last talk).
- She is in the party, in one of Athkatla's outdoor districts: the City Gates (AR0020), the Docks (AR0300), the Slums (AR0400), the Bridge District (AR0500), Waukeen's Promenade (AR0700), the Graveyard District (AR0800), the Temple District (AR0900) or the Government District (AR1000). Indoor areas do not count.
- No other talk of hers is waiting to play.

Once it is ready, the talk can play anywhere. All three replies lead to the same result.

### Stage 2: Clue 2, the tomb door

**What happens.** Isolde leads you to a small tomb on the eastern path of the Graveyard District. Its door has been opened recently, and someone has scratched Jergal's sign into the lintel, "badly drawn, the way Aldren drew it in winter." Your journal gains the entry "The Unquiet Dead".

**Where the tomb is.** The tomb is on the east side of the Graveyard District, on the eastern path, roughly halfway between the north and south edges of the map. Its door is Door0807, and its entrance (travel region Tran0807) is at about x 2208–2272, y 1044–1177.

**What makes it fire.** After clue 1, the second talk becomes ready when Isolde is in the party and one of these is true:

- **The timer.** She is in the Graveyard District and the timer has run out again (45 minutes after her last talk, which is clue 1 unless another talk came in between).
- **The door.** Isolde herself walks right up to the tomb's door. This works at once, with no timer. The check is a small radius (20) around x 2211, y 1163, just inside the bottom of the entrance; how far that reaches depends on the engine's distance units, so walk her right onto the doorstep.
- **You went in first.** The party enters the tomb (AR0807) before the talk. The talk then waits and plays at the door as you come back out.

The talk itself only plays in the Graveyard District, so if it became ready inside the tomb, step back outside.

All three replies lead to the same result. "Prepare" is just her answer to one reply; the tomb does not open on a timer, so take all the time you need.

### Stage 3: The crypt (AR0807)

**Getting in.** Enter the tomb with Isolde in the party **after** clue 2. If you enter earlier, the tomb is empty. Once the quest has reached this stage, these appear the first time you enter with her:

- **Father Aldren**, sitting in the alcove at the head of the tomb.
- **Hollis Venn**, a necromancer, on the west side, about 120 pixels from Aldren.
- **Venn's undead**: one Skeleton Warrior and two Greater Ghouls (vanilla creatures).

They are created only once, so reloading or walking in and out does not duplicate them.

**Hollis Venn.** Venn is the necromancer Isolde fought the night Aldren died ("You broke my circle, girl."). He opens a conversation as soon as he sees you. Isolde recognises him and realises that he has had Aldren all along. You can choose:

- **"You're done raising the dead, Venn. Draw."** He turns hostile and you fight.
- **"Leave this city and never come back..."** He calls you generous and walks out of the area. Isolde lets him go, but tells you she did it because you asked, and that she "will be counting the graves" behind him.
- **"Isolde, this one is yours."** She condemns him, and the fight starts.

If Isolde cannot talk when he sees you (asleep, held, out of sight), there is no conversation: he says one line ("More meat for the cellar") and turns hostile at once.

Venn is a level 10 mage. He casts Magic Missile, Agannazar's Scorcher, Stinking Cloud, Mirror Image, Lightning Bolt, Fireball, Remove Magic, Shadow Door and Cone of Cold. The creature file gives 3000 XP for killing him. His undead are there to fight you whatever you decide about him.

**Aldren is safe.** Aldren never fights and cannot be killed or removed. His hit points cannot drop below 1, he is too high in level to be turned, and he is immune to charm, death, disintegration, petrification, imprisonment, maze, banishing and similar effects. If a stray blow or spell makes him hostile, he turns neutral again at once. You can fight freely around him.

### Stage 4: Father Aldren

**When he talks.** Aldren starts the conversation himself once:

- he can see your main character,
- Isolde is in the party and can talk, and
- there is no combat and no enemy in sight.

So deal with Venn and the undead first. If Isolde is not with you, he only says he will wait for her.

**The meeting.** Aldren was raised by Venn with his mind and soul intact. He refused to serve and has sat in his alcove praying at Venn ever since. He greets Isolde as "little lamp". He knows what he taught her, and admits that he does not want to die again: "Is that a sin, do you think? Or only a confession?"

Your first reply only changes a line or two. Then Isolde tells you her wish, which is fixed at this point:

- **Wish for Rest:** she wants to give him Jergal's rite, the ledger closed.
- **Wish for Mortality:** she wants him alive and mortal again, to grow old and die properly.

Either way she asks you not to let her decide alone. Aldren gives you "the deciding vote."

From this point, her later friendship talks (6 to 10) can come.

**The choice.** You have four options:

- **"Isolde should lay you to rest. It is what her faith asks."** Leads to Rest.
- **"We'll find a temple to make you mortal again."** Leads to Mortality.
- **"Stay as you are. Keep your promise..."** Leads to Acceptance.
- **"We need time to think about this."** Nothing is decided. Click Aldren again later (with Isolde in the party) and he offers the same four choices.

### Stage 5: The three outcomes

#### Rest

Isolde kneels and says the Rite of the Closed Ledger. Halfway through, Aldren starts saying it with her. His last words are "Proud of you. Always. Mind the stairs." The screen fades, and he is gone.

- The quest is solved.
- Final Mercy +1 becomes **Final Mercy +3** at once.
- Her faith: **Jergal**.
- This is against her wish if she had hoped for Mortality. In that case she is white-faced and tells you so, but says the rite properly anyway.

#### Mortality

Aldren is delighted at the thought of "knees and all." Isolde says that the Dawnmaster of Lathander, in the Temple District, can perform the rite. Your journal is updated, and the quest stays open.

- This is against her wish if she had hoped for Rest. She says so, and adds "we will speak of this."
- Final Mercy and her faith do **not** change yet. That happens at the temple.

**The temple step.**

1. Go to the temple of Lathander, the Morninglord, in the **Temple District** (AR0902), with Isolde in the party.
2. Talk to the **Dawnmaster**. His usual greeting now has one more reply: "We've come about a dead priest of Jergal who wants to live again." It appears only while this step is open and Isolde can talk.
3. Isolde explains. The Dawnmaster says the rite needs three priests and a night's vigil, and asks for a gift of **5000 gold** or "a service of equal weight." Isolde offers her vow: whenever the Morninglord's house has dead who will not lie quiet, she will lay them down for them. If she had wished for Rest, her vow is more reluctant, but she still makes it.
4. You choose:
   - **"Take this gold for the temple. (Give 5000 gold.)"** Only shown if the party has at least 5000 gold. The gold is spent.
   - **"Accept Isolde's vow, then."** Costs nothing. Nothing later in the mod follows up on the vow.
   - **"We'll come back later."** Nothing changes. Come back when you are ready.

When the Dawnmaster agrees:

- The quest is solved. His priests will keep the vigil at dusk.
- Final Mercy +1 becomes **Final Mercy +3** at once, in the temple.
- Her faith: **Kelemvor**.

**The goodbye.** The next time you enter the crypt, Aldren is standing, wrapped in a temple blanket, cold and hungry and delighted about it. He says goodbye (Isolde joins in if she is with you) and leaves for good. This visit is optional; nothing else waits for it.

**If you cannot get the rite.** If the Dawnmaster is dead, the temple is hostile, or you change your mind, go back to Aldren with Isolde. He offers "Not yet" or **"We couldn't get the rite. We have to choose again."** The second lets you choose Rest or Acceptance instead. Mortality can never leave the quest stuck.

#### Acceptance

Aldren promises to harm no one and never to leave the tomb except to sit in the doorway on warm nights. Isolde does not take it well: "I did not ask for this. I never once asked for this."

- The quest is solved.
- Final Mercy +1 becomes **Final Mercy +3** at once.
- Her faith: **doubt**.
- This is **always** against her wish.
- Aldren stays in his alcove. If you click him later, he says he is keeping his promise and asks after her.

### Final Mercy +3

Every outcome gives Isolde the same item, Final Mercy +3, in place of the +1:

- Rest and Acceptance: in the crypt, the moment you choose.
- Mortality: at the temple, the moment the Dawnmaster agrees.

The mod removes the +1 wherever it is in the party and gives her the +3. She equips it herself.

**The item:**

- +3 mace, 1d6+4 crushing, speed factor 4, weight 8.
- +1d4 crushing damage against undead (as before).
- **Negative Plane Protection** once per day, on a creature she touches (caster level 10). It recharges after resting. This replaces the +1's Remove Fear.
- Usable only by Isolde.

Its description says the silver prayers have "darkened to the colour of old ink" and that the head stays cold.

**The blessing.** The item and its powers are the same for all three outcomes. What differs is how Isolde speaks about it in her second aftermath talk:

- After **Rest** it "feels finished."
- After **Mortality**, Aldren gave it back to her because he needs "a walking stick, not a mace."
- After **Acceptance** it "turns in my hand" whenever she passes a crypt.

### Her faith

The outcome sets her faith, which later talks, banters and her ending read:

| Outcome | Faith |
|---|---|
| Rest | Jergal |
| Mortality (after the temple) | Kelemvor, beside Jergal |
| Acceptance | Doubt |
| Not yet decided, or Mortality still waiting for the temple | Unchanged (she counts as a priestess of Jergal) |

### Choosing against her wish

These choices go against her wish:

- Rest, when she wished for Mortality.
- Mortality, when she wished for Rest.
- Acceptance, always.

When you do, three things happen until you make peace:

- **The romance freezes**, if you are in one. No romance talks or invitations come. A romance talk that was ready goes back to waiting. Friendship talks continue.
- **Friendship talks 6 to 10 end on a cold note.** For example: "Ask me again when I have forgiven you; I am working on it."
- **The aftermath talks wait** until you have reconciled.

**The reconciliation talk.** It becomes ready when all of these are true:

- the talk timer has run out (45 minutes after the outcome, since choosing restarts it),
- **the party has rested** since the outcome, and
- Isolde is in the party.

It comes before any other talk. Isolde says she has been angry with you since the tomb, and ends: "I would like to stop. I don't know how." Her opening depends on the outcome. With Mortality against her wish, it can even come while the rite is still waiting at the temple.

You have four replies:

- **Warm:** "I made the choice I thought was right, but I never wanted it to cost me you. I'm sorry it hurt you, Isolde." or "You don't have to stop being angry today. I'll still be here when you do." These reconcile you. The romance thaws, and the cold notes stop.
- **Cold:** "It was my decision to make. I won't apologise for it." or "You'll get over it. We have more important things to worry about." She stays angry. The talk comes back after another 45 minutes **and** another rest.

To get the reconciliation, keep her in the party, play on for 45 minutes, then rest somewhere safe.

### Aftermath talks

After the outcome, Isolde has **three more talks**, one per timer (45 minutes apart). They come after Rest, after Mortality (only once the temple step is done) and after Acceptance. If the outcome went against her wish, they start only after you have reconciled.

- **Rest:** she buried him properly while you slept; the mace feels finished; she wrote his name in her ledger: "Twice dead, once properly."
- **Mortality:** a letter from Aldren, who has a cold and has "never been so happy in his life"; the mace and his new walking stick; she has started praying to Kelemvor beside Jergal.
- **Acceptance:** she visits him at night and is ashamed of being glad; the mace "remembers what it was for"; her prayers to Jergal feel like letters to someone who has moved house.

The quest also opens other content. The third romance invitation waits until the quest is solved (Rest, Mortality after the temple, or Acceptance).

---

## Part 2: Throne of Bhaal

The ToB component ties up Aldren's story, whatever state you left it in. She can come with you from Shadows of Amn, or the Fate Spirit can bring her to the pocket plane. If the Fate Spirit brings her, she carries Final Mercy +3 if the quest was solved in Athkatla, and +1 if not.

### What carries over

- **A reconciliation you never finished in Shadows of Amn** (never reached, or answered coldly) is ready right at the start of ToB, with no timer or rest. It is the general ToB reconciliation ("We never finished talking about Father Aldren...") with the same warm and cold choices. Cold answers bring it back after another 45 minutes and a ToB rest.
- **Rests do not carry over.** Anything that waits for a rest needs a rest taken in ToB.
- **Unheard Shadows of Amn talks are dropped.** A friendship, romance or aftermath talk that never played in Shadows of Amn does not play in ToB. Only a romance invitation you declined once is offered again.

### When the follow-up triggers

The follow-up always waits until you have heard her **second ToB friendship talk**. ToB friendship talks come one per timer (45 minutes), so expect at least an hour and a half of ToB play first. After that, the follow-up comes before her romance and friendship talks. Only a waiting reconciliation goes first.

Each Shadows of Amn result has its own branch:

| Your SoA result | ToB trigger |
|---|---|
| Rest | timer + a ToB rest |
| Mortality (temple done) | timer, then a second step after another timer |
| Acceptance | being in the **pocket plane** with Isolde (no timer) |
| Unresolved, or met first in ToB | timer + a ToB rest |

"Unresolved" means you never found Aldren, met him but never chose, or chose Mortality but never finished the temple step.

### Branch: Rest

After a rest, Isolde tells you about a dream: a plain room, a ledger, and Aldren correcting someone else's handwriting. He looks up and says "Third verse, little lamp." She knows a closed ledger when she sees one. She wakes to find the words on her mace cut deep and clean, and the metal warm.

- Her faith stays **Jergal**.
- Final Mercy becomes **+5**.

### Branch: Mortality

1. **The letter.** Isolde receives a letter from the Morninglord's temple: Aldren died in his sleep, an old man with a cold, his finger in a book. If Mortality was her wish she says "It is exactly what I asked for"; if not, she says it was not, but a good death all the same. Your four replies (hold her, talk about him, and so on) only change her answer.
2. **The rite.** 45 minutes later, she reads his last request: say the rite for him, "and the third verse properly." She asks you to sit with her. All three replies lead to the rite. The mace changes as she finishes.

- Her faith stays **Kelemvor**.
- Final Mercy becomes **+5** at the end of the rite.

### Branch: Acceptance (the test)

Bring Isolde to the **pocket plane** (AR4500). When there is no fight and no enemy in sight, "Aldren" appears beside her in a flash. He is a copy of the old priest, and he begins his scene once he can see you and Isolde can talk.

Something is wrong. He left the tomb he swore never to leave, and he keeps saying how warm you all are. Isolde sees it: "He never once called me warm." She asks you to let her give him rest. You choose:

- **"Isolde is right. Lay him to rest."** She says the rite and he fades into light. Her faith becomes **Jergal**. This is her wish.
- **"He kept his promise. Let him go back to his tomb."** He vanishes back into the dark. Her faith stays **doubt**. This is **against her wish** ("Twice now, I did not ask for this").
- **"You aren't Aldren. Whatever is wearing his face, show yourself."** He drops the act, and you fight him (Aldren, `IS#ALDT`). Her faith becomes **Jergal**.

In all three cases Final Mercy becomes **+5** as the choice is made. In the fight, that happens when the fight starts.

**Watch out:** attacking him before you choose, even by catching him in an area spell, counts as calling him out and starts the same fight. In this form he has 120 hit points, and unlike the Aldren of the crypt he can be brought down to zero. He attacks on sight once hostile. If you leave the pocket plane before his scene, he waits there.

### Branch: Unresolved, or met first in ToB (the vision)

After a rest, Isolde tells you that she dreamed of Aldren, and "it was not a dream." Her opening depends on the history:

- **She never found him** (including if you first meet her in ToB): she sees him in a tomb under Athkatla, risen and waiting.
- **She found him and left it unsettled:** he is still in his alcove.

The Lord of the Dead lets her reach him once, through sleep. Tonight she must bring him an answer.

**Her wish.** If her wish was never fixed in Shadows of Amn, it is fixed now from the same Rest and Mortality counters, with ties going to Rest. If you meet her for the first time in ToB, those counters were never raised, so her wish is Rest.

You choose:

| Choice | Faith | Against her wish when |
|---|---|---|
| "Give him rest. Say the rite for him tonight." | Jergal | she wished for Mortality |
| "Ask Kelemvor to let him live out his life as a mortal man." | Kelemvor | she wished for Rest |
| "Let him stay as he is. He has harmed no one." | Doubt | always |

Before dawn she finds you awake, tells you how it went, and shows you the mace. It is now **Final Mercy +5**.

### Choosing against her wish in ToB

These choices are against her wish in ToB:

- sparing "Aldren" in the pocket plane,
- Rest or Mortality against her wish in the vision,
- Acceptance in the vision.

They work as in Shadows of Amn:

- An active romance freezes.
- ToB friendship talks 5 to 7 end on a cold note.
- A **ToB reconciliation** becomes ready after 45 minutes **and** a rest, with two warm and two cold replies. Warm replies end the freeze; cold replies bring it back after another 45 minutes and rest.

Her opening fits what happened: Aldren at rest, alive, dead after his mortal years, or still in the dark.

### Final Mercy +5

Every branch ends by replacing whichever Final Mercy she carries (+1 or +3, anywhere in the party) with Final Mercy +5. She equips it herself.

- +5 mace, 1d6+6 crushing, speed factor 4, weight 8.
- +1d4 crushing damage against undead.
- Negative Plane Protection once per day (touch).
- Usable only by Isolde.

The description says a blow from it feels "like a name being crossed out, carefully."

ToB friendship talk 5 (Chapter 9 or later) looks back on how Aldren's story ended.

### How it feeds her epilogue

Her epilogue plays at the very end only if **she is in your party**. It depends on her **faith** and on whether your romance with her is active. With the romance, it also depends on whether you stay mortal or ascend.

| Faith at the end | What the epilogue says of Aldren | Without romance | Romance, you stay mortal | Romance, you ascend |
|---|---|---|---|---|
| Jergal (or never changed) | she gave whatever became of him into Jergal's keeping | IS#EP1 | IS#EP4A | IS#EP5A |
| Kelemvor | he died a mortal man | IS#EP2 | IS#EP4B | IS#EP5B |
| Doubt | he was spared | IS#EP3 | IS#EP4C | IS#EP5C |

How your choices lead there:

- **Rest** in SoA leads to Jergal.
- **Mortality** in SoA leads to Kelemvor.
- **Acceptance** in SoA leads to Jergal if you lay him to rest or fight him in the pocket plane, and to doubt if you spare him again.
- The **vision** sets Jergal, Kelemvor or doubt directly.
- If the follow-up never happens before the end, her faith stays as Shadows of Amn left it.

---

## Tips and troubleshooting

### If a step does not seem to trigger

- **Keep her in the party.** Every talk and every quest step needs Isolde in the party. The timer keeps running while she is away, and dismissing her never resets the quest. Taking her back restarts the timer, so expect a 45-minute wait after rejoining.
- **Wait.** Most steps wait for the 45-minute timer. Only one talk of hers can be ready at a time, and the others queue behind it in this order:
  - Shadows of Amn: reconciliation, then the "other romance" talk, then aftermath, then the clues, then romance, then friendship.
  - Throne of Bhaal: reconciliation, then Aldren's follow-up, then the "other romance" talk, then romance, then friendship.
- **Rest.** The reconciliations need a rest taken **after** the choice (or cold answer) that started them. The ToB Rest dream and the ToB vision only need a rest taken anywhere in ToB; one taken before her second ToB friendship talk counts, unless a cold reconciliation answer came after it. Rest until the rest completes. (Whether an interrupted rest counts depends on the engine; to be safe, finish a full rest.)
- **No enemies in sight.** A ready talk waits until there is no combat and no enemy in view. In the crypt, Aldren will not speak until Venn's undead are gone. Clear the area or step away from hostiles.
- **Both must be able to talk.** Isolde and your main character must both be conscious and free to speak.
- **The right area:**
  - **Clue 1:** one of Athkatla's outdoor districts, from Chapter 2, after three friendship talks.
  - **Clue 2:** plays only in the Graveyard District. If it does not come, walk Isolde up to the door of the small tomb on the eastern path.
  - **The crypt** stays empty until clue 2 has played.
  - **The Mortality step:** talk to the Dawnmaster in Lathander's temple, Temple District, with Isolde able to talk.
  - **ToB Acceptance:** happens only in the pocket plane.
- **Her friendship talks stopped after talk 5?** Talks 6 to 10 wait until you have met Aldren.
- **The ToB follow-up has not started?** It waits for her second ToB friendship talk first.
- **An old Final Mercy +1 in a bag of holding.** When the quest gives her the +3, the mod also removes a +1 that was in a container, once that +1 is back in someone's inventory. It checks about once a minute when no fight is on.

### Upgrading from v0.1.0

Version 0.1.0 shipped the Shadows of Amn component. These changes since then concern the quest:

- **The crypt works in older saves.** Aldren, Venn and the undead are now created by Isolde's own script when she enters the tomb, not by the tomb's area script. They appear even in a save where you visited the tomb before installing the mod.
- **Clue 2 no longer fires the moment you enter the Graveyard District.** It now waits for the timer or for Isolde to reach the tomb's door, and it waits outside if you went into the tomb first.
- **Final Mercy +3 is equipped for her**, and a leftover +1 in a container is cleaned up (see above).
- **Aldren can no longer be removed** by Death Spell or banishing effects before you decide.
- **Small text changes:** Isolde's vow at the temple has a reluctant version when she wished for Rest, and the Mortality journal entry now reads as the Dawnmaster's promise.
- **Carrying a v0.1.0 game into ToB.** In v0.1.0, her registration had no Throne of Bhaal entries. The ToB component now gives her the ToB script and dialogue when ToB starts. As a fallback, it gives them again the first time you visit the pocket plane with her in the party. Without them, Aldren's follow-up and her ToB talks would never start, so if nothing happens in ToB, visit the pocket plane with her.
