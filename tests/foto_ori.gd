extends SceneTree
## Schermate di Bios: Origins: menu, preparazione, tavolo, finestre, fine partita.
var main
func _init() -> void:
	_giro.call_deferred()
func scatta(n: String) -> void:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("/tmp/fori/%s.jpg" % n, .85)
func _giro() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/fori")
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await create_timer(0.8).timeout
	main._sotto_menu = ""
	main._menu()
	await scatta("menu")
	main._origins(false)
	await scatta("prepara")
	var om: OriMain = main.ori
	om.scelte.posti[0].tipo = "umano"
	om.scelte.posti[3].tipo = "ia2"
	om._nuova()
	om.set_process(false)
	var m: OriMotore = om.m
	var passi := 0
	while not m.s.fine and passi < 4000 and int(m.s.giro) < 5:
		passi += 1
		m.scegli(OriIA.scegli(m, 2))
	# una decisione del giocatore 0 nelle attività con bersagli sulla mappa
	while not m.s.fine and passi < 6000 and not (m.chi_sceglie() == 0 and m.s.rich.tipo == "bersaglio"):
		passi += 1
		m.scegli(OriIA.scegli(m, 2))
	om.tav.aggiorna(m)
	await scatta("tavolo")
	om.tav.tableau(0)
	await scatta("tableau")
	om.tav.chiudi()
	var c := m.cima()
	if c.get("t", "") == "sfida":
		om.tav.lente_sfida(int(c.e), int(c.i))
		await scatta("sfida")
		om.tav.chiudi()
	om.tav.lente_filosofia()
	await scatta("filosofia")
	om.tav.chiudi()
	om.tav.lente_esagono(4)
	await scatta("esagono")
	om.tav.chiudi()
	om.tav.mappa._zoom_a(Vector2(600, 400), 2.2)
	await scatta("zoom")
	om.tav.mappa.adatta()
	while not m.s.fine and passi < 20000:
		passi += 1
		m.scegli(OriIA.scegli(m, 2))
	om.tav.aggiorna(m)
	om._fine()
	await scatta("fine")
	om._rivedi(1)
	await scatta("rivedi")
	om.regole(3)
	await scatta("regole")
	quit()
