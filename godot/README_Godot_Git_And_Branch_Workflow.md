# Godot and Git for Destiny2D

- Work on `develop` or a `feature/*` branch; keep `main` stable.
- Check `git status` before merging or switching branches.
- Godot 4.1+ projects normally ignore generated `.godot/` cache and `*.translation` files. Review your existing `.gitignore` rather than replacing it.
- Commit source artwork, scripts, scenes, resources and project settings that belong to the project. Review large binary assets for Git LFS.
- After merging changes, import/reopen the project and run a test scene.

Official guide: https://docs.godotengine.org/en/4.5/tutorials/best_practices/version_control_systems.html
