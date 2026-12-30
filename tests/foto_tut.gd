extends SceneTree
## Tutorial: fotografa varie decisioni lungo la partita (usa sempre la mossa consigliata).
var dim := Vector2i(1920, 1080)
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0:
		var p := a[0].split("x")
		dim = Vector2i(int(p[0]), int(p[1]))
	root.size = dim
	_giro.call_deferred()
func scatta(n: String) -> void:
	for i in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("/tmp/foto/tut_%dx%d_%s.jpg" % [dim.x, dim.y, n], .85)
func _giro() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main._tutorial(OS.get_environment("GIOCO") if OS.get_environment("GIOCO") != "" else "dente")
	var foto := 0
	var mosse := 0
	while not main.m.s.fine and mosse < 400:
		var r: Dictionary = main.m.s.rich
		if r.is_empty():
			await process_frame
			continue
		if main.m.s.giocatori[int(r.g)].ia:
			var k := IA.scegli(main.m, 1)
			main._applica(int(r.g), k)
		else:
			if foto < 8 and (mosse % 3 == 0 or r.tipo != "azione"):
				await scatta("%02d_%s" % [foto, r.tipo])
				foto += 1
			main._scelta_locale(main.guida.consigliata)
		mosse += 1
	print("fine tutorial: turno ", main.m.s.turno, " mosse ", mosse, " fine ", main.m.s.fine)
	quit()
