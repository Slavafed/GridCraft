extends SceneTree
const Demo = preload("res://demo/workshop.gd")
var checks := 0
var failures := 0
func check(ok, title):
	checks += 1
	if not ok:
		failures += 1
		push_error(title)

func _initialize():
	run.call_deferred()

func run():
	var b = Demo.Board.new()
	root.add_child(b)
	b.bag_size = Vector2i.ONE
	check(not b.configure({},[]),"empty catalog")
	check(b.configure(Demo.CATALOG,Demo.RECIPES),"setup")
	check(not b.add("missing"),"unknown")
	check(not b.add("branch"),"height")
	check(not b.add("cloth",6) and b.items().is_empty(),"rollback insert")
	check(b.add("herb",2),"stack")
	check(not b.move(1,true,Vector2i(-1,0)),"negative")
	check(b.move(1,true,Vector2i.ZERO,1),"split")
	check(b.items()[1].count == 1,"remainder")
	check(not b.move(1,true,Vector2i.ZERO),"overlap")
	check(b.clear_bench() and b.items()[1].count == 2,"merge")
	check(b.move(1,true,Vector2i.ZERO,1),"split again")
	check(b.move(1,true,Vector2i.ONE),"second herb")
	check(b.add("cloth"),"cloth")
	check(b.move(b.items().keys().back(),true,Vector2i(2,2)),"cloth to bench")
	check(b.preview().is_empty(),"extra ingredient")
	check(b.move(1,false,Vector2i.ZERO),"take back")
	var snapshot = b.items()
	check(not b.craft() and snapshot == b.items(),"full bag rollback")
	check(not b.clear_bench() and snapshot == b.items(),"clear rollback")
	check(b.preview().get("out") == "wrap","wrap preview")
	b.bag_size = Vector2i(2,1)
	check(b.craft() and b.items().values().back().id == "wrap","wrap")
	var demo = Demo.new()
	root.add_child(demo)
	demo.click_cell(false,Vector2i.DOWN)
	demo.click_cell(true,Vector2i(0,2))
	check(demo.selected != 0,"branch bottom edge")
	demo.click_cell(true,Vector2i.ZERO)
	for x in [1,2]:
		demo.click_cell(false,Vector2i(x,0))
		demo.click_cell(true,Vector2i(x,0))
	check(not demo.make_button.disabled,"arrow preview")
	demo.make_button.pressed.emit()
	var output = demo.board.items().values().back()
	check(output.id == "arrow" and output.count == 3,"arrow output")
	check(demo.board.preview().is_empty(),"consumed")
	check(not demo.board.stage_recipe(0),"missing ingredients")
	check(not demo.board.stage_recipe(-1),"bad index")
	demo.stage(1)
	check(demo.board.preview().get("out") == "wrap","stage wrap")
	snapshot = demo.board.items()
	check(not demo.board.stage_recipe(1) and demo.board.items() == snapshot,"occupied bench")
	check(demo.board.clear_bench(),"return recipe")
	demo.stage(1)
	demo.finish(true)
	check(demo.board.stage_recipe(1) and demo.board.craft(),"second wrap")
	check(not demo.board.stage_recipe(1),"materials exhausted")
	var small = Demo.Board.new()
	root.add_child(small)
	small.bench_size = Vector2i.ONE
	small.configure(Demo.CATALOG,Demo.RECIPES)
	small.add("herb")
	snapshot = small.items()
	check(not small.stage_recipe(1) and snapshot == small.items(),"partial materials")
	small.add("cloth")
	snapshot = small.items()
	check(not small.stage_recipe(1) and snapshot == small.items(),"insufficient space")
	var fresh = Demo.new()
	root.add_child(fresh)
	fresh.click_cell(false,Vector2i.ZERO)
	fresh.highlight(true,Vector2i(1,2))
	check(fresh.cells[31][0].self_modulate.r > 1,"invalid target")
	fresh.highlight(true,Vector2i.ZERO)
	check(fresh.cells[27][0].self_modulate.g > 1,"multi-cell highlight")
	fresh.stage(0)
	check(fresh.board.preview().get("count") == 3,"stage arrows")
	await process_frame
	await process_frame
	var bounds := Rect2(Vector2.ZERO,Vector2(960,640))
	var controls := []
	for child in fresh.get_children():
		if child is Button or child is Label:
			check(bounds.encloses(child.get_rect()),"outside frame " + child.text)
			for other in controls:
				if child.get_rect().intersects(other.get_rect()):
					check(false,"overlap " + child.text + "/" + other.text)
			controls.append(child)
	var inv = Demo.Board.new()
	root.add_child(inv)
	inv.configure(Demo.CATALOG,Demo.RECIPES)
	inv.add("arrow",4)
	inv.add("herb")
	check(not inv.rotate(1),"rotation blocked by herb")
	check(inv.move(1,true,Vector2i(2,0)) and not inv.rotate(1),"right edge rotation")
	check(inv.move(1,true,Vector2i.ZERO) and inv.rotate(1),"bench rotation")
	check(inv.move(1,false,Vector2i(2,2),1),"split horizontal")
	check(inv.footprint(inv.items()[3]) == Vector2i(2,1),"split direction")
	var path := "user://test-%s.json" % Time.get_ticks_usec()
	check(not inv.load_game(path),"missing file")
	check(inv.save_game(path) and inv.save_game(path),"save twice")
	snapshot = inv.items()
	inv.clear_bench()
	check(inv.load_game(path) and snapshot.values() == inv.items().values(),"load both grids")
	snapshot = inv.items()
	var row := ["herb",1,false,0,0,false]
	for stacks in [[row,row],[["herb",0,false,0,0,false]],[["herb",1.3,false,0,0,false]],[["herb",6,false,0,0,false]],[["unknown",1,true,0,0,false]],[["branch",1,true,2,2,false]],[null]]:
		var file := FileAccess.open(path,FileAccess.WRITE)
		file.store_string(JSON.stringify({"version":1,"stacks":stacks}))
		file.close()
		check(not inv.load_game(path) and snapshot == inv.items(),"invalid file")
	var broken := FileAccess.open(path,FileAccess.WRITE)
	broken.store_string("{")
	broken.close()
	check(not inv.load_game(path) and snapshot == inv.items(),"truncated file")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	demo.queue_free()
	fresh.queue_free()
	await process_frame
	var ui = Demo.new()
	root.add_child(ui)
	await process_frame
	await process_frame
	var start := Vector2(82,269)
	var end := Vector2(660,269)
	mouse(start,false,false)
	mouse(start,true,true)
	mouse(start+Vector2(25,0),true,false)
	await process_frame
	check(root.gui_is_dragging(),"drag entered")
	mouse(end,true,false)
	await process_frame
	mouse(end,false,true)
	await process_frame
	check(ui.at_cell(true,Vector2i.ZERO) == 1 and ui.at_cell(true,Vector2i.DOWN) == 1,"drop by lower cell")
	ui.click_cell(true,Vector2i.ZERO)
	ui.turn_item()
	check(ui.at_cell(true,Vector2i.RIGHT) == 1,"horizontal selection")
	snapshot = ui.board.items()
	mouse(Vector2(660,189),false,false)
	mouse(Vector2(660,189),true,true)
	mouse(Vector2(690,189),true,false)
	await process_frame
	mouse(Vector2(162,189),true,false)
	mouse(Vector2(162,189),false,true)
	await process_frame
	check(snapshot == ui.board.items() and ui.selected == 0,"blocked drag cancelled")
	var stacks = Demo.Board.new()
	root.add_child(stacks)
	stacks.configure(Demo.CATALOG,Demo.RECIPES)
	stacks.add("herb",8)
	stacks.add("cloth")
	snapshot = stacks.items()
	check(not stacks.merge(1,1) and not stacks.merge(1,3),"self and mismatch")
	check(not stacks.merge(2,1) and not stacks.merge(2,999),"full and missing")
	check(not stacks.merge(1,2,3) and snapshot == stacks.items(),"explicit overflow rollback")
	check(stacks.merge_count(1,2) == 2 and stacks.merge(1,2),"fill to capacity")
	check(stacks.items()[1].count == 3 and stacks.items()[2].count == 5,"remainder")
	check(stacks.move(1,true,Vector2i.ZERO,2) and stacks.merge(4,1,1),"single unit across grids")
	check(stacks.merge(4,1) and not stacks.items().has(4),"empty source removed")
	var herb = ui.at_cell(false,Vector2i(3,0))
	check(ui.board.move(herb,true,Vector2i(0,2),1),"split herb")
	ui.refresh("")
	ui.click_cell(true,Vector2i(0,2))
	ui.click_cell(false,Vector2i(3,0))
	check(ui.board.items()[herb].count == 2 and not ui.selected,"click merge")
	ui.board.move(herb,true,Vector2i(0,2),1)
	ui.refresh("")
	var from := Vector2(660,349)
	var dest := Vector2(322,189)
	mouse(from,false,false)
	mouse(from,true,true)
	mouse(from+Vector2(25,0),true,false)
	await process_frame
	mouse(dest,true,false)
	await process_frame
	mouse(dest,false,true)
	await process_frame
	check(ui.board.items()[herb].count == 2 and not ui.at_cell(true,Vector2i(0,2)),"mouse merge")
	ui.restart()
	var original = ui.board.items()
	ui.switch_language()
	check(ui.board.items() == original and ui.make_button.text == "Craft","translation preserves inventory")
	check(ui.cards.get_child_count() == 1 and ui.cards.get_child(0).text == "Branch","continuous branch")
	check(ui.cards.get_child(0).size == Vector2(76,156),"vertical extent")
	ui.stage(0)
	ui.switch_language()
	check(ui.result.text == "Стрелы  × 3" and ui.make_button.text == "Создать","live recipe translation")
	ui.switch_language()
	ui.finish(true)
	check(ui.cards.get_child(0).text == "Arrows\n× 3","translated crafted stack")
	ui.click_cell(false,Vector2i.DOWN)
	ui.turn_item()
	check(ui.cards.get_child(0).size == Vector2(156,76),"horizontal extent")
	ui.restart()
	await process_frame
	await process_frame
	check(ui.english and ui.result.text == "No recipe","reset retains language")
	for node in ui.get_children() + ui.cards.get_children():
		if node is Button or node is Label:
			check(bounds.encloses(node.get_rect()),"English bounds "+node.text)
			for ch in node.text + node.tooltip_text:
				if ch.unicode_at(0) >= 1024 and ch.unicode_at(0) <= 1279:
					check(false,"untranslated " + node.text)
					break
	print("%s checks / %s failures" % [checks,failures])
	quit(1 if failures else 0)

func mouse(pos: Vector2, held: bool, click: bool):
	var event: InputEventMouse
	if click:
		event = InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = held
	else:
		event = InputEventMouseMotion.new()
		event.relative = pos - root.get_mouse_position()
	event.position = pos
	event.global_position = pos
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if held else 0
	root.push_input(event,true)
