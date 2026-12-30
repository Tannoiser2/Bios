extends SceneTree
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
	root.get_texture().get_image().save_jpg("/tmp/foto/posti_%dx%d_%s.jpg" % [dim.x, dim.y, n], .85)
func _giro() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.modo = "locale"
	main.scelte.posti = [{"col": "W", "tipo": "ia3", "nome": "Darwin"}, {"col": "B", "tipo": "ia2"}, {"col": "O", "tipo": "nessuno"}, {"col": "G", "tipo": "ia1"}]
	main._prepara()
	await scatta("1_prepara")
	main._avvia_preparata()
	await create_timer(6.0).timeout
	await scatta("2_solo_ia")
	print("giocatori: ", main.m.s.giocatori.map(func(p): return [p.nome, p.col, p.ia]), " turno ", main.m.s.turno)
	quit()
