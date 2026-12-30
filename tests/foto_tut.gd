extends SceneTree
## Schermate dei tutorial di Origins e Genesis e del menu della trilogia; gioca il tutorial seguendo i consigli.
var main
var cartella := "/tmp/ftut"
func _init() -> void:
	_giro.call_deferred()
func scatta(n: String) -> void:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("%s/%s.jpg" % [cartella, n], .85)
func _giro() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		cartella = args[0]
	DirAccess.make_dir_recursive_absolute(cartella)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await create_timer(0.8).timeout
	main._sotto_menu = ""
	main._menu()
	await scatta("menu")
	main._sotto_menu = "ori"
	main._menu()
	await scatta("menu_ori")
	# ---------------- Origins
	main._origins(false, {}, "", "tutorial_av" if cartella.ends_with("_av") else "tutorial")
	await scatta("ori_intro1")
	var om: OriMain = main.ori
	om.tutorial_intro(2)
	await scatta("ori_intro3")
	om._avvia_tutorial()
	om.set_process(false)
	await scatta("ori_fase")
	om.tav.chiudi()
	await scatta("ori_tavolo1")
	var m: OriMotore = om.m
	var foto := 0
	var passi := 0
	var tipi := {}
	var t0 := Time.get_ticks_msec()
	while not m.s.fine and passi < 30000:
		passi += 1
		var g := m.chi_sceglie()
		if g == 0:
			om.tav.aggiorna(m)
			var k: int = om.tav.consiglio
			if k < 0:
				k = 0
			var tp := str(m.s.rich.tipo)
			if not tipi.has(tp) and foto < 10:
				tipi[tp] = true
				om.tav.chiudi()
				om.tav.aggiorna(m)
				om.tav.chiudi()
				await scatta("ori_%02d_%s" % [foto, tp])
				foto += 1
			m.scegli(k)
		else:
			m.scegli(OriIA.scegli(m, int(m.s.giocatori[g].liv)))
	print("ORIGINS tutorial: fine=", m.s.fine, " passi=", passi, " ms=", Time.get_ticks_msec() - t0, " classifica=", m.s.classifica)
	om.tav.aggiorna(m)
	om._fine()
	await scatta("ori_fine")
	om.esci.emit()
	await create_timer(0.3).timeout
	# ---------------- Genesis
	main._genesis(false, "", "tutorial")
	await scatta("gen_intro1")
	var gm: GenMain = main.gen
	gm._avvia_tutorial()
	gm.set_process(false)
	await scatta("gen_fase")
	gm.tav.chiudi()
	var n: GenMotore = gm.m
	foto = 0
	passi = 0
	tipi = {}
	t0 = Time.get_ticks_msec()
	while not n.s.fine and passi < 30000:
		passi += 1
		var g2 := n.chi_sceglie()
		if g2 < 0:
			break
		if g2 == 0:
			gm.tav.aggiorna(n)
			var k2: int = gm.tav.consiglio
			if k2 < 0:
				k2 = 0
			var tp2 := str(n.s.rich.tipo)
			if not tipi.has(tp2) and foto < 8:
				tipi[tp2] = true
				gm.tav.chiudi()
				gm.tav.aggiorna(n)
				gm.tav.chiudi()
				await scatta("gen_%02d_%s" % [foto, tp2])
				foto += 1
			n.scegli(k2)
		else:
			n.scegli(GenIA.scegli(n, int(n.s.giocatori[g2].liv)))
	print("GENESIS tutorial: fine=", n.s.fine, " passi=", passi, " ms=", Time.get_ticks_msec() - t0)
	gm.tav.aggiorna(n)
	await scatta("gen_ultimo")
	quit()
