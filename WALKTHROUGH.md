# Isolde Ashveil: quest walkthrough

> **Spoiler warning.** This walkthrough has three parts. **Part 0** covers her Baldur's Gate quest, "The Body Trade". It spoils that quest completely, but it says nothing about Baldur's Gate II, so it is safe if you have not played the later games. **Parts 1 and 2** cover her personal quest in Shadows of Amn and its ending in Throne of Bhaal: what happened to Father Aldren, every choice, every outcome and every epilogue. **If you have not played those games, stop reading at the end of Part 0.** If you want to find everything out in play, stop reading here.

This guide covers "The Body Trade" (the Baldur's Gate: Enhanced Edition component), then Isolde's personal quest, "The Unquiet Dead" (the Shadows of Amn component), and how it ends in the Throne of Bhaal component. Area codes are given in parentheses for modders.

- [Part 0: Baldur's Gate, "The Body Trade"](#part-0-baldurs-gate-the-body-trade)
- [Part 1: Shadows of Amn](#part-1-shadows-of-amn)
- [Part 2: Throne of Bhaal](#part-2-throne-of-bhaal)
- [Tips and troubleshooting](#tips-and-troubleshooting)

**A note on timing.** Isolde's talks come one at a time, and most of them wait for a pause. The pause is a real-time timer. By default it is **45 minutes of play** in Baldur's Gate, Shadows of Amn and Throne of Bhaal (`is_talk_delay`, `is_bg2_talk_delay` and `is_tob_talk_delay`, 2700 seconds each, in `lib/config.tpa`). If you or your mod installer changed those values, every "45 minutes" below changes with them. Each of those talks restarts the timer when you finish it, so the next one does not follow at once. Two things run on timers of their own, and can therefore come right after another talk: her ninth talk in Baldur's Gate, which becomes ready **10 minutes of play** after she is first with you in Chapter 7 (`is_talk9_delay`), and the romance jokes in Shadows of Amn and Throne of Bhaal, **30 minutes of play** apart (`is_joke_delay`). A few quest steps skip the timer; they are noted below.

**When a talk can start.** A talk that is ready starts on its own only when all of these hold:

- Isolde is in the party.
- Both she and your main character can talk (awake, not held, not silenced and so on).
- There is no combat, and no enemy is in sight.

---

## Part 0: Baldur's Gate, "The Body Trade"

This part is for the Baldur's Gate: Enhanced Edition component. It tells the whole of "The Body Trade", a detective quest that starts in Nashkel and ends in the city of Baldur's Gate. It reveals nothing about Baldur's Gate II. It spoils every step of this quest, including its people, its fights and its ending.

**The idea.** Isolde has followed the trade in stolen bodies from Athkatla. In Nashkel, graves are being robbed in the same way. The trail runs through a sexton, a carter and a fence to the gang that sells the dead, and it ends with a ledger that tells her where his body was sold.

**What you need.**

- Chapter 3 or later (Isolde's fourth talk needs it).
- Isolde has finished her **fourth friendship talk** (the one about Father Aldren only). In the scripts that is `IS#Talk` 8 or more.
- Isolde must be with you for the quest people to appear and for her own quest talks, so keep her in the party. The sexton, carter and fence dialogues themselves move the quest on without checking for her, but nobody new shows up while she is away. Dismissing her only pauses the quest, and nothing is created twice if you take her back.
- The last part of the quest needs **Chapter 5 or later**, because the city of Baldur's Gate is shut before that.

**The journal.** The quest has one journal title, "The Body Trade". Almost every step adds an entry that names where to go next, so you should never need this guide to know the next step. The entries are quoted below, in the order you see them. **A quest talk never blocks a friendship talk, and never uses its timer.** If both are ready, the friendship talk plays first and the quest talk follows right after.

### Overview

| Step | Where | What you do |
|---|---|---|
| 1 | Nashkel graveyard | Talk to the sexton |
| 2 | Nashkel graveyard, the robbed grave | Isolde reads the grave |
| 3 | North road out of Beregost | Talk to the carter |
| 4 | Docks of Baldur's Gate (Chapter 5+) | Make the fence give up the address, or take his note |
| 5 | Gantolandan's House | Fight the gang, deal with Corlen |
| 6 | After the fight | Find the ledger, hear Isolde read it |
| 7 | After the ledger | Bury the dead, or leave it to Isolde |
| 8 | Later (45 minutes or a rest) | Isolde's last talk, the reward |

### Step 1: Nashkel, the sexton

**What triggers it.** You are in Nashkel (the town, AR4800) with Isolde in the party. You are in Chapter 3 or later and she has finished her fourth talk. A sexton appears in the graveyard, near the west grave plot, and Isolde remarks on him:

> "That man is arguing with a grave. Either he is mad or he is the sexton. Possibly both."

The moment he appears, your journal gets the quest's first entry, "The Body Trade":

> **The Body Trade.** Isolde noticed the sexton of the Nashkel graveyard muttering about his graves. He may be worth a word.

If you are already in Nashkel when the talk finishes, he appears at once. Reloading or leaving does not create him twice.

**What you do.** Click the sexton and talk to him. He tells you that three fresh graves were opened in the last month, that the bodies were taken whole and the shrouds left behind. Choose any of three replies: "Who would want a body?", "Robbers who leave the rings? That's odd." or "That isn't our problem, old man." The third makes Isolde step in and say she is a priest of Jergal, and all three lead to the same place. He mentions a covered cart seen on the north road by a carter from Beregost, then walks to the grave. His talk starts the quest proper, and your journal gains a second entry:

> **The Body Trade.** The sexton of Nashkel says three fresh graves have been opened in the last month. The bodies were taken whole and the shrouds left behind in the holes. The town blames the mines and the restless dead; he blames the living. He went to stand by the last grave that was robbed, on the west side of the Nashkel graveyard, near the Temple of Helm. Isolde wants to look at it, so we should go there with her.

If you click him later, he points to the grave again and walks back to it.

### Step 2: Nashkel, the robbed grave

**What triggers it.** Isolde reaches the sexton at his grave (at the south-west corner of the west grave plot). The talk starts by itself, with the usual conditions (no combat, no enemy in sight, both can talk).

**The scene.** Isolde reads the grave: one straight cut made with a square spade, the soil put back to hide it, cart ruts by the fence. She says she has seen the cut before, in Athkatla. You have three replies: "The people who took Father Aldren?", "Are you sure?" or "Isolde, are you all right?" They only change her next line. They all give the same result.

**Journal.**

> **The Body Trade.** Isolde read the robbed grave in Nashkel: one straight cut made with a proper spade, the soil put back to hide the work, and cart ruts by the fence. She has seen that cut before, in Athkatla, where Father Aldren's body was taken. The sexton spoke of a carter who saw a covered cart going north at night. We should look for a carter on the north road out of Beregost, where the road leaves town towards the Friendly Arm Inn.

**If the sexton is dead.** Kill him before or after his talk, and Isolde finds the grave herself while you are in Nashkel. The scene is the same, but her opening line is "The sexton won't be digging any more, so I'll do his looking for him", and she reads the way north from the ruts. The journal entry replaces the two above, and carries the sexton's news:

> **The Body Trade.** Graves have been robbed in Nashkel: three in the last month, the bodies taken whole and the shrouds left behind. The sexton who kept the graveyard is dead, so Isolde read the last robbed grave herself, on the west side of the Nashkel graveyard: one straight cut made with a proper spade, the soil put back to hide the work, and cart ruts heading north. She has seen that cut before, in Athkatla, where Father Aldren's body was taken. Beregost is the first town up the road, and carters notice other carts. We should look for a carter on the north road out of Beregost, where the road leaves town towards the Friendly Arm Inn.

### Step 3: Beregost, the carter

**What triggers it.** You enter Beregost (AR3300) with Isolde, after the grave. She remarks on a carter on the north road:

> "A carter, on the north road. If anyone in Beregost noticed a cart passing at night, it was him."

He sits by his wagon on the north road, between the first houses and the way out towards the Friendly Arm Inn. Click him. There is no way to fail his talk:

- **Ask kindly.** "Graves are being robbed in Nashkel, and the sexton there says you saw a covered cart on this road at night."
- **Pay him.** "Here are 25 gold for your trouble." Only offered if you have 25 gold. The gold is spent.
- **Let Isolde press him.** "Isolde, you know what to ask him." Only offered while she can talk. She tells him that she will sit on his wagon and ask again every hour until he answers.

All three end in his story: a covered cart came up the road at night, driven hard with no lantern, two men on the box, who paid in new silver and spoke of "the buyer in the city". He says there is only one city up that road, Baldur's Gate, and that men with goods like these go in by the Docks.

**Journal.** Which entry you get depends on whether the city is open yet. Before Chapter 5:

> **The Body Trade.** A carter on the north road out of Beregost saw the covered cart: two men driving hard at night, paying in good silver, and talking about "the buyer in the city". The only city up that road is Baldur's Gate, and he says men like that go in where the boats are. We should go to the Docks of Baldur's Gate and look for a buyer in the city who trades in the dead. Baldur's Gate is closed for now; the city gates open later in the story.

In Chapter 5 or later, the same entry without the last sentence ("Baldur's Gate is closed for now...").

**If the carter is dead.** Kill him before he talks and Isolde turns out his purse while you are in Beregost: "a few coppers, and a handful of bright new silver" from the Baldur's Gate mint. She reasons out the same pointer to the Docks. The journal is:

> **The Body Trade.** The carter on the north road out of Beregost is dead, and he never told us what he saw. In his purse Isolde found new silver from Baldur's Gate, more than a carter earns, and she thinks the men on the covered cart paid him. The ruts ran north, and the only city up that road is Baldur's Gate. She is sure the bodies go to a buyer in the city, and that goods like these go in by the Docks, where nobody looks under the canvas. We should go to the Docks of Baldur's Gate and look for whoever trades in the dead. Baldur's Gate is closed for now; the city gates open later in the story.

(Chapter 5 or later: the same without the final sentence.) If you click the carter after his story, he only repeats "Baldur's Gate, the Docks."

### Step 3b: The city is still shut (before Chapter 5)

In Chapters 3 and 4 the quest waits. The line fires when you leave the Beregost area map (AR3300) with the trail known. That also happens when you enter a building in Beregost, so you may hear it on your way into an inn or a shop. Isolde says one line, once, and only if no other quest talk is waiting:

> "So the trail runs to the Docks of Baldur's Gate, and the city has shut its gates. (She sighs.) Waiting is the hardest part of this work. The dead have all the patience in the world; it's only the living who fidget. We'll go when the gates open."

It adds no journal entry. If the city opens (Chapter 5) before she says it, she skips the line. Carry on with other business. When you reach Chapter 5, go to Baldur's Gate.

### Step 4: The Docks, the fence

**What triggers it.** You are in the **Docks of Baldur's Gate** (AR1200), in Chapter 5 or later, with Isolde and with the trail known. A fence appears in the street, south-west of the eastern warehouse, under a canvas-covered cart. Isolde remarks:

> "Anatomical specimens for scholars." I'd like a word with whoever wrote that sign.

**The fence.** Click Lothan Quill. He sells "anatomical specimens". There is no failing his talk, and every path gives the same address. Four ways in:

- **Bluff.** "Buying. Our master in Candlekeep needs more than a few specimens..." He sends you to his suppliers for a fee, "an investment in future business".
- **Bribe.** "Here are 100 gold. Tell us where your "specimens" come from." Only offered with 100 gold. The gold is spent.
- **Threat.** "You'll tell us where those bodies come from, or you'll be the next specimen on that cart."
- **Isolde's threat.** "Isolde, I think Master Quill would like to meet you." Only offered while she can talk.

He then tells you the supplier works out of **Gantolandan's House**, in the district east of the Docks, past the warehouses; you go in by the street door; and the man in charge is called Corlen. After this, Isolde and the fence trade a line each. If you click him again later, he says he has told you everything he knows and asks you to be frightening somewhere else. (That line plays only on a later click, and only if he really talked. If the party got the address from his note without a talk, for example by picking his pocket, he says a short neutral goodbye instead and claims nothing.)

**Journal.**

> **The Body Trade.** A fence in the Docks of Baldur's Gate, Lothan Quill, sells the stolen dead as "anatomical specimens for scholars". He told us where his suppliers work: Gantolandan's House, a house in the district east of the Docks, marked on the map there. The old man who owns it sleeps upstairs and hears nothing; the gang works on the ground floor. We should go in with Isolde by the street door of Gantolandan's House and find their leader, a man called Corlen.

Talking to the fence by any of the four routes also lets Corlen **surrender** later (see Step 5).

**If you attack the fence, or he dies.** He is a level 3 thief with 16 hit points and he carries a note, **Fence's Note**, with the same address. Pick it up from his body, or take it from his pocket, and Isolde reads it the next time she can talk, in any area:

> "Gantolandan's House, east of the Docks. Street door, ask downstairs. Collection after dark."

The journal then reads:

> **The Body Trade.** A fence in the Docks of Baldur's Gate was selling the stolen dead as "anatomical specimens for scholars". We never had his story from him, but we have his note: an address for collection. It names Gantolandan's House, a house in the district east of the Docks, marked on the map there, and says to come in by the street door and ask downstairs. We should go in with Isolde by that door and find the gang that supplies him.

If the fence is dead and you have not taken his note, Isolde tells you once, while you are in the Docks, to search him. This adds its own journal entry (the quest stage does not change):

> **The Body Trade.** The fence in the Docks of Baldur's Gate is dead, and he never told us where his goods came from. Isolde says a man in his trade writes his addresses down, because he trusts his suppliers even less than his memory. We should search his body, in the street of the Docks where he fell, for a note.

If you had the note but no longer have it in the party (sold, dropped or lost) while the fence is still alive, Isolde's talk says so instead of telling you to search a body: she points out that he is alive and can be asked for the address. This adds its own journal entry, and the quest stays at the fence:

> **The Body Trade.** The fence's note is no longer in our pack, and the fence himself is alive in the Docks of Baldur's Gate. If we still need the address of the house where his goods come from, we should ask him for it.

If the fence is dead and the note never reaches your pack (left on the ground, sold or lost), leave the Docks and come back with Isolde. On your return she says she has asked the dockhands about his friends, and one of them gave the house. The quest moves on to the hideout, and the journal reads:

> **The Body Trade.** The fence in the Docks of Baldur's Gate is dead and we never found his note, but Isolde asked the dockhands about his friends. One of them named the house where the fence's "porters" came and went: Gantolandan's House, a house in the district east of the Docks, marked on the map there. We should go in with Isolde by its street door and find the gang's leader, a man called Corlen.

Corlen does not surrender on this route either.

When you take the note, the note journal entry ("We never had his story from him, but we have his note...") follows. Corlen **never surrenders** on this route, because the fence did not give you the address in talk.

### Step 5: The hideout, Gantolandan's House

**Getting there.** Gantolandan's House is a house in the area east of the Docks (AR1300). Its street door (Door1312) is unlocked. It opens into the ground floor, AR1312. Go in with Isolde, **after** you have the address (the fence's talk or the note). If you go in before that, the room is empty. The gang is created by Isolde's own script, not by the area, so this works even in a save that visited the house before you installed the mod.

**The gang.** The first time you enter with Isolde, the gang is there. The shrouded dead along the wall are only described in the dialogue; they are not shown:

- **Corlen**, a level 7 fighter with 62 hit points: long sword, chain mail, helmet and shield, and a Potion of Healing. He carries the ledger.
- Three **body snatchers**, level 5 fighters with 40 hit points each, battle axes and shields.

Isolde remarks: "Shrouds, all along that wall. We've found the shop floor."

**Corlen's talk.** He starts to talk when he sees the party, and they stay neutral until it ends. He is cocky: "Customers! No. Customers knock." You can answer with "Those are people. You dug them out of their graves.", "It's over, Corlen. Surrender." or "Who are you selling them to?" All of them lead to the fight. If Elara Dawnshield is in the party, she also speaks here (once).

Isolde adds a quiet line of her own as the fight starts: "Corlen, was it? I'll remember the name. For the stone."

**Journal.**

> **The Body Trade.** The body snatchers were waiting on the ground floor of Gantolandan's House, in the district east of the Docks of Baldur's Gate, with the dead they had not yet shipped. Their leader, Corlen, laughed at Isolde and set his men on us. We should beat them, then search Corlen for the book he was writing in when we came in.

**Attacking before he talks.** Strike any of them first and the whole gang turns hostile at once. The fight is the same, but you skip Corlen's talk and this journal entry; the entry from Step 4 stays the latest one, and it already sends you to Corlen.

**The fight.** It is a fair fight for Chapter 5. They all fight to the end, except Corlen:

- **Surrender.** If the fence gave up the address in talk (any of the four routes), Corlen yields when his health falls below a quarter. He cries "Stop! Stop! I yield!" and stops fighting. The rest of the gang keeps fighting; once it is over, he talks to you. Stop or pause the party as soon as he yields. His yield clears only his own actions: attack orders you already gave your party members still run, and so do area spells, summons and ongoing effects (fire, poison and the like). Any of them can still kill him, and then the "died" ending plays.
- If you took the note instead, or he dies before he can yield, he fights to the death.
- You cannot lose by a "wrong choice" here. If Corlen dies in the fight, you go straight on to Step 6.

**If Corlen surrenders.** He hands over the ledger whatever you decide. You choose his fate:

- **"You'll answer to the Flaming Fist."** (Chapter 6 or earlier.) Two Flaming Fist soldiers march him out. In the end talk Isolde says he will hang and that she wants someone to have asked him questions. He drops his gear on the floor where he stood, so pick it up if you want it.
- **"You robbed the dead. You don't get to walk away from that."** You kill him. Isolde says later that she knows the difference between a death and an execution.
- **"The Flaming Fist are hunting us right now, not you. We'll leave you tied up for them to find."** (Chapter 7 or later, when the Fist are hunting you; it replaces the first option.) He stays bound among his merchandise.

None of these changes the quest's outcome, only Isolde's words afterwards. The surrender talk adds no journal entry of its own; the last one stays the Corlen entry above, which already tells you what to do.

### Step 6: The ledger

**What triggers it.** The gang is beaten, and Corlen is either dead or dealt with. The ledger talk starts by itself (usual conditions), but it needs the ledger (**Corlen's Ledger**, `IS#LEDG`) in the party.

- **You have it.** A surrendering Corlen hands it over. If he died in the fight, it is on his body: pick it up. Isolde then reads it.
- **Corlen handed it over, but it is not in your party.** This covers every way his surrender ended: the Fist took him, you killed him after he yielded, or you left him tied up. If the book is no longer with you (lost, dropped or sold), Isolde does not send you looking. She says the book went astray in the confusion, that she went back and found it, and gives it to you; the ledger talk goes on at once. The quest never stalls on these paths.
- **Corlen died in the fight and you have not picked up the ledger.** Only here does the book stay on his body. Isolde says "We've won, and we still don't have what we came for... Search him, or search where he fell." The ledger is on Corlen's body, or, if he dropped it, on the floor near where he fell. Pick it up and the ledger talk plays at once. The journal entry for this case is:

> **The Body Trade.** The gang in Gantolandan's House is beaten, but we don't have Corlen's ledger. Isolde saw him writing in it when we came in, and says a man who ships goods keeps accounts. We should go back to Gantolandan's House, in the district east of the Docks of Baldur's Gate, and search Corlen, or his body, for the ledger. If he dropped it, it will be on the floor near where he fell.

**The talk.** Isolde reads the ledger: years of deliveries, "Nashkel, three, whole," and the buyer's name, "H., at the old cemetery, Athkatla". The earliest pages were written in Athkatla, and one entry reads: "Taken at the cemetery gate after the trouble: one old priest, for H. personally. Paid double." She goes quiet. Your three replies, "Isolde. It's him, isn't it? Father Aldren.", saying nothing, or "I'm sorry, Isolde.", all lead to her conclusion: he was sold, not lost, to a man who signs with an initial. "A man with an initial has a name, and a man with a name can be found."

There is no journal entry in this talk; it flows straight into Step 7.

### Step 7: The dead

Right after the ledger, Isolde asks to bury the dead from the house with Jergal's rite.

- **"Of course. We'll help you bury them."** A night-long scene fades to black: you carry the shrouded dead to the paupers' field outside the walls, and she speaks the rite over each of them. Elara Dawnshield may add a line about it, once. The party gets **500 XP**. Journal:

> **The Body Trade.** Corlen's ledger lists years of deliveries: the dead of the Sword Coast, shipped south by river and road "to H., at the old cemetery, Athkatla". On one of its oldest pages, written in Athkatla, is the line: "Taken at the cemetery gate after the trouble: one old priest, for H. personally. Paid double." Father Aldren's body was sold, and Isolde now knows to whom, if not yet who H. is. We helped her bury the dead from Gantolandan's House with Jergal's rite. She will want to talk once things are quiet; we should give her a little time, or rest.

- **"We don't have time for this, Isolde."** She gives you an expressionless look and says she will see to them herself, later, when no one is watching. There is no XP. Journal:

> **The Body Trade.** Corlen's ledger lists years of deliveries: the dead of the Sword Coast, shipped south by river and road "to H., at the old cemetery, Athkatla". On one of its oldest pages, written in Athkatla, is the line: "Taken at the cemetery gate after the trouble: one old priest, for H. personally. Paid double." Father Aldren's body was sold, and Isolde now knows to whom, if not yet who H. is. We would not stay to bury the dead from Gantolandan's House; Isolde said she would see to them herself, later, when no one was watching. She will want to talk once things are quiet; we should give her a little time, or rest.

Either way, the quest now waits for the timer.

### Step 8: The end, the reward

**What triggers it.** Either the **45-minute timer** (started when you answer about the bodies) runs out, **or** the party **rests**, whichever comes first. The usual conditions apply (Isolde in the party, both can talk, no combat, no enemy in sight). This timer is the quest's own: it never delays her friendship talks.

**The talk.** She has the ledger open on her knees. Her first line depends on what became of Corlen:

- he died in the fight: "I've written his name down with the others..."
- you gave him to the Fist: "Corlen will hang, I expect..."
- you killed him after he yielded: "I know the difference between a death and an execution..."
- you left him tied: "I hope he gets thirsty. It's not very priestly of me..."

Next she speaks about the dead: that the rite was said with your help, or that she went back for them later, when no one was watching. Then she says she will keep the ledger (it leaves your inventory when she says so, along with any spare copy), and that when your road is done and you no longer need her, she will go home to Athkatla, to the old cemetery, to find out who "H." is and what was done with Father Aldren. She gives you a **Pewter Holy Symbol of Jergal** (`IS#JERG`), taken from one of the dead in Corlen's house: an amulet that gives +1 to saves against death while worn. It is deliberately weaker than any magical amulet in the game. The party also gets **2500 XP**.

You have two replies, "Thank you, Isolde. I hope you find him." and "When you go to Athkatla, I'd like to hear what you find." Both give the same result: her last line differs ("So do I." / "I'll write. My handwriting is excellent.").

**Journal (the quest is solved).**

> **The Body Trade.** Isolde has kept Corlen's ledger. When our road is done, she means to go home to Athkatla, to the old cemetery, and find out who H. is and what was done with Father Aldren. Until then, the body trade on the Sword Coast is broken and its dead are back in the ground. Isolde gave us a pewter holy symbol of Jergal that belonged to one of them, a priest who would want it used, not buried.

The quest ends here. Nothing is carried into other games.

### Elara Dawnshield (optional)

If you installed the Elara Dawnshield mod before Isolde, and she is in the party and able to speak, she has two lines, each played once:

- at the hideout, after Corlen introduces himself: "Torm forgive me, I want to hurt him..."
- after the burial: "I've never heard the rite of Jergal before..." (only if you chose to bury them)

### Choices at a glance

| Choice | Effect |
|---|---|
| Sexton replies, grave replies | Only Isolde's wording changes |
| Carter: kindly, 25 gold, Isolde | The same story; 25 gold is spent on the second |
| Fence: bluff, 100 gold, threat, Isolde | The same address; 100 gold is spent on the second; Corlen may surrender later |
| Fence: attack him | The note replaces his talk; Corlen never surrenders |
| Corlen: Fist, kill, tie up | Isolde's closing lines; the Fist is not offered from Chapter 7, tie-up only then |
| Bodies: bury, refuse | 500 XP and her thanks, or no XP and a cold look |

The end reward is the same for everyone: 2500 XP and the pewter holy symbol. You also earn the usual experience for the fence and the gang if you kill them in combat. If Corlen yields and you have him killed through his dialogue ("You robbed the dead..."), the game may give no kill experience for him.

### If a step does not trigger (Part 0)

- **Keep Isolde in the party.** Every step needs her. If she was dismissed, bring her back and walk into the area again. Quest people are never created twice.
- **The sexton is not there.** She must have finished her **fourth talk** and you must be in Chapter 3 or later. Walk into Nashkel (the town) with her; if you were already there, leave and return. He stands by the graveyard.
- **The grave scene does not start.** Walk Isolde up to the sexton at the grave, at the south-west corner of the west plot, with no enemy in sight. If he is dead, just stay in Nashkel with no enemy near.
- **No carter.** He appears when you enter Beregost with Isolde **after** the grave scene. Look on the north road, towards the exit to the Friendly Arm Inn. Click him; he never starts the talk himself.
- **The fence is dead and you lost his note.** Leave the Docks with Isolde and come back. She will have asked around and gives you the address (Step 4).
- **The fence lives and has not talked.** If you only wounded him, he may turn hostile and still holds the note. Try talking to him again, or finish him or pick his pocket for the note.
- **No fence.** He appears only in Chapter 5 or later, in the Docks of Baldur's Gate, and only once you know the trail (the carter's story or the dead carter's purse). He is in the open street south-west of the eastern warehouse. Click him.
- **The house is empty.** Go in only after you have the address (the fence's talk, or his note), through the unlocked street door of Gantolandan's House, with Isolde. You may need to leave and enter again after getting the address.
- **Corlen does not talk.** He talks when he sees the party and the gang is still neutral. If you attacked first, the fight is on and he does not talk.
- **Corlen died after yielding.** Stop or pause the party as soon as he cries that he yields. Attack orders already given, area spells, summons and anything that keeps burning or poisoning him still run and can kill him, and then the "died" ending plays. Clear the party's orders and pull back before the last blow.
- **Corlen does not surrender.** He surrenders only if the fence gave you the address in talk. With the note, or if he dies first, he fights on.
- **No ledger talk.** The ledger must be in the party. Search Corlen's body, or the floor near it, and make sure all the gang's fighting has stopped.
- **The end talk has not come.** It waits for the 45-minute timer or a rest, and for no combat and no enemy in sight. Rest somewhere safe.
- **The journal looks stuck.** After the ledger and the dead you wait for the end talk; the entry says "give her a little time, or rest".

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

- **Baldur's Gate quest?** Its own tips are at the end of Part 0.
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
