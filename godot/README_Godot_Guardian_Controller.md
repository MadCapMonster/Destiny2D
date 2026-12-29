# Guardian controller prototype

## Setup (Godot 4.5)
1. Make a `CharacterBody2D` Guardian scene with `CollisionShape2D` and a visual `AnimatedSprite2D` or `Sprite2D`.
2. Attach `game/guardian/guardian_controller.gd` to the root. The script adds the Guardian to group `guardian` for plate/orb/console scripts.
3. Add a child `Node` named `Vitals` and attach `guardian_vitals.gd`.
4. Make projectile and grenade scenes with `Area2D` roots and `CollisionShape2D` children, and attach their corresponding scripts.
5. Assign both PackedScenes to the Guardian's exported `projectile_scene` and `grenade_scene` properties.
6. In Project Settings > Input Map, create `move_left`, `move_right`, `jump`, `fire`, `grenade`, `super`, `interact`. Bind keyboard/gamepad as preferred.
7. Set projectile collision masks to hit enemies and terrain; test that the Guardian cannot damage itself.
8. Add enemy roots to group `enemies` for grenade blast detection, and expose `take_damage(amount)` on enemy roots or a child named `Health`.
9. Connect `super_used` to a class-specific Super ability script. This prototype consumes energy but does not implement the Super attack.

## Scope and limitations
- Includes horizontal movement, double jump, mouse aiming, auto rifle projectile firing, shield recharge, grenade blast, and Super charge hook.
- Gamepad aiming, ammunition/reload, weapon inventory, animation state machine, network play, and actual Super abilities are not yet implemented.
- The project already contains a side-scroller starter kit. Review existing Guardian/player scripts before attaching these; avoid replacing working movement logic blindly.
- `project.godot` is intentionally not modified. Scenes and input bindings must be configured in Godot.
