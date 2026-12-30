extends SceneTree
## Fotografa a metà di un'animazione: avanza la partita di una decisione e scatta dopo 0,25 s.
var main
func _init() -> void:
	root.size = Vector2i(1920, 1080)
	_giro.call_deferred()
func scatta(n: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("/tmp/fanim/%s.jpg" % n, .85)
func _giro() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/fanim")
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.modo = "locale"
	main.scelte.posti = [{"col": "W", "tipo": "ia2"}, {"col": "B", "tipo": "ia2"}, {"col": "G", "tipo": "ia2"}, {"col": "O", "tipo": "nessuno"}]
	main.scelte["gioco"] = "achterbahn"
	main._avvia_preparata()
	await process_frame
	print("gioco ", main.m.s.get("gioco"))
	var foto := 0
	var mosse := 0
	while foto < 6 and mosse < 3000 and not main.m.s.fine:
		var prima := JSON.stringify([main.m.s.esagoni.map(func(e): return [e.q, e.r, e.E.size(), e.C.size()])])
		var r: Dictionary = main.m.s.rich
		main._applica(int(r.g), IA.scegli(main.m, 1))
		mosse += 1
		var dopo := JSON.stringify([main.m.s.esagoni.map(func(e): return [e.q, e.r, e.E.size(), e.C.size()])])
		if prima != dopo and (mosse % 7 == 0 or r.tipo == "disperdi"):
			await create_timer(0.22).timeout
			await scatta("%02d_%s" % [foto, r.tipo])
			foto += 1
			await create_timer(1.0).timeout
	quit()
