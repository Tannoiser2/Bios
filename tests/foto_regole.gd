extends SceneTree
var main
func _init() -> void:
	_giro.call_deferred()
func scatta(n: String) -> void:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/freg/%s.png" % n)
func _giro() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/freg")
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await create_timer(0.8).timeout
	main._origins(false)
	var om: OriMain = main.ori
	om.scelte.avanzato = true
	om.scelte.posti[0].tipo = "ia2"
	om.prepara()
	om._nuova()
	om.set_process(false)
	var m: OriMotore = om.m
	var passi := 0
	await scatta("inizio")
	while not m.s.fine and passi < 9000:
		passi += 1
		var g := m.chi_sceglie()
		m.scegli(OriIA.scegli(m, 1))
		if int(m.s.get("epoca", 1)) >= 3 and m.n_invenzioni(0) >= 1:
			break
	print("passi=", passi, " epoca=", m.s.get("epoca"))
	om.tav.aggiorna(m)
	await scatta("tavolo")
	om.tav.tableau(0)
	await scatta("tableau")
	om.tav.chiudi()
	quit()
