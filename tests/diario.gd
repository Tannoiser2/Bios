extends SceneTree
func _init() -> void:
	var m := Motore.new()
	var gioco := OS.get_environment("GIOCO") if OS.get_environment("GIOCO") != "" else "dente"
	var seme := int(OS.get_environment("SEME")) if OS.get_environment("SEME") != "" else 7
	m.nuova({"giocatori": [{"col": "W", "ia": true}, {"col": "B", "ia": true}, {"col": "G", "ia": true}], "seme": seme, "gioco": gioco})
	var passi := 0
	while not m.s.fine and passi < 5000:
		passi += 1
		m.scegli(m.chi_sceglie(), IA.scegli(m, 1))
	for t in m.s.diario:
		print(t)
	quit()
