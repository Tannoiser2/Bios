extends SceneTree
## Prove mirate delle regole Achterbahn: collisioni, rottura della Pangea, serra galoppante, taglia e kiwi.
func _init() -> void:
	var m := Motore.new()
	m.nuova({"giocatori": [{"col": "W", "ia": true}, {"col": "G", "ia": true}], "seme": 3, "gioco": "achterbahn", "storica": true})
	print("terre ", m.s.terre)
	m._collisione("Laurentia", "E")
	print("dopo collisione: ", m.s.terre, " dadi ", m.s.cratoni.Baltica.dado)
	m._collisione("Siberia", "W")
	print("dopo seconda: ", m.s.terre)
	m._rift()
	print("dopo rottura: ", m.s.terre)
	m._deriva("Gondwana", -2)
	m._collisione("Gondwana", "W")
	print("gondwana a ovest: ", m.s.terre, " r=", m.s.cratoni.Gondwana.r)
	# esagoni sovrapposti?
	var occ := {}
	for e in m.s.esagoni:
		if e.get("off", false):
			continue
		var k := Vector2i(int(e.q), int(e.r))
		if occ.has(k):
			print("ERRORE sovrapposizione ", e.cr, " ", occ[k])
		occ[k] = e.cr
	# taglia e kiwi
	var sp: Dictionary = m.specie(0, "arch")
	m._cambia_taglia(0, "arch", 3)
	print("taglia arch ", m.taglia(sp), " dispersione ", m.punti_dispersione(sp))
	# serra galoppante
	while m.s.serb.A.size() < 13:
		m.s.serb.A.append("B")
	m._t_fine_eventi({})
	print("galoppante ", m.s.galoppante, " azioni verde ", m.azioni_max(1))
	m.s.coda = [{"t": "fine_turno"}]
	m.s.rich = {}
	m.avanza()
	print("fine ", m.s.fine, " perche ", m.s.get("perche", ""))
	quit()
