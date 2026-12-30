extends SceneTree
## Fotografie di Marte e Venere: xvfb-run godot --path . -s tests/foto_pianeti.gd -- LARGxALT cartella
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
	main.modo = "locale"
	main.scelte.gioco = "marte"
	main._prepara()
	await scatta("p1_prepara_marte")
	main.scelte.posti[0].tipo = "ia2"
	main._nuova_partita()
	main.m.s.giocatori[0].ia = false
	main.tav.locali = [0]
	await scatta("p2_marte_inizio")
	fino("azione", 3)
	await scatta("p3_marte_azione")
	main.tav.locali = [0, 1]
	fino("disperdi", 3, -1)
	await scatta("p4_marte_disperdi")
	main.tav.lente_clima()
	await scatta("p5_marte_clima")
	main.tav.chiudi()
	main.tav.locali = [0]
	fino("zzz", 99)
	main._fine()
	await scatta("p6_marte_fine")
	main.scelte.gioco = "venere"
	main._prepara()
	main._nuova_partita()
	main.m.s.giocatori[0].ia = false
	main.tav.locali = [0]
	fino("azione", 4)
	await scatta("p7_venere")
	main._regole()
	var rg = main.get_child(main.get_child_count() - 1)
	rg.sez = "pianeti"
	rg.pag = 2
	rg._disegna()
	await scatta("p8_regole_pianeti")
	quit()
