# Destiny2D Architecture

## Entry Point

[project.godot](project.godot) starts at `res://game/test_arena/guardian_test_arena.tscn` for Guardian selection. By default, selection opens `res://core/main/Main.tscn`, which includes the persistent player and main camera and loads the starting level through `SceneLoader`. The selection menu also offers the separate combat sandbox.

## Main Systems

- `core/main/Main.tscn` and `core/main/main.gd`: application root and starting-level setup.
- `core/autoloads/scene_loader.gd`: level transitions, scene loading, spawn placement, and transition UI.
- `core/autoloads/globals.gd`: shared player and camera references.
- `game/entities/player/`: CharacterBody2D player, movement settings, visual components, and player state machines.
- `game/shared/components/`: reusable movement, state-machine, coyote-time, jump-buffer, UI, visual, and collision components.
- `game/levels/`: level scenes, settings, transporters, and graybox TileSet.
- `game/guardian/`: separate prototype Guardian movement, vitals, projectile, and grenade systems.
- `game/test_arena/`: Guardian combat prototype scene and test scripts.
- `game/enemies/`: enemy health and boss-phase components.
- `game/encounters/` and `game/interactables/`: encounter and mechanic foundations.

## Player Architecture

The side-scroller player uses `Player` plus `MovementComponent` and `StateMachineComponent`. State scripts implement idle, walk, run, jump, fall, crouch, slide, and frozen behavior. `PlayerMovementSettings.tres` supplies movement configuration.

## Guardian Prototype

`DestinyGuardianController` owns simple horizontal movement, double jump, mouse aiming, automatic fire, grenade, and super-energy behavior. `DestinyGuardianVitals` owns health, shields, shield recharge, and death. The prototype is currently implemented as a separate scene and controller rather than through the main player scene.

## Assets

Source sheets and asset-processing tools live under `assets/source_sheets/` and `pipeline/`. Processed sprites and SpriteFrames live under `assets/processed/`. Environment and interactable concept atlases live under `assets/environments/` and `assets/interactables/`.

## Known Architectural Gap

The repository has not yet established a single authoritative Guardian controller for both movement and combat. The side-scroller `Player` and prototype `DestinyGuardianController` duplicate movement responsibilities and should be unified or explicitly composed.
