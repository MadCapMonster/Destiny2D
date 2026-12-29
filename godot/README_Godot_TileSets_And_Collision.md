# TileSets and interactive scenes

- Use a `TileMapLayer` with a `TileSet` resource for reusable grid-aligned terrain.
- Align terrain tiles to a consistent grid before creating an atlas; concept atlases are not guaranteed seamless.
- Add collision polygons only for solid surfaces. Use separate layers for backgrounds, ground and decoration where useful.
- Save reusable TileSet resources separately for each faction.
- Implement pressure plates, orbs, doors and barriers as scenes with signals, collision areas and reusable gameplay scripts.

Official guides:
https://docs.godotengine.org/en/4.5/tutorials/2d/using_tilesets.html
https://docs.godotengine.org/en/4.5/tutorials/2d/using_tilemaps.html
