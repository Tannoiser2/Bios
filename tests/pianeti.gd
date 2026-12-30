extends SceneTree
## Partite IA su Marte (solitario) e Venere (pianta contro animale e fra animali). PARTITE, LIV.
func _init() -> void:
	var n := int(OS.get_environment("PARTITE")) if OS.get_environment("PARTITE") != "" else 3
	var liv := int(OS.get_environment("LIV")) if OS.get_environment("LIV") != "" else 2
	var prove := [["marte", ["G", "W"]], ["venere", ["G", "B"]], ["venere", ["G", "O", "W"]], ["marte", ["G", "O"]], ["venere", ["G", "B", "O", "W"]]]
	for k in n:
		var pr: Array = prove[k % prove.size()]
		var t0 := Time.get_ticks_msec()
		var m := Motore.new()
		var gg := []
		for c in pr[1]:
			gg.append({"col": c, "nome": c, "ia": true, "liv": liv})
		m.nuova({"giocatori": gg, "seme": 300 + k, "gioco": pr[0]})
		var passi := 0
		var tipi := {}
		while not m.s.fine and passi < 20000:
			passi += 1
			var r: Dictionary = m.s.rich
			tipi[r.tipo] = int(tipi.get(r.tipo, 0)) + 1
			var g := m.chi_sceglie()
			if not m.scegli(g, IA.scegli(m, liv)):
				print("ERRORE scelta rifiutata ", r.tipo)
				break
		var testo := ""
		for d in m.s.get("classifica", []):
			testo += "%s=%d(m%d) " % [m.s.giocatori[int(d.g)].col, int(d.totale), int(d.mappa)]
		print("%s %s: %d scelte, turno %d era %d, %s, mari %d  %s  %s  %.1fs" % [pr[0], str(pr[1]), passi, int(m.s.turno), int(m.s.era), m.s.get("perche", "?"), m.mari(), testo, m.s.get("verdetto", ""), (Time.get_ticks_msec() - t0) / 1000.0])
		if OS.get_environment("TIPI") != "":
			print("   ", tipi)
		if OS.get_environment("DIARIO") != "":
			for x in m.s.diario:
				print("   ", x)
	quit()
