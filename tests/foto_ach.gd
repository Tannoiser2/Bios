extends SceneTree
## Fotografie del gioco Achterbahn: xvfb-run godot --path . -s tests/foto_ach.gd -- LARGxALT cartella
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
func fino(tipo: String, t: int, g := 0) -> void:
	var lim := 3000
	while lim > 0 and not main.m.s.fine:
		lim -= 1
		var r: Dictionary = main.m.s.rich
		if (g < 0 or int(r.g) == g) and r.tipo == tipo and int(main.m.s.turno) >= t:
			break
		main.m.scegli(int(r.g), IA.scegli(main.m, 2))
	main.tav.aggiorna(main.m)
func _giro() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main._menu()
	await scatta("a1_menu")
	main.modo = "locale"
	main.scelte.gioco = "achterbahn"
	main._prepara()
	await scatta("a2_prepara")
	main.scelte.posti[0].tipo = "ia2"
	main._nuova_partita()
	main.m.s.giocatori[0].ia = false
	main.tav.locali = [0]
	await scatta("a3_gioco")
	fino("azione", 4)
	await scatta("a4_azione_t4")
	main.tav.tableau(0)
	await scatta("a5_tableau")
	main.tav.chiudi()
	main.tav.lente_clima()
	await scatta("a6_clima")
	main.tav.chiudi()
	main.tav.lente_evento(int(main.m.s.carta))
	await scatta("a7_evento")
	main.tav.chiudi()
	main.tav.locali = [0, 1, 2, 3]
	fino("medea", 2, -1)
	await scatta("a8_medea")
	fino("disperdi", 5, -1)
	await scatta("a9_disperdi")
	main.tav.locali = [0]
	main._regole()
	var rg = main.get_child(main.get_child_count() - 1)
	rg.sez = "ach"
	rg.pag = 2
	rg._disegna()
	await scatta("a11_regole_serbatoio")
	rg.pag = 4
	rg._disegna()
	await scatta("a12_regole_biomi")
	rg._indice = true
	rg._disegna()
	await scatta("a13_regole_indice")
	rg.queue_free()
	fino("zzz", 99)
	main._fine()
	await scatta("a10_fine")
	main._tutorial("achterbahn")
	await scatta("a14_tutorial")
	quit()
