class_name OriIAVecchia
extends RefCounted
## IA di Bios: Origins: euristiche per aste, sfide e filosofia; per le attività simula ogni mossa su una copia
## del motore e tiene quella che migliora di più la posizione (livello 1 sbaglia spesso, livello 3 guarda più a fondo).

const D = preload("res://scripts/origins/ori_dati.gd")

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
		v += m.n_invenzioni(g) * 1.6 + m.emissari(g) * 1.0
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
	for k in lim:
		var c := m.copia()
		c.scegli(k)
		# se tocca ancora a g, guarda un passo avanti (livello 3)
		if liv >= 3 and not c.s.fine and c.chi_sceglie() == g and (c.s.rich.opz as Array).size() > 1 and c.s.rich.tipo in ["bersaglio", "spec", "inventa"]:
			var k2 := _simula(c, g, c.s.rich.opz, 2)
			c.scegli(k2)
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
				if not D.NON_USATE.has(a):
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
			var mio := m.anziani(g) + m.bonus_offerta(g, int(cc.e), int(cc.i))
			var altri := 0
			for w in m.s.giocatori.size():
				if w != g:
					altri = maxi(altri, m.anziani(w) + m.bonus_offerta(w, int(cc.e), int(cc.i)))
			if (mio > altri and val >= 2.5) or m.anziani(g) >= 4 or m.rng.randf() < 0.12:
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
	var best := 0
	for k in opz.size():
		var x: Dictionary = opz[k]
		if x.k == "offri" and int(x.n) <= spendibile:
			return k
	return best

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
		var v := valore_eureka(m, g, idea[1])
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
		var v := valore_eureka(m, g, idea[1])
		if v > bv:
			bv = v
			best = k
	return best
