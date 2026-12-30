extends SceneTree
## Schermate di Bios: Genesis: preparazione, tavolo, finestre, fine partita.
var main
func _init() -> void:
	_giro.call_deferred()
func scatta(n: String) -> void:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("/tmp/fgen/%s.jpg" % n, .85)
func _giro() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/fgen")
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await create_timer(0.8).timeout
	main._menu()
	await scatta("menu")
	main._genesis(false)
	await scatta("prepara")
	var gm: GenMain = main.gen
	gm.scelte.posti[0].tipo = "umano"
	gm._nuova()
	gm.set_process(false)
	var m: GenMotore = gm.m
	# avanza con l'IA fino al turno 6 circa, poi una decisione umana
	var passi := 0
	while not m.s.fine and passi < 4000 and int(m.s.turno) < 7:
		passi += 1
		m.scegli(GenIA.scegli(m, 2))
	while not m.s.fine and m.chi_sceglie() != 0 and passi < 6000:
		passi += 1
		m.scegli(GenIA.scegli(m, 2))
	gm.tav.aggiorna(m)
	await scatta("tavolo")
	gm.tav.tableau(0)
	await scatta("tableau")
	gm.tav.chiudi()
	var ks: Array = gm.tav._bersagli.keys()
	if not ks.is_empty():
		gm.tav._tocca_bersaglio(ks[0])
		await scatta("bersaglio")
		gm.tav.chiudi()
	gm.tav.lente_eventi()
	await scatta("eventi")
	gm.tav.chiudi()
	while not m.s.fine and passi < 20000:
		passi += 1
		m.scegli(GenIA.scegli(m, 2))
	gm.tav.aggiorna(m)
	gm._fine()
	await scatta("fine")
	gm.regole(3)
	await scatta("regole")
	quit()
