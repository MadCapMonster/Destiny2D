# Destiny2D


**A personal Godot learning project inspired by the gameplay and world of Destiny.**

Destiny2D is an experimental 2D action-platformer project built primarily to learn **Godot**, **GDScript**, and the process of developing a game from the ground up. The aim is to explore how the movement, combat, encounters, and progression systems of a large-scale sci-fi action game could be reimagined in a side-scrolling format.

This is a hobby project and a learning exercise, not a commercial game or an attempt to reproduce Destiny in full.

## Project vision

The long-term goal is to create a playable 2D game featuring a Guardian-style character, responsive shooting, shields, abilities, varied enemies, and increasingly complex activities. I want to build a foundation that can eventually support short missions, strikes, dungeons, and simplified raid-style encounters.

The project is intentionally ambitious, but development will be incremental. The priority is to **learn by building small, working systems**, test them, and improve them before expanding the scope.

## Learning goals

- Become comfortable working with the Godot editor, scenes, nodes, signals, and resources.
- Learn GDScript through practical gameplay systems.
- Understand 2D character movement, physics, collision, animation, and cameras.
- Build modular combat systems for weapons, damage, shields, grenades, and abilities.
- Work with sprite sheets, pixel art, TileSets, environments, and animation pipelines.
- Design reusable enemy behaviours and boss encounters.
- Create interactive mechanics such as plates, switches, orbs, barriers, and encounter objectives.
- Practise debugging, testing, version control, and maintaining a growing game project.

## Planned gameplay

### Guardian

- Responsive movement, jumping, and double jumping
- Directional aiming and shooting
- Health and regenerating shields
- Multiple weapon types and loadouts
- Grenades, class abilities, and Supers
- Eventually, different Guardian classes and progression

### Enemy factions

The planned levels are themed around five factions:

| Faction | Intended encounter style |
| --- | --- |
| Fallen | Mobile enemies, scavenger technology, and Arc-based machinery |
| Hive | Aggressive enemies, dark ritual environments, and heavy units |
| Vex | Robotic enemies, energy weapons, and mechanical puzzles |
| Cabal | Armoured troops, fortified positions, and heavy firepower |
| Taken | Altered enemy behaviours and unusual encounter mechanics |

Each faction is intended to have multiple enemy types, a distinct environment, and at least one boss encounter.

### Activities and mechanics

The longer-term roadmap includes:

- Short campaign-style levels
- Strike-like missions with a final boss
- Dungeon-style encounters involving puzzles and combat
- Simplified raid-style mechanics, such as capture plates, orb carrying, switches, and coordinated objectives
- Weapons, equipment, and character progression
- Potentially, tools for building and editing levels

These are **development goals**, not a list of completed features.

## Current development focus

The first milestone is a small, playable combat prototype:

1. Move and double jump with a Guardian-style character.
2. Aim and fire a basic automatic weapon.
3. Implement health, shields, and damage.
4. Add one enemy and a simple test arena.
5. Introduce grenades and a basic ability framework.
6. Refine the feel of movement, combat, and animations.

A Guardian test arena and early reusable gameplay scripts have been prepared as prototypes. They are still subject to testing, integration, and refinement. The project should be considered **early-stage and experimental**.

## Technology

- **Godot 4.x** for the game engine
- **GDScript** for gameplay logic
- **Aseprite** for pixel-art and sprite animation work
- **Visual Studio Code** for editing and development
- **Python and PowerShell 7** for asset-processing utilities
- **Git and GitHub** for version control and project history

The project is being developed with a workflow that can move between Windows and macOS.

## Project organisation

The repository is intended to keep gameplay systems, source artwork, processed assets, and development tools separate. Some areas are still evolving.

```text
Destiny2D/
├── assets/
│   ├── source_sheets/      # Original sprite sheets
│   ├── processed/          # Extracted and cleaned game assets
│   ├── environments/       # Faction terrain and backgrounds
│   └── interactables/      # Encounter mechanic artwork
├── game/
│   ├── guardian/           # Guardian gameplay systems
│   ├── enemies/            # Enemy and boss systems
│   ├── encounters/         # Encounter logic
│   ├── interactables/      # Plates, orbs, doors, etc.
│   └── test_arena/         # Prototype scenes
├── pipeline/               # Asset-processing scripts
└── project.godot
```

## Development approach

I am treating this as a series of small learning milestones rather than trying to build the entire game at once. The general approach is to:

1. Implement one mechanic.
2. Test it in an isolated scene.
3. Refactor it into a reusable component.
4. Integrate it with other systems.
5. Commit and document the working change.

The aim is to improve both my understanding of Godot and the quality of the project over time.

## Running the project

1. Install a compatible version of **Godot 4**.
2. Clone the repository.
3. Open Godot's Project Manager and import the repository's `project.godot` file.
4. Open an available test scene, such as `res://game/test_arena/guardian_test_arena.tscn`, if present.
5. Use **Run Current Scene (F6)** to test it.

As development continues, scenes and setup instructions may change. Refer to the documentation within the repository for more specific guidance.

## Status

🚧 **Work in progress.** This repository is primarily a place to experiment, learn, and track development. Features may be incomplete, replaced, or redesigned as my understanding of Godot improves.

## Fan project notice

Destiny and related names, characters, and concepts are associated with Bungie. This is an unofficial, non-commercial fan-inspired learning project and is not affiliated with, endorsed by, or sponsored by Bungie.
