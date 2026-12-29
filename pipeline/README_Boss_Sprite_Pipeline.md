# Destiny2D Boss Sprite Pipeline

Extract the two scripts into `C:\Projects\Destiny2D\pipeline\`.
Install Pillow with `python -m pip install Pillow`.

```powershell
cd C:\Projects\Destiny2D
.\pipeline\Process-BossSprites.ps1 -PreviewOnly
.\pipeline\Process-BossSprites.ps1
```

Reads `assets/source_sheets/{fallen,hive,vex,cabal,taken}/boss.png`.
Outputs `assets/processed/bosses/{faction}/` with 6 animation folders (idle, move, primary_attack, special_attack, hit, death), 4 frames each, `review_grid.png`, and `boss_animations.tres`.

**IMPORTANT**: The 4-column x 6-row layout is an estimate for the generated concept sheets, not validated production frame boundaries. Some artwork may cross cell boundaries or be cut off. White background removal is conservative and may damage bright details or leave halos. Inspect `review_grid.png` and extracted frames before using Godot resources. SpriteFrames files require Godot 4; no collision or boss AI is generated. Source sheets remain unchanged.
