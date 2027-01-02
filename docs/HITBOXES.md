# Hitbox Rules (draft, Dec 31, 2026; fixes 1-4 implemented Jan 1, 2027)

> **Draft for Bryce's review. Nothing here is decided, and gameplay has not been retuned.** Rule IDs `HB1`–`HB22` are stable once approved; cite them in specs and reviews. Bryce's direction (Dec 31, 2026): get the hitboxes right first, independent of the art, then match the art to the hitboxes. Swing frames and timing should also be tuned so the sword feels good.
>
> Units: 1080p pixels unless marked. 1 tile = 96 px. "Frames" means 60 fps game frames (1 frame = 16.7 ms). The hero's anchor is the **feet**, cell (96, 168) of the 192x192 cell, which is the player node's origin. +y is down the screen. Values marked **(derived)** are my own measurements or proposals, not numbers from a source.

---

## 1. What the research says

- **Three separate boxes.** A character has a body collider (walls, pushing), a hurtbox (receives damage) and attack hitboxes (deal damage), plus optional interaction areas. "If one box does everything, you cannot make the character slip past ledges, survive near-misses and land generous sword hits at the same time." ([Makko: How big should a 2D hitbox be?](https://blog.makko.ai/2d-hitbox-size/), [Makko: Hitbox vs hurtbox](https://blog.makko.ai/hitbox-vs-hurtbox/))
- **Top-down body collider:** 50 to 70 percent of the visible body width, only the footprint (roughly the bottom 20 to 30 percent of the character), centred on the feet. **Player hurtbox:** a little smaller than the visible body, skipping hair and the very bottom of the feet. **Player attack:** the weapon's swept area plus a few pixels. **Enemy hurtbox:** about the visible body, so hits that look like hits land. **Enemy attacks:** slightly smaller than they look. Every bias favours the player. The same guide says to measure against the visible body, not the cell. (Makko, above; these are that author's starting ratios, not a standard.)
- **Celeste's published player code** keeps the body box bottom on the origin (feet), and its hurtbox is smaller than the body box: 8x11 body, 8x9 hurtbox ending 2 px above the feet. (Quoted in Makko, above.) Celeste's designer describes its assists as "widening timing or positioning windows, so that everything is fudged a tiny bit in the player's favor." ([Maddy Thorson: Celeste and forgiveness](https://www.maddymakesgames.com/articles/celeste_and_forgiveness/index.html))
- **Active only on strike frames.** A hitbox is on only during active frames, after startup and before recovery. Keep a list of targets already hit this swing, because overlap can be reported again. Place boxes relative to the origin (feet), and mirror the x offset with facing. Prefer rectangles and circles. Use one colour convention everywhere. Layers should stop enemy attacks from hurting enemies. ([Makko: Hitbox vs hurtbox](https://blog.makko.ai/hitbox-vs-hurtbox/), [N-hance: Hitboxes and hurtboxes for melee combat](https://nhancestudio.com/articles/hitboxes-and-hurtboxes-for-melee-combat))
- **Frame data.** Fighting games count startup, active and recovery in 60 fps frames. Active windows are short: "usually only two to four frames for a punch or kick". Some games count the first active frame as part of startup, so check the convention before comparing. ([Yuzool: What is frame data](https://www.yuzool.com/iron-dojo/what-is-frame-data/))
- **A Link to the Past sword.** Per-direction, per-step rectangles, stored as offsets from Link plus width and height. A table decides on which swing steps a box exists at all; the slash steps marked as having a box are steps 3 to 6 (and 9 to 10, which belong to other sword actions). The box moves and changes size through the swing. Examples at the longest-held step: down 8x12, up 8x8, left and right 14x8, in SNES pixels where a tile is 16 px. ([Spannerisms: Action Hitbox](https://spannerisms.github.io/actionhitbox/)) Timing from the decompiled code: 9 steps, about 14 game frames (about 233 ms), with the tile hit check on the longest-held step ([SPRITE_CRAFT_GUIDE.md section 1.2](art/SPRITE_CRAFT_GUIDE.md), from [snesrev/zelda3](https://github.com/snesrev/zelda3)).
- **Hitstop.** A brief freeze on impact, often cited around 35 to 90 ms, with knockback starting after the freeze. ([Game Feel Cookbook: hit stop](https://sharik.fr/game-feel/blog/en/hit-stop-game-feel/))
- **Hyper Light Drifter** pairs fast sword combos with knockback and short stuns, and uses dashes to get out. ([Rock Paper Shotgun hands-on](https://www.rockpapershotgun.com/hyper-light-drifter-combat))
- **Not found:** published hitbox sizes for Minish Cap, CrossCode or Hades. I don't cite numbers for them.
- **Doors and grid.** Classic Zelda keeps walls and doors on a strict grid and snaps the player to the entry cell on a room change. ([Abachi: Zelda-style tilemap collision](https://medium.com/@abachi_45654/zelda-style-tilemap-collision-for-2d-top-down-games-a63a7555a03b))

---

## 2. Audit of the current build (main `e90971d`)

Full inventory: every scene's shapes are listed in the audit notes, and runtime sizes were dumped from the running game. Screenshots with shapes drawn are in `/workspace/hitbox-audit/shots/`.

### 2.1 Layers today

| Layer | Name | Used by |
| --- | --- | --- |
| 1 | world | walls, doors, props, blocks, chests |
| 2 | player | player body (mask 5 = world + enemy) |
| 3 | enemy | enemy bodies |
| 4 | player_hitbox | sword, hammer, arrow (layer 8, mask 16); emberseed checks mask 17 |
| 5 | enemy_hurtbox | enemy and prop hurtboxes; **also pickup drops** (layer 16, mask 2) |

There is no player hurtbox layer. Enemy contact areas use mask 2 and test the **player body**.

### 2.2 Player

| Box | Size px | Offset | Extent from feet | Tiles | Notes |
| --- | --- | --- | --- | --- | --- |
| Body (solid) | 84 x 48 | (0, 24) | x -42..42, **y 0..+48** | 0.88 x 0.50 | **Entirely below the feet.** See P1. |
| Hurtbox | none | | | | The body doubles as the damage receiver. |
| Sword down | 240 x 132 | (0, -36) | x -120..120, y -102..+30 | 2.50 x 1.38 | Reaches 30 px below the feet and behind the hero. |
| Sword up | 228 x 96 | (0, -114) | x -114..114, y -162..-66 | 2.38 x 1.00 | Sits above the head; starts 66 px above the feet. |
| Sword right | 144 x 156 | (78, -54) | x 6..150, y -132..+24 | 1.50 x 1.63 | Taller than it is deep; reaches below the feet. |
| Sword left | 144 x 156 | (-78, -54) | mirror of right | | Left art is mirrored right art. |
| Hammer | 84 x 120 | (66, 0), rotated to facing | | 0.88 x 1.25 | Still the old 6x-scaled sword box. |

Hero visible body, measured on walk_down: about 66 px wide and 120 px tall **(derived)**.

**Swing timing (v2).** The hero-v2 work did fix the 0.2 s cutoff: `_bind_sword()` uses the json total (400 ms) when `use_hero_v2` is on, and `_process_attack()` also waits for the slash animation to finish. The hitbox is frame-gated: `HeroV2.is_strike_frame()` keeps it on for sprite frames 0 to 3 (frames 1 to 4 as drawn: three 50 ms smears plus the 100 ms held follow-through), which is 250 ms, and off for recovery frames 4 and 5 (150 ms). There is no startup. One swing hits each target once (`_swing_hits`).

**Hammer.** `swing_duration` 0.28 s, hitbox on for the whole swing, and it plays `attack_<dir>` because no `hammer_<dir>` animation exists.

### 2.3 Enemies (runtime values)

Body, hurtbox and contact boxes are given as size at offset, then vertical extent. Contact is built in code as the hurtbox plus 24 px on each side, except the Bramble Stalker.

| Enemy | Art bounds (derived) | Body | Hurtbox | Contact |
| --- | --- | --- | --- | --- |
| Beetle / Thornling | 84x96, y -48..48 | 72x36 @(0,24): y 6..42 | 84x60 @(0,12): y -18..42 | 108x84 |
| Bat / Cinder Moth | 96x90, y -48..42 | 72x48 @(0,12): y -12..36 | 84x60 @(0,0): y -30..30 | 108x84 |
| Slime (`enemy.tscn`, not placed in rooms) | 96x72 | 72x36 @(0,24) | 84x66 @(0,15) | +24 |
| Barkguard | 120x138, y -66..72 | 84x48 @(0,24): y 0..48 | 108x84 @(0,6): y -36..48 | 132x108 |
| Bramble Stalker | 186x138, y -48..90 | 108x72 @(0,24) | 132x96 @(0,12): y -36..60 | 120x96 @(0,18) (custom) |
| Gustwing | 180x186, y -90..96 | 84x48 @(0,24): y 0..48 | 132x84 @(0,6): y -36..48 | 156x108 |
| Lashvine | 90x180, y -132..48 | 60x48 @(0,24): y 0..48 | 84x132 @(0,-24): y -90..42 | +24 |
| Rootbound Husk | 168x180, y -84..96 | 96x60 @(0,24) | 132x108 @(0,6): y -48..60 | +24 |
| Canopy Snapper | 276x180, y -84..96 | 168x72 @(0,24) | 240x108 @(0,0): y -54..54 | 264x132 |
| Vane Sentinel | 192x270, y -180..90 | 96x72 @(0,36): y 0..72 | 144x168 @(0,0): y -84..84 | 168x192 |
| Briarheart (boss) | 288x288, y -144..144 | 132x84 @(0,36): y -6..78 | 168x144 @(0,12): y -60..84 | 192x168 |
| Boughmother (boss) | 384x366, y -246..120 | 168x96 @(0,48): y 0..96 | 216x168 @(0,0): y -84..84 | 240x192 |
| Stormcrown Roc (boss) | 372x360, y -258..102 | 168x96 @(0,48): y 0..96 | 240x168 @(0,0): y -84..84 | 264x192 |
| Boss / D1 boss (`boss.tscn`) | 174x150 | 120x72 @(0,36) | 156x132 @(0,12) | +24 |

Enemy origins are the sprite centre, not the feet, unlike the hero.

Enemy attacks that are **distance checks, not shapes**: Barkguard bash (starts within 144, hits within 108), Canopy Snapper (96 / 168 / 84 by move), Gustwing dive (84), Rootbound Husk slam (168), Lashvine lane (range 384, cone dot > 0.7), Vane Sentinel (432 cone, 168, 96), Boughmother (216, and 540 in phase 2), Stormcrown Roc (216 grounded, 480 otherwise). Briar sweep is a rectangle 672 x 96 tested against the player's origin point.

### 2.4 Props, doors, pickups, projectiles

| Thing | Shape | Notes |
| --- | --- | --- |
| Door | Block 192x96 (2 x 1 tiles), backstop 192x60, sense 192x96 placed 60 px into the room | Sense tests the player body. |
| Chest | 84x72 @(0,12) | Interact reach is a 168 px circle from the player origin. |
| Breakable pod | body 60x48 @(0,24), hurtbox 72x72 @(0,12) | |
| Switch | body 72x48 @(0,12), hurtbox 108x84 | |
| Brazier | 72x48 @(0,24) | |
| Gust block | 96x96 | Moved only by the fan. |
| Bow / boss key pickups | 72x72, mask 2 | |
| Drops (heart, currency) | circle r 36, **layer 16**, mask 2 | Collected by touch, and by sword through `take_damage`. |
| Arrow | 60x24, sprite 16x16 at 6x | |
| Emberseed | circle r 24, burst r 72 | |
| Vine whip | range 288, cone dot >= 0.35, measured to enemy origins | No shape. |
| Galeleaf fan | reach 384, half width 96, from player origin | No shape. |

### 2.5 Problems found

- **P1. The hero's body box is below the feet.** 84x48 at (0, 24) spans y 0 to +48, the floor in front of the sprite (`hero_idle_zoom_crop.png`). The offset matches the enemies, whose origin is the sprite centre; the hero's origin is the feet. Result **(derived)**: walking down, the feet stop about 48 px (half a tile) short of a wall; walking up, the head can overlap the wall; contact damage and door sense use this shifted box.
- **P2. The hero has no hurtbox.** Contact areas are the enemy hurtbox + 24 px and test the misplaced body, so "getting touched" depends on a box the player can't see under the sprite.
- **P3. Sword boxes don't follow the blade.** One fixed rectangle per direction for all active frames. Down covers x ±120 (art reaches about ±88) and goes 30 px below the feet. Right and left are 156 px tall and also go below the feet. Up starts 66 px above the feet and ends 42 px above the drawn arc's top (about -120). See `hero_slash_*_frames.png`.
- **P4. The swing is slow.** 400 ms (24 frames) against ALTTP's about 233 ms (14 frames) and the old 0.2 s (12 frames). Active time alone is 250 ms.
- **P5. Hammer is left on old values.** Old 84x120 box, rotated, on for the whole 0.28 s, playing the sword animation.
- **P6. Enemy contact boxes are bigger than their hurtboxes** (+24 px each way), so touching hurts from farther away than the sword can reach back in some directions. Contact is checked every rendered frame in `_process`.
- **P7. Many enemy attacks are radius or cone checks from origin to origin**, ignoring both bodies' boxes, and several bosses reach very far (Boughmother 540, Roc 480, Lashvine 384).
- **P8. Boss hurtboxes miss the upper art.** Boughmother's art reaches y -246 but its hurtbox top is -84; the Roc's art reaches -258, hurtbox top -84. Sword hits on the head or wings miss.
- **P9. Layer mixing.** Pickup drops sit on the enemy hurtbox layer (16). It works because drops implement `take_damage`, but any future "hit enemy hurtbox" effect also hits drops.
- **P10. Scale hacks remain.** 49 sprite nodes still draw 16 px placeholder art at `scale = Vector2(6, 6)`. The shapes themselves were converted to 1080 px; no leftover 16 px collision sizes were found in scenes.
- **P11. No hitstop.** Hits flash and knock back, but nothing pauses on impact.
- **P12. Anchors differ.** The hero is anchored at the feet; enemies at the sprite centre. Art and boxes can't share one convention.

Good already: sword and hammer hitboxes are on layer 8 and only look for layer 16; one hit per target per swing; the v2 slash is not cut off by the old 0.2 s timer; player i-frames are 0.8 s with blinking.

---

## 3. Rules

### Box types and layers

#### **HB1. Give every actor three separate boxes: body, hurtbox, and attack hitboxes**
The body handles walls and pushing. The hurtbox receives damage. Attack hitboxes deal damage. Triggers, pickups and interaction areas are a fourth kind and never deal or take damage.
- *Check:* The hero has a hurtbox node separate from its body. No damage check reads a body shape.

#### **HB2. Use one layer per role**
1 world, 2 player body, 3 enemy body, 4 player attacks, 5 enemy hurtboxes, 6 player hurtbox (new), 7 enemy attacks and enemy projectiles (new), 8 pickups and drops (new). Player attacks scan layers 5. Enemy attacks scan layer 6. Pickups scan layer 2.
- *Check:* Drops are not on layer 5. Enemy attacks cannot hit enemies.

#### **HB3. Use one anchor: the feet**
Every actor's origin is the point between its feet on the ground. Boxes are stored as offsets from that point. Art uses the same anchor (hero: cell (96, 168)).
- *Check:* For each actor, the origin drawn by the debug viewer sits at the feet.

### Size and placement

#### **HB4. Make the hero's body the footprint, sitting on the feet**
Top-down body: about 50 to 70 percent of visible body width, about the bottom 20 to 30 percent of the height, bottom edge on or centred on the feet (Makko). Starting point **(derived)**: 60 x 36 at (0, -18), so y -36..0.
- *Check:* Walking into a wall from any side stops the hero with the feet at the wall edge, within a few pixels.

#### **HB5. Make the hero's hurtbox smaller than the visible body**
Cover torso and legs, not the hood top, cape or sword. Starting point **(derived)**: 54 x 72 at (0, -36), y -72..0.

#### **HB6. Size enemy hurtboxes to the visible body, not the cell**
About the drawn body, ignoring thin weapons and wings unless they are meant to be hittable. Boss hurtboxes must include the part the player reads as the body, including the head.

#### **HB7. Keep enemy contact boxes no larger than the enemy hurtbox, and test them against the hero's hurtbox**
Contact should not hurt from farther than the enemy looks. Favour the player.

#### **HB8. Give enemy attacks real shapes that match their telegraph**
Replace origin-to-origin radius and cone checks with shapes (rectangle, circle or cone) tested against the hero hurtbox, sized slightly inside the telegraph.

### Attacks

#### **HB9. Give each swing direction its own attack box, and let it change per frame**
Down, up, right, and left (mirrored right) each get boxes per frame, as ALTTP stores per direction and step.

#### **HB10. Choose the player's attack reach from gameplay, then draw the art to match; never extend behind the hero**
Revised Jan 1, 2027 after Bryce's decision on the downward swing. Reach is a gameplay choice, not something the current drawing limits. Each direction must let the hero hit a directly aligned enemy from outside that enemy's contact range, so the player can strike without taking contact damage. Boxes never extend behind the hero. The downward sword reaches one tile (96 px) below the feet: 168x132 at (0, 30), covering x -84..84 and y -36..96. Because that box reaches past the bottom of the 192x192 cell, the down swing needs a separate slash effect drawn over it; the hero cell alone cannot show it. Favour the player a little, but a hit far from the blade reads as wrong.

#### **HB11. Turn attack boxes on only during active frames**
Startup off, active on, recovery off. Drive the window from the animation frame, not a separate timer.

#### **HB12. Hit each target once per swing**
Already true (`_swing_hits`). Keep it for every melee item.

#### **HB13. Give melee items their own boxes and timing in data**
The hammer and any later melee item read their boxes and active frames from the hitbox data, not from the old sword box.

### Feel

#### **HB14. Describe every attack with frame data**
Startup, active, recovery and total, in ms and 60 fps frames. Count startup as the frames before the first active frame.

#### **HB15. Keep the sword swing near a quarter second**
See the frame-data table. Tune in play, one value at a time.

#### **HB16. Keep player i-frames around 0.8 s with blinking, and knockback short**
Current: i-frames 0.8 s (48 frames), knockback 900 px/s for 0.15 s. Keep as the default until play says otherwise.

#### **HB17. Add a short hitstop on sword hits**
Starting point **(derived)**: 50 ms (3 frames) on a normal sword hit, 80 ms on a kill or heavy item. Knockback starts after the freeze.

### World

#### **HB18. Keep doors, corridors and walls on the 96 px grid**
Doorways stay 2 tiles (192 px) wide. The hero body must be narrower than a doorway by a clear margin.

#### **HB19. Test doors and pickups against the hero body, with generous pickup areas**
Pickup areas about 120 to 150 percent of the pickup art (Makko).

### Process and handoff

#### **HB20. Keep all boxes in one data file**
`data/hitboxes.json` is the source of truth for boxes and active frames (section 5).

#### **HB21. Tune with the boxes visible**
Use the F4 hitbox viewer. Change one box or timing at a time, and record the result.

#### **HB22. Draw art to the approved boxes**
Once Bryce approves boxes, art is drawn on the templates generated from the data (section 5).

---

## 4. Sword frame data

| Version | Frame timings (ms) | Startup | Active | Recovery | Total |
| --- | --- | --- | --- | --- | --- |
| Previous v2 (before fixes 1-4) | 50, 50, 50, 100, 83, 67 | 0 | frames 1-4: 250 ms (15 f) | frames 5-6: 150 ms (9 f) | 400 ms (24 f) |
| Old sprite | one pose, code-moved sword | 0 | whole swing | | 200 ms (12 f) |
| ALTTP | 9 steps, holds about 2,1,1,1,1,4,1,1,2 frames | short | hit check on the longest-held step | | about 233 ms (14 f) |
| **Implemented (fixes 1-4)** | **33, 33, 34, 67, 50, 50** | **0** | **frames 1-4: 167 ms (10 f)** | **frames 5-6: 100 ms (6 f)** | **267 ms (16 f)** |
| Faster option (derived) | 33, 33, 33, 50, 42, 42 | 0 | 149 ms (9 f) | 84 ms (5 f) | 233 ms (14 f) |

The recommendation keeps the same six drawings and the same fast-smear, held-follow-through, recovery shape, scaled to about two thirds. If hits feel hard to land, lengthen the active window before growing the box (Makko). Bryce decides after playing.

---

## 5. Art handoff

**Source of truth:** `data/hitboxes.json`. Per owner (hero first), it stores the anchor, cell and feet anchor, the body and hurtbox, and per animation and per frame the phase and attack box. Each entry has a `previous` block (the build before fixes 1-4), a `proposed` block (the first draft) and an `implemented` block. The game loads `owners.hero.implemented` for the body, hurtbox and per-frame sword boxes.

**Templates:** `python3 tools/gen_hitbox_templates.py` writes `docs/art/hitboxes/`:
- `<anim>_boxes.png` and `_4x.png`: each frame with its boxes.
- `<anim>_template.png` and `_4x.png`: blank frames with the same guides, for drawing new frames to the boxes.
- The thin grey rectangle marks the sprite cell. Walk templates use 192x192 cells with feet at (96, 168), padded so every box is visible. Slash templates use 336x336 cells with feet at (168, 204), and the left slash uses its own unmirrored art. The downward sword reaches y +96.
- The slash PNGs saved here show the v4 hero. The walking overlay PNGs still show the earlier hero art; generate fresh templates with the command above to see the v4 walking art.
- Colours: blue = implemented body, yellow = implemented hurtbox, magenta = implemented sword box (active frames only), grey dashed = previous boxes, white cross = feet anchor.

Story Bot and the artist get the template PNGs plus the json. When a box changes, regenerate the templates so art and game never disagree.

**In-game viewer:** F4 (debug builds only) cycles off, live shapes, and live shapes plus the previous hero boxes (before fixes 1-4), dashed, from the json. Disabled shapes are drawn faint. Colours match the templates, plus red for contact damage and green for triggers.

---

## 6. Change list (prioritized)

| # | File | Change | Why | Size |
| --- | --- | --- | --- | --- |
| C1 | `hero_v2.gd`, `player.tscn` | Move the hero body to the footprint on the feet (HB4). | P1: body is below the feet. | S |
| C2 | `player.tscn`, `player.gd`, `enemy.gd`, hazards | Add a hero hurtbox on new layer 6; contact and enemy attacks test it (HB1, HB5, HB7). | P2, P6. | M |
| C3 | `hero_v2.gd`, `art/hero_v2/hero_v2_frames.json` | Per-frame sword boxes from data; keep boxes in front of the hero (HB9, HB10). | P3. | M |
| C4 | `art/hero_v2/hero_v2_frames.json` | Try slash timings 33, 33, 34, 67, 50, 50 (267 ms). | P4. | S |
| C5 | `player.gd`, `items/hammer.tres` | Hammer boxes and active frames from data. | P5. | S |
| C6 | `hero_v2.gd`, `player.gd` | Load boxes from `data/hitboxes.json`. | HB20. | M |
| C7 | hit feedback | Hitstop 50 ms sword, 80 ms kill/heavy. | P11. | S |
| C8 | enemy scripts | Enemy attack shapes instead of origin distance checks. | P7. | L |
| C9 | boss scenes | Extend boss hurtboxes to the visible body. | P8. | S |
| C10 | `pickup_drop.tscn` | Move drops off layer 16. | P9. | S |
| C11 | enemies | Anchor enemies at the feet. | P12. | M |

Draft landed on main as ed53d83: the data file, template generator and templates, F4 viewer, and tests for the data.

**Fixes 1-4 implemented:**
- C1: hero body 60x36 at (0, -18), bottom edge on the feet (was 84x48 at (0, 24)).
- C2: hero hurtbox 54x72 at (0, -36) on new layer 6 `player_hurtbox`. Enemy contact areas, the Bramble Stalker thorn ring and briar hazards test it.
- C3: sword boxes per direction and frame from `data/hitboxes.json`, active on frames 1-4, off on 5-6. Down 168x132 at (0, 30); up 156x96 at (0, -108); right 108x108 at (66, -48); left mirrored. (Later extended in the general pass to right 132x108 at (78, -48), x 12..144, so side reach matches up/down; see the reach check below.)
- C4: slash timings 33, 33, 34, 67, 50, 50 ms (267 ms).
- C6: done for the hero body, hurtbox and sword.

Reach check against a beetle: all four directions now hit at a 118 px body gap and miss at 124 px (right extended to 132x108 at (78, -48), x 12..144; left mirrored). No sword box extends behind the hero.

**General pass batch 1 implemented:**
- G1/G2: enemy contact boxes match their hurtboxes (no +24 overhang); Bramble Stalker contact is 132x96 at (0, 12).
- G12/G13: `BriarSweep` uses an `AttackHitbox` `Area2D` on layer 6 (`player_hurtbox`), active only during the strike window; `ThornGap` tests `player_hurtbox`.
- G15 (C5): hammer uses per-direction boxes from `data/hitboxes.json` (down 108x108 @(0,42), up 108x96 @(0,-96), right 108x96 @(66,-42), left mirrored), active only on impact frame 1 of 0..2.
- G25 (C9): boss hurtboxes extended into their upper art (Boughmother 240x300 @(0,-66), Stormcrown Roc 264x300 @(0,-66), Briarheart 216x228 @(0,-12), D1 Boss 156x132 @(0,0)).
- G20 (C10): `PickupDrop` moved from layer 16 (`enemy_hurtbox`) to new layer 7 (`pickup`, bit 64).

**General pass batch 2 implemented (G3, G4-G11 / C8):**
- Added shared `EnemyAttackBox` (`enemy_attack_box.gd`, `Area2D` on layer 6 `player_hurtbox`, drawn in F4 overlay). Replaced all origin-to-feet distance and cone checks on all 8 attacking enemies/bosses with exact shapes (SAT rect/circle vs hero hurtbox), all dealing 1 damage:
  - Barkguard bash: 96x108 @(48,0) rotated to facing (was distance <= 108).
  - Canopy Snapper: lunge 168x108, sweep r156, grab 120x96 (were radii 96 / 168 / 84).
  - Gustwing dive: 132x84 @(0,-42) after feet anchoring (was radius 84; recorded as @(0,6) before the feet shift).
  - Rootbound Husk slam: r156 active 0.15 s (was instant radius 168).
  - Lashvine lash: 336x60 @(168,0) rotated to facing (was range 384 cone dot > 0.7).
  - Vane Sentinel: clap 360x96 @(180,0), sweep r168, charge 144x120 (were 432 cone / 168 / 96).
  - Boughmother: phase 1 slam r216; phase 2+ directional wave 336x120 @(168,0) (was 540 room-wide circle).
  - Stormcrown Roc: grounded buffet r216; airborne directional gale 360x144 @(180,0) (was 480 room-wide circle).

**General pass batch 3 implemented (G16, G17, G22, G26 / C11):**
- G16: `VineWhip` lash uses a directed 288x96 rectangle (`VineWhip.lash_rect`) tested against enemy hurtboxes (was range 288 cone dot >= 0.35 to enemy origins).
- G17: `GaleleafFan` uses a directed 360x192 gust rectangle (`GaleleafFan.gust_rect`, 24..384 px in front) tested against target hurtboxes/bodies (was origin-to-origin).
- G22/G26 (C11): all 14 enemy/boss scenes and `breakable_pod.tscn` are now anchored at the feet (solid body bottom edge at local y = 0, matching the hero, HB3).

**Hero v4 sprites (mixed cell sizes):**
- Walk/idle use the v3 walks: 192x192 cells, feet anchor (96, 168), sprite offset (0, -72). Idle is the first walk frame. Left walk/idle reuse the right-facing art and are mirrored with `flip_h`.
- Slashes use the v4 slash sheet: 336x336 cells, feet anchor (168, 204), sprite offset (0, -36). `slash_left` is drawn separately and is never flipped. Rows: slash_down, slash_up, slash_right, slash_left; 6 frames at 33, 33, 34, 67, 50, 50 ms (267 ms).
- Both feet anchors land on the player origin, so switching between walk/idle and slash does not move the hero.
- Lunge art vs collision: on the active frames the drawn body steps 12-60 px off the feet origin (slash_down feet move down to +60 px, slash_up up to -20 px, slash_right/slash_left torso forward 28-40 px; see the v4 notes). Only the art moves. The player origin, body (60x36 at (0, -18)) and hurtbox (54x72 at (0, -36)) stay at the feet anchor on every frame.
- slash_down art falls about 36 px short of the box bottom: the drawn blade/smear bottoms out near y +60, while the down box reaches y +96 (168x132 at (0, 30)). The box is unchanged; this is an open decision for Bryce.
- Assets: `art/hero_v4/hero_v4_walks_192_sheet.png`, `art/hero_v4/hero_v4_slashes_336_sheet.png`, `art/hero_v4/hero_v4_frames.json`, baked `art/hero_v4/hero_v4_frames.tres`.
- Data cleanup: slash implemented entries are listed per frame (F0-F5, `frame` index) for HB9, with the same box values; slash_left now lists its mirrored per-frame boxes explicitly. Gustwing dive offset in `data/hitboxes.json` corrected to (0, -42) to match `gustwing.gd`.
