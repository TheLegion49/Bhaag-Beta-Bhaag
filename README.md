# Bhaag Beta Bhaag 0.5.0

A portrait street runner for Godot 4.8. Chintu has a report card to hide, Mummy has a belan, and the only way out is through the bazaar.

[Watch the 28-second UI walkthrough](docs/preview.mp4) · [Artist guide](overrides/README.md)

<p>
  <img src="docs/bazaar.png" width="31%" alt="The 3D bazaar with Chintu and Mummy">
  <img src="docs/wardrobe.png" width="31%" alt="Preview an outfit">
  <img src="docs/rides.png" width="31%" alt="Customise an auto">
</p>
<p>
  <img src="docs/map.png" width="31%" alt="Story route">
  <img src="docs/badges.png" width="31%" alt="Trophy Room">
  <img src="docs/chase.png" width="31%" alt="Chase HUD">
</p>

The silent walkthrough and screenshots use sample progress. Open `project.godot` with Godot 4.8, let it import and press F5 to play this version. The previous release binaries predate this interface. Progress stays on the device. There are no in-app payments, online accounts or ads.

## Around the menus

Tap **Bhaag!** for Endless or tap Chintu to see his reaction. The speaker toggles sound. The question mark opens controls and the power-up guide.

- **Story** follows the route to Nani's house. Each stop shows distance, level name and three goals. Earn stars for finishing, finding a secret and avoiding unprotected hits.
- **Runners** previews all four looks. Tap a shirt or swipe to browse. Flip the model or hold and drag to turn it. Buy and Wear use only in-game coins or unlocks.
- **Rides** previews the auto and kite. Each keeps its own colour. Marine Drive and Rose Lassi are free. Three shortcuts unlock Blue Lightning and six full coin trails unlock Diwali Night. Apply a paint to use it when you pick up that ride.
- **Badges** opens 12 achievements. Tap one to see progress. The high-score counter jumps to the ten stats. Previous profiles keep existing records. Newly tracked totals start with runs finished on this version.
- **Mohalla** lets you spend earned coins on a garden, chai stall and party lights. Your purchases appear in the preview, the 3D square and the streets.
- **Daily** tracks three goals and lets you claim pocket money.
- The chase HUD tracks the next distance marker or finish line, powers, rides, escape progress and Golgappa Fury. Pause to change hints. New badges link directly from the results screen.

## First run

Press Space or tap Bhaag. Tap the intro or press Space to skip. Swipe with one finger, drag with a mouse or use the keyboard.

| Move | Keyboard | Swipe |
| --- | --- | --- |
| Change lane, even in the air | Left / Right or A / D | Sideways |
| Jump potholes and low displays | Up, W or Space | Up |
| Duck under awnings or cancel a jump | Down or S | Down |
| Pause | P or Esc | Tap pause |
| Retry after a catch | Space | Tap Bhaag again |

Story 1 starts with potholes at 24 m, then awnings at 48 m. Follow the open lane through traffic and take the right-hand SHOP lane at 96 m to visit Kite House. You can also stay in the street. The camera turns automatically. Follow gold arcs for jumps and low coins for slides. Early runs and Story 1 have timing hints. Turn them on for all runs in Help.

Mummy follows your route, including the shop. Stumbling slows you briefly. Survive eight seconds or clear two skill moves to regain your lead. A second stumble during the chase ends your attempt after a brief grace period. Vehicles, deep trenches and solid stalls end an unprotected run immediately. Shallow puddles only splash. Watch for traffic coming towards you, pulling away, crossing at signals or merging. Some vehicles are parked.

## Secrets and scoring

- Take a shop shortcut, jump the low counters, slide under the hanging displays and look for the purple secret near the back door. The store gives you a short speed advantage. Bank three secrets across finished attempts to unlock Sharma Jr. in Runners.
- Clear real obstacles and dodge vehicles to build a combo. Six qualifying moves charge Golgappa Fury. During Fury or an auto ride, hit breakable props for bonus points. On the kite, follow airborne coins by changing lanes.
- The six standard pickups stack. M attracts coins, S absorbs a hit, J improves your jump, >> triggers Fury, 2X doubles points earned while active and N gives Nani's protection.
- Endless shows your previous distance as a roadside marker. Story records completion, secret and clean-run goals separately. Finish, find a shop secret and take no unprotected hits for 3/3. Marks persist across successful replays.
- Use earned coins in Mohalla and Runners. Daily counts distance, coins and cleared hurdles. Complete a run to bank progress.
- Sound effects are included. Voice lines are text until recordings are supplied. Vehicles, costumes, routes and scenery use temporary graphics.

## Project

Open project.godot in Godot 4.8 standard, allow imports to complete and press F5. See overrides/README.md for the optional art and voice interfaces. The original Blender source generator is models.py. Re-running it overwrites both baseline GLBs. Use overrides for new work.

- streets.gd handles road geometry, shop entry and the chase history. route.gd owns deterministic story encounters. game.gd handles inputs, physics, scoring, powers, profiles and chase state.
- playfield.gd manages replacement scenes and transient effects. art.gd supplies the placeholder street and obstacle meshes. hud.gd handles menu actions. ui/bazaar.gd builds the square, ui/garage.gd manages ride meshes and paint, ui/journal.gd draws the journal pages and ui/chase.gd draws the run and results. ui/paint.gd and ui/enamel.gd share drawing and mesh caching.
- The Windows save is at %APPDATA%/Godot/app_userdata/Bhaag Beta Bhaag/colony.cfg. Saves are device-local. Earlier profiles still load. A checksum now detects incomplete writes. The game tries a staged file and then colony.cfg.bak if the primary save fails to load. A backup can be one save behind.
- For a fresh checkout run godot --headless --import then godot --headless --script res://test_runner.gd -- --demo. This writes a separate test profile. The route pilot reads the planned rows and checks physical reachability. It does not measure human reaction time or phone performance.
- Install Godot 4.8 export templates and create ../v0.5.0 relative to the project directory. The Windows preset embeds its data. The Android debug preset uses JDK 17 and the Android SDK. Private keys are excluded. Different signing keys may require uninstalling the old APK, which can remove local progress.
- Append --slow after --demo to repeat the chase pilot at 15 and 20 simulation steps per second. Use test_regressions.gd in place of test_runner.gd to check input, collision, reward and save boundaries, or test_routes.gd to validate 1,000 generated routes.
- Run godot --script res://test_ui.gd -- --demo to check rendered UI actions with a separate test profile. This needs a display and a graphics device.
- The title, illustrated cover, icon atlas and story map are original generated UI artwork in ui/. The 3D runner, vehicles, streets and wardrobe previews still use the playable prototype models.
- kit.res contains the full-detail baseline roads, props, interiors and animated body parts. It ships with the source. If you edit art.gd or replace the original GLBs, import the project first, then run godot --script res://bake.gd with a rendering device to rebuild it. Normal scene overrides need no bake.
- Run godot --resolution 432x768 --disable-vsync --script res://benchmark.gd -- --demo to measure a fixed chase with one simulation tick per rendered frame. Append --stress to run three simulation ticks per frame over the same distance. Timings depend on hardware and background activity.
- Notices.txt contains engine and third-party notices. Bungee and Nunito include their SIL Open Font License files.
