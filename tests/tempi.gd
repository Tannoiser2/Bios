extends SceneTree
func _init() -> void:
	for np in [2, 4]:
		var m := Motore.new()
		var gg := []
		for i in np:
			gg.append({"col": ["G","O","B","W"][i], "nome": str(i), "ia": true, "liv": 3})
		m.nuova({"giocatori": gg, "seme": 11})
		var mx := 0
		var tot := 0
		var nd := 0
		while not m.s.fine:
			var t0 := Time.get_ticks_msec()
			var i := IA.scegli(m, 3)
			var dt := Time.get_ticks_msec() - t0
			mx = maxi(mx, dt); tot += dt; nd += 1
			m.scegli(m.chi_sceglie(), i)
		print("np %d: decisione max %d ms, media %d ms, partita %.1fs" % [np, mx, tot / nd, tot / 1000.0])
	quit()
