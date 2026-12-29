extends SceneTree
func _init() -> void:
	var m := Motore.new()
	m.nuova({"giocatori": [{"col": "W", "ia": true}, {"col": "B", "ia": true}], "seme": 7})
	var passi := 0
	while not m.s.fine and passi < 5000:
		passi += 1
		m.scegli(m.chi_sceglie(), IA.scegli(m, 2))
	for t in m.s.diario:
		print(t)
	quit()
