# ENEMIES_MASTER_PLAN

> 🟢 **v0.1, OPENED 2026-11-18 (Director): *"Antes de continuar com as armas, vamos abrir a milestone ENEMIES, e fazer um levantamento
> de todos os tipos de modelos que vão ser necessários, incluindo todos os personagens principais, subchefes, oficiais, e pool de thugs
> comuns pra cada facção."***
> This version is the SURVEY: every model the four factions need, from the leaders down to the common pool and the machines, where each
> one is canon, where it appears (the board or a staged scene), and how it could be made. **Nothing is built, and this file ratifies
> nothing:** the cast is canon from its owners (§1); the build routes of §6 and the counts that depend on them are Claude's proposal, and
> §9 holds what is still open.
>
> 🟢 **v0.2, 2026-11-18 (later): the Director ruled the officers and the enemies' weapons.** *"todo oficial vai ter uma estrutura
> corporal parecida com o agente (male e female) + o casaco. Fim. Todo o resto vai ser diferente. Sapato, chapeu, cabelo, calça, camisa,
> cinto, etc. Então, sim agente e oficiais são membros da mesma classe. Mas vão ser essencialmente bem diferentes."* (§6) *"Os inimigos
> em geral vão ter um tipo de arma principal (mais algumas secundárias) e ela vai estar sendo carregada na mão, a tiracolo ou seguradas
> casualmente de umas 3 maneira diferentes."* (§5a) The pool's route is still open (§9).

## 0. What this plan owns, and what it does not

- **Owns:** the list of the enemy side's MODELS (who needs one, on which body, made how), their status, the order in which they are
  made, and the engine step that puts them on the board (the guards on the Tripo rig, §7).
- **Does not own:** who they are and what they do in the story (`DESIGN_MASTER_PLAN` §2, §11), how they behave (`AI_MASTER_PLAN`,
  `DESIGN` §11-§13), the slots and the palette (`COSMETICS_MASTER_PLAN` §8-§9), how they move (`MOVEMENT_MASTER_PLAN`), what they carry
  (`ITEMS_MASTER_PLAN`), what a segment may hold (`PERFORMANCE_BUDGET_MASTER_PLAN` PB-1).
- **The ratified source is [`MODEL_INVENTORY`](../../docs/systems/MODEL_INVENTORY.md)** (§1 bases, §4 factions, §5 named characters,
  §7.1 rulings 6-10 of 2026-10-29). This plan expands its enemy rows and tracks them from now on; where the two disagree, the inventory's
  rulings stand until the Director rules otherwise.

## 1. Rules already in force

| # | Rule | Source |
|---|---|---|
| 1 | Every character is a Tripo generation (paid plan: the outputs are ours), rigged by Tripo on the 65-joint Mixamo skeleton, ~1 m; our code adapts to it | `ACTOR` D85 |
| 2 | **One set of animations for the Agent and every enemy;** any of them may carry any weapon; only the models change | `MOVEMENT` §11.8 Q8 (Director, 2026-11-16) |
| 3 | A model is generated bare and its swappable pieces are generated afterwards and fitted; for the Agent "bare" is the BASIC DRESS (shirt, trousers, shoes), not a nude body | `MODEL_INVENTORY` §7.1 #6, `ACTOR` D86, D89 |
| 4 | Bosses and sub-leaders are unique models | §7.1 #7 |
| 5 | The rank-and-file is a shared roster of ~10 varied humans (both figures, ages, builds), interchangeable across factions: a soldier = a roster body + the faction's pieces | §7.1 #8 |
| 6 | Some women in every faction's rank-and-file, not on every model; two women among each faction's four named (three specialists + the keeper) | §7 #4-#5, `DESIGN` §11.7 |
| 7 | A heavy build for the bruisers of Calm Waters and the Bunsen Burners, and for Kessler, Hardcastle and "Deacon" | `MODEL_INVENTORY` §1, §5; `COSMETICS` §8.1 |
| 8 | Field officers (Lieutenant up) wear an overcoat in the faction's colours with its emblem: ONE coat silhouette, four colour rows; the sub-leaders are the most senior of them, with distinctions | `DESIGN` §2.1, §11.2; `COSMETICS` §8.3 |
| 9 | A piece's colour is a palette entry times a grayscale detail, with hand-painted pieces where needed; the four palette families | `ACTOR` D87; `COSMETICS` §9.4 |
| 10 | One game LOD of ~5 k triangles per figure, made offline (`build_agents.sh`) | `ACTOR` D73, D91 |
| 11 | Machines complement the humans: four per faction, one per role (fixed eye, mobile, armed, alarm); the K9 is the police's mobile one, on its own quadruped skeleton | §7.1 #9, §7 #2 |
| 12 | A segment holds 4 / 6 / 10 guards (LOW / TYPICAL / HEAVY; HEAVY with 2 types) and 0 / 2 / 4 cameras or drones | `PERFORMANCE_BUDGET` PB-1 |
| 13 | The sub-leaders (and the reporter, the spouse) are never reachable actors on a playable board: a scene, behind glass, a comm-link | `DESIGN` §2.8 |
| 14 | The first slice is the opening every route shares (ruled); then, proposed, the other three faction sets, one per territory, each measured on the Moto before the next | `COSMETICS` §8.5 (the first slice ruled by the Director, 2026-10-23) |
| 15 | Traps on the path wait for the scenarios milestone | §7.1 #10 |

## 2. The cast in one picture

Per faction, from the top. The four are built to the same shape (`DESIGN` §2.1: equivalent as a whole, different in everything else).

| Tier | Per faction | Kind of model | Appears on |
|---|---|---|---|
| Leader (boss of lap 2) | 1 | unique | the board: a mortal confrontation (`DESIGN` §2.2) |
| Sub-leader (handler, successor) | 1, + Prudence Vane for the Corporation | unique | scenes only (rule 13) |
| Rival boss (§11.2's Rival Agent tier) | the Confessor (club), Hedge (Corporation) | unique | the board (`DESIGN` §2.2, §2.8) |
| Specialists: EYE, HAND, WALL | 3 | unique, named | the board: each fields the tech he authors (`DESIGN` §11.6) |
| Store keeper (L2) | 1 | unique, named | the board, at the store (`DESIGN` §11.7) |
| Member abroad (the trips) | 1, proposed | unique | a trip's map (`DESIGN` §2.6; open in §18) |
| Freelance prototype captain (L3) | 1 | an officer + the L3 item, not named | the board (`DESIGN` §11.7) |
| Field officers: Lieutenant, Captain | 2 ranks | the Agent's body + the coat, every other slot his own (ruled 2026-11-18, §6) | the board |
| Rank-and-file: Recruit, Standard, Veteran | 3 ranks | the common pool | the board |
| Counter units: EYE, HAND, WALL | 3 units × 3 gear stages | pieces on the pool | the board (`DESIGN` §11.7) |
| Machines | 4 | one mesh each (PP7 when it moves) | the board |

## 3. The survey, faction by faction

Figure: M / F; "heavy" where the canon says so. The specialists' build (standard or heavy) is not assigned (`MODEL_INVENTORY` §5).

### 3.1 The FID, Federal Inquiry Directorate (blue / white / yellow; the investigators' mustard coat)

| Tier | Who | Figure | Notes |
|---|---|---|---|
| Leader | **Commissioner Martin Graves** | M | takes the badge; runs the Agent off the books (`DESIGN` §2.2) |
| Sub-leader | **Deputy Commissioner Irene Barrow** | F | the policeman route's handler and the official investigator (§2.8); the overcoat with distinctions |
| EYE | **Cairn**, the K9 handler | M | + the dog (§5) |
| HAND | **Pyre**, the taser officer | F | the taser (`ITEMS` §2.2) |
| WALL | **Vault**, the dispatcher | F | radio check-ins, roadblocks |
| Keeper | **Urn**, the evidence clerk | M | the evidence room |
| Abroad | the money man who launders Graves's protection money | open | a private bank in a tax haven |
| L3 captain | a Chief Inspector | officer | the FID's L3 prototype |
| Officers | Inspector (Lt), Chief Inspector (Cpt) | officer | **the Agent's own coat AND colour** (he is an Inspector); every other slot is their own (§6), so his fedora, tie and shoes set him apart (`DESIGN` §2.1) |
| Pool | Cadet, Agent, Senior Agent | pool | uniform shirt, trousers, boots, cap, duty belt; rank: radio (Lt up), tactical vest, a commander's jacket (`COSMETICS` §8.3). The opening's station officers |
| Counter units | forensic tech · riot officer · radio sergeant | pieces | scent-decoy kit, tablet, jammer case · insulated vest, detector wand, ear defenders · analogue handset, runner's satchel |
| Machines | street CCTV dome · **K9 dog** · taser sentry on a tripod · siren box | | |

### 3.2 Calm Waters Security, the Militia (red / wine / grey / white)

| Tier | Who | Figure | Notes |
|---|---|---|---|
| Leader | **Commander Dale Kessler** | heavy M | |
| Sub-leader | **Duke Hardcastle**, head of operations | heavy M | the overcoat with distinctions |
| EYE | **Ace Skyler**, the drone pilot | F | the scout drone and its controller |
| HAND | **Rex Hawke**, the marksman | M | the suppressed rifle |
| WALL | **Chip Voltz**, sensors and laser tripwires | M | the EMP charge |
| Keeper | **Tank Mercer**, the quartermaster | F | the armoury |
| Abroad | the parent holding's finance director | open | the PMC's offshore headquarters |
| L3 captain | a Site Commander | officer | |
| Officers | Team Leader (Lt), Site Commander (Cpt) | officer | a grey tactical coat with red and wine bands (proposed, `COSMETICS` §8.3) |
| Pool | Contractor, Operator, Senior Operator | pool | tactical top, armour vest, helmet or cap, boots, gloves; rank: goggles / visor, drone controller, a heavier armour; heavy bodies for the bruisers; patrols in pairs (`DESIGN` §11.1) |
| Counter units | counter-drone crew · spotter + heavy · hardened tech | pieces | anti-drone gun, insulation suit · spotting scope, insulated armour, reflective plating · shielded case, pressure plates (a floor prop) |
| Machines | watchtower camera on a mast · quad scout drone · auto-turret · motion sensor + flare | | |

### 3.3 Bunsen Burners MC, the Traffickers (orange / brown / green / aqua)

| Tier | Who | Figure | Notes |
|---|---|---|---|
| Leader | **President "Deacon"** (Wade Cutler) | heavy M | |
| Sub-leader | **Vice President "Choirboy"** | M | the overcoat with distinctions |
| Rival boss | **"the Confessor"**, Deacon's hired assassin | M | a hired man, not a patched member; wears the hat-mask, NO goggles (`ACTOR` D83); a boss (`DESIGN` §2.2); the rest of his look is not written |
| EYE | **Vespers**, the lookout with fireworks | M | the firework lure |
| HAND | **Censer**, the chemist | F | gas and sedatives; the dart launcher |
| WALL | **Sexton**, booby traps on the routes | M | the tripwire flash |
| Keeper | **Tithe**, the chop-shop mechanic | F | |
| Abroad | the overseas supplier of the banned precursors | open | a port and a warehouse |
| L3 captain | a Sergeant-at-Arms | officer | |
| Officers | Road Captain (Lt), Sergeant-at-Arms (Cpt) | officer | a BROWN leather duster with orange trim, never an orange coat (it merges with the mustard for colour-blind players, `COSMETICS` §9.4) |
| Pool | Hang-around, Prospect, Patch | pool | a patched vest over a shirt or tee, jeans, boots; rank: bandana or balaclava, chains, a president's colours; heavy bodies for the bruisers; the labs' cooks |
| Counter units | sentry · gas-mask cook · road crew | pieces | none (behaviour only) · antidote injector, respirator, foam extinguisher · sweeping torch, spike strip + roadblock |
| Machines | phone on a pole · RC scout car · jury-rigged shotgun turret · air horn on a battery | | |

The club's bikes are vehicles (mesh, `PROP_PIPELINE_PLAN` §9.5), listed so the club's look is complete.

### 3.4 The Corporation, GRUB DRILL INC (black / purple / navy)

| Tier | Who | Figure | Notes |
|---|---|---|---|
| Leader | **CEO Gordon Pryce** | M | the Senate candidate |
| Sub-leader | **Evelyn Marsh**, the board's bloc leader | F | the overcoat with distinctions |
| Counsel | **Prudence Vane** | F | sells the guard rotations (Marsh's sub-mission, `DESIGN` §2.7); scenes |
| Rival boss + HAND | **Hedge**, the envoy in the LED prototype | M | the shadow generator (seen); the LED coat in lap 2 = the coat silhouette with the LED shader (`DESIGN` §10.5, `MODEL_INVENTORY` §2) |
| EYE | **Ledger**, the hacker of cameras and phones | F | camera loops |
| WALL | **Escrow**, the fixer | F | |
| Keeper | **Margin**, head of the R&D floor | M | |
| Abroad | Carrion Capital's partner, Marsh's buyer | open | the fund's tower |
| L3 captain | a Head of Security | officer | |
| Officers | Case Manager (Lt), Head of Security (Cpt) | officer | a black coat with purple and navy (proposed); the black may vanish on the dark board, so the accents and the emblem carry it (`COSMETICS` §9.4, to measure) |
| Pool | Staffer, Operative, Senior Operative | pool | a suit of their own cut and palette, earpiece; rank: sunglasses, briefcase, the leaders' tailoring; never the Agent's fedora (`DESIGN` §2.1) |
| Counter units | feed monitor · floodlight team · compliance officer | pieces | tablet, multi-spectrum camo suit · flare + portable floodlight, heavy plating · credential reader, keypad (a wall prop) |
| Machines | face-recognition camera · wheeled security robot · ceiling laser turret · laser grid + alarm panel | | |

### 3.5 Outside the factions (listed, not this plan's)

The Agent, Thomas Marlow, the spouse (Claire / Clement), Zest, the civilians and the crowd sets (press, mourners, medical staff, looters):
the same pipeline, owned by `MODEL_INVENTORY` §5 and `COSMETICS` §8.4. The looters are hostile but nobody's faction. **The opening's
slice needs Marlow and a few civilians beside its enemies** (rule 14), so they are made with it. The named rivals of `DESIGN` §11.5 wait
for an IP opinion.

## 4. The common pool (the rank-and-file)

What a faction's thug is made of, from the canon:
- **the faction's base set**, the cloth he always wears (the "Pool" rows of §3);
- **rank pieces**, most of them rigid (cap, helmet, bandana, balaclava, radio, visor, chains, sunglasses, briefcase);
- **the counter units' gear**, three units × three stages per faction: ~22-26 pieces in all (`MODEL_INVENTORY` §8 counts ~22); the
  "(behaviour)", "(zone)" and "(architecture)" stages need no model. Three are whole SUITS (the insulation suit, the insulated armour,
  the multi-spectrum camo suit), which are cloth, not rigid;
- **colour from the faction's palette family**, never a PNG (rule 9).

**What reads at the game camera.** A figure is ~190 px tall and a face ~10 px (`ACTOR` D73, D108): in play a thug is told apart by
silhouette (build, headgear, gear), by the colour of his clothes inside the family, and by skin tone. A face is a portrait's. So a few
bodies go a long way once the headgear and the palette vary, and the segment bounds what is on screen at once (rule 12: 6 guards in a
typical segment, 10 of 2 types in the heaviest).

**How many bodies:** rule 5 says ~10, shared by the four factions; confirmed 2026-11-18 (§6), and read with §12 (one body per sex).

### 4.1 The Standard's outfit per faction, "the piano mover" (Claude's proposal, approved by the Director 2026-11-18: "Tudo ok")

The most common thug is §11.2's Standard rank. Each must read by SILHOUETTE at ~190 px without relying on colour (colour-blind
players); none wears a long coat, which is the officers'. The weapons below are the look; their numbers stay GAMEPLAY-01's.

| | FID: an Agent (the rank) | Calm Waters: an Operator | Bunsen Burners: a Prospect | Corporation: an Operative |
|---|---|---|---|---|
| **Silhouette** | the law's uniform: cap and duty belt | hard and square: helmet, vest, knee pads | loose and wide: an open leather vest, a bandana | narrow and clean: a dark suit, sunglasses |
| **Head** | a navy peaked cap with a white band | a matte grey helmet, goggles pushed up | a brown bandana or a shaved head, a beard | short hair, sunglasses, a coiled earpiece |
| **Torso** | a blue uniform shirt (long sleeves since §12) | a grey tactical top under a red-wine plate vest | a green or aqua tee under the brown leather vest with the Prospect's bottom rocker only (the full patch is not earned yet) | a black jacket, a dark purple shirt, no tie |
| **Legs** | navy trousers with a white side stripe | grey cargo trousers, knee pads | worn jeans | black dress trousers |
| **Feet** | black combat boots | tactical boots | biker boots | black dress shoes |
| **Waist** | a duty belt: radio, handcuffs, baton, holstered pistol | a belt with pouches, a grenade hanging | a wallet chain, a knife | discreet: a pistol hidden under the jacket |
| **Main weapon** | a shotgun | an assault rifle, slung | a sawed-off shotgun or a submachine gun | a compact submachine gun |
| **Casual pose** (§5a) | the shotgun on the shoulder, a hand on the belt | the rifle slung, arms crossed over it | the sawed-off as a cane, leaning | the gun dangling from one hand, on the phone |

**Cost:** rigid pieces (cap, helmet, goggles, earpiece, plates, belts and pouches, chain) are cheap; the cloth that must fit the body is
the expense, the open biker vest and the corporate jacket most of all (they stand off the body).

## 5. Machines and the dog

The ratified roster (`MODEL_INVENTORY` §7.1) is in each faction's "Machines" row: **16 models**, 15 meshes (PP7 where they move: the
drone, the RC car, the wheeled robot, the turrets, the cameras' pan) and the K9 on its own quadruped skeleton and clips (walk, sniff,
alert, bark, down). What they do (sight cone, noise, hacking) is `AI_MASTER_PLAN`'s. **Assumed here (Claude):** their models are made
with the AI that drives them (E-5), not with the human pools. **Not tried:** whether Tripo rigs a quadruped.

## 5a. The enemies' weapons (Director, 2026-11-18)

*"Os inimigos em geral vão ter um tipo de arma principal (mais algumas secundárias) e ela vai estar sendo carregada na mão, a tiracolo
ou seguradas casualmente de umas 3 maneira diferentes."*

- **Each enemy has ONE main weapon type, plus a few secondary ones.** Which weapon per faction, rank and unit is GAMEPLAY-01's (with
  `DESIGN` §10.2 and §11); the two firearm lists that do not match yet are noted in `MOVEMENT` §11.7.
- **The main weapon is carried in sight:** in the hand, slung across the body, or held casually. Claude reads "about three ways" as
  three casual holds besides the hand and the sling, to be chosen on renders (to confirm then).
- **What it asks of the models:** the weapons are `ITEMS`' (anyone carries any weapon, at one size everywhere); new is a SLING on the
  long guns (`ITEMS` §2.1). Where the secondaries ride while the main weapon is out (a holster, the back) is not said yet.
- **What it asks of the poses:** `MOVEMENT` §11.6 step 11 (recorded there): the carries per hold family, the passage from each to the
  aim and back, and walking and running with them (step 10's gaits). The bank holds pistol carries only (S2, S3): no long-gun carry
  exists yet.
- **Detailed (Director, 2026-11-18, later):** the casual holds are silly ways to carry a rifle (resting it on the ground, leaning on it
  like a cane), taken when an enemy is confident and unaware; the secondaries are hidden or hung at the WAIST (a pistol, a grenade,
  other items: belt-hung meshes); stronger bosses add a second weapon (a bazooka, a rifle) on the BACK, a strap across the chest, and
  switch weapons in play. Long-gun carry poses are for every actor (`MOVEMENT` §11.6 step 11).
- **It answers §8's first finding:** a guard does not draw from a coat he does not wear. The officers wear the Agent's body and coat
  (§6), so his draws from the coat, with their keys, work on them as built.

## 6. How each tier could be built (Claude's reading, PROPOSED: the Director's call)

**What the Agent taught, measured in this repo:**
- **A whole Tripo generation brings its clothes already skinned to its rig** (D85), and two generations share every clip (the female and
  the male share the 65 joints, `MOVEMENT` §1 items 2-3).
- **Fitting a CLOTH piece to a body is the dominant cost.** The overcoat on the two Agents has needed work since `ACTOR` D86
  (2026-10-27): its weights, the legs' push (D94), the T pose (D97), the light build's masks and armpit panel (D91-D93, D106-D107), and
  corrective shape keys made BY HAND per clip and per figure (`IdleFix`, `WalkFix`, `RunFix`, `CrouchFix_f*`, `DrawFix`, `ThrowFix_f*`,
  `RiseFix`, `LongDrawFix_f*`: `docs/pipelines/timeline_coat_keys.md`). Every new clip still adds its own. A shape key belongs to one
  mesh: a long coat on a new body starts that work over.
- **A RIGID piece on a bone socket fits a body with one offset per socket and no cloth refitting** (`COSMETICS` §9.8 says it of the
  small accessories; helmets, caps, visors, radios, masks, respirators, chains and a vest of plates on the chest bone are rigid the same
  way).
- **Colour is free** (D87's palette). **A face is not,** and the police form already needs several on the Agent's body: one per
  ethnicity, both sexes (`DESIGN` §2.2, revised 2026-10-25: a choice of race is a whole face).

**The field officers: RULED (Director, 2026-11-18).** *"todo oficial vai ter uma estrutura corporal parecida com o agente (male e
female) + o casaco. Fim. Todo o resto vai ser diferente. Sapato, chapeu, cabelo, calça, camisa, cinto, etc. Então, sim agente e
oficiais são membros da mesma classe. Mas vão ser essencialmente bem diferentes."* An officer is the Agent's body (male or female)
wearing the coat in his faction's colours and emblem (D90); every other slot is his own. What follows (Claude's reading):
- **The coat comes with everything already done for it:** the legs' push (D94), the light build's masks and every hand-made coat key
  belong to that coat on that body, so they carry over. The Freelance captains are officers, and Hedge in the LED coat (a shader on the
  same coat) rides the same body.
- **The swappable slots are new meshes, each fitted once per body:** hair, hat, shoes, belt, tie (`ACTOR` D98's REPLACED pieces). A
  piece fitted to the two bodies serves every officer who wears it, in any faction.
- **The shirt and the trousers are the body's own shell** on the Agent's base (D98 KEPT them, texture only, and deleted the faces they
  hide): an officer's differ by colour, print and material for free. A different CUT is a new mesh made to cover that same body, one
  fitting per cut, wherever a render shows the texture is not enough.
- **In practice, modified versions of the male and female Agents (Director, 2026-11-18, later), and EQUALLY POWERFUL:** each officer
  has specific abilities, which other abilities, items and powers can overcome (their rules are GAMEPLAY-01's).
- **Same class, different people:** the Agent and his colleagues share the slots, never the pieces; the fedora, the tie and the dress
  shoes stay his.

**The pool: RULED (Director, 2026-11-18): route A, the ~10 shared humans.** *"Sim, vamos manter os 10 humanos, que vão ser mais uma camada de variabilidade. Usando todo tipo de artifício para criar mais NPCs e inimigos: facções, logos, skins, cabelos, roupas, calçados, etc."* The ten bodies are one layer of variety, multiplied by every other: faction sets, logos, skins, hair, clothes, shoes. They serve NPCs as well as enemies. Route B below is kept as the record of the choice.

**Two routes for the pool** (decided above):

| | Route A: the canon as written (rules 3, 5) | Route B: Claude's recommendation |
|---|---|---|
| **The pool** | ~10 bare bodies shared by the four factions; each faction's base set (4-5 cloth pieces) fitted to every body | **~4 generations per faction, already IN the faction's base set** (rule 3 read as D89 reads it for the Agent: what a guard always wears is his basic dress); at least one woman; heavy bodies where the faction has bruisers. Rank and counter gear as rigid socket pieces; the three suits as generations of their own |
| **Cloth fittings** | up to ~10 bodies × 4 sets × 4-5 pieces (a scripted transfer of tight pieces, which have no skirt between the legs, is untried) | none for the pool |
| **Pool bodies to generate** | ~10 | ~16 |
| **What it breaks or risks** | the fitting cost grows with bodies × sets | replaces rule 5's "interchangeable across factions"; a faction's base set is baked into its bodies, so a new outfit is a new generation |

**The named characters, in either route:** one generation each (rule 4, and `MODEL_INVENTORY` §5 lists every named one), made chapter
by chapter, never on the pools' critical path. A named character who wears the long coat AND plays on the board (Hedge, in the LED
coat) rides the Agent's coated body, as the officers do. The scene-only cast (the four sub-leaders, Vane: rule 13) needs only its scene
clips, so a coat generated on them needs keys for those alone.

## 7. What exists, and the engine gap

- **On the board today (2026-12-02):**
  - The rank-and-file guards wear the FID's male Standard on the Tripo rig (`ENEMY_FID_MALE_LIGHT.glb`, §12.13-12.14).
  - A map can give a guard one of the four THUGS by name (`actors.bodies`, §12.15).
  - `agent_live_enemy_white.glb` is no longer read.
  - The field officers have no body yet: the old Agent's model they wore, its rig code and `actors.officers` were deleted on 2026-12-19.
  - Rank has no rules yet (GAMEPLAY).
  - Per faction, the actor shader knows only the reveal silhouette's colours (`REVEAL_PALETTES`), not the clothes'.
  - Until 2026-11-19 the guards wore `agent_live_enemy_white.glb`: the pre-Tripo rig, 20 joints, a white blazer.
- **The path exists:** the `TRIPO_FIGURE` flag already puts the Tripo Agent on every actor of a room. Measured on the Moto (`ACTOR`
  D105): a room's 10 actors on the Tripo idle 20.8-20.9 ms against 20.5-20.7 on the old rig; 9 LIGHT figures walking +5.0 ms (about
  0.55 ms each); PSS +10 to +20 MB.
- **The engine step (E-2):** a guard's model chosen by map data (faction, rank, body), the clothes' palette per actor, rigid pieces on
  sockets, the two old rigs retired; then the cost of N DISTINCT models in one segment on the Moto (the memory per model is unmeasured).
  This answers the mesh half of `PERFORMANCE_BUDGET` Q4; rule 2 already settled its rig half.
  - **Built so far:** the guards on the Tripo rig (§12.13) and a guard's body by map data (§12.15).
  - **Open:** faction and rank by map data, the clothes' palette per actor, the socket pieces, the officers' old rig and the Moto.

## 8. Findings for the owner plans (not acted on)

1. **`MOVEMENT`: the draw comes out of the coat.** The pistol leaves the coat's left flap and the long guns its right one (§11.6); with
   one set of animations (rule 2), an uncoated guard reaches into nothing. **Answered 2026-11-18 (§5a):** the enemies carry their main
   weapon in sight, and the officers share the Agent's body and coat.
2. **`COSMETICS` C3: the FID's officers wear the Agent's coat and colour.** From afar the non-cosmetic cue that marks the Agent carries
   much of the difference. **Eased 2026-11-18 (§6):** every other slot of an officer differs, the hat first; a render is still owed
   once the officers exist.
3. **`MODEL_INVENTORY` §5 still lists "Pith & Peel's front man, standard M"**, while `COSMETICS` §8.4 and `DESIGN` §2.8 make him the dead
   colleague, a photograph only.
4. **`DESIGN`: the specialists' rank is not written,** and whether they wear the officer's coat changes how they are built (§6).
5. **`DESIGN` §18: the members abroad are still a proposal** ("three or four trips", one member per faction proposed): 3-4 models.

## 9. Open questions for the Director

1. ✅ **The pool** (ruled 2026-11-18: route A, the ~10 shared humans, §6). Was: **route A or route B?** And how many bodies per faction (Claude: 4, at least one woman, heavy ones where the faction
   has bruisers).
2. ✅ **The officers** (ruled 2026-11-18, §6): the Agent's body (male / female) and the coat; every other slot their own.

## 10. Order of work (proposed; the first slice is ruled, rule 14)

| Step | What |
|---|---|
| **E-0** ✅ | This survey (2026-11-18) |
| E-1 | The answer to §9; the reference sheets for the first slice (prompts as in `ITEMS` §7, for Tripo): the FID pool, the FID officers' own pieces (hair, hats, shoes, belts, ties; shirts and trousers by texture, §6), Graves, the four sub-leaders at the station door, with Marlow and a few civilians (§3.5) |
| E-2 🟡 | The engine (§7): guards on the Tripo rig by map data, the clothes' palette per actor, socket pieces, the old rigs retired; the Moto. **Built:** the guards on the Tripo rig (§12.13); a guard's body by map data (§12.15) |
| E-3 | The first slice through `build_agents.sh` (the light build), judged in the four real facings |
| E-4 | The other three factions' pools and officers, one per territory, each measured on the Moto before the next. **Started out of this order on 2026-12-02:** four pool bodies of three factions at once (the Bunsen Burners' biker woman and man, Calm Waters' soldier, the Corporation's man; §12.15). None was measured on the Moto |
| E-5 | The named characters chapter by chapter; the counter units' gear with the counters' AI; the machines with theirs |

## 11. Totals

| Kind | Count | Exists |
|---|---|---|
| Named, enemy side | **30**: FID 7, Calm Waters 7, Bunsen Burners 8, Corporation 8 (4 of them the proposed members abroad) | none |
| ... of them women | 11 (+ the members abroad, open) | |
| ... of them heavy | 3: Kessler, Hardcastle, "Deacon" | |
| Field officers | the Agent's two bodies + the coat in 4 faction colours (2 ranks; the 4 Freelance captains among them); per faction their own hair, hats, shoes, belts and ties (meshes) and shirts and trousers (textures), §6 | the old Agent, a placeholder |
| Enemy weapons | `ITEMS`' models + a sling for the long guns; the carry poses are `MOVEMENT` §11.6 step 11 (§5a) | the pistol cycle only |
| Pool bodies | route A ~10 shared, route B ~16 (4 per faction) | 5: the FID's male guard (§12.12-12.14) and the four THUGS (§12.15). The white blazer placeholder is no longer read (2026-11-19) |
| Rank pieces | `COSMETICS` §8.3's, rigid wherever they can be | none |
| Counter-unit gear | ~22-26 pieces, 3 of them suits | none |
| Machines | 16: 15 meshes + the K9 | none |

## 12. The model pipeline and the first prompt (Director, 2026-11-18)

*"Vamos pensar em como vai ser o pipeline: primeiro vamos fazer a arte no Nano Banana 2 e depois gerar o modelo no Tripo. O estilo TF2
já garante nossa estética low poly. Inimigos vão ter varias cabeças e acessórios diferentes, mas o corpo vai ser compartilhado entre
todos, de forma que as animações são universais (male e female)."*

- **The art: Nano Banana 2, by EDITING the Agent's own Tripo inputs** (`REFERENCES/ACTORS/AGENT/Referencia/MaleNoCoatFront.png` and
  `MaleNoCoatSide.jpeg`; for a woman `femaleNoCoatFront.png` and `femaleNoCoatSide.png`): the edit keeps his body, pose, camera,
  framing and look, and changes only the clothes and the head. So the shared body already holds in the drawing, and the enemies come
  out in the Agent's own style. **The style is anchored on his image, not on the name of the game** (Claude): the prompt leaves "Team
  Fortress 2" out so the drawing does not drift toward Valve's characters; add it if the look needs a push.
- **Two images per model, as the Agents had:** the FRONT, then the SIDE (made from the Agent's side AND the new front, so the views
  agree). Ask for the largest output the tool allows (`ITEMS` §7.1's lesson).
- **BARE first** (rule 3; the Agent's own lesson, `ACTOR` D86: his generated belt fused into the trousers and was removed by hand): the
  model is generated in the faction's basic dress with a bare head; the headgear and the belt with its gear come after, as an item
  sheet (`ITEMS` §7's way), and are fitted to the body. That is also what lets the heads and the accessories vary.
- **The model: Tripo, as the Agents were made** (D85): multi-view, the front plus the side in the LEFT slot (the Agent's side image
  shows his left side), triangles, the parts split, the Mixamo rig.
- **What is kept, decided on the first result (Claude, to see):** (a) the whole generation, whose body follows the Agent's proportions
  on the same 65 joints; or (b) its head and boots moved onto the Agent's own body (`tripo_dress.py`'s way) with the uniform painted on
  his shirt and trousers (D98: texture only), which shares the body exactly. (b) is why the shirt has LONG sleeves: the Agent's sleeves
  have no arms under them.
- **The variety (Claude's reading of the ruling, to confirm):** one body per sex; rule 13's "10 humans" are its heads; headgear, gear
  and palette go on top.

### 12.1 The first model: the FID's Agent (the rank), male, BARE — the FRONT

Attach `MaleNoCoatFront.png`.

```
Edit this image. Keep EXACTLY the same body, proportions, height, pose (the same A-pose: arms slightly away from the body, hands open and relaxed), camera angle, framing, lighting, white background and art style (stylized low-poly game character: bold simple shapes, flat-shaded facets, clean solid colours). Change ONLY the clothes and the head, as described below.

The new man: a rank-and-file patrol officer of a fictional federal police force. Early thirties, a broad face, short black hair cut close at the sides and a little longer on top, clean-shaven, medium-brown skin, a serious, alert expression with the mouth closed. Bare head: no cap, no hat.

His basic uniform, and nothing else:
- Shirt: a medium-blue uniform shirt with LONG sleeves buttoned at the wrists, a pointed collar open at the neck, two buttoned chest pockets, shoulder straps, neatly tucked into the trousers.
- Trousers: navy-blue uniform trousers, straight cut, a thin white stripe down the outer side of each leg, a plain smooth waistband with no belt and no belt loops showing.
- Boots: black lace-up ankle boots, the trousers falling over them.

No belt, no holster, no radio, no pouches, no tie, no jacket, no coat, no gloves, no backpack, no weapon. Hands empty.
Each material a clearly separated solid colour region (blue cloth, navy cloth, black leather, skin, hair). No writing, no badges, no patches, no logos, no dirt, no fabric pattern.
Full body from head to toes, centred, nothing cropped. No text, no labels, no arrows, no other people, no props, no shadow on the floor.
```

### 12.2 The same man — the SIDE

Attach `MaleNoCoatSide.jpeg` FIRST, then the front just made.

```
Edit the first image (a side view). Keep EXACTLY its body, proportions, pose, camera angle, framing, lighting, white background and art style. Replace the clothes and the head with those of the man in the second image (the same man seen from the front): the same face, short black hair and skin, bare head, the same blue long-sleeved uniform shirt tucked in, the same navy trousers with the white side stripe and a plain waistband with no belt, the same black lace-up boots, in the same colours, now seen from the side.
No belt, no holster, no pouches, no tie, no jacket, no backpack, no weapon. Hands empty.
Full body from head to toes, nothing cropped. No text, no labels, no other people, no shadow on the floor.
```

### 12.3 The FID's result (2026-11-18): APPROVED ("Parece tudo ok")

The Director ran §12.1-§12.2 for a man and a woman (her prompt the same, with the woman's references): both bare, long sleeves, the
striped trousers, no belt. Accepted as they came: the boots read as low lace-up shoes, the man shows a white undershirt at the collar.
**The two side views face opposite ways:** his shows his LEFT side (Tripo's LEFT slot), hers faces right, so it shows her RIGHT side
(Tripo's RIGHT slot, or mirror it into the LEFT one). The images are on the Director's disk.

**The order the Director took:** every faction's bare Standard first, both sexes; the accessory sheets after (the FID's: the cap,
the duty belt with its holster, radio, handcuff case and baton).

### 12.4 The second model: Calm Waters' Operator (§4.1), BARE

Next in the circle of favours. The hair is kept flat on top, since a helmet goes on later. The FRONT, with `MaleNoCoatFront.png`:

```
Edit this image. Keep EXACTLY the same body, proportions, height, pose (the same A-pose: arms slightly away from the body, hands open and relaxed), camera angle, framing, lighting, white background and art style (stylized low-poly game character: bold simple shapes, flat-shaded facets, clean solid colours). Change ONLY the clothes and the head, as described below.

The new man: a rank-and-file operator of a fictional private military security company. Mid-forties, a weathered square face, fair skin, a greying buzz cut kept very short and flat on top, a short trimmed beard, a serious, watchful expression with the mouth closed. Bare head: no helmet, no cap.

His basic outfit, and nothing else:
- Top: a fitted mid-grey long-sleeved tactical combat shirt, a short stand-up collar with a zip at the neck, darker charcoal panels on the shoulders and the upper sleeves, a small zipped pocket on each upper sleeve, tucked into the trousers.
- Trousers: charcoal-grey cargo trousers, a large flat cargo pocket on the side of each thigh, reinforced panels over the knees, a plain smooth waistband with no belt and no belt loops showing.
- Boots: black high lace-up tactical boots, the trousers tucked into them.

No armour vest, no helmet, no goggles, no knee pads, no gloves, no belt, no pouches, no holster, no grenade, no backpack, no weapon. Hands empty.
Each material a clearly separated solid colour region (mid-grey cloth, charcoal cloth, black leather, skin, hair). No writing, no badges, no patches, no logos, no dirt, no camouflage, no fabric pattern.
Full body from head to toes, centred, nothing cropped. No text, no labels, no arrows, no other people, no props, no shadow on the floor.
```

For the woman, with `femaleNoCoatFront.png`, the second paragraph becomes the one below, and "His basic outfit" becomes "Her basic
outfit":

```
The new woman: a rank-and-file operator of a fictional private military security company. Late twenties, a lean face with high cheekbones, light-olive skin, dark hair pulled back tight into a low bun at the nape, flat on top, a serious, watchful expression with the mouth closed. Bare head: no helmet, no cap.
```

The SIDE, with the side reference FIRST and the new front second (for the woman: "woman", "her"):

```
Edit the first image (a side view). Keep EXACTLY its body, proportions, pose, camera angle, framing, lighting, white background and art style. Replace the clothes and the head with those of the man in the second image (the same man seen from the front): the same face, buzz cut, beard and skin, bare head, the same grey long-sleeved tactical shirt with the zipped collar and the sleeve pockets, the same charcoal cargo trousers with the thigh pockets and a plain waistband with no belt, tucked into the same black tactical boots, in the same colours, now seen from the side.
No armour vest, no helmet, no knee pads, no belt, no pouches, no backpack, no weapon. Hands empty.
Full body from head to toes, nothing cropped. No text, no labels, no other people, no shadow on the floor.
```

Its accessories, later: the helmet with the goggles pushed up, the red-wine plate vest, the knee pads, the belt with its pouches and
the grenade.

**Result (2026-11-18): APPROVED ("Parece tudo certo").** Both bare as asked. Accepted as they came: the woman came out older and
grey-haired instead of late twenties and dark-haired (more age range for the pool), and the trousers show belt loops. The Director then made a YOUNGER, dark-haired version as asked; the older one may be kept as well (one more head). Her side faces
right, as the FID woman's (Tripo's RIGHT slot); his shows his left side (LEFT slot).

### 12.5 The third model: the Bunsen Burners' Prospect (§4.1), BARE

The shirt is a LONG-sleeved henley tucked in, not the table's tee: the same reason as the FID's sleeves (§12, route (b)); the canon
allows "a shirt or tee" under the vest (`COSMETICS` §8.3). The leather vest is a slot piece (`COSMETICS` §8.2 `vest`), so it comes
with the accessories, like the Operator's plate vest. The FRONT, with `MaleNoCoatFront.png`:

```
Edit this image. Keep EXACTLY the same body, proportions, height, pose (the same A-pose: arms slightly away from the body, hands open and relaxed), camera angle, framing, lighting, white background and art style (stylized low-poly game character: bold simple shapes, flat-shaded facets, clean solid colours). Change ONLY the clothes and the head, as described below.

The new man: a prospect of a fictional outlaw motorcycle club, a biker. Late thirties, a heavy-browed face, tanned light-brown skin, a clean-shaved head, a thick full dark-brown beard, a hard, sullen expression with the mouth closed. Bare head: no bandana, no cap.

His basic clothes, and nothing else:
- Shirt: a dull olive-green long-sleeved henley (a plain knit, three buttons at the neck, the cuffs at the wrists), tucked into the jeans.
- Jeans: faded blue denim jeans, straight cut, a plain waistband with no belt.
- Boots: black leather biker boots, heavy and round-toed, the jeans falling over them.

No leather vest, no jacket, no bandana, no sunglasses, no gloves, no belt, no wallet chain, no knife, no jewellery, no backpack, no weapon. Hands empty.
Each material a clearly separated solid colour region (olive-green knit, blue denim, black leather, skin, beard). No writing, no badges, no patches, no logos, no tattoos, no dirt, no fabric pattern.
Full body from head to toes, centred, nothing cropped. No text, no labels, no arrows, no other people, no props, no shadow on the floor.
```

For the woman, with `femaleNoCoatFront.png` ("Her basic clothes"):

```
The new woman: a prospect of a fictional outlaw motorcycle club, a biker. Early thirties, a sharp freckled face, pale skin, dark auburn hair pulled back into a low ponytail, flat on top, a hard, sullen expression with the mouth closed. Bare head: no bandana, no cap.
```

The SIDE, with the side reference FIRST and the new front second (for the woman: "woman", "her", and her hair instead of the shaved
head and beard):

```
Edit the first image (a side view). Keep EXACTLY its body, proportions, pose, camera angle, framing, lighting, white background and art style. Replace the clothes and the head with those of the man in the second image (the same man seen from the front): the same face, shaved head, beard and skin, bare head, the same olive-green long-sleeved henley tucked in, the same faded blue jeans with a plain waistband and no belt, the same black biker boots, in the same colours, now seen from the side.
No leather vest, no jacket, no bandana, no belt, no wallet chain, no backpack, no weapon. Hands empty.
Full body from head to toes, nothing cropped. No text, no labels, no other people, no shadow on the floor.
```

Its accessories, later: the brown leather vest with the Prospect's bottom rocker (the emblem a decal, `ACTOR` D90), the bandana,
the wallet chain, the knife.

**Result (2026-11-18): APPROVED ("Parece tudo ok").** Both bare; accepted as they came: the man's henley is untucked, the boots
read as low ones. Her side faces right (Tripo's RIGHT slot), his shows his left side (LEFT).

### 12.6 The fourth model: the Corporation's Operative (§4.1), BARE

The suit jacket is a slot piece (`COSMETICS` §8.2 `jacket`), so it comes with the accessories; the bare model is the shirt, the dress
trousers and the shoes. The Corporation wears no headgear, so the hair is free. The FRONT, with `MaleNoCoatFront.png`:

```
Edit this image. Keep EXACTLY the same body, proportions, height, pose (the same A-pose: arms slightly away from the body, hands open and relaxed), camera angle, framing, lighting, white background and art style (stylized low-poly game character: bold simple shapes, flat-shaded facets, clean solid colours). Change ONLY the clothes and the head, as described below.

The new man: a private security operative of a fictional corporation. Late twenties, a lean clean-cut face, East Asian features, light skin, short neat black hair parted at the side, clean-shaven, a cold, composed expression with the mouth closed.

His basic clothes, and nothing else:
- Shirt: a dark purple dress shirt with long sleeves buttoned at the wrists, a pointed collar buttoned up to the neck, no tie, neatly tucked in.
- Trousers: black slim dress trousers with a sharp crease, a plain smooth waistband with no belt.
- Shoes: black polished dress shoes.

No suit jacket, no coat, no tie, no sunglasses, no earpiece, no gloves, no belt, no holster, no watch, no jewellery, no backpack, no weapon. Hands empty.
Each material a clearly separated solid colour region (purple cloth, black cloth, black leather, skin, hair). No writing, no badges, no logos, no dirt, no fabric pattern.
Full body from head to toes, centred, nothing cropped. No text, no labels, no arrows, no other people, no props, no shadow on the floor.
```

For the woman, with `femaleNoCoatFront.png` ("Her basic clothes"):

```
The new woman: a private security operative of a fictional corporation. Mid-thirties, a sharp composed face, dark-brown skin, black hair in a sleek chin-length bob, a cold, composed expression with the mouth closed.
```

The SIDE, with the side reference FIRST and the new front second (for the woman: "woman", "her", and her bob):

```
Edit the first image (a side view). Keep EXACTLY its body, proportions, pose, camera angle, framing, lighting, white background and art style. Replace the clothes and the head with those of the man in the second image (the same man seen from the front): the same face, neat black hair and skin, the same dark purple long-sleeved dress shirt buttoned to the neck and tucked in, the same black dress trousers with a plain waistband and no belt, the same black dress shoes, in the same colours, now seen from the side.
No suit jacket, no tie, no sunglasses, no earpiece, no belt, no backpack, no weapon. Hands empty.
Full body from head to toes, nothing cropped. No text, no labels, no other people, no shadow on the floor.
```

Its accessories, later: the black suit jacket (it hides the pistol), the sunglasses, the coiled earpiece, the hidden holster.

**Result (2026-11-18): APPROVED ("Tudo ok").** Both bare; accepted as they came: the woman came out with East Asian features and
light skin instead of dark-brown skin. Her side faces right (RIGHT slot), his shows his left side (LEFT).

**The four factions' bare Standards are done, both sexes (2026-11-18): 9 heads so far** (the older Operator woman kept as one more).
**Next (Director: "As pranchas de acessórios montamos amanhã"):** the accessory sheets per faction (§12.2-§12.6's "accessories,
later" lines), then Tripo.

**Licence note (2026-11-19, the Tripo terms read again):** a gallery model may be used only if its author generated it on a FREE
account (§5.2.1 waives the rights); a paid author's public model stays his (§5.2.3 licenses Tripo alone), and the page does not show
which plan made it. **Ruled by the Director: we generate our own.**

### 12.7 The FID's accessory sheet (Nano Banana 2, `ITEMS` §7's way)

Front + side per object, one real scale, then Tripo by pages (`ITEMS` §7.10). Sizes are for an adult; each piece is fitted to the
shared body afterwards.

```
Orthographic product reference sheet, a technical turnaround for 3D modeling. Portrait page, 6 rows, 2 columns.
Each row is ONE object: its FRONT view in the left column, its SIDE view in the right column (the same object rotated 90 degrees, same scale, same vertical alignment). All six objects are drawn at the same real-world scale, relative to each other.
Rows, top to bottom:
1. Police peaked patrol cap, 21 cm across, 12 cm tall: a navy-blue soft crown, a white band all around it, a short stiff black visor. Shown on its own, empty, no head inside.
2. Police duty belt laid out as a closed ring seen as worn, 34 cm wide (waist size), 5 cm tall: thick black leather, a plain silver buckle, a row of black keepers. Nothing attached to it.
3. Black leather pistol holster for the right hip, 22 cm tall: a closed flap, a pistol grip showing at the top, a belt loop at the back.
4. Black radio pouch with a handheld police radio in it, 18 cm tall: a short stub antenna, a belt loop at the back.
5. Black handcuff case, 10 cm tall: a closed flap with a snap, a belt loop at the back.
6. Short black police baton, 50 cm long, 3 cm thick: a side handle near one end; in the side view it hangs downward.
Style: stylized low-poly game asset, flat-shaded facets, clean simple shapes, bold readable silhouette, solid flat colours with clearly separated material regions (navy cloth, white cloth, black leather, metal). No textures, no wear, no badges, no logos, no writing.
Rendering: flat even studio lighting, no cast shadows, no reflections, plain light grey background, wide empty spacing between objects, nothing touching or overlapping.
No text, no labels, no numbers, no arrows, no measurements, no hands, no people.
```

### 12.8 Calm Waters' accessory sheet

```
Orthographic product reference sheet, a technical turnaround for 3D modeling. Portrait page, 6 rows, 2 columns.
Each row is ONE object: its FRONT view in the left column, its SIDE view in the right column (the same object rotated 90 degrees, same scale, same vertical alignment). All six objects are drawn at the same real-world scale, relative to each other.
Rows, top to bottom:
1. Tactical combat helmet, 24 cm across, 18 cm tall: matte grey shell with side rails, protective goggles with dark lenses pushed up and resting on the front of the helmet, a black chin strap hanging open. Empty, no head inside.
2. Plate-carrier armour vest, 40 cm wide, 45 cm tall, seen as worn but empty: a dark red-wine front plate panel and a matching back panel, joined by black shoulder straps and side straps, open in the middle where the body would be, three flat magazine pouches across the front.
3. Pair of knee pads, each 12 cm wide, 18 cm tall: a hard rounded grey cap over a black padded base, two black elastic straps; draw ONE pad, front and side.
4. Tactical belt laid out as a closed ring seen as worn, 34 cm wide, 5 cm tall: black webbing, a flat metal quick-release buckle. Nothing attached to it.
5. Pair of small black belt pouches side by side, each 10 cm tall, with a belt loop at the back.
6. Round fragmentation grenade with its lever and ring pin, 10 cm tall, hanging from a short black clip.
Style: stylized low-poly game asset, flat-shaded facets, clean simple shapes, bold readable silhouette, solid flat colours with clearly separated material regions (grey shell, red-wine cloth, black webbing, metal, dark lens). No textures, no wear, no badges, no logos, no writing.
Rendering: flat even studio lighting, no cast shadows, no reflections, plain light grey background, wide empty spacing between objects, nothing touching or overlapping.
No text, no labels, no numbers, no arrows, no measurements, no hands, no people.
```

### 12.9 The Bunsen Burners' accessory sheet

```
Orthographic product reference sheet, a technical turnaround for 3D modeling. Portrait page, 6 rows, 2 columns.
Each row is ONE object: its FRONT view in the left column, its SIDE view in the right column (the same object rotated 90 degrees, same scale, same vertical alignment). All six objects are drawn at the same real-world scale, relative to each other.
Rows, top to bottom:
1. Biker's leather vest, 44 cm wide, 55 cm tall, seen as worn but empty: worn brown leather, sleeveless, open at the front with no buttons, a turned-down collar, two small chest pockets; on the back a plain curved blank strip near the bottom hem (a bottom rocker with no text). Front view shows the open front, side view its profile.
2. Bandana tied on the head as a skullcap, 20 cm across, 10 cm tall: brown cloth tight over the crown, a small knot at the back with two short tails. Empty, no head inside.
3. Black leather biker belt laid out as a closed ring seen as worn, 34 cm wide, 4 cm tall: a heavy square steel buckle. Nothing attached to it.
4. Wallet chain, 35 cm long: a heavy steel chain hanging in a loose U, a clip at one end and a small black leather wallet at the other.
5. Knife in a brown leather belt sheath, 25 cm tall: a black handle showing above the sheath, a belt loop at the back.
6. Pair of black fingerless leather gloves; draw ONE glove, back of the hand and side, fingers straight.
Style: stylized low-poly game asset, flat-shaded facets, clean simple shapes, bold readable silhouette, solid flat colours with clearly separated material regions (brown leather, brown cloth, black leather, steel). No textures, no wear marks, no patches with symbols, no logos, no writing.
Rendering: flat even studio lighting, no cast shadows, no reflections, plain light grey background, wide empty spacing between objects, nothing touching or overlapping.
No text, no labels, no numbers, no arrows, no measurements, no hands, no people.
```

### 12.10 The Corporation's accessory sheet

```
Orthographic product reference sheet, a technical turnaround for 3D modeling. Portrait page, 6 rows, 2 columns.
Each row is ONE object: its FRONT view in the left column, its SIDE view in the right column (the same object rotated 90 degrees, same scale, same vertical alignment). All six objects are drawn at the same real-world scale, relative to each other.
Rows, top to bottom:
1. Black single-breasted suit jacket, 46 cm wide, 75 cm tall, seen as worn but empty: slim cut, notch lapels, two buttons closed, long sleeves, a flap pocket on each side, hem at the hips. Front view buttoned, side view its profile.
2. Black wraparound sunglasses, 15 cm wide: thin black frame, dark lenses, straight arms.
3. Security earpiece with a coiled clear tube, 25 cm long: a small black ear bud, the transparent coiled tube hanging down from it.
4. Black leather shoulder holster harness laid out as worn, 40 cm wide: two straps crossing at the back, a holster under the left arm with a pistol grip showing.
5. Plain black leather dress belt laid out as a closed ring seen as worn, 34 cm wide, 3.5 cm tall: a small silver buckle. Nothing attached to it.
6. Black aluminium briefcase, 45 cm wide, 33 cm tall, 10 cm thick: a top handle, two silver latches.
Style: stylized low-poly game asset, flat-shaded facets, clean simple shapes, bold readable silhouette, solid flat colours with clearly separated material regions (black cloth, black leather, dark glass, clear plastic, silver metal). No textures, no wear, no badges, no logos, no writing.
Rendering: flat even studio lighting, no cast shadows, no reflections, plain light grey background, wide empty spacing between objects, nothing touching or overlapping.
No text, no labels, no numbers, no arrows, no measurements, no hands, no people.
```

### 12.11 Where the art is, and the first Tripo generation (2026-11-19)

The bare Standards (both sexes, the four factions) and the four accessory sheets are on the Director's disk, in
`REFERENCES/ACTORS/ENEMIES/` and `REFERENCES/ACTORS/ENEMIES/ACESSORIES/` (local, like all of `REFERENCES/`). **One Tripo generation is left this
month: the Director makes the male standard guard** (`cop_male_front.jpg` + `cop_male_side.jpg`), so the engine can start on a
second body and the placeholder guards (`agent_live_enemy_white.glb`, §7) can retire: step E-2.

### 12.12 The guard skinned on the Agent's skeleton (2026-11-19)

The month's Tripo generation came without the parts split and without the auto-rig (no credits until December):
`ASSETS/MODELS/actors/enemies/FID/guard_male/source/tripo_cop_male_no_rig.glb`, one mesh, 19 765 triangles, 1.0 m, no material. Laid over
`MALE_AGENT_BASE` the silhouettes coincide front and side (the art was an edit of his image), so **`tools/asset_generation/tripo/
enemy_skin_from_agent.py`** gives it the Agent's 65-joint armature and copies his skin weights to the nearest surface (4 influences,
normalised): 10 971 vertices, none unweighted. The bank's `walk` plays on it in the four facings at the game camera with no tear
(Blender, `temp/enemies/`). Open: the light build (~5 k), the palette by region, the separable pieces (cut by region), then E-2.

### 12.13 The guard on the board (2026-11-19): E-2's first slice BUILT

- **The light build:** `tools/asset_generation/tripo/enemy_light.py` decimates the skinned guard to 5 000 triangles and colours it
  by REGION, one material each (the bone that weighs most on a face: head = skin with the crown and the back as hair, the collar
  set apart from the neck; torso and arms = shirt; hips and legs = trousers; feet = shoes), from a palette file
  (`enemy_palette_fid_male.json`). It keys one rest frame, since Godot gives a GLB an AnimationPlayer only when it carries a clip.
  Output: `ASSETS/MODELS/actors/enemies/FID/guard_male/game/ENEMY_FID_MALE_LIGHT.glb`. The stripe on the trousers and the face are not painted; a few
  collar faces at the nape still take the skin colour (hidden at the game's size).
- **The engine:** `ActorMesh3D.TRIPO_BY_FAMILY` puts that body on the rank-and-file family (`_enemy_white`), playing the male
  Agent's game clips; `agent_live_enemy_white.glb` is no longer read. The officers kept the old Agent's rig until 2026-12-19,
  when it was deleted; their own body is §6's.
- **Checked:** PLAYGROUND's nine guards boot on it with no error; capture `capture.py --map PLAYGROUND --still guard_7 --mode detail
  --view all` (the map's automatic `guard_<n>` anchors); `verify.py smoke` green. **Not measured:** the Moto with ten actors on two
  different Tripo bodies (the memory per distinct model, §7).

### 12.14 The guard's painted texture (2026-11-19)

The five flat region colours became one atlas painted from the reference sheet (`REFERENCES/ACTORS/ENEMIES/`), by
`tools/asset_generation/tripo/enemy_texture.py` run on enemy_light.py's output. The atlas is 2:1: the LEFT square is the head on a
cylindrical projection about the neck (the face upright and frontal at its centre, the seam down the back), for the Director to
paint by hand; the RIGHT square is the body (smart projection). The paint is a function of each texel's position at rest, read
from the bones: chest pockets with flaps, placket and buttons, epaulettes, collar, cuffs, the white undershirt at the collar's
opening, the trousers' waistband and white side stripe, the crease, the shoes' soles, the hairline. The per-face regions of
enemy_light.py are settled again per texel at the neck (the collar measured on the source: it stands 0.06-0.10 m out up to
0.855 m and rises at the back), at the waist (the shirt's hem weighs on the hips bone) and at the wrists.

- Master: `ASSETS/MODELS/actors/enemies/FID/guard_male/textures/enemy_fid_male_master.png` (2048 x 1024); the GLB carries it at 1024 x 512.
- Face file: `ASSETS/MODELS/actors/enemies/FID/guard_male/work/FACE_PAINT_ENEMY_FID_MALE.blend` (the mesh at rest wearing the master by path: Image > Save writes the
  master). A rerun of enemy_texture.py KEEPS the master's head square (`ENEMY_TEX_FORCE=1` repaints it and loses the hand paint).
  The face goes into the GLB by rebuilding the chain from the source (`enemy_skin_from_agent.py` -> `enemy_light.py` ->
  `enemy_texture.py`; the intermediates live in `temp/`): the body is repainted, the head kept.
- Seen on the board in four views (`capture.py --map PLAYGROUND --still guard_7 --mode detail --view all`). Not measured on the
  Moto (one 1024 x 512 texture, below the 5 % rule).

**The face (2026-11-19, later).** The head square now uses the male Agent's FaceUV (`face_uv_map.py`, `male_faceuv.json`): the enemies
share his silhouette, so his painted `male_face_master.png` is the layout an enemy face is drawn on (test-fitted: his face on the
guard lands eyes, nose and mouth in place). The Director draws the guard's face from it (Nano Banana, then by hand) as a 2048 x 2048
`painted/ENEMIES/FID/enemy_fid_male_face.png`; `enemy_texture.py` drops it into the head square, replacing skin and hair only (the collar stays
the shirt's). Without it the script writes `painted/ENEMIES/FID/enemy_fid_male_face_guide.png`. The Agent's master is bald (his hat covers it):
an enemy face image must carry the hair too.

**The face prompt (Nano Banana 2, 2026-11-19).** Input: the male Agent's `male_face_master.png` (2048 x 2048).

> Edit this image. It is a flat, unwrapped face texture for a 3D game character: keep it EXACTLY the same layout, the same square
> size, the same flat front-facing projection, and every feature at the same position and size: eyes, eyebrows, nose, mouth, ears,
> jawline, cheeks. Keep the same painted, soft stylised look and the same flat even lighting with no shadows from a light source.
> Change only the person: a Black man in his thirties, dark brown skin (#8d5a3b), clean-shaven with no beard, no moustache and no
> stubble, a calm stern expression, dark brown eyes, short black eyebrows. Add short black hair, a close crop with a clean straight
> hairline, covering the whole top, the sides above the ears and the back of the head down to the nape, the hair filling the upper
> part of the square the way a scalp unwrapped around the head would. Skin everywhere else, the same tone to every edge of the
> image. No background, no border, no text, no shading of a 3D head: it must stay a flat texture map.

**The face installed (2026-11-19).** The Director's face, `painted/ENEMIES/FID/cop_male_face_master.jpg` (1024 x 1024, from the prompt
above), goes in with `ENEMY_FACE=<file>`. The guard's head is a little taller than the Agent's, so its crown lies past FaceUV's top:
those texels are clamped to the square's top edge, and the edges (the crown's row, the back seam's column above the nape) and the
generated crown are painted hair, so a face image that paints only the hairline band still gets a full crop.
**The face aligned (2026-11-19, the Director: eyes and nose landed low).** The guard's head sits 2.0 cm higher and 1.3 cm forward of
the Agent's: `enemy_texture.py` moves FaceUV by the offset between the two nose tips (the Agent's measured on AGENT_MALE_LIGHT.glb).
The neck under the jaw shares the jaw's texels on a cylinder, so faces below the chin (nose - 5.5 cm) and below FaceUV's floor go to
the body's square.

**Where an enemy's files live (the Director, 2026-11-19): one folder per faction.** `ASSETS/MODELS/props/tripo_enemies/<FACTION>/`
(Tripo's raw generations) and `ASSETS/MODELS/actors/agent/<fig>/textures/ENEMIES/<FACTION>/` (the face, the master, the guide); the FID's
folder is `FID`.

**The master is the Director's (2026-11-19).** The game reads the guard's painted atlas itself
(`actors/enemies/FID/guard_male/textures/enemy_fid_male_master.png`, `ActorMesh3D` `TRIPO_BY_FAMILY` `atlas`), replacing the copy
inside the GLB, so his Photoshop save reaches the board when Godot reimports it (its `.import` is versioned: mipmaps + VRAM
compression); Blender's paint file links the same PNG (Image > Reload). `enemy_texture.py` keeps an existing master and only
rebuilds the GLB around it (`ENEMY_TEX_FORCE=1` repaints it and loses the edit). Proved on the board: the master inverted, the
guards drew inverted; restored, normal. The cost: the script's rules (collar, stripe, pockets) are frozen in the PNG from now on.

**Head and uniform are two maps (2026-11-20, the Director).** The one 2048 x 1024 atlas is split into
`textures/enemy_fid_male_head.png` (the head on the male Agent's FaceUV) and `textures/enemy_fid_male_body.png` (the uniform), 1024 x 1024
each, cut losslessly from his edited master (the master and its copy inside the GLB are gone; his `.psd` stays his). The GLB carries two
materials, `Enemy_head` and `Enemy_body`, each with its u stretched back to 0..1; `ActorMesh3D`'s `maps` names the PNG per material
(the carried weapon keeps its own texture: before this it was given the atlas too). So a face and a uniform swap apart: N heads x M
uniforms, never N x M atlases. The MESH is still one piece: a head shared by two different bodies needs a standard neck ring (same
height, vertices and weights; the collar covers the cut) and waits for the second enemy body.

**Head and body are two meshes, the head Tripo's own piece (2026-11-20, the Director: "de maneira efetiva e completa").** Tripo models
the head and neck as a loose piece (the eyes two more inside it). `enemy_light.py` marks it before the decimation (a vertex group;
the collapse never joins two pieces) and gives its faces skin or hair only; nothing else is (the hands are `Enemy_hands`, skin's
colour; what the neck bone weighs on outside the piece is the collar). `enemy_texture.py` puts the whole piece on the HEAD map:
FaceUV for the face, and the neck below the chin, which falls on the face's own texels on FaceUV's cylinder (the streaks of
2026-11-19), on a band of their own under the face (same angle, height along the neck). Only BELOW the chin: moving every downward
face under the nose too took the lips' and the chin's undersides off FaceUV and broke the mouth (measured and reverted the same day).
`ENEMY_NO_CARRY=1` keeps the maps as they are when they already fit the layout. The GLB carries two meshes,
`Head` and `Body`, on one skeleton; the paint file the same. When the layout changes under the Director's maps, his paint is
CARRIED across triangle by triangle from the GLB being replaced (same rest geometry, matched by centroid; `ENEMY_REPAINT_BODY=1`
carries the head only and paints the uniform afresh), and a head-piece triangle the old layout had on the body map takes the skin of
his lower face. The chain: `enemy_skin_from_agent.py` -> `enemy_light.py` -> `enemy_texture.py`, intermediates in `temp/enemies/`.
Left: the `Icosphere` (42 vertices, no parent) that rides in the light GLB since the first build.

**The triangle under the chin was FaceUV's axis (2026-11-20).** FaceUV is a cylinder about the head's vertical axis, and on the guard
that axis (y -0.022) runs 6 mm behind the throat's front (-0.028): every face within a few centimetres of it spans 25-60 % of the
map's width (measured per face) and shows as a flat triangle without texture, which no painting could fix (a checker on the head
showed it). Fix in `enemy_texture.py`: faces under the jaw within 4.2 cm of the face's midline axis (the nose's x, so both sides cut
alike; the chin's front and the lips start at 4.3 cm) join the neck band, and the band is unrolled about the NECK's own axis (between
the Neck and Head bones) with its height along the profile (z plus the distance from that axis), so the jaw's underside is a strip
and not a line. Overlap in the band 1246 -> 360 texels; FaceUV itself unchanged (the Director's PSD stays aligned). What is left is
paint: the band's top now holds the jaw's underside, to be blended into the chin's lower edge (a transparent layer for the PSD,
`work/enemy_fid_male_head_chin_blend_layer.png`, made by a 3-D seam blend: within 12 mm of the seam a band texel takes the colour of
the nearest FaceUV texel).

**The jaw's sides went back on the face (2026-11-20, the Director's dot test).** He painted red and blue spots on the map's jaw
beside the chin and a green one on the chin: only the green showed on the head. The 4.2 cm circle had taken the jaw's sides too,
16 faces that look OUT (normals' z -0.17 to -0.58), not only its underside, 9 faces that look DOWN (-0.76 to -0.99), so the face
painting's jaw fell on no triangle and the jaw showed the band's flat brown. Now a near face joins the band only when its normal's
z is under -0.7 (`UNDER_JAW_NZ`); the jaw's sides are on FaceUV, where the painted face already has them, and its underside stays
on the band (no fans: a checker shows the band's stripes under the chin). The band's height range is taken over the whole lower
head (below the chin or near the axis, whichever way a face looks), so which near faces join it never rescales it: the 59 faces
that stay on the band keep their texels exactly (0 texel shift measured) and the paint in it stays put. Rebuilt with
`ENEMY_NO_CARRY=1`: a carry would have copied the band's brown over the painted jaw. A test build to another path must also set it
(that path's GLB from an earlier test is the "old layout" the carry reads, and the maps are rewritten).

**Open at the close of 2026-11-20:** the Director, after the jaw fix: "de novo o problema é a projeção", without saying where. The
measured candidates (downward faces still on FaceUV, the nose's underside and the mouth's slit; the band's seam under the jaw; the
jaw's stretched sides; FaceUV's single axis 6 mm behind the throat) are in `PROMPTS/DONE/RESUMO_SESSAO_2026-11-20_GUARD_HEAD_MAP.md`.
He named it the same evening: the abrupt cut under the chin (the next paragraph).

**The neck hangs below the jaw line; the band is retired (2026-11-20, later; the Director: "a imagem está correta, mas não existem os
polígonos certos mapeados").** His map paints the skin under the jaw's outline, and no triangle read it (four test spots painted
there showed nowhere on the head), while the jaw's underside and the neck read a band at the map's foot: the paint stopped dead
along the jaw. `enemy_texture.py` (`_neck_layout`) now unrolls the neck DOWNWARD FROM THE SEAM it shares with the face. The seam's
vertices (the jaw's lower border, then round the nape) keep their FaceUV texels on both sides, so the paint crosses it. The seam
must run one way across the map: where it turns back, the face triangle wedged into the neck there (two of its sides on the seam)
joins the neck (two on the guard: the neck's side under each jaw angle, normals' z -0.29). Round the neck, the vertices come from
a Tutte embedding with mean-value weights (the seam at its u, the open foot at the seam's u for the same angle round the neck's
axis, the cut down the nape on the map's two edges). Down the neck, a vertex hangs below the seam's curve at its own u by its
distance from the seam, at FaceUV's own height scale where it leaves the seam and squeezed toward the map's foot below (the
collar hides the lower neck): `v = 0.004 + A exp(-K d / A)`, `A` the seam's v at that u minus 0.004, `K` FaceUV's v per metre.
A vertex that still turns a triangle over moves into its ring's kernel. The build FAILS LOUDLY when the neck is not one annulus
under one seam, when the seam turns back with no triangle to absorb, or when a neck triangle stays turned over or covers another
(the head map's other overlaps, FaceUV's own folds under the nose and in the ears, are not this rule's). Measured on the guard:
seam 17 vertices, 2 triangles absorbed, 3 vertices moved, the neck on 154 845 texels (the band had 32 636, 672 of them doubly
covered), 0 overlaps, every other FaceUV triangle unchanged to the bit. Dot test (`temp/enemies/neck_hang/`): the four spots
under the jaw now land under the jaw; the red, blue and green ones stay where they were. Rebuilt with `ENEMY_NO_CARRY=1` (the
maps already hold the paint; a carry would have copied the band's brown into the area under the jaw); head and body maps
untouched (md5); `verify.py smoke` green; the board draws him in all four views. What is left: the lower neck reads the map's
bottom rows squeezed, so the skin's grain shows as fine vertical streaks in the collar's V; the band's old area at the map's foot
is now the hidden lower neck. The UV guide for the PSD (`work/enemy_fid_male_head_uv_guide.png`, cyan FaceUV, orange the neck) is
redrawn on this layout; the one inside his PSD is still the old layout.

**The collar's streaks are the Director's to paint (2026-11-20, the same evening: "Deixa, eu pinto").** The layout stays. Where,
measured on the installed map (`temp/enemies/neck_hang/neck_squeeze_zone_sheet.png`, the zone tinted on a copy of his map and
rendered on the model): on the neck a map pixel covers up to 13.8 times more height than width, and up to 17 mm of neck height per
pixel row (0.17 mm on the face). 2x or more on rows y 835-1012 of the 1024 map (the PSD is 1024 too), 4x or more on 873-1012, 8x or
more on 978-1012. The collar's V shows the 2-4x zone above and the 4x-and-more zone at its tip. A tone smooth along each row (no
pores, no detail across the row), carried down to the map's bottom edge, takes the streaks away; nothing in the code changes.

**The uniform re-cut, baked from the Tripo source and painted by piece: INSTALLED (2026-11-22).** The request, 2026-11-21:
*"Falta corrigir o defeito na gola da camisa. E eu queria dar uma geral na roupa como um todo, acho que está com baixa resolução e
qualidade ruim."* A prototype was built in `temp/` and shown to the Director. His ruling on 2026-11-22: *"Deixa sem a camiseta.
Queremos usar a cabeça em outros corpos. Possivelmente ainda vamos melhorar o uniforme, mas por enquanto vamos assim mesmo. Pode
instalar no game."*

- **What was wrong (measured on the installed guard):**
  - The smart projection cut the uniform into 838 islands (332 of them a single triangle) on 26 % of its 1024 map: about 6 texels
    per figure-centimetre, against the face's 33.
  - The paint placed the pockets, the placket and the buttons by bone rules, beside the ones Tripo modelled.
  - The collar's defect: the V rule painted skin and the undershirt's white on the collar's inner faces, and a ragged, darker yoke
    band ran under it.
  - The actor shader lights only 0.72-1.0 of the albedo, so a uniform's volume must be painted into its map.
  - The fine streaks on the neck inside the V are the head map's squeezed rows, the Director's to paint (the paragraph above);
    nothing about them changed.
- **What `enemy_texture.py` does now.** The head map's code is unchanged: FaceUV and `_neck_layout`; the Head mesh in the GLB is
  identical to the bit. The uniform map is `tools/asset_generation/tripo/enemy_uniform.py`, 2048 x 2048, in three steps:
  1. **Layout.** Tripo's 50 loose pieces are classified: the shirt, the trousers, 2 shoes, 2 hands, 2 pockets, 2 flaps,
     2 epaulettes, 11 buttons, 26 laces and the right leg's piping.
     - The pieces are cut into panels where a tailor sews: the sleeves (by the skin weights), the torso's front and back (at the side
       seam), the collar, the two legs, the soles, the hands' back and palm, and the wrist caps.
     - Each panel is cut open into a disk along shortest paths (a sleeve under the arm, a leg on its inside) and unwrapped angle
       based at one density (soles 0.35 of it, laces 0.5, hands 0.8). It is then stood upright and packed. The buttons share one
       patch, the laces another.
     - Result: 133 islands on 52.7 % of the map, a median of 17.1 texels per figure-centimetre (2.8 times the old map).
     - Stretch: median 1.12. Above 2x: 1-2 % of the garments' triangles, 12 % of the shoes', and most of the buttons' and laces'
       stacked patches.
  2. **Bake.** The Tripo source (`source/tripo_cop_male_no_rig.glb`, 19 765 triangles; now a build input, versioned) is baked
     selected-to-active with Cycles: ambient occlusion at 7 cm and at 1.2 cm, and the source's normal.
  3. **Paint.**
     - The colour of each piece, times the occlusion, the fold detail and a sky term; ridges lighter, creases darker.
     - A poplin grain on the shirt, a twill on the trousers.
     - Stitches on the pockets, the flaps, the epaulettes, the waist and the hems, and the placket's two lines either side of the
       buttons' line.
     - A highlight on each button.
     - The left stripe along the slit Tripo left there (the right leg has a piping piece).
     - Every empty texel takes its nearest island's colour.
     - No undershirt, because the head goes on other bodies.
- **The command:** `Blender -b -P enemy_texture.py -- <light.glb> <out.glb> <palette.json> <master.png> <source.glb>
  [paint.blend]`.
  - The source argument is new and required.
  - The palette's optional keys are `stripe`, `buttons` and `laces`; `undershirt` is gone.
  - A map is now kept per map:
    - The head map is kept whenever it exists.
    - The uniform map is kept too, unless `ENEMY_REPAINT_BODY=1` (with or without a carry) or `ENEMY_TEX_FORCE=1`.
    - A kept uniform map of another size stops the build.
  - The carry reads each old map at its own size.
  - The GLB's two copies are 512 x 512 each, previews only. Godot extracts them uncompressed and keeps them loaded with the scene,
    so the uniform's copy did not grow with its map.
- **The build:**
  - Flags: `ENEMY_NO_CARRY=1 ENEMY_REPAINT_BODY=1`.
  - Inputs: `temp/enemies/split/light_flat.glb`, `enemy_palette_fid_male.json`, the textures' master name, the source and the paint
    file.
  - About 1.5 min on the Mac. Two runs gave the same GLB and the same map, byte for byte.
  - His head map is untouched (md5 `3065c19d…`).
  - The Body keeps its 4 452 triangles, their corners and their skin weights. It has 3 594 vertices instead of 5 644, because there
    are fewer UV splits.
- **Checked:**
  - The installed uniform renders the same as the prototype (`temp/enemies/uniform_install/renders/cmp_*.png`).
  - The board draws him in four views with no error (`capture.py --map PLAYGROUND --still guard_7 --mode detail --view all`; sheet
    `temp/enemies/uniform_install/board_guard_7_before_after.png`).
  - `verify.py smoke` is green.
- **Cost:** the uniform map imports at 2.67 MiB (ETC2 / S3TC with mipmaps) against 0.67 MiB, so +2 MiB of GPU memory per body.
  That is under the 5 % rule and was not measured on the Moto.
- **Left open:**
  - A new body's pieces must be checked against `_kind_of`. Its thresholds are measured on this guard, and the build stops unless it
    finds exactly one shirt and one trousers piece.
  - The shoes' stretch.
  - The packing (it could reach about 60 %).
  - The right piping's top end makes a small white tick at the waistband (Tripo's piece).
  - The Director may improve the uniform later.
  - The stray `Icosphere` still rides in the GLB.

### 12.15 The first THUGS: one Tripo stack cut into four, on the Agent's skeleton, painted from the sheet, on the board (2026-12-02)

The Director drew four characters of the common pool in one reference sheet, stacked from the top down
(`REFERENCES/ACTORS/ENEMIES/THUGS1_front.png` and `THUGS1_side.png`, 894 x 5121 each), and Tripo made them as ONE model:
`ASSETS/MODELS/actors/enemies/shared/source/THUGS1.glb`. It is one mesh, 1.0 m for the whole stack, with no UV, no material and no
rig. It had been saved in the FID guard's `source/` by mistake and was never versioned there; `model_paths.enemy_shared()` names its
folder now. His names, from the top:

| Body (the map's name) | Folder | Who (§4.1) | Agent base |
|---|---|---|---|
| `biker_female` | `BUNSEN/biker_female` | the Bunsen Burners' Prospect, the woman (§12.5) | female |
| `biker_male` | `BUNSEN/biker_male` | the Bunsen Burners' Prospect, the man (§12.5) | male |
| `soldier_male` | `CALM_WATERS/soldier_male` | Calm Waters' Operator (§12.4) | male |
| `corp_male` | `CORP/corp_male` | the Corporation's Operative (§12.6) | male |

Each folder holds `game/ENEMY_<NAME>_LIGHT.glb` and `textures/enemy_<name>_body.png`, the one map (1024 x 1024).

**The chain: three tools in `tools/asset_generation/tripo/`.** Each tool's header has the detail.

1. **`enemy_split_stack.py` (new): cut and fit.**
   - It cuts the stack at its gaps. Each figure is one closed shell.
   - 40 loose pieces of up to 8 vertices (124 vertices in all) are reconstruction debris and are dropped.
   - 4 small pieces are kept with the figure whose height band holds them.
   - It checks that each figure faces -Y as the Agent does (the toes against the heels); a figure is never turned.
   - It scales each figure to its Agent base's height: x4.26, x4.29, x4.33 and x4.42. A figure is not the stack's height over four.
   - It centres each figure on the Agent's body in x and y only, by a point-to-surface fit between the ankles and the chin. The
     figures moved 23-27 mm in y; the median distance to the Agent's surface is 13-16 mm.
   - The scale is never fitted: a fitted scale would shrink a thick jacket onto the Agent's shirt.
2. **`enemy_skin_from_agent.py` (§12.12's tool): the Agent's skeleton and weights.**
   - Each figure gets the 65 joints and the Agent's weights, with 0 vertices unweighted.
   - **The limb check, new, only REPORTS.** It counts a vertex of one limb that carries another limb's weight: an arm on a thigh is
     the hand that would tear off in the walk.
   - Its first version read the distance to the bare bone segment and flagged 39 of the soldier's vertices. The trousers' surface
     beside a hand is 2 cm from the finger bones and 8 cm from the thigh's axis. "Repairing" those weights toward the thumb made a
     sheet of trousers fly with the hand in the run; that was seen in the renders and reverted.
   - It now reads each bone's CAPSULE: the segment minus the radius measured on the Agent. The four THUGS and both Agent bases carry
     no crossed vertex.
   - The red case: the soldier's left hand pushed 3 cm toward his thigh gives 68 crossed vertices; 2 cm gives none.
   - Walk and run play in the four facings with no tear on all four (Blender renders, `temp/enemies/thugs1/clips/`).
3. **`enemy_sheet_paint.py` (new): the light build and its map.**
   - The build: decimated to 5 000 triangles (from 11.6-14.6 k), four influences, smart-projection UVs, one material `Enemy_body`,
     one keyed rest frame.
   - The map is the Director's drawing PROJECTED onto the model at rest.
   - **The fit.** The drawing is laid on the model per view by silhouette overlap (intersection over union): the model's height to
     the figure's rows, a zoom per axis (0.92-1.08) and a shift in whole pixels. The side drawing's facing is the one that overlaps
     best. Tripo's models are deeper and wider than their drawings, because it follows the front. Front / side IoU:

     | Body | Front | Side |
     |---|---|---|
     | biker_female | 0.914 | 0.913 |
     | biker_male | 0.911 | 0.900 |
     | soldier_male | 0.909 | 0.904 |
     | corp_male | 0.922 (0.847 before the zoom) | 0.919 |

   - **The projection.**
     - Each texel is painted by the views that see it squarely: weight cos^4, nothing from 54° off (0.12).
     - A depth buffer per view keeps what is covered unpainted.
     - Only texels inside the drawing's silhouette are painted; the silhouette is eroded 2 px so the background's fringe stays off.
     - The side views paint only the head, the neck and the lower body; the arms and the torso take the front alone.
     - In each view, the lower body is not painted within 24 px of the model's arm.
   - **The fill.** What no drawing sees squarely (the back, the armpits, between the legs) is filled by diffusion over the mesh's
     faces, within one body part: the head; the neck with the collar; the torso with the shoulder bones; each arm; the lower body.
     Each face is weighted by how squarely it was seen. A face no part reaches takes the nearest seen face's colour.
   - **The rules learned on THUGS1, each from a defect seen in a render:**
     - The side sheet has a thin line at a pasted tile's edge (column 603), which broke the figure's box. The mask is now opened
       by 2 px.
     - The side drawing's arms hang along the body, while the model's stand out as in the front. The side views painted the hands
       blue with the trousers, and the torso's flanks with the drawn sleeve's shadow, which the fill spread over the whole back.
       Hence the arms and the torso from the front only.
     - The drawn hands left skin streaks down the thighs; hence the arm guard.
     - A dark star on the back came from the shoulder bones counted as the arm; they belong to the torso.
     - A ponytail was smeared on the back; under cos^4 0.12 a view does not paint.
   - **The map is a PNG the game reads itself** (`TRIPO_BY_FAMILY` `maps`), so a hand edit reaches the board on save; the GLB
     carries no image.
   - **A rerun never overwrites an existing map**, which may carry the Director's hand paint; `ENEMY_PAINT_FORCE=1` repaints it.
     There is no paint `.blend`: the PNG is the file to paint.

**The engine.**
- **A body is chosen per guard by the map.** `actors.bodies` maps a guard's index in `patrols`, as a string (the indices `officers`
  lists), to a body name.
- **How it reaches the guard.**
  - It is saved and loaded with the section (`map_sections_v1.gd`).
  - It is carried to `MapCompiler._build_enemy_defs` (`guard_bodies`) and to `GuardEnemy.body`, set before `attach_pose`.
- **The name** is a `TRIPO_BY_FAMILY` family without its "_". `_biker_female` plays the female Agent's game clips; the three men
  play the male's.
- **A name the table does not hold** is a loud `push_error`, and the guard keeps the FID's uniform.
- **A body set on an officer** wins over the officer's rig.
- **This is E-2's "body by map data" (§7).** Faction and rank still have no rules: the four keep `faction = &"agency"`; only their
  look changed.
- **PLAYGROUND:** `"bodies": {"4": "biker_female", "6": "biker_male", "7": "soldier_male", "8": "corp_male"}`, at the anchors
  `guard_4`, `guard_6`, `guard_7` and `guard_8`. The other guards keep the FID guard, and guard 5 is the officer.

**Checked:**
- **`mapfile_roundtrip_selftest` Test 7.**
  - The bodies survive a save and a load.
  - `_build_enemy_defs` gives guard 2 its body and guard 1 none.
  - A map with no bodies gains no key.
  - Red first: without the section's line it fails ("bodies did not survive").
- **On the board.** `capture.py --map PLAYGROUND --still guard_<n> --mode detail --view all` for 4, 6, 7 and 8, with no error in the
  logs; sheet `temp/takes/thugs1_on_board.png`.
- **A bad name.** A misspelled body in the map prints the ERROR, and the guard is drawn in the FID uniform.
- **`verify.py` smoke:** green.
- **`look` was not run:** the change to PLAYGROUND's look is intended, so the light gate's baseline would differ by design.

**Cost** (under the 5 % rule; not measured on the Moto):
- Each map imports at 0.67 MiB (ETC2 / S3TC with mipmaps, 1024 x 1024 RGB); each mesh at ~0.2 MB.
- PLAYGROUND now holds five distinct Tripo enemy bodies (the FID guard and these four). Their memory per distinct model is what §7
  still owes.
- The female body loads the female Agent's clip set too.

**Left open:**
- The three men show a tan patch at the back of the collar and the nape; the woman's collar has a pinkish patch. The cause is not
  isolated; the neck part holds the skin and the collar together.
- The drawings' own shading is baked into the albedo.
- The faces are the drawing's, at the sheet's resolution; the Director may paint them on the PNG.
- Faction, rank and the clothes' palette per actor are E-2's other half.

### 12.16 Painting by Tripo's segments, and a thug to take the club (PLANNED 2026-12-04, next session)

The Director had Tripo segment THUGS1: `ASSETS/MODELS/actors/enemies/shared/source/THUGS1-Segmented.glb` (63 parts, same stack
and placement as `THUGS1.glb`; no material, no UV). Per figure it gives the head, the torso garment, each sleeve, the trousers,
each shoe, each hand, and small parts (eyes, buttons, the first one's ponytail). Numbered render: `temp/thugs_seg/segments_front.png`
(disposable; remake it by importing the GLB and colouring each part).

Why: `enemy_sheet_paint.py` GUESSES the regions it fills within (head, collar, torso, arms, lower body) from geometry, which is
where §12.15's defects come from (skin streaks on the trousers, the sleeve's shadow on the torso). The segments are the real
regions.

The workflow (proposed, the Director rules the painting mode at its start):
1. **Label the parts.** A table per figure, part index -> slot (`head`, `torso`, `sleeve_l/r`, `trousers`, `shoe_l/r`,
   `hand_l/r`, `detail`), written by a script from the parts' bounding boxes and checked on the numbered render.
2. **Carry the labels** onto each skinned, decimated thug (its topology is not Tripo's): every face takes the label of the
   nearest segment surface at rest, inside the figure's own slice of the stack (index 0 = top, as `enemy_split_stack.py`).
   Stored as a face attribute; checked by a render coloured by label.
3. **Paint within the labels** (`enemy_sheet_paint.py`, a `--segments` mode replacing its geometric parts): each slot takes only
   the views that work on it (sleeves and torso the front, as now), and the diffusion fill never crosses a label. Two modes on
   the table, the Director's choice: (a) the drawing projected per piece (keeps prints and drawn shading), (b) a flat colour per
   piece from the sheet's mean, editable in a JSON without touching the map. Maps are never overwritten (`ENEMY_PAINT_FORCE=1`).
4. **All four figures** rendered in the four game facings and shown before installing.

Then the club test (MOVEMENT, the right swing): a thug facing the Agent in a COPY of `SEQ_swing_right_club_25_MALE.blend`
(temp/, never his file), at the distance where the club's head meets him at the impact (frame 15); a bank hit clip
(`hit_to_side`, `hit_to_head`, `hit_to_body_01/02`, `hit_to_stomach`; `defeat_02/03` for a fall) retargeted to his skeleton
(same Mixamo rig) and started at 15; rendered at the game camera and half speed for the Director to choose the reaction.
The swing's scratch scripts (`refine.py`, `glue_return3.py`) still wait to be ported into `club_swing.py` when he closes it.

**The club test run 2026-12-12 (`tools/asset_generation/weapons/club_hit.py`, biker_male):** contact at frame 15 with the thug at
(0.05, -0.57) facing the Agent; rendered with `hit_to_side`, `hit_to_head`, `hit_to_body_01/02`, `hit_to_stomach` and `defeat_02`
(`temp/m2_clubs/hit/`). Waiting for the Director's choice. Seen: the bank hit clips open in a boxing guard, and on the swing's return
(about frames 24-30) the club crosses the thug's head again. Nothing in the engine yet.

**The Director chose `hit_to_head` and a test from behind** (the commonest blow). Run with `HIT_BACK=1 HIT_LIFT=16 HIT_SKIP=5`, thug
at (0.02, -0.53): the Agent's chest tipped 16 deg round the impact so the club meets the head (contact at 15), the clip's guard frames
dropped. Two versions shown: the clip as it is (head thrown back, into the club) and `HIT_FLIP=1` (trunk mirrored to bend forward,
clear of the return). Waiting for his choice.

**He approved the forward-bending version** and asked for a comic-book halo round the head at the contact, and two outcomes: a weak
blow leaves him standing, a strong one drops him unconscious after the sway (`HIT_KO=1`: the bank's `defeat_03` from frame 30, face
down). Preview: `club_hit_video.py`. What makes a blow strong or weak is not designed yet; nothing in the engine.

**The female Agent's swing (2026-12-30, on the Director's word).** `club_swing_female.py` makes `swing_right_club_25` and `_low` for her from his finished clips: she begins and
ends at her own grip, the club goes over to HIS path by the windup so that it lands where his does, her arms and legs are solved to it (after the impact the club is drawn in by up to 6 cm,
her arms being shorter). Seen in the game: the common blow, the special one that kills, the one from the front, in the coat and in black. **The female THUG can be struck too (2026-12-31):**
`club_hit_female.py` makes her two hits and nine falls from the men's finished clips (run it after `club_hit_ease.py`): each bone's turn from the rest pose, her feet where theirs stand, her body, head and arms
set on the floor by their skin. Seen in the game by both Agents: from behind, from the front, weak and strong; the menu offers the blow by itself.

**In the game (2026-12-13), male Agent only (hers: just above).** `AgentShotController.swing_at` (the club row's `model.swing`), one-shot clips
`swing_right_club_25`, `club_hit_back`, `club_ko_back` (`club_hit.py` then `club_hit_export.py` then `tripo_game_clips.gd`), the fall
built as sway, knees where he stands, trunk down; `ImpactBurst3D` behind the head; a knocked-out guard draws no cone and detects
nothing. Take `club_hit` (PLAYGROUND, `INFILTRAITOR_TRIPO_FIGURE=male`). Not designed: the player's input for it, AP, what makes a
blow strong, waking / carrying. Director, same day: the strike's legs are baked
into the clip (`club_hit_export.py`: right foot planted, left foot steps in and back, no whole-figure slide), the burst is three frames
growing with no fade, and the reveal-behind-walls silhouette is off during a one-shot (a folded body striped itself blue).

**Director (2026-12-13): a club blow from behind ALWAYS knocks out** (2026-12-23: when he is UNDETECTED, from the side too; `DESIGN` §8.9). Feet stay on
the floor in every animation: the bank's Tripo clip is already ground-true (feet move under 0.03 figure units while the Hips
travel); mirroring the Hips for the blow from behind slid them, so `club_hit.py plant_feet` solves the legs again.

⏰ **REMINDER: REVISIT THE FALLS (Director, 2026-12-24: *"A queda do inimigo também está estranha, dura e com a física meio esquisita. Deixa um lembrete pra
gente revisitar as quedas depois, e ver se conseguimos deixar elas mais naturais"*).** All nine (six from behind, three from the front). They are poses keyed by
hand (`club_hit.py`), with no weight simulated: a place to start looking. With them, a side fall to his left (none exists).
Tripo's falls came out well, the weight with them (2026-12-29, `MOVEMENT` §4.2, "What the five teach"): the falls can be asked of it, the arms cannot.

**The head no longer jumps in the falls (Director, 2026-12-30: *"A cabeça dos guardas está dando um jump cut durante a queda"*).** `rest_on_floor()` let a head in the air down to the floor
from the fall's first frame, 36 degrees in one frame with the head over a metre up, in all nine, and 19 to 30 again at the landing in five. `club_hit_ease.py` (called by the export) has the
neck give with the fall instead; the poses at both ends are as they were. **The ankles, the same day:** kneeling, his toes were 2 cm under the floor, and
came out of it by 36 to 45 degrees in one frame in seven of the nine; now that turn is made while he goes down on his knees, and the feet that turned up to 69 in a frame at the landing have it
spread (24 at most now). Left for the falls' own round: in the backward fall and in `club_ko_front` the feet dip under the floor for four or five frames as the legs come round.

**Six falls (2026-12-13, male game set; played by the thugs).** `club_hit.py` `HIT_VAR=1..6`: face down straight / diagonal one way /
the other, onto each side, backwards with the knees up; clips `club_ko_back`, `_2` .. `_6`. `swing_at` picks by guard index and
cell (the scenario can force one: `swing strong:4`). **Bodies checked on the floor
(2026-12-14):** `rest_on_floor()` measures the skin from the fall on and turns a limb up out of the floor / lets a hung head down (the
worst was an arm 0.2 units under in fall 4); the backward fall lies off to the side, clear of the Agent's cell. Stills of the six final
poses seen in the game. Owed: knocked-out bodies in the checkpoint save (guard, cell, facing, fall;
the pose is the clip's last frame), on the Director's word.

**The blow from the front (2026-12-14, male game set).** `club_hit.py` `HIT_FRONT=1`: he sees it coming, turns the left shoulder
in and puts that arm up like a boxer's guard (fist by the face, head tucked), the other hand out ahead. **Weak** (`club_hit_front`,
the Agent swings lower, `swing_right_club_25_low`): it lands on the arm / shoulder, the burst there, he stays up. **Strong**
(`club_ko_front`, `_2`, `_3`): the club goes over the arm into the head and he drops, backwards or onto a side, away from the Agent.
`swing_at` picks front or back by the guard's facing. Take `club_hit_front`; the scenario turns a guard with `guard_front <i>`.
Not built: the health a weak blow takes and the guard's turn after it (GAMEPLAY).
**The mirrored swing (from his right) is not built** (the Director: one side is enough if it is much work): inverting the bones
would swap the hands of the two-hand grip, so it pops against the hold / lapel draw at both ends; it needs a backhand timeline of its
own with its coat keys, and a mirrored guard (right arm) on the enemy.

**Joined at both ends, and a fall where there is room (2026-12-23).** The struck man goes into the blow from whatever he was doing and back to it over
0.25 s (`ActorMesh3D._take_over`): 0.154 GU in one frame at the start and 0.187 after the weak blow, 0.052 and 0.067 now. `swing_at` picks among the falls that
end least far into what stands round him (`AgentShotController.FALL_REACH`, measured on the clips' last frames): never backwards with a wall behind him, nor
face down with a wall ahead (that one went 0.6 to 0.9 GU into it). In the open the pick is what it was. Take `club_wall` (WALL_LAB).

**A guard with his weapon in his hand (2026-12-23).** He keeps his hold under the clip until the club lands (`ActorPose.one_shot_armed`): seeing it come, a
long gun comes down in front of him in both hands, a pistol stays in the right one and the left arm goes up. After it:
- **weak:** he sways and still has it;
- **strong:** it falls beside him, clear of the body;
- **disarm** (Director: *"uma chance dele acertar o bastão na arma e não no thug, de maneira que ela voa pro lado e ele fica desarmado, sem sofrer dano"*):
  it flies into the next cell the club's way (or the next one with room), he is unhurt and has nothing to raise or fire (`GuardEnemy.disarmed`).
`DroppedWeapons3D` draws what fell and remembers it by its cell (`at`, `take`). **Ruled, for GAMEPLAY:** the Agent takes a weapon by crouching on its cell, and
his equipment is limited, so he chooses something to leave. Not built, only the floor's side of it is ready.

**The player's strike (Director, 2026-12-23; its rules are `DESIGN` §8.9):** the contextual menu's action on a guard, with a club chosen
(`AgentShotController.strike_active`). Choosing the guard turns the Agent and brings the club out (2026-12-24, `DESIGN` §8.10); the action sends him off with it
over his right shoulder: the run's own legs, the arms and the trunk of the grip (`ActorPose.grip_moves`, `ActorMesh3D._update_grip_arms`). He goes to the guard's
back when it costs no more AP. A turn left with no AP ends after the blow.
The SUPER STRIKE leaves a purple streak along the club's way (`SwingTrail3D`) and its burst is purple.
**The burst's colour says what kind of blow it was (Director, 2026-12-30: "vermelho pra golpes mortais, amarelo golpes comuns e o roxo pra golpes especiais"):** yellow common, purple special, red deadly (`ImpactBurst3D.COLORS`, `ActorPose.impact_kind`). Red today: the neck snap. A super strike that kills has TWO (Director, same day: *"a gente pode fazer dois halos, pra intensificar o impacto"*): the purple one and a bigger red one behind it (`SPECIAL_DEADLY`).
Takes `club_armed`, `club_armed_pistol`, `club_armed_ko`, `club_strike`, `club_super`, `club_choices` (with the mouse, the menus in sight).

**Demands for the ENEMIES milestone (Director, 2026-12-14; not to be built now):**
- An enemy may carry something in either hand, the extended front hand included: each enemy type needs its own guard and falls.
- The more alert patrol with the weapon drawn (a soldier with a rifle, a police officer with a pistol): the blow's animations must
  START from that hold. Holstered, at the lapel or slung on the back, the present ones serve as they are.
- ✅ A held item must DROP when a blow to the head knocks him out (at the impact): built 2026-12-23, with the hold kept until then.

**More for the milestone (Director, 2026-12-23):** *"nivel de alerta, formato das rondas, sequencias de eventos/atos, e outras rotinas de conversação, como bater
papo entre si, ou acender o cigarro."* What is ready or open for each:
- **Alert levels:** whether detection follows the eyes (three ways, measured: `AI_MASTER_PLAN`, "Should what he detects follow his eyes too?"; proposed: per
  turn; the trial switch `SIGHT_FROM_EYES` goes once it is decided). Whether the idle acts stop on the alert (§12.22). On the alert the guards act one by one,
  0.3 s more each since they set off and halt properly: with many of them the enemies' turn grows.
- **Rounds:** the quarter and half turns are ready and not wired (1.5 s each); the body still faces about in one frame.
- **Acts and conversations:** the shoulder on the wall, facing a neighbour (§12.22), is the one act for two; the cigarette and the other props are not begun.
- **The dead man (Director, 2026-12-24; not to be built now):** *"O inimigo morto vai ter sangue na cabeça e em baixo dele surge uma poça vermelha."* It is what
  tells him from a man knocked out. The mark to read is `GuardEnemy.killed`, which only the super strike sets today; blood on a body is `ACTOR` D6's too.

**Built 2026-12-05, biker_female in the game (the other three wait for his templates).** The Director ruled the painting
mode by asking for the best quality (a hybrid: the drawing projected inside each piece, the rest filled from inside it).
- `enemy_segment_labels.py`: the parts labelled per figure by rule and moved into each fitted figure (0.00 mm). Tripo put
  the corp's face inside his torso part (his "head" is the hair): split under the hair line.
- **The collars are the Director's.** No rule finds where a collar ends; he paints grey orthographic templates of each
  figure's upper third (`REFERENCES/ACTORS/ENEMIES/THUGS1_collars/<name>_{front,side,back,side_r}.png`, cameras in
  `frames.json`) red = skin, green = garment, blue = hair, and `enemy_collar_paint.py` relabels the head / torso faces
  from them (a face no view sees copies its own Tripo part; a class under 20 faces in a part is a brush stroke). The back
  view is needed: without it the nape stepped.
- `enemy_sheet_paint.py` with `ENEMY_PAINT_SEGMENTS=<name>_segments.glb` (the default path unchanged): each triangle's
  slot is the OUTERMOST segment along its normal (Tripo's segments are layers: the shirt goes on inside the waist); a view
  paints a texel only 3 px inside its slot's projected region, plus the arm guard on the trousers; one-tone pieces (shirt,
  sleeves, hands, trousers) reject a sample off their tone and keep it in the fill; slot edges are re-decided per texel;
  the fill never crosses slots. **The UV was the hip's olive patch in every paint since 12-02**: smart projection folds an
  island onto itself, 3 125 texels shared by a shirt and a trousers triangle; now seams from the islands, angle-based
  unwrap, packed at 8 px (4 px let the mipmaps mix the hair into the jeans).
- Tried and dropped: the female Agent's painted face baked onto the thug's head. Her features land off the Tripo head's
  (another face shape) and her skin is another tone; the sheet's face is better. At the detail zoom a guard's head is
  ~40 px on a 1280 x 720 capture; the face holds ~88 px of map, which is what the drawing has.
- Not in the sheet, so not painted: the back pockets, anything drawn only behind.

**RULED 2026-12-05 (Director): the batch mechanism is accepted for the thugs, with an asterisk for POLISH-01.** *"da pra
ver que claramente a qualidade individual dos modelos caiu bastante, e é natural ... porque eu usei um crédito single pra 4
modelos. De qualquer maneira, para o tamanho reduzido na tela, ele passa."*
- **Batch generation (4 figures in one Tripo stack) is for the rank-and-file pool** and, if wanted, the counter units (the
  pool with gear). (*) Each batch model may be regenerated individually at POLISH-01.
- **Leaders, sub-leaders and anyone who may appear in a cutscene are generated INDIVIDUALLY** (their own traits, close
  views). Open for the Director: the specialists (EYE, HAND, WALL) and the store keepers are named and recurring on the
  board; Claude's reading is individual too.
- **The sleeves' defects are mitigated by the Director painting the FULL BODY in four views** per model (the collar
  templates widened to the whole figure): `REFERENCES/ACTORS/ENEMIES/THUGS1_body/<name>_{front,side,back,side_r}.png`,
  key red = skin (face, neck, hands), green = shirt (torso and sleeves), blue = hair, yellow = trousers, magenta = shoes,
  cyan = anything else (belt, vest, accessory). Left / right stay geometric.
- **Next (the Director, 2026-12-05): he will paint the slots ON THE MODEL'S SURFACE in Blender** instead of the orthographic
  templates (easier than four flat views; he learns the tools first). What the chain then needs, NOT built: a work `.blend`
  per thug with the fitted mesh (or its segments) and a colour attribute in the key above; a reader that turns that attribute
  into the slot of each face of the light mesh (nearest painted surface, the same carry as `enemy_collar_paint.py`'s output),
  replacing the template step. The templates (`THUGS1_collars`, `THUGS1_body`) stay as the fallback.
- **Built 2026-12-06:** `tools/asset_generation/tripo/enemy_slot_key_blend.py` writes the work `.blend`
  (`<fig>/work/SLOT_KEY_<FIG>.blend`: the segments joined, a face-corner `slot_key` attribute prefilled from the slots, a
  `slot_key` palette, Vertex Paint with the face mask). The Director corrects the key AND may MOVE vertices (never add or
  delete: the reader checks the count). `enemy_slot_key_read.py` (run with the key `.blend` open) writes a keyed
  `<name>_segments.glb` (one object per slot; a face keeps its old slot when the key agrees, so left / right survive) and
  `<name>_skin.glb` (the skinned figure moved by the key's displacements, inverse distance within 1 cm); a face that is not
  one pure key colour fails loud. Then `enemy_sheet_paint.py` with `ENEMY_PAINT_SEGMENTS` on those two, as before.
  **corp_male installed 2026-12-06** (outputs under `temp/enemies/thugs1/slot_key`, `paint_key`): 2 892 faces relabelled,
  86 key vertices moved (max 11.7 mm, 333 skin vertices); the skin-coloured collar band on the back is gone
  (`capture.py --map PLAYGROUND --still guard_8 --mode detail --view all`). Two clean-ups by script on his request: 39
  black brush faces (the brush's default colour) and 12 white ones (its secondary) took the neighbours' key.
  **Named colours (same day):** `enemy_face_colours.py` paints, after the sheet painter, the small pieces the Director
  names in `<fig>/work/face_colours.json` (groups of key faces, an RGB, an optional `texture`: `leather` procedural,
  `metal` = the library's metal facade). Decided PER TEXEL by the key face nearest the texel's 3D point (whole decimated
  triangles turned a 1 cm button into a 5 cm black wedge). corp_male: undershirt white (the 12 faces in the V), button
  black, belt brown leather, buckle metal (it was keyed skin: the light spot at the waist). Next: biker_male, soldier_male.
- **Hair and face, corp_male (2026-12-06).** `enemy_hair_shape.py` reshapes the hair on the key toward the Director's
  reference (short, volume on top, tight sides, tapered back): symmetry 0.7, Taubin smoothing, taper below the crown,
  skull clearance, and skin poking out of the hair sunk under it; vertices moved only. Buttons became four dots
  (`front_points`), the buckle dark grey. `enemy_face_island.py`, run LAST, gives the face ONE upright island projected
  from the front (welded, 4x the body's texel density, ~200 x 250 px of the 1024 map), repacks and bakes the old map into
  the new layout. The Director retouches the face in `textures/enemy_corp_male_body.psd` (layers: the chain's map, an
  empty paint layer, the UV guide `work/enemy_corp_male_body_uv_guide.png`); the game reads the PNG.
  ⚠️ **Rerunning the chain (reader -> sheet paint -> colours -> face island) rewrites the PNG and the UV: his face paint
  is lost unless it is carried.** Owed: a carry of the PSD's paint layer through a rebuild.
- **The next thugs are generated from FOUR views (Director, 2026-12-06):** front, back, left and right in Tripo's four
  slots, not the front + side of the rule above. The corp's mesh defects (the skull through the hair, the collar) sit in the
  views Tripo was never shown.

**corp_male's head on FaceUV (2026-12-06, later).** Each head carries its own mesh and its own map (the Director): the
FID guard's Black head will be put on the corp's body, its own mesh, to make other members of the corporation. The corp
(the Asian face) now has its head on the male Agent's FaceUV, as the guard: `enemy_head_faceuv.py`, run LAST, takes the light
triangles whose key face is hair, or skin above the nose tip - 5.5 cm (the jaw's underside near the axis stays on the body,
the guard's rule), gives them FaceUV moved by the nose offset and the material `Enemy_head` (1598 of 4999 triangles), and
writes the GLB as two meshes (`Head`, `Body`); ActorMesh3D's `_corp_male` reads both maps. With `ENEMY_HEAD_BAKE=1` the face
comes BAKED from the body map it was painted on (the farther surface wins where FaceUV folds), the start of his paint;
without it, the image passed is the map. It always writes `<head>_uv_guide.png`. `textures/enemy_corp_male_head.psd`
(head map / paint here / uv guide) is his: he replaces the face with a high-resolution one. Next: the guard's head on the
corp's body. The body map's face island is no longer read by the head.

**The face workflow (2026-12-07).** Written down in `docs/pipelines/enemy_face_workflow.md`. The baked face of 12-06 is only a
rough reference: the corp's face is drawn from the Agent's `male_face_master.png`, as the guard's was. ⚠️ The test fit looked in
place in the capture but was 7.6 mm off centre (below). The head PSD is now 2048 (template, baked reference hidden, paint here,
guide); the GLB no longer packs the head image.

**corp_male's head mesh reformed (2026-12-07, later).** The Director, on the map: holes under the chin, the face off centre in the
PSD, the ears at very different distances from the nose. Measured: the holes are the jaw's underside, left on the body by the
guard's old rule (the guard itself laid its neck below the jaw line on its map on 11-20); the off-centre face is FaceUV's axis,
moved by the nose-tip vertex, which is 3.6 mm off corp's plane of symmetry and 4.0 mm the other way on the Agent: 7.6 mm, about
70 px of a 2048 map (the guide's face centre at u = 0.466, the ears 0.37 and 0.44 from it; on the plane of symmetry 0.5, 0.41 and
0.40). His rulings: the head a mesh of its own (heads go on other bodies), Tripo's shirt button removed, and the better side of
the head (his left) mirrored, first without the hair, then with it (*"Espelha o cabelo"*).
Built: `tools/asset_generation/tripo/enemy_head_reform.py` with `corp_male/work/head_reform.json`, run after the face island
(output `temp/enemies/thugs1/head_reform/corp_male.glb`, the same bytes on a second run): the button was a loose shell of 17
faces; `Head` is every skin and hair face connected to the nose, into the collar (1633 faces); with the hair the head is the
good half and its mirror above a plane 4 mm over the collar's highest vertex. Moving vertices onto the mirror (the first try)
crumpled the ear, the two hair edges being too different; the body's collar edge is not symmetric either (up to 12 mm between
the sides), so under the plane his right neck stays, moved at most 1.55 mm toward the mirror, and two strips of triangles join
the halves along the plane (the neck, and the hair cap where it hangs below the plane at the nape). Head 2136 faces; the
normals carried from the light figure's own, which are not the decimated geometry's (18 degrees apart, median); the 4 copied
vertices with shoulder weights got the other shoulder. Found in passing: the hair is a cap with an open lower edge over the
skull (the skull poked through on his right), and the good side's dent at the back of the crown became a V once mirrored.
Next: the map on this head (`enemy_head_faceuv.py` takes the reformed `Head`; FaceUV's axis on the plane of symmetry; the neck
laid below the jaw line as the guard's); the Director's PSD layers, placed on the old guide, will sit about 70 px off the new one.

**corp_male's head map on the reformed head (2026-12-07, later).** The V at the back of the crown smoothed in place (a Taubin spot
in `head_reform.json` `smooth`; the Director: *"dar uma borrada ali"*), and the joining strip's rungs under 0.5 mm welded shut
(`STRIP_WELD`: 2 rungs, 3 triangles; a 0.12 mm rung turned a triangle over on the map). `enemy_head_faceuv.py` now takes the
reformed `Head` (2133 triangles; `Body` 3349): FaceUV's axis on the plane of symmetry (`mirror.plane_x`), y and heights moved by
the nose offset (-8.5, +11.7 mm). The neck is every face under the chin line (0.853 m) or touching the collar (17 vertices, 0.832
to 0.886 m), plus the jaw's underside and the throat: one ring under one seam of 30 vertices, 123 triangles below the jaw line,
laid by `tools/asset_generation/tripo/neck_layout.py`, which the guard now shares (its four outputs byte-identical to before).
The guard's hang by distance turned triangles over here (the reformed weak side is folded at the millimetre scale at the throat;
the seam's bumps), so a thug's neck is laid in the BAND between the seam's lower convex hull and a shallow foot over the map's
bottom, the foot made to run one way along the collar (a tooth on his left runs back 15 degrees). Result: no triangle turned
over or overlapping (the script fails on either); the guide's mirror axis at 1023.0 px of 2048 (u 0.4995), against 942 (u 0.460)
on the old guide; a second run writes the same GLB bytes. `textures/enemy_corp_male_head.psd` rebuilt (*"pode sobrescrever o
psd"*): his layers carried pixel for pixel, the bake redone on the new UVs, the old guide kept hidden; his PNG untouched (*"sem
refazer o png"*, the script's `-`). Measured on his work: the PSD's `asian_corp_male_face` layer sits 7 px left of the new axis
(centred: it was placed on the template, not on the old guide); the PNG he exported (the features alone, fitted to the old
guide) sits 82 px left of it, so the game shows those features off centre until he re-places them. Seen in game after a
reimport (`capture.py --map PLAYGROUND --still guard_8 --mode detail --view all`): no hole under the chin in any view, his PNG
on the new head. ⚠️ Left in the mesh: slivers of zero width in the joining strip and a millimetre fold at the throat's front on
the weak side.
Next: the Director re-places the features on the new guide; then the guard's Black head on the corp's body, with dark hands.

**corp_male's face installed, the buttons on the painted ones (2026-12-07, night).** The Director painted the face on the new
guide and called the head ready (*"a cabeça está pronta"*): `textures/enemy_corp_male_head.png` and `.psd` as he saved them,
reimported, in the game. He also saw that *"o modelo já veio com os botões da camisa embutidos"*: our black dots stood beside
them. Measured on front orthographic probes of the light build: the shirt has NO modelled button (the bare geometry is smooth
along the placket; Tripo's one loose button shell went at the head reform). The buttons are PAINTED in the map: the sheet
painter projected the drawing's five buttons, a light core over a dark shadow, just right of the placket's stitch line. Their
cores, by luminance centroid: x +0.0 to +0.8 mm at z 0.8120, 0.7694, 0.7224, 0.6787, 0.6364 (about 4.4 cm apart). The dots of
12-06 were four, at x +12 mm, z 0.775 to 0.655 (4 cm apart). `work/face_colours.json` now holds the five measured points (the
radius stays 3.5 mm, wider than a painted core, so none shows around its dot). The chain was rerun from the sheet painter's
output (`temp/enemies/thugs1/paint_key`): `enemy_face_colours.py`, then `enemy_face_island.py`. With the OLD points the rerun
rebuilt the committed map, the GLB and the UV guide byte for byte. With the new points the GLB and the guide are unchanged
and only the map differs, by 482 texels: 228 on the body (5 dots painted at x -0.3 to +0.8 mm, within 0.6 mm of the measured
cores; the 4 old dots back to the sheet's paint) and 254 in the gutters. `textures/enemy_corp_male_body.psd`'s map layer
follows it, the empty paint layer and the guide unchanged.
For the next thugs: a detail the drawing shows (buttons, a badge) is in the MAP, not the mesh. Place a named dot on it by
measuring the sheet map on a front orthographic probe of the light build, never by eye.

**The recipe (2026-12-07, the session's close).** corp_male's whole chain, from the stack to the game, with every command, the
Director's Blender commands for the key, the checks and the traps: `docs/pipelines/enemy_thug_pipeline.md`. Three tools kept
from the session's scratchpad: `enemy_view_blend.py` (his view file, never over an existing one), `enemy_front_probe.py` (is a
detail modelled or painted, and where) and `enemy_find_dots.py` (painted spots to `front_points`). Run once each on corp: the
probe and the finder give the five buttons again (the fourth 0.1 mm higher in the session's probe, one edge texel; the JSON
keeps the value that made the map). Open: the head map imports with Godot's default (2048, lossless, no mipmaps, ~16 MiB),
the guard's at 1024 VRAM-compressed with mipmaps; one convention is owed before more heads (settled on 2026-12-12, this
section's last list; record: `PROMPTS/DONE/RESUMO_SESSAO_2026-12-07_CORP_MALE_KEY_HEAD_FACE_BUTTONS.md`).

**The other three keys, and biker_female's mesh (2026-12-08/09).** The Director corrected the keys of biker_male (309 faces
relabelled), soldier_male and biker_female, and had Tripo's loose shirt button taken off every mesh (*"Esse botão que vem do
tripo pode arrancar de todos os mesh"*): `enemy_shell_faces.py` lists its faces from the key into `work/remove_shells.json`,
and the sheet painter removes them first (`ENEMY_PAINT_REMOVE`), since the light build's weld would fuse it into the shirt.
On biker_female he pointed at the skull showing through the top of the hair, the hair to make even, and a box pocket on one
hip only. Her drawing has no belt, only the waistband with its loops, which the painter projects onto the trousers: nothing
for the mesh. Two new tools move vertices only and write a new `.blend`. `enemy_hair_slick.py` (`work/hair_slick.json`) lays a
slicked cap on an offset of the skull. It makes the ponytail a symmetric tube down the middle of the back, carries the tie with
it, closes the shell's holes (the leak at the crown was a 14-vertex hole) and sinks the skull under the hair.
`enemy_mirror_region.py` (`work/mirror_regions.json`) gives the pocket's region the other side's mirror image. Both move Tripo's
slits, two open edges within 0.1 mm (`tripo_common.crack_pairs`, 285 pairs on her), as one point: moved apart, they opened a
12 mm hole in the shirt's hem. He approved the candidate (*"Sim, pode trocar"*; his key is kept in
`temp/slot_key/`), and the versioned tools and JSON files rebuild it to the same positions and colours. Left as Tripo made them,
for him to weigh: a collared shirt where the drawing has a Henley, the ponytail higher than the drawing's, low shoes where the
front view shows a boot.

Fixed on the way, each checked on what was already installed:
- **The key reader** moved every skin vertex by the nearest MOVED key vertices, so an unmoved skull or nape under a moved lock
  of hair went along (her nape 27 mm). A skin vertex now takes its key twin's move exactly. corp_male's installed figure has
  252 such vertices, at most 9.2 mm, at the button's place on the chest; it is not rebuilt.
- **Step 12** (`enemy_head_faceuv.py`, run with the key open) reads the hair from the key, and the hair never joins the neck. On
  her nape the collar's open loop runs into the hair's open edge up to the crown, and 112 hair triangles had joined it. The
  hair that hangs below the jaw line, where FaceUV would lay it on the neck's band (her ponytail: 88 triangles up to 0.881 m),
  reads the map's top row, the hair's colour, as the crown above the Agent's height does. The skin apart from the main skin
  (her lone triangles under the ponytail's root, corp's mouth) keeps FaceUV.
- **`neck_layout.py`** gained three things. A seam that ENDS on FaceUV's back seam is unwrapped. A face island joins the neck
  only when the neck surrounds it (her hair shell, which has an open edge, had joined it whole). A pinch, where neck and face
  alternate around one vertex, is resolved first.
- **Byte for byte with the new tools:** corp_male's step 12 gives its installed GLB and guide. The FID guard's
  `enemy_texture.py` gives the same GLB and maps with the old and the new `neck_layout.py`.

Steps 6-12 ran for her into `temp/enemies/thugs1` (no named colours, no buttons: none asked): 306 faces relabelled, 1 826 key
vertices moved, the button's 52 faces removed, the head 1 651 triangles. Installing her GLB, body map and guides waits for his
OK, then his face (step 13). Three body maps that a step-10 run had copied alone on 2026-12-08 (biker_female, biker_male,
soldier_male: maps made for the new chain's GLBs, not the installed ones) were put back to the committed ones, the copies kept in
`temp/enemies/thugs1/overwritten_2026-12-08/`. The recipe (`docs/pipelines/enemy_thug_pipeline.md`) has the new step 5, the
reader's rule, the button list, step 12's key and top row, and where each thug stands.

**biker_male and soldier_male installed (2026-12-09).** Steps 6-12 for both; GLB, body map, the rough-bake head map and both
guides in their folders, the head map named in `ActorMesh3D`'s rows; on the board as PLAYGROUND's guards 6 and 7. The Director
will paint the three heads (biker_female, biker_male, soldier_male). Their high collars hide defects that step 12's neck layout
could not take; he ruled (*"Opção 1 agora"*) to accept a small fault there and fix the tool at POLISH. `head_reform.json` holds
the per-thug answer: biker_male `neck_tolerate: 1` (one texel of the nape's neck over the face), soldier_male `drop_faces` (five
nape triangles under the collar removed: a bowtie, two triangles meeting at one vertex, and three slivers on FaceUV's back
seam that wrapped the whole map). Step 12 also closes a small hole low in the head with a fan (soldier_male's throat, five
vertices), lets a face island beside an open edge join the neck, and steps seam / foot vertices tied at u 0 by `U_TIE`. The
keys are opened in Object Mode (soldier_male's, saved in Edit Mode, read with no colours: commit `31cb009f`). corp_male's GLB,
the guard's GLB and body, and biker_female's GLB rebuild byte for byte. POLISH owes: the neck layout without `drop_faces` /
`neck_tolerate` (a bowtie vertex split, a triangle across the back seam taking one side's copy).

**soldier_male's face installed (2026-12-10).** The Director painted it in the head PSD (an older man, grey hair, a grey beard)
and exported `textures/enemy_soldier_male_head.png` (2048, the guide and his `MARKS` group hidden). The game reads it by its
`maps` entry: Godot's reimport only, no GLB rebuilt. Measured before installing (the face workflow's step 2, owed since
2026-12-09): the guide's mirror axis is 1023.5 px, the template's u = 0.5, and his painted face's 1022.0-1022.5 px (luminance /
edges), 1-1.5 px off like corp_male's (guide 1023.5, face 1025.0). His PNG differs from the composite saved in the PSD only along
edges (mean 0.07 levels: the top layer is a 2049 px smart object at offset -1, so the two renders resample it half a pixel apart):
used as is. Seen in Blender (`enemy_view_blend.py`, front and 35 degrees) and on PLAYGROUND's guard 7 (`capture.py --still
guard_7 --mode detail`, N and E). The 1024 JPG he exported beside it is read by nothing and is not committed (his to keep or
delete). The PSD is now 79.5 MB, the largest file in the repo: GitHub warns above 50 MB and refuses a file above 100 MB.

**The face PSDs leave git (Director, 2026-12-10: *"vamos excluir os psds dos rostos do repositorio"*).** The five enemy head PSDs
(`enemy_<char>_head.psd`: biker_female, biker_male, soldier_male, corp_male, the FID guard) and the Agents' two
`<fig>_face_master.psd` are untracked and ignored by `.gitignore` (the files on disk untouched, checksums compared); they live
only on his disk. The PNGs the game reads stay versioned, and what was committed before stays in history (not rewritten). Still
versioned, not faces: `enemy_corp_male_body.psd` and the FID guard's old atlas master `enemy_fid_male_master.psd`. ⚠️ An ignored
file is expendable to git: a checkout of an older commit that tracked one overwrites it, and coming back deletes it
([`enemy_face_workflow.md`](../../docs/pipelines/enemy_face_workflow.md) step 4).

**biker_male's face installed, its temples closed (2026-12-10).** The Director painted the face in layers (eyes, cheeks, mouth,
nose, beard, ears) and exported `textures/enemy_biker_male_head.png`, equal pixel for pixel to the composite saved in the PSD,
the guide hidden. He saw a defect in the mesh: a triangle missing at each temple (12.6 x 6.3 mm), black on the guide. It is
Tripo's. The cut stack (step 1) already lacks one triangle at the left temple (x +0.035, z 0.949) and another at the right
(z 0.959); step 11 kept the left half and mirrored it, so both temples lost the left one's. Step 12 (`enemy_head_faceuv.py`)
gained `fill_holes` in `head_reform.json`: a hole named by a point at its centre (within 1 mm) is closed by a fan over its own
vertices, stays on FaceUV and takes the normals its vertices already have (the custom normals are set again, which moves the
others by at most 5e-4, quantisation, and splits 13 more vertices on export); a name that finds no hole fails loud. With
biker_male's two entries both temples closed. The 1844 old triangles keep their positions and UVs exactly, the body is
identical, and the guide changed only at the two triangles (12 887 px at u 0.20 and 0.80). corp_male, soldier_male and
biker_female rebuild byte for byte with the new step 12. Measured: the guide's mirror axis and his face's are both 1023.5 px.
Seen in close renders of both temples before and after, and on PLAYGROUND's guard 6 (N, E, W; S is behind a table). His view
file `work/HEAD_BODY_BIKER_MALE.blend` was then made again by step 15 on the fixed GLB (Director: *"Pode substituir"*); the old
one held the old mesh and, of its own, only Blender's 'Paint Hard' brush (no packed image). The same check on the FID guard
finds one open loop at the left temple (4 edges), not a hole that shows: renders from that side show no opening, and rays cast
through it meet the head's own surface at the loop's depth, facing out.

**biker_male's beard (2026-12-10).** His sheet gives him a full spade beard below the chin; Tripo made a plain chin, and the
throat has three or four vertices per centimetre of height there, too few to shape a beard by moving them. The beard is a
piece of its own joined into the head. Claude made a starting shape (a loft from a loop on the skin around the chin to a point
at the collar's V) in `work/BEARD_BIKER_MALE.blend`, step 15's view file with an object `Beard` added (X mirror on), and the
Director shaped it himself: 113 vertices and 208 triangles as before, every vertex moved (at most 15.7 mm), the point 1 cm
further back and 3.7 mm higher, the sides narrower, the top edge pushed 0.7 to 12 mm into the skin save two vertices at the
mouth's corners, 1.7 mm out (no slit shows in the game). Step 12 gained `beard` in `head_reform.json`: the object's triangles
join the head after its own (2054 now, one material, one UV layer). Each vertex reads FaceUV at its own position, so the beard
shows the paint the skin under it would, and the guide draws it where it reads, in magenta; the 13 vertices within THROAT_R
of FaceUV's axis (its back against the throat, where the cylinder's angle turns fast) are laid as the harmonic map between
the others. The other rule tried, the open edge holding the UV of the skin it meets and the harmonic map inside it, read only
a strip under the lower lip once his edge went under the skin: rays from inside the chin meet the mouth first. The weights
are the nearest point of the main skin, smoothed eight passes with the open edge held (the Head bone 0.73 to 0.92); the
normals its own, smooth. corp_male, soldier_male and biker_female rebuild byte for byte with the new step 12, and so does
biker_male without the entry. Seen on PLAYGROUND's guard 6 in four views, engine and showcase. His head PNG is unchanged;
his view file `work/HEAD_BODY_BIKER_MALE.blend` was made again by step 15 on the bearded head (Director: *"Pode refazer"*).

**biker_female's ponytail on a map of its own (2026-12-10).** Her slot layer showed the ponytail's hanging part reading only
the head map's top row, one colour per column: no room to paint strands. The head map had 2.2 % of its texels free (the
largest empty rectangle 1024 x 4 at its foot), so the ponytail's area could not be on it; the Director chose a map of its own
(*"Sim, mapa próprio"*) over the body map's free corner (steps 7-9 would paint over it) and a narrower neck band (his neck
paint would move). Step 12 gained `hair_map` in `head_reform.json`: the largest piece of the hanging hair joined by its edges
(her 72 triangles; the 16 bits of scalp under the knot stay on the top row) goes on material `Enemy_hair`. A cylinder around
the ponytail's spine (the centres of eight cross-sections) cuts it on the side toward the head (7 edges) and turns it as seen
from behind; Blender's minimum-stretch unwrap lays the cut (no triangle turned over or on another, the area per triangle
within 0.90-1.13 of the mean for eight in ten) and is turned onto the cylinder. The cylinder alone folded where the mesh is
not round (4 triangles turned over, 1.2 % of the map covered twice); her ponytail has an open hole on the side toward the
neck, which the unwrap fills virtually. The first map, `textures/enemy_biker_female_hair.png` (512), is the body map's bake
at the old UVs: her head PNG, being painted, had black and cyan on the top row. The game reads it through `maps`
(`"Enemy_hair"`; the import as the body map's, VRAM compressed with mipmaps); step 15 and the slot-layer tool know the new
material. His PSD `textures/enemy_biker_female_hair.psd` (1024: the bake, `paint here`, the guide) was written by a scratch
writer (the psd-tools of the session could not make layers) and read back layer for layer. corp_male, soldier_male,
biker_male and biker_female without the entry rebuild byte for byte; her build with it twice gives the same bytes. Seen on
PLAYGROUND's guard 4 in four views, engine and showcase. Her view file `work/HEAD_BODY_BIKER_FEMALE.blend` was made again by
step 15 with the hair map (Director: *"Pode trocar"*, 2026-12-11). The Director's paint of her face, ponytail and body (the
hands, the neck, the trousers' hem and the shoes) was installed on 2026-12-11 (*"todos os paints da female estao salvos.
Vamos incorporar"*): his PNGs, Godot's reimport, nothing rebuilt; seen on PLAYGROUND's guard 4 in four views. Her body map
is his paint now (steps 7-10 would write over it). Where things stand: `docs/pipelines/enemy_thug_pipeline.md`. A
skin-coloured triangle on her jeans (the light build's unwrap folding the trousers over her wrist on the body map) was fixed
on 2026-12-12 by step 12's new `body_uv`, which moves corners of the body's UV (two of hers); his paint untouched, her view
file made again on the new UV. A hole beside the left corner of her mouth, Tripo's, was closed the same day by `drop_faces`
and `fill_holes`; the smaller ones left on the four heads are listed in the pipeline's status.

**The fine-tooth check, a step for every new model (Director, 2026-12-12: *"vamos lembrar de fazer esse pente fino no pipeline
de importação de novos modelos"*).** `tools/asset_generation/tripo/enemy_mesh_check.py`, the pipeline's step 12b, run before he
paints: it finds the holes seen from outside and the body map's folds, prints the `head_reform.json` entries that fix them, and
writes a sheet with every hole in magenta. Run on the GLBs from before three fixes that had been found by eye, it lists them all
(the temples 41 mm² each, the two folds on the jeans, the mouth 5.5 mm²) with the entries that fixed them; on Tripo's cut
figures (step 1) the temples and the mouth are already there.

**What is left on the four thugs (2026-12-12).** The four are in the game with the Director's faces, and he accepted the meshes as
they are.
- **His:** biker_female's freckles, the flush under them and the forehead are in (2026-12-12, *"pode commitar as sardas"*).
  Three files of his wait in the working tree, read by nothing in the game: `HEAD_BODY_CORP_MALE.blend`,
  `HEAD_BODY_BIKER_FEMALE.blend` and the soldier's head JPG.
- **The head maps' import: settled on 2026-12-12 for the five heads (Director, on the blind sheet: *"Sim, nos cinco"*).** High
  quality compression (ASTC on the phone, BC7 on the Mac), no mipmaps: `compress/mode=2`, `compress/high_quality=true`,
  `mipmaps/generate=false`, `detect_3d/compress_to=0` (the editor's 3D detection would turn the mipmaps on). **Later the same day the
  lighter version became the default (*"usar a versão mais leve como default"*): `process/size_limit=1024` too, so the game reads the
  four thugs' heads at 1024, 1 MiB each; the PNGs he paints stay 2048** (the FID guard's is 1024 already). Godot's default for a
  new PNG is lossless: 16 MiB of video memory for a 2048 head. Compared first in the game, sixteen shots at the player's closest
  zoom (1.2) and the densest phone's pixels (1440 wide); each compressed row is the phone's own file, drawn on the Mac:

  | Import | Each head | Against the lossless look |
  |---|---|---|
  | lossless (until 2026-12-12) | 16 MiB | |
  | **high quality, no mipmaps (the game's, at 2048)** | 4 MiB | no mean shift; largest dE 5.8, 995 px over 2.3 in the sixteen shots |
  | plain (ETC2), no mipmaps | 2 MiB | biker_male's head 2.3 to 4.1 of 255 redder; 32 913 px over 2.3 |
  | plain, with mipmaps (the body maps' import) | 2.7 MiB | a skin-coloured star on top of the head |

  - ⚠️ **Never mipmaps on a FaceUV head.** At the crown each triangle spans up to half of the map's width, so the GPU picks a
    level whose texel covers 64 px or more, and the forehead's skin shows in the hair. Lossless with mipmaps does the same. The
    FID guard had it in the game from 2026-11-20 (brown streaks on the crown); gone now, and his face is sharper.
  - **On the Moto** (release APKs, two alternated rounds, zoom 1.2): a thug's head moves by at most 7 of 255; the FID guard's
    is the intended change. The load is 0.6 to 1.1 s shorter (11.4-11.6 to 10.5-10.8 s); the APK is 12 MB larger (151.4 to
    163.5 MB: the lossless file was a WebP).
  - **The Moto's total memory** did not fall with the 2048 heads (TOTAL PSS 1 011 MiB at its peak before, 1 013 after): the four
    thugs together still made the phone open a 256 MiB block. The four heads at 1024 and both light Agents' textures compressed close
    it: **738-767 MiB, in the game since 2026-12-12**. Numbers, the thin margin and the "high" tier he asked to evaluate (uncompressed
    enemies on strong phones: possible, no visible gain): `PERFORMANCE_BUDGET_MASTER_PLAN`, the 2026-12-12 block and §1a.
  - The light gate saw it as it should: 44 px over 8 of 255, all on one FID guard's head (SEG_TYPICAL turned to E); the baseline
    taken again, `verify.py look` green.
- **Next, planned:** the club test on a thug (the end of this section's first part); the FID guard's Black head on corp_male's
  body, with dark hands.
- **The enemies' engine half** (§12.15): faction, rank and the clothes' palette by map data (the four are `&"agency"` still), and a
  weapon in sight (§5a), which waits for GAMEPLAY-01 and the carry poses (`MOVEMENT` §11.6 step 11).
- **At POLISH-01:** the texture of all four, looked at again (Director, 2026-12-12: *"vamos revisitar a textura deles todos no
  polish"*); the neck's layout under the high collars (biker_male, soldier_male); a skin-coloured speck on soldier_male's shirt
  beside the left armpit (about 3 px in a showcase capture); a batch model made again on its own where it deserves it.

## One body per figure for the nameless (ruled 2026-12-15)

The Director: *"Nós vamos criar modelos personalizados para todos os personagens que tenham um nome. Porém os demais precisam usar
as mesmas animações, então vamos tentar uniformizar os corpos de maneira que os esqueletos sirvam para todos os thugs, especialmente
a questão das mão e dos dedos [...] se precisar eu posso adaptar o mesh dos bustos para encaixar no corpo dos agentes."*

- A character with a name gets a model of its own. The rest share the Agent's body (male / female) without the coat: hands, shirt,
  trousers, belt, buckle, shoes, unchanged, plus a head of its own.
- **Tested** with the biker heads: `ASSETS/MODELS/actors/enemies/shared/work/THUG_BODY_TEST_<FIG>.blend` (flat placeholder colours).
  Hands and fingers follow the guard animation cleanly. Owed: the head's lower edge (an opening at the male's nape, a ragged front
  edge under the beard), which the Director adapts; then the clothes' textures and the game GLB (not built).

**Neck base (2026-12-15, later).** `tools/asset_generation/tripo/enemy_shared_body.py` writes `shared/work/THUG_BASE_<FIG>.blend` (supersedes
the `THUG_BODY_TEST` files): the coatless Agent body, a `Neck` cut from the Agent's own head (closed on top, held inside a narrow column above the
collar), and each pool head in a collection of its own, trimmed below the shared seam in this copy only. Show one `head ...` collection to swap.
Grips: the hand mesh is the Agent's to the vertex; 8 weapons viewed on both figures from the draw timelines. Owed: ragged under-jaw edges,
a small side gap on the FID head, clothes textures, the game GLB and a look in the game.

**Head bench and the plan beyond it (Director, 2026-12-15).** The neck seams were still poor, so the Director edits them by hand: `THUG_HEAD_BENCH.blend`
(`enemy_head_bench.py`) holds the two headless bodies and one station per head (a bust of linked copies of the body's shirt and neck, so one
neck edit shows on every station). The edited heads are then saved as a head bank. From here **the nameless are one male and one female body
(every animation and grip reused); every new head is generated without a body, with more definition; the unique characters keep models of
their own; class adaptations come in the ENEMIES milestone.**

**A head he edited: the map put back in step with the mesh (2026-12-16).** Blender gives a new face the UVs of the corners it was made from,
so the neck he pulled longer drew whatever lies between them on the sheet: the female biker's nape showed her lips and the tip of her nose
(his find; the first repair read only the colour at each corner and had called those faces clean). `enemy_head_repair.py`, rewritten, reads no
colours: the faces he did not touch get the original's UVs, side and normals back, the new neck is unrolled on a strip of its own below the
jaw line (`neck_unroll.py`), the hair at the nape follows the painted hairline, and `head_reform.json`'s `head_uv` moves the corners where
the original already read the wrong paint (six, on her ponytail). Vertices, weights and placement stay his. It writes nothing when a face of
the neck is turned over or a new face shows the paint of another place. **The bench is `THUG_HEAD_BENCH_v5.blend`; run the tool on each head he
edits** (not on the FID guard's: 124 of his 493 skin faces are on FaceUV, the tool refuses him). Owed: a look in the game, with the head bank.

**The other four heads (bench v6, 2026-12-17).** The Director finished the shapes of `Head_biker_male`, `Head_corp_male`,
`Head_soldier_male` and `Head_guard_male` in v5; `THUG_HEAD_BENCH_v6.blend` is that file with their necks repaired by the tool, rewritten
for them. A face he only pulled keeps its paint; the new neck is unrolled in one piece on the map's skin; the slips that do not show are
cleaned (loose edges; the biker's doubled ring and a slit; a second wall inside the corporate's and the guard's necks). The normals are
the original's where he changed nothing and the shape's own where he did, with a 20 mm fade. Measured against v5: the biker's and the
soldier's surfaces are his, the guard's lost only the inner wall and its lid, the corporate's nape moves 0.6 mm where a 1.5 mm fold
closed; the other 20 objects are identical. `neck_under` (the biker's beard hangs over the neck) and `neck_foot_u` (the soldier's nape
hair ends in a hairline at the original's height) are new in their `head_reform.json`. The FID guard's head has the same kind of map as
the others, its axis 3 mm to the side. Open: the rewritten tool refuses the female biker's v4 ("no place on the map", five faces at
the front of the foot) and writes nothing; her map in v5 and v6 is the one the earlier version of the tool made. None of this is in the
game yet.

**The pool in the game (2026-12-17).** `enemy_pool_export.py` puts each bench-v6 head on the Agent's coatless body, one GLB per
character (`ENEMY_<CHARACTER>_POOL.glb`), the hands coloured from the head's neck; `ActorMesh3D` families `_pool_<character>`, with an
optional `scale` for the whole figure (biker_male and soldier_male at 1.1, the Director's call; the weapon in the hand scales with it).
PLAYGROUND's guards 3, 4, 6, 7, 8 wear them. Guards hold no weapon yet: weapons and patrol poses are next.

### 12.17 The thugs' outfits, painted by rule on the shared body (2026-12-18, installed in the game)

The Director: change the thugs' clothes on the Agent's body, aiming at the concepts, but texture them deliberately: standard shirts,
trousers, pockets, belts and trimmings with a logic, not a copy of the references.

`enemy_outfit_specs.py` holds one grammar and four outfits (Bunsen, Calm Waters, Corporation, FID); `enemy_outfit.py` unwraps the
pool body's garments into one 1024 atlas and paints every texel from its point on the rest figure, so one spec dresses both figures.
It renders four views per head into `temp/work/outfits/`. Every trimming is paint: the garments have no pocket or pouch geometry, and
the shirt mesh keeps its pointed collar under every collar style. **Installed (2026-12-18):** `enemy_outfit.py ... --install` writes the atlas UVs and one `Enemy_body` material into each
`ENEMY_<CHARACTER>_POOL.glb` and the atlas to `textures/enemy_<character>_pool_body.png` (1024, compressed, no mipmaps, as the head
maps); `ActorMesh3D` maps it. Run it again for each head after any `enemy_pool_export.py`. Since §12.18 those GLBs are the WHOLE
models, in `work/`, and `enemy_pool_pack.py` writes what the game loads from them.

### 12.18 What a pool thug loads: one shared body, a head of its own, no arms it does not use (2026-12-18)

The Director, on the Moto's numbers of the same day: *"as cabeças e as roupas novas distorcem a eficiência do jogo. Na realidade vamos
ter menos corpos e menos animações por conta da repetição dos esqueletos e poses. Mesmo assim, faça tudo o que puder para tornar o
sistema mais eficiente."*

**The models.** `enemy_pool_pack.py` (plain Python, no Blender) reads each whole model, `<character>/work/ENEMY_<CHARACTER>_POOL.glb`,
and writes `enemies/shared/game/POOL_BODY_<FIG>.glb` (the five garments as one surface, one file per figure: it fails when two thugs'
bodies differ) and `<character>/game/ENEMY_<CHARACTER>_POOL.glb` (the head and the hands as one surface, the hair map's if it has
one). No image is inside any of them. The hands read one flat spot of the head's own map, the neck's skin, so a repainted skin reaches
them when the packer runs again. A thug draws in 2 calls (3 with hair) instead of 7-8, and the thugs of a figure share one body in
memory. `ActorMesh3D`: a pool row's `body` names that shared file and `_tripo_scene` hangs the head on its skeleton.

**A new pool thug** costs a head (GLB + a 1024 map) and, with an outfit of its own, a 1024 atlas: `enemy_pool_export.py` (from the
bench) -> `enemy_outfit.py ... --install` -> `enemy_pool_pack.py` -> a row in `TRIPO_BY_FAMILY`. A new atlas on the same UVs needs
no packing.

**The poses.** A guard used to be built with every weapon's draw (about thirty pose layers, each worked through on every frame). Now
an actor that is not the Agent gets the arms' layers the first time it takes a weapon or throws (`ActorMesh3D._build_arms`), each
weapon's draw is built the first time that weapon is asked for (`_aim_set`), the pose paths and the timelines are read once and shared
by every figure with the same skeleton (`ActorAimPose3D.load_shared`, `AimSequence.shared`), and a layer with nothing to do is switched
off (`active`). This is what the next step, weapons in the guards' hands, stands on: five guards with the same gun hold one copy of it.
Tried on PLAYGROUND's eight guards with a test run that armed them: `ActorPose.set_weapon` + `set_grip("_aimed")` draws the pistol,
`set_grip("")` puts it away, and the bullpup comes to the shoulder, on the men and on the woman.

**Found on the way: biker_female had not moved since 2026-12-17.** Her whole model's skeleton was called `Armature_F`, so none of the
game set's tracks found her bones (16 405 warnings a load, 0.7 s of it) and she stood in the rest pose. The packer always writes
`Armature`; she now idles, turns and patrols. Her figure still has no club blow nor falls (§12.16: the male game set only).

**Checked.** The four men at the closest zoom from four views: at most 74 px over 8/255, two boots of the old code differ by up to 7.
The code, old against new, filmed at a fixed frame rate on both figures (walk, run, crouch, the draws and shots of four guns and a
club, a throw, guards alerted, turned and knocked out): 4 440 frames, every one identical. The cost on the Moto is in
`PERFORMANCE_BUDGET_MASTER_PLAN`, the 2026-12-18 block.

### 12.19 The main weapon in hand, carried at ease on patrol (2026-12-18)

The Director: *"Cria uma pose simples pra cada guarda, segurando sua arma de maneira casual no modo de ronda"*, and on the first version (one
pose each): *"precisamos fazer eles darem uma variada nas poses conforme o tempo passa"*. These are the RELAXED poses; the alert
one is below, those of an enemy with only a pistol come later.

| Hold | Hands | When | Who |
|---|---|---|---|
| `two_low` | both, muzzle diagonally down | standing, walking | every guard |
| `two_high` | both, muzzle diagonally up | standing, walking | every guard |
| `one_up` | right, barrel straight up | standing | every guard |
| `one_down` | right, barrel straight down | standing | every guard |
| `shoulder` | right, the upright gun leaned back onto the shoulder in the same grip (sights down) | standing, reached through `one_up` | the FID's `shotgun` only (a magazine or a short gun does not lie there) |

Weapons: FID `shotgun`, Calm Waters `assault_rifle`, Bunsen `shotgun_sawed_off` (both figures), Corporation `submachine_gun`.

**The rhythm.** Standing, one hand (5-9 s) and both hands (3-5 s) take turns, never the same one-handed hold twice running, each guard on his
own clock; a move brings both hands to the weapon (`ActorMesh3D`, the `CARRY_*` constants). `ActorCarryPose3D` eases from any hold to any other.
**The guards walk now:** they used to slide in the idle pose, since nothing told their `ActorPose` of a step; `GuardEnemy._step_next` does, at
an even pace (it was eased in and out of every cell). On patrol a step is the agent's 0.56 s (`PATROL_STEP_S`; the Director: *"os guardas vão
caminhar mesmo"*).
**A calm patrol moves all at once** (the Director, the same day: to save enemy-turn time during development, *"depois vamos testar isso na
milestone de gameplay"*): `EnemyPhaseController.run_guards_together` overlaps only the walking; the looks, choices and noises keep the guards'
order, and a chosen cell is taken at once. The camera stays on the agent. With any guard in alert, chase or search (or when a first look starts
one) they go one at a time, as before. PLAYGROUND's nine guards: 1.3 s together, 9.3 s one by one. The turn now waits for each walk to end.

**How.** `godot/scripts/tools/carry_pose.gd` takes the hands' grip and the fingers from the last stop of each weapon's own draw, places
the gun against the body (`HOLDS`, `CARRIES`) and solves the arms; it writes `poses/<figure>/carry_<weapon>_<hold>.json`, a file like any posed
by hand (`"hand": true` in it keeps the tool off), then `tripo_game_clips.gd` takes it into the game set. `--sheet <png>` draws them all;
`--film <folder>` films the passages with the game's own layer and prints how near the barrel comes to the head (straight to the shoulder it
went through it, 0.013 of a 1 m figure from the middle of the head; through `one_up` 0.12). It also prints how far each hand
is turned about its forearm: `two_low` had the left one at 159-169 degrees from thumb up (the elbow out), so every passage to it spun the hand the
wrong way round; with the elbow by the ribs and the hand slid 15 degrees round the forend it is 87-107 (flesh has about 90). The shoulder rest was first rolled sights up, which
folded the right wrist to 131 degrees and spun the gun on the way: never roll a gun in the hand between holds, lean it. The reveal silhouette's tolerance is 0.7 for a
figure with a weapon in sight (`CARRY_REVEAL_DEPTH`): at 0.3 it striped his own body in the open.

**ON THE ALERT (2026-12-19).** The Director: *"vai ser a posição do HIP das armas que fizemos para os agentes, enquanto os inimigos andam e giram o
tronco e cabeça para os lados, procurando alguma coisa"*. In every state but patrol the hold is `hip`: `carry_pose.gd` takes the gun's place
against the chest, the elbows and the clavicles from the `hip` marker of the weapon's own draw and solves the arms in the same grip. While
suspicious, alert or searching he looks from side to side (`GuardEnemy._look_about`); the trunk takes 55 % of it, up to 35 degrees, the gun with
it, the head the rest (`ActorMesh3D`, the `ALERT_*` constants); he walks at the patrol's 0.56 s a cell. The cone is whole on the alert and 40 %
at ease (`AI_MASTER_PLAN`, Guard Vision Cone); the Director finds the alert's *"muito grande"*, to be worked out again at GAMEPLAY.

**Open.** The passage to the aim is `MOVEMENT` §11.6 step 11's. The chase keeps its old pace (0.10 s a cell) with the walk clip: it wants a run.
A guard knocked out falls with the
weapon in his hand (no drop). The Moto is unmeasured with
the weapons on. The long guns neither rise to the aim nor fire; the pistols do (§12.20).

### 12.20 The pistol: at ease, on the alert, stowed on the body, raised and fired (2026-12-19)

The Director: *"Quando estiverem relaxados eles podem segurar a pistola apontando pra baixo ou com o braço dobrado apontando pra cima. Quando
estiverem alertas, usam basicamente a mesma pose do AIM que fizemos para as pistolas (...) porém apontando pro chão enquanto andam. Ao detectar
o agente, eles sobem a arma para a pose do AIM na altura dos olhos e atiram. Os inimigos não precisam andar sempre com a pistola empunhada."*

| Hold | Hands | When |
|---|---|---|
| stowed | none on it | at ease, standing or walking (9-18 s at a time) |
| `one_down` | right, pointing at the ground | at ease, standing or walking |
| `one_up` | right, the arm bent, pointing up | at ease, standing |
| `low` | both, the aim's own grip, pointing at the ground | suspicious, alert, search, chase: standing or walking |
| the aim | both, at eye height | while he has the agent in sight, on the alert or in a chase |

| Place | Who | What holds it |
|---|---|---|
| `belt` | the FID's guard, Calm Waters' soldier | `HOLSTER_BELT_<FIG>.glb`, on the right hip |
| `armpit` | the Corporation; the other officers when they come onto the map | `HOLSTER_ARMPIT_<FIG>.glb`: under the left arm, the harness over both shoulders, a magazine pouch |
| `front` | Bunsen, the male | tucked in the trousers |
| `back` | Bunsen, the female | tucked in the trousers |

The place is the body's (`ActorMesh3D.TRIPO_BY_FAMILY` `stow`), the pistol is the map's (`actors.weapons`, `MAPFILE_REFERENCE`); any of the H1 rows
works, they share one grip. PLAYGROUND has five more guards with pistols beside the ones with long guns (POI `pool_pistols_yard`), so its older
device numbers do not compare any more.

**The holsters are ours.** No CC0 one was found (Sketchfab's CC0 filter, Poly Pizza and OpenGameArt have none; CGTrader's are paid).
`tools/asset_generation/weapons/holsters.py` builds the sleeve round the family's pistols where the pose file says the gun is stowed, and lays the
harness on the shared body's surface, skinned like the cloth under it. Black (`LEATHER`); brown is `5a3a24`. **To move a stowed gun:** `STOWS` in
`carry_pose.gd` (`-- --only pistol_`), then `holsters.py`, let Godot import, then `tripo_game_clips.gd`.

**Drawing and putting away.** Two poses per place: `reach_<place>` (the hand on the stowed gun) and `lift_<place>` (the gun just clear of it). The
gun rides the body until the hand is on it, then the hand (`ActorCarryPose3D.in_hand`). Out, he changes hold two or three times and puts it away.

**The raise (`ActorRaisePose3D`).** From whatever he is doing to the agent's own aim, 0.55 s, and back in 0.45 s. Blending the joints alone parted the left
hand from the gun by up to 5.9 cm on the male and 4.1 on the female, and slid the feet: the left hand is solved onto the gun all the way, and
the feet go one at a time, the right first. From the holster to the aim it is about 1 s.

**Who raises and who fires.** A guard with a pistol raises as soon as a look puts him in alert or in chase with the agent in sight, in the player's turn too, turns
after him and lowers when he loses him (`GuardEnemy._aim_at`). In the enemies' turn, with him in his sights, he fires ONE round instead of walking
(`EnemyPhaseController._act`, `TurnController._guard_fires`). ⚠️ **The shot is only drawn** (flash, kick, tracer): no damage, no mark on a wall, no
noise; those, the odds and how many rounds are GAMEPLAY's. A guard knocked out drops his aim and takes no turn: since the club came in
(2026-12-14) he had gone on walking his round lying down. The scenario step `end_turn` runs a real enemies' turn for a take.

**Open.** Officers with the coat draw from it as the Agent does, or from the armpit harness (built on the pool's bodies): when the first one comes
onto the map. The long guns could rise and fire by the same path. The Moto is unmeasured with the holsters and the five guards.

### 12.21 The guards fire like the Agent: the rulings, and the shot's one path (2026-12-19/20)

**The rulings (Director, 2026-12-19, in a planning session; the work is `PROMPTS/ENEMIES-12.21_GUARDS_FIRE_LIKE_THE_AGENT.md`).**
1. *"As armas vão funcionar como as do agente, acertando ou errando e destruindo o cenário."* A guard's round takes the Agent's own path: the
   to-hit die rolls and stays forced to MISS, and the round breaks the scenery behind the Agent. **The hit comes for both sides together at
   GAMEPLAY-01, with its formula** (his choice).
2. A long gun has the Agent's dynamic (D43): *"anda e atira na cintura, ou anda e sobe a mira atirando no próximo turno, ou fica parado, sobe a
   mira e atira."* The play is chosen by the situation (his choice): with the agent in sight at the start of the guard's turn he stands, raises
   and fires; seen only after moving, close he fires from the hip, far he raises and fires on his next turn (the distance is one value for
   GAMEPLAY to tune). Derived and told him the same day: a pistol has no hip, so it fires in the turn it goes up; a long gun rises only in the
   guard's own turn; bursts and pellets as the Agent's; a shot makes no noise (the Agent's makes none either).
3. The chase runs with the normal run, the weapon in the hands, and stops with it at the hip (*"Quando param, a arma fica na posição do HIP"*;
   a pistol, with no hip, at `low`). The stealth run is not for the enemies, only for specific cases (the masked assassin, `DESIGN` §2.2).
4. *"Completa o que está faltando, vamos usar o corp com coldre na axila, fazer as armas que sobem"*: the Corporation's armpit holster stays as
   built (PLAYGROUND guard 10).
5. A register of the poses: *"além do banco de animações, vamos fazer um cadastro/glossário das diferentes poses que cada ator pode performar,
   com um pequeno print do lado"* (the prompt's part E proposes `ASSETS/ANIMATIONS/poses/GLOSSARY.md`, generated, about 128 px a figure).

**BUILT 2026-12-20: the shot's one path (the prompt's part A).** The resolution half of `AgentShotController` (the plan the precook warms, the
roll, the rounds, their landing, the commit and the render pass) moved unchanged into `ShotResolver` (`world/controllers/shot_resolver.gd`,
the room's `_shot_resolver`). The Agent's flow (the menus, D43's stages, the precook at target selection) calls it, and the guards' turn is to
call it too. Its shooter is any node with `cell`, `muzzle_points()`, `muzzle_origin()` and `play_shot_kick()`; the salt names who fires
(`AGENTSHOT`, so the Agent's salts are what they were). The controller went from 1 835 lines to 688; the `WeaponBenchController` its notes
compare it with is gone, so this is the only copy. Checked in a cloud Linux build (Godot 4.7.2 on software rendering, not the Director's
Mac): the lint passes, and the Agent's shot at PLAYGROUND's brick trio prints the same tallies before and after (the pistol 1 voxel, the
shotgun 24 pellets and 29 voxels, the assault rifle 3 rounds and 23 voxels, with the same punches and rubble). `shot_3d_gate.py` passes on
concrete; on brick its UNSHOT control moved 409 px between two captures of a scene that never runs the shot (software-rendering noise, to be
run again on the Mac).

**BUILT 2026-12-20 (on the Mac): the long guns go up (part C).** A guard's carried long gun rises from the alert's `hip` carry to the last stop
of its weapon's draw (`ActorMesh3D._build_long_raise`, on `ActorRaisePose3D`), in the draw's own hip-to-eye time; the muzzle, the kick and the case
act on the carried gun. Half way up the joints' blend put the forend up to 9 cm (of the 1 m figure) past the left arm's reach, so
`ActorRaisePose3D` now brings the gun toward that shoulder by what is missing. Measured on both figures (`carry_pose.gd --film`): the support hand
does not move on the gun (0.000), and the barrel comes no nearer the middle of the head than 0.098 (the head's half-width is about 0.06). In game,
forced by a temporary edit, every long gun of PLAYGROUND reached the aim with a muzzle and a kick. Nothing raised it in play until part B.

**BUILT 2026-12-20: the chase runs (part D); the cone is the dev vision's alone.** A CHASE move calls `ActorPose.set_dash(true)` and steps at `Agent.dash_step_duration` (0.32 s, one source); `VisionCone3D` shows only while `dev_vision` is on (default off). Pending: the log read of the step, the pistol and female runs, the stop at the hip. **Part E (pose glossary) is postponed to the end of the MOVEMENT milestone (Director).**

**BUILT 2026-12-20: the guard's firing turn (part B).** `TurnController._guard_fires` picks the play (`HIP_SHOT_MAX_GU` 3.0, a var) and fires
through `ShotResolver` (`GUARDSHOT_<id>`, precooked before the gun moves); `GuardEnemy` is the shooter (`muzzle_points`, `play_shot_kick`) and
raises a long gun only in its own turn (`ready_weapon`). A guard seen only after moving shoots at the end of that turn
(`EnemyPhaseController._shoot_after_move`). A guard nothing draws does not fire (Director, 2026-12-20: a hidden guard does not see the agent in
the first place; judged at GAMEPLAY). Filmed in PLAYGROUND: in sight, hip, far (raise, then the shot next turn), the female sawed-off, and both
figures' pistols, each a forced MISS with its tally. The "seen only after moving" plays were filmed with the first look switched off by a
temporary edit. Not exercised in game: a burst (assault rifle, SMG).

**The Agent moves as they do (Director, 2026-12-25):** in a fight his long gun stays at the hip as he walks and runs (*"Os inimigos vão se locomover dessa forma e o agente
apenas acompanha"*; `DESIGN` §8.11, `MOVEMENT` §11.6 step 10).

**When they shoot at an Agent in cover, and when they answer his shot — ✅ RULED 2026-12-27, built at GAMEPLAY-01:** `WEAPON_MASTER_PLAN` §5d, points 8 to 12 (Director: *"Durante o tiro eles podem estar em overwatch e responder ao
ataque dos agentes. Mas no turno inimigo, eles vão querer flankear se possível e atirar na GU do agente na esquina"*).

**Open (the prompt's D to G):** the chase run, the pose glossary, the Moto, and their records.

### 12.22 What the guards do while they stand: the idle acts, and the visit to the wall (2026-12-21/23)

**The rules (Director, 2026-12-21).** A guard's idle is dealt from a shuffled deck, every act once before any twice (*"tentando usar o mesmo loop depois
que os demais ja tiverem sido utilizados"*); the feet planted, no jump cut. Any cell with a wall on an edge may host a wall act, none otherwise. Back to
the wall: alone or with someone in front. A shoulder on it: only when another character stands in the next cell along the wall. Crossed arms and a hand
in the pocket: unarmed, or with a pistol, which goes to its holster; a long gun keeps the stance, held low in both hands. The Agent has no wall pose.

**How it goes (Director, 2026-12-22; the motion is the blocks of 2026-12-22 and 23 in `PROMPTS/DONE/MOVEMENT_LOG_TO_2026-12-25.md`).** He turns on the spot, a quarter or half a
turn at once, until his back is to the wall, lets himself fall back onto it (seat, then back), stays, comes off the same way and turns back to where he
was looking. An alarm takes him off it by the same passages, faster, and he stays facing the room.

**What he sees from there (Director, 2026-12-23).** *"Quem encosta olha pra onde estiver a cabeça virada. Se está de costas pra parede olha na direção
oposta. Quando estiverem nessa pose estarão relaxados, então a visão vai ficar pequena, e mais focada no chão, dando oportunidade de passar
despercebido."* So the lean is a state of the GUARD, no longer an idle act of his figure (until then it came and went by the clock, 8 to 12 s, and
waiting without spending a turn would have opened the way): decided as the player's turn starts, for 2 or 3 of them at a post, until he walks on on a
round. The numbers and the rule for whoever reads his sight are in `docs/systems/AI_MASTER_PLAN.md` ("Leaning on a wall he sees little"). The heads look
at the floor in every pose, and the drawn beam is pegged to the eyes, there and everywhere (2026-12-23, the same document).

**What holds him (Director, 2026-12-21: any wall; 2026-12-23: not cloth or cardboard).** `EdgeRegistry.holds_who_leans`: a wall, a divider or the side of
a solid block that starts on the floor and has its face in his own GU, of any material but glass, cloth and cardboard, that no blast has opened. ⚠️ Until
2026-12-23 it read the blocked EDGES, and a solid block blocks its cell instead, so a wall made of blocks never counted: every interior wall of
`SEG_TYPICAL`, the sample walls of PLAYGROUND. No guard of either map stops beside a wall today; the bench is `WALL_LAB`.

| Piece | Where |
|---|---|
| The decision, and what he sees | `GuardEnemy.settle` / `lean_on` / `leave_wall`, `TurnController._settle_guards`, `Room.leaning_walls` (`stealth_core_selftest` [6]) |
| The deck of the other idle acts | `IdleActs`, `ActorMesh3D._deal_idle_act` |
| The visit, passage by passage | `WallVisit`, `ActorMesh3D._update_visit`; which of the poses it is, is dealt there (`wall_visit_selftest`) |
| The clips: `turn_*`, `half_turn_*`, `lean_*`, `wall_*` (one set per body size) | `TripoFigure.build_library`, `step_turn.gd`, `wall_pose.gd`, `TripoWallLean` |
| The bench | `maps/WALL_LAB.map.json` (take `wall_turns`), scenario step `guard_lean <guard> <turns>`, `INFILTRAITOR_IDLE_WALL_POSE=<back, back_foot, back_pockets, side>` |

**The feet slide a little, and it stays so (2026-12-30).** The Director saw it; it is in Tripo's clips: the weight is shifted by dragging a foot with the sole on the floor, 9 to 13 cm in the plain
idle, up to 20 in `scratch` (the 1 m figure). Both feet were pinned and the legs solved again (`PlantedIdle`, commit `a83670a5`): 0 cm, but the knees trembled, and he had the clips put back as they
were (*"Se estiver incomodando a gente corrige em outra oportunidade"*). If it is taken up again: look at the knees frame by frame first; the leg is near its full length there, where a small move of the Hips is
a large one of the knee (likely, not measured).

**The reveal silhouette (2026-12-30, Director).** Never over another figure (each marks the stencil where it is seen), and never where the cut-away shows him: the cut or the silhouette, not both
(`Board3DLive.cut_shows`). Behind a wall that stands it is as it was. The pass no longer reads the screen's depth. *Owed:* one look on the Moto.

**Open.** The deck deals on the alert too: a suspicious guard bends to scratch his foot, and `look_around` / `standing_relax` add up to 43 degrees to the
alert's own 60, so a head reaches 100 off the body (measured 2026-12-23; for the ENEMIES milestone). A guard on his round who
leans goes from the wall straight into his walk, over 0.25 s. Of the three falls of a guard knocked out from the front
one goes backward, as meant (`club_ko_front`, §12.16: away from the Agent): with a wall at his back `swing_at` picks another (2026-12-23). The cigarette and the other act props wait for
this milestone.

### 12.23 Two at one corner, one high and one low (planned, 2026-12-26)

From the Director's cover references (`MOVEMENT` §11.10): a corner held by two, one standing and one kneeling, firing side by side. His words: *"sua ideia de usar para os inimigos em dupla é boa. Cria uma situação
bem difícil. Vamos deixar planejado."* It needs `MOVEMENT`'s two corner bodies (standing and kneeling) solved for the guards' body sizes, `CoverQuery.toward` for their side of the corner, and a rule of the ENEMIES
milestone: who calls the other, when they hold a corner instead of chasing. A GU holds one actor today: either the two stand in the GUs on either side of the wall's end, or the rule of one per GU is opened here.
When they do it: one holds the end while the other goes round, a trained enemy's play (`WEAPON_MASTER_PLAN` §5d, point 12, ruled 2026-12-27).
