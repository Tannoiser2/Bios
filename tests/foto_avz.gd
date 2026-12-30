extends SceneTree
var main
func _init() -> void:
	_giro.call_deferred()
func scatta(n: String) -> void:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("/tmp/favz/%s.jpg" % n, .85)
func _giro() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/favz")
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await create_timer(0.8).timeout
	main._origins(false)
	var om: OriMain = main.ori
	om.scelte.avanzato = true
	om.scelte.posti[0].tipo = "ia2"
	om.prepara()
	await scatta("prepara")
	om._nuova()
	om.set_process(false)
	var m: OriMotore = om.m
	var passi := 0
	var chi := -1
	while not m.s.fine and passi < 6000:
		passi += 1
		var g := m.chi_sceglie()
		m.scegli(OriIA.scegli(m, int(m.s.giocatori[g].liv)))
		for v in m.s.giocatori.size():
			if m.n_invenzioni(v) >= 2:
				chi = v
		if chi >= 0:
			break
	print("chi=", chi, " passi=", passi)
	om.tav.aggiorna(m)
	await scatta("tavolo")
	om.tav.tableau(maxi(chi, 0))
	await scatta("tableau")
	om.tav.chiudi()
	var trovato := false
	while not m.s.fine and passi < 8000:
		var g2 := m.chi_sceglie()
		if m.s.rich.get("tipo", "") == "attivita" and m.slot_corrente(g2).has("iv"):
			om.tav.locali = [g2]
			trovato = true
			break
		m.scegli(OriIA.scegli(m, int(m.s.giocatori[g2].liv)))
		passi += 1
	print("slot invenzione trovato: ", trovato)
	om.tav.aggiorna(m)
	await scatta("attivita_inv")
	om.regole(6)
	await scatta("regole")
	quit()
