extends SceneTree
## Rivede le mosse dei continenti di un LOG: fotografa durante l'animazione fra un turno e l'altro.
func _init() -> void:
	root.size = Vector2i(1600, 700)
	_giro.call_deferred()
func scatta(n: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("/tmp/flog/%s.jpg" % n, .8)
func _giro() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/flog")
	UI.tema()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("/tmp/logbios.json"))
	var m := Motore.new()
	m.carica_stato(d.finale)
	var mp := Mappa.new()
	root.add_child(mp)
	mp.size = Vector2(1600, 700)
	var st: Array = d.storia
	var prima := true
	for i in st.size():
		var x: Dictionary = st[i]
		for k in m.s.esagoni.size():
			for r in ["P", "E", "C"]:
				m.s.esagoni[k][r] = []
			for cr in x.mappa[k]:
				m.s.esagoni[k][cr[2]].append({"g": int(cr[0]), "f": cr[1], "p": false})
			var gg: Array = x.geo[k]
			m.s.esagoni[k].q = int(gg[0])
			m.s.esagoni[k].r = int(gg[1])
			m.s.esagoni[k].d = str(gg[2])
			m.s.esagoni[k].cop = bool(gg[3])
		m.s.ris = x.ris.duplicate()
		mp.imposta(m)
		if prima:
			prima = false
			await create_timer(0.3).timeout
			continue
		for t in [0.0, 0.35, 0.8, 2.0]:
			await create_timer(t if t == 0.0 else (t - ([0.0, 0.35, 0.8, 2.0][[0.0, 0.35, 0.8, 2.0].find(t) - 1]))).timeout
			await scatta("t%02d_%.2f" % [int(x.turno), t])
	quit()
