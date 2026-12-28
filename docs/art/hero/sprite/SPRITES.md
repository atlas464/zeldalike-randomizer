# Hero sprite sheet: Hourglass Blade Wanderer, Sand and Teal

Draft pixel-art sprite sheet for the round 3 variant D hero. Research notes are in [SPRITE_RESEARCH.md](SPRITE_RESEARCH.md).

## Files

- hero_sheet_labeled.png: master sheet, 32x32 grid drawn at 2x, with a label column giving each row's animation, direction, frame count, fps and loop.
- hero_sheet_preview_4x.png: the labeled sheet at 4x (also copied to /workspace/hero_spritesheet_preview.png).
- hero_sheet.png: unlabeled engine-ready sheet, 256x4640, 8 columns by 145 rows of 32x32 frames, transparent background.
- hero_sheet_indexed.png: the same engine sheet as an 8-bit indexed PNG, for palette-swap skins.
- hero_palette.json: palette index table with a material group per color.
- hero_frames.json: frame layout (row, column and Godot animation name for every frame).

## Layout

- Frame size 32x32. The body is about 12 px wide and 20 px tall, the same scale as the 24x24 mocks; the extra room holds overhead items, sword arcs and mounts. See SPRITE_RESEARCH.md for why.
- Anchor: bottom-center, feet at y=28, ground shadow on y=29-30.
- Engine sheet: column = frame index within the row, row = animation and direction. Directional animations use four consecutive rows in the order down, up, left, right.
- Right-facing rows are horizontal mirrors of the left-facing rows. They are stored as real pixels so the engine does not need to flip anything, but a skin only has to redraw down, up and left.
- Godot names follow the existing art/player_frames.tres pattern, <animation>_<direction> (for example walk_left). Non-directional animations use the bare name.

## Palette and skins

Colors come from the Sand and Teal palette (Hourglass Blade Wanderer variant D): sand tan #af8c66 coat, dark teal #1f4f4d trim and cuffs, brass #b08a3a, cream shirt #c7bbaf, leather #4e443a, grey-brown trousers #443933. hero_sheet_indexed.png stores palette indices. Each index belongs to a group (coat, accent, shirt, hair, skin, leather, trousers, boots, metal, glow, item, fx). A cosmetic skin can replace the hex values of a group, or supply a whole new indexed palette, without touching the frames. Item and effect colors are shared between skins.

## Animations

| Animation | Group | Rows | Frames per row | FPS | Loop | Directions | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| idle | movement | 0-3 | 2 | 3 | yes | down, up, left, right (right mirrored) | breathing bob; sword held low at the side |
| walk | movement | 4-7 | 4 | 8 | yes | down, up, left, right (right mirrored) | contact, pass, contact, pass; 1 px bob on pass frames |
| sword_slash | combat | 8-11 | 4 | 12 | no | down, up, left, right (right mirrored) | wind-up, swing, strike with arc, recover |
| sword_charge | combat | 12-15 | 2 | 6 | yes | down, up, left, right (right mirrored) | sword held back and glowing; loops while charging |
| spin_attack | combat | 16 | 8 | 16 | no | single row | full turn; sword sweeps a circle |
| guard | combat | 17-20 | 2 | 4 | yes | down, up, left, right (right mirrored) | Barkhide Shell raised in front; frame 2 braces 1 px lower |
| use_emberseed | items | 21-24 | 3 | 10 | no | down, up, left, right (right mirrored) | wind-up, throw, follow-through; seed leaves on frame 2 |
| use_vine_whip | items | 25-28 | 3 | 10 | no | down, up, left, right (right mirrored) | coil, lash, curl/pull back |
| use_galeleaf_fan | items | 29-32 | 2 | 8 | no | down, up, left, right (right mirrored) | fan raised, sweep with wind streaks |
| use_tide_pearl | items | 33-36 | 2 | 6 | no | down, up, left, right (right mirrored) | pearl held at chest, water shimmer |
| use_frostbloom_lantern | items | 37-40 | 2 | 6 | no | down, up, left, right (right mirrored) | lantern held out, raised with frost motes |
| use_thornbloom_bow | items | 41-44 | 3 | 10 | no | down, up, left, right (right mirrored) | nock, draw, release |
| use_burrow_form | items | 45-48 | 3 | 8 | no | down, up, left, right (right mirrored) | crouch, dive, soil mound |
| use_beastcall_whistle | items | 49-52 | 2 | 6 | no | down, up, left, right (right mirrored) | whistle to mouth, notes |
| use_mosslight_spores | items | 53-56 | 2 | 8 | no | down, up, left, right (right mirrored) | spores cupped, released in a puff |
| use_leaf_glider | items | 57-60 | 2 | 4 | no | down, up, left, right (right mirrored) | hanging from leaf, sway |
| use_river_raft | items | 61-64 | 2 | 4 | no | down, up, left, right (right mirrored) | standing on raft with pole |
| use_mossback_mount | items | 65-68 | 2 | 6 | no | down, up, left, right (right mirrored) | riding; legs alternate |
| use_waystone_chime | items | 69-72 | 2 | 6 | no | down, up, left, right (right mirrored) | chime raised, rung with sparkles |
| use_heartseed_relic | items | 73-76 | 2 | 6 | no | down, up, left, right (right mirrored) | relic held at chest, raised with bloom burst |
| use_wildspeak_mask | items | 77-80 | 2 | 6 | no | down, up, left, right (right mirrored) | mask held up, mask worn |
| chest_hold_one_hand | pickups | 81-84 | 2 | 4 | yes | down, up, left, right (right mirrored) | small chest item (key) held overhead in one hand |
| chest_hold_two_hand | pickups | 85-88 | 2 | 4 | yes | down, up, left, right (right mirrored) | large chest item held overhead in both hands |
| receive_small_item | pickups | 89-92 | 2 | 4 | yes | down, up, left, right (right mirrored) | small pickup held at chest height |
| hurt | reactions | 93-96 | 2 | 10 | no | down, up, left, right (right mirrored) | knockback pose, arms flung; red hit sparks on frame 1 |
| bonk | reactions | 97-100 | 3 | 8 | no | down, up, left, right (right mirrored) | impact, recoil with stars, stars fade |
| pit_fall | reactions | 101 | 4 | 8 | no | single row | facing camera; arms up, sink, gone, dust |
| death | reactions | 102 | 4 | 6 | no | single row | stagger, kneel, fall on side, fade into time particles |
| push | interaction | 103-106 | 4 | 6 | yes | down, up, left, right (right mirrored) | hands on object, stepping |
| pull | interaction | 107-110 | 2 | 6 | yes | down, up, left, right (right mirrored) | leaning back, gripping |
| lift | interaction | 111 | 3 | 8 | no | single row | facing camera; bend, grab, raise overhead |
| carry_idle | interaction | 112-115 | 2 | 3 | yes | down, up, left, right (right mirrored) | object held overhead |
| carry_walk | interaction | 116-119 | 4 | 8 | yes | down, up, left, right (right mirrored) | walk cycle with object overhead |
| throw | interaction | 120-123 | 3 | 10 | no | down, up, left, right (right mirrored) | overhead, release, follow-through |
| swim | water | 124-127 | 4 | 6 | yes | down, up, left, right (right mirrored) | Tide Pearl; head and shoulders above water, arms stroke |
| dive | water | 128 | 2 | 6 | no | single row | arms up, then bubbles where he went under |
| wade | water | 129-132 | 4 | 6 | yes | down, up, left, right (right mirrored) | walk cycle with shallow water at the boots |
| ladder_climb | traversal | 133 | 4 | 6 | yes | single row | seen from behind, hands alternate |
| stairs | traversal | 134-137 | 4 | 8 | yes | down, up, left, right (right mirrored) | reuses the walk cycle; stairs are drawn by the level |
| ledge_hop | traversal | 138-141 | 3 | 10 | no | down, up, left, right (right mirrored) | crouch, airborne tuck, land; matches hop_to() |
| time_reset | story | 142 | 7 | 8 | no | single row | hourglass raised, clock ring, dissolve into time sand, reappear |
| victory | story | 143 | 2 | 4 | yes | single row | sword raised |
| talk | story | 144 | 2 | 3 | yes | single row | idle with a small gesture |

43 animations, 145 rows, 392 drawn frames.

## Item mapping

The 16 Wildroot items from docs/ITEM_DESIGN.md each have a use animation: Emberseed, Vine Whip, Galeleaf Fan, Tide Pearl, Barkhide Shell (the guard rows), Frostbloom Lantern, Thornbloom Bow, Burrow Form, Beastcall Whistle, Mosslight Spores, Leaf Glider, River Raft, Mossback Mount, Waystone Chime, Heartseed Relic and Wildspeak Mask. Water rows (swim, dive, wade) go with the Tide Pearl and rivers; the ladder comes from Dungeon 2; the ledge hop matches hop_to() in player.gd.

## Known weak frames (need a human polish pass)

- Walk cycles: the front and back leg changes are small, so the walk reads mostly through the 1 px bob. Side walk reads better. Needs stronger strides.
- Sword slash up: the blade is partly hidden behind the head and body on the wind-up and strike frames.
- Spin attack: the sword crosses the body on some frames, and the turn is shown by swapping views rather than drawn rotation.
- Thornbloom Bow down and up: the bow is a thin shape near the feet or above the head and is hard to read.
- Push and pull: the arms reaching to the object are short, so the pose reads close to idle apart from the leg step.
- Receive small item, up: the item sits over the back of the head.
- Wildspeak Mask, up: the worn mask is shown on the back of the head.
- Burrow Form: the mound is a plain brown dome; the creature form itself is not designed yet.
- Mossback Mount: the mount is a simple green shape and needs its own design.
- Time reset: the dissolve frames are rough; the clock ring and particles need polish.
- Death: the fallen pose is a simple horizontal shape.
- Sword tips and some effects sit close to the frame edge; a few effect pixels (sparks, stars) touch the edge but no body pixels are cut.
- The sword is drawn into the hero frames. The current game draws sword swings as a separate effect strip, so either approach works, but they should not double up.

## Design rules

Original design. No green tunic, pointed cap, pointed ears or triangle emblems.
