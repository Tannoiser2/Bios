extends SceneTree
func _init() -> void:
	root.size = Vector2i(1920, 1080)
	_giro.call_deferred()
func scatta(n: String) -> void:
	for i in 20:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("/tmp/foto/tut_%s.jpg" % n, .88)
func _giro() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main._tutorial()
	await scatta("1")
	# prova la mossa consigliata e due giri
	for i in 3:
		var k: int = main.guida.consigliata
		if k >= 0:
			main._scelta_locale(k)
		await scatta("%d" % (i + 2))
	quit()
