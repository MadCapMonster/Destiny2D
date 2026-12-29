# Destiny2D reusable gameplay scripts (Godot 4.5)

Extract this pack at `C:\Projects\Destiny2D\`. No existing `project.godot` or scenes are replaced.

## Setup
- Add the Guardian CharacterBody2D to group `guardian` (Node > Groups).
- Add an Input Map action named `interact` (Project > Project Settings > Input Map).
- For Area2D scripts, attach the script to an `Area2D` root with a `CollisionShape2D` child. Set monitoring and collision masks to detect the Guardian.
- For doors and barriers, attach to `StaticBody2D` with a child named exactly `CollisionShape2D`.
- For `DestinyEnemyHealth` and `DestinyBossPhaseController`, use `Node` children and assign the exported health component in the Inspector.
- Use each faction's extracted art as Sprite2D/AnimatedSprite2D child visuals. These scripts are deliberately faction-agnostic.

## Signals and wiring
- Connect `pressure_plate.activated` or `capture_zone.completed` to `encounter_controller.complete_objective` using a wrapper with a unique StringName objective ID.
- Connect `orb_socket.filled`, `interactive_console.activated`, or `damage_node.destroyed` in the same way.
- `encounter_controller` opens the exported door when its required number of unique objectives are completed.
- Connect `boss_phase_controller.phase_changed` to attack patterns, summons, music or arena effects.

## Limitations
- This is reusable gameplay scaffolding, **not a complete playable level or boss AI**.
- Orb pickup is automatic on body contact, and orb deposits automatically when carried into a socket. Throwing and network play are not implemented.
- Capture and pressure plates track detected bodies; configure collision layers correctly.
- Test all scene connections and signals in Godot before merging to `develop`.
- Existing side-scroller kit scripts may require adaptation to avoid class-name collisions.

## References
- https://docs.godotengine.org/en/4.5/classes/class_area2d.html
- https://docs.godotengine.org/en/4.5/getting_started/step_by_step/signals.html
- https://docs.godotengine.org/en/4.5/tutorials/2d/2d_sprite_animation.html
