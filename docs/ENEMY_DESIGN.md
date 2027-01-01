# Enemy Design

Purpose: audit of the current enemies, a proposed roster of original Wildroot enemies, a difficulty curve across dungeons, and a per-room placement plan for Dungeon 1. Read before adding or changing enemies or placing them in rooms. Dungeon design rules `DR1`–`DR16` live in [DUNGEON_RULES.md](DUNGEON_RULES.md) (superseding `R3`, `R8`, `R9`, `R13` in [LEVEL_DESIGN.md](LEVEL_DESIGN.md)); constraints `C1`/`C2` come from [LEVEL_DESIGN.md](LEVEL_DESIGN.md); item rules `I1`–`I11` come from [ITEM_DESIGN.md](ITEM_DESIGN.md); the Dungeon 1 rooms come from [DUNGEON_1.md](DUNGEON_1.md). Everything below the audit is **[Draft — for review]**.

Audited against `main` at `daa2fdd`. This is design only: no game code, scenes or assets were changed.

## Units and baselines

> **Placeholder:** the names and design of specific items in this section are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

- **Damage and health** are in half-heart units, the same as the code. The hero starts with 6 half-hearts (3 hearts).
- **Sword:** 1 damage per swing (`player.gd`, `sword_damage = 1`).
- **Emberseed:** a straight-line fire shot. Speed 170 px/s, range 96 px, burst radius 12 px, 1 fire damage, 0.35 s cooldown (`items/emberseed.tres`). The shot passes its item entry as the damage source, so enemies can tell a fire hit from a sword hit (`emberseed_projectile.gd`).
- **Enemy damage:** for now every regular enemy deals 1 damage per hit, everywhere: Dungeon 1, the overworld, Dungeon 2 and later dungeons. Bryce will fine-tune damage later (decided Dec 27).
- **Hero walking speed:** 540 px/s (5.625 tiles/s at 96 px tiles). After a hit the hero is invulnerable for 0.8 s.
- **Enemy memory:** a defeated enemy is saved by `room scene#node name` (`Game.mark_defeated`), so it stays gone when the room reloads. Mini-boss and boss doors seal during their fights (`fight_room.gd`).

## 1. Current enemy audit

> **Placeholder:** the names and design of specific items in this section and its subsections are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

### 1.1 Summary

| Enemy | File | Role | HP | Contact damage | Movement | Attacks | Sword | Emberseed |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Slime | `enemy.gd` / `enemy.tscn` | Base class and training dummy | 3 | 1 | None. It only slides from knockback. | None | 1 per hit, knocked back | 1 per hit (normal damage) |
| Cave bat | `bat.gd` | Flier | 2 | 1 | Circles its spawn point (radius 22 px). After knockback it re-centers on its new spot. | None | 1 per hit | 1 per hit |
| Beetle | `beetle.gd` | Ground crawler | 3 | 1 | Paces left and right, 36 px each way, at 28 px/s. | None | 1 per hit | 1 per hit |
| Bramble Stalker | `bramble_stalker.gd` | Dungeon 1 mini-boss | 8 | 1 | Charges in a straight line at 110 px/s, or 150 px/s at half HP or less. | Charge, thorn spin | Rear hits only, and never during a charge. Front and sides deflect. | Deflected: only the sword (`source == null`) can damage it. |
| Briarheart | `briarheart.gd` | Dungeon 1 boss | 12 | 1 | Stationary | Root sweep; in phase 2 also vine hazards | Only while the core is exposed | Burns the vine armor off for 6 s. On the exposed core in phase 2 it stuns for 0.8 s. |

Shared behavior from `Enemy`: a hit flashes the sprite red and knocks it back. At 0 HP the enemy blinks, shrinks and is removed, and `sfx_enemy_death` plays. Contact damage comes from an area a little larger than the hurtbox.

### 1.2 Bramble Stalker details (mini-boss)

- **Pattern:** charge windup, charge, then spin windup, spin, recover, repeating.
- **Charge windup:** 1.5 s. It faces the player and flashes orange. It faces the player again when the charge starts.
- **Charge:** lasts up to 0.9 s (0.68 s when enraged). If it hits a wall it is stunned for 1.5 s, tinted blue-grey.
- **Spin windup:** 1.2 s, flashing red. The spin lasts 0.55 s with a thorn ring of radius 14 px that deals 1. Then it recovers for 1.0 s, tinted pale green.
- **Enraged:** at 4 HP or less.
- **Doc vs code:** the first-pass notes in `DUNGEON_1.md` say the charge tell is about 0.8 s and the spin tell about 0.5 s. The code uses 1.5 s and 1.2 s, which is much more generous.

### 1.3 Briarheart details (boss)

- **Armor:** vine armor ignores the sword. An Emberseed hit, or both room braziers lit, opens it for 6.0 s. When it closes, both braziers go out.
- **Phase 1 (12 to 7 HP):** a root sweep aimed at the player every 2.1 s. The sweep warns for 0.75 s, then strikes for 0.28 s along a line 112 px long and 16 px thick, dealing 1.
- **Phase 2 (6 to 0 HP):** attacks every 1.15 s. Every second attack sends 1–2 vine hazards toward the braziers instead of a sweep. The hazards creep at 34 px/s, deal 1, and snuff any brazier they touch. The Emberseed burns them away. Sweeps warn for only 0.45 s.
- **Stun:** an Emberseed hit on the exposed core in phase 2 stuns it for 0.8 s.

### 1.4 Where enemies are placed now

| Coord | Room | Scene | Enemies placed now | Count |
| --- | --- | --- | --- | --- |
| `(1,0)` | Entrance | `rooms/d1_entrance.tscn` | none | 0 |
| `(1,1)` | Central Hub | `rooms/d1_central_hub.tscn` | 2 beetles | 2 |
| `(0,1)` | West Brazier Room | `rooms/d1_west_brazier.tscn` | 2 beetles | 2 |
| `(0,2)` | West Key Room | `rooms/d1_west_key.tscn` | 1 beetle, 1 bat | 2 |
| `(0,0)` | SW Alcove | `rooms/d1_sw_alcove.tscn` | 1 bat | 1 |
| `(1,2)` | North Item Vault | `rooms/d1_item_vault.tscn` | none | 0 |
| `(2,1)` | East Entry Hall | `rooms/d1_east_entry.tscn` | 2 beetles | 2 |
| `(3,1)` | Mini-boss Arena | `rooms/d1_miniboss.tscn` | Bramble Stalker | 1 |
| `(3,0)` | SE Optional Vault | `rooms/d1_se_vault.tscn` | 2 bats | 2 |
| `(3,2)` | East Channel Room | `rooms/d1_east_channel.tscn` | 2 beetles, 1 bat | 3 |
| `(2,2)` | Boss Key Vault | `rooms/d1_boss_key.tscn` | 1 beetle | 1 |
| `(1,3)` | Boss Antechamber | `rooms/d1_boss_antechamber.tscn` | none | 0 |
| `(2,3)` | Boss Room | `rooms/d1_boss_room.tscn` | Briarheart | 1 |

The slime is placed only in `main.tscn`, the old combat sandbox. No Dungeon 1 room uses it. The overworld (`overworld.tscn`) has no enemies.

**Why rooms feel safe now:** the 14 regular enemies in Dungeon 1 are all beetles and bats. None of them chases, aims or attacks. They move slowly (the beetle at 28 px/s, under a third of the hero's speed) or drift in place, and they ignore the player. The only threat is bumping into one. Danger has to come from enemies that act on the player.

### 1.5 Dungeon 2 current enemies

Dungeon 2, Hanging Canopy, is built on `main`. Its 16 rooms place 6 Barkguards, 5 Lashvines, 4 beetles and 6 bats (21 regular enemies), plus the Canopy Snapper in `rooms/d2_miniboss.tscn` and Boughmother in `rooms/d2_boss_room.tscn`. The room scenes do not override these enemies' HP or contact damage.

| Enemy | File | Role | HP | Contact damage | Movement | Attacks | Sword | Emberseed | Vine Whip |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Barkguard | `barkguard.gd` / `barkguard.tscn` | Dungeon 2 shield blocker | 4 | 1 | Walks toward the hero at 36 px/s, always facing them. | Shield bash (1) | Front deflects unless it is recovering or exposed; side and rear hits deal damage. | Front hit is deflected unless recovering or exposed; otherwise exposes it for 3 s without dealing damage. | Can damage it from the front. A pull moves it to 20 px from the hero and exposes it for 3 s. |
| Lashvine | `lashvine.gd` / `lashvine.tscn` | Dungeon 2 rooted reach attacker | 5 | 1 | Stationary, no knockback. | Vine lash (1) | Normal damage | At least 2 damage; interrupts it into recovery. | Normal damage |
| Canopy Snapper | `canopy_snapper.gd` / `canopy_snapper.tscn` | Dungeon 2 mini-boss | 12 | 1 | Lunges toward the hero at 110 px/s, or 150 px/s at 6 HP or less. | Lunge and sweep; grabs from 6 HP or less (1 each) | Frontal hits are deflected; other hits deal damage. | No damage | No damage |
| Boughmother | `boughmother.gd` / `boughmother.tscn` | Dungeon 2 boss | 18 | 1 | Stationary, no knockback. | Close-range hit; from phase 2 also a wider hit and branch retraction; phase 3 also pulls the hero | Only while the core is open | Only while the core is open | Pulling a seed pod opens the core for 5 s. At 12 HP or less, a whip hit on the open core opens it for 6.5 s. |

- **Barkguard:** starts its bash when the hero is within 24 px. The tell lasts 0.5 s, the bash 0.18 s (moving at 70 px/s), and recovery 0.6 s.
- **Lashvine:** strikes along the nearest cardinal direction toward the hero when the hero is within 64 px. The tell lasts 0.5 s, the lash 0.25 s, and recovery 0.8 s.
- **Canopy Snapper:** alternates lunges and sweeps. A lunge is warned for 0.6 s (0.45 s at 6 HP or less), lasts up to 0.45 s, and is followed by 1.2 s of recovery. A sweep is warned for 0.5 s, hits within 28 px over 0.3 s, and is followed by 1.0 s of recovery. At 6 HP or less, each choice of next attack has a 34% chance of a grab: it disappears, tracks the hero for 0.8 s, appears there and grabs for 0.25 s.
- **Boughmother:** ignores all hits while its core is closed. It attacks every 1.8 s in phase 1 (18 to 13 HP), every 1.4 s in phase 2 (12 to 7 HP), and every 1.1 s in phase 3 (6 to 0 HP). Each attack deals 1 within 36 px. From phase 2 it also deals 1 within 90 px and retracts a swing branch for 2.4 s. In phase 3 it pulls the hero toward it at 28 px/s for 0.7 s, unless the hero is hopping. If the core is closed during an attack, the boss-room seed pods reset.

### 1.6 Dungeon 3 enemies

Dungeon 3 is built on `main`. Its 18 rooms place 9 Gustwings, 4 Rootbound Husks, 4 Barkguards, 4 Lashvines, 3 beetles and 2 bats (26 regular enemies, matching the room-by-room table), plus the Vane Sentinel in `rooms/d3_miniboss.tscn` and Stormcrown Roc in `rooms/d3_boss_room.tscn`. The room scenes do not override these enemies' HP or contact damage.

| Planned enemy | Planned role | Planned HP | Planned behavior |
| --- | --- | --- | --- |
| Rootbound Husk | Dungeon 3 regular, heavy bruiser | 6 | Slam shockwave with a 28 px radius. A Galeleaf Fan gust staggers it (optional). |
| Gustwing | Dungeon 3 regular, wind-lane flier | 5 | Glides back and forth along a fixed wind lane at 55 px/s and dives when the hero is ahead in the lane. Contact and dive deal 1. It flashes for 0.45 s before diving, then climbs back over 0.8 s. A Galeleaf Fan gust pushes it off its lane and stuns it for 1.0 s. |
| Vane Sentinel | Dungeon 3 mini-boss | 16 | Galeleaf Fan gusts stall its spinning vane blades and open a sword window. Spinning vane blades deflect front hits; its back and pauses take damage. Three phases; gust clap, vane sweep, and a spinning charge in the last phase. Attacks and contact deal 1. |
| Stormcrown Roc | Dungeon 3 boss | 24 | Sword hits reach it only when a Galeleaf Fan gust on a side wheel grounds it. Three phases; feather shots, pecks and sweeps, then dives and summoned Gustwings. |

### 1.7 Respawning

- **Dungeons (current code):** a defeated enemy is saved and stays gone for the rest of the run.
- **Overworld (decided by Bryce on Dec 27):** an overworld enemy the player kills stays gone as long as the player remains on the overworld. Overworld enemies respawn when the player enters a cave or dungeon and comes back out to the overworld.

## 2. Proposed roster [Draft — for review]

> **Placeholder:** the names and design of specific items in this section and its subsections are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

Eight original enemies. Names describe the creature and follow the Wildroot theme of plants, fire, wind, water, beasts and spirits. Later-dungeon enemies are kept generic; this roster draft was written before the Dungeon 2 spec ([DUNGEON_2.md](DUNGEON_2.md)) and the Dungeon 2 build, which now exist.

Design rules for the roster:

- **Every enemy acts on the player.** Each one has at least one aimed or triggered attack with a readable tell.
- **Every tell is visible and audible.** A color flash or pose change, plus a sound cue, before the attack.
- **Sword always works eventually.** No regular enemy needs a dungeon item to kill. Items make fights faster or safer (C1, R12).
- **Later items are optional shortcuts** against enemies, never required (C2).

### 2.1 Roster overview

| # | Enemy | Tier | Role | HP | Contact | Attack |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Thornling | Dungeon 1 | Short hop-lunge skirmisher | 2 | 1 | Lunge 1 |
| 2 | Sporepod | Dungeon 1 | Stationary ranged turret | 3 | 1 | Spore shot 1 |
| 3 | Cinder Moth | Dungeon 1 (after the Emberseed) | Brazier thief, flier | 2 | 1 | Snuffs braziers; dive 1 |
| 4 | Bristleback | Overworld | Line charger | 4 | 1 | Charge 1 |
| 5 | Mire Lurker | Overworld (water edges, bogs) | Ambush from cover | 3 | 1 | Tongue snap 1 |
| 6 | Barkguard | Dungeon 2 | Front-shield blocker | 4 | 1 | Shield bash 1 |
| 7 | Lashvine | Dungeon 2 | Mid-range reach attacker | 5 | 1 | Vine lash 1 |
| 8 | Rootbound Husk | Later dungeons (3+) | Heavy bruiser | 6 | 1 | Slam 1 |

The existing beetle and bat stay in the game as low-threat filler and combo partners.

### 2.2 Thornling (Dungeon 1)

- **Look:** a small knot of bramble on two root legs, with a single red thorn on its head.
- **Behavior:** wanders slowly (24 px/s). When the hero comes within 56 px it stops, crouches, then hops in a short lunge (about 28 px) toward where the hero stood. After landing it pauses, then wanders again.
- **HP:** 2. **Contact:** 1. **Lunge:** 1.
- **Tell:** crouches and the head thorn glows orange for **0.6 s** before the hop. The hop itself takes 0.3 s. Recovery after landing is 0.7 s, the window to hit it.
- **Sword:** normal, 1 per hit. Two hits kill it.
- **Emberseed:** 1 damage, and the hit cancels a lunge in progress.
- **Later items:** the Vine Whip's lash hits it from mid-range. The Galeleaf Fan pushes it back and interrupts its crouch.
- **Use:** teaches tells early. It is the first enemy that aims at the player.

### 2.3 Sporepod (Dungeon 1)

- **Look:** a squat puffball mushroom with a pale cap, rooted to the floor.
- **Behavior:** never moves. It turns its cap toward the hero and spits a slow spore shot (60 px/s) in a straight line along the row or column it faces. The shot travels up to 120 px and bursts on walls.
- **HP:** 3. **Contact:** 1. **Spore shot:** 1.
- **Tell:** the cap swells and pulses pale yellow for **0.8 s** before each shot. It fires at most once every 2.4 s.
- **Sword:** normal, 1 per hit. The hero has to close in while dodging shots.
- **Emberseed:** kills it in one hit. The pod bursts and releases a small spore puff that deals 1 to the hero if they stand within 16 px, so shooting from close range is risky. This teaches Emberseed range.
- **Later items:** the Galeleaf Fan blows its shots back at it. The Barkhide Shell blocks its shots.
- **Use:** ranged pressure that makes the player move instead of standing and swinging. Pairs with melee enemies.

### 2.4 Cinder Moth (Dungeon 1, after the Emberseed)

- **Look:** a grey moth with ember-orange wing tips.
- **Behavior:** flies toward the nearest lit brazier. When it reaches one it lands and snuffs it after a short pause. If no brazier is lit, it circles the hero at 40 px/s and dives at them now and then.
- **HP:** 2. **Contact:** 1. **Dive:** 1.
- **Tell:** before a dive it hovers still and its wings flare orange for **0.5 s**. Before snuffing a brazier it lands on the rim for **0.8 s**, which gives time to swat it.
- **Sword:** normal, 1 per hit.
- **Emberseed:** kills it in one hit.
- **Later items:** the Frostbloom Lantern freezes it in place. The Galeleaf Fan blows it off course.
- **Use:** turns brazier puzzles into fights over the flame. It appears only in rooms reached after the Emberseed, so it never blocks progress before the item (C1).

### 2.5 Bristleback (Overworld)

- **Look:** a squat beast with a ridge of stiff bristles along its back.
- **Behavior:** grazes and wanders. When the hero lines up with it on a row or column within 96 px, it turns to face them and charges in a straight line. If it hits a wall or obstacle it stops, dazed.
- **HP:** 4. **Contact:** 1. **Charge:** 1.
- **Tell:** paws the ground and snorts for **0.7 s**, bristles raised, before charging at 120 px/s. Dazed for 1.2 s after hitting a wall.
- **Sword:** normal from the side or rear. A hit on the front while it charges is deflected.
- **Emberseed:** 1 damage, and it interrupts the charge windup.
- **Later items:** the Mossback Mount's charge knocks it over. The Vine Whip can pull it off line.
- **Use:** an overworld threat that rewards sidestepping, a step up from Dungeon 1 skirmishers.

### 2.6 Mire Lurker (Overworld)

- **Look:** a flat, mossy shape half sunk in shallow water or bog, with two pale eyes.
- **Behavior:** hidden until the hero comes within 40 px, then rises and snaps with its tongue along a straight line up to 48 px. It sinks again after the snap and moves a short distance under the surface.
- **HP:** 3. **Contact:** 1 while risen. **Tongue snap:** 1.
- **Tell:** while hidden, ripples spread and the eyes blink for **0.6 s** before it rises. Once risen it waits **0.4 s** before the snap.
- **Sword:** normal while risen. Hits while hidden glance off.
- **Emberseed:** 1 damage, and a hit while hidden forces it to rise.
- **Later items:** the Tide Pearl lets the hero fight it in deep water. The Mosslight Spores reveal hidden lurkers.
- **Use:** ambush tension on water edges and bog screens.

### 2.7 Barkguard (Dungeon 2)

- **Look:** a hunched figure behind a slab of bark held like a shield.
- **Behavior:** walks toward the hero at 36 px/s, always keeping its shield facing them. When close (within 24 px) it bashes with the shield. It turns slowly, so circling works.
- **HP:** 4. **Contact:** 1. **Shield bash:** 1.
- **Tell:** pulls the shield back and plants its feet for **0.5 s** before the bash.
- **Sword:** hits on the shield are blocked with no damage. Hits on the side or rear deal 1. The shield can be circled, or the hero can strike during the 0.6 s recovery after a bash, when the shield is lowered.
- **Emberseed:** burns the bark shield away for 3 s, during which front hits count. It deals no damage itself.
- **Later items:** the Vine Whip pulls the shield away, exposing it (the whip's listed combat use).
- **Use:** a clear step up from Dungeon 1. It forces positioning instead of face-to-face swinging.

### 2.8 Lashvine (Dungeon 2)

- **Look:** a rooted vine stalk with a barbed tip, taller than the hero.
- **Behavior:** rooted in place. It reaches the hero with a vine lash in one of the four directions, up to 64 px, longer than the sword's reach. Between lashes it sways slowly.
- **HP:** 5. **Contact:** 1. **Lash:** 1.
- **Tell:** the stalk leans back and the tip curls for **0.5 s**, and a faint line marks the lash lane. The lash lasts 0.25 s, then the tip lies on the floor for 0.8 s, the window to strike.
- **Sword:** normal, but only safe during the recovery, because the lash outranges the sword.
- **Emberseed:** deals 2 damage to it (it is dry vine), and interrupts a wind-up.
- **Later items:** the Vine Whip's lash matches its range. The Frostbloom Lantern freezes it mid-lash.
- **Use:** a reach threat that outranges the sword. Pairs with the Barkguard, which pins the hero in place while the Lashvine strikes.

### 2.9 Rootbound Husk (later dungeons, 3 and after)

- **Look:** a hulking hollow trunk wrapped in roots, with a cracked core.
- **Behavior:** lumbers toward the hero at 30 px/s. At close range it raises its arms and slams the ground, sending a short shockwave ring (radius 28 px).
- **HP:** 6. **Contact:** 1. **Slam:** 1.
- **Tell:** raises both arms and the core glows for **0.45 s** before the slam. After the slam it is rooted for 1.0 s.
- **Sword:** normal, 1 per hit. Its size and shockwave punish careless swings.
- **Emberseed:** 1 damage and no special effect.
- **Later items:** the Galeleaf Fan's wind staggers it. The Thornbloom Bow hits it safely from range. The Beastcall Whistle's companion distracts it.
- **Use:** a heavy anchor for later rooms. Kept generic so it can appear in any later dungeon.

## 3. Difficulty curve [Draft — for review]

Bryce asked that each dungeon be a little harder than the one before. Per [DUNGEON_RULES.md](DUNGEON_RULES.md) (`DR14`, Dec 30, 2026), that step-up comes from **enemy roles and mixed groups, room hazards, tighter tells/HP/speed, puzzle depth, mechanic layering, and multi-phase mini-boss/boss complexity**—**never** from adding more rooms, longer key chains, or more required switches (**superseded (Dec 30, 2026):** the "more rooms, a longer key chain" step-up wording in the pre-`DUNGEON_RULES.md` Dungeon 2 and Dungeon 3 specs). Also per `DR10`, mini-bosses should appear *after* the dungeon's own item and test it wherever item timing allows, rather than always being sword-only fights. The curve below sets target ranges per tier for regular enemies. Mini-bosses and bosses are tuned separately.

| Tier | Regular enemy HP | Contact damage | Attack damage | Move speed (px/s) | Attack or charge speed (px/s) | Tell window (s) | New demands on the player |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Dungeon 1 | 2–3 | 1 | 1 | 24–40 | 60–90 | 0.5–0.8 | Notice tells, sidestep, close in on ranged enemies |
| Overworld | 3–4 | 1 | 1 | 30–45 | 100–120 | 0.6–0.7 | Read line charges, spot ambushes in open space |
| Dungeon 2 | 4–5 | 1 | 1 | 36–50 | 90–120 | 0.45–0.55 | Circle shields, fight outside sword range, handle two threats at once |
| Later (3–5) | 5–6 | 1 | 1 | 30–55 | 110–140 | 0.4–0.5 | Guard breaks, mixed enemy groups |
| Late (6–10) | 6–8 | 1 | 1 | 35–60 | 120–160 | 0.35–0.45 | Layered defenses, enemies that use the room against the player |

How Dungeon 2 steps up from Dungeon 1:

- **HP:** Dungeon 2 regulars have 4–5 HP, against 2–3 in Dungeon 1. Each takes about twice as many sword hits.
- **Damage:** every regular enemy deals 1 per hit, in every tier. Damage is not a difficulty lever for now (decided by Bryce on Dec 27).
- **Speed:** Dungeon 2 enemies move and strike faster, and the Barkguard keeps facing the hero.
- **Tell windows:** Dungeon 1 tells last 0.5–0.8 s. Dungeon 2 tells last 0.45–0.55 s, about 25% shorter.
- **Defense:** Dungeon 1 regulars have no armor. Dungeon 2 introduces a shield that blocks frontal sword hits.
- **Combos:** Dungeon 2 rooms pair a blocker with a reach attacker, so the player handles two roles at once.

The overworld sits between Dungeon 1 and Dungeon 2. Its enemies are tougher than Dungeon 1 regulars but have slightly longer tells, because open screens give more room to dodge. Overworld difficulty can also vary by region as the player progresses (see open questions).

Randomizer note: in a global shuffle the player may reach a later dungeon early, or return to Dungeon 1 late. Enemy stats stay tied to the area, not to the player's progress, so logic never depends on enemy difficulty. Later items make earlier enemies easier, which rewards returning (C2).

## 4. Dungeon 1 placement plan [Draft — for review]

> **Placeholder:** the names and design of specific items in this section and its subsections are not final, pending Bryce's item decisions. Items already implemented in code remain implemented, but their design is also a placeholder.

### 4.1 Approach: more danger without more enemies

Bryce earlier asked for low enemy counts, and now wants rooms to feel more dangerous. **This plan keeps counts low and gets the extra danger from enemy variety, combos and room hazards instead of raw numbers.** The current count is 14 regular enemies, and Bryce set the count to 14 on Dec 30. The room-by-room table below records the current build. This earlier draft's general ideas for raising danger, such as varied enemies and room hazards, are not in that build.

Room hazards proposed (not enemies):

- **Thorn patch:** floor spikes that deal 1 on touch. Some extend and retract on a timer (1.5 s down, 1.0 s up), shown by a warning twitch 0.4 s before rising.
- **Spore vent:** a floor vent that puffs a damaging cloud (1 damage) every 3 s, with a 0.6 s hiss before each puff.
- **Burnable bramble:** a thorn patch that the Emberseed burns away for good, so the item also clears hazards.

### 4.2 Pacing against R14

R14 asks to alternate combat, puzzle and quiet rooms, then tighten into a short run of rooms before the boss door. The plan keeps the spec's quiet rooms quiet and raises the peaks between them.

| Beat | Rooms | Role in the wave |
| --- | --- | --- |
| Calm start | `(1,0)` Entrance | Quiet |
| First fight | `(0,0)` Guard Room, `(-1,0)` Map Alcove | Combat, then light combat |
| Breather | `(1,1)` Central Hub | Light pressure at the landmark |
| Build | `(0,1)` West Hall, `(0,2)` Mini-boss | Puzzle preview, then mini-boss peak |
| Safe lesson | `(-1,1)` Item Key Room | Quiet, safe Emberseed intro |
| Develop | `(2,0)` Vine Gate, `(2,1)` Brazier Hall | Combat plus puzzle under pressure |
| Side breath | `(3,1)` Wayfinder Grove | Optional, moderate |
| Tighten | `(2,2)` Boss Key Room | Twist under pressure |
| Quiet before boss | `(1,2)` Boss Antechamber | Quiet (R14) |
| Finale | `(1,3)` Boss Room | Boss |

### 4.3 Room by room

This table matches the Dungeon 1 room scenes in the current build.

| Coord | Room | Scene | Enemies in the build | Count |
| --- | --- | --- | --- | --- |
| `(1,0)` | Entrance | `rooms/d1_entrance.tscn` | none | 0 |
| `(1,1)` | Central Hub | `rooms/d1_central_hub.tscn` | 2 beetles | 2 |
| `(0,1)` | West Brazier Room | `rooms/d1_west_brazier.tscn` | 2 beetles | 2 |
| `(0,2)` | West Key Room | `rooms/d1_west_key.tscn` | 1 beetle, 1 bat | 2 |
| `(0,0)` | SW Alcove | `rooms/d1_sw_alcove.tscn` | 1 bat | 1 |
| `(1,2)` | North Item Vault | `rooms/d1_item_vault.tscn` | none | 0 |
| `(2,1)` | East Entry Hall | `rooms/d1_east_entry.tscn` | 2 beetles | 2 |
| `(3,1)` | Mini-boss Arena | `rooms/d1_miniboss.tscn` | Bramble Stalker | 1 |
| `(3,0)` | SE Optional Vault | `rooms/d1_se_vault.tscn` | 2 bats | 2 |
| `(3,2)` | East Channel Room | `rooms/d1_east_channel.tscn` | 2 beetles, 1 bat | 3 |
| `(2,2)` | Boss Key Vault | `rooms/d1_boss_key.tscn` | 1 beetle | 1 |
| `(1,3)` | Boss Antechamber | `rooms/d1_boss_antechamber.tscn` | none | 0 |
| `(2,3)` | Boss Room | `rooms/d1_boss_room.tscn` | Briarheart | 1 |

Totals: 14 regular enemies, matching the code (decided by Bryce on Dec 30), plus the mini-boss and the boss. **Superseded (Dec 30, 2026):** the earlier proposal of 14 → 16, accepted by Bryce on Dec 27. No room holds more than 3 regular enemies.

### 4.4 Checks

- **C1:** every proposed enemy dies to the sword. The Cinder Moth appears only after the Emberseed. No room on the critical path needs a later item.
- **C2:** later-item interactions with enemies are optional shortcuts only.
- **Counts:** still 0–3 regular enemies per room, matching the spec's range.
- **Safe rooms:** the Entrance, Item Key Room and Boss Antechamber stay enemy-free.

## 5. Decisions and open questions

### Decided by Bryce (Dec 27)

1. **Damage:** for now every regular enemy deals 1 damage per hit, everywhere: Dungeon 1, the overworld and Dungeon 2. Bryce will fine-tune damage later. Difficulty rises through HP, speed, tell windows, defenses and combos instead.
2. **Dungeon 1 count:** 14 regular enemies across Dungeon 1, matching the code (decided by Bryce on Dec 30). **Superseded (Dec 30, 2026):** 16 regular enemies, accepted by Bryce on Dec 27.
3. **Overworld respawn:** an overworld enemy the player kills stays gone while the player remains on the overworld. Overworld enemies respawn when the player enters a cave or dungeon and comes back out.

### Open questions for Bryce

1. **Room hazards:** are thorn patches, spore vents and burnable bramble welcome, or should extra danger come only from enemies?
2. **Mini-boss tells:** the code uses 1.5 s and 1.2 s windups, while the Dungeon 1 notes say about 0.8 s and 0.5 s. Should the mini-boss tells be shortened to make that fight harder?
3. **Overworld scaling:** should overworld regions get harder as the player progresses, or stay at one tier between Dungeon 1 and Dungeon 2?
4. **Dungeon 2 roster:** the Barkguard and Lashvine are written generically. Should they be adjusted once the Dungeon 2 spec is final?
5. **Slime:** should the slime dummy stay as a test enemy, or be retired or turned into a real enemy?
