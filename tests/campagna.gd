extends SceneTree
## Partite IA in campagna (risultati di Bios: Genesis inventati): Achterbahn lunga a 3 e solitario su Marte.
func _init() -> void:
	var prove := [
		["achterbahn", true, [{"col": "W", "genesi": {"macro": "anfibi", "punti": 7, "organi": {"G": 2, "B": 1}, "bianchi": ["G"], "bionti": {"R": 1, "B": 1}, "endo": ["G"]}},
			{"col": "B", "genesi": {"macro": "trilobiti", "punti": 5, "organi": {"Y": 2}, "bionti": {"Y": 1}}},
			{"col": "G", "genesi": {}}]],
		["dente", false, [{"col": "O", "genesi": {"macro": "brachiopodi", "punti": 4, "organi": {"B": 1}, "bionti": {"G": 1}}}, {"col": "G", "genesi": {"macro": "muschi", "punti": 6, "organi": {"G": 1}}}]],
		["marte", false, [{"col": "W", "genesi": {"macro": "anfibi", "vinto": true, "bionti": {"R": 1, "Y": 1}}}, {"col": "G", "genesi": {}}]],
		["marte", false, [{"col": "B", "genesi": {"macro": "insetti", "vinto": false}}, {"col": "G", "genesi": {}}]],
	]
	for k in prove.size():
		var pr: Array = prove[k]
		var m := Motore.new()
		var gg := []
		for x in pr[2]:
			gg.append({"col": x.col, "nome": x.col, "ia": true, "liv": 2, "genesi": x.genesi})
		m.nuova({"giocatori": gg, "seme": 900 + k, "gioco": pr[0], "campagna": true, "lunga": pr[1]})
		if k == 0:
			for g in m.s.giocatori.size():
				var p: Dictionary = m.s.giocatori[g]
				for f in p.specie:
					print("  ", p.col, " ", f, " gen ", p.specie[f].gen, " bas ", p.specie[f].bas, " mut ", p.specie[f].mut.size(), " osp ", p.specie[f].get("osp", []))
		var passi := 0
		while not m.s.fine and passi < 20000:
			passi += 1
			if not m.scegli(m.chi_sceglie(), IA.scegli(m, 2)):
				print("ERRORE")
				break
		var testo := ""
		for d in m.s.get("classifica", []):
			testo += "%s=%d(gen %d) " % [m.s.giocatori[int(d.g)].col, int(d.totale), int(d.get("campagna", 0))]
		print("%s lunga=%s: turno %d era %d, %s  %s %s" % [pr[0], str(pr[1]), int(m.s.turno), int(m.s.era), m.s.get("perche", ""), testo, m.s.get("verdetto", "")])
		for x in m.s.diario.slice(0, 8):
			if "Campagna" in x or "Endosimbionte" in x or "marino" in x:
				print("    ", x)
	quit()
