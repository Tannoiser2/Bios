extends SceneTree
## Fotografie dell'interfaccia: xvfb-run godot --path . -s tests/foto.gd -- LARGxALT cartella
var main
var cart := ""
var pref := ""
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var p := a[0].split("x")
	cart = a[1]
	pref = a[0]
	DirAccess.make_dir_recursive_absolute(cart)
	root.size = Vector2i(int(p[0]), int(p[1]))
	_giro.call_deferred()
func scatta(n: String) -> void:
	for i in 20:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("%s/%s_%s.jpg" % [cart, pref, n], .88)
## gioca con l'IA finché il giocatore 0 deve fare una scelta del tipo indicato (dal turno t)
func fino(tipo: String, t: int) -> void:
	var lim := 3000
	while lim > 0 and not main.m.s.fine:
		lim -= 1
		var r: Dictionary = main.m.s.rich
		if int(r.g) == 0 and r.tipo == tipo and int(main.m.s.turno) >= t:
			break
		main.m.scegli(int(r.g), IA.scegli(main.m, 2))
	main.tav.aggiorna(main.m)
func _giro() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await scatta("1_splash")
	main._menu()
	await scatta("2_menu")
	main.modo = "locale"
	main.scelte.n = 4
	if OS.get_environment("GIOCO") != "":
		main.scelte.gioco = OS.get_environment("GIOCO")
	main._prepara()
	await scatta("3_prepara")
	main.scelte.posti[0].tipo = "ia2"
	main._nuova_partita()
	main.m.s.giocatori[0].ia = false
	main.tav.locali = [0]
	await scatta("4_gioco")
	fino("azione", 3)
	await scatta("5_azione_t3")
	main.tav.tableau(0)
	await scatta("6_tableau")
	main.tav.chiudi()
	fino("disperdi", 2)
	await scatta("7_disperdi")
	var o: Array = main.m.s.rich.opz
	for k in o.size():
		if o[k].k == "muta" or o[k].k == "metti":
			pass
	main._regole()
	await scatta("8_regole")
	var r = main.get_child(main.get_child_count() - 1)
	r.pag = 10
	r._disegna()
	await scatta("9_regole11")
	if OS.get_environment("GIOCO") == "achterbahn":
		for pg in [17, 18, 20, 22, 24]:
			r.pag = pg
			r._disegna()
			await scatta("9_regole%d" % (pg + 1))
	r.queue_free()
	if OS.get_environment("GIOCO") == "achterbahn":
		main.tav.lente_serbatoio()
		await scatta("9b_serbatoio")
		main.tav.lente_bio(30)
		await scatta("9c_biosfera")
		main.tav.chiudi()
	fino("zzz", 99)
	main._fine()
	await scatta("10_fine")
	quit()
