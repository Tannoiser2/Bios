extends SceneTree
func _init() -> void:
	var m := OriMotore.new()
	var gg := []
	for i in 3:
		gg.append({"col": ["B", "W", "O", "G"][i], "nome": "IA%d" % i, "ia": true, "liv": 3})
	m.nuova({"giocatori": gg, "seme": 7})
	var tipi := {}
	while not m.s.fine:
		var g := m.chi_sceglie()
		if g < 0:
			break
		var r: Dictionary = m.s.rich
		var k := OriIA.scegli(m, 3)
		var x: Dictionary = r.opz[k]
		var chiave := "%s:%s" % [r.tipo, str(x.get("a", x.get("k", "")))]
		tipi[chiave] = int(tipi.get(chiave, 0)) + 1
		m.scegli(k)
	for t in m.s.diario.slice(-3):
		print(t)
	print(tipi)
	for g in 3:
		var p: Dictionary = m.s.giocatori[g]
		print(m.nome(g), " tech ", p.tech, " citta ", m.citta_di(g).size(), " migr ", m.migranti_di(g).size(), " brain ", [p.emo, p.voc, p.lib, p.mist], " anz ", m.anziani(g), " tab ", p.tab.C.size(), p.tab.P.size(), p.tab.I.size(), " diss ", m.dissidenti(g), " punti ", m.punti(g))
	quit()
