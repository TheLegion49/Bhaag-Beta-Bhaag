# Bhaag Beta Bhaag

A local, offline, portrait 3D runner. This is the first playable build, version 0.1.

## Play

On Windows, double-click **Bhaag Beta Bhaag.exe**. No editor or separate game data folder is needed. On Android, the APK is a locally signed test build for ARM phones. Only install builds from a source you trust. The test build has no store listing, purchases, account or ads.

Press **Space** or tap **Bhaag!** to start. Tap the intro or press Space to skip it.

| Action | Keyboard | Phone or mouse |
| --- | --- | --- |
| Change lane | Left / Right or A / D | Swipe sideways |
| Jump a striped barrier | Up, W or Space | Swipe up |
| Slide under laundry | Down or S | Swipe down |
| Pause | P or Escape | Tap the pause button |
| Retry after a catch | Space | Tap Bhaag again |

Steer around autos, carts and tanks. Follow the regular lines of coins for a clear lane. A hit brings Mummy closer for eight seconds. Another hit after the short grace period while she is close ends the run. The question mark on the title screen explains the six pickups. The SFX button toggles effects.

Story has 10 fixed-seed routes with progressively longer distances. Endless cycles through three neighbourhoods. Finish a run to bank pocket money, then spend it on outfits. Collect rewards from Daily. Badges light up as you meet their goals. There is no online leaderboard.

## Editing and testing

Use Godot 4.8 standard. Open project.godot, let imports complete and press F5. The game runs using the bundled GLB models. To rebuild those models, run Blender 4.2 in this folder with `blender --background --factory-startup --python models.py`. This regenerates both character files.

- game.gd handles controls, animations, procedural routes, pickups, sound effects, scoring and progression.
- art.gd generates reusable meshes. hud.gd draws the menu, gameplay HUD and touch targets.
- On Windows the save is in `%APPDATA%\Godot\app_userdata\Bhaag Beta Bhaag\colony.cfg`. Phone saves are local to that installation. There is no cloud sync.
- Run `godot --headless --import` before the first test. Then run `godot --headless --script res://test_runner.gd -- --demo`. This writes a separate test profile, exercises inputs and traverses all ten routes and a long endless run.
- Install matching Godot export templates to build from the editor. For Android configure the Java 17 JDK and Android SDK in Godot. Use the Android preset for a debug APK and Windows for an embedded executable. Android signing keys are private and excluded from this source. Rebuilding with a different key may require a fresh install.
- Notices.txt contains the engine and third-party notices. Bungee and Nunito are bundled under the SIL Open Font License.

## Prototype limits

Three lanes, stylized procedural scenery and short text comedy are the starting design. The rooftop route is a flat terrace path. There are no branching parkour routes, recorded voices or network features. Check touch response and frame rate on an actual phone before any public distribution.
