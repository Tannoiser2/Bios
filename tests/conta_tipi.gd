extends SceneTree
## Conta i tipi di richieste incontrate in partite Achterbahn con un giocatore «umano» (guidato dall'IA).
func _init() -> void:
	var tipi := {}
	for k in 4:
		var m := Motore.new()
		m.nuova({"giocatori": [{"col": "G", "ia": false}, {"col": "W", "ia": true}, {"col": "O", "ia": true}], "seme": 50 + k, "gioco": "achterbahn"})
		var passi := 0
		while not m.s.fine and passi < 6000:
			passi += 1
			var t: String = m.s.rich.tipo
			tipi[t] = int(tipi.get(t, 0)) + 1
			if not m.scegli(m.chi_sceglie(), IA.scegli(m, 1)):
				print("ERRORE ", t)
				break
		print("partita ", k, " fine=", m.s.fine, " ", m.s.get("perche", ""), " turno ", m.s.turno)
	print(tipi)
	quit()
