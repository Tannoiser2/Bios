class_name OriIA
extends RefCounted
## IA di Bios: Origins: euristiche per aste, sfide e filosofia; per le attività simula ogni mossa su una copia
## del motore e tiene quella che migliora di più la posizione (livello 1 sbaglia spesso, livello 3 guarda più a fondo).

const D = preload("res://scripts/origins/ori_dati.gd")
static var USA_ROLLOUT := true
static var USA_ASTA := true

static func scegli(m: OriMotore, liv: int) -> int:
	var r: Dictionary = m.s.rich
	var opz: Array = r.opz
	var g := int(r.g)
	if opz.size() <= 1:
		return 0
	if liv <= 1 and m.rng.randf() < 0.35:
		return m.rng.randi_range(0, opz.size() - 1)
	match r.tipo:
		"sfida": return _sfida(m, g, opz, liv)
		"offerta": return _offerta(m, g, opz)
		"piazza": return _piazza(m, g, opz)
		"clima": return _clima(m, g, opz)
		"filo": return _filo(m, g, opz)
		"spec": return _spec(m, g, opz)
		"inventa": return _inventa(m, g, opz)
	return _simula(m, g, opz, liv)

## valore della posizione per g (più alto è meglio)
static func valuta(m: OriMotore, g: int) -> float:
	var p: Dictionary = m.s.giocatori[g]
	var pt := m.punti(g)
	var v: float = float(pt.totale) * 3.0 + float(pt.somma) * 0.6
	v += m.anziani(g) * 1.3 + int(p.lib) * 1.0 + int(p.voc) * 0.7 + int(p.emo) * 0.35 + int(p.mist) * 0.9
	v += m.citta_di(g).size() * 1.5 + m.migranti_di(g).size() * 0.9
	v -= m.dissidenti(g) * 1.6
	if m.av():
		v += m.emissari(g) * 2.6
		var iv := m.inv_di(g)
		for d in D.DISC:
			for x in iv[d]:
				v += 1.0 + 0.6 * (m.banda_inv(x)[1] as Array).size() if d == p.corona else 0.5
		# la menopausa apre le invenzioni
		if int(p.emo) <= 2:
			v += 1.5
	# città possibili: migranti vicini a esagoni abitabili liberi
	var pot := 0
	for sp in m.migranti_di(g):
		for h in m.esagoni_di_spot(sp):
			if m.abitabile(int(h)) and not m.s.citta.has(str(h)):
				pot += 1
				break
	v += pot * 0.8
	# fondazioni attive nella colonna dirigente
	for f in p.tab[p.corona]:
		if not f.d:
			v += 1.2
	for k in m.s.giocatori.size():
		if k != g:
			v -= float(m.punti(k).totale) * 0.8
	return v

static func _simula(m: OriMotore, g: int, opz: Array, liv: int) -> int:
	var best := 0
	var bv := -1e18
	var lim := opz.size()
	var t0 := Time.get_ticks_msec()
	# con molte mosse sulla mappa si valuta solo l'effetto diretto (molto più veloce, stesso ordinamento)
	var veloce := str(m.s.rich.get("tipo", "")) == "bersaglio" and lim > 12
	for k in lim:
		var c := m.copia()
		var kk := str(opz[k].get("k", ""))
		if veloce and kk in ["sp", "tr", "urb"]:
			c.s.rich = {}
			match kk:
				"sp": c._diffondi(g, opz[k].m)
				"tr": c._transazione(g, opz[k].m)
				"urb": c._urbanizza(g, opz[k].m)
		else:
			c.scegli(k)
		# livello 3: prosegue le proprie decisioni di questo turno con la politica del livello 2 (fino a 5 passi)
		# (con un tetto di tempo: oltre 1,2 secondi si torna alla simulazione di un passo)
		if USA_ROLLOUT and liv >= 3 and lim <= 12 and Time.get_ticks_msec() - t0 < 1200:
			var passi := 0
			while passi < 3 and not c.s.fine and c.chi_sceglie() == g and not c.s.rich.is_empty() and c.s.rich.tipo in ["bersaglio", "spec", "inventa", "attivita", "neg", "bonus_e"]:
				passi += 1
				c.scegli(scegli(c, 2))
		var v := valuta(c, g) + m.rng.randf() * 0.05
		if str(opz[k].get("k", "")) == "salta":
			v -= 0.2
		if v > bv:
			bv = v
			best = k
	return best

static func valore_eureka(m: OriMotore, g: int, e: Array) -> float:
	var v := 0.0
	for x in e:
		var xs := str(x)
		if xs.length() >= 2 and D.TECH.has(xs.left(1)) and xs.substr(1).is_valid_int():
			v += 2.0 if m.tv(g, xs.left(1)) < int(xs.substr(1)) else 0.0
		else:
			v += {"enc": 0.7, "abs": 1.0, "pre": 1.3, "art": 0.8, "dem": 0.6, "inv": 1.5, "pur": 0.5}.get(xs, 0.3)
	return v

static func valore_carta(m: OriMotore, g: int, e: int, i: int) -> float:
	var cd: Array = D.SFIDE[e][i]
	var v := valore_eureka(m, g, cd[7])
	if m.requisito_ok(g, cd[8]) or valore_eureka(m, g, cd[7]) > 0:
		var bm := 0.0
		for o in 2:
			var b: Array = cd[2 + o]
			var sv := 1.5
			for x in b[1]:
				var a := str(x).split(">")[0]
				if not D.NON_USATE.has(a) or m.av():
					sv += 0.8
			if b[0] != m.s.giocatori[g].corona:
				sv -= 1.0
			bm = maxf(bm, sv)
		v += bm
	return v

static func _sfida(m: OriMotore, g: int, opz: Array, liv: int) -> int:
	for k in opz.size():
		var x: Dictionary = opz[k]
		if x.k == "cometa":
			var c := m.cima()
			if int(c.e) == 3:
				var cl := []
				for w in m.s.giocatori.size():
					cl.append(int(m.punti(w).totale))
				var mio: int = cl[g]
				var primo := true
				for w in cl.size():
					if w != g and int(cl[w]) >= mio:
						primo = false
				if primo or int(m.s.pass_cometa) >= m.s.giocatori.size():
					return k
			else:
				var chiave: String = D.COMETA_PUNTI[int(c.e)]
				var sotto := 0
				for w in m.s.giocatori.size():
					if w != g and m._misura(w, chiave) < m._misura(g, chiave):
						sotto += 1
				if sotto >= (m.s.giocatori.size() - 1) / 2 or int(m.s.pass_cometa) >= 1:
					return k
		if x.k == "sfida":
			var cc := m.cima()
			var val := valore_carta(m, g, int(cc.e), int(cc.i))
			var mio := m.intel(g) + m.bonus_offerta(g, int(cc.e), int(cc.i))
			var altri := 0
			for w in m.s.giocatori.size():
				if w != g:
					altri = maxi(altri, m.intel(w) + m.bonus_offerta(w, int(cc.e), int(cc.i)))
			if (mio > altri and val >= 2.5) or m.intel(g) >= 4 or m.rng.randf() < 0.12:
				return k
		if x.k == "glob":
			var cmp := _miglior_filo(m, g, 2)
			if cmp[1] > 1.5:
				return k
	for k in opz.size():
		if opz[k].k == "passa":
			return k
	return 0

static func _offerta(m: OriMotore, g: int, opz: Array) -> int:
	var a: Dictionary = m.s.asta
	var val := valore_carta(m, g, int(a.e), int(a.i))
	var spendibile := maxi(1, floori(val * 0.9))
	if not USA_ASTA:
		for k in opz.size():
			if opz[k].k == "offri" and int(opz[k].n) <= spendibile:
				return k
		return 0
	# quanto potranno offrire quelli che parlano dopo di me
	var dopo := 0
	var giro: Array = a.get("giro", [])
	var io := giro.find(g)
	if io >= 0:
		for w in giro.slice(io + 1):
			dopo = maxi(dopo, m.intel(int(w)) + m.bonus_offerta(int(w), int(a.e), int(a.i)))
	var bon := m.bonus_offerta(g, int(a.e), int(a.i))
	# offerta minima che batte chi viene dopo, se resta nel valore della carta
	for k in opz.size():
		var x: Dictionary = opz[k]
		if x.k == "offri" and int(x.n) + bon > dopo and int(x.n) <= spendibile:
			return k
	# altrimenti la minima offerta utile, se non si può comunque essere battuti
	if dopo == 0:
		for k in opz.size():
			if opz[k].k == "offri":
				return k
	return 0

static func _piazza(m: OriMotore, g: int, opz: Array) -> int:
	var best := 0
	var bv := -1e9
	for k in opz.size():
		var c := m.copia()
		c.scegli(k)
		var v := valuta(c, g)
		if v > bv:
			bv = v
			best = k
	return best

static func _clima(m: OriMotore, g: int, opz: Array) -> int:
	var best := 0
	var bv := -1e9
	for k in opz.size():
		var h := int(opz[k].h)
		var v := m.rng.randf()
		if m.s.citta.has(str(h)):
			var w := int(m.s.citta[str(h)].g)
			v += -10.0 if w == g else 5.0 + float(m.punti(w).totale) * 0.2
		if v > bv:
			bv = v
			best = k
	return best

static func _miglior_filo(m: OriMotore, g: int, _passi: int) -> Array:
	return [0, 0.0]

static func _vantaggio(m: OriMotore, g: int) -> float:
	var mio := float(m.punti(g).totale)
	var alt := 0.0
	for w in m.s.giocatori.size():
		if w != g:
			alt = maxf(alt, float(m.punti(w).totale))
	return mio - alt

static func _filo(m: OriMotore, g: int, opz: Array) -> int:
	var best := 0
	var bv := -1e9
	var vecchio: String = m.s.filo
	for k in opz.size():
		m.s.filo = str(opz[k].p)
		var v := _vantaggio(m, g)
		var fav: String = D.FILO[m.s.filo].fav
		if fav == m.s.giocatori[g].corona:
			v += 0.3
		if v > bv:
			bv = v
			best = k
	m.s.filo = vecchio
	return best

static func _spec(m: OriMotore, g: int, opz: Array) -> int:
	var best := opz.size() - 1
	var bv := -1e9
	for k in opz.size():
		var x: Dictionary = opz[k]
		if x.k != "spec":
			continue
		var c: Dictionary = m.s.mercato[x.d][int(x.r)]
		var idea: Array = D.IDEE[int(c.e)][c.d][int(c.i)]
		var tot := 0
		for kk in c.anz:
			tot += int(c.anz[kk])
		var v := valore_eureka(m, g, idea[1]) + _valore_invenzione(m, g, c)
		if tot + 1 >= int(x.r) + 1:
			v += 1.0
		v -= int(x.r) * 0.4
		v += m.rng.randf() * 0.2
		if v > bv:
			bv = v
			best = k
	return best

static func _inventa(m: OriMotore, g: int, opz: Array) -> int:
	var best := 0
	var bv := -1e9
	for k in opz.size():
		var x: Dictionary = opz[k]
		var c: Dictionary = m.s.mercato[x.d][int(x.r)]
		var idea: Array = D.IDEE[int(c.e)][c.d][int(c.i)]
		var v := valore_eureka(m, g, idea[1]) + _valore_invenzione(m, g, c)
		if v > bv:
			bv = v
			best = k
	return best

## gioco avanzato: quanto vale tenere l'idea come invenzione (se un verso è della propria classe e si hanno i requisiti)
static func _valore_invenzione(m: OriMotore, g: int, c: Dictionary) -> float:
	if not m.av():
		return 0.0
	var j := m.idea_av(c)
	if j.is_empty():
		return 0.0
	var cor: String = m.s.giocatori[g].corona
	var b: Array = []
	if str(j.su[0]) == cor:
		b = j.su[1]
	elif str(j.giu[0]) == cor:
		b = j.giu[1]
	else:
		return 0.0
	var v := 0.8 + 0.5 * b.size()
	var meno_ok := not bool(j.meno) or int(m.s.giocatori[g].emo) <= 3
	var j2 := j.duplicate()
	j2.meno = false
	if not meno_ok or not m.req_idea_ok(g, j2):
		v *= 0.3
	if m.n_invenzioni(g) >= m.tv(g, "N"):
		v *= 0.4
	return v
