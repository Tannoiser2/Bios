extends SceneTree
func _init() -> void:
	_giro.call_deferred()
func scatta(n: String) -> void:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/flib/%s.png" % n)
func _giro() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/flib")
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await create_timer(0.8).timeout
	var gioco: String = OS.get_environment("GIOCO")
	if gioco == "mega":
		main._regole()
	elif gioco == "gen":
		main._genesis(false, "", "regole")
	else:
		main._origins(false, {}, "", "regole")
	await create_timer(0.5).timeout
	var lib: Libro = null
	for n in root.find_children("*", "Libro", true, false):
		lib = n
	print("pagine=", lib.pagine.size(), " capitoli=", lib.capitoli.size())
	await scatta(gioco + "_indice")
	var lista: Array = OS.get_environment("PAG").split(",")
	for p in lista:
		lib.vai(int(p))
		await scatta("%s_p%s" % [gioco, p])
	var peggio := 0.0
	for i in lib.pagine.size():
		for e in lib.pagine[i].el:
			var fine: float = float(e.y) + float(e.h)
			if fine > lib._area_h() + 1:
				print("TROPPO pagina ", i, " ", e.b.k, " ", fine, ">", lib._area_h())
			peggio = maxf(peggio, fine / lib._area_h())
	print("riempimento massimo ", peggio)
	quit()
