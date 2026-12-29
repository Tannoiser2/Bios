extends SceneTree
func _init() -> void:
	var cont := {}
	var specie := 0.0
	var n := 6
	for k in n:
		var m := Motore.new()
		var gg := []
		for i in 3:
			gg.append({"col": ["G","O","B","W"][i], "nome": str(i), "ia": true, "liv": 2})
		m.nuova({"giocatori": gg, "seme": 77 + k})
		while not m.s.fine:
			var g := m.chi_sceglie()
			var i := IA.scegli(m, 2)
			if m.s.rich.tipo == "azione":
				var o: Dictionary = m.s.rich.opz[i]
				var key: String = o.k + ("_spec" if o.get("spec", "") != "" else "")
				cont[key] = int(cont.get(key, 0)) + 1
			m.scegli(g, i)
		for g in 3:
			specie += m.s.giocatori[g].specie.size()
		print(m.s.classifica.map(func(d): return [d.totale, d.mappa, d.fossili, d.emozioni]))
	print(cont, " specie medie a fine: ", specie / (n * 3))
	quit()
