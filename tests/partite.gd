extends SceneTree
## Partite automatiche fra IA: controlla che il gioco arrivi sempre in fondo senza errori.
func _init() -> void:
	var n := int(OS.get_environment("PARTITE")) if OS.get_environment("PARTITE") != "" else 3
	var liv := int(OS.get_environment("LIV")) if OS.get_environment("LIV") != "" else 2
	var gioco := OS.get_environment("GIOCO") if OS.get_environment("GIOCO") != "" else "dente"
	var vinte := {}
	for k in n:
		var t0 := Time.get_ticks_msec()
		var m := Motore.new()
		var cols := ["G", "O", "B", "W"]
		cols.shuffle()
		var np := 2 + (k % 3)
		var gg := []
		for i in np:
			gg.append({"col": cols[i], "nome": cols[i], "ia": not (i == 0 and OS.get_environment("UMANO") != ""), "liv": liv})
		m.nuova({"giocatori": gg, "seme": 1000 + k, "gioco": gioco})
		var passi := 0
		while not m.s.fine and passi < 20000:
			passi += 1
			var g := m.chi_sceglie()
			var i := IA.scegli(m, liv)
			if not m.scegli(g, i):
				print("ERRORE scelta rifiutata ", m.s.rich.tipo)
				break
		var cl: Array = m.s.get("classifica", [])
		var testo := ""
		for d in cl:
			testo += "%s=%d(m%d f%d a%d e%d) " % [m.s.giocatori[int(d.g)].col, int(d.totale), int(d.mappa), int(d.fossili), int(d.archivio), int(d.emozioni)]
		print("partita %d: %d giocatori, %d scelte, turno %d, %s %.1fs  %s" % [k, np, passi, int(m.s.turno), m.s.get("perche", "?"), (Time.get_ticks_msec() - t0) / 1000.0, testo])
		if not cl.is_empty():
			var c: String = m.s.giocatori[int(cl[0].g)].col
			vinte[c] = int(vinte.get(c, 0)) + 1
	print("vittorie per colore: ", vinte)
	quit()
