# Guardian Test Arena (Godot 4.5)

## Install
Extract this ZIP at `C:\Projects\Destiny2D\`. It includes the four Guardian scripts and a standalone test scene. It does not replace project.godot or set the main scene.

## Run
1. Open the existing Destiny2D project in Godot.
2. Open `res://game/test_arena/guardian_test_arena.tscn`.
3. Press **F6** (Run Current Scene). Do not use F5 unless you have assigned a main scene.
4. Use **A/D** to move, **Space** to jump/double jump, mouse to aim, **left click** to fire, **G** grenade, **Q** Super hook.
5. Shoot the red test dummy to verify projectile damage. Grenades damage enemy-group nodes within their radius.

## Notes
- Visuals are simple coloured placeholders. Replace them with processed Guardian and enemy sprites later.
- The scene creates its Input Map actions at runtime, so it does not alter `project.godot`.
- This test arena does not include interactive plates or enemy AI yet.
- Review all generated scripts against the existing side-scroller kit before integrating them into your production Guardian scene.
- Not yet tested in the Godot editor in this environment. Check parser errors and collision behaviour locally.
