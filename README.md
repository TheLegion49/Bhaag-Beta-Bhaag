# Bhaag Beta Bhaag 0.2

Double-click Bhaag Beta Bhaag.exe on Windows. No separate engine installation is required to play. The APK is a developer-signed Android test build for ARM phones. There are no purchases, online accounts, ads or network services. Keep a copy of your old save before testing if you want to roll back. Both versions use the same local profile.

## First run

Press Space or tap Bhaag. Tap the intro or press Space to skip. Swipe with one finger, drag with a mouse or use the keyboard.

| Move | Keyboard | Swipe |
| --- | --- | --- |
| Change lane, even in the air | Left / Right or A / D | Sideways |
| Jump over the red barriers | Up, W or Space | Up |
| Duck under laundry or cancel a jump | Down or S | Down |
| Pause | P or Esc | Tap pause |
| Retry after a catch | Space | Tap Bhaag again |

Look for a gold arc before a jump and low coins before a slide. Wait for the green NOW prompt. A slightly early input is queued. Mummy can cut ahead. Dodge the side she blocks. If you stumble, survive eight seconds or clear two skill moves to shake her off. A second hit after the brief grace period ends the run.

## Secrets and scoring

- Take the teal ramp and stay in that lane for a purple secret. The flat route is open. Bank three secrets across finished attempts to unlock Sharma Jr. in Runners.
- Clear real obstacles and dodge interceptions to build a combo. Six qualifying moves charge Golgappa Fury. During Fury or an auto ride, hit breakable props for bonus points. On the kite, follow airborne coins by changing lanes.
- The six standard pickups stack. M attracts coins, S absorbs a hit, J improves your jump, >> triggers Fury, 2X doubles points earned while active and N gives Nani's protection.
- Endless shows your previous distance as a roadside marker. Story records completion, secret and clean-run goals separately. Finish, find a ramp secret and take no unprotected hits for 3/3. Marks persist across successful replays.
- Use earned coins in Mohalla and Runners. Daily counts distance, coins and cleared hurdles. Complete a run to bank progress.
- Sound effects are included. Voice lines are text until recordings are supplied. Vehicles, costumes, routes and scenery use temporary graphics.

## Project

Open project.godot in Godot 4.8 standard, allow imports to complete and press F5. See overrides/README.md for the optional art and voice interfaces. The original Blender source generator is models.py. Re-running it overwrites both baseline GLBs. Use overrides for new work.

- route.gd owns deterministic encounter generation. game.gd handles inputs, physics, scoring, powers, profiles and chase state.
- playfield.gd manages replacement scenes and transient effects. art.gd supplies the placeholder street and obstacle meshes. hud.gd draws screens and touch targets.
- The Windows save is at %APPDATA%/Godot/app_userdata/Bhaag Beta Bhaag/colony.cfg. Saves are device-local. The score rules and stage lengths have changed since 0.1, so comparisons with old scores are approximate.
- For a fresh checkout run godot --headless --import then godot --headless --script res://test_runner.gd -- --demo. This writes a separate test profile. The route pilot reads the planned rows and checks physical reachability. It does not measure human reaction time or phone performance.
- Install Godot 4.8 export templates and create ../v0.2 relative to the project directory. The Windows preset embeds its data. The Android debug preset uses JDK 17 and the Android SDK. Private keys are excluded. Different signing keys may require uninstalling the old APK, which can remove local progress.
- Notices.txt contains engine and third-party notices. Bungee and Nunito include their SIL Open Font License files.
