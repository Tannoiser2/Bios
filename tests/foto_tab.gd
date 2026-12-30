extends SceneTree
## Fine partita da un LOG: schermata dei risultati e «Rivedi il tabellone».
func _init() -> void:
	_giro.call_deferred()
func scatta(n: String) -> void:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("/tmp/ftab/%s.jpg" % n, .8)
func _giro() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/ftab")
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await create_timer(1.0).timeout
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("/tmp/logbios.json"))
	var m := Motore.new()
	m.carica_stato(d.finale)
	m.s.storia = d.storia
	main.m = m
	main._fine()
	await scatta("fine")
	main._rivedi_tabellone()
	await create_timer(1.0).timeout
	await scatta("tab_finale")
	for b in main.strato.find_children("*", "Button", true, false):
		if b.text == "Turno precedente":
			for i in 4:
				b.pressed.emit()
			break
	await create_timer(2.5).timeout
	await scatta("tab_prec")
	for b in main.strato.find_children("*", "Button", true, false):
		if b.text == "" and b.flat:
			b.pressed.emit()
			break
	await create_timer(1.0).timeout
	await scatta("tab_carte")
	quit()
