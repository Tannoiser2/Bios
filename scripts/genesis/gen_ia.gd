class_name GenIA
extends RefCounted
## IA di Bios: Genesis: euristiche per assegnazione e acquisti; al livello 3 valuta gli acquisti
## simulando il resto del turno su copie del motore.

const D = preload("res://scripts/genesis/gen_dati.gd")

static func scegli(m: GenMotore, liv := 2) -> int:
	var r: Dictionary = m.s.rich
	if r.is_empty():
		return -1
	var o: Array = r.opz
	var g := int(r.g)
	if liv <= 1 and randf() < 0.35:
		return randi() % o.size()
	match r.tipo:
		"vita":
			return 0
		"sbarco":
			return 0
		"gaia":
			return _gaia(m, g)
		"assegna":
			return _assegna(m, g, o, liv)
		"acquisti":
			return _acquisti(m, g, o, liv)
	return 0

static func _gaia(m: GenMotore, g: int) -> int:
	# vota Medea solo se vincerebbe anche con metà dei punti
	var mio := int(m.punti(g).totale) / 2.0
	for h in m.s.giocatori.size():
		if h != g and m.punti(h).totale >= mio:
			return 0
	return 1

static func _assegna(m: GenMotore, g: int, o: Array, liv: int) -> int:
	var best := o.size() - 1
	var bv := 0.0
	var p: Dictionary = m.s.giocatori[g]
	var n_org := m.n_organismi(g)
	for k in o.size():
		var x: Dictionary = o[k]
		var v := 0.0
		match x.k:
			"bionte":
				var f: Dictionary = m.s.rif[x.rid]
				var d: Dictionary = D.RIFUGI[int(f.id)]
				v = 10.0 + f.oc.size() * 1.5 + f.dis.size() * 0.8
				if d.col == m.col(g):
					v += 4.0
				var altri := 0
				for b in f.ob:
					if int(b) != g:
						altri += 1
				v -= altri * 3.0
				v += f.enz.size() * 1.5
				# le facce di vita contano: più facce, più organizzazione
				v += (d.caldo if m.s.clima == "W" else d.freddo).size() * 1.2
				if not m.s.attive[int(f.riga)]:
					v -= 2.0
				if d.get("profonda", false):
					v -= 3.0
			"enzima":
				var f2: Dictionary = m.s.rif[x.rid]
				if not (f2.ob as Array).has(g):
					v = -1.0
				else:
					# copre le facce di morte; conviene se non si hanno ancora organismi o si è ricchi
					var riserva := 2 if n_org > 0 else 0
					if m.tot_cat(g) <= riserva:
						v = -1.0
					else:
						v = 6.0 if n_org == 0 else 2.5
						if x.c == m.col(g):
							v += 1.0
			"parassita":
				v = 9.0 if liv >= 2 else 5.0
			"antiox":
				v = 1.5 if (x.c == "G" and m.tot_cat(g) >= 5) else -1.0
			"hgt", "ritira":
				v = -1.0
			"passa":
				v = 0.0
		if v > bv:
			bv = v
			best = k
	return best

static func _acquisti(m: GenMotore, g: int, o: Array, liv: int) -> int:
	if liv >= 3:
		return _acquisti_simulati(m, g, o)
	var best := o.size() - 1
	var bv := 0.0
	for k in o.size():
		var v := valuta_acquisto(m, g, o[k])
		if v > bv:
			bv = v
			best = k
	return best

static func valuta_acquisto(m: GenMotore, g: int, x: Dictionary) -> float:
	if x.k == "passa":
		return 0.0
	var o: Dictionary = m.s.org.get(x.get("id", ""), {})
	if o.is_empty():
		return 0.0
	var k := m.cromosomi(o)
	var rischio: float = (m.n_cubi(o) + 2 * o.get("bionti", []).size()) / 3.0 - float(k.B)
	match x.k:
		"macro":
			return 30.0
		"organo":
			return 8.0
		"promuovi":
			return 7.0 + (6.0 if rischio > 0.5 and m.abil(o, "dna") == 0 else 0.0)
		"mut":
			var c := int(m.s.mazzi_mut[int(x.riga)][0])
			var dm: Dictionary = D.MUTAZIONI[c]
			var v := 5.0
			if dm.col == "B":
				v += 3.0 + maxf(0.0, rischio)
			elif rischio > 1.5:
				v -= 3.0
			if dm.aa.has("inq"):
				v += 1.0
			# verso un macroorganismo: i colori che mancano
			return v
		"sesso":
			return 0.5
		"rq_osp", "rq_biont", "rq_par":
			return 6.0
	return 1.0

static func _acquisti_simulati(m: GenMotore, g: int, o: Array) -> int:
	var best := o.size() - 1
	var bv := -1e9
	for k in o.size():
		var tot := 0.0
		for prova in 3:
			var c := m.copia()
			c.rng.seed = randi()
			c.scegli(k)
			# finisce il turno in modo semplice
			var passi := 0
			while not c.s.fine and passi < 300 and int(c.s.turno) == int(m.s.turno):
				passi += 1
				var gg := c.chi_sceglie()
				if gg < 0:
					break
				c.scegli(scegli(c, 2))
			tot += float(c.punti(g).totale) + c.tot_cat(g) * 0.3
		var v := tot / 3.0 + valuta_acquisto(m, g, o[k]) * 0.2
		if v > bv:
			bv = v
			best = k
	return best
