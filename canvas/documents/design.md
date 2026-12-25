# Ashes of the Inner Dark — Game Design

**Genre:** 2D action Metroidvania (Godot 4.7, GL Compatibility) · **Platforms:** Web + Android (landscape, touch controls) · **Template:** Metroidvania Developer System 3.5 (MDS) gameplay kit, world runtime and art packs.

## Player fantasy
You are **Wren**, the lamplighter of Emberfall, descending through the landscape of your own grief to face the seven demons that grew from it. You don't win by destroying yourself — you win by standing your ground, seeing each demon for what it is, and relighting the lantern it stole.

## Story
Seven years ago, on the night of the Great Burning, Wren left her lamp post. She was afraid of the dark lane by the mill and stayed home. The lanes went unlit, the fire spread unseen, and her little brother **Tamsin** never came home.

Wren stopped speaking, stopped eating, stopped lighting lamps. One night she falls asleep by the cold hearth and wakes in **the Inner Dark**, a world made of her memories. Her heart's seven lanterns have gone out, and a demon grew in the dark around each one. A tiny ember spirit, **Pip**, who laughs exactly like Tamsin did, finds her and asks her to light them again.

Each demon tells Wren a lie that she believed. Beating it shows her the truth under the lie, and the lantern lights again. The last demon is **the Hollow**: Wren's own shadow, wearing her face. She doesn't destroy it. She forgives it. The last lantern is the one she lights for herself, and then she wakes at dawn.

### Characters
| Character | Role | Voice / personality |
|---|---|---|
| **Wren** | Protagonist. Ash-grey cloak, ember-orange scarf, lantern blade (the "Last Flame"). | Quiet, dry, brave once she starts moving. Speaks rarely; every line counts. |
| **Pip** | Ember spirit guide. Tiny flame with big eyes; appears at each level's entrance. | Bright, teasing, childlike — Tamsin's laugh. Revealed at the end to be the love Wren never stopped feeling. |
| **Old Brannoc** | The old lamp-keeper, her mentor, now a hooded memory who trades oil for ash shards (shop). | Gruff, warm, practical. "A lamp doesn't ask whether it deserves to burn." |
| **Dread, the Cinder Hound** | Demon of **Fear** (Level 1). A smoke-wolf with burning coal eyes. | Taunting, hungry. "Run, little lamplighter. You always run." |
| **Murmur, the Thousand Whispers** | Demon of **Doubt** (Level 2). A swaying veil full of mouths. | Many voices at once. "Are you sure? Are you ever sure?" |
| **Wrath, the Thorn Knight** | Demon of **Anger** (Level 3). Armor overgrown with briars. | Roaring, righteous, blaming everyone, then her. |
| **Lament, the Drowned Mother** | Demon of **Grief** (Level 4). A weeping veiled figure trailing water. | Soft, heartbreaking. Wants Wren to stay under with her forever. |
| **Vesper, the Mirror Wraith** | Demon of **Shame** (Level 5). A cracked-glass phantom. | Elegant, cruel, mimics Wren. "Look at what you are." |
| **The Archivist** | Demon of **Regret** (Level 6). A many-armed librarian of roots. | Pedantic, obsessive; replays "what if" forever. |
| **The Hollow** | Demon of **Guilt / Despair** (Level 7). Wren's shadow. | Wren's own voice, exhausted. "Everything that burned is ours." |

## Controls
| Action | Keyboard | Gamepad | Touch (Android/mobile web) |
|---|---|---|---|
| Move | Arrows / WASD | D-pad / stick | Left half: virtual stick |
| Jump | Z / Space | A | Jump button |
| Attack (down+attack in air = pogo) | X | X | Attack button |
| Dash | C | RB | Dash button (after unlock) |
| Grapple | F | LB | Grapple button (after unlock) |
| Interact / rest / talk | Up / W | D-pad up | Up on stick, or "Talk" button |
| Map / Pause | Tab / Esc | Back / Start | Map + pause buttons |

## Core loop
Explore a level → fight the shadowspawn (enemies drop **ash shards**) → find the level's new **ability** at a lantern shrine → use it to reach the demon's lair → defeat the demon (dialogue before and after) → the exit opens → rest at the next level's bench (saves, heals, enemies respawn). If you die, you return to the last bench and leave your shards behind (pick them up again where you fell).

## The 7 levels (areas)
Each level has 5 rooms: **Threshold** (bench + Pip), **Path** (enemies, hazards), **Shrine** (new ability), **Trial** (needs the new ability, hidden heart-shard), **Lair** (boss arena; exit barrier `boss:<Name>`). A final **Dawn** room holds the ending.

| # | Level | Demon (sin) | New ability | Gate that needs it | Atmosphere (MDS) |
|---|---|---|---|---|---|
| 1 | **The Cinder Lanes** — burnt village | Dread (Fear) | Dash | Low lava crawlway | ashfall + embers, chained cloister parallax, ember_glow bg |
| 2 | **Murkhollow** — fungal marsh | Murmur (Doubt) | Double jump | High ledge | spore cavern, fungal grotto parallax, toxic_swamp bg |
| 3 | **Thornwake Cathedral** | Wrath (Anger) | Wall jump | Vertical shaft | storm, twilight thorn thicket, blood_moon boss bg |
| 4 | **The Drowned Halls** | Lament (Grief) | Glide | Wide flooded chasm | drips + mist, flooded aqueduct, deep_water bg |
| 5 | **Mirrorglass Shrine** | Vesper (Shame) | Shatterlight (super attack) | Mirrored walls that only it breaks | glitter + light shafts, crystal shrine, crystal_cave bg |
| 6 | **The Root Archives** | The Archivist (Regret) | Grapple | Root chasm with grapple rings | wisp thicket, hanging root archives, sunset_haze bg |
| 7 | **The Hollow Heart** | The Hollow (Guilt) | Ground pound | Cracked floor down to the heart | void tendrils + fog, deep cavern, void_pulse bg |

Every boss win grants +1 max health (a **heart ember**); some trials hide a heart-shard.

## Feedback & UI
- MDS HUD (health masks, mana, shards), minimap, area title cards, objective banner, boss health bar, damage numbers, hit flash, hit-stop.
- Dialogue box with portraits (Pip, Brannoc, demons, Wren).
- Title screen with Continue / New Game; story intro slides; ending slides + credits.

## Art direction
- **Palette:** cold teal/navy world (painted parallax pack, Mossgrove/Sunken Gardens terrain) lit by warm **ember orange** (Wren, Pip, lanterns, benches). Each demon has its own sickly accent color (Dread: coal red, Murmur: toxic green, Wrath: blood crimson, Lament: drowned blue, Vesper: mirror violet, Archivist: amber, Hollow: void black with a white rim).
- **Characters** are painted sprite sheets made by `tools/art/paint_cast.py` with the Mossgrove pack's Python painting rig (4x supersampled shading, rim light, ink outlines). Wren is the pack's animated Wanderer repainted (ash cloak, ember scarf, lamplighter's lantern); the Hollow is the same rig in void colours. No image generation model was connected, so this is the substitute. Skins are applied at runtime by `game/scripts/director.gd` (`skins/creature_skin.gd`, `skins/hero_visual.gd`), so replacing a PNG + JSON in `game/art/` swaps the art.

## Audio
Procedurally synthesized (numpy) and encoded to OGG: one theme per level pair, boss theme, final boss theme, title theme, ending theme; SFX for swing, hit, hurt, jump, dash, pickup, demon roar, lantern relit.

## Asset list
| Asset | Role | Source | Runtime destination |
|---|---|---|---|
| Rock / ledge terrain, stamps | Room geometry & decoration | MDS asset packs (Mossgrove, Sunken Gardens) | `asset_packs/` via freeform converter |
| 10 painted parallax backgrounds | Level backdrops | MDS painted_parallax pack | area `parallax` |
| Wren (10 animations) | Player visual | Painted (`game/art/wren.png`) | `Player/Visual` (swapped at runtime) |
| Pip, Brannoc | NPCs | Painted (`pip.png`, `brannoc.png`) | room NPCs |
| 7 demons | Bosses | Painted (`dread`…`hollow.png`) | boss `Visual` |
| 5 shadowspawn types | Enemies | Mossgrove crawler + moth, painted horned shade / gloom eye / grasping hand, tinted per level | enemy `Visual` |
| 10 portraits | Dialogue | Painted at 4x (`game/art/portraits/`) | dialogue lines |
| Title / intro / ending art | Story screens | Painted parallax layers + cast sprites (`game/screens/`) | `main.tscn`, intro, ending |
| Music (7 tracks) | Mood per level, bosses, title, ending | Synthesized (`tools/audio/synth.py`) | `game/audio/music/*.ogg` |
| SFX (10) | Feedback | Synthesized | `game/audio/sfx/*.ogg` |

## Build pipeline
`tools/build_world.gd` (headless) writes `game/world.mdsworld.json`, all `game/rooms/*.tscn` (blockout → MDS Convert to freeform → Decorate) and `game/game.tscn`. Re-run it after layout changes:
`godot --headless --path . --script res://tools/build_world.gd`

## Implementation notes (as built)
- **Runtime glue:** `game/scripts/director.gd` (skins, portraits, SFX, lantern count, touch controls, quality, test warp), `levels.gd` (level table), `story.gd` (all dialogue), `touch_controls.gd`, `ending_trigger.gd`, `session.gd`, `settings.gd`.
- **Fairness tweaks found by testing:** dash stones are 128 px (the dash has a 0.35 s cooldown); the Thornwake wall-jump block tops out at y 200 for headroom; dialogue triggers and boss arenas only start listening 1.3 s after a room loads (otherwise a dialogue that pauses the game froze the room's fade-in on black); arenas start 270 px into the lair.
- **Android:** 2D light arrays are capped at 8 (`rendering/limits/opengl/max_renderable_lights`). Phones default to "lite" effects (no animated background or darkness, `Settings.lite()`).
- **Plugin patch:** `addons/MetroidvaniaDeveloperSystem/plugin.gd` skips its editor setup in headless runs; it used to rewrite project.godot on every import and loop the web preview build.

## Verification
- `tools/debug/check_rooms.gd`: MDS physics checks on all 36 rooms (gates open, objects on ground).
- `tools/debug/gate_tests.gd <0-6> [without]`: each level's gate is played with simulated input; all 7 pass with the ability and block without it.
- `tools/debug/boss_tests.gd <0-6>`: each fight starts, the demon wears its skin, its defeat opens the lantern gate, and the drop leads to the next level (or Dawn).
- `tools/debug/ending_test.gd`: Dawn → Pip's last words → ending scene.
- Web build played in the browser (title, intro, Pip dialogue with portraits, lair); Android debug APK run on an emulator (title, intro, game, touch controls).
- Test URL: `?room=<Room_Id>&abilities=all&fresh=1&fps=1&touch=1`.
