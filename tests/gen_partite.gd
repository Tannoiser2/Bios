extends SceneTree
## Partite di Bios: Genesis tutte IA, per trovare errori e vedere statistiche.
func _init() -> void:
	var n_partite := 30
	var vinti := {}
	var macro := 0
	var turni := 0
	var tempo := Time.get_ticks_msec()
	for i in n_partite:
		var n := 2 + i % 3
		var cfg := {"giocatori": [], "seme": 1000 + i}
		var cols := ["R", "Y", "G", "B"]
		for j in n:
			cfg.giocatori.append({"col": cols[j], "nome": "IA" + cols[j], "ia": true, "liv": 2})
		var m := GenMotore.new()
		m.nuova(cfg)
		var passi := 0
		while not m.s.fine and passi < 20000:
			passi += 1
			var k := GenIA.scegli(m, 2)
			m.scegli(k)
		if not m.s.fine:
			print("partita %d bloccata a %s %s" % [i, m.s.fase, str(m.s.rich)])
			continue
		var w: String = m.col(int(m.s.classifica[0].g))
		vinti[w] = int(vinti.get(w, 0)) + 1
		turni += int(m.s.turno)
		for id in m.s.org:
			if m.s.org[id].tipo == "mac":
				macro += 1
		var pts := []
		for c in m.s.classifica:
			pts.append("%s %d" % [m.col(int(c.g)), int(c.totale)])
		print("partita %d (%d gioc.): turni %d, %s, %s" % [i, n, int(m.s.turno), m.s.perche, ", ".join(pts)])
	print("vittorie ", vinti, " macro vivi ", macro, " turni medi ", turni / float(n_partite), " ms ", Time.get_ticks_msec() - tempo)
	quit()
