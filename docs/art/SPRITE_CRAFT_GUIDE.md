# Sprite Sheet Craft Guide (research draft)

**Status:** Research guide, kept by Bryce on Dec 31, 2026. The recommended standard and pipeline are proposals, not decisions.
**Note:** The `refs/` paths below are Story Bot's local study copies and are not in the repo. Use the source links instead.
**Written:** Dec 31, 2026.

This guide covers how good 2D sprite sheets are actually made, and what that means for our game: a top-down action-adventure in Godot 4.6, native 1920x1080, 96x96 tiles, characters about 120 px tall in 192x192 cells, feet anchor at (96,168), clean cel style, 4 directions.

Every number below comes from a source I opened and read. Where I worked something out myself (for example, timings read from a game's decompiled code), I say so. Where I give an opinion or a recommendation, it is marked as a recommendation.

---

## 0. Summary

1. **Good sprite animation is pose-to-pose, not smooth.** The strong drawings (keys) carry the motion. In-betweens are added sparingly, and timing is uneven: slow wind-up, very fast strike, held follow-through, slower recovery. Too many in-betweens make motion sluggish ([Slynyrd Pixelblog 8](https://www.slynyrd.com/blog/2018/8/19/pixelblog-8-intro-to-animation), [Skullgirls GDC 2014](https://media.gdcvault.com/GDC2014/Presentations/Cartwright_Muriel_Animation_Bootcamp_Fluid.pdf), [Dead Cells deep dive](https://www.gamedeveloper.com/production/art-design-deep-dive-using-a-3d-pipeline-for-2d-animation-in-i-dead-cells-i-)).
2. **A readable top-down sword swing has a shape:** anticipation, then 1 to 3 fast smear frames that draw the arc, then a held follow-through, then recovery along a different arc. Slynyrd's top-down sword attack does this in 6 frames over 400 ms, timed 100, 50, 50, 50, 100, 50 ms ([Slynyrd Pixelblog 56](https://www.slynyrd.com/blog/2025/5/23/pixelblog-56-top-down-character-attack-animation)).
3. **Our cut-out rig broke almost every one of those rules.** It had 3 attack poses, even 130 ms timing, no smears, a sword that only spun flat in the screen plane, and limbs that were rotated and squashed as rigid cut-outs. Section 9 has the full diagnosis.
4. **AI image generation draws "pictures of a sprite sheet", not a consistent animation.** Frames disagree on details, proportions and baselines ([DEV: AI sprite sheet problems](https://dev.to/fancy39_9841cbc02f99f729c/an-ai-gave-me-a-sprite-sheet-heres-everything-wrong-with-it-and-how-to-salvage-it-4b35)). One measured test found a one-call AI walk sheet redrew 37% to 57% of the body every frame ([Tyrbo](https://tyrbo.ai/blog/why-ai-sprite-animations-wobble)).
5. **Recommendation:** a hybrid. Use AI only to produce single, clean key poses with the approved reference attached. Plan the motion first on a simple dummy. Build the in-betweens, smears and cleanup by hand with pixel-level tools (Python/PIL for assembly and checks). Test a 3D-to-pixel route in Blender (installable here) as the strongest way to keep proportions and hand consistency across many animations. Judge everything in motion at native size before showing it.

---

## 1. Frame counts and timings

### 1.1 What the sources say

| Animation | Source figure | Source |
| --- | --- | --- |
| Walk (general pixel art) | 8 frames at 12 fps, one cycle 0.67 s | [SpritePilot: frame rate](https://spritepilot.com/blog/pixel-art-frame-rate) |
| Walk | 6 to 8 frames at 8 to 12 fps; 4 frames works for 16x16 characters | [Spritesheets.ai: frame counts](https://www.spritesheets.ai/blog/sprite-animation-frame-counts) |
| Walk | 12 frames = fluid (6 per leg); 6 frames = useful at low resolution (3 per leg) | [Saint11 walk cycle](https://github.com/saint11/Saint11Tutorials) (`refs/saint11/Walk.gif`) |
| Top-down walk | Basic 6-frame cycle; duplicate every frame and add an intermediate action to make it smoother | [Saint11 top-down walk](https://github.com/saint11/Saint11Tutorials) (`refs/saint11/TopDownWalkCycle.gif`) |
| Top-down walk | Minimum 3 frames: idle, right-leg step, left-leg step | [Sandro Maglione: top-down sprites](https://www.sandromaglione.com/articles/pixel-art-top-down-game-sprite-design-and-animation) |
| Top-down run | 6-frame cycle; "the perfect balance of economy and smoothness can be captured in 6 frames" | [Slynyrd Pixelblog 55](https://www.slynyrd.com/blog/2025/3/24/pixelblog-55-top-down-character-animation) |
| Top-down run (detailed character) | 6 frames, each 100 ms | [Slynyrd Pixelblog 58](https://www.slynyrd.com/blog/2025/10/2/pixelblog-58-top-down-character-animation-part-3) |
| Top-down run (minimal) | "A minimal run down anim can be made with only 4 frames" | [Saint11 top-down run](https://github.com/saint11/Saint11Tutorials) (`refs/saint11/TopDownRun.gif`) |
| Run (general) | 6 frames at 12 fps; 8-frame cycle at 80 ms per pose, 4-frame cycle at 160 ms per pose | [Slynyrd Pixelblog 8](https://www.slynyrd.com/blog/2018/8/19/pixelblog-8-intro-to-animation) |
| Idle | 4 frames at 5 fps, one cycle 0.8 s | [SpritePilot](https://spritepilot.com/blog/pixel-art-frame-rate) |
| Idle | 2, 3 or 6 frames; the 3-frame version adds a middle frame that makes the drop slower and the transitions smoother | [Saint11 character idle](https://github.com/saint11/Saint11Tutorials) (`refs/saint11/characterIdle.gif`) |
| Idle (top-down) | Uneven timing: hold the frames at the ends of the motion longer than the in-betweens | [Slynyrd Pixelblog 55](https://www.slynyrd.com/blog/2025/3/24/pixelblog-55-top-down-character-animation) |
| Top-down sword attack | 6 frames: anticipation, 3 smear, follow-through, recover. Timing 100, 50, 50, 50, 100, 50 ms. Total 400 ms | [Slynyrd Pixelblog 56](https://www.slynyrd.com/blog/2025/5/23/pixelblog-56-top-down-character-attack-animation), [Pixelblog 58](https://www.slynyrd.com/blog/2025/10/2/pixelblog-58-top-down-character-animation-part-3) |
| Top-down spear attack | 200, 50, 50, 50, 150, 50 ms. Total 550 ms | [Slynyrd Pixelblog 56](https://www.slynyrd.com/blog/2025/5/23/pixelblog-56-top-down-character-attack-animation) |
| Top-down hammer attack | 250, 50, 50, 50, 300, 100 ms, plus a rebound frame. Total 800 ms | [Slynyrd Pixelblog 56](https://www.slynyrd.com/blog/2025/5/23/pixelblog-56-top-down-character-attack-animation) |
| Side-view attack | 3 frames for the attack and 4 frames to return to idle; "no anticipation frame or players will feel input lag" | [Saint11 attack tutorial](https://github.com/saint11/Saint11Tutorials) (`refs/saint11/AttackSheet.gif`) |
| Attack (general) | 4 to 8 frames: anticipation 1 to 2, strike 1 to 2, follow-through 2 to 4 | [Spritesheets.ai](https://www.spritesheets.ai/blog/sprite-animation-frame-counts) |
| Link to the Past sword swing | 9 steps, about 14 game frames (about 233 ms at 60 fps), worked out from the decompiled code (see 1.2) | [snesrev/zelda3 decompilation](https://github.com/snesrev/zelda3) |
| Hurt | 2 to 3 frames, often with a white flash | [Spritesheets.ai](https://www.spritesheets.ai/blog/sprite-animation-frame-counts) |
| Hit reaction | Impact uses only one frame and overshoots; recover slowly back to idle | [Saint11 death/take hit](https://github.com/saint11/Saint11Tutorials) (`refs/saint11/Death.GIF`) |
| Death | 6 to 10 frames ending on a held final pose | [Spritesheets.ai](https://www.spritesheets.ai/blog/sprite-animation-frame-counts) |
| Hitstop | Light hits 2 to 4 frames of freeze at 60 fps; heavy attacks 6 to 10 | [GamineAI combat FX guide](https://gamineai.com/blog/pixel-art-combat-fx-hitstop-smear-frames-impact-timing-2026) |

Other timing facts worth keeping:
- Most pixel art changes drawing 8 to 12 times a second. On a 60 Hz screen, rates that divide 60 evenly (5, 6, 10, 12, 15, 20, 30 fps) play without a faint stutter, and 12 fps is even at 60, 120 and 144 Hz ([SpritePilot](https://spritepilot.com/blog/pixel-art-frame-rate)).
- GIF stores delays in hundredths of a second, so a 12 fps preview GIF plays back at about 12.5 fps. Judge final timing in Godot, not in a GIF ([SpritePilot](https://spritepilot.com/blog/pixel-art-frame-rate)).
- Godot 4's SpriteFrames gives each frame a relative duration, and AnimatedSprite2D does not always hold uneven durations exactly. For exact holds, key the frames in an AnimationPlayer ([SpritePilot](https://spritepilot.com/blog/pixel-art-frame-rate)).

### 1.2 Link to the Past, worked out from the decompiled code

I read the decompiled player code ([snesrev/zelda3](https://github.com/snesrev/zelda3), `src/player.c` and `src/player_oam.c`). This is my own reading of the code, not a published breakdown.

- **Sword swing:** the swing counter `button_b_frames` runs from 0 to 8, so there are 9 steps. The per-step delay table `kSpinAttackDelays` starts `{1, 0, 0, 0, 0, 3, 0, 0, 1, ...}`, and the delay timer starts at 1. Counting frames, that gives holds of about 2, 1, 1, 1, 1, 4, 1, 1, 2 game frames, about 14 frames or 233 ms in total. The code checks for the sword hitting tiles when the counter reaches 5, which is the step held longest (about 4 frames). So the classic swing is very fast, and it holds on the strike.
- **Sword path:** the sword is drawn as a separate sprite placed by offset tables. For the down-facing swing the sword tip offsets (x, y) go (-6, 22), (-3, 27), (1, 29), (8, 35), (16, 27), (21, 24): it starts low on the left and sweeps across the front to the lower right. For the up-facing swing they go (15, -5), (13, -13), (8, -15), (-1, -21), (-10, -13), (-14, -5): it sweeps across above the head from right to left. For left and right the tip starts high and forward and sweeps down and forward.
- **Walk:** while walking, the step counter cycles through steps 1 to 8, and the duration table gives 1 or 2 game frames per step. That is about 11 game frames per full cycle, roughly 5 to 6 steps per second.

---

## 2. Smooth walk cycles in top-down view

**Build order that works.** Slynyrd finishes the whole cycle for the front view first, then translates it to the side view, then the back view, then the diagonals. After that he arranges all directions in a circle and syncs them, checking "the bob of the head, the motion of the shoulder pivot, and the max swing of appendages" frame by frame ([Pixelblog 55](https://www.slynyrd.com/blog/2025/3/24/pixelblog-55-top-down-character-animation)).

**Key poses.** Contact and passing poses are the crucial keyframes. In an 8-frame side walk the named poses are contact, down, down+ (lowest point, arms widest), prepare passing, passing, and up (highest point) ([Saint11 walk cycle](https://github.com/saint11/Saint11Tutorials)).

**Bob.** "The core expression of the motion comes from the bob of the head." The bob should bounce unevenly, not move like a constant sine wave. In Slynyrd's 6-frame run, one stride goes down 1 px, down 1 px, up 2 px relative to the previous frame, and the upward move is faster than the downward one ([Pixelblog 55](https://www.slynyrd.com/blog/2025/3/24/pixelblog-55-top-down-character-animation)).

**Up and down views: how leg alternation shows.**
- Saint11's top-down walk: start from the idle frame and respect the layering (feet behind legs, legs behind torso, torso behind head). For the basic 6-frame cycle, "move one leg forward while moving the arm on the same side back", then flip those 3 frames horizontally for the other leg. For walking up, use "less aggressive vertical movement on torso and head" but the same logic as the front ([Saint11 top-down walk](https://github.com/saint11/Saint11Tutorials)).
- In front and back view the legs don't swing sideways much. Alternation reads through which foot is forward or lifted, the foot height, the body bob, and the opposite arm swing. Our earlier sheets failed here because each generated frame redrew the legs without a plan for which leg was stepping.

**Side view.** "Use strong contrast points on hand and feet"; it is similar to a platformer walk cycle ([Saint11 top-down walk](https://github.com/saint11/Saint11Tutorials)).

**Arms.** "Arms always move with the opposite leg" ([Saint11 walk cycle](https://github.com/saint11/Saint11Tutorials)). When the character holds a sword and shield, Slynyrd reduced the arm swing "to give a more natural weighted feel to the equipment" ([Pixelblog 58](https://www.slynyrd.com/blog/2025/10/2/pixelblog-58-top-down-character-animation-part-3)).

**Mirroring.** If the character is symmetric, side views can be flipped. If it is asymmetric (weapon in one hand, hair, gear), Slynyrd drew unique frames for each direction so the weapon stays in the same hand. He notes flipping is acceptable in gameplay but "would certainly be odd" in a standing rotation ([Pixelblog 55](https://www.slynyrd.com/blog/2025/3/24/pixelblog-55-top-down-character-animation)). For our hero, who carries the sword in one hand, draw left and right separately.

**Secondary motion.** Hair, cape and cloth bounce adds life cheaply. Slynyrd shifts the hair on frames 2 and 4 of the cycle and keeps the rest the same ([Pixelblog 55](https://www.slynyrd.com/blog/2025/3/24/pixelblog-55-top-down-character-animation)). Saint11 notes secondary motion such as ears or hair adds personality to a walk ([Saint11 top-down walk on Patreon](https://www.patreon.com/saint11/posts/top-down-walk-21353953)).

**4 directions is a valid design.** Slynyrd points out that Link to the Past lets Link walk diagonally but only face up, down, left or right, and compensates with a wide slash arc ([Pixelblog 55](https://www.slynyrd.com/blog/2025/3/24/pixelblog-55-top-down-character-animation)).

---

## 3. Making melee swings read

### 3.1 The structure of a swing

- **Core parts:** "anticipation, smear, main key, return". Thought of this way, a move "doesn't actually take a lot of frames" ([Skullgirls GDC 2014, Mariel Cartwright](https://media.gdcvault.com/GDC2014/Presentations/Cartwright_Muriel_Animation_Bootcamp_Fluid.pdf)).
- **Slynyrd's top-down phases:** anticipation (1 frame, variable hold), smear (several brief frames covering the biggest jump in motion, with a trailed smear that "define[s] the path of travel"), follow-through (1 frame at full extension, held longer), recover (1 frame between follow-through and idle). Don't put smears on anticipation or recovery, because they distract from the strike ([Pixelblog 56](https://www.slynyrd.com/blog/2025/5/23/pixelblog-56-top-down-character-attack-animation)).
- **Saint11's top-down attack:** think of stacked layers lunging forward; move the opposite arm and leg; keep one foot grounded; rotate the head just a little. Anticipation moves the weapon opposite to the attack direction, but is "usually avoided when drawing player characters". On the slash, "the first frame should do the full motion", then stabilize while reducing the motion blur. Recover along a different arc than the attack, and overshoot the recovery on the last frame ([Saint11 top-down attack](https://github.com/saint11/Saint11Tutorials), `refs/saint11/TopDownAttack.gif`).
- **Saint11's sword breakdown:** wind-up, overshoot, recover. Wind-up suits NPCs and is usually avoided for the player character. The overshoot frame is exaggerated, with motion blur and wind effects. Recovery needs care with feet and legs and is the longest, slowest part ([Saint11 swords](https://github.com/saint11/Saint11Tutorials), `refs/saint11/Swords.gif`).

### 3.2 Principles from fighting-game animation

From the Skullgirls GDC talk ([PDF](https://media.gdcvault.com/GDC2014/Presentations/Cartwright_Muriel_Animation_Bootcamp_Fluid.pdf)):
- A clear silhouette in the keys is the basis of strong animation.
- "Even one frame of anticipation is enough." Player characters need to be responsive, so they get little anticipation; enemies need more so the player can react.
- With limited frames, make in-betweens that emphasize the keys.
- Follow-through and smears fill gaps where there is no time for in-betweens. The talk shows smears from Street Fighter III: Third Strike and Marvel vs. Capcom.
- One frame of overshoot past the final key gives impact.
- Don't be afraid to break limbs or delay a part by a frame to push the motion.
- Hold keys and the frames around them longer instead of giving every frame the same time.
- Hitstop matters: the designer is quoted as saying you don't make a game without it.
- Over-animation is a real failure: Filia's kneefall went from 21 frames to 6 fewer with more punch, and Cerebella's punch from 45 to 29 frames with clearer poses.

### 3.3 Arcs, smears and the slash effect

- Use one smear on the weapon arc for melee, and a second only for charged attacks. Two colours (base plus highlight) are usually enough for a smear ([GamineAI](https://gamineai.com/blog/pixel-art-combat-fx-hitstop-smear-frames-impact-timing-2026)).
- Smears show how strong a motion is and where it goes; easing (uneven frame lengths) looks more real than an even rhythm ([pixelart.school](https://pixelart.school/learn/pixel-art-anticipation)).
- Dead Cells uses pose-to-pose attacks and "utilize[s] VFX to give a sense of movement, impact and strength" ([Dead Cells deep dive](https://www.gamedeveloper.com/production/art-design-deep-dive-using-a-3d-pipeline-for-2d-animation-in-i-dead-cells-i-)).

### 3.4 Swing paths per direction (top-down)

Read from the Link to the Past offset tables (1.2) and from Slynyrd's 8-direction sword attack frames (`refs/slynyrd/slynyrd58_sword_attack_*.png`):

| Direction | Path that reads clearly |
| --- | --- |
| Down (facing camera) | The blade starts raised on one side, then sweeps across the front of the body in a wide arc and ends low on the other side. In Link to the Past it goes from low left to low right across the front. |
| Up (facing away) | The blade sweeps across above or behind the head, from one side to the other. The body leans away from the camera. |
| Left / right (profile) | The blade starts up and behind, comes over the top, and finishes forward and down in front of the character. |

In all directions the sword stays in the same hand, the body turns into the swing (shoulders and hips), the free arm counterbalances, and one foot stays planted.

### 3.5 Why our rotated-sword swings looked nonsensical

Looking at the rig pose sheets (`refs/our_hero_rig_attacks_2x.png`, `refs/our_antagonist_rig_attacks_2x.png`) and the rig scripts:

1. **Only 3 poses per attack** (wind-up, strike, recover), all at the same 130 ms. There was no smear to show the path, no held follow-through, and no timing contrast. The sources above all use fast strike frames and longer holds on the keys.
2. **The sword only spun in the screen plane.** A flat 2D rotation of a rigid sword cut-out can't show the blade turning toward or away from the camera, or foreshortening as it swings through depth. In the side views the strike pose reads as a forward thrust with the blade held level, not an arc.
3. **The body barely took part.** Shoulders, hips and torso hardly turned into the swing, so the arm looked like it was waving a stick.
4. **No arc effect** drawn along the path, which is what sells speed in the reference swings.
5. **Rotation damage:** parts were rotated with nearest-neighbour sampling, which breaks up thin shapes like blades and gives jagged edges.

---

## 4. Keeping proportions and quality consistent

- **Keyframe first.** Keyframes are the most dramatic poses, and the motion should still read with the in-betweens removed ([Slynyrd Pixelblog 8](https://www.slynyrd.com/blog/2018/8/19/pixelblog-8-intro-to-animation)). Dead Cells timed attacks with as few frames as possible first, and only then added frames before or after the keys, never between them ([Dead Cells deep dive](https://www.gamedeveloper.com/production/art-design-deep-dive-using-a-3d-pipeline-for-2d-animation-in-i-dead-cells-i-)).
- **Model sheet and reference frame.** Children of Morta's artists draw and paint a reference key of each character's anatomy, then draw keyframes and "fix their anatomy with the reference frame in order to keep the proportions", then add in-betweens depending on how smooth the animation should be ([TechRaptor on Children of Morta](https://techraptor.net/gaming/previews/how-dead-mage-created-art-for-children-of-morta)). Dead Cells also started from "a very basic 2D pixelart model sheet" ([Dead Cells deep dive](https://www.gamedeveloper.com/production/art-design-deep-dive-using-a-3d-pipeline-for-2d-animation-in-i-dead-cells-i-)).
- **Dummy first.** Slynyrd builds the motion on a simple dummy before adding character detail, because working out movement and details at once hurts quality. A detailed character's run alone is 36 unique frames across 8 directions ([Pixelblog 58](https://www.slynyrd.com/blog/2025/10/2/pixelblog-58-top-down-character-animation-part-3)).
- **Turnaround check.** Draw all orientations in one scene with comparative measurements, then play them as a rotation animation, which reveals errors that side-by-side viewing hides. Keep limb thickness and length consistent ([Pixelblog 55](https://www.slynyrd.com/blog/2025/3/24/pixelblog-55-top-down-character-animation)).
- **Silhouette.** Clear silhouettes in the keys are the basis of strong animation ([Skullgirls GDC 2014](https://media.gdcvault.com/GDC2014/Presentations/Cartwright_Muriel_Animation_Bootcamp_Fluid.pdf)).
- **Anchor / pivot.** Keep the ground point on the same pixel in every frame and every direction, or the sprite jitters ([MEKAI Games Blender guide](https://mekaigames.com/devlog/blender-render-3d-to-sprites), [Pixor on 3D to pixel art](https://pixor.art/learn/3d-to-pixel-art/)). Anchor frames at bottom centre so the feet stay planted ([DEV: AI sprite sheet problems](https://dev.to/fancy39_9841cbc02f99f729c/an-ai-gave-me-a-sprite-sheet-heres-everything-wrong-with-it-and-how-to-salvage-it-4b35)). Our standard already fixes this at (96,168).
- **Design for animation.** A complicated design becomes a headache to animate; simplify for clarity of motion, and keep capes and gear on separate layers ([Pixelblog 55](https://www.slynyrd.com/blog/2025/3/24/pixelblog-55-top-down-character-animation)).
- **Noise in motion.** Clarity of motion matters more than keeping every detail. Flickering pixels that draw the eye are noise, and reducing colours or simplifying clusters can fix it ([Pixelblog 58](https://www.slynyrd.com/blog/2025/10/2/pixelblog-58-top-down-character-animation-part-3)).

---

## 5. Pipelines at high resolution (about 120 px tall)

Our characters are about 120 px tall, far larger than classic 16 to 32 px top-down sprites ([Sandro Maglione](https://www.sandromaglione.com/articles/pixel-art-top-down-game-sprite-design-and-animation) notes top-down sprites are usually 8 to 32 px tall). Slynyrd notes that larger sprites are "time-consuming and difficult to animate" ([Pixelblog 8](https://www.slynyrd.com/blog/2018/8/19/pixelblog-8-intro-to-animation)). HD characters can carry more frames because small differences are visible ([Spritesheets.ai](https://www.spritesheets.ai/blog/sprite-animation-frame-counts)).

| Pipeline | How it works | Pros | Cons | Fit for us |
| --- | --- | --- | --- | --- |
| **Hand-drawn pixel art, frame by frame** | Draw every frame in a pixel editor with onion skin and a timeline | Full control of pose, smear and timing; the look of Children of Morta, which is frame-by-frame plus hand-painted art ([TechRaptor](https://techraptor.net/gaming/previews/how-dead-mage-created-art-for-children-of-morta)) | Slow, and every retake is redrawn; needs real drawing skill at 120 px | Best quality ceiling, but we have no human pixel artist in the loop except Bryce's review |
| **3D model rendered to pixels** | Model and rig once, animate in 3D, render small without anti-aliasing, clean up | Consistent proportions by construction; retakes are cheap; parts and animations reusable; normal maps for lighting ([Dead Cells deep dive](https://www.gamedeveloper.com/production/art-design-deep-dive-using-a-3d-pipeline-for-2d-animation-in-i-dead-cells-i-)) | Needs a model that matches the cel look; renders need cleanup of stray pixels and flicker ([Pixor](https://pixor.art/learn/3d-to-pixel-art/)); Dead Cells characters were only about 50 px tall | Strong candidate. Blender 4.3 is available to install on the box (checked with apt, not installed) |
| **Skeletal / cut-out (Spine, DragonBones, our rig)** | Cut the character into parts and move them with bones | Smooth, cheap, reusable, small textures ([Rayzr skeletal docs](https://rayzr.app/docs/guides/skeletal-animation/)) | Rotated pixel parts turn into tilted, oversized pixels unless rendered at native size; needs nearest filtering ([Indie Hackers / Riggy](https://www.indiehackers.com/post/pixel-art-in-spine-kept-breaking-three-fixes-and-what-i-had-to-tell-the-ai-e55a7bcfa4), [Spine forum](https://esotericsoftware.com/forum/d/16842-how-to-keep-pixels-straight-when-animating-pixel-art)). Rigid parts can't change pose, foreshorten or smear | Looks cheap for detailed cel characters in action poses. Our pilot was rejected |
| **Hand-drawn HD (high-res painted frames)** | Painted frames at high resolution | Rich detail | Very labour-heavy; Hyper Light Drifter's creator dropped planned high-resolution art because it was impractical for one person and chose pixel art ([Game Developer interview](https://www.gamedeveloper.com/business/the-ultra-modern-stylings-of-hyper-light-drifter)) | Not realistic for us |
| **AI-assisted** | Generate frames or clips, then clean up | Fast drafts and key poses | Consistency problems (section 6) | Useful for key poses and ideas, not final frames on its own |

Other notes:
- Eastward is "a 3D game with a 2D perspective", with assets split into parts and rebuilt in 3D for lighting ([Game Developer on Eastward](https://www.gamedeveloper.com/art/eastward-s-creators-share-insights-on-making-pixel-art-adventures)).
- Octopath's team found HD-2D hard to balance: too little depth looked uninteresting, and too much resolution and saturation "losing the appeal of pixel art". Sprites looked "lonely and simple" on a large screen until they increased tile and colour density ([Siliconera on Octopath](https://www.siliconera.com/project-octopath-traveler-developers-answer-project-started-troubles-developing-hd-2d/)).
- A Blender-to-sprite guide suggests rendering at 12 fps rather than 30, because pixel art that moves too smoothly "reads as 3D", and cleaning stray pixels by hand afterwards ([Ashborn Labs](https://dev.to/ashbornlabs/a-pixel-art-sprite-pipeline-that-starts-in-blender-16j2)).
- For a crisp render: orthographic camera, filter size 0, view transform Standard, render at final size, hard alpha, and one shared palette across all frames so colours don't shimmer ([MEKAI Games](https://mekaigames.com/devlog/blender-render-3d-to-sprites)).

---

## 6. What AI image generation can and can't do for sprite animation

**Can't do well (reported):**
- Keep frames consistent. "Models draw six pictures of a slime, not one slime six times." Generated "pixel" art is often a painting of pixel art, with pixels of different sizes off any grid ([DEV: AI sprite sheet problems](https://dev.to/fancy39_9841cbc02f99f729c/an-ai-gave-me-a-sprite-sheet-heres-everything-wrong-with-it-and-how-to-salvage-it-4b35)).
- Generated sheets also come with non-transparent, uneven backgrounds, no real grid, wandering baselines and baked shadows (same source).
- A one-call AI walk sheet "boiled" (redrew) 37% to 57% of the body per frame in one team's measurement. A puppet made from one picture boiled 0.1% to 3.2% ([Tyrbo](https://tyrbo.ai/blog/why-ai-sprite-animations-wobble)). Treat this as one vendor's test.
- Asking a model to draw parts separately gave parts 11% to 36% off in size on average. Drawing the whole character once and cutting it up fixed that (same source).
- A 2025 University of Surrey study is quoted as saying image generators lack temporal awareness, which leads to flickering and identity drift across frames ([iTechGuides](https://www.itechguides.com/ai-sprite-animation-pipeline-what-comes-after-the-video-model/)).

**Can do reasonably:**
- Single clean key poses from a reference image, and design exploration.
- Dedicated pixel-art animation tools add controls: PixelLab's skeleton animation uses a pose skeleton per frame, can freeze good frames and regenerate or inpaint only the bad ones, and recommends fixing frames roughly by hand and regenerating with them as the starting image ([PixelLab skeleton docs](https://www.pixellab.ai/docs/tools/animate-with-skeleton)). Its canvases are limited to 16, 32, 64, 128 or 256 px for that tool. Its text animation takes a reference image, keeps it as frame 1, makes 4 to 16 frames, and caps size at 256x256 ([PixelLab animate with text](https://www.pixellab.ai/docs/tools/animate-with-text-new)).
- Retro Diffusion's Advanced Animations takes a start image up to 256x256 and animates walking, idle, attack and custom actions, and says the art stays on-model ([Retro Diffusion guide](https://retrodiffusion.ai/app/guide)). Its API-only animation styles include 4-direction walk cycles (same source).
- These tools top out at 256 px canvases, so a 192x192 cell fits, but they are separate paid services we don't currently use.

**Hybrid workflows people describe:**
- Use a generated sheet as a storyboard, then redraw the frames that survive review ([DEV](https://dev.to/fancy39_9841cbc02f99f729c/an-ai-gave-me-a-sprite-sheet-heres-everything-wrong-with-it-and-how-to-salvage-it-4b35)).
- Video model for motion, then extract frames, key out the background, align to one anchor, check the loop ([iTechGuides](https://www.itechguides.com/ai-sprite-animation-pipeline-what-comes-after-the-video-model/)). We don't have a video model in our toolset.
- Pose-guided generation (skeletons) plus manual fixes and regeneration ([PixelLab](https://www.pixellab.ai/docs/tools/animate-with-skeleton)).
- 3D rendered to pixels, optionally with AI for cleanup or style. I did not find a reliable source evaluating AI cleanup on 3D-rendered sprites, so treat that as untested.

**What's realistic with our tools** (image generator, max about 1280x720 output, accepts reference images; Python/PIL; Blender if installed):
- Generate **one pose per image**, large, with the approved reference attached, on a flat background. Never ask for a whole sheet in one image.
- Use the generator for the **key poses only** (idle, contacts, anticipation, follow-through), then check each against the model sheet for height, head size and palette.
- Do in-betweens, smears, timing and cleanup with pixel-level work and review, or render them from a 3D base.
- Downscale only by whole-pixel methods chosen for the style, and check at native size. Earlier downscaling made frames lumpy.

---

## 7. Common mistakes that make sprite sheets look amateur

1. **Even timing on everything.** Even rhythm looks mechanical ([pixelart.school](https://pixelart.school/learn/pixel-art-anticipation)); holds on the keys look better ([Skullgirls](https://media.gdcvault.com/GDC2014/Presentations/Cartwright_Muriel_Animation_Bootcamp_Fluid.pdf)).
2. **Too many in-betweens.** They leach energy and make motion sluggish ([Slynyrd Pixelblog 8](https://www.slynyrd.com/blog/2018/8/19/pixelblog-8-intro-to-animation), [Skullgirls](https://media.gdcvault.com/GDC2014/Presentations/Cartwright_Muriel_Animation_Bootcamp_Fluid.pdf)).
3. **Weak or missing key poses.** The animation should read from the keys alone ([Slynyrd Pixelblog 8](https://www.slynyrd.com/blog/2018/8/19/pixelblog-8-intro-to-animation)).
4. **No smear or arc on fast swings**, so the eye can't follow the path ([Slynyrd Pixelblog 56](https://www.slynyrd.com/blog/2025/5/23/pixelblog-56-top-down-character-attack-animation)).
5. **Smears on anticipation or recovery** ([Slynyrd Pixelblog 56](https://www.slynyrd.com/blog/2025/5/23/pixelblog-56-top-down-character-attack-animation)).
6. **Long anticipation on player attacks**, which feels like input lag ([Saint11 attack](https://github.com/saint11/Saint11Tutorials), [Skullgirls](https://media.gdcvault.com/GDC2014/Presentations/Cartwright_Muriel_Animation_Bootcamp_Fluid.pdf)).
7. **Feet sliding or anchor drift** between frames ([MEKAI Games](https://mekaigames.com/devlog/blender-render-3d-to-sprites), [SpritePilot](https://spritepilot.com/blog/pixel-art-frame-rate)).
8. **Inconsistent proportions, hands or details between frames**, especially from AI frames ([DEV](https://dev.to/fancy39_9841cbc02f99f729c/an-ai-gave-me-a-sprite-sheet-heres-everything-wrong-with-it-and-how-to-salvage-it-4b35), [Tyrbo](https://tyrbo.ai/blog/why-ai-sprite-animations-wobble)).
9. **Flicker and noise:** stray pixels, clusters that break up in motion ([Slynyrd Pixelblog 58](https://www.slynyrd.com/blog/2025/10/2/pixelblog-58-top-down-character-animation-part-3), [Pixor](https://pixor.art/learn/3d-to-pixel-art/)).
10. **Rotated or scaled pixel art** with tilted or blurry pixels; use nearest filtering and native resolution ([Spine forum](https://esotericsoftware.com/forum/d/16842-how-to-keep-pixels-straight-when-animating-pixel-art), [Riggy](https://www.indiehackers.com/post/pixel-art-in-spine-kept-breaking-three-fixes-and-what-i-had-to-tell-the-ai-e55a7bcfa4)).
11. **Mirroring asymmetric characters**, so the weapon changes hands ([Pixelblog 55](https://www.slynyrd.com/blog/2025/3/24/pixelblog-55-top-down-character-animation)).
12. **Per-frame palettes** causing shimmer ([MEKAI Games](https://mekaigames.com/devlog/blender-render-3d-to-sprites)).
13. **Legs not alternating** in front and back walks, and arms not swinging opposite the legs ([Saint11 walk](https://github.com/saint11/Saint11Tutorials)).

---

## 8. Recommended standard for our game (proposal, not decided)

Cell 192x192, character about 120 px tall, feet anchor (96,168), 4 directions, left and right drawn separately so the weapon stays in the right hand.

### 8.1 Frame counts and timing

| Animation | Frames per direction | Per-frame timing (ms) | Total | Loop | Notes |
| --- | --- | --- | --- | --- | --- |
| Idle | 4 | 250, 167, 250, 167 (about 4 fps average) | about 833 | yes | Breathing bob of 1 to 2 px; hold the extremes longer |
| Walk | 6 | 100 each (10 fps) | 600 | yes | Contact L, down/pass, contact R, contact R, down/pass, contact L. Bob down on contacts, up on passes, uneven |
| Walk (smoother option) | 8 | 83 each (12 fps) | about 667 | yes | Only if 6 frames looks choppy at 120 px |
| Run (if used) | 6 | 83 each (12 fps) | 500 | yes | Bigger lean and arm swing |
| Sword slash (player) | 6 | 50, 50, 50, 100, 83, 67 | 400 | no | Frame 1 starts the motion immediately (short or no anticipation for the player), frames 1 to 3 are smear frames, frame 4 follow-through held, frames 5 to 6 recover on a different arc with a small overshoot |
| Sword slash (with anticipation, enemies or heavy attacks) | 6 | 100, 50, 50, 50, 100, 50 | 400 | no | Slynyrd's sword timing |
| Heavy / charged swing | 7 to 8 | anticipation 150 to 250, smears 50, follow-through 150 to 300, recover 100 | 550 to 800 | no | Slynyrd's spear and hammer timings as a guide |
| Spin attack | 8 | 62 each (16 fps) | about 500 | no | Blade drawn in several angles around the body, with an arc effect |
| Hurt | 3 | 50, 100, 100 | 250 | no | Frame 1 overshoots back; slow return; 1 to 2 frame hit flash |
| Death | 8 | 83 to 167, slowing toward the end | about 900 | no | Hold the final pose |

These are starting points to tune in Godot against movement speed. Walk speed and step timing must match or the feet slide ([SpritePilot](https://spritepilot.com/blog/pixel-art-frame-rate)).

### 8.2 Swing paths per direction

| Direction | Anticipation / start | Smear frames | Follow-through | Recover |
| --- | --- | --- | --- | --- |
| Down | Blade raised beside the head on the sword-hand side (character's right, viewer's left) | Arc sweeping across the front of the body, smear drawn along the arc | Blade low on the opposite side, arm extended, torso turned into the swing | Blade comes back up along a higher, different arc |
| Up | Blade raised on the sword-hand side (viewer's right) | Arc sweeping across above the shoulders / behind the head | Blade out to the opposite side | Returns along a lower arc |
| Left | Blade up and behind the head | Comes over the top and down in front, smear along the arc | Blade forward and down, pointing left | Returns along a lower arc, small overshoot back |
| Right | Mirror of left in motion, but drawn separately so the sword stays in the right hand (near arm) | Same | Same | Same |

Rules for every swing: one foot planted, opposite arm counterbalancing, shoulders and hips turning, head turning slightly, arc effect on the smear frames only.

### 8.3 Walk rules

- Front and back: alternate which leg steps forward on each contact; the stepping foot lifts a few pixels; body bobs down on contact and up on passing; arms swing opposite the legs, reduced because of the sword.
- Side: clear stride with contrasting feet and hands.
- Hair and cloak lag by one frame on the bob.

---

## 9. Honest diagnosis of our attempts

**AI frame-by-frame sheets (hero, antagonist, sisters, Midnight).**
- Each frame was generated or regenerated as its own drawing, so details, proportions and baselines drifted. This matches the reported AI failure mode: models draw several pictures of a character, not one character several times ([DEV](https://dev.to/fancy39_9841cbc02f99f729c/an-ai-gave-me-a-sprite-sheet-heres-everything-wrong-with-it-and-how-to-salvage-it-4b35)).
- There was no pose plan (contact, passing, which leg steps), so the up and down walks didn't alternate legs.
- Fixing legs by redrawing them in code produced shapes that didn't match the drawn body.
- Downscaling generated images to 120 px made frames lumpy.
- Right-facing rows were mirrored in some sheets, which moves the weapon to the other hand.
- Attacks had only 3 to 4 frames at even fps (hero slash: 4 frames at 12 fps; antagonist attack: 3 frames at 12 fps), with no smear structure or held follow-through.

**Cut-out rig (hero and antagonist).**
- It solved consistency but not animation. Rigid parts rotated flat can't change pose, foreshorten, twist the torso, or smear.
- Legs in the front and back walks were faked by moving and squashing leg parts vertically (scale y 0.80 to 1.04), which changes proportions instead of drawing a step.
- Attacks had 3 poses at even 130 ms, and the sword spun in the screen plane (see 3.5).
- Nearest-neighbour rotation broke up edges, and coats and cloaks swung as rigid panels.
- The result kept proportions but lost the drawn quality and the sense of motion, which is what Bryce reacted to.

**Common root cause:** both attempts tried to get finished frames out of a mechanical process (generation or rotation) without first planning the key poses, arcs and timing that make animation read.

---

## 10. Recommended production pipeline for our tools (proposal)

1. **Lock the model sheet.** One approved turnaround of the character at native 120 px in all 4 directions, with height lines (head top, chin, shoulders, hips, knees, feet) and the palette. Every frame is checked against it.
2. **Plan on a dummy.** Draw or block out simple dummy poses for each animation: walk contacts and passes, and attack anticipation, smear path, follow-through and recover. Get Bryce's OK on the dummy motion before adding detail.
3. **Key poses.** Produce the key poses only, one pose per generated image with the approved reference attached, or rendered from a 3D base. Check height, head size, hand, and silhouette against the model sheet.
4. **In-betweens and smears.** Draw smears and in-betweens deliberately, by hand at pixel level, favouring the keys. Don't generate them independently.
5. **Cleanup.** One shared palette, hard alpha, fixed anchor (96,168), no stray pixels, left and right drawn separately.
6. **Timing.** Apply the uneven timings in section 8, and review in Godot at native size in the game scene, not only as GIFs.
7. **Review gates.** Show Bryce the dummy motion, then the keys, then the finished animation, one character and one animation at a time.

**3D test worth doing:** install Blender (4.3 is available via apt), build a simple low-poly model matching the hero's cel turnaround, rig it, animate a walk and a sword swing pose-to-pose, render from a fixed orthographic top-down camera at native size with no anti-aliasing, then clean up and compare with the hand-assembled version. This is the approach Dead Cells used to get consistent, easily retimed animation.

**Not recommended:** going back to whole-sheet AI generation, or to flat cut-out rigs for final frames.

---

## 11. Reference files (study only)

All third-party images are copyright of their owners and are saved here for study only.

| File | What it shows | Source |
| --- | --- | --- |
| `refs/slynyrd/slynyrd58_character_sword_attack.gif` and `slynyrd58_sword_attack_anticipation.png`, `_smear1.png`, `_followthrough.png` | 8-direction top-down sword attack, phases labelled anticipation, smear, follow-through, recover | [Slynyrd Pixelblog 58](https://www.slynyrd.com/blog/2025/10/2/pixelblog-58-top-down-character-animation-part-3) |
| `refs/slynyrd/slynyrd56_dummy_sword_attack.gif` | Dummy sword attack | [Slynyrd Pixelblog 56](https://www.slynyrd.com/blog/2025/5/23/pixelblog-56-top-down-character-attack-animation) |
| `refs/slynyrd/slynyrd58_character_run.gif`, `slynyrd58_run_frame0.png` | 8-direction run, 6 frames per direction | [Slynyrd Pixelblog 58](https://www.slynyrd.com/blog/2025/10/2/pixelblog-58-top-down-character-animation-part-3) |
| `refs/saint11/*.gif` and `*_frame0.png` | Top-down walk, run and attack, side walk, attack timing, idle, hit/death, swords | [saint11/Saint11Tutorials](https://github.com/saint11/Saint11Tutorials) (CC BY 4.0) |
| `refs/skullgirls_gdc2014.pdf` | Animation principles under frame restrictions | [GDC Vault](https://media.gdcvault.com/GDC2014/Presentations/Cartwright_Muriel_Animation_Bootcamp_Fluid.pdf) |
| `refs/alttp_link_sprite_zeldawiki.png` | Link to the Past Link sprite, front | [Zelda Wiki](https://zeldawiki.wiki/wiki/File:ALttP_Link_Sprite.png) |
| `refs/our_hero_rig_attacks_2x.png`, `refs/our_antagonist_rig_attacks_2x.png`, `refs/our_hero_rig_walks_2x.png` | Our rejected rig poses, for the diagnosis | Our own work, `/workspace/story-drafts/rigs/` |
| `refs/our_hero_sheet_rows0-11.png` | Our earlier AI hero sheet, idle, walk and slash rows | Our own work, `/workspace/story-drafts/hero-sprite-1080/` |

Not covered in depth: I couldn't find readable developer write-ups on the animation process for CrossCode, Sea of Stars, Tunic or Owlboy, and I didn't watch the video tutorials by Adam Younis or MortMort, so this guide doesn't cite them. The fighting-game material comes from the Skullgirls GDC talk, which uses Capcom and Arc System Works examples.

---

## 12. Open questions for Bryce

1. Is the 6-frame walk and 6-frame sword slash standard acceptable as a starting point?
2. Should the hero's slash start immediately (no anticipation) for responsiveness, as Saint11 recommends for player characters?
3. Should we test the Blender 3D-to-pixel route on the hero walk and slash before any more hand or AI frames?
4. Should slash arc effects be drawn into the frames or kept as a separate effect layer? (The existing hero sheet notes this was already an open question.)
