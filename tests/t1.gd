extends SceneTree
func _init() -> void:
	print("start")
	var m := GenMotore.new()
	m.nuova({"giocatori": [{"col": "R", "nome": "a", "ia": true}, {"col": "B", "nome": "b", "ia": true}], "seme": 5})
	print("nuova ok ", m.s.fase, " ", m.s.rich.get("tipo", ""))
	for i in 300:
		if m.s.fine: break
		var k := GenIA.scegli(m, 2)
		if i % 20 == 0 or i > 280:
			print(i, " t", m.s.turno, " ", m.s.fase, " g", m.s.rich.get("g"), " ", m.s.rich.opz[k].t)
		m.scegli(k)
	print("fine ", m.s.fine)
	quit()
