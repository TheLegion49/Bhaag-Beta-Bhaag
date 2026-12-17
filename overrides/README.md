# Artist handoff | Bhaag Beta Bhaag v0.2

Work in a copy of the Source folder. Open project.godot in Godot 4.8 standard. Press F5 to check the fallback game. Leave the existing files in place. Drop the new models into this folder and save inherited or wrapper scenes with the exact lower-case names below. An absent override automatically uses the prototype. Restart the game after changes and re-export the builds. Dropping files next to an exported EXE will not change it.

## First priorities

1. runner0.tscn and mummy.tscn. Chintu is usually viewed from the back. Keep the schoolbag and hair silhouettes distinct. Mummy is viewed from both sides. Keep the belan clear of the neighbouring lane.
2. ramp.tscn, barrier.tscn, laundry.tscn and cart.tscn. Preserve the recognizable colours and openings.
3. auto_ride.tscn and kite_ride.tscn. Check the view behind Chintu while steering. Leave the next obstacles visible.
4. Add voice recordings and other props once the main actions read clearly with the sound off.

## World scale

One Godot unit is a metre. +Y is up. The runner travels towards -Z. The camera looks down -Z. A standard lane is 2.35 m wide. Keep ordinary props inside roughly 2.1 m width. Standard hazards are judged at their centre plane. Avoid deep projections into the approach. All collision and scoring are controlled by the game. Provide visual Node3D scenes without collision bodies, additional lights or active cameras. Reused props may be hidden and shown between runs.

## Characters

- runner0.tscn school outfit, runner1.tscn cricket, runner2.tscn mango, runner3.tscn Sharma Jr.
- mummy.tscn is used behind the player and duplicated ahead. gate_runner.tscn optionally provides a different interception pose.
- Model facing +Z in local space, soles at y=0, unscaled root. The game rotates actors during play. Aim for approximately 2 m including Chintu's head and 2.5 m including Mummy's bun.
- For the current procedural animation use six directly named Node3D children. Head pivots at the head, Body at hips, ArmL and ArmR at shoulders, LegL and LegR at hips. Put geometry under these pivots with neutral rotations. See the existing GLBs for the convention. A single skinned rig needs an animation adapter before it will follow these procedural poses.

## Props

Save these scenes directly in overrides/. Use the contact point centred at y=0 unless described as floating. Ordinary meshes should face +Z when viewed by the approaching player.

| Filename | Contract |
| --- | --- |
| barrier.tscn | Red and white hurdle about 0.95 m tall |
| laundry.tscn | Purple overhead sheet, opening about 1.18 m tall, top 2.8 m |
| parked_auto.tscn, tank.tscn, cart.tscn | Solid, visibly too tall to jump. A market cart can roll sideways |
| ramp.tscn | Teal. Starts at z=0, rises to y=2.85 at z=-7, level to z=-25, falls to y=0 at z=-32. Width 2.29 m. Keep the underside usable |
| auto_ride.tscn | Road-level origin, vehicle front towards -Z. This replaces the runner during the ride |
| kite_ride.tscn | Centred 2.86 m above the runner. The actual object is a floating visual |
| coin.tscn | Floating centred pickup, 0.74 m diameter, oscillates about Y |
| magnet.tscn, shield.tscn, shoes.tscn, spice.tscn, double.tscn, nani.tscn | Floating pickups. Supply identifying symbols in the art as they replace the letter labels |
| auto_pass.tscn, kite_pass.tscn, secret.tscn | Floating pickups. Passes receive an extra 1.18 scale |
| gate.tscn | Optional warning marker at the blocked lane. Mummy is a separate actor |
| record.tscn | Previous-best marker, origin at road edge and 2.55 m above ground |
| garden.tscn, shop.tscn, lights.tscn | Unlockable decorations. Parent origin is centre of a 12 m street block. Keep the road clear inside x=±4 m and all overhead objects above 8 m |

## Voice slots

Use short, non-looping spoken Ogg Vorbis clips in overrides/voice/. The captions and triggers are in game.gd. Missing files are silently skipped. Try a single file before recording the whole set.

- shortcut.ogg “Idhar aa, beta!”
- chakma.ogg “Bahut smart ho gaya!”
- escape.ogg “Bach gaya!”
- auto.ogg “Bhaiya, kahin bhi!”
- kite.ogg “Ab udna bhi seekh gaya?”
- spice.ogg “Golgappa fury!”
- secret.ogg “Arre, shortcut!”
- nani.ogg for a rescue, best.ogg for a distance record and caught.ogg for a generic caught reaction
- warning0.ogg through warning5.ogg correspond in order to TAUNTS in game.gd

Keep the visual cue readable without a clip. The SFX setting controls these recordings too. Supply original or appropriately cleared material with attribution information where needed.
