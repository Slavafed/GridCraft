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
	print("%s checks / %s failures" % [checks,failures])
	quit(1 if failures else 0)
