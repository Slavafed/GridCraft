extends SceneTree
## Export the workshop layout from live controls without a graphics server.
func _initialize():
	export_layout.call_deferred()

func export_layout():
	var scene = load("res://demo/workshop.tscn").instantiate()
	root.add_child(scene)
	scene.stage(0)
	await process_frame
	await process_frame
	var file := FileAccess.open("res://docs/workshop.svg", FileAccess.WRITE)
	if not file or scene.board.preview().get("out") != "arrow":
		quit(1)
		return
	file.store_line('<svg xmlns="http://www.w3.org/2000/svg" width="960" height="640" viewBox="0 0 960 640" font-family="DejaVu Sans, sans-serif">')
	for node in scene.get_children():
		if node is ColorRect:
			file.store_line('<rect width="960" height="640" fill="#%s"/>' % node.color.to_html(false))
		if not (node is Label or node is Button):
			continue
		var r = node.get_rect()
		var x = r.position.x
		var alignment := "start"
		if node is Button:
			var style = node.get_theme_stylebox("disabled" if node.disabled else "normal")
			file.store_line('<rect x="%d" y="%d" width="%d" height="%d" rx="8" fill="#%s" stroke="#%s"/>' % [x,r.position.y,r.size.x,r.size.y,style.bg_color.to_html(false),style.border_color.to_html(false)])
			alignment = "middle"
			x = r.get_center().x
		if node.text.is_empty():
			continue
		var size = node.get_theme_font_size("font_size")
		var lines = node.text.split("\n")
		var y = r.get_center().y + size * (0.35 - (lines.size()-1)*0.63)
		for line in lines:
			file.store_line('<text x="%d" y="%d" font-size="%d" text-anchor="%s" fill="#%s">%s</text>' % [x,y,size,alignment,node.get_theme_color("font_disabled_color" if node is Button and node.disabled else "font_color").to_html(false),line.xml_escape()])
			y += size * 1.26
	file.store_line("</svg>")
	file.close()
	quit()
