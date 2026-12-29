# Importing processed sprites

- Keep originals in `assets/source_sheets/` and use cleaned/extracted PNGs from `assets/processed/`.
- Open a scene with `AnimatedSprite2D`, assign a `SpriteFrames` resource, and add named animations (idle, move, attack, hit, death).
- Review each frame's crop, anchor and timing; generated concept sheets have uneven spacing.
- Generated `.tres` files may need manual corrections and validation in the editor.
- Put animated or interactive objects in scenes with scripts and collision nodes, rather than treating them as ordinary terrain.
