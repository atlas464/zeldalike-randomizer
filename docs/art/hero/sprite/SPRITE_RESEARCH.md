# Hero sprite sheet research

Research for the full sprite sheet of the Hourglass Blade Wanderer, variant D "Sand and Teal" (round 3). Goal: learn how adventure-game sprite sheets are laid out, which animations they carry, how many frames each uses, how directions are handled, and how item poses are reused.

## Sources examined

| Source | What was looked at | Link |
| --- | --- | --- |
| ALttPR sprite gallery (sprites-gfx) | Community custom sprites for the A Link to the Past randomizer, including the default Link sprite and a Minish Cap style Link | https://snesrev.github.io/sprites-gfx/snes/zelda3/link/ and https://github.com/snesrev/sprites-gfx |
| .zspr format | File layout of randomizer custom sprites | https://moddingwiki.shikadi.net/wiki/Z_Sprite_Format |
| ZSpriteTools | Tools that edit .zspr sprites and palettes | https://github.com/sosuke3/ZSpriteTools |
| A Link to the Past sprites | Sprite category listing Link's animations | https://zeldawiki.wiki/wiki/Category:A_Link_to_the_Past_Sprites |
| The Minish Cap | Link idle/walk animation and roll attack frames | https://zeldawiki.wiki/wiki/The_Minish_Cap |
| Link's Awakening DX | Link sprite frames | https://zeldawiki.wiki/wiki/The_Legend_of_Zelda:_Link%27s_Awakening_DX |
| This project | Current player sheet and animations | `art/player.png`, `art/player_frames.tres`, `player.gd`, `held_item_overlay.gd` |

Blossom Tales and Tunic were searched for, but no usable ripped sprite sheets turned up, so they are not counted in the findings below. The indie comparison rests on this project's own placeholder sheet instead.

## What the sheets show

### ALttPR custom sprites and the .zspr format
- A .zspr file holds the sprite's graphics as SNES 4bpp tiles (8x8), plus one or more 16-color palettes and optional metadata (author, name). The two files pulled from the gallery (`001.link.1.zspr`, the default Link, and `minishcaplink.3.zspr`) stored their tiles uncompressed.
- Because pixels are palette indices, a skin is just a different palette or a different tile set dropped into the same slot. That is why the randomizer can shuffle sprites so easily, and it is the model to copy for moddable cosmetics here.
- The tile sheet is not laid out as neat animation rows. Frames are assembled from 8x8 and 16x16 pieces, and the game reuses pieces (a head, a torso, legs) across animations. Heads and bodies are even shuffled separately by some tools.
- The default Link graphics include: walk and idle in four directions, sword slash, spin attack, the sword charge pose, item use, lifting, carrying and throwing, pushing and pulling, holding an item overhead, swimming, falling, and the hurt/recoil poses. Left and right share one set of tiles, mirrored.

### A Link to the Past Link
- Four directions. Left is the right-facing art mirrored, so only three unique views are drawn.
- Walk cycles are short, about 2 to 4 frames per direction, alternating legs with a small bob.
- Sword slash is a few frames per direction with the blade drawn into the frame, plus a separate swing effect.
- The overhead item pose faces the camera and is reused for every chest item; the item is drawn on top. Small items use a lower, two-hand hold at chest height.
- Lifting, carrying and throwing share the overhead-arms pose, with the carried object drawn above the head.

### The Minish Cap
- Larger, more detailed sprites with more in-between frames. Walk cycles run longer than ALttP's, and actions such as the roll attack use many frames (the roll sheet runs through dozens of frames across directions).
- Left and right are still mirrored.
- Item actions (bow, boomerang, etc.) reuse a common "use" stance per direction, with the item drawn separately or into the hand.

### Link's Awakening DX
- Small 16x16-ish sprites, four directions, left mirrored from right.
- Very few frames per animation: walk is about 2 frames per direction, sword swing about 2 to 3.
- Item use, lifting and carrying reuse the same body poses with the item overlaid.

### This project's current player
- `art/player.png` is 384x24: 16 frames of 24x24. The body is about 12 px wide and 16 px tall, feet on the bottom edge.
- `art/player_frames.tres` defines `idle_*`, `walk_*`, `attack_*` and `hammer_*` for down, up, left and right. Idle runs at 5 fps, walk at 6 fps, attacks at 5 fps.
- Sword and hammer swings are separate 3-frame effect strips (`art/sword_slash.png`, `art/hammer_swing.png`).
- `player.gd` has damage with knockback and a blink, defeat (fade to red), and ledge hops (`hop_to`). `held_item_overlay.gd` shows the chest item.

## Takeaways applied to this sheet

1. **Draw three views, mirror one.** Every reference draws down, up and one side, and mirrors the other side. This sheet draws left and mirrors it to make right, and records that in the layout.
2. **Keep cycles short.** Walk is 4 frames, idle 2, sword slash 3 to 4. Short cycles read well at this size and keep the sheet manageable. Longer cycles only pay off for big actions like a spin or a roll.
3. **Reuse poses and overlay the item.** Chest pickups use one overhead pose for every item, and carry/throw reuse the overhead-arms pose. Item-use poses share a stance per direction, with the item drawn in the hand. This sheet follows that: one-hand and two-hand overhead holds, and shared carry poses.
4. **Palette indices make skins cheap.** .zspr stores palette indices, so a cosmetic skin is a palette swap. This sheet ships an indexed PNG plus a palette table grouped by material (coat, accent, hair, skin, and so on) so skins can swap groups.
5. **Cover the full action set, not just movement.** The ALttP graphics include lift, carry, throw, push, pull, swim, fall, hurt and item hold. Those are included here, plus pit fall, ladder, hop, and the time-reset effect for the story.

## Frame size choice

The existing hero mocks and the current player are 24x24, with a body about 12x16. This sheet uses **32x32** frames. The body is kept at the same scale (about 12 px wide, 20 px tall including hair, feet at y=28), but 24x24 leaves no room above the head for the overhead chest item, the carried pot, the glider leaf, or a raised sword, and no room to the sides for sword arcs. 32x32 is a whole multiple that keeps the anchor simple: bottom-center, feet at y=28.
