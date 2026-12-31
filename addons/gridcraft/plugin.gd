@tool
extends EditorPlugin

func _enter_tree():
	add_custom_type("GridCraftBoard", "Node", preload("board.gd"), get_editor_interface().get_base_control().get_theme_icon("GridContainer", "EditorIcons"))

func _exit_tree():
	remove_custom_type("GridCraftBoard")
