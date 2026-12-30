extends SceneTree
## Fotografia del menu iniziale: xvfb-run godot --path . -s tests/foto_menu.gd -- LARGxALT cartella
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var p := a[0].split("x")
	root.size = Vector2i(int(p[0]), int(p[1]))
	DirAccess.make_dir_recursive_absolute(a[1])
	_giro.call_deferred(a)
func _giro(a) -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.salvata = "x"
	main._menu()
	for i in 20:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("%s/%s_menu.jpg" % [a[1], a[0]], .88)
	quit()
