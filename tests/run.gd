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
	print("%s checks / %s failures" % [checks,failures])
	quit(1 if failures else 0)
