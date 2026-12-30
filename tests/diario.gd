extends SceneTree
## Stampa il diario di una partita IA contro IA. GIOCO=achterbahn per il gioco completo, SEME, NP.
func _init() -> void:
	var m := Motore.new()
	var np := int(OS.get_environment("NP")) if OS.get_environment("NP") != "" else 2
	var gg := []
	for c in ["G", "W", "B", "O"].slice(0, np):
		gg.append({"col": c, "ia": true})
	var seme := int(OS.get_environment("SEME")) if OS.get_environment("SEME") != "" else 7
	m.nuova({"giocatori": gg, "seme": seme, "gioco": OS.get_environment("GIOCO") if OS.get_environment("GIOCO") != "" else "dente"})
	var passi := 0
	var tipi := {}
	while not m.s.fine and passi < 5000:
		passi += 1
		var r: Dictionary = m.s.rich
		tipi[r.tipo] = int(tipi.get(r.tipo, 0)) + 1
		if OS.get_environment("RICH") != "" and r.tipo == "medea":
			print(">> ", r.testo, " ", r.opz.size())
		m.scegli(m.chi_sceglie(), IA.scegli(m, 2))
	for t in m.s.diario:
		print(t)
	print("scelte per tipo: ", tipi)
	if m.ach():
		print("riserve: ", m.s.ris, " cratoni: ", m.s.cratoni, " continenti: ", m.s.continenti)
	quit()
