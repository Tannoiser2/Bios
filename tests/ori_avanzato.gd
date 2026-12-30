extends SceneTree
## Partite di sole IA a Bios: Origins con il gioco avanzato: invenzioni, emissari, tradizione.
func _init() -> void:
	var t0 := Time.get_ticks_msec()
	var tot := {"inv": 0, "em": 0, "lore": 0, "exo": 0, "rac": 0, "sci": 0, "neg": 0}
	for n in range(6):
		var m := OriMotore.new()
		var np := 2 + n % 3
		var gg := []
		for i in np:
			gg.append({"col": ["B", "W", "O", "G"][i], "nome": "IA%d" % i, "ia": true, "liv": 1 + (i + n) % 3})
		m.nuova({"giocatori": gg, "seme": 300 + n, "avanzato": true})
		var passi := 0
		var maxinv := 0
		while not m.s.fine and passi < 8000:
			var g := m.chi_sceglie()
			if g < 0:
				print("bloccato ", m.s.coda)
				break
			var r: Dictionary = m.s.rich
			var k := OriIA.scegli(m, int(m.s.giocatori[g].liv))
			var x: Dictionary = r.opz[k]
			for oo in r.opz:
				if str(oo.get("a", "")) == "exo":
					tot["exo_poss"] = tot.get("exo_poss", 0) + 1
			if str(x.get("a", "")) == "exo":
				tot["exo_scelta"] = tot.get("exo_scelta", 0) + 1
			if str(x.get("k", "")) in ["exo", "rac", "sci"]:
				tot[str(x.k)] += 1
			if str(x.get("k", "")) == "az" and x.has("em"):
				tot.neg += 1
			m.scegli(k)
			passi += 1
			for v in np:
				maxinv = maxi(maxinv, m.n_invenzioni(v))
				# controllo pedine: 7 per giocatore
				var p: Dictionary = m.s.giocatori[v]
				var ped: int = int(p.emo) + int(p.voc) + int(p.lib) + int(p.mist) + m.anziani(v) + m.emissari(v)
				if ped != 7:
					print("PEDINE SBAGLIATE g%d = %d al passo %d (%s)" % [v, ped, passi, r.tipo])
					m.s.fine = true
		var invs := 0
		for v in np:
			invs += m.n_invenzioni(v)
			tot.em += m.emissari(v)
		tot.inv += invs
		tot.lore += (m.s.lore as Array).size()
		var cl: Array = m.s.classifica
		var rr := []
		for d in cl:
			rr.append("%s:%d" % [m.nome(int(d.g)), int(d.totale)])
		print("partita %d (%dp): turni %d, passi %d, fine=%s %s, invenzioni finali %d (max %d), tradizione %d  %s" % [n, np, m.s.turno, passi, m.s.fine, m.s.perche, invs, maxinv, (m.s.lore as Array).size(), " ".join(rr)])
	print(tot)
	print("tempo ", Time.get_ticks_msec() - t0, " ms")
	quit()
