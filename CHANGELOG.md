# GridCraft changelog

## 0.5.0 preview

- Switch between Russian and English without resetting the workshop.
- Show a single card for a branch or arrows in either orientation. Drag from any occupied cell.
- Include the MIT license in both archives and add layout previews in both languages.

## 0.4.0 preview

- Merge matching stacks by clicking or dragging between the bag and workbench. Hold Shift for one unit.
- Preview available capacity with `merge_count`. Preserve overflow in the original stack and remove empty stacks.
- Test full destinations, mismatches, exact amounts, partial transfers and simulated mouse drops.

## 0.3.0 preview

- Drag stacks from any occupied cell, including the second cell of a long item. Shift splits one unit on drop.
- Rotate around the top-left cell with R or the toolbar. Preview and placement share the same collision checks.
- Save and restore both grids using a versioned JSON file. Invalid placements, counts and unknown items abort the entire load.
- Tested in Godot 4.8 headless with simulated mouse input. Visual review remains pending.

## 0.2.0 preview

- Stage ingredients on an empty bench with `stage_recipe(index)`. The player confirms crafting separately.
- Select demo recipes with one click. Try two consecutive bandages or craft arrows by hand.
- Check backpack occupancy, inspect item dimensions, preview placement and cancel a selection with Esc.
- Added regression coverage for staging, inventory rollback and control geometry at 960 × 640.

Tested in Godot 4.8 headless. Graphical review is pending. The demo uses Russian labels. No migration is needed for the 0.1.0 API.

## 0.1.0 preview

- Initial rectangular inventory, stack splitting, exact ingredient matching, demo and tests.
