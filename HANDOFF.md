# DARKSOLES — Developer Handoff

Updated **2026-12-25**. The latest Android build is **0.0.10** at `dd7c3d8`. Working-tree changes after that commit require a new export to reach phones. **Update this document only when the owner explicitly asks.** The roadmap records ideas and priorities, not authorization to implement them.

## Start here

- Open `project.godot` in **Godot 4.8 stable** (`gl_compatibility` / Compatibility renderer).
  - Windows console binary: `C:\Godot\Versions\4.8\Godot_v4.8-stable_win64_console.exe`
  - Configured entry scene: `game/scenes/main.tscn`
- **Mobile-first portrait game:** `540 × 1170` design resolution, `canvas_items` stretch, `pointing/emulate_mouse_from_touch=false`.
- Always check scene Inspector overrides in `main.tscn` and `player.tscn` before changing script defaults (e.g., `main.tscn` overrides `enemy_encounter_range = 0.45` and `true_psx_scale = 0.6`).
- **Title screen** displays a `"THIS IS A DEVELOPMENT BUILD"` warning. Beating the Layer 3 boss (**Fate Spinner**) transitions to the `"END OF DEV BUILD"` screen (`state == "dev_end"`).
- Commit changes locally on `main`. Push, export and install only when requested. Keep `.godot/`, `builds/`, signing credentials and test captures out of commits. The Android preset is tracked. Preserve the owner's scene transforms and remove temporary screenshots after testing.

## Starting a run

- `game/gameplay/run.gd` → `request_run()` handles title fade, weapon table, bucket cinematic, black hold, then the Gaol. It suspends the world viewport during preparation. The scene flags are `use_weapon_table` and `use_bucket_cutscene`.
- Edit `game/preparation/weapon_table.tscn` directly. The six weapons live under `Items`. The closed Tome is a centered static mesh (`closed_tome.res`), separate from its equipped animations. Picking uses mesh bounds with minimum tap sizes and resolves overlaps by proximity to the ray. There is no separate Tome collision node.
- All six are unlocked for testing. Turning off `all_weapons_unlocked` leaves the sword and lid. Tapping another weapon switches previews without clearing confirmed choices. Descend warns about unused slots. The table emits `departed` with hands, slots and bindings. Index 0 is right, 1 is left. In standalone preview the table resets after the fade.
- `Helmet/Bucket` supplies the resting pose. `Eye/BucketGrip` sets the pickup target for `_depart()`. The separate `bucket_cutscene.tscn` uses `art/models/john.glb`, synchronizes Monk_PutOnBucket with the bucket-only tracks of Bucket_PutOnBucket, and times cloth and impact cues to the animation.
- Both preparation and in-run pickups instance `game/ui/slot_picker.tscn`. Select action then slot, or slot then action. Confirm appears after a valid assignment. Retained actions carry cooldowns with them. **Keep the full-rect initialization in slot_picker.gd**. In 0.0.9 the exported picker was 0 × 0 and drew the buttons above the screen after hand selection.

---

## Core loop, layers & transitions

- **`game/gameplay/run.gd`** manages run state, movement, encounters, damage, Dregs currency, pickups, merchants, boss rewards, dialogue, layer cards, transitions, dev commands, and HUD refresh. Best steps persist in `user://descent.cfg`.
- **`game/world/dungeon.gd`** & **`game/world/corridor.gd`** stream procedural corridor tiles ahead of the player.
- Every layer starts with a **3-second full-screen title card** (just the layer name; movement pauses during it).

| Layer | Title Card | Environment & Door Style | Exit Transition |
|---|---|---|---|
| 0 | **THE GAOL** | Dark stone dungeon cells & halls (wooden/iron doors, no portcullises) | Long descending stairway |
| 1 | **THE SUMP** | Sewers, slanted sewage channels, portcullis doors only | Drains into river mouth/bridges leading to Underwood |
| 2 | **THE UNDERWOOD** | Flat underground dark-fantasy forest with curved/straight dirt trail & cave-moss star ceiling | Sinkhole pit opens on boss tile (jump in) |
| 3 | **THE UNDERGLOOM** | Underground mushroom forest (towering varied-scale mushrooms, floor fog, cave-moss star ceiling) | Boss defeat triggers **END OF DEV BUILD** |

- **Post-boss respite (`boss_reward`):** Choose between **Body** (ATK / HP / SPD), **Fortune** (Charm / Luck), or **Rest** (Full HP).
- **Movement & combat:** Auto-forward along corridor; tap left/center/right at junctions. Enemy windups use timing rings.
  - **Hold-to-block Shield:** Raising the shield holds indefinitely; cooldown starts on release or when absorbing a hit.
  - **Quick-duck:** Swipe left/right/down (touch) or `A`/`D`/`S` / Arrow keys (keyboard) to dodge fast unblockables with a tight timing window.
  - **Arm loss:** At `hp <= arm_loss_health` (default `2`), the player loses their left arm and left-hand actions until restoring it with an **Iron Prosthetic** from a merchant or chest.
  - **Talk:** Replaces combat slots with **Plead / Reason / Threaten**. One attempt per foe; sparing fades the foe out, failing provokes a 3-hit heavy flurry.
  - **Merchants:** Use **Dregs** currency (icon: `Dust.png`) to buy supplies, stats, weapons, or Prosthetic arm. Threatening turns them hostile (except **Little Belle**, who flees).

---

## Current enemy roster (`game/world/dungeon.gd`)

- **Global rare spawn (all layers):** **Jewel Beast** (`beast`, 4 HP, drops Dregs per hit; `1.8%` chance, capped at `2` per run, min 30 tiles apart).
- **`enemy_type` checks:** `is_undead()` and `is_beast()` helper methods were removed — `run.gd` checks `enemy_type` directly:
  - `Banish` (Stick Cross): oneshots `undead` (heavy damage + stun on undead bosses).
  - `Fireball` + **BURNING** DoT (Dusty Tome): **2× damage** to `beast` enemies.

| Layer | Common Pool | Chest Ambush | Merchant (Hostile) | Boss |
|---|---|---|---|---|
| **0 — THE GAOL** | Skeleton, Slime, Wraith, Bandit, Spider (2 variants), Undead | Bloody Bone | The Prophet (`prophet_enemy`) | **Bone Golem** (2 phases) |
| **1 — THE SUMP** | Sewer Roach, Sump Ghoul *(green via `hue_shift = 1.35`)*, Lizardman, Sump Crawler *(+Swamp Worm)*, Foaming Mold *(Flux)*, Mire Toad *(+Storm Seeker)*, Sewer Crab *(Coral Crab / Tide Bringer)*, Shrieker *(`ooze`)*, Sump Crocodile *(Sobec)*, Hect Eye *(`ooze`)*, Foot Stealer, Hippopotamus | Atlantis | The Sump Friar (`sump_merchant_enemy` / Magician Red) | **The Plague** (Phase 2: 3 side-by-side **Larva**) |
| **2 — THE UNDERWOOD** | Mandragora *(most common, weight `32`, 2 variants)*, Abyss Worm Green, Basilisk, Black Goat A, Blue Flicker Green, Chimera, Constrictor, Giant Hornet, Hydra, Treant *(rarer, weight `6`, `beast`)* | Constrictor | The Elder Tree (`forest_merchant_enemy`) | **Yggdrasil** (48 HP, periodically summons **Strangler Vines**) |
| **3 — THE UNDERGLOOM** | Fungi *(most common, weight `34`, varied scales/hues)*, Abyss Worm Purple, Blue Flicker, Blue Salamander, Doom Egg *(transforms into Doom Lotus)*, Gas Cloud *(`ooze`)*, Spore Roper, Poison Giant *(weight `12`)* | Spore Roper | Little Belle *(flees if threatened)* | **Fate Spinner** (42 HP — Prophet tie-in; ends dev build) |

- **Unused legacy scenes still in `game/enemies/`** (not in any active pool): `arch_demon`, `black_death`, `dire_wolf`, `frayed_one`, `fungus_folk`, `giant_maggot`, `grove_hag`, `rot_millipede`, `scarecrow`, `strangler_vine` *(standalone; Yggdrasil spawns inline)*, `wood_golem`.
- **`burn_fx.tscn` loading:** `enemy.gd` lazy-loads `res://game/enemies/burn_fx.tscn` via `ResourceLoader.exists()` + `load()` (never hard-`preload()`).

---

## Weapons, VFX & combat feel

- **6 implemented weapons** in `run.gd` (`WEAPONS` dict), 2 hands, **3 action slots**:
  - **Broken Sword** (`sword`): `Slash`, `Sword Parry`
  - **Bucket Lid** (`shield`): `Shield` (hold), `Shield Bash`, `Shield Parry`
  - **Dusty Tome** (`tome`): `Fireball` (launches from whichever hand holds the Tome via `weapons.cast_origin(projectile_hand, cam)` + applies **BURNING** DoT), `Mend`
  - **Stick Cross** (`cross`): `Banish`, `Prayer` (incremental HoT)
  - **Crossbow** (`crossbow`) fires a modeled bolt. Fire and Heavy Bolt share a cooldown tied to reload. Heavy Bolt stuns.
  - **Heavy Branch** (`branch`) takes both hands, alternates swing sides and has Swing, Crush and holdable Brace. Losing the left arm multiplies its cooldowns by 1.6. Prosthetic left-hand actions normally use a 1.45 multiplier.
- **Imbuing** sacrifices a Tome (Flaming), Cross (Holy) or Branch (Heavy) when offered. Apply once per weapon. Red, gold and dark blue action frames indicate the effect. Check `weapon_hit()`, `hand_hit()` and `set_imbuement()` for burns, undead bonuses, stuns, defensive hits and matching-weapon bonuses. Chests can also offer Worn Wraps or a missing-arm replacement.
- **Fireball & BURNING VFX:** Uses `ElementalMagicFXFree` shaders (`art/ElementalMagicFXFree/assets/BinbunVFX_Vol2/ElementalMagicFX/shader/` — `area_glow.gdshader` includes a `pow(max(gradient, 0.0), 3.0)` GLES3 safety fix). Runtime `FastNoiseLite` was replaced with a pre-baked 64×64 seamless PNG at `game/rendering/vfx_fire_noise.png`. `art/retro_magic_fx_free` has been deleted.
- **Weapon preview:** `game/ui/weapon_preview.gd` renders the rotating pickup mesh inside a `SubViewport` synced to the main 3D viewport scale, bilinear filter, and ink-outline mode.
- **Hit feel:** Screen shake on hits/fireball/weak-to-fire, hit-stop support, and burning scorch glow (`burn_amount` in `illustration_body.gdshaderinc`) + `"  ·  BURNING"` on boss HP bars.

---

## Rendering, UI & performance

- **Visual modes** (in Pause menu):
  - **TRUE PSX** *(default)*: downscaled `SubViewport` (`true_psx_scale = 0.65` default, `0.6` override in `main.tscn`) + dither.
  - **PSX**: full-res viewport with post-process PSX dither.
  - **OFF**: Dark Fantasy without PSX dither.
  - **Bilinear: ON/OFF** *(default ON)*: independent toggle applying linear vs nearest filtering across dungeon, sprites, weapons, and `WeaponPreview`.
- **Hand-inked HUD** (`game/ui/`):
  - `hand_frame.gd` (`@tool`): scalable 9-slice frame using linear-filtered white ink borders (`Frame_05.png` on combat `Slot1..3`, `Frame_03.png` on other buttons, boss bar, and `ItemMenu`).
  - `action_icon.gd`: white icons from `art/icons/CoMiGoFantasyIcons/PNG_White/`:
    - `Slash`/`Sword`: `Sword-1.png`
    - `Sword Parry`/`Parry`: `Skill_20.png`
    - `Shield`: `Buckler.png`
    - `Shield Bash`: `Skill_30.png`
    - `Shield Parry`: `Skill_23.png`
    - `Fireball`: `Flame.png`
    - `Mend`: `Skill_16.png`
    - `Banish`: `Skill_25.png`
    - `Prayer`: `Skill_04.png`
    - `Plead`/`Reason`/`Threaten`: `Hand.png` / `Eye_Open.png` / `Skull.png`
    - Fallback: `Sparkles.png`
  - HUD accents: `Dust.png` for Dregs, `Boots_02.png` for steps counter.
- **Stutter & chunk-loading optimizations** (commit `414c632`):
  - `_boot_warmup_and_fade()` warms `Fireball` (`warmup()`) and a temporary `burn_fx` behind the black boot overlay for 2 process frames so shaders/particles compile before gameplay.
  - Junction turns and walking use `generate(1)` (no more 4-tile spike on turn commit), and discarded branch tiles drip-free 1/frame via `_free_queue`.
  - `PsxMaterial.merge_static_meshes()` batches static tile meshes; `dungeon.gd` now also keeps a **merged straight-hall chunk pool** (`_hall_pool`, warm target `6`, max `8`), warmed 1/frame during each layer's 3-second title card via `warm_hall_pool_step()`, and flushed on layer changes.
- **Dev commands** (`dev_hotkeys_enabled = true` on `run.gd`):
  - The pause panel includes layer warps, boss, merchant, reward, boost, god mode and an Add Item menu including Worn Wraps and Iron Prosthetic. Gate the panel and hotkeys before publisher distribution.

  - **Keyboard hotkeys:** `F1`–`F4` layers, `F5` Boss, `F6` Merchant, `F7` Boss Reward, `F8` Boost (+HP/arm/+20 Dregs), `F9`–`F12` item offers (Sword/Shield/Tome/Cross), `G` Godmode toggle.

---

## Sound and mobile performance

- `game/audio/game_audio.gd` handles nine tracks across two playback decks, contextual impacts, NPC barks and enemy voices. Silent transitions release the streams. Avoid caching every track for the entire run.
- The movement code calls `_current_step_surface` only when a step is due. The Sump uses each corridor tile's `step_surface` to distinguish wet channels from stone. Check both straight and branching tiles after generation changes.
- The table is freed a frame before loading the cinematic. Keep that separation to avoid overlapping the two scenes in memory.

## Android export & known gotchas

- **0.0.10** is a signed arm64 debug APK, code **6**, package `com.example.darksoles`, about 87.9 MB at `builds/darksoles_dev_0.0.10.apk`. Certificate matches 0.0.9. No physical-device confirmation of the 0.0.10 fix yet.
- **Tracked** `export_presets.cfg` uses `export_filter="resources"` with an explicit list. Check dynamically loaded resources, version code, name and output filename on each build.

  - **Critical:** Whenever you add a new `.gd`, `.tscn`, `.gdshader`, texture, or icon referenced by `game/`, **add it to `export_presets.cfg`** (or re-sync in the editor) and **reload/reopen the project** before exporting so an open Export dialog doesn't overwrite `export_presets.cfg` with an older in-memory list.
  - Previous missing-file symptoms: black screen (missing shaders/assets) or freezing right before enemies (missing `burn_fx.tscn` hard-preloaded by `enemy.gd`).
- The mushroom texture case warning comes from unused FBX dependencies. The APK includes the albedo used by Mushroom_Glow. Recheck casing if switching assets.
- Fixed-FPS headless exits can report audio streams in use. Repeat in real time with a short shutdown delay before diagnosing a leak.
- Test exported resources as well as editor scenes. In 0.0.10 simulated touches passed all 11 legal table hand choices, slot assignment and confirmation, plus the in-dungeon picker. Check on Android again before sharing. A desktop headless run also exercised title, table departure, bucket animation and Gaol entry with crossbow and shield.

---

## Verification commands

```powershell
# Script check
& "C:\Godot\Versions\4.8\Godot_v4.8-stable_win64_console.exe" --headless --path . --check-only --script res://game/gameplay/run.gd
# Smoke test
& "C:\Godot\Versions\4.8\Godot_v4.8-stable_win64_console.exe" --headless --path . --quit-after 6
```

---

## Pre-pitch roadmap

| Area | Implemented | Remaining |
| --- | --- | --- |
| Opening | Candlelit table, hand and slot choice, bucket pickup, animated helmet sequence, Gaol entry | Skip control, unlock rules and narrative hook |
| NPCs | Merchants, hostile outcomes, combat negotiation and nonverbal voices | Random non-merchant encounters, run-scoped quests and cross-layer consequences |
| Weapons | Tome animations, modeled Crossbow, two-handed Heavy Branch in place of Cudgel, imbuements | Spiked Caestus concept, fast attacks with improvised nail-studded wraps |
| Balance | Individual boss adjustments, weaknesses, prosthetic recovery and branch penalty | First 10–15 minutes in Gaol and Sump, then four-layer time-to-kill, economy and arm-loss survival |
| Pitch build | Signed Android updates, rendering and audio optimizations | Gate dev controls, test performance and stability on phones, review publisher-facing screens and prepare pitch materials |

Suggested next discussion, in order of priority. These are proposals.

1. Frame the opening and existing death screen around “Seek me. At the bottom of the world.”
2. Add four to six varied NPC encounters. Consider a Sump Plague Doctor, a risky trade and a Gaol-to-Sump request. Connect the Prophet and Fate Spinner through clues.
3. Decide how weapons unlock permanently, then consider the Caestus.
4. Playtest the first two layers before tuning all four. Verify the publisher build on real hardware.

## Recent Git checkpoints

- `dd7c3d8` — Fix offscreen action picker in 0.0.10.
- `9c35956` — Bound music memory and defer surface lookups in 0.0.9.
- `b013339` — Use the modeled crossbow bolt.
- `043187e` and `38265f2` — Surface footsteps and dynamic music.
- `4bc3e5b`, `df9d06c` and `17802a3` — Helmet cinematic, sound cues and transition timing.
- `39f710e` and `e58685c` — Loadout, imbuement, chest loot and table.
