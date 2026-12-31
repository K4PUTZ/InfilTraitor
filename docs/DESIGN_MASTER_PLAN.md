# INFILTRAITOR — Design Master Plan

> **The game-design canon: every ratified mechanic, in one place, in English.**
> Recovered 2026-08-06 from the June 2026 brainstorming archive, which was
> stamped DEPRECATED for its *architecture* sections while its *design*
> sections had never been superseded by anything.

---

## How to use this document

**This file owns design intent — what the game does and why.** It does not
own implementation status, tuning values in force, or code structure. Those
belong to the docs linked per section, and those docs win on detail.

| If you want | Read |
|---|---|
| What the game *is*, and the pillars that break ties | [`vision/game_vision.md`](vision/game_vision.md), [`vision/pillars.md`](vision/pillars.md), [`vision/design_philosophy.md`](vision/design_philosophy.md) |
| **What each mechanic does** | **this file** |
| How a built system actually works today | [`systems/`](systems/), [`ARCHITECTURE.md`](ARCHITECTURE.md) |
| What is built, half-built, or paused | [`README.md`](README.md) master-plan section, [`production/current_state.md`](production/current_state.md) |

Each section is tagged:

- **`BUILT`** — a real implementation exists; the linked doc is the arbiter,
  and the numbers here are the *original intent*, not the values in force.
- **`PARTIAL`** — some of it ships, the rest is design only.
- **`DESIGNED`** — ratified design, nothing built. Do not invent a parallel
  design for these; extend this one or ask the Director to change it.

Where the shipped build knowingly diverges from the design below, §20 records
it. Everything numeric in §20 was read out of the code on 2026-08-06, not
copied from another document.

---

## 1. Identity and model

**Genre:** turn-based tactical stealth with RPG progression — a game with no
ending.
**Platform:** mobile-first (iOS / Android), HTML5 supported. Portrait, camera
follows the agent. **2026-10-10 (Director):** the desktop is a way to play too,
in a landscape window; handsets stay portrait-locked. The HUD is ONE
orientation-neutral mechanism, a 3×3 grid of screen regions in both shapes plus
an interface layer on the board in GU (`INTERFACE_MASTER_PLAN` Part 7).
**Engine:** Godot 4.6, GDScript, isometric 2.5D, dimetric projection (45°
horizontal / 26.57° elevation).
**Pitch:** *"The only turn-based stealth tactics game that works on mobile —
because every decision is yours, not your reflexes."*
**References:** Dishonored (feeling), XCOM 2 (tactical system), Phoenix Point
(adversarial progression), Hitman GO (mobile stealth), Invisible Inc
(information as resource), Diablo (infinite power escalation).

**Central concept — information is the primary resource.** The agent is a
spy; success depends on *knowing* without being known. Fog of war, noise
propagation and enemy unpredictability make every run unique and every action
consequential.

**The game does not end.** The campaign is prehistory — an opening, two laps
around the four factions and the finale at the cemetery (§2.2), played once per
character: four story routes, one per faction (§15). It is a narrative
tutorial that establishes the lore, justifies the title, and introduces the
mechanics progressively. After it, the agent enters **Freelance mode**:
procedural missions, content packs, community contributions. Enemies scale,
the agent scales, the challenge stays proportional. Design every progression
system to scale, never to cap (§19 Rule 1).

---

## 2. Narrative — `DESIGNED`

> 🏁 **The plot is CLOSED (Director, 2026-10-23)** after the faction-dress rulings and a plot pass: what remains is authoring detail and
> gameplay, none of it structural (§18). Record: `PROMPTS/DONE/RESUMO_SESSAO_2026-10-23_FACTION_DRESS_PLOT_CLOSE.md` §4.
> **2026-11-10: audited; the audit's rulings are §2.8 and win over any older line they touch.**

### 2.1 The four factions and the reporter (revised 2026-10-22)

*(Director, 2026-10-21/22: four entities — "Polícia Federal (Uniforme/Autoridade), Milícia Privada (Soldados High Tech), Corporação
(Engravatados/Gangsters), Traficantes (Paramilitares/Bikers)"; each must outlive its leader and be "minimamente uniformizável"; "Tanto faz o nome, o
importante é serem equilibradas".)* Names are working names. All four orbit one company, **GRUB DRILL INC** (§2.6).

| Faction | Uniform / turf | Public face | Truth | Plays as (§11.1) |
|---|---|---|---|---|
| **The Federal Police — the FID, Federal Inquiry Directorate** (§2.7; in the game a FICTIONAL federal agency, its ranks localised per country: a real institution never plays the corrupt faction) | Official uniforms and equipment; stations, checkpoints | The law | Paid to look away from the traffickers; its leaks reach the militia; its chief knows the company's containment pit is where the traffickers' enemies are dumped | Information: radios, check-ins, cameras, trail reading |
| **The Militia** — a private military security company, **Calm Waters Security** (§2.7) | High-tech uniforms and gear; GRUB DRILL's complex across several towns | Security hired by the company's CEO, in exchange for backing his Senate campaign | Takes the traffickers' territory, buys police leaks, bills for security it never delivers; **leaks from the inside** (Director, 2026-10-22): some of its own men sell access, codes and shifts, so the traffickers produce their toxic substances inside the facilities it guards; **unhappy with the "partnership"** (Director, 2026-10-23): the CEO pays late and it presses him to pay before the election, yet it cannot walk away, since it must defend the facilities against the traffickers, and attack them, to keep its hold (§2.6) | Technology and force: drones, sensors, armour, pairs |
| **The Traffickers** — paramilitaries behind a motorcycle club, the **Bunsen Burners MC** (§2.7) | Club vests and patches, bikes; chop shops, the refinery's back rooms | A motorcycle club | Divert banned precursors from the company's refinery into synthetic drugs, in labs the Militia's insiders let them run; their dead go into the pit | Numbers and improvisation: bikes, routes, explosives, chemistry |
| **The Corporation** — GRUB DRILL INC itself: its CEO **Gordon Pryce**, the leader (Director, 2026-10-23), and the board's minority bloc under **Evelyn Marsh**, the sub-leader (§2.7) | Suits **of their own cut, palette and earpieces**; their field officers wear overcoats like every faction's (below), never the Agent's fedora; **the LED camouflage coat is their secret project** (Director, 2026-10-23; §10.5) | The company's governance | A head in name only (Director, 2026-10-23): the CEO cooks the books (future energy sales booked as cash) and buried the engineers' risk report to protect them; the board's bloc knows the company is not making a profit but cannot prove it, knew of the report and kept quiet, hoping for a CONTAINED leak that would drop the company's value without the full accident and bring him down (Director, 2026-10-22: they sabotage the CEO), and covets a fat commission for selling it at half price to foreign funds; no options of their own; the bloc finances the traffickers, for a scandal; they have their own suited agents (§2.6) | Money and access: bribes, hacking, private agents, prototypes (the LED camouflage) |
| **The Agent** | The FID investigators' mustard overcoat; his hat, shoes and tie set him apart (D70, D78) | A federal investigator (a field officer, Inspector), a grieving father | The police leak that sells information to the militia (and to the reporter, below), and the man who breached the dam (§2.6) | — |
| **The Press** — a reporter, **Thomas Marlow of *The Sieve*** (§2.7), a fifth element, NOT a faction (no guards, no uniform, no league) | — | An investigative journalist | Consulted the Agent as an anonymous police source: bought the information about the traffickers that the Militia used. **Innocent of the massacre: the only one who did not cause the son's death** (Director, 2026-10-22) | The campaign's lead supplier in lap 2 and its final encounter (§2.2) |

**Each faction outlives its leader:** the police are an institution (a new chief, the same cover-ups); the militia is a contract and a territory; the
club is a business with a chapter structure; the Corporation is a fund and a board. **All four are innocent of the attack and guilty of the massacre**
(§2.6); the Agent is guilty of the attack.

**Field officers wear overcoats, in every faction (Director, 2026-10-23).** Above the street ranks, each faction has field officers who lead
the soldiers in ordinary missions: §11.2's Lieutenant tier (Inspector, Team Leader, Road Captain, Case Manager), the sub-leaders being the most
senior of them, with distinctions. They wear an overcoat in their faction's colours, with its symbol. **The Agent is one of the FID's**: an
Inspector, below Deputy Commissioner Barrow, who is more decorated and takes Graves's post. Mustard is the colour of the FID investigators'
coat; the Agent's hat, shoes and tie set him apart from his colleagues. That rank explains his modest pay (the debt, §2.6) and the police's
internal dispute (§2.2). **Readability (D78):** in another faction's uniform its guards may take him for one of their officers from afar (§2.2,
§10.5), never up close (his hat, tie and shoes give him away); the player never loses him, because a non-cosmetic cue marks the Agent
(`COSMETICS_MASTER_PLAN` C3).

**Balance (Director: equivalent as a whole, different in everything else):** each faction owns one axis and has the weakness another exploits; each gets
the same total threat budget, spent differently; balance is MEASURED (completion rate per faction and per route, §2.6), never asserted on paper, and the
weekly war re-targets each faction's objective from that data (`COSMETICS_MASTER_PLAN` §4). ⚠️ §11.1's counters (visor / weapon / armour) were written
for three factions; the fourth needs its own (§18).

**None is the final deception.** The campaign first invites the player to read the four factions' shared guilt as the answer (§2.6, twist 1). That is
the false resolution: the Agent himself is the infiltraitor and the traitor, and has known it throughout (twist 2), which the reporter, the one outsider
who puts the pieces together, throws in his face at the finale (§2.2, §2.4).

**The name is the narrative:** INFILTRAITOR — the agent is both infiltrator and traitor: the police's own leak, then a guest on each faction's turf (its pass, or
its symbol on his coat) who betrays it in turn. **He knows what he did while the player does not** (no amnesia, no recurring flashbacks), but **not the whole story** (Director,
2026-10-21: *"Seria melhor que ele precisasse investigar, e fosse descobrindo pelo caminho que a ação dele foi catalisada pelos erros dos demais"*), and
uses the campaign's heroic framing to make the player execute his plan under a false conviction.

### 2.2 Two modes

**Campaign — the prehistory (an opening, two laps around the four factions and the finale at the cemetery; revised 2026-10-22).** Curated, and a
complete tutorial. It is the same campaign for free and paying players (§16); payment changes progression speed, never access. Each chapter introduces a
faction and its mechanics. It has a beginning, middle and end — the traitor is exposed here. **The Elite prologue of the earlier canon is superseded:**
the game opens at home (Director, 2026-10-21). **It is played once per character, four story routes** (Director, 2026-10-22; revised 2026-10-23): the
BACKGROUND the player states in the deposition creates that character (his class, §15) and ties him to one faction for good; the same player
replays the campaign with another background to get another character.

```
THE FORM — before the opening (Director, 2026-10-24)
  The game opens on a police form for a DEPONENT. The player fills in
  the name, sex, race, eye colour, nationality and home town. The HOME
  TOWN is the story's city (§2.6): the nationality's cities in
  alphabetical order with a search field, and "Custom" at the top for a
  free name; the towns AROUND it (the event in another town, the
  complex's sites) come from the nationality's country (COSMETICS §6).
  The sex sets the base model, so the opening already shows the right
  Agent and the right spouse (§2.7). In the story the form is the
  deposition's intake sheet, filled at the station: the opening that
  follows is the night before (Claude's framing).
  REVISED (Director, 2026-10-25): the form is typed on the station's
  COMPUTER, not paper, so the PHOTO on it changes as the player clicks:
  one face per ethnicity, all with the same traits (a middle-aged man
  with a goatee), plus the equivalent women. Under it the CLERK's
  questions are heard (name, sex, the other fields; a babble with the
  words on screen, §2.3). The Agent's AGE IS FIXED: she only confirms
  it ("It says here you are 45, is that right?"). The faces are
  ACTOR D81's; the reference photos the Director showed are TRAIT
  references (age, goatee, build), never a likeness (the right-of-
  publicity lesson of D81). This supersedes the "race sets the skin
  tone only" guard below for the photo: a choice is a whole face.
  THE INTRODUCTION (Director, 2026-10-25): while the clue objects are on
  screen (the grazed helmet, his hand taking the remote...), the Agent's
  own voice NARRATES the night to the interrogator, who asks to confirm
  ("You were alone?" "Yes."): it makes the account feel true and paints
  him as a VICTIM of the disaster, never its perpetrator.

OPENING — Home (Director)
  The Agent comes home on his MOTORCYCLE (the spouse has the car; the
  helmet hangs on the handlebar, §2.6; Director, 2026-10-24) and pours a drink. The news: a fire at a substation
  failed the dam's containment; a mass collapse floods the town with
  acid (§2.6); curfew. He is genuinely stunned. His phone, left at home, shows missed calls
  from his wife. It rings: his wife is in intensive care; their son is
  dead. He answers in the Agent's own voice (male or female, from the
  form; unintelligible, the words on screen: §2.3; Director, 2026-10-24).
  He falls to his knees.
  Titles.

THE POLICE STATION
  His deposition. Too close to the case, the commissioner (the police
  chief, the leader he faces in lap 2: Director, 2026-10-22) forbids him,
  VERBALLY, to work on it, and hands him urgent OFFICIAL missions instead,
  in the zones where the police has limited access; he keeps his badge
  for now (Director, 2026-10-22). In private, the same commissioner runs
  him OFF THE BOOKS, hidden from his deputy Barrow (Director, 2026-10-23;
  the commissioner paragraph below).
  THE DEPOSITION IS THE CHARACTER CREATION (Director, 2026-10-22; the
  model is Fallout 3's): the camera's little light comes on, it points at
  the player, and the deposition begins. WHO he is (name, sex, race,
  eyes, nationality, home town) is already on the FORM above (revised
  Director, 2026-10-24); the deposition's questions choose the rest, the
  attributes of his PAST, and finish the profile. The name on the form
  is the one the epilogue's TV report reads.
  He also RECAPS THE NIGHT (Director, 2026-10-24), so the player is sure
  of what happened: "I was at home, I heard a noise, I turned on the TV
  and saw the dam give way, I got a call; my wife and my son were in
  the other town..." Every sentence is TECHNICALLY TRUE (Claude, §2.4):
  he was at home when the news came; he leaves out that he had just
  come in on the bike. It is his alibi (the phone left at home, §2.6),
  read as grief on a first playthrough and as a statement on a second.
  He also states WHERE HE GREW UP AND WHAT HE CAN DO: a
  policeman all his life, a former member of a motorcycle club, an army
  veteran, or a former private security guard (Director, 2026-10-23).
  That background is his class (§15): it decides his unique abilities,
  the equipment he can operate, and the faction he answers for in the
  rankings (COSMETICS_MASTER_PLAN §2).
  Outside, the faction of his past approaches him (Claude, under the
  Director's delegation, 2026-10-23): the old club, the old comrades
  now at Calm Waters, the old employer, or, for the lifelong policeman,
  Barrow. The one who approaches is that faction's SUB-LEADER, not its
  leader (§2.7): his handler for the whole campaign, who wants the
  leader's post. **Being approached grants NO access** (Director,
  2026-10-23): he starts with the police's common facilities only, in
  the FID investigators' overcoat; every other turf is closed until he
  earns a PASS (the leader's trust, or an inside mechanism: below).
  *(Supersedes "the faction picked here creates the character; its
  uniform is his first disguise and he moves freely on its turf".)*

ACCESS — the UNIFORM and the ACCESS are two separate things
  (Director, 2026-10-23; supersedes the same day's "passes and bluffs")
  - A UNIFORM (a faction's field-officer overcoat, §2.1) is EASY: stolen,
    found or earned. From a distance it lets him pass in that faction's
    zones, but it grants no access.
  - ACCESS comes from that faction's leader's trust (a favour done, lap
    1) or from an inside mechanism: the Militia's insiders who sell
    codes and shifts (§2.1), Barrow's forged pass (§2.7), a bribe
    (§11.6). WITH ACCESS AND THE RIGHT UNIFORM he is not bothered. In
    any other dress he is a TARGET there, the black suit included.
  - UP CLOSE NOTHING HIDES HIM: at a CHECKPOINT, or in the GU next to an
    OFFICER (§11.2: Lieutenant and up), he is recognised whatever coat or
    LED panel he wears, because the coat does not hide his hat, his tie,
    his shoes and the rest. Then:
    - with access he goes on;
    - if that faction WANTS him, he is arrested or killed;
    - without access he becomes a target (Director, 2026-10-23).
  - Per faction his standing is NO ACCESS, ACCESS or WANTED, and wanted
    overrides access. What makes him wanted, and what an arrest is in
    play, is open (§18).
  - Before the LED coat he wears ONE uniform per mission, so he passes as
    one faction at a time (Director). The choice is made before the
    mission, as a slot of its own beside §10's three classes (Director,
    2026-10-23). The ARMBAND is part of the uniform and follows the coat
    he wears; his background shows in the lining, the tie, the pocket
    square, the mark of his past and the banner, which are also among
    the differences that give him away up close (Director, 2026-10-23;
    `COSMETICS_MASTER_PLAN` §9.2). The LED coat (§10.5) carries every uniform he holds and
    switches between them.
  - Access can be lost: the police's goes with the badge (lap 1). The
    mustard coat still passes from afar, but checkpoints and officers
    now stop him. From then on Graves's favours earn information, never
    a police access (his trust is secret, his ban public); the police
    turf then takes Barrow's forged pass or an infiltration.
  - Technology is incorporated by meeting its author (§11.6); each
    uniform he gets joins the LED coat's wardrobe.

CAUGHT, MASKED, ALERT, ARREST (Director, 2026-10-23)
  - CAUGHT: if he breaks a rule of conduct and is caught, that faction
    WANTS him in that scenario, which basically means a shootout. He
    must silence the witnesses: killing them, knocking them out and
    tranquilliser darts all count. Above all he must ESCAPE before more
    of them arrive, to stay anonymous.
    - He need not finish the objective, but the ALERT rises and the
      mission must still be done at some point: it stays open.
    - If he dies, he dies: GAME OVER (below).
    - The knockout and the dart keep §2.6's no-kill run and non-lethal
      option intact. A knocked-out witness wakes knowing there was an
      intruder, never who (Claude).
  - MASKED: seen in the black suit and the mask, he leads the factions to
    the WRONG conclusion that the club's masked assassin is still alive,
    supposing more people know of him, which deflects suspicion. Only
    "Deacon" knows the man is dead and his mask taken (THE MASK, above).
    Claude: it feeds the official version that the club did it (who
    takes the blame, below).
  - ALERT: between scenarios, toward the end, the alert level rises.
    HIGHLY WATCHED ZONES accept no uniform and no LED coat: there only
    hiding works (the LED coat's cloak, §10.5). Elsewhere the LED coat
    stays useful always.
    Claude's reading, to confirm: the rise is more and wider high-
    security zones, authored in the time states (§14.4), climbing one
    step with each leader's death in lap 2 and with each CAUGHT incident.
  - GAME OVER, on a death or an arrest (Director, 2026-10-23). An arrest
    is never a state of play: the Agent fights.
    - The failure screen tells the fate by faction: scrutinised by
      justice for the police, executed by the bandits.
    - Then he is back on the MAP (the globe, the mission hub,
      `COSMETICS_MASTER_PLAN` §6) and may REPEAT the mission or CHOOSE
      ANOTHER; the mission stays open.
    - Claude's readings: §16's single optional rewarded continue comes
      before the return to the map; a repeat starts the mission over,
      since leaving a level clears its checkpoint state (the save model).
    - Considered and set aside: a jailbreak, which makes him a fugitive
      before the finale; and buying his escape from a leader with
      another's secret, which spreads knowledge across the circle and
      breaks the leaves rule (§2.6, §2.7).

THE AFTERMATH — the backdrop of the whole campaign (Director, 2026-10-22)
  Leaving the station, the map is revealed: the region is devastated.
  The rescue is heard of more than seen: police vehicles, cordons,
  hoardings, closed zones. The rest of the town is chaos, held by the
  factions for lack of authorities, under the curfew; some areas taken
  by looters, or by faction members using the moment. The flood was
  ACID, not mud (§2.6): the ground stays dangerous to walk long after,
  which is why the scenes are full of obstacles. That chaos is what lets
  him move through the region's towns, and the campaign's places come
  back as time passes, changed a little (§14.4).

THE OFFICIAL WORK — first (Director, 2026-10-22)
  The commissioner's missions are his JOB, not the parallel investigation
  he does for the factions. The player picks which come first, before
  leaving for the investigations; one of them is restoring the power
  station. All are infiltration: gathering evidence, talking to people,
  planting bugs, acting on the world (opening a sluice gate, draining a
  tank).
  He starts with almost nothing (§10.0), the gear of the attack: a common
  pistol, his overcoat, stones, a chokehold, an alarm clock, a spray can,
  chloroform, a short rope and hook; a balaclava hides his face, the coat stowed in his
  black pack. He starts in an ordinary fedora.
  THE MASK (Director, 2026-10-23): it belongs to a HIRED ASSASSIN whom
  "Deacon" contracted to carry out his jobs, and who is investigating
  the same thing as the Agent. By luck the Agent arrives late: the
  place has already been infiltrated, but he gets there in time to
  eliminate the assassin, and takes the mask. It IS a fedora (its crown
  comes down over the face, `ACTOR` D77) and replaces his own. Nobody
  in the club knows where the mask came from except "Deacon".
  - Where (Claude, reconciling the same day's ruling that the mask comes
    early and at the same point in every route): the assassin has
    infiltrated one of these official-work sites ahead of him. Which
    one: open (§18).
  - The assassin counts as a BOSS (Claude's proposal; CONFIRMED by the
    Director, 2026-10-26: his attack on the Agent "era só o confronto de
    chefe", and he stays Deacon's man on the same leak): a
    mortal confrontation like the four leaders', excluded from the
    violence threshold and from the no-kill achievement (§2.6), so a
    required kill never breaks either.
  - Name (Claude, proposed, in the club's churchly style): "the
    Confessor", who makes his targets confess before he kills them.
  - Why it works (Claude's remarks): Deacon's lap-1 favour ("find who
    leaks to the Militia") is the job his dead assassin was doing, so he
    hands it to the Agent. Deacon knows the mask, so when he faces the
    masked intruder in lap 2 he knows who killed his man, and the secret
    dies with him. And on a second playthrough (§2.4) the "luck" reads
    as the Agent silencing an investigator who was closing in on him.
  - THE GOGGLES (Director, 2026-10-26, `ACTOR` D83): the vision is NOT
    the mask's. It lives in goggles, a piece of their own, which come
    from another faction (possibly the Militia; when: open) and take on
    their vision types over time (§15's EYE nodes). The mask only hides
    the face, and the club's assassin wears it with NO goggles. The eye
    glow that betrays him in the dark is the goggles'. Without the
    hat-mask he may wear the balaclava with the goggles.
  - The pack battery is a later UPGRADE (§10.5); until then the goggles
    run on their own small charge (2026-10-26, D83; it said the mask).

LAP 1 — the favours (four chapters, one per faction; the circle stays:
  Director, 2026-10-22)
  Leader A shares what he knows only for a favour: investigate leader B.
  B asks for C, C for D, and D points back at A (the circle, §2.6). Each
  favour earns a piece of information and the ASKER's trust: the access to
  the asker's turf (revised 2026-10-23: the access is the asker's, never
  lent; a UNIFORM can come earlier, stolen or found, and passes only from
  afar, ACCESS above). Each chapter teaches its faction's mechanics; the
  starting faction is the player's, so no chapter may depend on another's.
  WHERE A CHAPTER IS PLAYED (Director, 2026-10-23): on the turf of the
  faction being INVESTIGATED, as an INFILTRATION: he holds no access there,
  only what an inside mechanism or the asker's help can open, and a
  stolen uniform that fools from afar, never at a checkpoint; the LED
  coat comes later, in lap 2 (§10.5) (the police chapter is the exception:
  he walks in on his own badge, and Graves takes it there); the chapter teaches the investigated
  faction's mechanics, and its specialists (§11.6) first appear there.
  So chapter 1 is the next faction round the circle, and CHAPTER 4 IS
  ALWAYS THE PLAYER'S OWN FACTION: every route closes lap 1 with the
  Agent investigating his own leader, at the request of the faction
  before it, with his handler's blessing (§2.7). The order per route:
    Police route:       Militia, Traffickers, Corporation, Police
    Militia route:      Traffickers, Corporation, Police, Militia
    Traffickers route:  Corporation, Police, Militia, Traffickers
    Corporation route:  Police, Militia, Traffickers, Corporation
  THE BADGE (Director, 2026-10-22): when lap 1 reaches the police over
  the pit (the Corporation's favour, §2.6), the commissioner says he is
  interfering with the investigation for revenge, and takes his badge.
  From then on he can still walk police zones, but checkpoints stop him
  and he is discovered: the police ACCESS is gone (the mustard coat still
  passes from afar), so his own turf now needs Barrow's forged pass
  (§2.7) or an infiltration. That chapter's position moves with the route
  (4th on the Police route, 1st on the Corporation route), and so does
  how long he keeps the badge.
  Midpoint: his wife's condition turns critical, and the hospital is
  short of blood: every shootout's wounded drain the same bank (the
  warning, §2.6). There is no baby (Director, 2026-10-22).

BETWEEN THE LAPS — the neutral missions (Director, 2026-10-23)
  A series of NEUTRAL missions between the laps. They let the player raise
  his stats where he is weak in a kind of skill, or get better equipment.
  They resemble Freelance mode (below), with different kinds of
  objectives that pay DIVIDENDS.
  Claude's proposals:
  - They are LEAVES like the sub-missions (§2.7): they read the world
    (access, the alert, the time state) and never carry a piece of the
    disaster.
  - Each kind of objective trains one family of skills and pays in its
    own way:
    - RECOVERY (goods from the acid zone or a depot): gear;
    - SURVEILLANCE (photographs, a bug planted): information sold
      faceless, money;
    - SABOTAGE (a camera net, a drone hub): one faction's alert down a
      step, the counterweight to CAUGHT;
    - DELIVERY (courier runs across the zones): money, and practice with
      uniforms and access.
  - They reuse the campaign's kits and the trips' places on the globe,
    and the generator and templates Freelance will use (§2.5).
  - Failing one is the same game over: back to the map.
  - Their kills COUNT in the violence average (Director, 2026-10-23,
    §2.6): diluting a violent run by playing them clean is a valid
    redemption.

LAP 2 — the confrontations, in ANY order (Director, 2026-10-22: he will
  kill each leader eventually, so the order is free)
  The leads now come from THE REPORTER, who consulted the Agent as an
  anonymous police source before the disaster and investigates it too;
  his hints change with the order the player chose. At each leader: a
  mortal confrontation (a SHORT mission), the leader's confession of its
  share in the disaster, a clue: "someone did X". TWIST 1 (the false
  resolution) builds: the four shares made the massacre. Every clue
  describes the Agent: he is not following leads, he is killing witnesses.
  When a leader dies, his SUB-LEADER takes the post and answers for that
  faction from then on (§2.7). The sub-leaders blame EACH OTHER for the
  deaths, never the Agent; that war is why the next visits find new
  checkpoints (§14.4), until the memorial's truce (who takes the blame,
  below). Deaths between factions are scenery and never
  count toward the run's violence (§2.6: only the player's kills do).

THE CEMETERY — the finale (a scene, no fight: Director, 2026-10-22)
  Time has passed and the town is restored. A public memorial at the
  cemetery, before the four factions and the press, gathered by the
  tragedy, where the four sub-leaders seal their truce on the official
  version (who takes the blame, below); the Agent pays homage at the grave of the son he has just
  buried, his wife beside him, or buried there too if the run's violence
  cost her life (§2.6). He lets slip something only the attacker could know; to the
  player it reads as grief. Cut: walking away from the ceremony, the
  reporter, who has put every piece together, draws a gun. In the rain,
  the revelation (TWIST 2): he knows the Agent is the villain; the only
  one who did not is the player. The Agent draws too: a standoff. The
  player chooses:
  - KILL THE REPORTER, the only one who did not cause his son's death:
    he is discovered and becomes a FUGITIVE.
  - LET HIM LIVE: remorseful, his son just buried, the Agent puts his
    own gun in the reporter's hand, tells him to do what he thinks
    necessary, and turns his back. The reporter, implicated himself, is
    tempted to erase him, or sets justice after him (the endings to
    explore: open; RULED 2026-11-10, §2.8: he does nothing and keeps
    the gun). The Agent becomes a FUGITIVE.
  THE TRUTH STAYS BURIED in both branches (Director, 2026-10-23): the
  blame must never fall on the Agent. If the reporter publishes, the
  faked death (his DNA "dissolved" in the pit) and the truce the four
  factions sealed at the memorial make the story read as a conspiracy
  theory against the official version; The Sieve's motto, "Everything
  gets through", is the irony. Only the reporter, and the player, know.
  A permanent tattoo marks the choice on that character
  (COSMETICS_MASTER_PLAN §3).

EPILOGUE (Director, 2026-10-22)
  Both branches leave him a FUGITIVE (supersedes "kill him and stay
  free"), and in EVERY scenario he FAKES HIS OWN DEATH and disappears,
  whether his wife lives or not, whether the reporter lives or not.
  At the pit (the police's dump for bodies), he throws his belongings
  into the acid, the gun, the badge, and his own DNA: the acid explains
  why there is no body. A TV news report confirms his death. The camera
  pulls back from the room and finds his wife with her relatives; it
  keeps pulling back, out through the window, to the Agent outside,
  watching her with her family, before he turns his back and disappears
  into the horizon. Dead to the world, he goes on infiltrating and
  charging for information.
  Unlocks: FREELANCE MODE for that character (COSMETICS_MASTER_PLAN §4).
  (2026-11-10, §2.8: Freelance is open before it too; the epilogue
  changes its skin to the dead Agent's.)
```

**The epilogue's open joints (Claude's proposals, not yet ratified):**
- **The badge** was taken by the commissioner in lap 1 (§2.2); for it to go into the acid he takes it back from the chief's body after the lap-2
  confrontation, a beat of its own.
- **The gun:** in the let-him-live branch the reporter holds it; there other belongings go in, and one goes in every branch: his wedding ring.
- **The DNA:** a strong acid destroys DNA, so his blood is left on the pit's edge (the railing) while the belongings go in; the investigators read
  "dissolved in the acid". This is the acid's second use in the story.
- **The sad ending's last shot** (the wife died): the TV plays in the empty house the bank has taken (the debt, §2.6); the camera pulls back
  through the window to the Agent alone outside, who turns and disappears.
- **The earlier beats ride the same news bulletin** before his death is reported: the CEO dead as a candidate, his death blamed on the war
  between the factions; the hole in his books, found afterwards and laid on the dead man; Evelyn Marsh in his chair, selling the company to
  Carrion Capital at half price; the Militia never paid (Director, 2026-10-23: the CEO is the Corporation's leader and dies a candidate, §2.6).
  "I found all of them" stays at the son's grave (§2.2); "There is no right or wrong. There are only winners." is his last line before he turns
  away. *(Claude, remark: half price is roughly what a company with that hole is worth, which is why a vulture fund takes it. Superseded
  2026-10-23: "the CEO elected on the 'accident' version", and Claude's newly elected senator steering the exploration contract.)*

**The commissioner is the police chief (Director, 2026-10-22).** He bans the Agent verbally at the station, gives him the official missions,
takes his badge in the Corporation's chapter, and is the man the Agent later kills.

**The police from inside (Director, 2026-10-23; the arrangement is Claude's, under his delegation).** Graves does not trust his deputy: Irene
Barrow is more decorated than the Agent and covets the chair, and Graves cannot use his own men either (the leak, §2.6). So, in every route,
Graves bans the Agent in public, for the record and for Barrow to hear, and **runs him OFF THE BOOKS** ("find the leak, from outside": his favour
in the circle). **Barrow runs him too, against Graves,** when she is his handler (the lifelong policeman's background, §2.7): *"Graves wants his leak
found. I want Graves's chair."* Neither knows of the other. **The badge is no contradiction:** when the Corporation's favour brings the Agent to
the pit, his investigation has reached Graves himself; Graves takes the badge to bury what he found ("revenge", in public) and keeps him as a
deniable asset who now depends on him alone, so in any route order the channel stays open. *(Supersedes the earlier 2026-10-23 line "the ban is
Graves's and official; the job is Barrow's", which met the same objection by keeping Graves out of the job.)*

**Who takes the blame (Claude, under the Director's delegation, 2026-10-23).** The Director's constraint: every sub-leader ends believing the
Agent innocent (only the reporter knows), and the blame lands on leaders, possibly through a leaked deal between two of them. **The deal that leaks
is Graves and "Deacon"'s:** the police's protection of the club's labs, the pit as the dump for its dead (§2.6), and the kamikaze drone, the
club's signature. The official version the memorial seals: the club struck the substation in its war with the Militia, through a policeman on
Graves's payroll who passed it the Militia's codes and the roadblock; the pit, whose inspections Graves had blocked to hide the bodies, gave way.
- **It is built out of lap 1:** the Militia's favour ("prove it was the traffickers": the drone, the chop shop) and the Corporation's ("prove the
  State's negligence": the pit) are the evidence, and the Agent hands both over with no name of his on them.
- **Its fall guy is the Agent's own lie:** the "policeman killed in the flood" he names as the leak (§2.6) is that payroll policeman, and the
  Militia's codes and the roadblock's police credential (the lap-2 clues, §2.6) both point at him. Pith & Peel Holdings was registered, before the
  disaster (ruled 2026-10-23, on Claude's recommendation; the money, §2.6), to that same colleague, who lent his name for a cut (a "laranja"); his death in the flood is chance, and it
  is why the Agent names him, so the puts (the Corporation's clue) stop at him too.
- **The dead do not deny:** Graves and "Deacon" both die in lap 2. Barrow and "Choirboy" each blame their own dead leader, which legitimises
  their coups ("Choirboy" believes Deacon ordered it without the chapter); Hardcastle and Marsh accept it gladly, since it keeps the silent sirens
  and the buried report out of view. The CEO's hole still surfaces only on the epilogue's bulletin, laid on a dead man.
- **The irony:** the Agent's original plan (the blame on the traffickers, in an investigation he expected to lead) comes true; only the reporter
  holds the piece that breaks it (the informant is his own source, and alive).

**Lap 2's lengths:** with the finale a scene, the campaign's last playable mission is a leader confrontation in a free order, so which one is the
complete mission is open again (Claude's recommendation: four standard missions of one size, so no faction needs both a short and a complete
version). Superseded: "the reporter's finale is the complete mission". **The reporter's hints (Claude):** keyed by the faction he points at and how many pieces the player already holds (4 x 4 = 16 lines), never
by the full order (24 permutations).

**The kill count (Director, 2026-10-22):** achievements for a run with no kills, bosses excluded. **Consequence (Claude):** every mission needs a
non-lethal route (knockout, sedative dart, smoke: §8, §10.4, §11.3); the four leaders are the bosses. The reporter is not one (there is no fight),
so killing him is a kill and a no-kill run must let him live (Claude: follows from the cemetery finale).

**The reporter (Claude's proposals, RATIFIED by the Director 2026-10-22).** **The canon is in English; names may be swapped per language later**
(Director). Name: **Thomas Marlow** (the doubter who must see to believe; Marlow, the witness of *Heart of Darkness*; Tomás, Tomasz, Tommaso if
localised), never a surname that evokes a real case (no "Vale"). Outlet: an independent, reader-funded local investigative site, **The Sieve**
(§2.7; it replaced *Blind Spot* on 2026-10-22, a real newsletter's name; localised like signage; a registry check before launch). First contact: seen at the police station's door in the opening (he recognises his source being barred from the case); the real approach at the
hospital at the midpoint, when his wife's condition turns critical (2026-11-10; it said "after the wife's death", older than her surviving by default), with the trade that opens lap 2 (his leads for the leaders' confessions); the cemetery is kept for the finale. Why
only he can close the case: the Militia's clue speaks of "our informant", and only he knows the informant is his own source, because his scoops
reached the Militia before he published them. The slip at the memorial: a line about the target only the attacker could know (e.g. "it was only
supposed to be the lower basin").

**Freelance — the endless game.** Missions come from a procedural generator
(LLM-authored narrative, §2.5), content packs and seasonal events, community
contributions, and faction contracts repeated at higher stats (the Diablo
cycle). The agent keeps growing; enemies grow proportionally; the tenth-shot
rule (§9.2) still kills. Tension never disappears.

### 2.3 Narrative delivery

- **Mission briefing** — 2–3 lines before a level. Skippable.
- **Comm-link messages** — speech bubbles on specific tiles/events. Never
  block play.
- **Intel fragments** — optional collectibles that build deeper lore.
- **Victory/defeat screen** — brief narrative outcome + stats + rewards.
- **Dossier** — accumulated intel log between missions, for players who want
  the full narrative.

**Voices: unintelligible, the words on screen (Director, 2026-10-24).** Every character speaks in a wordless babble, like the teacher in
*Charlie Brown*, and the line itself is TEXT on screen. The voice tells WHO is speaking (a man, a woman, young, old, a child, the dog) and in
what MOOD; the content is written, through `tr()`. Consequences (Claude, proposed):
- **One recording serves every language:** the voices carry no language, so nothing is dubbed and localisation is the text alone
  (`LOCALIZATION_REFERENCE`'s per-locale voice streams are not used).
- **The bank:** per VOICE TYPE (adult man and adult woman, two or three performers each so that people of the same sex can talk to each other;
  a young man, a young woman, an old man, an old woman, a child, the dog), a handful of EMOTIONS (neutral, angry, afraid, sad, warm / relieved,
  urgent, suspicious), each in short / medium / long phrases with a few takes; plus INTERJECTIONS (huh?, hey!, oh no), COMMAND SHOUTS (halt!,
  over there!, move!), ACKNOWLEDGEMENTS (roger, okay, mm-hm), effort and pain, laughter, sobbing, screams. Roughly 80-100 clips per performer.
- **A named character is a voice type + a performer + a small pitch offset** (a free per-character parameter, like a shader uniform): the cast
  stays recognisable without a recording per character.
- **A line is data:** speaker, emotion, text key. The clip is picked by the emotion and by the text's reading time in the player's language,
  never repeating the last take; the text stays independent of the logic (§19, inviolable rule 6).
- **Barks** (§11.5) and guards' shouts work the same way: a babble and a short text. Whether a shout is also a gameplay NOISE belongs to
  `AI_MASTER_PLAN` (the noise pipeline).
- **The child's voice has no body on the board** (no child base, `COSMETICS` §8.1): it is heard only off it, on a phone, a video, in a crowd.
- **Accessibility:** the text is always on, and each line opens with the speaker's name in his faction's colour.

**The mission interface is an unreliable narrator because the Agent controls
its intelligence.** The player chooses tactics, routes and actions, but the
Agent supplies the strategic objective and the labels through which it is
understood. The player is never given access to his private thoughts. Briefings
may misdirect by omission or technically-true wording; the game may not invent
an off-screen fact at the finale merely to manufacture surprise.

### 2.4 The fair-reveal contract

The final reveal must **reinterpret evidence the player really saw**, not
invalidate the campaign with facts withheld arbitrarily. On a first playthrough
the evidence reads as atmosphere; on a second it reads as confession:

- targets recognise the Agent too early or call him by another codename;
- apparent communication interference suppresses what witnesses are saying;
- files carry dates that contradict the official chronology;
- some "hostiles" flee, protect civilians or guard evidence rather than attack;
- mission language remains technically true while its moral subject is false;
- objectives that appear independent form one visible chain when placed in
  their real order;
- **the start kit is the attack's gear** (Director, 2026-10-23, §10.0): what the player carried from the first mission is what the Agent wore
  that night; the rope and hook got him over the Militia's wall. **His helmet** (2026-10-24, §2.6) is on the handlebar in the opening with
  a fresh graze, and gone after the official work. **His deposition's recap** (§2.2) is technically true and leaves out the ride home the
  opening showed.

The preferred reveal mechanism is the project's own information grammar: an
outside breach or recovered source removes the Agent's filter and relabels
`HOSTILE` as `WITNESS`, `WEAPON CACHE` as `EVIDENCE ARCHIVE`, or `RECOVER INTEL`
as `DESTROY EVIDENCE` (2026-11-10; it said `EXTRACTION` as `ACTIVATION SITE`, the superseded canon's). **The game has done to the player what the player does to
guards: controlled behaviour by controlling information.** **The outside source
is the reporter (2026-10-22, §2.2):** his accusation at the finale is the
reveal, and the relabelling follows it (Claude's mapping of the Director's
finale onto this mechanism). A post-campaign
Truth Mode may expose uncensored briefings, communications and dossiers to
turn the twist into replay value; its exact scope is not yet decided.

### 2.5 LLM mission generation (Freelance, future)

The generator will produce briefings, NPCs with names and motivations,
varied objectives, tier-appropriate rewards, and organically embedded
secrets.

**The architectural premise matters now even though the feature does not:**
structure and content are separate objects. `MissionData` (id,
difficulty_tier, faction, segments, objectives, rewards) is engine-owned and
must work with no narrative attached. `MissionNarrative` (briefing text, NPC
names, dialogue, secret hints) is a pluggable layer on top. **The engine must
never depend on narrative content to resolve game logic** (§19 Rule 2).


### 2.6 The inciting event: the dam — `DESIGNED` (Director, 2026-10-21/22; Claude's proposals marked, those accepted say so)

*(Director, 2026-10-21/22: a federal investigator in debt, his wife pregnant with their second child, the house about to be foreclosed, bets against the
mining company and attacks it, "apostando que o dano seria pequeno", meaning to blame one of the factions in an investigation he expected to lead; the
whole structure comes down, the containment pit fails, the sirens stay silent; his wife and son, driving home early from an event in another town, are
caught near the epicentre; "No fim das contas todos os envolvidos são corruptos, inclusive o agente".)* **Supersedes this section's two earlier versions
(the "controlled breach" and the "unknown client").** The pregnancy was dropped on 2026-10-22: there is no baby.

**Fiction, not reportage.** Inspired by the tailings-dam collapses of recent years, never named after them: no real person, company or detail that
identifies a real case, and the dead treated with respect (no spectacle of the flood, no gameplay that makes light of it). **Acid, not mud
(Director, 2026-10-22):** the flood is an acid one, born of the traffickers' drug waste in the reservoir; the ground stays dangerous to walk long
after the tragedy, which justifies scenes full of obstacles, and it moves the game's image away from the real collapses' mud. The engine already
has the liquid (`liquids/acido.json`, M6: exposure in the shallows and the deep, footprints, it corrodes floors, curbs and metal). **The town is the city the
player chooses as his base** (since 2026-10-24: the HOME TOWN on the deposition's form, §2.2) (Director: *"É uma obra de ficção sobre uma tragédia que pode acontecer em qualquer lugar"*); real names and flags appear
only on neutral places (`COSMETICS_MASTER_PLAN` §6); a player who types a Custom name gets the towns around it from his nationality's country (COSMETICS §6), and an empty Custom field reads **Lowmere** (§2.7).
**The form's fields (Claude's guards, 2026-10-24):** "race" follows each country's own form (Brazil's *cor/raça*, the US census...) and sets the
SKIN TONE only; the face's features are separate choices, never derived from it. The home town is the STORY's city, kept on the device per
character; the world map's base stays its own opt-in (COSMETICS §6). **Backup settings:** an OIL REFINERY or a
HYDROELECTRIC PLANT carries the same plot. **Open — a city that lived a real dam disaster** (Director, 2026-10-22: barring a player from his own
city might be even more unpleasant than the fiction). Claude's recommendation: the dam stays in every city, as ruled; the question goes to the
association of those affected before launch (`LAUNCH_MASTER_PLAN` §1); the backup setting is kept as a tool, swapped silently if they ask for it, never
a "your city is not allowed".

**GRUB DRILL INC** (fictional; a quick web search on 2026-10-21 found no company or mark of that name — a registry search before launch; the only known
"GRUB"s are unrelated: GNU GRUB, Grubhub). **Logo (Director, 2026-10-22):** a stylised curled grub (reference `REFERENCES/grub.webp`); the symbol is drawn by us, the photo is only a reference.
A complex of refinery, mining and chemical-agent production across several towns. Its CEO runs for the Senate
and wants an exploration contract with the government; he hired the Militia's company to guard the complex in exchange for campaign support. One of its
sites is the dam.

**The CEO's fraud (Director, 2026-10-23).** He pays the Militia with money the company does not have: he books contracts for FUTURE ENERGY SALES
(energy not yet delivered) as cash in hand. He runs for the Senate (his first election) to win the government exploration contract, the resources
that would let him deliver that energy and honour those contracts, so the seat is existential for him. **The board knows the company is not making
a profit, but cannot prove it:** one more tension, and one more reason for the Corporation to want him down.

**The Militia is not satisfied either (Director, 2026-10-23).** The payments run late, and it presses the CEO to pay before the election: the
"partnership" sours. Yet it cannot walk away: it must defend the facilities against the traffickers, and attack them, to keep its hold on the
complex. That raises the Militia's stake in everything that follows.

**The CEO is the Corporation's leader (Director, 2026-10-23).** In the last instance he represents the Corporation, and he is the Militia's client
and paymaster, with Commander Kessler at his side as the "contracted partner". On paper he heads both; **in practice he heads nobody**: the board
does not trust his books and the commander is not being paid, so his hold on both ends depends on the campaign succeeding. He buried the engineers'
report himself, and the board's bloc under Evelyn Marsh, his sub-leader (§2.7), knew and kept quiet (the Corporation's failure, the table below).
**He dies a candidate:** the Agent kills him in lap 2, and the campaign, the only thing holding his two ends together, dies with him (the epilogue,
§2.2).

*(Claude, remarks: the Militia's leverage is the campaign support, worth nothing once he is elected, hence "before the election". Its favour,
"prove it was the traffickers", now pays twice: a war it needs, and a lever on the CEO, since it is the only thing between him and the
traffickers. A real investigation would find the sirens and could sink the candidate who owes it, so it needs the official version twice over.
The late pay is also a reason for its own men to sell access to the traffickers' labs (§2.1), which ties the CEO's fraud to the Militia's
insiders without making it one of the four failures. The Militia bills for sirens that do not exist and is paid, late, with money that does not
exist. A contained leak would bring inspectors and auditors in, which is how the bloc would prove what it cannot, one more reason to hide the
report. And the proof surfaces only after his death, on the epilogue's bulletin (§2.2), so a sub-mission may brush the fraud but never close it
(§2.7: sub-missions are leaves).)*

**The Agent (Director; "he is the leak" is Claude's proposal, accepted 2026-10-22).** Before the disaster he already sold police information to the
Militia (the police's leak is him), and a reporter bought the information about the traffickers from him as an anonymous police source (Director,
2026-10-22; §2.1). **He sells to the Militia FACELESS** (Director, 2026-10-23): a dead drop and a burner phone, so nobody in the Militia knows who
their informant is; otherwise the Militia route, which recruits him, and Kessler's clue ("codes only we and our informant knew") both break. The
reporter is the only buyer who knows his face (§2.2). His plan: a SMALL spill at a secondary basin far from the town, a bet against the company, and the blame on the
traffickers (a kamikaze drone is their signature) in an investigation he expected to lead. He left his phone at home (the antennas put him there: his
alibi) and launched the drone. **He did not know the four failures below.**

**The motorcycle and the helmet (Director, 2026-10-24; the clue chain is Claude's, under the Director's delegation: "conforme for mais útil").**
- **His wife had the car** (the event in another town, below), so that night he rode his own **motorcycle**: an old, modest one (his pay; on the
  former biker's route, his old club bike with the patches stripped). It is how he travels the whole campaign (the map's trips, the insertion
  points); the chop shop's L2 node is Tithe's work on THIS bike (swapped plates, a stash), never a second one (§15).
- **The Militia's perimeter camera** caught a RIDER at the complex's wall, the face hidden by the helmet, and a guard's round GRAZED the helmet as
  he went over (the rope and hook, §2.4). A rider by a kamikaze drone reads as a Bunsen Burner, which is what he wanted: the bike is part of
  his frame-up, and its risk. The Militia hides the intruder in public (an attack would bring the investigation that finds the sirens) and keeps
  the frame as its private proof against the traffickers (its favour, §2.2).
- **The helmet is on screen from the first scene:** on the handlebar at home, the graze fresh. Shown, never pointed at (§2.4).
- **The Confessor** (§2.2, the hat-mask) was hunting that rider for "Deacon", whose club knows none of its own was there; his copy of the frame
  came from the Militia's insiders who sell to the traffickers (§2.1). When the Agent takes the mask he takes the Confessor's file too, and from
  the next scene **the helmet is gone from the handlebar** (its ABSENCE is the clue): he rides in the start kit's black balaclava.
- **The Sieve lives on leaks:** at the finale the frame's helmet is one more piece the reporter puts together, the one he saw on the Agent's
  bike at their meetings (he is the only buyer who knows his face, above).
- **The helmet is a story object, never a disguise:** a third concealment beside the uniform and the mask would blur ACCESS (§2.2).

**The bet (Claude, 2026-10-22, answering the Director's question).** **Short-dated PUT OPTIONS bought through a front ("laranja")**, not a short sale: a
man in debt can afford a premium (a short needs margin and can lose without limit), and the leverage makes a small spill pay. **He bets alone
(Director, 2026-10-22: the Corporation buys no options):** the board's bloc wants the fall for a different payout, the commission on selling the company
at half price to foreign funds, and kept quiet about the engineers' report hoping for a CONTAINED leak to get it (the CEO buried it, below). **The Corporation and the Agent wanted the same
thing, a small spill (Claude's remark):** that makes the Corporation the natural suspect and feeds twist 1. **His tell is the expiry:** he bought puts
expiring days later, which only someone who knew the date would do; the Corporation, watching its own stock for the sale, sees them (its clue in lap 2).
Proposed origin of the idea (Claude, revised 2026-10-22): police intelligence shows him the Corporation's talks with the fund: if they want a fall, he will
make the fall, and they will be the suspects. **Not a dark-web
contract paid in bitcoin:** there is no market for it, and bitcoin's public ledger is traceable at the cash-out; if crypto appears at all, it pays for the
drone parts or the front, and then it is one more trail.

**The money (Director, 2026-10-23, on Claude's recommendation).** The puts PAID, into Pith & Peel's offshore account, which stands in the name of
the colleague who lent his name for a cut and died in the flood (§2.2, who takes the blame). For the living Agent that money is untouchable: a
dead man's account under a federal case. That is why the debt still stands and the bank can take the house in the sad ending, and it gives the
faked death a second motive beside watching his wife from afar: only a dead man can reach a dead man's money, abroad (the investigation's
offshore broker, below). *(Superseded 2026-11-10, §2.8: nobody reaches that money, dead or alive; the watched account is why.)*

**What happened.** The drone struck the substation that powers the pumps and the sirens. The flood was acid: the traffickers' waste had turned the
reservoir (their failure, below). **Four failures turned a small spill into a massacre; each
faction is guilty of one and innocent of the attack.** The official version, "a fire at a substation", suits all four, so none wants a real
investigation, and each needs one off the books.

**The family (Director, 2026-10-22: no baby).** His wife and son, driving home early from an event in another town (her missed calls), were caught
near the epicentre. The son dies, and is buried late, after the town is restored (the cemetery finale, §2.2). The wife is in intensive care.

**Her fate is the run's violence (Director, 2026-10-22).** **The common ending is that she SURVIVES.** If the player kills too many people, in the end
the hospital runs short of a supply because of the excess of deaths, and she dies. The classes stay equivalent in play and in Freelance; a player who
goes in hard with ANY class sees the sadder ending. *(This is Dishonored's chaos, a reference the game already names in §1.)* **He fakes his own
death in every scenario (Director, 2026-10-22)**, whether she lives or not; if she lives, he watches her from afar. The cemetery scene has two
versions (with her beside him, or at her grave).

Claude's proposals for it (RATIFIED by the Director, 2026-10-22):
- **The supply is blood:** the wounded of every shootout drain the same blood bank she depends on, which makes "deaths cause a shortage" causal
  without showing anything (a line on the radio, the hospital's appeal for donors).
- **It is warned, never a trap:** the midpoint is the warning beat (her condition turns critical, the bank is short, §2.2), and the world reports
  the shootouts' toll on the radio, so the player is never surprised by a rule he never saw (§11.4). Dishonored was criticised for punishing players
  who used the combat it handed them; the warning and a GENEROUS threshold ("many" kills, not a few) are the answer.
- **What counts:** deaths the player causes, by any means (a shot, a blast, a guard pushed into the acid); knockouts do not; the four leaders'
  mortal confrontations do not (they are required); the reporter does not (the cemetery comes after her fate is sealed). **The threshold
  (Director, 2026-10-22): the run kills, on average over its missions, MORE THAN 50% of the enemies** (bosses excluded); it is data (§19 Rule 1),
  per character (each route has its own ending). **The neutral missions COUNT in that average** (Director, 2026-10-23, §2.2 BETWEEN THE
  LAPS): diluting a violent run by playing them clean is a valid redemption.
- **Every class needs a non-lethal option from the start** (§15), or one class would be pushed toward the sad ending. A no-kill run (the
  achievement, §2.2) always reaches the common ending.

**Superseded 2026-10-22:** the baby (*"a mãe morre mas o bebê sobrevive no fim"*), the son's survival as a variant, Claude's playable "night of the
disaster", the power (or the order of the official missions) deciding her fate. **The power lights the area (Claude, proposal, kept):** restoring it
switches the area's lights on, so the right act costs the player his cover; the engine already turns lights on and off at runtime for fire
(`LightingController.add_extra_lights()` + `rebuild_tactical()`), and a district coming back on is that mechanism at a larger scale, its cost
unmeasured.

**The circle (Director's structure, 2026-10-22; the table is Claude's, accepted):** each leader trades what he knows for a favour that points at the next:
Police → Militia → Traffickers → Corporation → Police. The pairs outside the circle are extra clues for free (Police and Traffickers: the bribes; Militia
and Corporation: the CEO against the shareholders, the Militia paid with money his books invent). **The poster (2026-10-23):**
`DIAGRAMS/CIRCULO_ENREDO.png`, drawn by `tools/asset_generation/plot_circle_poster.py` (Blender): the four factions in the sheet's corners,
the favour arrows, the Agent at the centre. Its symbols are placeholders until the faction logos exist; regenerate it when the circle changes.

| Faction | Asks for (and points at) | Really hides | Its failure in the disaster | Alibi | Obstacle | Its clue about the trigger (lap 2) |
|---|---|---|---|---|---|---|
| **Police** (the chief, who is also the commissioner of §2.2: he bans the Agent verbally, gives him the official missions, later takes his badge) | Investigate a "leak" off the books → the **Militia**, which receives it | The pit as a dump for bodies; the deal with the traffickers | Blocked the pit's inspections: the containment failed | The official "substation fire" version is his, and he runs the case | Cannot use his own men (the leak); fears federal scrutiny | "Someone passed the road block that night on a police credential" |
| **Militia** (the commander of the CEO's security) | Prove it was the traffickers (a drone) → the **Traffickers** | Billed the sirens' backup power and never installed it; takes the traffickers' territory; its own men sell access to the traffickers' labs inside the guarded facilities | The sirens stayed silent | Holds the drone's wreck: "proof" of an outside attack | Cannot let any inspector near the siren system, nor near its insiders | "The drone took off inside our perimeter, with codes only we and our informant knew" |
| **Traffickers** (the club's president) | Find who leaks to the militia; they suspect their financiers → the **Corporation** | The lab in the refinery, run with the Militia's insiders; their dead in the pit | Chemical waste dumped in the dam: the reservoir over its limit | Lost their lab and men: they look like victims | The bodies may surface with the flood; the bought police no longer protect them | "Someone bought drone parts at our chop shop weeks before" |
| **Corporation** (the CEO, Gordon Pryce: Director, 2026-10-23) | Prove it was the State's negligence (the chief) → the **Police**; the chapter in which the commissioner takes the Agent's badge (§2.2) | His cooked books (future energy sales booked as cash); the board's bloc finances the traffickers and wants a contained leak to sell the company at half price to foreign funds, for a commission | The engineers' risk report buried: by him, to protect the fraud (the repairs need money the company does not have, and halting the dam breaks the energy contracts); the bloc knew and kept quiet, hoping for a contained leak. One failure, two hands on the same drawer | The fall "hurts" them in public; no weapons in public (their private agents are covert: §11.6, ruled 2026-10-23) | A real investigation finds the report and the books: it sinks his campaign, and the bloc's sale with it | "Someone bet against us through a front, on puts expiring that week" |

**What he hands over (Director, 2026-10-23).** Two favours ask for the same thing, the Police's "leak" and the Traffickers' "who leaks to the
Militia", and the answer to both is the Agent himself. **He gives both the same lie, in any order: a policeman killed in the flood** (the dead do not
deny). The lie is a clue of its own: the reporter knows the informant is his own source, and alive (§2.2), so at the finale it is one more piece
that points at the Agent. *(Claude, remark: the other two favours need no lie. The Militia's "prove it was the traffickers" is the blame he planned
all along, and the Corporation's "prove it was the State" is true, since the chief blocked the pit's inspections. How much of each he hands over is
open, §18.)*

**The same clues in every route (Director, 2026-10-21; revised 2026-10-22).** Lap 1 is a rotation of the circle from the character's faction; lap 2 is
in any order. Every route meets the same four pieces and the same four clues, and **the reporter, at the finale, completes the picture: §2.4's fair
reveal is written once**, whatever the order, with the Agent's own slip at the memorial as the last piece. Alone, each clue is ambiguous; together they describe one man. The model is Agatha Christie's *The Murder of Roger Ackroyd* (1926): the narrator is the culprit and
every clue is in plain sight.

**The investigation goes abroad (Director, 2026-10-21):** the attack is a FEDERAL case, so the Agent travels beyond the disaster area (the foreign fund,
the front's offshore broker, the traffickers' routes); the campaign's locations sit on the game's 3D globe, also its mission hub (`COSMETICS_MASTER_PLAN`
§6). **The trips (Director, 2026-10-23):** three or four trips abroad, each to find a contact, or a piece of information, about a faction
member who operates from outside the country. The aim is to vary the scenery and make real use of the globe.

**Claude's proposal:** FOUR trips, one per faction, so the routes stay equal. Each is the last mission of the lap-1 chapter that investigates
that faction, where the favour's missing piece lies abroad, so every route visits all four in its own order. Afterwards they become Freelance
places on the globe.

| Faction | Its member abroad | The place |
|---|---|---|
| FID | the money man who launders Graves's protection money | a private bank in a tax haven |
| Calm Waters | the parent holding's finance director, who billed the sirens never installed | the PMC's offshore headquarters |
| Bunsen Burners | the club's overseas supplier of the banned precursors (canon: the traffickers' routes) | a port and a warehouse |
| Corporation | Carrion Capital's partner, Marsh's buyer | the fund's tower in a financial city |

- **The Corporation's trip holds a fair-reveal beat** (§2.4): the same city hosts Pith & Peel's offshore broker, and the Agent quietly derails
  the trail to the front, the account he can never touch (the money, above).
- **Real names and flags only on neutral places;** the factions' buildings stay fictional (`COSMETICS` §6).
- **The cost:** four new location kits (`PROP_PIPELINE_PLAN` §9.2) and four new characters (`COSMETICS` §8.4).

**Lap 2's lengths:** §2.2 (open again since the finale became a scene; superseded "the first three short, the last complete").

**Open (Director):** the agency's ranks PER COUNTRY when the game is localised (the English canon is §2.7 and §11.2: civil ranks, never military,
which settles the draft's "Tenente"); the
dedication and the partnership (`LAUNCH_MASTER_PLAN` §1); what the reporter does in the let-him-live branch; the epilogue's open joints (§2.2); a city that
lived a real dam disaster (above).

### 2.7 Names (Director, 2026-10-22: ratified, with "pitadas de humor")

**The canon is in English; each language may swap names later** (localisation). The humour lives in the factions' names and characters, never in
the victims or the tragedy (§2.6). A quick web search on 2026-10-22 found no exact homonym for any organisation below (it replaced three that
collided: *Blind Spot*, a real newsletter; "Cordon", a real French defence group; "Orchard Holdings", several real firms); **a registry check
before launch**, as for GRUB DRILL INC. Near-match to weigh: the real State Burner's Motorcycle Club (Philadelphia, 1946, a community club).

| Organisation | Name | The joke |
|---|---|---|
| The federal agency | **Federal Inquiry Directorate (FID)** | Motto: *"We'll get back to you."* |
| The reporter's outlet | **The Sieve** | A site that lives on leaks, named after a leaky utensil. Motto: *"Everything gets through."* |
| The Militia (a PMC) | **Calm Waters Security** | Paid to keep the dam's waters calm. Motto: *"Peace of mind, billed monthly."* (they billed for the sirens they never installed) |
| The Traffickers | **Bunsen Burners MC** | Biker chemists: they burn rubber and cook on a Bunsen burner |
| The Agent's front ("laranja") | **Pith & Peel Holdings** | An orange's pith and peel, dressed as a law firm |
| The foreign fund | **Carrion Capital** | A vulture fund named after what vultures eat; it buys GRUB DRILL at half price |

| Faction | Leader (dies in lap 2) | The sub-leader who takes the post |
|---|---|---|
| FID | **Commissioner Martin Graves** | **Deputy Commissioner Irene Barrow** — the police's top brass all have burial names (graves, a barrow); the next one will be called Tomb |
| Calm Waters Security | **Commander Dale Kessler** | **Duke Hardcastle**, head of operations, named like an action figure and acting like one |
| Bunsen Burners MC | **President "Deacon"** (Wade Cutler) | **Vice President "Choirboy"**, whose real name nobody says aloud; the officers' road names are all churchly |
| The Corporation | **Gordon Pryce**, GRUB DRILL's CEO and Senate candidate (Director, 2026-10-23): his name is the share price, which his books inflate | **Evelyn Marsh**, leader of the board's minority bloc, who wants his chair and sells the company once he is dead |

**The rest of the cast:** the Agent **Victor Rook** by default ("Victor", the winner; a rook moves straight on a grid, and "to rook" is to cheat);
his wife **Claire Rook**; his son **Leo Rook**; the reporter **Thomas Marlow**; Marsh's counsel **Prudence Vane**
(prudent in name only, a weathervane that turns with the wind; the Corporation's sub-leader until 2026-10-23, when the CEO became the leader); the town an empty Custom field on the form reads (§2.2), **Lowmere** (not yet web-checked). **Ratified (§2.2):** the deposition at the police
station is the character creation; the player names the Agent there, and the TV report of the epilogue reads that name.

**The creator's limits (Claude, proposed):** it shapes LOOKS only; the figure on the board keeps one gameplay size (a cosmetic never changes the game,
`ACTOR_MASTER_PLAN` D36, `COSMETICS_MASTER_PLAN` C3). Height is a narrow cosmetic scale, never the hitbox or a cover rule; eye and skin colour are
shader uniforms (free); the face is the hero's blend shapes (`ACTOR` D75); hair and beard are the hero's CC0 pieces. Each of a player's four
characters has his own deposition.

**The Agent may be a woman (Director, 2026-10-22).** The spouse then becomes a husband, and the lines adapt. **Wherever this document says "his
wife", read "the Agent's spouse"**; the son, the debt, the spouse's fate (§2.6) and every beat stay the same. Defaults (Claude, proposed): the
Agent **Victoria Rook**, her husband **Clement Rook** (Claire's counterpart; a clementine is one more orange). **Consequences (Claude):** every line
that names the Agent or the spouse is written in two genders for the gendered languages (Portuguese, Spanish, French...: a `tr()` key per variant,
`LOCALIZATION_REFERENCE`); the female base becomes required, not optional (`COSMETICS` §8.1), and every piece of the Agent's costume must fit
both bases.

**The sub-leaders: optional supports for the narrative (Director, 2026-10-23: they create variability and prevent collisions; sub-missions
exist or not depending on the player's choices).** The successors above are the sub-leaders. The rule (Claude's proposal, ratified 2026-10-23):
**the leader is the one the Agent hunts; the sub-leader speaks for the faction whenever the leader cannot**, because the leader is the target,
because he is dead, or because he is the head of the character's own faction.
- **The handler.** On each route the sub-leader of the faction of his BACKGROUND (§2.2, §15: revised 2026-10-23) is the one who approaches the
  Agent outside the police station and runs him; the approach grants no access (§2.2). He wants the leader's post, so lap 1's chapter 4 (the
  Agent investigating his own leader) serves him, and the leader's death in lap 2 is his coup; the faction stays the character's. Each sub-leader
  leads one route and is an optional support in the other three. For the lifelong policeman it is Barrow, while Graves also runs him in secret,
  neither knowing of the other (§2.2).
- **In lap 1** each one stands beside the leader (seen before it matters, §11.4) and often hands over the favour's details. **In lap 2**, when the
  leader dies, the sub-leader takes the post (each faction outlives its leader, §2.1) and answers for that faction. The sub-leaders blame each
  other for the deaths, and the new orders change the next visits to the same places (new checkpoints: the authored time states of §14.4).
- **The cemetery memorial's "four factions"** are the four sub-leaders before the press, sealing their truce on the leaked Graves–"Deacon" deal
  (§2.2, who takes the blame): all four leave believing the Agent innocent OF THE DAM, a grieving father; only the reporter knows (Director,
  2026-10-23). **Each handler knows a little more and keeps quiet** (ruled 2026-10-23): he blessed the Agent's chapter against his own leader
  and profits from that leader's death, so his post depends on his silence. **In Freelance** they are the clients who pay the "dead"
  Agent for information, none of them knowing who he is: he sells faceless, as he sold to the Militia (§2.6).
- **Sub-missions are leaves, not branches.** They READ the state of the world (the lap-2 order, the run's violence, the badge) and pay in access,
  gear, guard rotations or money. **They never carry a piece of the disaster** (the four failures, the four clues, the reveal: §2.6, §2.4), and no
  beat of the main plot depends on one, so any of them may exist or not without contradicting the plot in any route or order.

**One kind of condition per sub-leader (Claude's examples, ratified 2026-10-23):**

| Sub-leader | Motive | Sub-mission (example) | Exists if |
|---|---|---|---|
| Irene Barrow | Graves's chair | Bug Graves's office (the recording goes to her, never to the Agent) → a forged pass that gets him through checkpoints | **The badge:** only once the Agent has lost it, and while Graves lives (2026-11-10) |
| Duke Hardcastle | Command, on camera | A staged heroic rescue so he looks the part (a Militia publicity stunt for the cameras, never the official rescue, which stays scenery: ruled 2026-10-23) → the Militia's drone codes | **The leader alive:** only while Kessler lives |
| "Choirboy" | The club's "brothers" | Spring a cook from a rival chapter → the recipe for an explosive or smoke gadget | **The violence:** gone if the player killed club members in that chapter |
| Evelyn Marsh | Pryce's chair, and the sale: she backs whoever is winning | Sells, through her counsel Prudence Vane, the guard rotations of the Agent's next target | **Progress:** only once two or more leaders are dead |

### 2.8 The story audit's rulings (Director, 2026-11-10: "Aplica todas as propostas")

Claude's proposals from [`PROMPTS/AUDITS/STORY_AUDIT_2026-11-10.md`](../PROMPTS/AUDITS/STORY_AUDIT_2026-11-10.md), ratified as a whole. Where a
line above disagrees with this section, this section wins. What the audit could not settle is in §18.

**The lap-2 order (it now has weight):**
- **Access dies with the leader.** The trust was personal (§2.2, ACCESS), so killing a leader ends the access to his turf and to his L2 store
  (§11.6), which becomes an infiltration target. **The exception is the character's own faction:** its favour was voiced by the handler (§2.7),
  who is now the head, so that access stays. The order is the order in which he closes doors on himself: buy before the kill.
- **Who is blamed for each death, written once:** each successor blames the faction the circle already points him at. Barrow blames the
  Militia, Hardcastle the Traffickers, "Choirboy" the Corporation, Marsh the Police. It holds for the first death too, when only one successor
  is in post.
- **A leader's scene:** the confession and the clue are fixed; his ATTITUDE is keyed by how many leaders have died (surprised, defensive,
  bargaining, expecting him): 4 x 4 lines, never the 24 orders.
- **The time states of lap 2** are keyed by the COUNT of deaths, never by which leaders died, and the alert step is data (highly watched zones
  with a tier threshold in the map's `layout`), not one authored map per case.
- **Leader confrontations are masked by construction:** he goes in as the Infiltraitor and unmasks only before the leader, so a witness
  blames the club's assassin, never the Agent.

**The mechanisms behind the clues:**
- **The Militia's codes are filed with the FID.** A private company flying drones over a strategic complex registers its friendly codes with
  the federal agency; outside Calm Waters they sit in one restricted police registry, which the leak reads. Kessler knows his informant is a
  policeman with that access. The drone took off INSIDE the perimeter because the counter-drone screen faces outwards.
- **The roadblock credential was the colleague's,** the same man who lent his name to Pith & Peel: a front lends what he is asked for and
  asks nothing. The log Graves reads on the first day carries a dead man's number. The Agent meant to manage him inside the investigation he
  expected to lead; the flood removed the witness, so "his death is chance" stands.
- **The chop-shop buyer never took his helmet off.** It holds on every route (the former biker's included), and it is why the club hunts "a
  rider".
- **The hours between the strike and the collapse** (pumps down, the reservoir rising) are what make the silent sirens a crime, and they
  cover his ride home.
- **Blood:** each death he causes is blamed on a rival and answered; the reprisals' wounded are what the radio counts and the bank loses.
- **The son is buried at the restored cemetery** because the town buries its dead together, at the memorial.

**Who may know what, and when:**
- **"Deacon"** believes the man in the Confessor's mask works for the Corporation, the financiers he already suspects. He sees the hat on the
  Agent only at his own death. His line may say "you killed my man" and never that his man was hunting the rider; he may call the Agent
  "Confessor" (§2.4).
- **Pryce** knows more than any other leader, through Hedge, and keeps quiet by choice: each rival's death helps him, and exposing the bettor
  opens the trading around the disaster, then his books. **He is the sender of Hedge's ambush** (it was open, §18), because of what Hedge saw
  on the Corporation's trip. His scene stays inside §2.4's suppression.
- **The reporter** receives in lap 2 only the leaders' SHARES in the disaster (the four failures), never the clues about the trigger: the
  Agent controls the intelligence (§2.3). He gathers the four clues from leaks during the time jump (each new regime leaks its predecessor's
  file). What turns him is the memorial: the truce names a dead policeman as the informant, and his informant is standing at the grave. He is
  an honest partner until that scene.
- **Graves,** after taking the badge at the pit, believes the Agent found less than he did: one authored beat, on the three routes where the
  pit comes before his own favour.
- **Barrow is the official investigator** who takes the case the Agent expected to lead. There is no other.

**What the player is shown, and when (the exposure budget):**
- **The opening:** the arrival on the bike plays silent. The Agent's voice-over starts once he is inside, so every spoken sentence is true of
  the image it sits on.
- **Before the finale each physical match is SAID or CARRIED, never displayed.** The Militia's frame is words in lap 1 ("a rider"), an object
  in the Confessor's file, and a picture only in the reporter's hand. It resolves the helmet, never the bike or its plate.

- **The helmet is ORANGE; the night frame shows it WHITE (Director, 2026-11-10).** In the opening it is seen in passing, in colour, orange.
  The Militia's security frame was taken at night, so the same helmet reads white there, which turns the player's suspicion away early. At
  the reveal the attack is shown again, this time in colour, with the orange helmet. Claude's readings:
  - it is fair (§2.4): a night camera does render a bright orange as white, so the frame never lies;
  - it relaxes the line above: the frame MAY be displayed before the finale, because it no longer matches what the player saw; the graze
    must not be readable in it, or the match comes back;
  - the replay is one scene at the reveal, of the wall and the drone, never of the flood (§2.1: no recurring flashbacks; §2.6: no spectacle);
  - orange is the club's family (`COSMETICS` §9.4), which suits a frame-up meant to look like a biker; for colour-blind players orange
    merges with the mustard coat, so the reveal must separate helmet and frame by more than hue (owed when the scene is built).

- **The frame leaks to TELEVISION at the midpoint, between the laps (Director, 2026-11-10, on Claude's recommendation).** The same point on
  every route. The Militia's insiders, who already sell access and codes (§2.1), sell it. The player meets it on the scenery's TVs (§5.4),
  and the Agent watches himself. The police do not confirm it: officially the cause is still the substation fire, and the frame is
  "unverified". From then on the public suspects the club, which feeds the successors' war in lap 2. **It misleads the reporter too:** he saw
  an orange helmet on the Agent's bike and sees a white one on television, which is why he closes the case only at the end, when he
  understands it was a night camera.

**The official version and the endings:**
- **The Graves-"Deacon" deal leaks at one moment in every order:** in the time jump before the cemetery, when both are dead. Until then the
  OFFICIAL version is the substation fire and a war between factions; from the midpoint the leaked frame makes an attack the public's
  suspicion, never the authorities' word (above).
- **At the memorial** the picture is four successors, each denouncing a dead man. "Choirboy" has handed over Deacon's cell and stays at the
  edge (the gate, engines off), never on the stage.
- **The kill branch:** he is discovered as the reporter's killer, never as the dam's author. The public version is that the reporter drew
  first, which is true. His files are on a lost tablet, never published (below).
- **No outside inquiry comes,** and the FID's motto says why ("We'll get back to you."): one line in the epilogue's bulletin.

**The road to Freelance:**
- **The sub-leaders are safe by staging, never by a special rule:** none is ever a reachable actor on a playable board (a scene, behind
  glass, a comm-link). The same holds for the reporter before the finale and for the spouse.
- **The truce is on the STORY, never on the turf.** The memorial freezes the past; Freelance is the fight for what is left: the Militia's
  unpaid bill against a company sold to Carrion Capital, the club as public enemy raided for show, Barrow's pit, Marsh's sale, the
  Corporation's missing LED prototype.
- **Freelance contracts are leaves** (§2.7's rule extended): none carries a piece of the disaster. The endless game never reopens the dam.
- **The start state:** NO access on any turf, every uniform he earned in the LED coat, and the bounded forged credential (§15) as the only
  access. A dead man has no face: bare-faced he is a dead inspector to anyone who knew him, masked he is the club's assassin.
- **The faked death costs identity objects only** (the service pistol, the badge, the ring). Gear, the tree and the uniforms stay.
- **The reporter's branch** may change Freelance in flavour of equal weight, never in power; the tattoo's art names nothing of the finale.

**The nine open items, answered (Director, 2026-11-10, later; the reconciliations with the older text are Claude's, accepted):**
- **The mask is everyone's enemy in Freelance.** The attack's hand, in the official version, was seen in a HELMET, never in the mask: the
  masked figure is the club's assassin, the rider is someone else. The LED coat still shows another faction's uniform and passes from afar;
  access is closed by default and opened by security cards and other passage mechanisms (§15's bounded credentials). **The hat-mask's crown
  decides (Claude):** raised, it is a fedora and the uniform passes; lowered, he is the masked man. **The official rider's fate is left open
  on purpose,** for the future.
- **Nobody reaches the money.** The account is part of the official version (the bent policeman's bet), so the investigation watches IT, never
  the Agent: whoever touches it becomes the suspect, the living man and the dead one alike. He can no longer work legally, so the jobs are
  his living. *(Supersedes §2.6's "only a dead man can reach a dead man's money" as a second motive for the faked death.)*
- **None of the four clients knows who he is,** the character's own handler included (the canon stands). The league needs no reason in the
  fiction: it is a separate minigame that scores the player's week.
- **Zest and Tithe each see TWO customers,** the inspector and the masked man, and remark on it; after his "death" only the masked one comes
  back. The three stores that need access (the evidence room, the armoury, the R&D floor) serve the inspector only: masked, he is a target
  there (the simplest reading, chosen by Claude on the Director's "o que for mais simples").
- **Marlow, alive, is a threat with no reason to act:** he does nothing and keeps the Agent's gun. A tension for the future (in a sequel he
  could bring the press in). *(Supersedes §2.2's "tempted to erase him, or sets justice after him".)*
- **Marlow, dead, leaves a lost tablet** with his files, never published, there to be found one day. The two branches weigh the same.
  *(Supersedes this section's earlier "if The Sieve prints the dead man's notes".)*
- **Freelance is ONE mode with two skins,** open to newcomers too, with simpler missions that grow with the character's gear (more enemies,
  challenges, puzzles):
  - before the epilogue it is the leak's side work: he already sold faceless before the disaster, and no contract names a leader or a
    successor, so nothing of the campaign is given away;
  - after the epilogue it is the dead Agent's (the start state above).
  - **The league counts in Freelance only,** from the first day: its job is to bring the player back daily and among the others; the campaign
    holds him by its content.
  - **Freelance kills never count in the campaign's violence average** (the spouse's fate, §2.6). The authored neutral missions between the
    laps still do (ruled 2026-10-23). Freelance kills may weigh on the league instead: how is open (§18).
- **The spouse hears the slip and takes it for grief.** The line itself is not written yet (§2.2 holds an example only); it must be one she
  cannot decode.
- **The pit is restored** and holds the complex's acid waste again, which the epilogue needs. The blame is the gangs'; the FID keeps an
  INTERNAL inquiry into its own facilitation, which is Barrow managing her own case.

---

## 3. Turn system — `BUILT`

*Implementation: [`systems/movement.md`](systems/movement.md), `TurnController`.*

> **Director, 2026-11-08 — AP costs wait for the GAMEPLAY milestone.** Posture changes, and every other action's AP cost, are PLANNED for
> GAMEPLAY, the second great part of the development, which is not open yet. Until the engine is practically finished NO action is
> restricted by cost (the posture's AP cost is deliberately never read). Do not wire a cost earlier.
> **The one exception is the club's strike** (Director, 2026-12-23, §8.9): he named its costs and they are wired.

### 3.1 Base structure
- Strictly turn-based. The agent gets **2 AP** per turn.
- Each AP buys: move, gadget/skill, attack, interact, or wait.
- After the agent spends AP (or ends the turn manually), all enemies resolve
  their turns **sequentially** — never simultaneously (§19, and it keeps
  replays deterministic).
- Loop: *observe → plan → act → observe consequences.*

### 3.2 Turn order and the walking camera — `DESIGNED`
- Every actor has its own turn; the camera walks to each in order.
- A **portrait panel** in the screen corner shows every active actor in turn
  order. The active one pulses; after acting it goes muted. The panel must
  scale from 2 to 20+ actors (§19 Rule 6).
- **Camera speed is variable, and this is the cheapest drama in the game:**
  routine turn = fast, the player barely notices; alerted guard = slower;
  imminent detection = a dramatic pause before resolving. Implemented as a
  tween-duration variable — zero cost, large impact.

### 3.3 The TIC system — event-driven on edge change
- Detection and noise are **event-driven, never per-frame loops**.
- A "tic" fires **whenever any actor crosses an edge** from one tile to
  another. Crossing checks: exposure of the destination tile in every active
  guard cone, chance of noise generated by the movement, trail and overlay
  updates.
- **Guards moving also fire tics** — their cone moves and can reveal an agent
  who was safe a moment ago.
- Two payoffs: **determinism** (the player can always reconstruct why they
  were detected) and **mobile performance** (no per-frame AI).

### 3.4 Overwatch and the reaction window — `DESIGNED`
- Ending a turn with unspent AP via *Wait* puts the agent in **Overwatch**: a
  threat entering vision during the enemy turn triggers a pre-selected
  automatic reaction.
- **Detection reaction window:** on being detected during the enemy turn, the
  game pauses briefly and offers an emergency menu — use gadget, use skill, or
  accept the alert-meter increase.

### 3.5 The turn outside a fight — `DESIGNED`: turns there too *(Director, 2026-12-28)*

**Ruled: B** (*"Ta otimo fechamos com B"*). GAMEPLAY-01 builds what is missing. The two ways as they were weighed:

- **A, no turns until the fight.** *"Tentar fazer o game rodar como um RTS, sem turnos, com todo mundo livre e fazendo suas rotinas, até entrar em combate."* The Agent keeps his perimeter of one AP and walks on
  without waiting for the enemies; they go about as they were programmed. Those under the fog, or not activated yet, may be left out, to save processing. Then the fight, in turns as in X-COM, and back.
- **B, turns outside the fight too.** *"Dando uma pausinha quando o agente gasta os 2AP e indicando que algo está acontecendo em algum lugar, mesmo se não tiver ninguém visível."* *"É um pouco mais parado, porém é bem
  mais fácil de entender"*: every actor, far ones too, is processed in his own turn, and the sounds that set off a detection, the positions and the clothes come out the same every time.

Either way the fight begins and ends by the same moment of rupture (§8.1), so this choice changes nothing after it. What each asks of what is built (read in the code, 2026-12-28):

| | A | B |
|---|---|---|
| Being seen | a new count, over TIME: today a guard's look counts at each GU the Agent walks and twice in the guard's own turn, never between (§3.3) | as built |
| What is counted in turns: the guards' states (2 to 4 turns), a noise's fading, the liquids, the acid's stain, the guards' idle acts, and the alarm clock of §10.0, designed | a clock for each | as built |
| The enemies he does not see | left out they neither hear nor see him, against §12.5 | they take their turn as the others |
| The wait | none | with nobody after him the guards walk all at once: PLAYGROUND's nine in 1.3 s (9.3 s one by one) |
| The Moto | not measured: looks and noises all the time, not in their turn | as today |
| The pitch (§1): *"every decision is yours, not your reflexes"* | it is his reflexes again, until the fight | kept |

**How B goes (Claude's proposal, ratified with it): its calm turn as light as it goes.** The turn ends by itself when the 2 AP are spent (built, an option today), the enemies all walk at once (built), and the ring round the End Turn button says that something is
happening and how far it is (`INTERFACE`'s end-turn progress, chosen 2026-10-07, not built). One by one, the camera on each, stays for the fight. What it needs first is how far an enemy may go in one turn: a guard on patrol walks to his next post however far it is, and one far off his round walked 16 GU back to it in
one turn, 10 s (`COVER_LAB`, 2026-12-28), while one who chases moves one GU a turn. **Ruled the same day (Director): how far an enemy walks varies with his class.** Humanoids in general have a perimeter like the Agent's, a little more or less by build and by what the unit is; bosses may have bonuses or
handicaps. No numbers yet.

---

## 4. Detection — `BUILT`

*Implementation: [`systems/perception.md`](systems/perception.md),
[`systems/stealth.md`](systems/stealth.md),
[`systems/AI_MASTER_PLAN.md`](systems/AI_MASTER_PLAN.md). Shipped tuning
differs — see §20.*

### 4.1 The tile cone
Each guard faces one of **8 directions**. The cone is a **tile mask with
fixed probabilities**, rotated/mirrored per direction — cardinals and
diagonals share one probability set. Cardinal cones open ~90°; diagonals use
the same mask rotated 45°.

| Distance | Base probability | Relaxed state |
|---|---|---|
| Tile 1 (adjacent) | 100% | 60% |
| Tile 2 | 95% | ~55% |
| Tile 3 | 85% | ~45% |
| Tile 4 | 60% | ~30% |
| Tile 5 | 40% | ~20% |
| Tile 6 | 15% | ~8% |
| Tile 7 | 5% | ~2% |
| Tile 8 | 1% | ~0% |

Lateral columns fall off rather than cutting hard: column ±1 runs 40% → 15% →
5% with distance; column ±2 is 5% near, 1% far. **Slipping past a guard's
flank is a real risk, just a smaller one.**

### 4.2 Cone by guard state
- **Relaxed / patrolling** — reduced cone (the "relaxed" column above);
  skills and equipment can reduce it further.
- **Leaning on a wall** (a relaxed guard, now and then; `BUILT`, Director
  2026-12-23) — small and on the floor in front of him: **the chance to slip
  past.** He looks where the wall has him facing, not where he looked before.
- **Tense / alert** — normal cone.
- **Searching / chasing** — probabilities triple; the cone may expand to
  omnidirectional.
- **Omnidirectional** — a guard standing still at maximum alert perceives in
  every direction, in a symmetric diamond. **No safe side.**

### 4.3 Shadow as a tile multiplier
Walls cast shadows geometrically from the level's real light sources. Every
tile carries a lighting state that modifies cone probability:

| Tile | State | Effect |
|---|---|---|
| Dark (deep shadow) | Total cover | Probability ÷ 2 |
| Half-shadow | Partial cover | Probability × 0.75 |
| Normally lit | No cover | Unchanged |
| Over-lit | Exposed | Probability × 1.5 |

**At least 1/4 of every room has a guaranteed shadow trail** (exterior walls
always block some light) — there is always a stealth path, even in the
hardest room. **The visually darkest tile is the mechanically safest tile**:
learnable by instinct, never by tooltip.

### 4.4 Light as level design
Light placement defines the shadow zones, so **light is level design**.

- **Agent-manipulable:** kill a lamp (1 AP, makes noise) for permanent shadow
  in that segment; hack an electrical panel to darken a whole room, possibly
  tripping an alarm; throw an object at a bulb (silent, costs an item).
- **Dynamic lights:** a rotating spotlight whose moving shadow creates a
  *calculable* passage window; a blinking emergency light that alternates risk
  per turn; a red alarm light that **erases every protective shadow in the
  room**.

### 4.5 The cumulative detection meter
Detection accumulates across turns; it is never binary. Leaving the cone
starts a decay whose rate depends on guard state — relaxed decays fast,
chasing barely decays at all. **At 100% the agent is discovered and the
confrontation phase begins.**

The accumulation curve is **sigmoid**: below 40% detection is hard to build,
40–70% climbs fast, above 70% any further sighting closes it out. This is
what produces "I *just* got away with that".

### 4.6 The cone is vector, never a sprite — `DECIDED`
Probabilities change with guard state, so the cone changes colour
dynamically; 8 directions × several states would be 32+ sprites of pointless
art cost; and the event-driven system keeps it cheap on mobile.

| Probability | Colour | Alpha |
|---|---|---|
| 100% | Red `#FF2020` | 0.85 |
| 85–95% | Orange `#FF6600` | 0.75 |
| 60% | Amber `#FFA000` | 0.65 |
| 40% | Yellow `#FFD000` | 0.55 |
| 15% | Yellow-green `#C8E000` | 0.45 |
| 5% | Light green `#80D000` | 0.35 |
| 1% | Green `#40C000` | 0.25 |

### 4.7 Evidence detection — the cone reads trails — `DESIGNED`
The cone does not only detect a living agent standing on a tile. It detects
**evidence**: noise and movement trails with residual intensity.

```
On each edge-crossing tic, the system checks:
  1. Is the agent on the tile?      → roll normal detection
  2. Does the tile hold a noise trail?    → roll detection × trail intensity
  3. Does the tile hold a movement trail? → roll detection × trail opacity

Guards follow trails the way the snake follows the apple:
  cone touches evidence at tile X
  → guard goes SUSPICIOUS, moves to X
  → at X, the cone sweeps for fresh evidence
  → chains onward until the trail dies or the agent is found
```

Managing your own trail — standing still, using abilities that erase evidence
— is real gameplay. **The agent can have left a position and still be
tracked.**

**Evidence the liquids leave (`DESIGNED`; M6, Director 2026-10-17/18; built on the engine side, read by no guard yet).** A liquid leaves
footprints (up to eight, fading, `gameplay.footprint`); biohazard STAINS the agent for 5 turns; a nuclear dose makes the agent GLOW (a small
tactical light: it already counts in the exposure); a splash raises noise and some liquids carry a smell. Ruled for the AI milestone: a guard
near a print may notice it (the liquid's contrast and smell, distance, the guard's perception, the light, the print's age), goes SUSPICIOUS and
follows the trail — the same chain as above. The stain and the glow are what a guard who sees the agent reads. Planned in `AI_MASTER_PLAN`
("Planned from the liquids").

---

## 5. Noise — `BUILT`

> **Director, 2026-11-08 — the guard's noise indicator waits for the GAMEPLAY milestone**, with the AP costs (§3.1). It stays unwired until then.

*Implementation: [`systems/noise.md`](systems/noise.md).*

### 5.1 Generation per tic
Each tic gives the agent a chance to generate **silence / small / medium /
loud** noise, weighted by destination terrain and the action taken.

- Standing still: 0%.
- Walking: low chance, 1-tile amplitude.
- Running (2 tiles on 1 AP): high chance, 2-tile amplitude.
- **Inside a guard's 1-AP zone the chance doubles.**

### 5.2 Noise icons and persistent trails
Every noise leaves a **visible icon on the tile where it was produced** — a
running visual log of the player's mistakes accumulating. Intensity degrades
per turn: a three-turn-old noise is weaker evidence.

The icon is not decoration; it is grid data. Each tile stores
`noise_intensity: float` (0.0–1.0) and `noise_age: int`. Intensity decays each
turn to zero. **Guard cones read `noise_intensity` as well as agent presence**
(§4.7), which is what makes tracking-after-the-fact possible.

### 5.3 Propagation
Noise uses the **same propagation system** as the guard whistle and the
alarm. Walls attenuate — amplitude drops by 1 per wall crossed. Guards in
range react according to their current state.

Reference amplitudes: agent walking 1 AP · agent running 2 AP · guard whistle
2 AP (deliberately equal to a run) · radio open mic 3 AP (it leaks) · alarm
panel = whole scene · body falling 1 AP · breaking glass 2 AP.

### 5.4 Distractions — throwables and the scenery — `DESIGNED` (Director, 2026-10-23)

**Throwing a stone and running is the game's bread and butter** (Director). Around it:

- **THROWABLES (Director):** the pack holds a LIMITED number at once, restocked at certain places or replaced by similar objects: baseballs,
  glass cups, anything that makes a noise and is easy to handle.
  - **Claude's proposals:** a stack of 3; each lands as a noise at a point, on §5.3's scale.

    | Object | Noise and range | Reuse | Trace |
    |---|---|---|---|
    | stone | 2, medium range | can be picked up again | none in rubble |
    | baseball | 2, it bounces further | can be picked up again | none |
    | glass cup or bottle | 2, breaking glass | single use | leaves SHARDS, evidence that also crunches underfoot |
    | can | 1-2, it rolls | can be picked up again | none |

  - **Restock points** are map affordances (§15): rubble for stones (everywhere in the aftermath, and the destruction engine makes more),
    bars and kitchens for glasses, parks and sports shops for baseballs, bins for cans.
  - The throw reuses the grenade's wall-aware throw line.
- **THE SCENERY (Director, after Dishonored):** distractions in the world itself, so a player with no items always has an alternative.
  Claude's catalogue:
  - **unpowered:** objects to knock over, a door slammed, a valve (steam: the vent exists; water: the liquids engine moves it);
  - **powered:** TVs, radios, ringing phones, car alarms (a stone at a car sets one off: throwables and scenery combine), vending machines,
    a fire alarm (a big pull and a step of alert), and the LIGHTS: switching one off makes shadow and brings a guard to fix it (light is
    tactical, §4.4).
  - Powered devices only work where the power is back: the official work's power station brings districts back (§2.2), so the scenery's
    options grow as the campaign advances.
- **THE UNIVERSAL REMOTE (Director: "uma forma engraçada"):** switches TVs on and off, and radios, so guards go and check.
  **Claude's proposals:** it is the Agent's own TV remote, picked up in the opening at home (the scene with the TV news, §2.2); it works on a
  powered device in line of sight within a few GU.
- **Repetition (Claude, as for the alarm clock, §10.0):**
  - Guards investigate a noise and return. The same trick in the same zone in the same mission makes them SUSPECT a trick: the alert goes up
    instead of a guard simply walking over (guards never forget, §1's anti-patterns).
  - Thrown objects stay where they land: in rubble a stone blends in; in a clean corridor it is evidence (§4.7).
- ⚠️ **Dependency:** none of this works until the noise pipeline is wired. As measured 2026-08-30, `NoiseSystem.emit()` had no caller and
  the noise → detection bonus only counted when the guard already saw the Agent. Planned in `AI_MASTER_PLAN` (planned from the faction
  dress).

---

## 6. Organic patrol — `PARTIAL`

**Guards are not robots.** Speed, attention and behaviour vary by state.

| State | Movement | Idle behaviour | Detection mult |
|---|---|---|---|
| **Relaxed** | May spend only 1 of 2 AP | ~20% chance of a 1–2 turn pause; ~30% chance to rotate facing without moving; ~15% chance of a ±1 tile detour | 0.6× |
| **Suspicious** | Normal, both AP | No random pauses; rotates facing ~60% per turn | 1.8× |
| **Alert** | Normal, no detours | — | 2.2× |
| **Chasing** | Direct A*, maximum speed | — | 3.0× |

Speed is a per-turn `patrol_ap_budget` (relaxed returns 1 about 30% of the
time, every other state returns 2). The movement tween duration scales with
state too — relaxed reads slow, chase reads fast. **The visible tempo of a
guard is the player's cheapest read on its state.**

---

## 7. Trails and prediction — `PARTIAL`

- **Agent trail (yellow)** — the last N tiles walked, opacity dropping 20%
  per tile. **Ordinary enemies cannot see it** — that would be far too hard,
  far too early. **Elite enemies can**, and predict from it.
- **Guard route prediction (blue)** — the guard's next N tiles, same opacity
  falloff, unlocked by agent progression.
- **The elite inversion** — the elite enemy does not merely read the trail;
  it predicts **through the shadow zones**. Its prediction points where the
  shadows lead, not where the agent is. This forces the agent out into lit
  tiles. Shadow is refuge against ordinary guards and a trap against the
  elite — a genuine dilemma, from one inverted rule.

### 7.1 Information as the progression reward

| Agent level | Information available |
|---|---|
| Recruit | The map only. No overlays. Learns the hard way. |
| Operative | Guard detection cones visible, colour-coded. |
| Agent | Yellow trail of the last 3 tiles. |
| Specialist | Blue prediction of guards' next 3 tiles. |
| Veteran | Full trail (5) + full prediction (5). |
| Elite | All of the above + which guard acts next, in the portrait panel. |

The cone's own visual fidelity ladders the same way: monochrome shape →
3 colour zones → all 7 probability zones → percentages in text.

**The UI is the progression reward. The map stays exactly as dangerous — the
agent simply comes to understand what was always happening.**

---

## 8. Confrontation — `DESIGNED`

Nothing here is built. Combat is at 0%.

### 8.1 Stealth → confrontation
At 100% detection the camera pushes in on the guard's face, holds a dramatic
beat, and the music changes. **The transition is a clearly marked moment —
the player knows the game just changed.** A smoke bomb can reverse it (§8.5).

**The moment of rupture** (Director, 2026-12-28; not built: the rule is GAMEPLAY-01's and GAME-01's, how it looks the INTERFACE milestone's, `INTERFACE` Part 10).
- **From when they detect him, stealth is closed to him:** *"ele não tem mais a opção de entrar em stealth, enquanto não resolver o combate - ou fugir e despistar os guardas."* So he cannot change into black there; before it, with a
  guard looking, §8.11's penalties stand (Claude's reading).
- **What sets it off** (Director, 2026-12-28): the Agent is **detected**; or he **shoots at someone without being properly hidden**; or a **camera, a turret or another alarm** gives him away. **It needs at least one enemy active in the
  segment, a mechanical one too:** *"é preciso ter pelo menos um tipo de inimigo ativo no segmento, ainda que mecânico."* With none, an alarm starts no fight. Claude's reading: "detected" is the 100 % above.
- **It comes with the "busted", and a search is not one yet** (Director, 2026-12-28): *"Procurando de fato ainda não é combate. O combate vem com o "busted" (que pode ser causado pelo proprio jogador, fazendo uma ação negativa)."*
- **What decides a detection or a hit is the dice and the skills**, most of the time, not how much of his body shows (same day): a guard sees an Agent who looks round a corner because that Agent's level is very low, not because his head is more or less exposed. What shows of him counts for
  the destruction: where the rounds that hit land, and what they do there (`WEAPON` §5d).
- **Properly hidden** (Director, 2026-12-28): *"em modo stealth, atrás de um cover, numa sombra, usando tranquilizante, etc."* Each of these weighs on the detection, none is a switch. A shot from there does not start the fight by itself; its
  noise sends the guards to look where he is, and so on from there.
- **Who is in it** (same day): only the enemies that were activated; the alarm and their communications may bring in more of the segment. A guard knocked out or a blinded camera starts no fight. A healthy camera sets off the bust, but it needs
  someone to go after him: with nobody, there is only the noise and the lights flashing.
- **As it begins** the music changes, the interface gains what a fight needs (the enemies' health, more marks, the buttons that choose the weapon), and **a card shows the enemies that were activated**: *"assim separamos os dois momentos
  de forma bem clara."*
- **It lasts until every member of one side is neutralised, or he gets away: 2 or 3 turns without being seen** (Director, 2026-12-28; to be tested). After an escape the guards stay on the alert and go on searching, but the fight is over. Then the usual music comes back and **a card tells how it ended**: the spoils of a victory, the losses of a defeat.
- **What it needs of the code** (Claude): today there is no fight as such, only "some guard is alerted, chasing or searching" (`TurnController.guards_in_combat()`), asked by whoever needs it; it counts the search as a fight, which it is not (ruled, above). The fight becomes ONE state, owned by the
  turns, with one signal as it begins and one as it ends; the music, the cards, the interface and the closed stealth all hang on those two.

### 8.2 The four cover states

| State | Visual | Hit taken | Damage taken | Own aim |
|---|---|---|---|---|
| **No cover** | Standing, exposed | 100% | 100% | 100% |
| **Minimal** | Prone on the floor | 70% | 70% | 50% |
| **Half** | Crouched behind a low object | 50% | 50% | 75% |
| **Full** | Behind a wall or pillar | 25% | 25% | 100% |

Transitions: improving cover costs 1 AP and exposes you briefly in transit.
Dropping to minimal cover is free but you may do nothing else that turn except
shoot at 50% aim. **Getting up out of prone costs 1 AP and pins you for at
least a turn** — going prone is a commitment, not a dodge.

**Crouch (Director, 2026-11-14; recorded, not built: AP costs wait for the GAMEPLAY milestone).** Crouching costs 1 AP and gives
a lot of cover; on the next turn the agent may start to walk or run from the crouch without spending AP to stand. The pose is a
KNEEL: right knee on the floor, left foot planted ahead, left forearm over the left knee (the right hand stays free for the pistol);
the crouched shot keeps the kneeling legs under the standing draw / aim's upper body.

**Prone (Director, 2026-11-16): SUSPENDED until the GAMEPLAY milestone judges whether it is viable** (`docs/production/milestones.md`,
GAMEPLAY-01). It is reached from the crouch. The minimal-cover row and its rules above stand as designed and unbuilt; nothing prone is
animated on the new figures meanwhile (`MOVEMENT_MASTER_PLAN` §11.1).

### 8.3 Peek, from full cover
Shooting from full cover requires momentarily leaving it. During the peek,
incoming hit chance rises to ~60% while own aim stays 100%. Guards on
overwatch can wait for the peek — **a duel of patience**.

### 8.4 Flanking
Full flanking (enemy perpendicular to the cover) degrades cover by one level.
Partial flanking (diagonal) cuts the protection multiplier by 15%. **Minimal
cover is immune** — prone has no weak side — but changing aim direction while
prone costs 1 AP. A downed guard's body works as minimal cover: tactically
useful and narratively coherent.

### 8.5 The smoke bomb as the pivot
In confrontation, smoke does more than block line of sight: it **partially
resets detection state**. Guards lose the confirmed position and fall back to
searching from the tile where the smoke landed, opening a 2–3 turn window to
reposition. **This is the mechanism that lets a good player slide back out of
combat into stealth** — without it, one mistake would be terminal, which the
Persistent Threat pillar wants, and the Player Agency pillar does not.

### 8.6 Combat resolution per tic
```
Attack tic:
  1. Hit die:  base chance − target cover + attacker precision
  2. On hit:   damage die (range by weapon/skill)
  3. Damage resolves against the target's resistance layers
  4. On miss:  visual feedback (round in the floor, spark on the wall)
```

**Step 4 is no longer only feedback.** Everything a miss does to the scenario is
built and shipped — the round travels the origin→target line to the wall behind
and breaks real voxels there, with material-specific response, bullet marks and
face-local soot. `PROMPTS/PLANNING/WEAPON_MASTER_PLAN.md` §5b owns that half in
full; this section stays the gameplay statement of it.

**Against cover — `DESIGNED` *(Director, 2026-12-27; `WEAPON_MASTER_PLAN` §5d, GAMEPLAY-01 builds it)*:** the die has a third end, the round the cover holds, which breaks the
cover for good; what gets through does less; and a guard may hold a corner and answer the peek (§8.3) or go round it (§8.4). The numbers above are unchanged by it.

### 8.7 Target selection — aim mode — `DESIGNED` *(Director, 2026-08-13)*

**The reference is Fallout 3 / XCOM: you pick a target from a short list, read
its hit chance, and commit.** There is no free aim and no reticle — the player
chooses *who*, never *where*. What moves the odds is cover (§8.2), flanking
(§8.4), shadow (§4.3) and the agent's own stats; the environment does the aiming.

```
enter aim mode  ->  nearest enemy auto-targeted, hit % shown
                    cycle through EVERY valid target, % updates
                    confirm on the SAME target  ->  the dice roll
```

**The target list is not capped.** Two or three targets is the common case, not
a limit — six visible enemies means six cyclable targets, and that situation is
rare mostly because a segment does not hold many enemies (special maps aside).
Cycling is therefore a real list traversal, never a fixed set of slots.

Confirmation is deliberately a **second** input on an already-chosen target —
choosing and firing are two separate acts. That separation is what gives the
engine a window to pre-compute the shot, which is the difference between a shot
that fires instantly and one that stalls the frame it is fired on.

**Deliberately not decided here, Director's own:** *"Vamos definir isso melhor
depois em COMBATE."* The hit-chance formula, AP cost, which enemies qualify as
targets at all, ammunition, and how a shotgun's many independent pellets collapse
into one displayed percentage all belong to the COMBAT wave. They are enumerated
as open questions in `WEAPON_MASTER_PLAN.md` §7c.

**The shot in stages — `DESIGNED`, built 2026-11-23 *(Director, 2026-11-23; `WEAPON_MASTER_PLAN` D43)*.** Each stage is a pause for
the player: **1.** the weapon chosen comes out; a long gun standing stops at the hip, where the player fires at once (losing accuracy) or
raises it to the aim (one AP more); a pistol and a long gun kneeling go straight to the aim. A sniper rifle stops at the hip too, its hip
shot missing even more (the Director's amendment of 2026-11-25, built 2026-12-01; `WEAPON_MASTER_PLAN` D43). The lightning gun fires from
the hip alone and its odds do not depend on the aim (2026-12-01). **2.** The aim mode above: the
nearest enemy first, any other one chosen, and at this stage the figure turns to the target (on its feet since 2026-12-24, §8.10), at the
hip as at the aim, while the player weighs the odds. **3.** The shot, from the hip or from the shoulder. **4.** The weapon is not put away until the agent walks or
another item is chosen; it stays where it fired (aimed, at the shoulder). Until GAMEPLAY-01 gives the formula no percentage is shown, only
the marked target; the hip's lost accuracy and the aim's AP are GAMEPLAY-01's numbers.

**What the agent is holding while he aims:** the whole arsenal, not one weapon —
§10.2's per-mission pick is superseded, see the note there.

**Interaction and pre-computation detail:** `WEAPON_MASTER_PLAN.md` §5c and
D31–D36. The grenade's equivalent flow is already built and is the model to read
against — `PROMPTS/DONE/TARGETING_MASTER_PLAN.md`.

### 8.8 The guards fire like the Agent — `DESIGNED` *(Director, 2026-12-19)*

*"As armas vão funcionar como as do agente, acertando ou errando e destruindo o cenário."* A guard's round is resolved exactly as the Agent's
(§8.6's roll, D43's stances, a miss that breaks the wall behind), through the same code (`ShotResolver`, `ENEMIES_MASTER_PLAN` §12.21). The
hit, with its formula, comes for **both sides together** at GAMEPLAY-01; until then every round of either side is forced to MISS.

A guard's turn has the Agent's plays (D43): *"anda e atira na cintura, ou anda e sobe a mira atirando no próximo turno, ou fica parado, sobe a
mira e atira."* They are chosen by the situation: with the Agent in sight at the start of the turn the guard stands, raises and fires; seen
only after his move, close he fires from the hip, far he raises and fires on his next turn. The distance is one value GAMEPLAY tunes. A pistol
has no hip (D43), so it fires in the turn it goes up. These are turn shapes, not AP costs (§3: no cost is wired before GAMEPLAY).

### 8.9 The club's strike — `BUILT`, its numbers GAMEPLAY's *(Director, 2026-12-23)*

| | AP | When |
|---|---|---|
| Strike | 1 | beside the guard |
| Walk and strike | 1 + 1 | he is within the walk's reach at the turn's start |
| Run and strike | 2 | he is within the run's reach at the turn's start; the blow is the end of the run |
| **Super strike** | 2 | beside him already, without walking: the Agent got there the turn before, or the guard came to him |

- **UNDETECTED is a state some actions ask for, as others ask for ALERT.** Toward one guard: he is not on the alert nor chasing, and does not have the Agent's
  cell in his sight. Usually from behind; from the side too.
- **Undetected, the strike always knocks him out.** Seen, or with the guard on the alert, it may or may not (40 %, provisional). When it does not and he faces it
  with a weapon in his hand, the club may meet the weapon (35 %, provisional): it flies to the side and he is unarmed and unhurt.
- **The super strike always brings him down, the bigger enemies too,** whom the common one never does. It may KILL a common one (25 %, provisional), which spoils
  a non-lethal run (§2.6): the menu says so before he chooses it. No enemy on the maps is a bigger one yet. A man killed has blood on his head and a red pool under him
  (Director, 2026-12-24): the ENEMIES milestone's (`ENEMIES_MASTER_PLAN` §12.16); until then he lies as one knocked out does.
- The special blows are told by their colour: purple, to begin with.
- A weapon on the floor is taken by crouching on its cell, giving up something carried (not built: GAMEPLAY).

### 8.10 Choosing and acting — `BUILT` *(Director, 2026-12-24)*

*"O giro dispara conforme ele for selecionando o que vai fazer."* An order is a choice and then an action, and the board answers each as it is given:

| The player | The agent |
|---|---|
| chooses a weapon, in an earlier turn or while he picks a target | it comes out; one already in his hands goes back first |
| chooses a cell to go to | turns to where the way there sets out |
| chooses an enemy | turns to him, with what he has in his hands; for a club, to where the way to him sets out |
| chooses where a grenade lands (the first click) | turns to it, his arm up and the grenade ready |
| acts: the second click, the menu's button, Enter | walks, runs, strikes, fires or throws |

- **The action waits for the turn and the draw, all of it.** Two quick clicks are taken, and cost him about 1 s for the turn and up to 1.25 s for the draw;
  nothing else is taken meanwhile, the end of the turn included.
- He turns on his feet, a quarter or half way round; the rest of the way to a target off those four is his trunk's, on planted feet. Kneeling he goes round
  in place, as before.
- An enemy marked before a change of weapon stays marked, and what is chosen while he walks waits for him to be there.
- **The agent has a menu of his own** (Director, 2026-12-28: *"um menu contextual no proprio agente, que permita escolher coisas tipo 'espiar' e outras atividades que já existem como lançar
  granadas"*): a click or a tap on him lists what he can do where he is, first what the place gives him (to look round a wall's end), then aim or strike, throw a grenade, bring out, change or put away
  a weapon, kneel or stand up, change his dress. It is a way to choose, never a rule of its own: every row is the order its key gives (`INTERFACE` Part 5).

- **A grenade from behind a tall wall goes past its end, as a shot does, and he never aims at his own GU** (Director, 2026-12-28: *"Ela sai pela quina, como o tiro, e a mira nunca aceita o próprio pé"*). Where nothing
  else is open to it, nothing is chosen (`MOVEMENT` §11.10, step 6).

### 8.11 Moving with a weapon — `BUILT` *(Director, 2026-12-25)*

*"Só armas curtas tem o andar furtivo, as demais guarda-se antes de andar/correr. E paralelamente fazemos uma versão furtiva desarmada. A arma longa em combate fica no
HIP, sim. A furtividade já não existe. Os inimigos vão se locomover dessa forma e o agente apenas acompanha."*

**His DRESS says how he walks, and the PLAYER says what he wears** (Director, the same day): *"quem decide é o jogador, mas a roupa acompanha o sistema."* In his uniform he
walks upright, as a man who belongs there; in black he sneaks; once a guard is after him he does not, whatever he has on, but from cover to cover (below).

| What he has out | In his uniform | In black | In a fight, either |
|---|---|---|---|
| Nothing | the upright walk | the stealth walk: his back bent, his head down between his shoulders, his arms free | the upright walk |
| A SHORT weapon (the pistol family) | the upright walk with it low in both hands, the muzzle to the floor | the stealth walk, held the same way | the upright walk, held the same way |
| A LONG gun | it is put away first, then he moves empty-handed | the same | it stays at his hip, the barrel where he goes, as the enemies carry theirs |
| A club | it is put away first, except on the way to a strike (§8.9) | the same | the same |

- **From one cover to another near it he goes bent, in a fight too** (Director, 2026-12-28: *"Também em combate, com arma curta ou mãos vazias; arma longa fica como está"*): a walk of one AP that starts and ends at a
  cover, in black or in his uniform with a guard after him. In his uniform with nobody after him he still walks upright.
- **He takes the cover he stops at by himself** (Director, 2026-12-26), in black, or in his uniform with a guard after him; in his uniform with nobody after him he stands beside it. **The one he took he keeps** until he walks or changes
  dress, the guard still after him or not (Director, 2026-12-28: *"agacha e assume as consequências de ficar ali"*).
- **He runs with what he carries too,** held the same way. A gun at the eye comes down before his first step.
- After the move the weapon is still where he carried it, and goes up from there when it is asked for. Kneeling, a grenade or another weapon put it away, as before; so does
  the first move after the fight, a long gun.
- **In black he has no coat on** (Director, 2026-12-25/26): it is in the black pack on his back. Shirt, tie, belt, trousers and gloves are black, and the hat is off. In his uniform the
  pack is not seen.
- **How he changes** (Director, the same day): *"No início de maneira mais rudimentar e depois com a capa de led"* (§10.5). The first way is built: he puts the coat in the pack, or
  takes it out, under an EVENT CARD in the middle of the screen, the board dark round it, while a slow picture shows it (`INTERFACE` Part 8), so no movement is made for it. The player orders the change (key C; on a phone the
  dev toolbar's COAT) whenever he stands still and nothing else is going on. What he holds is put away first. He starts in his uniform.
- **What entering stealth mode costs** (Director, 2026-12-26; recorded, not built: AP costs wait for the GAMEPLAY milestone, §3.1, and until then it is free):

  | How he changes | Cost |
  |---|---|
  | By hand, from the start | 2 AP: it ends the turn |
  | With the automated pack | 1 AP: he can still do one more thing |
  | With the LED coat (§10.5) | nothing |

  Whether going back to the uniform costs the same was not said (§18).
- **The quick cloak** (Director, 2026-12-26; recorded, not built: MONET-01): *"ele joga uma bomba ninja de fumaça nos próprios pés, a fumaça se dissipa e ele já está com a outra roupa."*
  Another way to SEE the same change, with no card, offered to premium players as quality of life (§16). Ruled the same day: *"a fumaça aparece e some instantaneamente, servindo só como uma cortina
  visual que troca de roupa em 1 segundo. Não modifica AP e nem gameplay."* So the AP are those of the change it replaces, and its smoke blocks no sight (unlike the smoke bomb of §8.5).
- **He may change with a guard looking, by the card or by the quick cloak alike, and pays for it** (Director, the same day): *"podem estar olhando pro agente no momento da troca, o que causa
  as penalidades que já discutimos anteriormente."* Nothing stops the change and nothing hides it. What it brings depends on how far the guard is: *"Dependendo da distancia vira
  suspeita, senão vira perseguição"* (far, he grows suspicious; near, he gives chase). The distances and the rest are GAMEPLAY-01's. Recorded, not built. The LED coat's own rule stands apart: it never switches uniform in a guard's sight (§10.5).
- **One card for the whole of stealth mode** (Director, the same day): *"vamos unificar mais de uma ação na mesma carta, como girar a gravata e colocar a balaclava, conforme ele for
  desbloquando as possibilidades."* Its title is STEALTH MODE, its text tells what he does; the tie (§10.6) and the balaclava (`ACTOR` D70) add their line when they are unlocked.
- **In black his weapons come from under the pack** (Director, 2026-12-25): *"um gesto simples pra trás e pra baixo da mochila com a mão direita. A arma surge, como se ele estivesse
  pegando por baixo da mochila, já na pegada certa da mão direita, e segue pro HIP ou pro AIM."* Every weapon, short, long or a club, and it goes back there the same way
  (`MOVEMENT` §11.6 step 10). In his uniform they come out of the coat, as before.
- It is only how he looks: what the guards see and hear of him is the same in either walk (§4, §5).

---

## 9. Agent resistance — `DESIGNED`

### 9.1 Three layers
| Layer | Start | Campaign max | Notes |
|---|---|---|---|
| **HP** | 3 | 5 | Scales with tier in Freelance |
| **Armour** | 0 | 3 | Absorbs before HP; **degrades 1 point per hit taken** |
| **Reserved** | — | 1 | Held for a late-game mechanic |
| **Total** | | **9** | |

### 9.2 The ceiling of 9 and the tenth-shot rule
The maximum sum of all layers in the campaign is **9 points**, and **the
tenth hit is always fatal** — it skips armour, skips every protection, and
resolves as a lethal critical. It gets special treatment: slow motion, a
different sound, a distinct death animation.

**In Freelance the number moves but the rule does not.** If a tier-5 agent
survives 27 hits, the 28th is still always fatal. *The tenth shot is a
metaphor, not a number — it is always one hit past the ceiling* (§19 Rule 4).

**Why it exists:** to make open combat lose by default. However much HP the
veteran accumulates, shooting everyone eventually kills him. It is also a
readability device — the player counts shots, and a badly damaged agent reads
visually.

### 9.3 Damage die
| Roll | Damage | Reading |
|---|---|---|
| Low | 1 | Grazed |
| Medium | 2 | Direct hit |
| High | 3 | Critical |
| Tenth shot | Fatal | Ignores everything |

---

## 10. Equipment — three classes — `DESIGNED`

**The agent picks one item from each class before a mission, plus at most 2
consumable gadgets.** Three loadout decisions: simple to teach, deep to
master. Gadgets are found on the map, bought from NPCs, or awarded.
**Plus the UNIFORM (Director, 2026-10-23):** a pre-mission choice of its own,
one faction's officer coat among those he holds (his armband follows it),
which decides where he can walk unbothered (§2.2, ACCESS); the LED coat
replaces the choice (§10.5).
**What he WEARS falls in three tiers (Director, 2026-10-30, `ACTOR` D89):**
PRIMARY, the dress: shirt, trousers, shoes, belt, tie, overcoat (the
uniform above), hat; SECONDARY, weapons and protection (this section's
weapon and armour classes); TERTIARY, glasses, pins and powers (the visor,
§10.3 and `ACTOR` D83; the pins of `COSMETICS_MASTER_PLAN` §9.3; the LED
coat, §10.5). The tiers say how a piece is worn and sold (the mapping onto
this section's classes is Claude's); the gameplay stays here.

### 10.0 The starting kit (Director, 2026-10-23)

**He starts with practically nothing; the rest is unlocked along the way.**

| What | Detail |
|---|---|
| A common pistol | The weapon class's tier 1 (§10.2) |
| His overcoat | The FID investigators' mustard coat, black inside (§2.1, `ACTOR` D78); reversible, the black face out is the civil dress (§10.6) |
| Throwing stones | A distraction (a noise on a chosen tile): the bread and butter, a limited stack restocked in the world or replaced by baseballs, glasses, cans (§5.4) |
| A chokehold or a neck snap | From behind it always works, from the front never, **from the side it depends on whether he sees the Agent out of the corner of his eye** (§12.3), to be calibrated in the gameplay milestone (Director, 2026-12-29). The chokehold knocks a guard out and he **wakes after N turns** (N open, §18); the neck snap kills and he never wakes. **What tells them apart (Director, 2026-12-30):** killing needs no waiting and nobody to tie up afterwards; it adds to the chaos and brings the penalties of a dirtier game. The game goes by turns, so how long the motion lasts hardly counts: **the neck snap may cost fewer AP than the chokehold** (both numbers open, GAMEPLAY-01). The knockout is the non-lethal option every class must hold from the start (§2.6) |
| An ALARM CLOCK | ONE per mission (Director, 2026-10-23): he sets it for N turns, and when it rings it draws several guards to that zone at once, opening him a way. Later upgraded to a battery RADIO-CLOCK playing a "song" of sirens, shots and screams. **Claude's proposals:** the radio-clock draws more guards from further away, but they arrive ALERT (weapons out, searching); it comes from the evidence room (§15) or is bought. **Retrieval (adopted 2026-10-23):** he may go back for the clock, but a guard who reaches it first CONFISCATES it as evidence (knock him out and search him to get it back), re-arming costs 1 AP, and a second ring in the same mission makes the guards suspect a trick: it raises the alert instead of simply drawing them. That keeps one clock from becoming an endless loop |
| A SPRAY CAN | Blinds cameras (Director). **Claude:** a few sprays per can, from the camera's blind side; a blinded camera is EVIDENCE that guards come to check, unlike the Corporation's clean camera loop (§15) |
| CHLOROFORM | **SHELVED (Director, 2026-12-31: *"deixar na gaveta por enquanto"*): the chokehold already takes the taller men (`MOVEMENT` §4.2), so it would be redundant. The row stays as the design to go back to, and nothing of it is built.** Puts BIGGER enemies to sleep, those a chokehold cannot drop (Director): fragile, volatile, one bottle at a time, found in the world. **Claude:** it breaks if he takes a hit or falls; once opened it evaporates within a few turns; it is found in labs, clinics and chemical stores (an affordance tag, §15). It keeps §2.6's non-lethal promise against the heavies (the heavier base, `COSMETICS_MASTER_PLAN` §8.1) |
| A SHORT ROPE AND HOOK | TRAVERSAL only (Director, 2026-10-23): from one AUTHORED anchor to another, over a wall, a fence, a dug channel, a pool of acid. He never stands on anything: he lands on the ground beyond. The rope's length and the anchors are the scene builder's (affordance tags, §15). It doubles as an evasion: a wall the guards must walk around. Costs AP and makes a noise on the throw (numbers open) |
| A balaclava | For the first missions: masked, with the coat stowed in his black pack, he already looks like the Infiltraitor, with no technology. He wears an ordinary fedora; the **mask** (`ACTOR` D71/D77), itself a fedora, is taken soon from the club's hired assassin at an official-work site and replaces it (§2.2). The vision is the GOGGLES', worn with either the balaclava or the mask (`ACTOR` D83, 2026-10-26) |

**The start kit is the gear of the ATTACK (Director, 2026-10-23):** the "uniform" he wore the night he breached the dam, which is why he
starts with some skills. It is a fair-reveal clue (§2.4): the gear the player has carried since the first mission is the attack's. Claude: the
rope and hook is how he got over the Militia's perimeter wall to launch the drone from inside (its clue, §2.6).

**PERCHES, later (Director, 2026-10-23; Batman Arkham's predator):** a better grapple brings PERCHES: isolated high points AUTHORED by the
scene builder (a roof edge, a water tower, a catwalk).
- What he does there: climbs, watches, swings from perch to perch, and drops onto a passing guard for a knockout.
- **One playable plane still (the canon below holds):** a perch is a cell with a height, never a storey. It never connects to an interior,
  so a roof stays a lighting event and never an access.
- **Seeing him up there is a GAMEPLAY rule:** guards look up only at higher alert, with flashlights, or through drones, as with the revealed
  guards.
- **Counters:** guards who look up and sweep flashlights from a set alert; the Militia's drones; snipers; no perches in highly watched
  zones; few per map; the goggles' eye glow betrays a still Agent in the dark (D71, D83).
- **Open:** where the better grapple comes from and when (Claude: lap 2, like the other mid-game tools).

**The start kit is CRUDE, the trees are CLEAN (Claude, 2026-10-23).** The start kit's tools are one-shot and leave traces; the trees give
the clean versions (§15): stones → alarm clock → firework lure; spray → camera loop; chokehold → taser and darts; chloroform → darts and gas.

**Stealth by shadow works 100% from the start** (§4.3): the progression adds tools, never the core loop. The background (§15) adds its own
abilities and the equipment it can operate.

### 10.1 Class 1 — Armour
*Narrative progression: discreet spy → armoured threat. **More protection
always costs mobility or stealth.***

| Tier | Item | Bonus HP | Armour | Stealth penalty |
|---|---|---|---|---|
| 1 | Civilian clothes | 0 | 0 | Perfect disguise |
| 2 | Tactical clothing | 0 | 1 | Slight noise when running |
| 3 | Ballistic vest | 1 | 2 | Noise cone +1 |
| 4 | Modular armour | 2 | 3 | Movement +0.5 AP |
| 5 | Light exoskeleton | 3 | 3 | None (powered) |
| 6 | Full plating | 3 | 4 | Minimal cover impossible |
| 7 | Adaptive skin | 2 | 2 | Shadow multiplier ×2 |

### 10.2 Class 2 — Weapon

> **🔄 The one-weapon-per-mission rule is SUPERSEDED as a live constraint
> (Director, 2026-08-13).** *"Vamos ter mais armas disponíveis, desde granadas
> até dardos tranquilizantes. Podemos ter mais decisões relacionadas ao modelo
> de gameplay restringindo o acesso a tudo de uma vez, mas por enquanto deixa
> liberado."*
>
> The agent carries the **whole arsenal** — firearms, explosives, and the
> non-destructive tier — and selects between them in play (aim mode, §8.7).
> **The table below stands as the weapon catalog and its tier progression**;
> what no longer binds is §10's framing of Class 2 as a single pre-mission pick.
>
> **Restricting access is still on the table as a design lever, and is
> undecided** — so nothing should be built that assumes either an open set or a
> restricted one is permanent. What *is* settled: any weapon-selection UI has to
> survive the carried set growing, so it cannot be N fixed slots.
> Register entry: `WEAPON_MASTER_PLAN.md` D37.

| Tier | Weapon | Damage | Noise | Range |
|---|---|---|---|---|
| 1 | Fist | 1 | None | Adjacent |
| 1 | Knife | 2 | Minimal | Adjacent |
| 2 | Suppressed pistol | 1–2 | Low | 6 tiles |
| 2 | Shock weapon | Stuns 2 turns | Low | Adjacent |
| 3 | Suppressed rifle | 2–3 | Medium | 12 tiles |
| 3 | Dart launcher | Knockout (sedative) | None | 6 tiles |
| 4 | Laser weapon | 3–4 | High | 15 tiles |
| 5 | Plasma weapon | 4–5 | High | 10 tiles |
| 6 | Sonic weapon | Stuns 3×3 area | Very high | 5 tiles |

**A knockout wears off, a dart's too (Director, 2026-12-25: *"Perfeito, mantemos o zip ties"*).** The guard wakes after N turns (§10.0; N open, §18); only the zip ties
(§11.6, §15) keep him down. So the dart is silent and kills nobody, but whoever wants to be sure of a guard has to go to his body.

**A melee weapon can be THROWN: the desperation blow (Director, 2026-12-03; `WEAPON_MASTER_PLAN` D45).** A club, or a throwing axe (a new item, `ITEMS_MASTER_PLAN` §2.3), is thrown at an enemy at range: a weaker blow than its strike that can still finish a hard enemy whose layers are down (§8.6, §9). The long clubs (two hands) are raised overhead with both hands and thrown forward, the small ones with one hand. Hit or miss, the weapon leaves his hand and he is empty-handed. It stays where it lands, as §5.4's thrown objects do, and he TAKES IT BACK by walking to its GU and crouching, if he survives the confrontation or can get there. Its numbers are open (§18).

### 10.3 Class 3 — Visor
*Each visor fundamentally changes how the player reads the map.*

**Since 2026-10-26 these are modes of the GOGGLES (`ACTOR` D83), never of the mask:** each is a technology on the goggles, unlocked over time (§15's EYE nodes); tier 1 is the Agent without goggles.

| Tier | Visor | Reveals | Limitation |
|---|---|---|---|
| 1 | Normal vision | Standard cone | No overlay |
| 2 | Night vision | Dark tiles | Blinded on lit tiles |
| 2 | Tactical binoculars | Guard cones at range | Static |
| 3 | Thermal | Guards through thin walls | Cannot tell friend from foe |
| 3 | Motion vision | Any actor that moved last turn | Blind to the static |
| 4 | X-ray | Through walls and objects | Battery — 3 turns per charge |
| 4 | WiFi vision | Cameras, sensors, radios | Electronics only |
| 5 | Tactical analysis | Detection probability per tile | Only while standing still |
| 5 | Predictive | Guard route prediction | Imprecise against elites |
| 6 | Spectral | Thermal + X-ray + WiFi + analysis | Heavy, +noise |

### 10.4 Gadgets (consumable, max 2)
| Tier | Gadget | Effect | Uses |
|---|---|---|---|
| 1 | Motion detector | Movement on an adjacent unseen tile | Passive |
| 1 | Noise detector | Surrounding noise intensity | Passive |
| 2 | Smoke bomb | Blocks LOS 3×3 for 3 turns | 3 |
| 2 | Flashbang | Blinds an area for 1 turn | 2 |
| 2 | Gas bomb | Knocks out anything breathing, 2 turns | 2 |
| 3 | EMP bomb | Disables room electronics, 3 turns | 2 |
| 3 | Incendiary | Tile impassable for 4 turns | 2 |
| 3 | Explosive | Area damage, destroys cover | 1 |
| 4 | Recon drone | Flies 5 tiles revealing area | 1/mission |
| 4 | Sound lure | Creates noise on a distant tile | 3 |
| 5 | Camera loop | Camera shows a false feed, 3 turns | 2 |
| 5 | Radio scrambler | Blocks communication in a room | 1/mission |
| 6 | Shadow generator | Artificial shadow tile, 3 turns | 2 |

### 10.5 The LED coat and the energy system — `DESIGNED` (Director, 2026-10-23)

**The LED coat is a Corporation secret project** (its specialist Hedge wears the prototype, §11.6) that **replaces the common overcoat** once
acquired. It does two things, both electronic:
- **The cloak** (`ACTOR` D72, unchanged): standing still, he fades into the scenery.
- **The wardrobe (new):** the LEDs show the uniform (colours and symbol) of any faction whose uniform he holds, so **from a distance he passes
  for one of that faction's field officers** (§2.1), and with that faction's ACCESS he is not bothered there. **It is a wardrobe, not an
  access** (Director, 2026-10-23): before it he wears one uniform per mission; with it he carries all of them at once.
  **Up close it hides nothing:** at a checkpoint, or in the GU next to an officer, he is recognised as in any coat (his hat, tie and shoes), and
  only his access decides (§2.2, ACCESS). **It is a mid-to-late-game tool on EVERY route** (Director, 2026-10-23: "um acessório muito forte,
  designado pra meio/fim de jogo"; supersedes the same day's "its arrival varies by route"). **It comes from the Corporation's ENVOY**
  (Director, 2026-10-23): Hedge (§11.6) has been WATCHING the Agent on several occasions. Earlier maps carry an easter egg of his presence, a
  glint or a shimmer of the LEDs (§11.4: seen before it matters). The Agent meets him in lap 1's Corporation chapter, where Hedge wears the
  coat against him, and takes it from him in lap 2, as he took the mask from the club's assassin.
  - **Claude's proposals:** the ambush comes at the opening of lap 2 on every route, the one point all routes reach at the same stage; Hedge
    counts as a boss like the assassin (excluded from the violence count); he was sent by Pryce to watch the investigator who could find the
    books, so what he saw dies with Pryce in lap 2; the glints start in the official work.
  - **It does not work in HIGHLY WATCHED ZONES** (Director): there only its cloak hides him; everywhere else the wardrobe stays useful
    (§2.2, ALERT). Its reach grows with him: it shows only the uniforms he holds. He may switch on the fly, but **not too close and never in a guard's sight**.
  With several factions on one map (segments, §14), choosing which uniform to show where is the decision: the Militia's colours near the
  club draw fire.

**It needs energy (Director: a cooldown and an energy and recharge system).** **The battery in the pack is a later UPGRADE that powers both
the goggles and the LED coat** (Director, 2026-10-23; the goggles since 2026-10-26, `ACTOR` D83, where it said the mask). Until he gets it, the goggles run on their own small charge (§10.3 already prices X-ray in
charges). With it, the goggles' vision (D71's tether at the nape carries the power: Claude's reading, the tether arrives with the upgrade) and the
coat's cloak and symbol draw on one charge, so seeing through walls and hiding compete. When the upgrade comes: open (§18). It recharges slowly per turn and quickly at power points,
which grow as the power station's restoration brings districts back (§2.2; restored light also costs cover, §2.6). The numbers are open (§18).

**Readability (`COSMETICS_MASTER_PLAN` C3):** the symbol he shows is gameplay state, so the HUD always says which uniform he shows and whether he holds that faction's access; a
cosmetic coat still shows the symbol, because the faction's colours and emblem are filled into the coat's accent zones by the game (D78).


### 10.6 The reversible coat and the turning tie — `DESIGNED`, the mechanics open (Director, 2026-10-25 and 2026-11-06)

- **The overcoat is reversible** (`ACTOR` D82): the FID's mustard face out, with jeans, is the POLICE dress (Director, 2026-11-06: "Esse vai
  ser o uniforme de policial"); the black face out, with dark trousers, is the CIVIL one ("quando ele estiver no modo paisana, vamos adotar a
  calça escura com o casaco preto (que seria na verdade a parte avessa do casaco de polícia)"). Both looks exist as maps on one mesh
  (`CHARACTER_MASTER_PLAN` §7a, 2026-11-06). The CIVIL one is in no list of dresses in the game: what the player changes to is the BLACK dress, with the coat off (§8.11).
- **The tie turns** (Director, 2026-11-06: "A gravata branca vai ter um mecanismo para girar horizontalmente na parte do nó, e a parte de
  trás vai ser preta... mecanismo controlado pelo jogador"): a white face and a black back, turned at the knot by the PLAYER, one more layer of
  play for hiding or disguise (D82, 2026-10-25: "an advanced disguise"). Not built.
- **Ruled 2026-12-25: his dress says how he walks** (§8.11), upright in the uniform and by stealth in black.
- **Open, nothing ratified (§18):** what else each state changes (detection §4; the recognition up close of §10.5, "his hat, tie and shoes"; the
  uniform's pass at a distance §2.2); the AP cost of reversing the coat (entering stealth mode, the tie turned with it, is ruled: §8.11), and
  whether reversing the coat or turning the tie alone may be seen by a guard as the change into black may (§8.11); whether the CIVIL coat is still wanted beside the black dress, and how it all meets the LED
  coat (§10.5), which replaces the common overcoat.

---

## 11. Enemies — `PARTIAL`

One guard archetype ships. Everything below the hierarchy is design only.

### 11.1 Three factions
> **2026-10-22:** the enemy factions are the FOUR of §2.1: the Federal Police (a fictional agency), the Militia (a private military security company),
> the Traffickers (a motorcycle club) and the Corporation (GRUB DRILL's executives). The three play styles below were written for the older roster
> (where the Corporation flew the drones; in §2.1 the Militia does); the mapping and the fourth faction's counter are open (§18). **The same four are
> also the player's classes (§15):** any class plays against any faction, so a counter is a style the class meets, never a lock.
> **2026-10-23:** each faction also fields specialists who author its technology (§11.6), whose template proposes the four-faction counters.

**The Agency — control through information.** Guards with radios and check-in
protocols, AI cameras, motion sensors, lieutenants who read trails and predict
routes, jammers that scramble visor readings. *Natural counter: the agent's
visor.*

**The Militia — brute force and intimidating presence.** Heavy armour, high
HP, **patrols always in pairs, never alone**, little technology but excellent
cover and positioning, specialists in coordinated flanking. *Natural counter:
the agent's weapon.*

**The Corporation — technological efficiency.** Autonomous drones, lasers,
fixed-pattern cameras. Predictable behaviour but fast recovery, vulnerable to
EMP and hacking, precision weapons that ignore armour. *Natural counter: the
agent's armour.*

### 11.2 Guard hierarchy
| Rank | Capability | Threatens |
|---|---|---|
| **Recruit** | Basic cone, normal hearing, no radio | The careless agent |
| **Standard** | Normal cone, patrol route, whistle | Whoever underestimates the flank |
| **Veteran** | Wider cone, peripheral sweeps, partial trail reading | Whoever repeats predictable routes |
| **Lieutenant** | Radio (exact position to everyone), full trail reading, shadow-based route prediction, check-in protocol | Whoever doesn't cut communications first |
| **Captain** | Everything above + immune to smoke, sees through disguises, coordinates subordinate positioning, changes routes on suspicion | Whoever relies on a single trick |
| **Rival Agent** (boss; in the campaign, the Confessor and Hedge: 2026-11-10) | A complete mirror of the player: gadgets, cover changes, retreats and regroups, has HP and armour, heals between encounters | Whoever doesn't adapt |

**Rank names per faction (2026-10-22, English canon; civil ranks, never military; localised per country later):**

| Tier | FID | Calm Waters Security | Bunsen Burners MC | The Corporation |
|---|---|---|---|---|
| Recruit | Cadet | Contractor | Hang-around | Staffer |
| Standard | Agent | Operator | Prospect | Operative |
| Veteran | Senior Agent | Senior Operator | Patch | Senior Operative |
| Lieutenant | Inspector | Team Leader | Road Captain | Case Manager |
| Captain | Chief Inspector | Site Commander | Sergeant-at-Arms | Head of Security |
| Leader / successor | Commissioner / Deputy Commissioner | Commander / Head of Operations | President / Vice President | CEO / Bloc leader |

The Agent's own rank is **Inspector**.

**Field officers (Director, 2026-10-23):** Lieutenant and above lead the soldiers in ordinary missions and wear an **overcoat** in their faction's
colours and symbol (§2.1); the sub-leaders are the most senior field officers, with distinctions. This is the uniform the Agent can steal,
find or earn, and that the LED coat imitates (§2.2, §10.5). **Officers are also the ones who see through it:** in the GU next to an officer,
as at a checkpoint, the Agent is recognised whatever coat he wears (Director, 2026-10-23; §2.2, ACCESS).
Below them the factions vary freely: henchmen, super-henchmen and sub-henchmen of any look, as long as they stay complementary and of
equivalent power across the four factions.

**The officers' body, the enemies' weapons (Director, 2026-11-18, opening `ENEMIES_MASTER_PLAN`):** every field officer has the Agent's
body (male / female) and the coat, and every other piece of his own, so the Agent and his colleagues are one class with essentially
different looks (`ENEMIES` §6). **Each enemy has ONE main weapon type plus a few secondary ones,** and carries the main one in sight: in
the hand, slung, or held casually (about three ways). Which weapon per faction, rank and unit is GAMEPLAY-01's; the models are `ENEMIES`
§5a's and `ITEMS_MASTER_PLAN`'s, the poses `MOVEMENT_MASTER_PLAN` §11.6 step 11.

### 11.3 The five point/counterpoint techniques
Every agent power gets an enemy mirror (the Phoenix Point lesson). *(2026-10-22: the "Introduced by" column names the older roster and its fixed
chapter order; with four routes a counter is introduced by lap POSITION, not by faction, and §11.4's telegraph rule counts positions too.)*

| # | Agent power | Enemy counter | Introduced by |
|---|---|---|---|
| 1 | Thermal vision | Thermal insulation suit | Agency, ch. 3 |
| 2 | Suppressed pistol | Suppressor detector | Militia, ch. 2 |
| 3 | Sedative dart | Injectable antidote / respirator | Corporation, ch. 4 |
| 4 | Radio scrambler | Alternate frequency / analogue comms | Agency + Militia |
| 5 | Full cover | Two-guard coordinated flanking | Militia |

### 11.4 Telegraphing — the fairness rule
```
Chapter N:   the agent unlocks the smoke bomb
Chapter N+1: guards with a visible MASK appear in sprites — seen, not fought
Chapter N+2: first real encounter with a masked guard — already understood
```
**The player is never surprised by a mechanic they have never seen.** Hard,
never unfair.

### 11.5 Named rivals — a pool of sub-enemies (CONSIDERED, Director 2026-10-22; nothing ratified)
*(Director: "um pool de sub-inimigos" and a system like Shadow of Mordor / War's nemesis, "não precisa ser exatamente igual, mas bosses difíceis
dão essa sensação de prazer em vencer. Considerar.")*

⚠️ **A patent stands in the way of a copy.** Warner Bros. holds US 10,926,179, *"Nemesis characters, nemesis forts, social vendettas and followers
in computer games"* (granted 2021; reported to run to 2036-08-11, if its fees are paid). Its claim 1, as law-firm coverage summarises it, is broad: a
player avatar and an NPC whose parameters change with their interactions. **Before any design goes past this note: an IP lawyer's opinion,** and the
system grows from this document's own rules, never from Mordor's structure or its name.

What the canon already holds to grow it from (Claude, proposed):
- **The pool sits under §11.2's ranks.** Each faction has named Lieutenants and Captains; the four successors of §2.7 are the campaign's authored
  tip of it. In Freelance the pool is procedural and endless (§1, §19 Rule 3): names and motives from the narrative layer (§2.5, Rule 2), looks
  from the cosmetics pieces and palettes (`COSMETICS` §8: one skeleton, so variety is cheap).
- **A rival's memory is §11.3's counterpoint, personalised.** The rival who lost to smoke comes back with a respirator; the one beaten by a
  suppressed pistol carries a suppressor detector. The counters are already designed; they now belong to one named enemy, and §11.4 still
  applies (the player sees the new gear before it matters).
- **A rival's weakness is information.** His traits are hidden and learned through intel (the Informant, §15; documents; eavesdropping), the
  game's primary resource (§1).
- **Non-lethal feeds it.** A rival knocked out survives and comes back; a rival killed is replaced by his successor (§2.7). It meets the violence
  rule (§2.6): the pacifist's enemies return, the killer's are replaced.
- **Cost:** persistent per-character state across missions (the save model is checkpoint-scoped today), barks as localised text over an unintelligible voice (§2.3),
  portraits in the variable panel (§19 Rule 6).

### 11.6 Specialists — the authors of technology — `DESIGNED` (Director, 2026-10-23; the roster is Claude's proposal)

**The rule (Director):** each faction gets about three more unique members. **Each unique enemy is the AUTHOR of one attack, technology or
skill;** the first confrontation puts that element on the Agent's radar, and contact with it unlocks the chance to acquire it for himself.
Enemies and the Agent evolve together, as in Phoenix Point's research tree (or StarCraft's). Since lap 1's chapters are played on the
investigated faction's turf (§2.2), a route meets the specialists in its own order, so each route grows its arsenal in a different order.

**Constraints (Claude, from the canon):**
- **No unlock needs a kill:** seeing it used, surviving it, or knocking its author out and searching him all count; otherwise the
  tree pushes the player toward the sad ending (§2.6).
- **The kamikaze drone is never an unlock:** it is the murder weapon and the club's signature (§2.6). The Militia's drone is a scout.
- **No acid weapon:** the flood was acid, and the tragedy is never played light (§2.6). The club's chemist works in gas and sedatives.
- **The specialists are authored, fixed characters:** the evolution is the FACTION's (its tech tree), never a memory per NPC, which keeps the
  design clear of US 10,926,179 (§11.5) until an IP opinion.
- **Telegraphed** (§11.4): a specialist is seen before he matters, and his element is shown before it bites.
- **A class's non-lethal option exists from the start** (§10.0); unlocks add, never replace.

**The template (Claude, proposed): the same three roles in every faction, so the power stays equivalent and the flavour differs.** EYE =
finds the Agent a new way; HAND = attacks a new way; WALL = closes routes. The names follow each faction's joke (§2.7).

| Faction | EYE | HAND | WALL |
|---|---|---|---|
| **FID** (burial names) | **Cairn**, the K9 handler (a cairn terrier, and a burial mound) → trail reading | **Pyre**, the taser officer → a taser (non-lethal) | **Vault**, the dispatcher: radio check-ins, roadblocks → radio spoof |
| **Calm Waters** (action-figure names) | **Ace Skyler**, the drone pilot → a scout drone | **Rex Hawke**, the marksman → a suppressed rifle | **Chip Voltz**, sensors, laser tripwires → an EMP charge |
| **Bunsen Burners** (churchly road names) | **Vespers**, the lookout with fireworks → a firework lure | **Censer**, the chemist: gas and sedatives → **a dart launcher** | **Sexton**, booby traps on the routes → a tripwire flash |
| **Corporation** (finance puns) | **Ledger**, the hacker of cameras and phones → camera loops | **Hedge**, the envoy in the LED prototype → a shadow generator (seen); **the LED coat** in lap 2 (§10.5) | **Escrow**, the fixer → bribery as an inside access (§2.2) |

*(Synced to §15's tree on 2026-10-24: Cairn, Rex, Chip, Censer, Sexton and Hedge's L1 nodes follow the tree; breaching charges moved to L3.)*

This template also answers §11.1's missing fourth counter: every faction meets the Agent on the same three axes. **Hedge is the
Corporation's envoy who watches the Agent across maps** (glints of his LEDs as easter eggs) and gives up the LED coat in lap 2 (§10.5).

**Faction stores, gated by ACCESS (Director, 2026-10-23).** More gadgets come from the police's EVIDENCE ROOM and from the Militia: a
high-tech weapon, and possibly super-silent shoes. With a faction's access the Agent draws from its store; without it, the store is an
infiltration target. The specific items and the two other stores (for an equal power per faction) are Claude's proposal.

| Faction | Store | Items |
|---|---|---|
| FID | the **evidence room** at the police station (seized gear) | lockpicks (silent doors); a suppressor for the common pistol; **zip ties**, so a knocked-out guard stays down (the non-lethal path's partner); a phone cloner (a guard's phone shows his rounds). After the badge is lost, it takes Barrow's forged pass or an infiltration |
| Calm Waters | the **armoury** at GRUB DRILL's complex | a **pulse carbine**, a high-tech weapon that stuns at range (non-lethal); **silent boots** with acoustic soles: walking and running make less noise (§5) |
| Bunsen Burners | the **lab** and the chop shop | the cook's recipes: darts, smoke ("Choirboy"'s sub-mission, §2.7) |
| Corporation | the **R&D floor** | prototypes: camera-loop rigs, and the LED coat's later upgrades |

The items sit in §10's classes: the pulse carbine and the suppressor in the weapon class (§10.2), the silent boots in the armour class
(§10.1), the rest as gadgets (§10.4).

### 11.7 Who introduces each node, and who fields its counter — `DESIGNED` (Director, 2026-10-24; Claude's proposal ratified)

Diagram: `DIAGRAMS/ELENCO_ARVORE.png` (generator `tools/asset_generation/tech_tree_cast_poster.py`; its data mirrors §15 and this section).

- **L1 (lap 1):** the twelve specialists above, fixed authored characters.
- **L2 (lap 2):** each store has a named KEEPER, seen in lap 1 before he matters (§11.4): **Urn**, the FID evidence clerk (one more burial
  name); **Tank Mercer**, Calm Waters' quartermaster (an action figure); **Tithe**, the Bunsen Burners' chop-shop mechanic (she takes her cut;
  gas and smoke come from Censer's lab recipe); **Margin**, head of the Corporation's R&D floor. The LED coat stays Hedge's.
- **L3 (Freelance):** a Captain of each faction fields the prototype; the Agent knocks him out and takes the SAMPLE, and **Zest** researches
  it: a fence and engineer outside the factions, met in the neutral missions between the laps (one more orange, like Pith & Peel).
- **Unlock never needs a kill** (§11.6): see it used, survive it, or knock the author out and search them.
- **Genders (Claude, under the Director's delegation, 2026-10-24): two women per faction among its four named people, spread over the
  roles:** FID **Pyre** (HAND) and **Vault** (WALL); Calm Waters **Ace Skyler** (EYE) and **Tank Mercer** (keeper); Bunsen Burners **Censer**
  (HAND) and **Tithe** (keeper); Corporation **Ledger** (EYE) and **Escrow** (WALL). **Zest** is a woman too. The others are men.
- **Counters: twelve enemy UNITS, one per faction and lane, each with three gear stages** (one per tree level):

| Faction | EYE unit (stages) | HAND unit (stages) | WALL unit (stages) |
|---|---|---|---|
| FID | Forensic tech: decoy trails · patrols re-rolled · analysis jammer | Riot officer: insulated vest · suppressor detector · ear protection | Radio sergeant: analogue comms · checks the downed · foot runners |
| Calm Waters | Counter-drone crew: anti-drone gun · insulation suit · lead-lined rooms | Spotter + heavy: counter-sniper · insulated armour · reflective plating | Hardened tech: hardened electronics · pressure plates · heavy pairs |
| Bunsen Burners | Sentry: ignores lone noise · still sentries · informant hunts | Gas-mask cook: antidote · respirator · foam crew | Road crew: doorways swept · roadblocks, spikes · reinforced doors |
| Corporation | Feed monitor: checks feeds · shielded rooms · multi-spectrum camo | Floodlight team: flares, floodlights · high-watch zones · heavy plating | Compliance officer: incorruptible captain · checkpoint check · keypad + guard |

- **Who fields a counter first:** the AUTHOR's faction (it knows its own tech's weakness); the others adopt it one stage later, the Agent's
  most-used technique first; always telegraphed (§11.4); a counter weakens, never nullifies.
- **Models:** the units are slot pieces on each faction's guard base (one skeleton), not 36 characters. New named cast: Urn, Tank Mercer,
  Tithe, Margin, Zest — registry checks before launch, like every name (§2.7).

---

## 12. Guard AI depth — `PARTIAL`

*Built portion: [`systems/AI_MASTER_PLAN.md`](systems/AI_MASTER_PLAN.md) is
the arbiter. The layered model below is design only — see §20.*

### 12.1 Three independent state layers
1. **Physical status** — `ALIVE / UNCONSCIOUS / STUNNED / DEAD` (later:
   poisoned, burning, injured, frozen). **Layer 1 suspends layer 3 entirely**
   — a stunned guard does not process its FSM at all.
2. **Loyalty** — `NORMAL / BRIBED / CONTROLLED / CONVERTED / ALLY`. Modifies
   detection gain: a bribed guard has gain 0 toward the agent but still
   processes every other stimulus normally.
3. **Operational state** — the FSM proper: `RELAXED, PATROLLING, TENSE,
   ALERT, SEARCHING, CHASING, REPOSITIONING, ATTACKING, FLEEING,
   CALLING_ALARM`.

### 12.2 GuardKnowledge — distributed information, no blackboard
**Each guard owns its own knowledge object. There is no global blackboard.**
Information moves only through explicit communication events. *This is what
makes information warfare a mechanic rather than a theme* (§19 Rule 5, and
the Information Asymmetry pillar).

Each object carries `last_known_tile`, a broader `last_known_area` (used when
the guard only *heard* something), `knowledge_age`, a `confidence` of
`NONE / INFERRED / HEARD / SEEN`, and the `source_guard_id` that told it.

- **Merge only upgrades confidence, never downgrades it** — being told
  something vague cannot erase what you saw.
- **Confidence decays with age:** SEEN → HEARD after 3 turns without update,
  HEARD → INFERRED after 5 more.

### 12.3 Dual-cone FOV
- **Primary** — frontal, `fov_degrees` (default 90°), 8 tiles, the §4.1
  distance curve.
- **Peripheral** — 180°, only 2 tiles, base chance 0.08, and it **triggers
  only if the agent moved on their last turn**. Movement in the corner of the
  eye, nothing else.

### 12.4 Sweep pattern for SEARCHING
A searching guard reaching `last_known_tile` runs a **deterministic clockwise
spiral** (centre, N, NE, E, SE, S, SW, W, NW; 1-tile radius, then 2), pathing
to each point and skipping impassable tiles — **never a random wander**.
Spotting the agent mid-sweep transitions straight to CHASING. Determinism
here is what lets the player learn to predict a search.

### 12.5 Unactivated guards
A guard that has never been activated is **not shown to the player** — the
camera does not follow it. It emits a FOOTSTEP noise event (amplitude 1) with
10% chance per turn, rendered as a **sound wave pointing toward the source**,
visible from the agent's position if in range. **The player infers where an
unseen guard is without being shown it.** Such a guard still perceives
normally; crossing detection 0.3 reveals it and puts it in TENSE.

### 12.6 Delayed activation — the 1-turn reaction window
When a guard first becomes aware (detection crosses 0.3, or it receives a
noise report), **its state change is queued with a 1-turn delay**. This gives
the agent a reaction window and prevents instantly punishing transitions.

### 12.7 Guard profiles
Guard types are a `GuardProfile` resource, never subclasses: `fov_degrees`,
`peripheral_fov`, `detection_gain_multiplier`, `decay_rate_multiplier`,
`patrol_speed`, `max_search_turns`, `has_radio`, `will_flee_to_alarm`,
`will_whistle`, `courage_threshold`.

| Profile | FOV | Gain | Decay | Radio | Notes |
|---|---|---|---|---|---|
| Rookie | 70° | 0.7× | 1.5× | No | Early levels |
| Standard | 90° | 1.0× | 1.0× | No | Default |
| Veteran | 110° | 1.3× | 0.7× | No | Harder levels |
| Commander | 90° | 1.2× | 0.8× | Yes | Broadcasts on detection |
| Civilian | 60° | 0.5× | 2.0× | No | Flees immediately, trips the alarm |

---

## 13. Enemy communication — `PARTIAL`

*Whistle and radio ship as signals; the alarm panel does not.*

**Whistle (local)** — range 2 AP in tiles, attenuated by walls. The hearer
gains the agent's approximate position. 2-turn cooldown per guard. Visual: a
directional sound wave pointing at the agent.

**Radio (global, Lieutenant and above)** — transmits the agent's *exact*
position to every radio-carrying guard, no distance limit. **The radio emits
audible noise before transmitting, giving the agent one turn to react.**
3-turn cooldown. Automatic check-in every 5 turns; a guard who does not answer
gets investigated.

**Wall alarm** — an interactable object in the scene. A fleeing guard paths to
the nearest panel; activating costs a full turn (1 AP move + 1 AP action),
**so the agent can intercept and take the guard down before it resolves**.
Activation pushes every guard in the scene to maximum alert. The agent can
disable panels pre-emptively (1 AP, adjacent).

---

## 14. Map and mission structure — `PARTIAL`

### 14.1 Segment structure (locked)
- Map: a **3×3 grid of 18×36 tile segments**.
- Playable interior: 7×25 tiles per segment.
- Access points: 1 main + 1 secondary (locked) + 1 secret per active edge.
- **Full AP reset on entering a new segment.**
- A 2-tile safe zone on the entry edge, guaranteed encounter-free.

### 14.2 Mission structure
Each mission is a floor with an entrance, objectives and an exit. **Every room
carries at least one of:** enemy encounter, stealth puzzle, objective, reward
cache, traversal restriction, narrative event.

Objectives: reach a terminal · neutralise a guard · pass undetected · recover
an item · escort or rescue · sabotage a system · survive an ambush.

**Every mission is a way of infiltrating (Director, 2026-10-22):** gathering
evidence, talking to people, planting bugs, acting on the world (opening a
sluice gate, draining a tank). The official missions and the investigations
alike (§2.2). *(Claude: the liquids engine already re-reads a body's walls when
the world changes (`FluidContainer`, M6), so a gate opened or a tank breached
can move water; no interactable for it exists yet.)*

### 14.3 The MVP — three focused chapters
> ⚠️ **2026-10-22: written for the older three-faction, three-chapter campaign.** The campaign is now four factions in two laps (§2.2, §2.6), played
> from four starting factions (four routes, §15), so each faction's chapter must teach its mechanic without depending on the others', and difficulty
> scales by the chapter's POSITION in the lap, not by its faction. **Routes per style (Director, 2026-10-22):** the class difference matters most at
> the START of the campaign, where having or lacking a power makes the player adopt a different style through the SAME scenarios, so every mission needs
> a stealth route, a brawl route and so on, possibly one per segment of the 3×3 grid (§14.1). The kit / enemy / lesson ladder below is still the intent
> per faction; its re-mapping to four factions is open (§18).

| Chapter | Setting | Agent kit | Enemies | Mechanic taught | Lesson |
|---|---|---|---|---|---|
| **1 — The Agency** | Corporate HQ | Civilian clothes, knife, normal vision, 1 gadget | Recruit, radio guard, simple camera | Vision cones + shadows | Understand detection |
| **2 — The Militia** | Industrial site | Light vest, suppressed pistol, binoculars, 2 gadgets | Armoured guard, paired patrol, lieutenant | Noise + cover | Silence has a cost; confrontation has rules |
| **3 — The Corporation** | Laboratory | Modular armour, shock weapon, night vision, 2 gadgets | Drone, AI camera, high-tech guard | Electronics + automation | No solution is universal |

### 14.4 The same places over time — the aftermath (Director, 2026-10-22)
After the police station the campaign plays in the devastated region (§2.2, THE AFTERMATH): the rescue heard of more than seen (police vehicles,
cordons, hoardings, closed zones), the rest of the town held by the factions for lack of authorities, looters, the curfew, the acid on the ground.
**The campaign's places come back as time passes, with small modifications that change their look and their play** (Deus Ex's revisited hubs),
and the restored town of the cemetery finale is the last state of the same place.

- **The time states are AUTHORED and belong to the campaign only (Director).** Each is a hand-made map. In Freelance the same places, though
  similar, are played at any time and in any order.
- **What changes during a mission is the engine's (Director):** a fire lit, a pane broken, lights switched on or off (built: destruction, fire,
  glass; runtime light switching for fire, `LightingController.rebuild_tactical()`). ⚠️ **A nightfall is not built:** no time-of-day or ambient
  change exists in the code (searched 2026-10-22); it belongs to the light milestone (`VOXEL_LIGHT_MASTER_PLAN` §LE, the light engine parked
  2026-10-18 until that milestone).
- *(Superseded 2026-10-22: Claude's "public bodies' uniforms as disguises" and "the rescue is never a battlefield": the rescue is scenery, not
  play; and the "same map over time" engine mechanism: the time states are authored maps.)*

---

## 15. Progression — `DESIGNED`

**Four characters, one per BACKGROUND — the classes (Director, 2026-10-22;
revised 2026-10-23).** A player has at most four characters, like Diablo's
separate classes. Each is an instance of the Agent, always an FID inspector by
trade; **the class is the past he states in the deposition** (§2.2): where he
grew up and what he can do. That past gives him unique abilities and the
equipment he can operate, and it is what the rankings show:

| Background | Faction in the rankings and the league | His handler (§2.7) |
|---|---|---|
| A policeman all his life | the FID | Irene Barrow |
| A former member of a motorcycle club | the Bunsen Burners MC | "Choirboy" |
| An army veteran | Calm Waters Security (it hires veterans) | Duke Hardcastle |
| A former private security guard | the Corporation (its private agents) | Evelyn Marsh |

*(The mapping and the handlers are Claude's, under the Director's delegation.)* The character plays the campaign from his faction's start
of the circle (four story routes); his faction never changes. **Being approached by that faction grants no access** (§2.2): every
character starts with the police's common facilities only, and the background's faction is earned like the others. Each character levels on
its own, by the player's dedication, and carries its own ending and tattoo (§2.2). The detailed kits are gameplay work still to do (§18).
- **A class restricts some abilities and equipment early.** That is the replay
  value: the same player replays the campaign from another background to play it
  another way. The START of the campaign is where it matters most (§14.3:
  routes per style through the same scenarios).
- **The endgame converges:** a mature character has unlocked every technology
  in the game; what stays his are a few special abilities or pieces of
  equipment unique to his faction.
- **Equivalent power, different style:** any class plays any mission against
  any faction, and the mission is completed either way, by stealth or by
  shooting; tired of the sniper, the player picks up the melee one.
- **Open:** the four kits (which abilities and equipment each class lacks or
  owns: §10 was written for one Agent); whether a second, third and fourth
  character replays the whole campaign; how this meets §11.1's counters.
  **Constraint (ratified 2026-10-22, §2.6):** every kit holds a non-lethal option from
  the start, since the campaign's ending turns on the run's violence.

*(Superseded 2026-10-21/22: the Elite prologue, whose temporary senior loadout
previewed the destination; the game opens at home, §2.2.)* The mature powers
must expand tactical possibility rather than turn the final game into a solved
map.

**Item sources:** the threats he meets (each specialist's technology becomes acquirable once he has met it,
§11.6), chests on the map, NPC vendors, mission rewards, and
[future] a TF2-style player market.

**Neutral missions (Director, 2026-10-23; §2.2, BETWEEN THE LAPS):** between the laps, missions in the manner of Freelance let the player
raise a skill he is weak in or get better equipment; each kind of objective pays its own dividends.

**The tech and skill tree (Director, 2026-10-23: structure ratified, "podemos fechar assim").** Diagram:
`DIAGRAMS/ARVORE_TECNOLOGICA.png` (who introduces each node and the counter units: §11.7, `DIAGRAMS/ELENCO_ARVORE.png`) (generator `tools/asset_generation/tech_tree_poster.py`, whose node data mirrors this list). It
REDISTRIBUTES §10's catalogue (and the 2026-10-23 additions) by faction and author; it is not a parallel system.

**Structure:**
- Per faction, THREE BRANCHES: EYE (detect, giving goggle modules and intel), HAND (the faction's threat, giving weapons) and WALL (control,
  giving gadgets and armour).
- THREE LEVELS:
  - L1, lap 1: the specialist met on that turf (§11.6);
  - L2, lap 2: the faction's store with access, or the envoy;
  - L3, Freelance: research; the endgame converges.
- Each node carries its author, its §10 class, lethal or not, and its enemy counter.
- **Unlocking** means meeting the author: seeing the technique used, surviving it, or knocking its author out and searching him. Never a kill.
  The stores need access.
- **§10.3's visors become GOGGLE MODULES** (2026-10-26, `ACTOR` D83; it said mask modules): the goggles arrive with night vision (Claude's reading, carried over from the mask), and their other modes are nodes, including D71's thermal and X-ray. Where and when the goggles come: open (the Director: possibly the Militia).

| Faction | EYE (L1 → L2 → L3) | HAND (L1 → L2 → L3) | WALL (L1 → L2 → L3) |
|---|---|---|---|
| FID | trail reading (Cairn) → predictive (evidence room) → tactical analysis | taser (Pyre) → suppressor (evidence room, lethal) → sonic weapon | radio spoof (Vault) → lockpicks + zip ties (evidence room) → radio scrambler |
| Calm Waters | scout drone (Ace Skyler) → thermal (armoury) → X-ray | suppressed rifle (Rex Hawke, lethal) → pulse carbine (armoury) → laser (lethal) | EMP charge (Chip Voltz) → silent boots + vest (armoury) → exoskeleton |
| Bunsen Burners | firework lure (Vespers) → motion vision (chop shop) → street eyes (lookouts) | dart launcher (Censer) → gas + smoke (lab; also "Choirboy"'s sub-mission) → incendiary (lethal) | tripwire flash (Sexton) → getaway bike (chop shop) → breaching charge (lethal) |
| Corporation | camera loop (Ledger) → WiFi vision (R&D floor) → spectral | shadow generator (Hedge, seen) → LED coat (Hedge, lap 2; §10.1's adaptive skin) → plasma (lethal) | bribe (Escrow) → forged credentials (Escrow / R&D) → master keycard |

**The enemy side (Phoenix Point):**
- Every node has a counter, shown on the diagram: insulated vests against the taser, respirators against the darts, analogue comms against the
  radio spoof, highly watched zones against the LED coat, and the rest. §11.3's five pairs are among them.
- The factions field a counter in the NEXT stage, the Agent's most-used technique first, always telegraphed (§11.4).
- A counter weakens a technique, never nullifies it.

**Every character shares:** the start kit (§10.0) → the hat-mask (official work; concealment only) → the GOGGLES (`ACTOR` D83; when and from whom: open) → the pack battery (an upgrade; when: open) → the LED coat
(lap 2).

**Backgrounds** (§2.2): the player picks ONE of his own faction's three L1 nodes at the deposition (he knows that world; it offsets his own
chapter coming last in lap 1; the balance pass below), plus one passive and one active ability:

| Background | Passive | Active |
|---|---|---|
| Lifelong policeman (FID) | Procedure: sees each radio guard's check-in countdown | Interrogate: a knocked-out guard gives one piece of intel |
| Army veteran (Calm Waters) | Discipline: armour's stealth penalty one step lower | Suppressing fire: pins a guard in cover for a turn, no hit |
| Former biker (Bunsen Burners) | Road sense: +1 GU sprinting on open ground | Improvise: one smoke or flash per mission, from scrap |
| Former private security (Corporation) | Systems: sees camera cones and blind spots | Keycard spoof: opens one electronic door per mission |

**Balance pass (Claude, 2026-10-23; ADOPTED by the Director the same day; the numbers wait for playtests).**

*Too strong:*
- **Forged credentials** grant ACCESS, the core progression, so unbounded they skip it. Rule: one faction for one mission, bought, and
  checkpoints can verify them (their counter).
- **The comms stack** (radio spoof + scrambler + camera loop + EMP) could silence a whole map and empty the CAUGHT rule. Rule: each keeps
  §10.4's charges, and reinforcements also come by noise and sight, never by radio alone.
- **The getaway bike** (2026-10-24: the Agent's OWN motorcycle, §2.6, reworked at the chop shop) could make every escape trivial. Rule: an EXTRACTION, not a teleport: it waits only at marked points or segment
  exits, it is loud (alert up), and roadblocks stop it.
- **The shadow generator** is a tier-6 gadget (§10.4) at L1, and shadow is the core of stealth. Rule: L1 is one charge for two turns, and
  §10.4's full version comes at L3.
- **The exoskeleton** has no stealth penalty (§10.1: powered). Rule: it draws on the pack battery, competing with the goggles and the LED coat.
- **Interrogate and the bribe** become universal keys if unlimited. Rule: actives have charges per mission, captains cannot be bought,
  and a bribed guard may talk later.

*Too weak:*
- **Trail reading** overlaps "predictive". Rule: it shows the Agent HIS OWN trail as the guards read it (§4.7, evidence detection), so he
  can break it, which pairs with the dogs.
- **The firework lure** overlaps the start kit's stones. Rule: it pulls every guard in a radius, at the cost of a step of alert.
- **The veteran's Discipline** is empty early, when he has no armour. Rule: it also covers the pack's noise.

*Start parity:*
- With every own-L1 node open, the biker starts with silent ranged knockouts (the darts) while the private-security character starts with no
  attack at all. Rule: at the deposition, the player picks ONE of his faction's three L1 nodes, and the other two are met as usual. That
  adds a real choice at creation and evens the start.

**What the levels must offer (Claude; adopted 2026-10-23; feeds `MAP_MASTER_PLAN` and the generator, §2.5):**
- **Every obstacle is solvable by the start kit or by at least two branches**, as the canon's multiple-solutions rule asks. Deliberately
  impossible rooms (below) gate only optional rewards behind one technique.
- **The official work and the first chapter** are solvable with the start kit alone: shadows, stones, chokeholds, open doors, few cameras,
  lone guards, no radio guards yet (radio comes at Lieutenant, §11.2).
- **Each lap-1 chapter brings its faction's systems**, met first in a safe spot (§11.4):
  - the FID: dogs, check-ins, checkpoints;
  - Calm Waters: drones, sensors, snipers, armoured pairs;
  - the Bunsen Burners: firework lookouts, traps, chemical labs, bikes on the routes;
  - the Corporation: camera nets, electronic doors, agents in the shadows.
- **Lap 2 and Freelance layer the systems** in multi-faction segments, with the counters in the field and highly watched zones.
- **Maps carry AFFORDANCE TAGS**, so a technique always has a target and the generator can place them. Data, in the map's `layout` section
  (`CAPTURE_RAILS` already gives it POIs and regions):
  - power points (battery recharge) and the faction stores;
  - throwable restock points and scenery distractions, powered or not (§5.4);
  - grapple ANCHORS (traversal pairs) and PERCHES (§10.0);
  - highly watched zones (no uniform, no LED coat) and checkpoints;
  - locked and electronic doors, camera nets, radio relays;
  - dark zones (the goggles' eye-glow trade-off) and thin walls (thermal, X-ray);
  - open ground (the bike, Road sense) and extraction points.

**The Informant — a guaranteed NPC.** A map may contain a contact
embedded in the location. Reaching their tile (1 AP) **before being detected**
buys exactly one piece of intel: the primary objective's exact position, one
specific guard's patrol route (overlay, 5 turns), or the nearest secret
passage.

**Deliberately impossible rooms.** Some rooms are visually accessible and
mechanically impossible without a specific skill — a radio guard in a room
with no cover at all cannot be handled without signal interference. **The map
shows these clearly, tempting the player and punishing the unprepared.**
Veterans recognise and route around them; beginners learn through pain.

**Infinite escalation (the Diablo cycle).** Each cycle: enemies gain HP,
damage and detection; the agent can equip higher tiers; new enemy types
appear; generated maps grow larger; contracts pay more. The tenth-shot rule
holds, proportional to the new ceiling.

---

## 16. Monetisation — `DESIGNED`

**Company identity: user-friendly before money-friendly.** The free/offline
game must be enjoyable because of challenge and difficulty, not because an
artificial barrier is sold back to the player. Revenue may accelerate progress,
extend a failed run or sell expression. It may not make content permanently
unavailable to a non-payer, fabricate urgency, punish a missed streak, sell
paid random rewards, or make an online service necessary to enjoy the core
game.

**Audience — 16+ (Director, 2026-10-22: "O jogo assume 16 anos").** The §2.6
narrative (a policeman who causes a mass-casualty disaster, drug production,
dumped bodies, militias, a child's death) targets the **16 bracket** (ClassInd
16, PEGI 16; the US ESRB has no 16, so there it is likely M, 17+). Each store's
questionnaire (IARC on Google Play) decides the final rating per region. To
stay at 16: violence without gratuitous gore, the child's death off-screen
(the opening already gives it by phone), drugs never glamorised, no sexual
content; anything beyond pushes the game to 18 and is out of scope. **Players
of 16 and 17 are still minors**, which shapes every social and data rule below.

**Access model — free-to-play, not a premium campaign.** The same curated
campaign and Freelance mode are eventually available to every player. There is
no premium campaign in the initial model. Paying players skip some progression
steps and reach senior powers sooner; free players can acquire the same things
through play. The early/shareware portion is deliberately generous enough that
the progression difference is barely felt while the player learns the game.

| Type | Ratified implementation |
|---|---|
| Permanent progression boost | A low-priced permanent **2× multiplier on every currency captured during gameplay**. The 1× player can earn the same purchases in twice the play; the economy is designed around that transparent proportion. Exact prices and pacing require real progression data. |
| Continue | Initially **one** explicitly optional rewarded ad after mission death. It exists only after conventional options are exhausted and lets the player play a little longer; number of continues and exact restore point remain tunable. |
| Offline death | Normal defeat animation and reload wait. The loss carries consequence without requiring connectivity or payment. Exact duration is presentation tuning, not an economy gate. |
| Advertising boundary | Ads are wanted, but no automatic pre-level/post-level interstitial placement is ratified. An ad is a voluntary extra option, not the price of entering ordinary play. |
| Cosmetics | A modest initial catalog of shop-exclusive agent cosmetics. Cosmetics express identity/state but never confer the state (`ACTOR_MASTER_PLAN` D36). |
| Quality of life | Offers to premium players that make play quicker or smoother (Director, 2026-12-26). The first is the quick cloak (§8.11). Under the rule above, none of them may be something a non-payer needs. |
| Random rewards | **No purchased loot boxes, at any age rating:** a company rule (and a regulated mechanic in several countries), not a consequence of the audience. The status of play-earned random reward boxes is separate and not yet decided. |
| FOMO boundary | No punitive streaks, artificial energy, expiring paid passes, fabricated urgency or content removed merely to force a purchase. |
| Social surface (16+; defaults set by Claude on the Director's ruling of 2026-10-22, open to change) | Missions stay short and individual; players meet in a lobby, the weekly war (`COSMETICS_MASTER_PLAN` §4) and the world map (§6 there). **An age gate at account creation** (a declared birth date): under 16, the game plays offline and the online and social features stay off. **Communication at launch: presence, emotes and predefined phrases only;** free text comes later and only with moderation in place (filters, reports, human review); **no private messages between strangers**; report and block from day one. **Profiles:** nicknames (filtered), avatars and tiers, never a real name, and a city only as part of a region's aggregate. **Ads:** rewarded only (above), and no profiling-based ads to users under 18 (the EU's rule for platforms). **Purchases:** the stores' family and parental controls apply; nothing is sold through urgency (the FOMO boundary). No PvP is planned initially. **The league and the forum (Director, 2026-10-22):** many simultaneous leagues of up to 4 x 30 characters, bots shown as bots, prizes to humans only (`COSMETICS_MASTER_PLAN` §4); a rudimentary forum moderated by the community itself, through privileges earned by participation (the Stack Overflow mechanism). The forum is free text, so it ships under the free-text rule above: community moderation is the reports-and-review layer, and it still needs automatic filters and an escalation path to staff before it opens to 16-17-year-olds (Claude; `LAUNCH_MASTER_PLAN` L7). |

**This is paid acceleration, not a claim of zero paid advantage.** A paying
player reaches powers earlier; a non-paying player reaches the same powers
later. With no PvP initially, the boost advances one player's own campaign
rather than defeating another player. Future competitive surfaces must revisit
that premise explicitly instead of inheriting it by accident.

**The endless model remains the revenue model.** Players who reach Freelance
are retained players whose value grows over time, but recurring monetisation
must be earned by a healthy game before stores, seasons or markets are layered
onto it.

---

## 17. Art direction

**Current phase — placeholder.** Coloured shapes on the grid: agent = green
diamond, guard = red diamond, camera = orange triangle. *(Superseded in
practice by the voxel render system — see
[`technical/VOXEL_MASTER_PLAN/VOXEL_MASTER_PLAN.md`](technical/VOXEL_MASTER_PLAN/VOXEL_MASTER_PLAN.md)
and [`../ASSETS/ART_SPECIFICATIONS.md`](../ASSETS/ART_SPECIFICATIONS.md),
which own art authoring today.)*

**Final phase — pre-rendered 3D.** Assets modelled in Blender, rendered to 2D
sprite sheets: directional sprites (N/S/E/W) and animation frames (idle, walk,
action). **A purely visual swap — TileMap and game logic do not change.**

**Content extensibility (Director, 2026-09-30).** Objects the world is made of are **models that fill slots** (a footprint, a size box, material zones, a budget; gameplay belongs to the slot, never the model). A player may drop in their own model for a slot (a car, a bed): it is **local and cosmetic** (seen only by its player, on their device), several models of one slot can be on screen at once, and a model that does not fit simply becomes the slot's **generic**. Colour and texture come from the game's own material library, so every model shares one palette. A prop's material decides how it breaks and burns. Builds: [`PROP_PIPELINE_PLAN`](../PROMPTS/PLANNING/PROP_PIPELINE_PLAN.md), [`PROPS_TIER4_PLAN`](../PROMPTS/PLANNING/PROPS_TIER4_PLAN.md).

**Palette and visual language.** Dark, restrained backgrounds (concrete,
steel) with high-contrast colour reserved for the agent and threats.
Isometric 2.5D dimetric, portrait. **Minimal UI:** alert meter (top), AP
indicator (top), contextual menu (tap), portrait panel (side). *(2026-10-10: the
positions become regions of the 3×3 grid — controls where the thumbs are,
indicators in the others; `INTERFACE_MASTER_PLAN` Part 7.)*

---

## 18. Open design decisions

**Decided:**
- ✅ **Vision cone: asset or vector?** → **Always vector.** Dynamic per state,
  no art cost.
- ✅ **Does the agent die in one shot, or have HP?** → **3 base HP,
  proportional ceiling per tier, and the tenth shot (relative to the ceiling)
  is always fatal.**
- ✅ **Procedural generation: fixed per chapter or adaptive?** → **Fixed per
  chapter in the campaign, escalation cycles in Freelance.**
- ✅ **Items: found or bought?** → **Both** — chests, NPCs, mission rewards.
- ✅ **Does the game end?** → **No.** The campaign is prehistory (§2.2);
  Freelance is infinite.
- ✅ **Who knows the Agent is the villain?** → **The Agent knows his own act
  from the beginning (not the four factions' shares); the player does not.**
  He performs the hero throughout the campaign and is exposed at the finale by
  the reporter, who has put the pieces together (§2.2, §2.4).
- ✅ **The Agent's moral boundary** → **for money (a bet against the company)
  he attacked a dam meaning a small spill, not knowing it would kill**; with
  the four factions' failures it killed hundreds, his son among them, and his
  wife too if his own violence in the campaign drains the hospital (Director,
  2026-10-21/22; §2.6).
- ✅ **The character creation** → a police FORM before the opening (name, sex,
  race, eyes, nationality, home town = the story's city; Director, 2026-10-24),
  then the deposition at the police station, whose questions choose his PAST
  (the camera's light, Fallout 3's model); the Agent may be a woman, her spouse a husband,
  the lines adapting (Director, 2026-10-22; §2.2, §2.7).
- ✅ **Voices** → unintelligible babble by voice type and emotion, the words on
  screen, nothing dubbed (Director, 2026-10-24; §2.3).
- ✅ **The names** → the FID, The Sieve, Calm Waters Security, the Bunsen
  Burners MC, Pith & Peel Holdings, Carrion Capital; the four leaders and the
  four successors who take their posts; civil rank names per faction
  (Director, 2026-10-22; §2.7, §11.2).
- ✅ **The wife's fate** → she survives by default; a run that kills too many
  people leaves the hospital short and she dies; classes stay equivalent
  (Director, 2026-10-22; §2.6).
- ✅ **The family, the aftermath and the official work** → no baby; the flood
  is acid, not mud; after the station the commissioner (the police chief, the
  lap-2 leader) bars him from the case
  verbally (the badge goes later, in the lap-1 chapter that investigates the
  police over the pit; checkpoints then stop him) and hands him official
  missions (the power station among them) that come
  first, in the player's order, all of them infiltration; the aftermath is the
  campaign's backdrop, its time states authored maps (Director, 2026-10-22;
  §2.2, §2.6, §14.4).
- ✅ **The inciting event and the factions** → four factions around GRUB
  DRILL INC, each guilty of one failure that turned the Agent's small attack
  into a massacre and innocent of the attack itself; the player picks the
  background in the deposition, and that faction's sub-leader approaches him
  (revised 2026-10-23); two laps around a circle of
  favours (Director, 2026-10-22; §2.1, §2.2, §2.6).
- ✅ **The finale and the player's agency after the reveal** → a scene, no
  fight: at a public memorial in the cemetery the Agent lets slip what only
  the attacker could know; walking away, the reporter (a fifth element,
  innocent of the massacre) draws a gun and exposes him in the rain; a
  standoff; the player KILLS the reporter (discovered: a fugitive) or LETS
  HIM LIVE (the Agent hands him his own gun and turns his back: a fugitive
  too); in every scenario he then fakes his own death; a permanent tattoo marks the choice on that character (Director,
  2026-10-22; §2.2).
- ✅ **The Agent's endgame** → he fakes his own death in every scenario (his
  belongings and his DNA thrown into the acid of the pit; a TV report
  confirms it; the camera pulls back to him watching his wife, if she lived,
  then he disappears) and, dead to the world, goes on infiltrating and
  charging for information: Freelance (Director, 2026-10-22; §2.2).
- ✅ **The violence threshold** → the run kills, on average, more than 50% of
  the enemies (bosses excluded): the sad ending (Director, 2026-10-22; §2.6).
- ✅ **The sub-leaders and the circle per route** → the leader is hunted, the
  sub-leader speaks for the faction when the leader cannot; the own faction's
  sub-leader is the handler (Barrow on the Police route); a lap-1 chapter is
  played on the investigated faction's turf, so chapter 4 is always the own
  faction; the Agent sells to the Militia faceless; both "leak" favours get the
  same lie (a policeman killed in the flood); sub-missions are leaves, one kind
  of condition per sub-leader (Director, 2026-10-23; §2.2, §2.6, §2.7).
- ✅ **The Corporation's leader** → the CEO, Gordon Pryce: head of the
  Corporation and paymaster of the Militia on paper, of nobody in practice
  (his books are cooked: future energy sales booked as cash; the Militia is
  paid late); he buried the engineers' report and the board's bloc kept quiet;
  Evelyn Marsh is the sub-leader, Prudence Vane her counsel; he dies a
  candidate in lap 2 (Director, 2026-10-23; §2.1, §2.6, §2.7).
- ✅ **Who the player is** → up to four characters, one per BACKGROUND stated
  in the deposition (a lifelong policeman, a former biker, an army veteran, a
  former private security guard), each an instance of the Agent and an FID
  inspector by trade: four story routes, classes of equivalent power and
  different style; the background's faction is the one in the rankings
  (Director, 2026-10-22; background revised 2026-10-23; §15).
- ✅ **The dress code and access** → every faction's field officers wear
  overcoats; the Agent is an FID one in the investigators' mustard coat; he
  starts with the police's common facilities only and almost no gear (§10.0);
  the UNIFORM (easy: stolen, found, earned; passes from afar) and the ACCESS
  (a leader's trust or an inside mechanism) are separate; with access and the
  right uniform he is not bothered, in any other dress he is a target; up
  close (a checkpoint, the GU next to an officer) he is always recognised,
  and access lets him on while WANTED means arrest or death; one uniform per
  mission until the LED coat (the Corporation's secret project), which
  carries them all, on an energy budget (Director, 2026-10-23; §2.1, §2.2,
  §10.5).
- ✅ **Specialists** → about three unique enemies per faction, each the author
  of a technology the Agent can acquire after meeting it; enemies and the Agent
  evolve together (Director, 2026-10-23; the roster in §11.6 is a proposal).
- ✅ **Who takes the blame** → every sub-leader ends believing the Agent
  innocent; the leaked Graves–"Deacon" deal carries it, built from lap 1's
  favours and the Agent's own lie (Claude, under the Director's delegation,
  2026-10-23; §2.2). **The police from inside** → Graves runs him off the
  books in every route; Barrow runs him too on the policeman's background;
  neither knows of the other (same delegation; §2.2).
- ✅ **The tech and skill tree** → three branches (EYE / HAND / WALL) x three levels (lap 1 specialist, lap 2 store or envoy, Freelance
  research) per faction, redistributing §10's catalogue by author; every node has an enemy counter; §10.3's visors become mask modules (goggle modules since 2026-10-26, `ACTOR` D83);
  backgrounds pick one of their own L1 nodes at the deposition and add a passive and an active; Claude's balance pass and level
  affordances adopted (Director, 2026-10-23; §15, `DIAGRAMS/ARVORE_TECNOLOGICA.png`).
- ✅ **The start kit grows** → an alarm clock (one per mission, set for N turns, draws several guards; later a battery radio-clock with
  sirens, shots and screams), a spray can for cameras, and chloroform for the heavies (fragile, volatile, one bottle, found in the world)
  (Director, 2026-10-23; §10.0).
- ✅ **Distractions** → throwing a stone and running is the bread and butter; a limited stack of throwables, restocked in the world or
  swapped for baseballs, glasses or cans; distractions in the scenery itself (Dishonored); a universal remote that switches TVs on and off;
  the alarm clock may be fetched back, under the confiscation and suspicion rule (Director, 2026-10-23; §5.4, §10.0).
- ✅ **The rope and hook, in two stages** → a short rope in the start kit for traversals between authored anchors (over a wall, a
  channel, acid; an evasion), then perches like Batman Arkham's predator, with their counters; still one playable plane. **The start kit is
  the attack's gear**, a fair-reveal clue (Director, 2026-10-23; §10.0, §2.4).
- ✅ **Caught, masked, alert** → caught breaking conduct, he is WANTED in that
  scenario and must silence the witnesses (killing, a knockout or a dart) and
  escape; the objective may wait, but the alert rises and the mission stays
  open; a death or an arrest is game over, back to the map to repeat the
  mission or pick another. Seen masked, he is taken for the
  club's assassin still alive, which deflects suspicion. Highly watched zones
  accept no uniform and no LED coat, only hiding. The LED coat comes from the
  Corporation's envoy who has been watching him, with glints as easter eggs
  in earlier maps. The failure screen tells the fate by faction. Faction stores: the police's evidence room, and the
  Militia's high-tech weapon and silent boots. A death or an arrest is game
  over: back to the map, to repeat the mission or choose another. Neutral
  missions between the laps, in the manner of Freelance, raise weak skills
  and buy gear, their objectives paying dividends, and their kills count in
  the violence average, so playing them clean is a valid redemption
  (Director, 2026-10-23; §2.2,
  §10.5, §11.6).
- ✅ **The plot pass of 2026-10-23** (Director, on Claude's recommendations):
  the truth stays buried even if the reporter lives and publishes (a
  conspiracy theory against the truce and the faked death, §2.2); the puts
  paid into Pith & Peel's account in the dead colleague's name, untouchable
  for the living Agent, a second motive for the faked death (§2.6); he starts
  in an ordinary fedora and takes the hat-mask early, from the club's hired
  assassin at an official-work site (§2.2; the assassin and the pack battery as
  a later upgrade: Director, later the same day);
  "innocent" means of the dam, and each handler keeps his complicity quiet
  (§2.7); Hardcastle's rescue is a publicity stunt, never the official rescue
  (§2.7); the Corporation has no weapons IN PUBLIC (§2.6); the LED coat is a
  mid-to-late-game tool on every route, met in lap 1 (Hedge) and acquired in
  lap 2 (§10.5; the Director revised the same day's "varies by route").
- ✅ **The mask and the goggles split** → the vision (thermal, X-ray, infrared and the rest) lives in GOGGLES, a piece of their own,
  not in the hat-mask: the club's assassin wears the mask without them; they come from another faction (possibly the Militia); their
  vision types unlock over time; they are a cosmetic family to sell; the eye glow and its penalty in the dark are theirs; without the
  hat-mask he may wear the balaclava with them (Director, 2026-10-26; §2.2, §10.3, §10.5, §15, `ACTOR` D83).
- ✅ **The story audit of 2026-11-10** → every proposal ratified (Director, 2026-11-10; §2.8): access dies with the leader (the own faction
  excepted), one blame map for the 24 orders, the mechanisms behind the four clues, what "Deacon", Pryce and the reporter may know and when,
  the exposure budget, the official version's single leak moment, the memorial's staging, the kill branch, and Freelance's start state.
- ✅ **Premium campaign or shared campaign?** → **Shared.** Free and paying
  players can reach the same campaign, Freelance content and powers; payment
  accelerates progression (§16).
- ✅ **Purchased loot boxes?** → **No**, at any age rating (§16).
- ✅ **The age rating** → **16** (Director, 2026-10-22); 16-17-year-olds are
  minors, and §16 sets the social defaults for them.

**Still open — do not decide these unilaterally:**
- [ ] From 2026-12-28 (§3.5, §8.1): the numbers only. How much each part of being hidden weighs on a detection; two turns unseen or three to end a fight (to be tested); each class's walk in one turn.
- [ ] From 2026-12-27 (§8.3, §8.4, §8.6): the NUMBERS of a shot against cover. The mechanism is ruled (`WEAPON_MASTER_PLAN` §5d, a middle ground between X-COM's percentages and Phoenix Point's rounds that really fly); still open:
  the chance in the open, what the second and third hits of one burst add, the 0.7 of the answering shot, the reach of a flank, what wears down a cover that is a mesh.
- [ ] From 2026-12-25 (§8.11): whether the way back from black to the uniform costs what the way in does (2 AP by hand, 1 AP with the automated pack, none with the LED coat: ruled 2026-12-26); when and from whom the automated pack comes; what else the black dress changes for
  the guards (§4, §10.5). The balaclava of the first missions (`ACTOR` D70, 2026-10-23) has no model: in black he is bare-headed for now.
- [ ] From 2026-12-03 (§10.2, `WEAPON` D45): the thrown melee weapon's damage and range; where a miss lands (Claude's reading: on the grenade's wall-aware throw line, at the target's GU or where a wall stops it).
- [ ] From 2026-10-26 (`ACTOR` D83): when and from whom the goggles come (a Militia node that varies by route, or one point on every route);
  whether he may wear them bare-faced, and whether that is suspicious; whether infrared is a mode of its own (Claude: near-infrared,
  showing IR beams and tripwires) or §10.3's night vision.
- [ ] From 2026-10-24: the voice bank's performers and sizes (§2.3, proposed); where hair, face and height are chosen
  (the form or the deposition; Claude's proposal 2026-10-25: the FORM, as the station's mugshot, front and profile: `ACTOR` D81); the race field's options per country (§2.2, §2.6).
- [ ] From 2026-10-23: the chokehold's N turns (§10.0); which official-work
  site the club's assassin has infiltrated, his name ("the Confessor",
  proposed); when the pack
  battery upgrade comes (§10.5); the energy budget's numbers and recharge
  (§10.5); where the radio-clock comes from and chloroform's numbers (§10.0, proposed); the rope's length, AP and noise, and where and when the perch grapple comes (§10.0); the throwables' stack size and noises, the scenery catalogue,
  and the universal remote's source and range (§5.4, proposed); the rules of conduct whose breach makes a faction WANT him, how the
  alert's rise is authored and how much each step weighs (Claude's reading:
  more high-security zones per leader's death and per incident), (§2.2, CAUGHT / ALERT); how
  close counts as "from afar" for a uniform (§2.2); the neutral missions'
  kinds of objective and dividends (§2.2 BETWEEN THE LAPS, proposed); Hedge's ambush point and
  sender (§10.5, proposed); the faction stores' items (§11.6, proposed); the specialist
  roster and its template (§11.6, proposed); the four backgrounds' abilities
  and equipment (§15); the four trips abroad (§2.6, proposed: one per lap-1
  chapter, a member abroad per faction); the palette's exact values and roles
  (the families are the Director's, `COSMETICS_MASTER_PLAN` §9.4).
- [ ] From the story audit (2026-11-10): its nine open items were answered the same day (§2.8). What those answers leave:
  the official rider's fate (open on purpose, for the future);
  the exact line of the slip at the grave (one the spouse cannot decode);
  how Freelance kills weigh on the league;
  who holds Marlow's tablet, and where.
- [ ] §11.1's counters for FOUR factions (they were written for three; §11.6's
  template proposes them); the
  agency's ranks per country when localised (the English canon is §2.7, §11.2).
- [ ] The four class kits (§15), and whether later characters replay the
  whole campaign.
- [ ] What the reporter does with the Agent's gun in the let-him-live
  branch (§2.2; whatever he does, the truth stays buried: ruled 2026-10-23); the epilogue
  per branch; which lap-2 confrontation is the complete mission (§2.2).
- [ ] The epilogue's open joints: the badge's return, the gun in the
  let-him-live branch, where the DNA is left, the sad ending's last shot
  (Claude's proposals, §2.2).
- [ ] Lore still to write (found in the circle review, 2026-10-23): the
  official missions (only the power station is named: how many, which, who
  holds each zone); the trips abroad's details (the Director set three or
  four, Claude proposes four, one per lap-1 chapter, §2.6); the
  origin of the Agent's debt (the sad ending's foreclosed house leans on it;
  his field officer's modest pay explains the pressure, §2.1, but not the
  debt itself);
  how much he hands over at the Militia's and the Corporation's favours
  (§2.6); each sub-leader's character beyond the name and the motive (§2.7).
- [ ] A city that lived a real dam disaster (§2.6; Claude's recommendation
  there, to be taken to the association of those affected).
- [ ] Exact 1× economy pacing and the catalog of paid boosts beyond the
  permanent gameplay-currency 2×.
- [ ] Rewarded continue restore point and whether one per mission remains the
  final limit after playtesting.
- [ ] Free text in the lobby — after launch, once moderation (filters,
  reports, human review) exists; the launch defaults (presence, emotes,
  predefined phrases, no private messages between strangers) are in §16.
- [ ] Named rivals (§11.5): whether to build them, after an IP opinion on
  US 10,926,179.
- [ ] Psionic protection — reserved for the future, out of the MVP.
- [ ] Player-to-player item market — future.
- [ ] Diagonal movement — blocked at the start, possibly a late-game skill
  unlock. **Its rendering consequence is no longer open (Director, 2026-08-14):
  if diagonal movement is ever offered, the agent walks two orthogonal GU steps
  rather than traversing diagonally**, so the character's facing set stays at
  four permanently and this decision can never enlarge the actor art budget.
  Whether the movement is offered at all is still open; how it would look is
  settled. See `PROMPTS/PLANNING/ACTOR_MASTER_PLAN.md` D44.
- [ ] Multi-floor / elevation — future, out of the MVP. *(Note: the voxel
  render system now supports vertical storeys; the open question is the
  gameplay rule, not the renderer. 2026-10-23: the rope and hook's
  traversals and the perches do NOT open it: a perch is a cell with a
  height, never a storey, §10.0.)*
- [ ] Exact AP cost per terrain type — needs playtesting.
- [ ] Overlay palette (1 AP, 2 AP, danger, interactable, quest).
- [ ] Do weapons use ammunition, cooldown, or only noise?
- [ ] LLM mission generator — the structure/content split is settled;
  integration is future.
- [ ] Exact noise-trail decay rate — needs playtesting.
- [ ] Exact pause/detour chances in organic patrol — needs playtesting.
- [ ] The reversible coat and the turning tie (§10.6, Director 2026-11-06): what each state changes for detection and recognition (the walk is ruled, §8.11), their AP costs, the gesture of the change, whether in a guard's sight, and how they meet the black dress (§8.11, the coat in the pack) and the LED coat (§10.5).

---

## 19. Architecture rules for an endless game

These constrain all development, so that the endless model stays reachable.
They complement the eight inviolable rules in `CLAUDE.md`; they do not replace
them.

**Rule 1 — Stats are always data-driven, never hardcoded.** Every numeric
value (HP, damage, range, detection) lives in a resource or dictionary. No
`const MAX_HP`. The system must behave correctly at any difficulty tier.
*(This is the origin of `CLAUDE.md`'s inviolable rule 1.)*

**Rule 2 — Structure and narrative content are always separate.**
`MissionData` works without `MissionNarrative`. The engine never reads text to
resolve logic. All text is replaceable without touching game code.
*(`CLAUDE.md` inviolable rule 6 is this rule's enforcement arm.)*

**Rule 3 — The mission generator takes a tier and produces proportional
encounters.** No encounter is hardcoded to a specific stat level. The same map
template must work at tier 1 and tier 50.

**Rule 4 — The tenth-shot rule is proportional, never absolute.** The fatal
threshold is always "current ceiling + 1", computed dynamically as
`sum(hp, armour, extras) + 1`. It is never the literal number 10.

**Rule 5 — Enemy communication systems are pluggable.** Whistle, radio and
alarm are independent behaviours a guard equips. Adding a new communication
type must not require refactoring existing guards.

**Rule 6 — The portrait panel supports a variable actor count.** Never assume
a fixed number of guards. The UI scales from 2 to 20+ actors without breaking.

---

## 20. Where the build already diverges

Read out of the code on **2026-08-06**. These are not errors to "fix" — they
are shipped decisions that outran this design. They are recorded so nobody
re-derives the design numbers as if they were in force.

| Area | Designed here | Shipped |
|---|---|---|
| Guard state model (§12.1) | 3 layers, 10 operational states | One string FSM, 5 states (`guard_enemy.gd:35`). No `PhysicalStatus`, `Loyalty`, `GuardKnowledge` or `GuardProfile` type exists anywhere in `godot/scripts/`. |
| State detection multipliers (§6) | 0.6 / 1.8 / 2.2 / 3.0 | 0.55 patrol · 1.60 suspicious · 0.80 search · 2.00 alert · 2.80 chase (`tic_system.gd:8`) |
| Shadow multipliers (§4.3) | ÷2 · ×0.75 · ×1.5 over-lit | Five exposure classes: 1.00 / 0.80 / 0.55 / 0.30 / 0.10, plus 0.01 occluded void (`exposure_system.gd:76`). **Richer than designed, and there is no over-lit class above 1.0** — being over-lit is currently no worse than normal. |
| Posture (unspecified here) | — | Standing 1.00 · crouching 0.55 · prone 0.20 (`agent.gd:20`) |
| Dual cone (§12.3) | Primary + 180°/2-tile peripheral, movement-only | No peripheral cone in code |
| Detection thresholds | Meter to 100% then confrontation | 0.30 suspicious / 0.60 alert / 1.00 chase, wired at `turn_controller.gd:212-222`. **Chase, not a confrontation phase — §8 does not exist yet.** |

---

## Provenance

Recovered on 2026-08-06 from
[`history/design-concepts/infiltraitor_master_design.md`](history/design-concepts/infiltraitor_master_design.md)
(§§1–16, 18–19) and
[`history/design-concepts/infiltraitor_enemy_ai_system.md`](history/design-concepts/infiltraitor_enemy_ai_system.md)
(§12 here). Both stay archived and unmodified; **this file supersedes them as
the design reference.** Their §17-equivalent technical-state sections were
deliberately *not* recovered — those were genuinely obsolete, and that is what
earned the archives their DEPRECATED banner.

`history/design-concepts/infiltraitor_wall_system.md` holds nothing worth
recovering: the edge-based wall tiling it describes was fully superseded by
the voxel render system.

**Maintenance:** this file changes when the *design* changes, which should be
rare and always by Director decision. It does not track implementation
progress — if you find yourself updating it because code changed, you are
probably editing the wrong document, except in §20.
