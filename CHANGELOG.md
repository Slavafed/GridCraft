# GridCraft changelog

## 0.2.0 preview

- Stage ingredients on an empty bench with `stage_recipe(index)`. The player confirms crafting separately.
- Select demo recipes with one click. Try two consecutive bandages or craft arrows by hand.
- Check backpack occupancy, inspect item dimensions, preview placement and cancel a selection with Esc.
- Added regression coverage for staging, inventory rollback and control geometry at 960 × 640.

Tested in Godot 4.8 headless. Graphical review is pending. The demo uses Russian labels. No migration is needed for the 0.1.0 API.

## 0.1.0 preview

- Initial rectangular inventory, stack splitting, exact ingredient matching, demo and tests.
