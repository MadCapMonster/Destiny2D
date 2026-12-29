# Godot 2D project checklist

- Open **Project > Project Settings** and review display resolution, stretch behaviour, input actions and physics layers.
- For pixel art, use nearest-neighbour texture filtering where appropriate; test in game at target window sizes.
- Create a small test scene before adjusting the full project. Do not overwrite the kit's `project.godot` wholesale.
- Add input actions for movement, jump, aim, fire, grenade and interaction; avoid hardcoding keyboard keys into gameplay scripts.
- Test both keyboard/mouse and gamepad controls.

Project-specific values are deliberately not prescribed until a test resolution and camera scale are chosen.
