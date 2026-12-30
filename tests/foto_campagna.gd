extends SceneTree
## Fotografie della campagna: xvfb-run godot --path . -s tests/foto_campagna.gd -- LARGxALT cartella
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
func _giro() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.modo = "locale"
	main.scelte.gioco = "achterbahn"
	main.scelte.campagna = true
	main.scelte.lunga = true
	main._prepara()
	main.scelte.posti[0].genesi = {"macro": "anfibi", "punti": 7, "organi": {"G": 2, "B": 1}, "bianchi": ["G"], "bionti": {"R": 1}, "endo": ["G"]}
	main._prepara()
	await scatta("c1_prepara")
	main._genesi(0)
	await scatta("c2_genesi")
	main.scelte.gioco = "marte"
	main._genesi(0)
	await scatta("c3_genesi_solo")
	main.scelte.gioco = "achterbahn"
	main._nuova_partita()
	main.tav.locali = []
	var lim := 4000
	while lim > 0 and not main.m.s.fine:
		lim -= 1
		main.m.scegli(main.m.chi_sceglie(), IA.scegli(main.m, 1))
	main._fine()
	await scatta("c4_fine")
	main._regole()
	var rg = main.get_child(main.get_child_count() - 1)
	rg.sez = "campagna"
	rg.pag = 1
	rg._disegna()
	await scatta("c5_regole")
	quit()
