extends SceneTree
## Torneo: IA nuova (posto "N") contro IA vecchia. PARTITE, LIV, NP (giocatori), PESI (json che modifica IA.W).
func _init() -> void:
	var n := int(OS.get_environment("PARTITE")) if OS.get_environment("PARTITE") != "" else 20
	var liv := int(OS.get_environment("LIV")) if OS.get_environment("LIV") != "" else 2
	var np := int(OS.get_environment("NP")) if OS.get_environment("NP") != "" else 2
	var seme := int(OS.get_environment("SEME")) if OS.get_environment("SEME") != "" else 500
	var gioco := OS.get_environment("GIOCO") if OS.get_environment("GIOCO") != "" else "dente"
	if OS.get_environment("PESI") != "":
		var d: Dictionary = JSON.parse_string(OS.get_environment("PESI"))
		for k in d:
			IA.W[k] = float(d[k])
	var vinte := 0.0
	var diff := 0.0
	var pn := 0.0
	var pv := 0.0
	var t0 := Time.get_ticks_msec()
	for k in n:
		var m := Motore.new()
		var cols := ["G", "O", "B", "W"]
		var gg := []
		var nuovo := k % np
		for i in np:
			gg.append({"col": cols[(i + k / np) % 4], "nome": "N" if i == nuovo else "V", "ia": true, "liv": liv})
		m.nuova({"giocatori": gg, "seme": seme + k / np, "gioco": gioco})
		seed(seme * 7 + k)
		var passi := 0
		while not m.s.fine and passi < 20000:
			passi += 1
			var g := m.chi_sceglie()
			var i := IA.scegli(m, liv) if g == nuovo else IAVecchia.scegli(m, liv)
			if not m.scegli(g, i):
				print("ERRORE")
				break
		var cl: Array = m.s.classifica
		var best_v := -1
		var mio := 0
		for d in cl:
			if int(d.g) == nuovo:
				mio = int(d.totale)
			else:
				best_v = maxi(best_v, int(d.totale))
		pn += mio
		pv += best_v
		if mio > best_v:
			vinte += 1.0
		elif mio == best_v:
			vinte += 0.5
		diff += mio - best_v
	print("RISULTATO vinte %.1f/%d  diff media %.2f  nuova %.1f  vecchia(migliore) %.1f  %.0fs" % [vinte, n, diff / n, pn / n, pv / n, (Time.get_ticks_msec() - t0) / 1000.0])
	quit()
