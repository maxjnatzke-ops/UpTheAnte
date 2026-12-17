# Up the Ante — Development Update

This update is based on the current game brief and the supplied Godot 4.7 project.

## Audio wiring

- Menu hover: `Audio/menu_hover.wav` through `MenuHoverPlayer`.
- Menu selection: `Audio/menu_select.wav` through the menu manager.
- Menu back: `Audio/menu_back.wav` through the menu manager and Escape/back navigation.
- Pistol fire: `Audio/pistol_arcade_shot.wav` through `ShotAudio`.
- Reload: `Audio/reload_mechanical.wav` through `ReloadAudio`.
- Footsteps: alternates `Audio/footstep_1.wav` and `Audio/footstep_2.wav` while walking/sprinting on the ground.
- Arcana pickup: `Audio/card_pickup.wav` when collecting a card.
- Casino ambience: `Audio/casino_ambience_loop.wav`, routed to the Music bus and configured to loop.

The project creates Music and SFX audio buses before gameplay nodes initialize. The existing Master, Music, and SFX sliders control those buses.

## Playable systems added

### Ante prototype
- Press **T** during gameplay to raise the Ante.
- Each increase raises the target score reward multiplier.
- An Ante difficulty multiplier is exposed for future enemy/encounter scaling.
- The current test facility does not yet have enemy encounters, so the difficulty multiplier is a hook and does not currently spawn or strengthen enemies.

### Passive Arcana prototype
- Three passive cards are available in the main hub: Strength, The Chariot, and Wheel Of Fortune.
- Duplicate pickups stack levels on the same card.
- Strength: +15% projectile damage per level.
- The Chariot: +8% movement speed per level.
- Wheel Of Fortune: +10% score bonus per level.
- Passive cards are unlimited; this prototype does not yet include the two consumable slots or card selection/reward screen.

### Score and saved record
- Destroying a target awards 100 points before combo/Ante/card multipliers.
- Hits within 3 seconds build a combo, up to x5.
- Best score is saved to `user://up_the_ante_progress.cfg`.

## Current controls
- WASD: move
- Shift: sprint
- Space: jump / wall jump
- Ctrl: slide
- Mouse: look
- Left mouse: fire
- Right mouse: aim
- R: reload
- V: first / third person; [ and ]: camera distance
- F: start the floor on the Gaming Floor, north of spawn (3 waves + Pit Boss)
- 1 / 2 or mouse wheel: switch weapon
- Tab: card inventory (hover for stats)
- Q: dash (1.25 s cooldown)
- T: raise the Ante\n- B: open the House Exchange between encounters
- Escape: pause / return

## Important next systems
1. Enemy types and encounter rounds so Ante can affect real danger.
2. Two-weapon inventory and weapon switching.
3. Consumable Arcana slots and activation inputs.
4. Reward rooms, card selection, and floor transitions.
5. Bosses and permanent unlocks beyond the saved high score.

## Testing note
This environment did not have the Godot editor/runtime available, so the project has not been launched here. Open the project in Godot 4.7 and run the main scene to test the new audio and gameplay hooks.

## New gameplay additions (v12)

### Bouncer enemy
- Added a fast melee enemy to the first two encounter rooms and the randomized middle-room pool.
- Bouncers have more health than basic security and rush the player at close range.

### Jackpot streaks
- Every eighth elimination in one uninterrupted combo triggers a JACKPOT.
- A jackpot awards 5 permanent House Chips, adds 500 x current Ante score, and restores 5 player health.
- The combo timer still expires after 3 seconds without an elimination.

### House Chips
- Added a persistent House Chips balance to the run HUD and save file.
- Choosing HOUSE CREDIT in a reward room grants 8 chips.
- Clearing the full floor grants 15 chips.
- Existing save files remain compatible; new values default to zero.

### Ante danger scaling
- Ante continues to increase enemy health and now also scales enemy attack damage.

## v12 testing checklist
1. Open the project in Godot 4.7 and run the main scene.
2. Travel to the Gaming Floor and press F.
3. Confirm Bouncers spawn in early rooms and pursue the player quickly.
4. Defeat eight enemies before the 3-second combo timer expires; confirm the jackpot banner, score bonus, health restoration, and 5-chip payout.
5. Choose HOUSE CREDIT in a reward room and confirm the HUD balance increases by 8.
6. Clear the floor and confirm the 15-chip clear reward.
7. Close and reopen the game; confirm House Chips persist.
8. Raise the Ante and compare enemy health and attack damage.

The Godot runtime is not available in the editing environment, so these changes have been inspected but not launched or runtime-tested here.


## v13 — House Exchange, HUD polish, and animation pass

### The House Exchange
- Press **B** while not in an active encounter to open the permanent upgrade shop.
- House Chips can be spent on four persistent upgrades:
  - **Loaded Chamber:** +8% weapon damage per level (5 levels).
  - **Quickdraw Mechanism:** 8% faster reloads per level (5 levels).
  - **Deep Pockets:** +2 rounds per magazine per level (4 levels).
  - **Endless House:** +12 reserve rounds per weapon per level (5 levels).
- Upgrade levels and chip spending are stored in the existing `user://up_the_ante_progress.cfg` save file.
- Upgrade prices rise with each purchase. Purchases apply to the current weapon immediately and to both weapons thereafter.

### HUD and feedback
- Restyled the run panel with a dark casino plaque, gold trim, clearer score/Ante/chip hierarchy, and shop hint.
- The weapon readout now has stronger typography, weapon identity, ammo values, and reload state.
- Poker-chip health now animates between health values and pulses on changes.
- Jackpot announcements scale in and fade away.

### Animation pass
- Weapons now kick and settle with per-shot rotation recoil.
- Weapon swaps dip and snap back into position.
- Reloading lowers and tilts the weapon before returning it to the ready position.
- A subtle first-person weapon bob responds to WASD movement.
- Enemies briefly squash on hit and shrink/tilt away on defeat; their collision is disabled during the defeat animation.

### v13 testing checklist
1. Open the project in Godot 4.7 and run the main scene.
2. In the lobby, press **B** and verify the House Exchange opens, displays the saved balance, and can be closed with its return button.
3. Buy one level of each upgrade and verify the balance decreases by the displayed price.
4. Switch between revolver and shotgun; verify damage/reload/magazine upgrades apply to both.
5. Close and reopen the project; verify House Chips and upgrade levels persist.
6. Start an encounter and verify the shop cannot be opened while a floor is active.
7. Confirm weapon firing, reload, and swap animations; verify they do not prevent firing or switching.
8. Damage and defeat enemies; verify hit reactions and defeat animations play.
9. Confirm the poker-chip health display animates when damaged and healed.

**Runtime note:** The editing environment does not contain the Godot executable, so the project could be inspected and statically checked here but not launched in-engine. Run the checklist in Godot 4.7 before publishing the build.


## Arcana Expansion — v14 development candidate

### Collection and inventory
- The Arcana archive now lists passive cards in a 3D card shelf with rarity-colored borders, stack counts, hover inspection, and a persistent on-screen two-slot consumable quickbar.
- Tab opens/closes the inventory. Z and X activate consumables in slots one and two.
- Passive cards stack by level for the current run. Consumables are single-use and occupy one of two quick slots.
- The room reward draft now presents three randomly selected Arcana cards with rarity, type, description, unique card artwork, staggered entrance animation, and hover feedback.
- Card pickups and consumable use trigger a rarity-colored acquisition toast.

### Arcana roster
- **Common:** Strength, The Chariot, Wheel of Fortune, Insurance Policy (consumable).
- **Rare:** Quickdraw, Ace Up the Sleeve, Blood Pact, House Tonic (consumable).
- **Epic:** Dead Man's Hand, Golden Touch, Loaded Round (consumable).
- **Legendary:** High Roller.
- Strength + The Chariot unlock **The House's Favor**, adding 5% score bonus.
- Quickdraw reduces reload time; Ace Up the Sleeve grants House Chips every 12 eliminations; Blood Pact restores health every 6 eliminations.
- House Tonic restores 20 health chips; Loaded Round doubles weapon damage for 12 seconds; Insurance Policy grants 12 House Chips.
- Golden Touch improves score and increases the full-floor House Chip payout. High Roller increases damage and movement speed.

### Compatibility and limitations
- Existing v13.1 save data remains compatible. Arcana ownership remains run-scoped, matching the original passive-card design; permanent House Exchange upgrades and House Chips remain saved separately.
- The three original Tarot faces remain intact. Nine new original casino-noir illustrations are included under `Textures/Arcana/`, one for each new card, and are used in 3D pickups, the inventory shelf, and reward choices.
- Godot 4.7 runtime validation has not been performed in this environment. Open the project in Godot 4.7.2 and run the checklist below before treating this as a release.

### v14 Arcana test checklist
1. Open the project and confirm there are no script parse errors.
2. Start a floor and clear a room; verify three distinct Arcana reward choices appear.
3. Choose each passive card and verify it appears in the Tab archive and the hand display.
4. Collect Strength and The Chariot; confirm the synergy bonus affects score.
5. Test Quickdraw reload timing, Ace Up the Sleeve chip payouts, and Blood Pact healing thresholds.
6. Collect House Tonic and Loaded Round; activate them with Z/X and verify the effect and slot clears.
7. Collect Insurance Policy; activate it and verify 12 House Chips are awarded.
8. Fill both consumable slots; confirm subsequent reward choices do not offer another consumable.
9. Confirm the original House Exchange, weapon switching, shooting, movement, and floor progression still work.


## v15 — fixes on top of the Part 1 artwork build
- The House Exchange now closes with B or Escape (it could not before; paused keys were never received).
- Run panel sits below the reward screen and inventory; the exchange has its own top layer.
- Bouncer has its own outfit instead of the Pit Boss costume.
- Floating damage numbers, gold on critical hits.
- Verified by running in Godot 4.7 (headless logic test + screenshots). Part 2 (per-card abilities) is not started.


## v16 — replaceable card art
- All card pictures load through `card_art.gd`. See `Cards/README_ART.md` for folders, filenames and sizes.
- Art can be replaced from the project (`res://Cards/<family>/<id>.png`) or, on a finished build, from `user://cards/<family>/` with no code changes. F6 reloads art in game.
- Missing art shows a generated placeholder in the rarity colour instead of crashing.
- Folders for the sports, playing and trading families exist but those families have no cards yet.
- Reward cards now wrap their text so they fit narrow windows.


## v17 — public-domain tarot art, renamed cards, new HUD
- The nine AI-generated card images are gone. Every card now uses a 1909 Rider-Waite-Smith scan (public domain), and card ids/names changed to match the art:
  strength, the_chariot, wheel_of_fortune (unchanged effects), the_magician (was Quickdraw), the_empress (Ace Up the Sleeve),
  the_devil (Blood Pact), death (Dead Man's Hand), the_sun (Golden Touch), the_world (High Roller),
  temperance (House Tonic), the_tower (Loaded Round), justice (Insurance Policy). Effects are unchanged.
- Art lives in `Cards/tarot/<id>`; see `Cards/README_ART.md`.
- HUD: dark plates with gold trim, large comma-formatted score, Ante badge, combo timer bar, house-chip counter, rarity-framed card hand, framed ammo and banner.


## v18 — Combat audio and visual feedback pass

### New original sound effects
- Added a small set of original synthesized WAV effects under `Audio/`:
  - Distinct revolver and shotgun firing sounds.
  - Dry-fire click when the magazine is empty.
  - Mechanical reload start and reload-finished confirmation.
  - Standard and critical hit confirmations.
  - Jackpot stinger.
  - Dash and slide movement sounds.
  - Arcana card acquisition chime.
- Added `audio_feedback.gd`, a lightweight one-shot sound player that allows effects to overlap instead of cutting each other off.
- Connected effects to weapon fire, empty magazines, reloads, hit markers, player damage, dash, slide, card pickup, and jackpots.
- Existing music, casino ambience, footsteps, menu audio, and volume sliders are preserved.

### Visual feedback
- Increased muzzle flash brightness and size, with a quick scale animation.
- Added a short burst of emissive impact sparks when projectiles hit surfaces or enemies.
- Critical hits use a warm gold spark color and a distinct higher-pitched confirmation.
- Dash adds a brief cool-colored screen flash.
- Jackpot adds a brief gold screen flash in addition to the existing animated banner.

### v18 test checklist
1. Run the project in Godot 4.7 and check the Output panel for script/resource errors.
2. Fire the revolver and shotgun; confirm they sound different and the muzzle flash is visible.
3. Empty a magazine and fire; confirm the dry-fire click.
4. Reload; confirm the mechanical reload and completion chime.
5. Hit a target normally and in its weak point; confirm different hit sounds and impact spark colors.
6. Dash and slide; confirm their movement sounds and dash flash.
7. Collect an Arcana card and trigger a Jackpot; confirm the new audio and gold feedback.
8. Adjust SFX and Music sliders; confirm the new sounds follow the SFX volume control and ambience follows Music.

**Validation note:** The editing environment did not include a Godot executable. The archive and resource paths were checked, but the project still needs to be opened and tested in Godot 4.7 before release.
