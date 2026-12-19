# Artist handoff | Bhaag Beta Bhaag v0.5

Work in a copy of the Source folder. Open project.godot in Godot 4.8 standard. Press F5 to check the fallback game. Leave the existing files in place. Drop the new models into this folder and save inherited or wrapper scenes with the exact lower-case names below. An absent override automatically uses the prototype. Restart the game after changes and re-export the builds. Dropping files next to an exported EXE will not change it.

## First priorities

1. runner0.tscn and mummy.tscn. Chintu is usually viewed from the back. Keep the schoolbag and hair silhouettes distinct. Mummy is viewed from both sides. Keep the belan clear of the neighbouring lane.
2. pothole.tscn, produce.tscn, awning.tscn and cart.tscn. Preserve the recognizable colours and openings.
3. auto_ride.tscn and kite_ride.tscn. Check the view behind Chintu while steering. Leave the next obstacles visible.
4. Add voice recordings and other props once the main actions read clearly with the sound off.

## World scale

One Godot unit is a metre. +Y is up. The runner travels towards -Z. The camera looks down -Z. A standard lane is 2.35 m wide. Keep ordinary props inside roughly 2.1 m width. Hazards use fixed gameplay widths and depths independent of artwork. Avoid deep projections into the approach. All collision and scoring are controlled by the game. Provide visual Node3D scenes without collision bodies, additional lights or active cameras. Reused props may be hidden and shown between runs.

## Characters

- runner0.tscn school outfit, runner1.tscn cricket, runner2.tscn mango, runner3.tscn Sharma Jr.
- mummy.tscn follows the runner’s recorded path. Keep the chase vehicles riderless so this character can ride them.
- Model facing +Z in local space, soles at y=0, unscaled root. The game rotates actors during play. Aim for approximately 2 m including Chintu's head and 2.5 m including Mummy's bun.
- For the current procedural animation use six directly named Node3D children. Head pivots at the head, Body at hips, ArmL and ArmR at shoulders, LegL and LegR at hips. Put geometry under these pivots with neutral rotations. See the existing GLBs for the convention. A single skinned rig needs an animation adapter before it will follow these procedural poses.

## Props

Save these scenes directly in overrides/. Use the contact point centred at y=0 unless described as floating. Ordinary meshes should face +Z when viewed by the approaching player.

| Filename | Contract |
| --- | --- |
| produce.tscn, mangoes.tscn, crates.tscn, pipe.tscn, stumps.tscn | Low jump targets, around 0.8 m high and at most 2.15 m wide |
| awning.tscn, flower_stall.tscn, shutter.tscn | Slide targets with an open bottom of around 1.25 m. Top around 3 m |
| cart.tscn, tea_stall.tscn, tank.tscn | Solid. Give these a filled base and a tall silhouette |
| pothole.tscn, water_pit.tscn, trench.tscn, puddle.tscn | Ground-level. The first two cause stumbles. A deep trench is major. A puddle only splashes |
| cow.tscn, pedestrian.tscn, melon.tscn | Roadside animals and bystanders, rolling fruit. Centre the melon pivot. It rotates about X |
| parked_auto.tscn, motorbike.tscn, scooter.tscn, bicycle.tscn, erickshaw.tscn | Short traffic, roughly 2.2 m long. The auto is also used moving |
| hatchback.tscn, jeep.tscn, offroad.tscn, sedan.tscn, van.tscn, tractor.tscn | Standard traffic, roughly 3.9 m long. Use an unbranded boxy SUV for offroad |
| bus.tscn, truck.tscn | Long traffic, roughly 5.7 m long |
| chase_bicycle.tscn, chase_scooter.tscn, chase_auto.tscn | Riderless +Z-facing chase vehicles. The game turns them around and adds Mummy |
| auto_ride.tscn | Road-level origin, vehicle front towards -Z. This replaces the runner during the ride |
| kite_ride.tscn | Centred 2.86 m above the runner. The actual object is a floating visual |
| coin.tscn | Floating centred pickup, 0.74 m diameter, oscillates about Y |
| magnet.tscn, shield.tscn, shoes.tscn, spice.tscn, double.tscn, nani.tscn | Floating pickups. Supply identifying symbols in the art as they replace the letter labels |
| auto_pass.tscn, kite_pass.tscn, secret.tscn | Floating pickups. Passes receive an extra 1.18 scale |
| shop_marker.tscn | Optional sign for the shop lane. Include an obvious entry cue |
| roundabout.tscn | A planted island about 14 m across. The game adds the Chowk sign |
| record.tscn | Previous-best marker, origin at road edge and 2.55 m above ground |
| garden.tscn, shop.tscn, lights.tscn | Unlockable decorations. Parent origin is centre of a 12 m street block. Keep the road clear inside x=±4 m and all overhead objects above 8 m |

## Shops

Use interior0.tscn through interior5.tscn for Gupta Sweets, Raju’s Saloon, Chintu Chaat, Kite House, Momo Corner and Shaadi Hall in that order. One file is one repeatable 12 m section centred on the origin, with open ends at z = ±6 m. Three consecutive sections form a 36 m interior. Keep x = ±3.15 m clear for action and camera space up to 6.75 m high. Place shelves and walls between 3.15 and 4.1 m from the centre. The game supplies coins, secret, obstacles, shop sign and bends.

## Voice slots

Use short, non-looping spoken Ogg Vorbis clips in overrides/voice/. The captions and triggers are in game.gd. Missing files are silently skipped. Try a single file before recording the whole set.

- shop_exit.ogg “Arre, bill toh de!”
- pursuit1.ogg, pursuit2.ogg and pursuit3.ogg for the bicycle, scooter and auto handoffs
- horn.ogg for a traffic warning effect
- escape.ogg “Bach gaya!”
- auto.ogg “Bhaiya, kahin bhi!”
- kite.ogg “Ab udna bhi seekh gaya?”
- spice.ogg “Golgappa fury!”
- secret.ogg “Arre, shortcut!”
- nani.ogg for a rescue, best.ogg for a distance record and caught.ogg for a generic caught reaction
- warning0.ogg through warning5.ogg correspond in order to TAUNTS in game.gd

Keep the visual cue readable without a clip. The SFX setting controls these recordings too. Supply original or appropriately cleared material with attribution information where needed.

## Menu artwork

The cover, map and icon sheet are separate from the 3D art. Keep those files under ui/. The illustrated home screen uses the default school uniform. The wardrobe preview and chase are live 3D. The story map stops are in hud.gd in 540 by 960 design units. If the painted path changes, move the corresponding STOPS entries. The icon sheet is indexed with pixel rectangles in ui/paint.gd. Retain the current sheet dimensions and spacing for a drop-in replacement. Run test_ui.gd with --demo after a change.

## Menu previews

The 3D bazaar uses the same runner and Mummy scenes as the chase. Keep feet at the origin and character scale consistent across outfits. Check both the full front and back views with Flip. The Rides page previews auto_ride and kite_ride, restores the original transforms on exit and leaves custom materials untouched. Paint controls are available on the built-in ride meshes only.
