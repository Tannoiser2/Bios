extends SceneTree
func _init() -> void:
	var t0 := Time.get_ticks_msec()
	var vinti := {}
	for n in range(6):
		var m := OriMotore.new()
		var np := 2 + n % 3
		var gg := []
		for i in np:
			gg.append({"col": ["B", "W", "O", "G"][i], "nome": "IA%d" % i, "ia": true, "liv": 1 + (i + n) % 3})
		m.nuova({"giocatori": gg, "seme": 100 + n})
		var passi := 0
		while not m.s.fine and passi < 6000:
			var g := m.chi_sceglie()
			if g < 0:
				print("bloccato ", m.s.coda)
				break
			m.scegli(OriIA.scegli(m, int(m.s.giocatori[g].liv)))
			passi += 1
		var cl: Array = m.s.classifica
		var r := []
		for d in cl:
			r.append("%s:%d" % [m.nome(int(d.g)), int(d.totale)])
		print("partita %d (%dp): turni %d, giro %d, passi %d, fine=%s %s  epoca %d  %s" % [n, np, m.s.turno, m.s.giro, passi, m.s.fine, m.s.perche, m.s.epoca, " ".join(r)])
	print("tempo ", Time.get_ticks_msec() - t0, " ms")
	quit()
