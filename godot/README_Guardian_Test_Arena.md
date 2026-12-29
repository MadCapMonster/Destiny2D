# Guardian Selection and Test Scenes

## Run
1. Open the existing Destiny2D project in Godot.
2. Press **F5** and choose Titan, Hunter, or Warlock. The selection opens the existing tiled test level with that Guardian.
3. In the tiled level, use the arrow keys to move and jump and Shift to run. This level uses the existing side-scroller controller, not the combat prototype.
4. To use the separate combat sandbox, check **Play combat arena instead** before choosing a Guardian. Use A/D to move, Space to jump/double jump, mouse to aim, left click to fire, G for grenade, and Q for the Super hook. Shoot the red target dummy to test damage.

## Notes
- To run the original placeholder player directly, open `res://core/main/Main.tscn` and press **F6**.
- The tiled level has idle, run, and jump Guardian animations; it does not yet include combat or class-specific abilities.
- The combat sandbox does not include enemy AI.

## Enemy and boss nodes
- Instance `res://game/enemies/enemy.tscn` and choose one of the 25 **Enemy Type** values in the Inspector, or instance `res://game/enemies/boss.tscn` and choose a **Faction**.
- The selected artwork loads when the scene runs; the editor shows the collision shape rather than an animated preview.
- These are stationary, damageable targets with idle, hit (when available), and death animations. They work with the combat sandbox's projectiles and grenades; they do not have movement or attack AI.
- Adjust the collision shape and the `Health` component for each placement. Bosses also have a `BossPhaseController` with configurable health thresholds and phase signals.
- The processed animation labels and sprite grids are provisional and may need artwork review.
- Add `res://game/enemies/enemy_combat.tscn` as a child of an enemy or boss and assign its target to reuse the range's basic shooting and melee behavior. The regular enemy and boss scenes remain stationary until a combat component is added.

## Interactable nodes
- Instance the scenes in `res://game/interactables/` for orbs, sockets, plates, capture zones, consoles, doors, barriers, damage nodes, and relic pedestals.
- Select each scene's **Art** child to choose a faction and numbered object. `interactable_art.tscn` also exposes every extracted object as a standalone visual. Some numbered images contain multiple objects or small fragments; review them in the editor.
- The artwork is static: activation and destruction do not automatically swap it to another numbered image. Adjust each collision shape to fit the chosen art, and connect the node signals to encounter logic. Consoles use **E**; relic pedestals need a relic scene assigned.

## Shooting range
- At Guardian selection, check **Shooting range**, then choose a class. Alternatively, open `res://game/test_arena/shooting_range.tscn` and press **F6** (Hunter is used if no class was selected).
- Use the dropdown to choose any enemy or boss, or **Auto rotate: all** to cycle through all 30 types. Defeat a wave to advance automatically; **Next wave** skips it and **Restart** restarts it. Specific selections repeat that type.
- The Guardian is invulnerable only in this range. Enemies use basic ranged and close-range attacks; Thralls approach for melee. These are shared prototype behaviors, not faction-specific AI.
- Open the corresponding scene in `res://game/test_arena/enemy_levels/` to start directly with a specific enemy or boss.

## Asset use
- All PNG images under `res://assets/` can be used as `Sprite2D` textures. Extracted environment pieces are in `res://assets/processed/environments/`; these are artwork, not prebuilt tilemaps or collision.
- Guardian sheets, enemy/boss animation resources, and selectable interactable art are wired into the scenes described above. Source sheets, review images, and small extracted fragments are also present for manual use and may need editing before gameplay use.
