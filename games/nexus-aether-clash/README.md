# NEXUS: AETHER CLASH

An original third-person 3D anime arena-fighter prototype for Android, built with Godot 4.7.2 and GDScript.

## First playable slice

- Third-person follow camera with mouse/touch orbit.
- Kairo, an original stylized fighter assembled from editable Godot 3D meshes.
- Three original AI rivals across three escalating waves.
- Close-range strike, ranged Aether bolt, dash, and area ultimate.
- Health UI, objective/wave UI, pause, victory/defeat and restart.
- Android-friendly landscape layout with a virtual joystick and touch action buttons.
- GL Compatibility renderer selected for broad mobile GPU support.

## Controls

| Action | Keyboard | Touch |
|---|---|---|
| Move | WASD / arrows | Left virtual joystick |
| Strike | J | ATTAQUE |
| Aether bolt | K | ÉNERGIE |
| Dash | Shift | DASH |
| Ultimate | L | ULTIME |
| Rotate camera | Mouse while captured | Swipe on the right side |
| Pause | Pause icon | Pause icon |

## Open and run

1. Install Godot 4.7.2 stable or a compatible Godot 4.7 release.
2. Import `project.godot` in Godot Project Manager.
3. Open the project and press F5 to run the project.

Headless validation commands:

```bash
godot --headless --editor --path . --quit
godot --headless --path . --script res://tests/smoke_test.gd
```

## Project layout

```text
project.godot
scenes/main.tscn
scripts/main.gd
scripts/fighter.gd
scripts/player.gd
scripts/enemy.gd
scripts/energy_blast.gd
scripts/virtual_joystick.gd
tests/smoke_test.gd
```

## Current scope and limitations

This is the first playable prototype, not a finished commercial game. Character visuals are original procedural mesh assemblies rather than final sculpted/rigged anime models; animation is intentionally lightweight. Android export still needs Android SDK/JDK configuration, export templates installed in the editor, signing configuration, and a real-device test. No Play Store release has been attempted.

## Rights and asset provenance

All current geometry, materials, UI, names and scripts are original and generated procedurally in this repository. There are no external copyrighted models, textures, music, logos or sound effects in this prototype.
