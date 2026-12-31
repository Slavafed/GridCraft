# GridCraft 0.4.0 preview

## Release notes

GridCraft adds rectangular items and recipe-based crafting to Godot 4. Try the workshop to move and rotate stacks, prepare ingredients, craft arrows and restore a saved layout. The addon runs independently of the Russian demo interface.

- **Addon** — extract into an existing project beside project.godot. Enable GridCraft in Project Settings → Plugins.
- **Demo** — extract into an empty directory, import project.godot and press F5. Click «3 стрелы», then «Создать». The backpack should contain three arrows, two herbs and two cloth units.

## Build from the project root

Use Godot 4.8 and Python 3.9 or later. No Python packages are required.

```sh
godot --headless -s tests/run.gd
godot --headless -s tools/preview.gd
python3 tools/package.py
```

The two ZIP files appear under dist/. The SVG illustrates the initialized controls after staging the arrow recipe. Font rendering may differ in the game.

## Before publishing

- Check the window at 960 × 640 and with resizing. Confirm hover feedback, a cancelled drop and both recipes in the graphical editor.
- Choose and approve a license. MIT is a candidate. No license has been applied to this preview.
- Once a license is approved, include LICENSE and rebuild both archives. Confirm repository visibility and approve publication before creating a public release.
