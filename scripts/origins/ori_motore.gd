class_name OriMotore
extends RefCounted
## Motore di Bios: Origins (2a ed.), gioco base con le transazioni della placca (guerra, predicazione,
## schiavitù, commercio) e le azioni degli anziani semplici (artigiano, costituzione, guerra fredda).
## Stato JSON in s; decisioni in s.rich (g, tipo, testo, opz[{k, t, ...}]) e scegli(k); il resto procede con s.coda.

const D = preload("res://scripts/origins/ori_dati.gd")

static var MAPPA := {}

var s := {}
var rng := RandomNumberGenerator.new()

# ================================================================ mappa
static var IDEE_AV := {}

static func carica_idee() -> void:
	if not IDEE_AV.is_empty():
		return
	var f := FileAccess.open("res://assets/dati/origins_idee.json", FileAccess.READ)
	if f:
		IDEE_AV = JSON.parse_string(f.get_as_text())

static func carica_mappa() -> void:
	carica_idee()
	if not MAPPA.is_empty():
		return
	var f := FileAccess.open("res://assets/dati/origins_mappa.json", FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	var alias := {}
	for k in d.alias:
		alias[int(k)] = int(d.alias[k])
	var es := {}
	var spot_hex := {}
	for e in d.esagoni:
		var id := int(e.id)
		var v := []
		for x in e.v:
			var sx := int(alias.get(int(x), int(x)))
			v.append(sx)
			if not spot_hex.has(sx):
				spot_hex[sx] = []
			if not (spot_hex[sx] as Array).has(id):
				spot_hex[sx].append(id)
		var ris := []
		for r in e.ris:
			ris.append({"c": str(r.c), "n": str(r.n), "req": r.req})
		es[id] = {"id": id, "cx": float(e.cx), "cy": float(e.cy), "tipo": str(e.tipo), "anello": str(e.anello), "stelle": int(e.stelle),
			"ris": ris, "cat": (str(e.cat[0]) if e.cat != null else ""), "v": v}
	var spot := {}
	for i in (d.spot as Array).size():
		var sp: Dictionary = d.spot[i]
		if alias.has(i):
			continue
		spot[i] = {"x": float(sp.x), "y": float(sp.y), "t": str(sp.t)}
	var adj := {}
	for a in d.archi:
		var x := int(alias.get(int(a[0]), int(a[0])))
		var y := int(alias.get(int(a[1]), int(a[1])))
		if x == y:
			continue
		var hh := []
		for h in a[2]:
			hh.append(int(h))
		if not adj.has(x):
			adj[x] = []
		if not adj.has(y):
			adj[y] = []
		adj[x].append([y, hh])
		adj[y].append([x, hh])
	var part := {}
	for k in d.partenza:
		part[str(k)] = int(d.partenza[k])
	MAPPA = {"es": es, "spot": spot, "adj": adj, "spot_hex": spot_hex, "partenza": part, "scala": float(d.scala), "img": str(d.img), "larg": float(d.larg), "alt": float(d.alt)}

# ================================================================ preparazione
## cfg: {giocatori: [{col, nome, ia, liv, megafauna?}], seme, campagna}
func nuova(cfg: Dictionary) -> void:
	carica_mappa()
	rng.seed = int(cfg.get("seme", randi()))
	var n: int = cfg.giocatori.size()
	var corone := range(1, n + 1)
	_mescola(corone)
	var gg := []
	for i in n:
		var x: Dictionary = cfg.giocatori[i]
		var cr: int = corone[i]
		gg.append({"col": str(x.col), "nome": str(x.nome), "ia": bool(x.get("ia", false)), "liv": int(x.get("liv", 2)),
			"emo": 4, "voc": 2, "lib": 1, "mist": 0, "pool": 11, "citta": 10, "tech": {"F": 0, "E": 0, "M": 0, "I": 0, "A": 0, "N": 0},
			"corona": D.CORONA[cr], "cn": cr, "diss_cor": false, "tab": {"C": [], "P": [], "I": []}, "gettoni": {"C": 0, "P": 0, "I": 0},
			"bell": 0, "corazza": false, "ult": 0, "mega": x.get("megafauna", {}), "inv": {"C": [], "P": [], "I": []}})
	s = {"gioco": "origins", "giocatori": gg, "turno": 0, "giro": 0, "epoca": 0, "filo": "S", "migr": {}, "citta": {}, "chit": {},
		"mercato": {"C": [null, null, null], "P": [null, null, null], "I": [null, null, null]}, "mazzi": {"C": [], "P": [], "I": []},
		"sfide": [], "ordine": [], "att": -1, "diario": [], "rich": {}, "coda": [], "fine": false, "classifica": [], "storia": [],
		"mossi": [], "nuove": [], "fase": "", "pass_cometa": 0, "ultima": {}, "slot": {}, "campagna": bool(cfg.get("campagna", false)), "perche": "",
		"avanzato": bool(cfg.get("avanzato", false)), "lore": []}
	# ordine: dalla corona 1 in senso orario (ordine dei posti)
	var p1 := 0
	for i in n:
		if int(gg[i].cn) == 1:
			p1 = i
	for k in n:
		s.ordine.append((p1 + k) % n)
	# chip clima sugli anelli con stelle >= giocatori
	for id in MAPPA.es:
		var e: Dictionary = MAPPA.es[id]
		if e.anello != "" and int(e.stelle) > 0 and int(e.stelle) >= maxi(n, 2):
			s.chit[str(id)] = e.anello
	# migranti alla partenza
	for g in n:
		var p: Dictionary = gg[g]
		var sp: int = MAPPA.partenza[p.col]
		s.migr[str(sp)] = g
		if int(p.cn) == 4:
			p.emo -= 1
			p.voc += 1
	if s.campagna:
		_campagna()
	# mazzo delle sfide
	var ns: Array = (D.N_SFIDE[clampi(n, 2, 4)] as Array).duplicate()
	if av():
		ns[0] = 2 * clampi(n, 2, 4)   # gioco avanzato: 2 sfide per giocatore nell'epoca I (C2g)
	for e in 4:
		var idx := range(D.SFIDE[e].size())
		_mescola(idx)
		for k in int(ns[e]):
			s.sfide.append({"t": "sfida", "e": e, "i": idx[k]})
		if not s.has("avanzi"):
			s.avanzi = [[], [], [], []]
		s.avanzi[e] = idx.slice(int(ns[e]))
		s.sfide.append({"t": "cometa", "e": e})
	_prepara_mazzi(0)
	_rifornisci()
	_scrivi("Inizia Bios: Origins%s: 100.000 anni fa, gli umani escono dall'Africa. %d giocatori, %d sfide." % [" (gioco avanzato)" if av() else "", n, s.sfide.size() - 4])
	for g in s.ordine:
		_scrivi("  %s (%s) parte con la corona della %s." % [nome(g), D.SPECIE[col(g)], D.DISC_NOME[s.giocatori[g].corona]])
	s.coda = [{"t": "turno"}]
	_avanza()

## Campagna dalla trilogia (C6): forma dei creeple, emozioni e punti ultimi da Bios: Megafauna.
func _campagna() -> void:
	for g in s.giocatori.size():
		var p: Dictionary = s.giocatori[g]
		var mg: Dictionary = p.mega
		if mg.is_empty():
			continue
		p.emo = 6
		p.voc = 0
		var n_emo := int(mg.get("emozioni", 0))
		var sposta := mini(n_emo, 6)
		p.emo -= sposta
		p.voc += sposta
		p.pool = 6
		match str(mg.get("forma", "")):
			"burrower": p.tech.I = 1
			"flyer": p.tech.A = 2
			"armored": p.corazza = true
			"swimmer": p.tech.A = 1
		p.ult = int(mg.get("ult", 0))
		_scrivi("  %s arriva da Megafauna con i %s: %d emozioni diventano vocabolario." % [nome(g), str(mg.get("forma_nome", "")), sposta])

func _prepara_mazzi(e: int) -> void:
	for d in D.DISC:
		var a := []
		for i in (D.IDEE[e][d] as Array).size():
			a.append({"e": e, "d": d, "i": i, "anz": {}})
		_mescola(a)
		s.mazzi[d] = a

func _rifornisci() -> void:
	for d in D.DISC:
		var col_m: Array = s.mercato[d]
		var tenute := []
		for c in col_m:
			if c != null:
				tenute.append(c)
		while tenute.size() < 3 and not (s.mazzi[d] as Array).is_empty():
			tenute.append(s.mazzi[d].pop_front())
		var nuova := [null, null, null]
		for i in tenute.size():
			nuova[i] = tenute[i]
		s.mercato[d] = nuova

func _mescola(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t

## copia per le simulazioni e per rivedere il tabellone: senza storia e diario (restano nell'originale)
func copia() -> OriMotore:
	var c := OriMotore.new()
	var d := {}
	for k in s:
		if k == "storia" or k == "diario":
			d[k] = []
		else:
			d[k] = s[k].duplicate(true) if (s[k] is Dictionary or s[k] is Array) else s[k]
	c.s = d
	c.rng.seed = rng.seed
	c.rng.state = rng.state
	return c

func salva_stato() -> Dictionary:
	var d := s.duplicate(true)
	d.rng_seme = str(rng.seed)
	d.rng_stato = str(rng.state)
	return d

func carica_stato(d: Dictionary) -> void:
	carica_mappa()
	s = GenMotore.intero(d.duplicate(true))
	rng.seed = int(str(d.get("rng_seme", "1")))
	rng.state = int(str(d.get("rng_stato", "1")))

func _scrivi(t: String) -> void:
	s.diario.append(t)
	if s.diario.size() > 400:
		s.diario = s.diario.slice(-300)

func nome(g: int) -> String:
	return str(s.giocatori[g].nome)

func col(g: int) -> String:
	return str(s.giocatori[g].col)

func chi_sceglie() -> int:
	if s.fine or s.rich.is_empty():
		return -1
	return int(s.rich.g)

# ================================================================ letture
func tv(g: int, t: String) -> int:
	return int(D.TRACCIA[t][int(s.giocatori[g].tech[t])])

func anziani(g: int) -> int:
	var n := 0
	for d in D.DISC:
		for c in s.mercato[d]:
			if c != null:
				n += int((c.anz as Dictionary).get(str(g), 0))
	return n

# ---------------------------------------------------------------- gioco avanzato: invenzioni ed emissari
func av() -> bool:
	return bool(s.get("avanzato", false))

func inv_di(g: int) -> Dictionary:
	var p: Dictionary = s.giocatori[g]
	if not p.has("inv"):
		p.inv = {"C": [], "P": [], "I": []}
	return p.inv

func idea_av(c: Dictionary) -> Dictionary:
	return IDEE_AV.get(str(D.IDEE[int(c.e)][c.d][int(c.i)][2]), {})

func nome_idea(c: Dictionary) -> String:
	return str(D.IDEE[int(c.e)][c.d][int(c.i)][0])

func img_idea(c: Dictionary) -> String:
	return str(D.IDEE[int(c.e)][c.d][int(c.i)][2])

## banda attiva di un'invenzione: [disciplina, opzioni]
func banda_inv(v: Dictionary) -> Array:
	var j := idea_av(v)
	return j.su if int(v.o) == 0 else j.giu

func n_invenzioni(g: int) -> int:
	var n := 0
	var iv := inv_di(g)
	for d in D.DISC:
		n += (iv[d] as Array).size()
	return n

func emissari(g: int) -> int:
	var n := 0
	for v in s.giocatori.size():
		var iv := inv_di(v)
		for d in D.DISC:
			for x in iv[d]:
				n += (x.em as Array).count(g)
	return n

## pedine sapienti utilizzabili per aste, elezioni, guerra fredda e soppressioni: anziani + emissari
func intel(g: int) -> int:
	return anziani(g) + (emissari(g) if av() else 0)

func _spendi_intel(g: int, n: int) -> void:
	var a := mini(n, anziani(g))
	_togli_anziani(g, a)
	for k in n - a:
		_togli_emissario(g)

func _togli_emissario(g: int) -> void:
	for v in s.giocatori.size():
		var iv := inv_di(v)
		for d in D.DISC:
			for x in iv[d]:
				if (x.em as Array).has(g):
					x.em.erase(g)
					s.giocatori[g].lib = int(s.giocatori[g].lib) + 1
					return

func menopausa(g: int) -> bool:
	return int(s.giocatori[g].emo) <= 2

func citta_tipo(g: int, tipo: String) -> bool:
	for k in s.citta:
		var c: Dictionary = s.citta[k]
		if int(c.g) != g:
			continue
		if tipo == "Cany":
			return true
		var rr: Dictionary = es(int(k)).ris[int(c.r)]
		if "C" + str(rr.c) == tipo:
			return true
		if str(rr.c) == "bianco":
			var bio := D.BIOCARBURANTI.has(str(rr.n))
			if (tipo == "Cbio" and bio) or (tipo == "Cort" and not bio):
				return true
	return false

## requisiti di un'idea per diventare invenzione: menopausa, tecnologie (tutte) e tipi di città (almeno uno)
func req_idea_ok(g: int, j: Dictionary) -> bool:
	if j.is_empty():
		return false
	if bool(j.meno) and not menopausa(g):
		return false
	var citta_req := []
	for r in j.req:
		var t := str(r)
		if t.begins_with("C"):
			citta_req.append(t)
		elif tv(g, t.left(1)) < int(t.substr(1)):
			return false
	if citta_req.is_empty():
		return true
	for t in citta_req:
		if citta_tipo(g, t):
			return true
	return false

func testo_req_idea(j: Dictionary) -> String:
	var a := []
	if bool(j.get("meno", false)):
		a.append("menopausa (al massimo 2 emozioni)")
	var cc := []
	for r in j.get("req", []):
		var t := str(r)
		if t.begins_with("C"):
			cc.append({"Cany": "una città qualsiasi", "Clavoro": "una città su animali da lavoro", "Cguerra": "una città su animali da guerra", "Cbio": "una città su biocarburante", "Cort": "una città su orticoltura",
				"Cmetallo": "una città su metallo", "Cpetrolio": "una città su petrolio", "Curanio": "una città su uranio"}.get(t, t))
		else:
			a.append("%s %s" % [D.TECH_NOME[t.left(1)], t.substr(1)])
	if not cc.is_empty():
		a.append(" o ".join(cc))
	return "nessuno" if a.is_empty() else ", ".join(a)

func _a_lore(c: Dictionary) -> void:
	s.lore.append({"e": int(c.e), "d": str(c.d), "i": int(c.i)})

func _scarta_inv(g: int, d: String, idx: int) -> void:
	var iv := inv_di(g)
	var x: Dictionary = iv[d][idx]
	for o in x.em:
		s.giocatori[int(o)].lib = int(s.giocatori[int(o)].lib) + 1
	iv[d].remove_at(idx)
	_a_lore(x)
	_scrivi("  «%s» di %s finisce nella tradizione (lore)." % [nome_idea(x), nome(g)])

## dopo l'invenzione: l'idea entra nel tableau se si hanno i requisiti, altrimenti va nella tradizione
func _rivendica(g: int, c: Dictionary) -> void:
	var j := idea_av(c)
	var p: Dictionary = s.giocatori[g]
	var o := -1
	if not j.is_empty():
		if str(j.su[0]) == p.corona:
			o = 0
		elif str(j.giu[0]) == p.corona:
			o = 1
	if o < 0 or not req_idea_ok(g, j):
		_a_lore(c)
		var perche := "non ha i requisiti (%s)" % testo_req_idea(j) if o >= 0 else "nessun verso è della sua classe dirigente"
		_scrivi("  «%s» va nella tradizione: %s %s." % [nome_idea(c), nome(g), perche])
		return
	var x := {"e": int(c.e), "d": str(c.d), "i": int(c.i), "o": o, "em": []}
	inv_di(g)[p.corona].append(x)
	_scrivi("  %s tiene «%s» come invenzione della %s." % [nome(g), nome_idea(c), D.DISC_NOME[p.corona]])
	_limite_inv(g)

func _limite_inv(g: int) -> void:
	var iv := inv_di(g)
	while n_invenzioni(g) > tv(g, "N"):
		for d in D.DISC:
			if not (iv[d] as Array).is_empty():
				_scarta_inv(g, d, 0)
				break

## cull: scarta un'idea del tableau dell'epoca indicata o precedente
func _cull(g: int, ep: int) -> void:
	var iv := inv_di(g)
	for d in D.DISC:
		for k in (iv[d] as Array).size():
			if int(iv[d][k].e) < ep:
				_scarta_inv(g, d, k)
				return

## rivoluzione: le invenzioni che possono girarsi nella nuova colonna passano, le altre vanno nella tradizione
func _trasferisci_inv(g: int, vecchia: String, nuova: String) -> void:
	if vecchia == nuova or vecchia == "":
		return
	var iv := inv_di(g)
	var lista: Array = (iv[vecchia] as Array).duplicate()
	iv[vecchia] = []
	for x in lista:
		var j := idea_av(x)
		var o := -1
		if str(j.su[0]) == nuova:
			o = 0
		elif str(j.giu[0]) == nuova:
			o = 1
		if o < 0:
			iv[vecchia].append(x)
			_scarta_inv(g, vecchia, (iv[vecchia] as Array).size() - 1)
		else:
			x.o = o
			iv[nuova].append(x)

func candidati_lore(g: int, disc: String) -> Array:
	var a := []
	var p: Dictionary = s.giocatori[g]
	for k in (s.lore as Array).size():
		var c: Dictionary = s.lore[k]
		var j := idea_av(c)
		if j.is_empty():
			continue
		if not (str(j.su[0]) == disc or str(j.giu[0]) == disc):
			continue
		if not (str(j.su[0]) == p.corona or str(j.giu[0]) == p.corona):
			continue
		if req_idea_ok(g, j):
			a.append(k)
	return a

func bersagli_exo(g: int) -> Array:
	var a := []
	for v in s.giocatori.size():
		if v == g:
			continue
		var iv := inv_di(v)
		for d in D.DISC:
			for k in (iv[d] as Array).size():
				a.append([v, d, k])
	return a

func bersagli_rac(g: int) -> Array:
	var a := []
	var iv := inv_di(g)
	for d in D.DISC:
		for k in (iv[d] as Array).size():
			for o in iv[d][k].em:
				if int(o) != g and not a.has([d, k, int(o)]):
					a.append([d, k, int(o)])
	return a

func urbanizzazione(g: int) -> int:
	return 10 - int(s.giocatori[g].citta)

func dissidenti(g: int) -> int:
	var p: Dictionary = s.giocatori[g]
	var n := 1 if p.diss_cor else 0
	for d in D.DISC:
		for f in p.tab[d]:
			if f.d:
				n += 1
	return n

func diversita(g: int) -> int:
	var p: Dictionary = s.giocatori[g]
	var n := 0
	for d in D.DISC:
		for f in p.tab[d]:
			if not f.d:
				n += 1
	return n

func benessere(g: int) -> int:
	return tv(g, "M") + tv(g, "I")

func carta(f: Dictionary) -> Array:
	return D.SFIDE[int(f.e)][int(f.i)]

## banda attiva di una fondazione: [disciplina, opzioni, dissenso]
func banda(f: Dictionary) -> Array:
	return carta(f)[2 if int(f.o) == 0 else 3]

func migranti_di(g: int) -> Array:
	var a := []
	for k in s.migr:
		if int(s.migr[k]) == g:
			a.append(int(k))
	return a

func citta_di(g: int) -> Array:
	var a := []
	for k in s.citta:
		if int(s.citta[k].g) == g:
			a.append(int(k))
	return a

func segnalini(g: int) -> int:
	return migranti_di(g).size() + citta_di(g).size()

func filo_no() -> String:
	return str(D.FILO[s.filo].no)

func punti(g: int) -> Dictionary:
	var p: Dictionary = s.giocatori[g]
	var c := int(p.gettoni.C) + int(p.mist) + tv(g, "F") + tv(g, "E")
	var po := int(p.gettoni.P) + urbanizzazione(g) + tv(g, "M") + tv(g, "I")
	var ind := int(p.gettoni.I) + diversita(g) + tv(g, "A") + tv(g, "N")
	var no := filo_no()
	var best := -1
	var quale := ""
	for x in [["C", c], ["P", po], ["I", ind]]:
		if x[0] == no:
			continue
		if int(x[1]) > best:
			best = int(x[1])
			quale = x[0]
	return {"C": c, "P": po, "I": ind, "totale": best, "quale": quale, "somma": c + po + ind}

# ---------------------------------------------------------------- esagoni e spot
func es(h: int) -> Dictionary:
	return MAPPA.es[h]

func esagoni_di_spot(sp: int) -> Array:
	return MAPPA.spot_hex.get(sp, [])

func terra(sp: int) -> bool:
	return MAPPA.spot.has(sp) and MAPPA.spot[sp].t == "L"

func acqua(sp: int) -> bool:
	return MAPPA.spot.has(sp) and MAPPA.spot[sp].t == "W"

## colore del cerchio climatico (chip o stampato): "" se nessuno
func clima(h: int) -> String:
	if s.chit.has(str(h)):
		return str(s.chit[str(h)])
	var t: String = es(h).tipo
	if t == "O":
		return "B"
	if t == "I":
		return "W"
	return ""

func abitabile(h: int) -> bool:
	var e := es(h)
	return (e.tipo == "L" or e.tipo == "S") and not (e.ris as Array).is_empty() and clima(h) == ""

## per spostarsi: un esagono senza clima, o con un clima che la tecnologia permette di attraversare
func passabile(g: int, h: int) -> bool:
	var e := es(h)
	if e.tipo == "X":
		return false
	var c := clima(h)
	match c:
		"": return true
		"O": return tv(g, "F") >= 3
		"W": return tv(g, "E") >= 5
		"G": return tv(g, "I") >= 4
		"B": return tv(g, "A") >= 2
	return false

func lato_ok(g: int, hh: Array) -> bool:
	for h in hh:
		if passabile(g, int(h)):
			return true
	return false

func occupanti(h: int) -> int:
	var n := 0
	for sp in es(h).v:
		if s.migr.has(str(sp)):
			n += 1
	if s.citta.has(str(h)):
		n += 1
	return n

func blitz(g: int) -> bool:
	for h in citta_di(g):
		var c: Dictionary = s.citta[str(h)]
		var r: Dictionary = es(h).ris[int(c.r)]
		if r.c in ["guerra", "petrolio", "uranio"]:
			return true
	return false

## punti di partenza della diffusione: [{da: spot o -1, h: esagono città o -1, nuovo: bool}]
func partenze(g: int) -> Array:
	var a := []
	var bl := blitz(g)
	for sp in migranti_di(g):
		if bl or not (s.mossi as Array).has(sp):
			a.append({"da": sp, "h": -1, "nuovo": false})
			if int(s.giocatori[g].pool) > 0:
				a.append({"da": sp, "h": -1, "nuovo": true})
	for h in citta_di(g):
		if int(s.giocatori[g].pool) > 0 and (bl or not (s.nuove as Array).has(h)):
			a.append({"da": -1, "h": h, "nuovo": true})
	return a

## spot raggiungibili da una partenza: {spot: [passi, acqua]}
func raggiungibili(g: int, part: Dictionary, nemici := false) -> Dictionary:
	var maxp := tv(g, "E")
	var maxa := tv(g, "A")
	var dist := {}
	var fronte := []
	if int(part.da) >= 0:
		dist[int(part.da)] = [0, 0]
		fronte.append(int(part.da))
	else:
		for sp in es(int(part.h)).v:
			var spi := int(sp)
			if not MAPPA.spot.has(spi):
				continue
			var occ = s.migr.get(str(spi), -1)
			if int(occ) >= 0 and int(occ) != g:
				if nemici and terra(spi):
					dist[spi] = [1, 0]
				continue
			var w := 1 if acqua(spi) else 0
			if w > maxa:
				continue
			dist[spi] = [1, w]
			fronte.append(spi)
	while not fronte.is_empty():
		var x: int = fronte.pop_front()
		var dx: Array = dist[x]
		if int(dx[0]) >= maxp:
			continue
		for a in MAPPA.adj.get(x, []):
			var y := int(a[0])
			if not MAPPA.spot.has(y) or MAPPA.spot[y].t == "-":
				continue
			if not lato_ok(g, a[1]):
				continue
			var occ = s.migr.get(str(y), -1)
			var w: int = int(dx[1]) + (1 if acqua(y) else 0)
			if w > maxa:
				continue
			var np: int = int(dx[0]) + 1
			if int(occ) >= 0 and int(occ) != g:
				if nemici and terra(y) and (not dist.has(y) or int(dist[y][0]) > np):
					dist[y] = [np, w]
				continue
			if dist.has(y) and (int(dist[y][0]) < np or (int(dist[y][0]) == np and int(dist[y][1]) <= w)):
				continue
			dist[y] = [np, w]
			fronte.append(y)
	return dist

## mosse di diffusione semplici: [{da, h, nuovo, a}]
func mosse_diffusione(g: int) -> Array:
	var r := []
	var visti := {}
	for part in partenze(g):
		var d := raggiungibili(g, part)
		for sp in d:
			var spi := int(sp)
			if spi == int(part.da) or int(d[sp][0]) == 0:
				continue
			if not terra(spi) or s.migr.has(str(spi)):
				continue
			var chiave := "%d_%d_%s_%d" % [int(part.da), int(part.h), str(part.nuovo), spi]
			if visti.has(chiave):
				continue
			visti[chiave] = true
			r.append({"da": int(part.da), "h": int(part.h), "nuovo": bool(part.nuovo), "a": spi})
	return r

## transazioni possibili: [{da, h, nuovo, a, tipo (war/pred/ens/tra), bersaglio: "m"/"c", vittima, hc}]
func mosse_transazione(g: int, tipo: String) -> Array:
	var r := []
	var visti := {}
	for part in partenze(g):
		var d := raggiungibili(g, part, true)
		for sp in d:
			var spi := int(sp)
			if int(d[sp][0]) == 0 or not terra(spi):
				continue
			var occ = s.migr.get(str(spi), -1)
			if int(occ) >= 0 and int(occ) != g:
				var v := int(occ)
				if _transazione_ok(g, v, tipo, "m"):
					var ch := "m%d_%d" % [spi, int(part.da) * 1000 + int(part.h)]
					if not visti.has(ch):
						visti[ch] = true
						r.append({"da": int(part.da), "h": int(part.h), "nuovo": bool(part.nuovo), "a": spi, "tipo": tipo, "bers": "m", "vittima": v, "hc": -1})
			elif int(occ) < 0:
				for h in esagoni_di_spot(spi):
					var c = s.citta.get(str(h))
					if c == null or int(c.g) == g:
						continue
					var v2 := int(c.g)
					if _transazione_ok(g, v2, tipo, "c"):
						var ch2 := "c%d_%d" % [int(h), int(part.da) * 1000 + int(part.h)]
						if not visti.has(ch2):
							visti[ch2] = true
							r.append({"da": int(part.da), "h": int(part.h), "nuovo": bool(part.nuovo), "a": spi, "tipo": tipo, "bers": "c", "vittima": v2, "hc": int(h)})
	return r

func _transazione_ok(g: int, v: int, tipo: String, bers: String) -> bool:
	match tipo:
		"war":
			if bers == "m":
				return true
			return tv(g, "M") > tv(v, "M") or (s.giocatori[g].corazza and s.epoca == 0 and tv(g, "M") == tv(v, "M")) or tv(g, "E") >= 8
		"pred": return int(s.giocatori[g].mist) > int(s.giocatori[v].mist)
		"ens": return urbanizzazione(g) > urbanizzazione(v)
		"tra": return true
	return false

## urbanizzazioni possibili: [{sp, h, r}]
func mosse_urbanizza(g: int, tipo: String) -> Array:
	var a := []
	if int(s.giocatori[g].citta) <= 0:
		return a
	for sp in migranti_di(g):
		for h in esagoni_di_spot(sp):
			if s.citta.has(str(h)) or not abitabile(int(h)):
				continue
			var ris: Array = es(int(h)).ris
			for i in ris.size():
				var rr: Dictionary = ris[i]
				if not _risorsa_ok(g, rr, tipo):
					continue
				a.append({"sp": sp, "h": int(h), "r": i})
	return a

func _risorsa_ok(g: int, rr: Dictionary, tipo: String) -> bool:
	var c: String = rr.c
	match tipo:
		"dom": if not D.MARRONI.has(c): return false
		"cul": if not D.BIANCHE.has(c): return false
		"pro": if not D.NERE.has(c): return false
		"lux": if c != "lusso": return false
		"met": if c != "metallo": return false
	if rr.req != null:
		var t := str(rr.req[0])
		if tv(g, t) < int(rr.req[1]):
			return false
	return true

# ================================================================ avanzamento
func _avanza() -> void:
	var guardia := 0
	while s.rich.is_empty() and not s.fine and not s.coda.is_empty():
		guardia += 1
		if guardia > 20000:
			push_error("Origins: troppi passi")
			return
		var t: Dictionary = s.coda.pop_front()
		_esegui(t)

func _esegui(t: Dictionary) -> void:
	match t.t:
		"turno": _turno()
		"sfida": _chiedi_sfida()
		"evento": _evento(int(t.g), str(t.ev), int(t.ch), t.get("luogo", ""))
		"clima_chit": _chiedi_clima(int(t.g), str(t.da), str(t.a))
		"asta": _asta()
		"offerta": _chiedi_offerta(int(t.g))
		"vince_asta": _vince_asta()
		"eureka": _eureka(int(t.g), str(t.x), t.get("carta", {}))
		"piazza": _chiedi_piazza(int(t.g), t.carta)
		"attivita": _attivita()
		"impronta": _impronta()
		"fine_turno": _fine_turno()
		"neg": _chiedi_negoziazione(int(t.g), int(t.v))
		"bonus_e": _chiedi_bonus_e(int(t.g))
		"filo": _chiedi_filo(int(t.g), int(t.passi))
		"inventa": _chiedi_inventa(int(t.g), bool(t.get("eureka", false)))
		"spec": _chiedi_spec(int(t.g), int(t.n))
		"rivendica": _rivendica(int(t.g), t.c)
		"milank": _milank(str(t.da), str(t.a))

func _turno() -> void:
	var n: int = s.giocatori.size()
	s.att = int(s.att) + 1
	if int(s.att) >= n:
		s.att = 0
		s.giro = int(s.giro) + 1
		s.storia.append(_istantanea())
		if int(s.giro) > 80:
			_fine_partita("limite")
			return
	s.turno = int(s.turno) + 1
	s.mossi = []
	s.nuove = []
	var g := attivo()
	_scrivi("— Turno %d: %s (%s, classe dirigente %s)." % [s.turno, nome(g), D.SPECIE[col(g)], D.DISC_NOME[s.giocatori[g].corona]])
	s.coda = [{"t": "sfida"}, {"t": "attivita"}, {"t": "impronta"}, {"t": "fine_turno"}]
	s.slot = {}

func attivo() -> int:
	return int(s.ordine[int(s.att)])

func _istantanea() -> Dictionary:
	var pt := []
	for g in s.giocatori.size():
		pt.append(int(punti(g).totale))
	return {"giro": int(s.giro), "punti": pt, "migr": s.migr.duplicate(), "citta": s.citta.duplicate(true), "chit": s.chit.duplicate(), "filo": s.filo, "epoca": int(s.epoca)}

func _fine_turno() -> void:
	_rifornisci()
	s.coda.append({"t": "turno"})

# ================================================================ 1. sfida
func cima() -> Dictionary:
	return s.sfide[0] if not (s.sfide as Array).is_empty() else {}

func _chiedi_sfida() -> void:
	var g := attivo()
	var opz := []
	var c := cima()
	if c.is_empty():
		_fine_partita("mazzo")
		return
	if c.t == "sfida":
		if intel(g) > 0:
			var cd: Array = D.SFIDE[int(c.e)][int(c.i)]
			opz.append({"k": "sfida", "t": "Sfida gli dei: «%s»" % cd[0]})
	else:
		opz.append({"k": "cometa", "t": "Reclama la %s" % D.COMETE[int(c.e)] + (" (fine della partita)" if int(c.e) == 3 else "")})
	if int(s.giocatori[g].bell) > 0:
		opz.append({"k": "glob", "t": "Globalizzazione: scarta un presagio e sposta la filosofia"})
	opz.append({"k": "passa", "t": "Nessuna sfida"})
	if opz.size() == 1:
		return
	s.rich = {"g": g, "tipo": "sfida", "testo": "Fase della sfida", "opz": opz}

func _sfida(g: int) -> void:
	var c: Dictionary = s.sfide.pop_front()
	var cd: Array = D.SFIDE[int(c.e)][int(c.i)]
	s.ultima = {"e": int(c.e), "i": int(c.i), "g": g}
	_scrivi("%s sfida gli dei: «%s» (epoca %s). Eventi: %s e %s (%s)." % [nome(g), cd[0], D.EPOCA_NOME[int(c.e)], D.EV_NOME[cd[4]], D.EV_NOME[cd[5]], cd[6]])
	var nuovi := []
	for ev in [cd[4], cd[5]]:
		nuovi.append({"t": "evento", "g": g, "ev": ev, "ch": g, "luogo": cd[9]})
	if cd[5] in ["dsx", "ddx"]:
		pass
	else:
		nuovi.append({"t": "asta"})
	s.coda = nuovi + s.coda
	s.asta = {"e": int(c.e), "i": int(c.i), "ch": g, "migliore": -1, "valore": 0, "spesa": 0, "giro": []}

# ---------------------------------------------------------------- eventi
func _ordine_da(g: int) -> Array:
	var a := []
	var k: int = (s.ordine as Array).find(g)
	for x in s.giocatori.size():
		a.append(int(s.ordine[(k + x) % s.giocatori.size()]))
	return a

func _evento(g: int, ev: String, ch: int, luogo) -> void:
	match ev:
		"folla", "zoo":
			for v in _ordine_da(ch):
				var lim := urbanizzazione(v) if ev == "folla" else tv(v, "F")
				if lim > tv(v, "I"):
					_perdi_meta(v, "%s: %s si ammala" % [D.EV_NOME[ev], nome(v)])
					avanza_tech(v, "I", 99)
		"fame":
			for v in _ordine_da(ch):
				if urbanizzazione(v) > tv(v, "F"):
					_perdi_meta(v, "Carestia: %s" % nome(v))
		"inq":
			for v in _ordine_da(ch):
				if urbanizzazione(v) > tv(v, "E"):
					_scrivi("Inquinamento: %s." % nome(v))
					caos(v, 1)
					if anziani(v) > 0:
						_togli_anziani(v, 1)
					elif not citta_di(v).is_empty():
						_distruggi_citta(_citta_peggiore(v), false)
		"crisi":
			var tipo: String = D.FILO[s.filo].crisi
			for v in _ordine_da(ch):
				match tipo:
					"genocidio":
						if dissidenti(v) > int(s.giocatori[v].mist):
							_genocidio(v)
					"civile":
						if dissidenti(v) > diversita(v):
							_scrivi("Guerra civile: %s subisce 2 caos." % nome(v))
							caos(v, 2)
					"economica":
						if dissidenti(v) + int(s.giocatori[v].mist) > urbanizzazione(v):
							_scrivi("Crisi economica: %s subisce 2 caos." % nome(v))
							caos(v, 2)
		"cat":
			_catastrofe(ch, str(luogo))
		"fred":
			if av() and not s.chit.values().has("B"):
				_scrivi("Raffreddamento senza mari da ghiacciare: diventa deforestazione.")
				_cambia_clima(ch, "G", "O")
			else:
				_cambia_clima(ch, "B", "W")
		"cald":
			if av() and not s.chit.values().has("W"):
				_scrivi("Riscaldamento senza ghiacci da sciogliere: diventa forestazione.")
				_cambia_clima(ch, "O", "G")
			else:
				_cambia_clima(ch, "W", "B")
		"defo": _cambia_clima(ch, "G", "O")
		"fore": _cambia_clima(ch, "O", "G")
		"dsx", "ddx":
			var best := -1
			var bv := -1
			for v in _ordine_da(ch):
				var x := dissidenti(v) if ev == "dsx" else int(s.giocatori[v].mist)
				if x > bv:
					bv = x
					best = v
			_scrivi("%s: niente asta, la carta va a %s." % [D.EV_NOME[ev], nome(best)])
			s.asta.migliore = best
			s.asta.spesa = 0
			s.coda.push_front({"t": "vince_asta"})

func _perdi_meta(v: int, perche: String) -> void:
	var nc: int = citta_di(v).size() / 2
	var na: int = anziani(v) / 2
	_scrivi("%s: perde %d città e %d anziani." % [perche, nc, na])
	for k in nc:
		_distruggi_citta(_citta_peggiore(v), false)
	_togli_anziani(v, na)

func _citta_peggiore(v: int) -> int:
	var best := -1
	var bv := 999
	for h in citta_di(v):
		var c: Dictionary = s.citta[str(h)]
		var rr: Dictionary = es(h).ris[int(c.r)]
		var val := 1
		if rr.c in ["guerra", "petrolio", "uranio"]:
			val = 3
		if val < bv:
			bv = val
			best = h
	return best

func _distruggi_citta(h: int, con_caos: bool) -> void:
	if h < 0 or not s.citta.has(str(h)):
		return
	var v := int(s.citta[str(h)].g)
	s.citta.erase(str(h))
	s.giocatori[v].citta = int(s.giocatori[v].citta) + 1
	if con_caos:
		caos(v, 1)

func _togli_migrante(sp: int, con_caos: bool) -> void:
	if not s.migr.has(str(sp)):
		return
	var v := int(s.migr[str(sp)])
	s.migr.erase(str(sp))
	if con_caos:
		_caos_da(v, sp)
	else:
		s.giocatori[v].pool = int(s.giocatori[v].pool) + 1

## toglie anziani dal mercato (prima dove ne ha meno), tornano al Libero Arbitrio
func _togli_anziani(g: int, n: int) -> void:
	for k in n:
		var best := []
		var bv := 999
		for d in D.DISC:
			for r in 3:
				var c = s.mercato[d][r]
				if c == null:
					continue
				var x := int((c.anz as Dictionary).get(str(g), 0))
				if x > 0 and x < bv:
					bv = x
					best = [d, r]
		if best.is_empty():
			return
		var cc: Dictionary = s.mercato[best[0]][best[1]]
		cc.anz[str(g)] = int(cc.anz[str(g)]) - 1
		if int(cc.anz[str(g)]) <= 0:
			cc.anz.erase(str(g))
		s.giocatori[g].lib = int(s.giocatori[g].lib) + 1

func _genocidio(v: int) -> void:
	var p: Dictionary = s.giocatori[v]
	var scelta := []
	for d in D.DISC:
		for i in (p.tab[d] as Array).size():
			if p.tab[d][i].d:
				scelta = [d, i]
	if scelta.is_empty():
		for d in D.DISC:
			if not (p.tab[d] as Array).is_empty():
				scelta = [d, 0]
				break
	if scelta.is_empty():
		return
	var f: Dictionary = p.tab[scelta[0]][scelta[1]]
	p.tab[scelta[0]].remove_at(scelta[1])
	_scrivi("Genocidio: %s perde la fondazione «%s»." % [nome(v), carta(f)[0]])
	if f.d:
		_sopprimi_uno(v)

func _catastrofe(ch: int, luogo: String) -> void:
	var h := -1
	for id in MAPPA.es:
		if es(id).cat == luogo and luogo != "":
			h = int(id)
	if h < 0:
		_scrivi("Catastrofe: colpisce una terra deserta.")
		return
	_scrivi("Catastrofe: %s." % luogo)
	_distruggi_citta(h, false)
	for sp in es(h).v:
		_togli_migrante(int(sp), false)
	if s.chit.has(str(h)):
		var c: String = s.chit[str(h)]
		var nuovo: String = {"B": "W", "W": "B", "G": "O", "O": "G"}[c]
		s.chit.erase(str(h))
		s.coda.push_front({"t": "clima_chit", "g": ch, "da": "fisso", "a": nuovo})
	_controlla_diaspora()

func _cambia_clima(ch: int, da: String, a: String) -> void:
	var cand := []
	for k in s.chit:
		if s.chit[k] == da:
			cand.append(int(k))
	if cand.is_empty():
		_scrivi("%s: nessun chip da girare." % {"W": "Riscaldamento", "B": "Raffreddamento", "G": "Deforestazione", "O": "Forestazione"}[da])
		return
	s.coda.push_front({"t": "clima_chit", "g": ch, "da": da, "a": a})
	if av() and da in ["B", "W"] and a in ["B", "W"]:
		s.coda.insert(1, {"t": "milank", "da": da, "a": a})

## gioco avanzato (J1): se restano chip da girare si pesca una carta avanzata dell'epoca; se ha lo stesso evento,
## tutti i chip girano (era glaciale o deglaciazione)
func _milank(da: String, a: String) -> void:
	if not s.chit.values().has(da):
		return
	var av_e: Array = s.get("avanzi", [[], [], [], []])[int(s.epoca)]
	if av_e.is_empty():
		return
	var i: int = av_e[rng.randi_range(0, av_e.size() - 1)]
	var cd: Array = D.SFIDE[int(s.epoca)][i]
	var ev := "fred" if da == "B" else "cald"
	_scrivi("Cicli di Milankovitch: si guarda «%s» tra le carte avanzate dell'epoca." % cd[0])
	if not (cd[4] == ev or cd[5] == ev):
		return
	_scrivi("%s: tutti i chip %s diventano %s!" % ["Era glaciale" if da == "B" else "Deglaciazione", _nome_clima(da), _nome_clima(a)])
	for k in s.chit.keys():
		if s.chit[k] != da:
			continue
		var dest := destinazioni_clima(a)
		if dest.is_empty():
			s.chit[k] = a
			continue
		_applica_clima({"da": int(k), "h": dest[rng.randi_range(0, dest.size() - 1)]}, a)

func destinazioni_clima(a: String) -> Array:
	var r := []
	for id in MAPPA.es:
		var e: Dictionary = MAPPA.es[id]
		if e.anello == a and not s.chit.has(str(id)):
			r.append(int(id))
	return r

func _chiedi_clima(ch: int, da: String, a: String) -> void:
	var opz := []
	var dest := destinazioni_clima(a)
	if dest.is_empty():
		if da != "fisso":
			# si gira sul posto
			for k in s.chit:
				if s.chit[k] == da:
					s.chit[k] = a
					break
		return
	if da == "fisso":
		for h in dest:
			opz.append({"k": "dest", "h": h, "t": "Chip %s su %s" % [_nome_clima(a), nome_esagono(h)]})
	else:
		for k in s.chit:
			if s.chit[k] != da:
				continue
			for h in dest:
				opz.append({"k": "dest", "da": int(k), "h": h, "t": "%s: da %s a %s" % [_nome_clima(a), nome_esagono(int(k)), nome_esagono(h)]})
	s.rich = {"g": ch, "tipo": "clima", "testo": "Sposta il chip clima (%s)" % _nome_clima(a), "opz": opz, "a": a}

func _nome_clima(c: String) -> String:
	return {"W": "ghiaccio", "B": "mare", "O": "deserto", "G": "giungla"}.get(c, c)

func nome_esagono(h: int) -> String:
	var e := es(h)
	if not (e.ris as Array).is_empty():
		return str(e.ris[0].n)
	return {"O": "oceano", "I": "ghiaccio", "S": "piattaforma", "L": "terra"}.get(e.tipo, "esagono")

func _applica_clima(x: Dictionary, a: String) -> void:
	if x.has("da"):
		s.chit.erase(str(x.da))
	var h := int(x.h)
	s.chit[str(h)] = a
	if s.citta.has(str(h)):
		_scrivi("  il chip distrugge la città di %s." % nome(int(s.citta[str(h)].g)))
		_distruggi_citta(h, false)

# ---------------------------------------------------------------- asta
func bonus_offerta(g: int, e: int, i: int) -> int:
	var b := 0
	if bool(D.SFIDE[e][i][1]):
		b += int(s.giocatori[g].mist)
	var fav: String = D.FILO[s.filo].fav
	if fav != "" and s.giocatori[g].corona == fav:
		b += 1
	return b

func _asta() -> void:
	var a: Dictionary = s.asta
	var giro := []
	for v in _ordine_da(int(a.ch)):
		if intel(v) > 0:
			giro.append(v)
	a.giro = giro
	var nuovi := []
	for v in giro:
		nuovi.append({"t": "offerta", "g": v})
	nuovi.append({"t": "vince_asta"})
	s.coda = nuovi + s.coda

func _chiedi_offerta(g: int) -> void:
	var a: Dictionary = s.asta
	var bon := bonus_offerta(g, int(a.e), int(a.i))
	var opz := [{"k": "passa", "t": "Passa"}]
	for n in range(1, intel(g) + 1):
		if n + bon > int(a.valore):
			opz.append({"k": "offri", "n": n, "t": "Offri %d anzian%s (vale %d)" % [n, "o" if n == 1 else "i", n + bon]})
	if opz.size() == 1:
		return
	var cd: Array = D.SFIDE[int(a.e)][int(a.i)]
	var t := "Asta per «%s»" % cd[0]
	if int(a.migliore) >= 0:
		t += ": la migliore offerta è di %s (vale %d)" % [nome(int(a.migliore)), int(a.valore)]
	s.rich = {"g": g, "tipo": "offerta", "testo": t, "opz": opz}

func _vince_asta() -> void:
	var a: Dictionary = s.asta
	var g := int(a.migliore)
	var cd: Array = D.SFIDE[int(a.e)][int(a.i)]
	if g < 0:
		_scrivi("Nessuno offre: «%s» esce dal gioco." % cd[0])
		return
	if int(a.spesa) > 0:
		_spendi_intel(g, int(a.spesa))
		_scrivi("%s vince «%s» spendendo %d anzian%s." % [nome(g), cd[0], int(a.spesa), "o" if int(a.spesa) == 1 else "i"])
	var fond := {"e": int(a.e), "i": int(a.i), "o": 0, "d": false}
	var nuovi := []
	for x in cd[7]:
		if x != "pur":
			nuovi.append({"t": "eureka", "g": g, "x": x})
	nuovi.append({"t": "piazza", "g": g, "carta": fond})
	s.coda = nuovi + s.coda

func requisito_ok(g: int, req: String) -> bool:
	if req == "":
		return true
	return tv(g, req.left(1)) >= int(req.substr(1))

func _chiedi_piazza(g: int, f: Dictionary) -> void:
	var cd: Array = carta(f)
	if not requisito_ok(g, cd[8]):
		_scrivi("%s non ha il requisito (%s %s): «%s» esce dal gioco." % [nome(g), D.TECH_NOME[cd[8].left(1)], cd[8].substr(1), cd[0]])
		return
	var opz := []
	for o in 2:
		var b: Array = cd[2 + o]
		var t := "%s: %s" % [D.DISC_NOME[b[0]], " / ".join((b[1] as Array).map(func(x): return testo_opzione(x)))]
		if b[0] != s.giocatori[g].corona:
			t += " (rivoluzione quieta)"
		opz.append({"k": "orienta", "o": o, "t": t})
	s.rich = {"g": g, "tipo": "piazza", "testo": "Orienta la fondazione «%s»" % cd[0], "opz": opz, "carta": f}

func _piazza(g: int, f: Dictionary, o: int) -> void:
	f.o = o
	var cd: Array = carta(f)
	var d: String = banda(f)[0]
	var p: Dictionary = s.giocatori[g]
	if d != p.corona:
		_rivoluzione(g, false, d)
	p.tab[d].append(f)
	_scrivi("%s mette «%s» come fondazione della %s." % [nome(g), cd[0], D.DISC_NOME[d]])
	if (cd[7] as Array).has("pur"):
		var altre: Array = p.tab[d]
		var tenute := [f]
		for x in altre:
			if x == f:
				continue
			if x.d:
				_sopprimi_uno(g)
		p.tab[d] = tenute
		_scrivi("  Purga: le altre fondazioni della %s vengono scartate." % D.DISC_NOME[d])

func testo_opzione(x: String) -> String:
	var parti := x.split(">")
	var t := _nome_az(parti[0])
	if parti.size() > 1:
		t += " poi " + _nome_az(parti[1])
	return t

func _nome_az(a: String) -> String:
	if a.length() >= 2 and D.TECH.has(a.left(1)) and a.substr(1).is_valid_int():
		return "%s %s" % [D.TECH_NOME[a.left(1)], a.substr(1)]
	var base := a.split("*")[0]
	return D.AZ.get(base, a)

# ---------------------------------------------------------------- eureka e avanzamenti
func _eureka(g: int, x: String, _c) -> void:
	avanzamento(g, x)

## applica un avanzamento (o un'azione semplice come la demagogia); restituisce true se ha avuto effetto
func avanzamento(g: int, x: String) -> bool:
	var p: Dictionary = s.giocatori[g]
	if x.length() >= 2 and D.TECH.has(x.left(1)) and x.substr(1).is_valid_int():
		return avanza_tech(g, x.left(1), int(x.substr(1)))
	match x:
		"enc":
			if int(p.emo) > 0:
				p.emo -= 1
				p.voc += 1
				_scrivi("  %s encefalizza (emozione al vocabolario)." % nome(g))
				return true
		"abs":
			if int(p.voc) > 0:
				p.voc -= 1
				p.lib += 1
				_scrivi("  %s astrae (vocabolario al Libero Arbitrio)." % nome(g))
				return true
		"art":
			if int(p.mist) > 0:
				p.mist -= 1
				p.lib += 1
				_scrivi("  %s fa arte (misticismo al Libero Arbitrio)." % nome(g))
				return true
		"pre":
			for k in ["emo", "voc", "lib"]:
				if int(p[k]) > 0:
					p[k] = int(p[k]) - 1
					p.mist += 1
					_scrivi("  %s prega (+1 misticismo)." % nome(g))
					return true
		"dem":
			s.coda.push_front({"t": "filo", "g": g, "passi": 1})
			return true
		"inv":
			if not inventabili(g).is_empty():
				s.coda.push_front({"t": "inventa", "g": g, "eureka": true})
				return true
		"caos":
			caos(g, 1)
			return true
	if x.begins_with("cull"):
		_cull(g, int(x.substr(4)))
		return true
	return false

func avanza_tech(g: int, t: String, mx: int) -> bool:
	var p: Dictionary = s.giocatori[g]
	var i := int(p.tech[t])
	if i >= 5 or tv(g, t) >= mx:
		return false
	p.tech[t] = i + 1
	_scrivi("  %s: %s sale a %d (%s)." % [nome(g), D.TECH_NOME[t], tv(g, t), D.STADIO_NOME[t][i + 1]])
	if t == "E" and tv(g, t) in [6, 7]:
		s.coda.push_front({"t": "bonus_e", "g": g})
	return true

func _chiedi_bonus_e(g: int) -> void:
	var opz := []
	for t in D.TECH:
		if t != "E" and int(s.giocatori[g].tech[t]) < 5:
			opz.append({"k": "tech", "x": t, "t": "+1 %s" % D.TECH_NOME[t]})
	if opz.is_empty():
		return
	s.rich = {"g": g, "tipo": "bonus_e", "testo": "Bonus dell'energia: avanza un'altra tecnologia", "opz": opz}

func vicini_filo(p: String) -> Array:
	if p == "S":
		return ["I1", "P1", "C1"]
	var a: String = p.left(1)
	var n := int(p.substr(1))
	var r := []
	r.append("S" if n == 1 else "%s%d" % [a, n - 1])
	if n < 3:
		r.append("%s%d" % [a, n + 1])
	return r

func _chiedi_filo(g: int, passi: int) -> void:
	var raggiunti := {s.filo: 0}
	var fr := [s.filo]
	while not fr.is_empty():
		var x: String = fr.pop_front()
		if int(raggiunti[x]) >= passi:
			continue
		for y in vicini_filo(x):
			if not raggiunti.has(y):
				raggiunti[y] = int(raggiunti[x]) + 1
				fr.append(y)
	var opz := []
	if passi == 1:
		opz.append({"k": "filo", "p": s.filo, "t": "Lascia la filosofia su %s" % D.FILO[s.filo].n})
	for y in raggiunti:
		if y == s.filo:
			continue
		var t := "Filosofia su %s" % D.FILO[y].n
		var no: String = D.FILO[y].no
		if no != "":
			t += " (niente punteggio %s)" % D.DISC_NOME[no].to_lower()
		opz.append({"k": "filo", "p": y, "t": t})
	s.rich = {"g": g, "tipo": "filo", "testo": "Sposta la filosofia", "opz": opz}

# ---------------------------------------------------------------- caos e rivoluzioni
## spazi di dissenso liberi nella colonna dirigente
func spazi_dissenso(g: int) -> Array:
	var p: Dictionary = s.giocatori[g]
	var a := []
	if not p.diss_cor:
		a.append(-1)
	var col_t: Array = p.tab[p.corona]
	for i in range(col_t.size() - 1, -1, -1):
		var f: Dictionary = col_t[i]
		if banda(f)[2] and not f.d:
			a.append(i)
	return a

func caos(g: int, n: int) -> void:
	for k in n:
		if s.fine:
			return
		var spazi := spazi_dissenso(g)
		if spazi.is_empty():
			_rivoluzione(g, true, "")
			continue
		var mm := migranti_di(g)
		if not mm.is_empty() and mm.size() + citta_di(g).size() > 1:
			var sp := _migrante_sacrificabile(g)
			s.migr.erase(str(sp))
		elif int(s.giocatori[g].pool) > 0:
			s.giocatori[g].pool = int(s.giocatori[g].pool) - 1
		elif not mm.is_empty():
			s.migr.erase(str(mm[0]))
		else:
			continue
		_metti_dissidente(g, spazi[0])
		_scrivi("  %s subisce un caos: un migrante diventa dissidente." % nome(g))
	_controlla_diaspora()

## caos causato da un migrante già tolto dalla mappa (guerra, schiavitù)
func _caos_da(g: int, _sp: int) -> void:
	var spazi := spazi_dissenso(g)
	if spazi.is_empty():
		s.giocatori[g].pool = int(s.giocatori[g].pool) + 1
		_rivoluzione(g, true, "")
		return
	_metti_dissidente(g, spazi[0])
	_scrivi("  un migrante di %s diventa dissidente." % nome(g))

func _metti_dissidente(g: int, i: int) -> void:
	var p: Dictionary = s.giocatori[g]
	if i < 0:
		p.diss_cor = true
	else:
		p.tab[p.corona][i].d = true

func _migrante_sacrificabile(g: int) -> int:
	var best := -1
	var bv := -999
	for sp in migranti_di(g):
		var v := 0
		for h in esagoni_di_spot(sp):
			if occupanti(int(h)) > tv(g, "F"):
				v += 3
			if abitabile(int(h)) and not s.citta.has(str(h)):
				v -= 2
		if sp == int(MAPPA.partenza[col(g)]):
			v -= 1
		if v > bv:
			bv = v
			best = sp
	return best

## sopprime un dissidente: torna nella riserva e costa un anziano, o una città, o un migrante
func _sopprimi_uno(g: int, solo_citta := false) -> void:
	var p: Dictionary = s.giocatori[g]
	p.pool = int(p.pool) + 1
	if not solo_citta and intel(g) > 0:
		_spendi_intel(g, 1)
	elif not citta_di(g).is_empty():
		_distruggi_citta(_citta_peggiore(g), false)
	elif migranti_di(g).size() > 1:
		var sp := _migrante_sacrificabile(g)
		s.migr.erase(str(sp))
		p.pool = int(p.pool) + 1

func sopprimi_tutti(g: int, solo_citta := false) -> int:
	var p: Dictionary = s.giocatori[g]
	var n := 0
	if p.diss_cor:
		p.diss_cor = false
		_sopprimi_uno(g, solo_citta)
		n += 1
	for d in D.DISC:
		for f in p.tab[d]:
			if f.d:
				f.d = false
				_sopprimi_uno(g, solo_citta)
				n += 1
	return n

func _rivoluzione(g: int, caotica: bool, verso: String) -> void:
	var p: Dictionary = s.giocatori[g]
	var n := sopprimi_tutti(g)
	var nuova := verso
	if caotica:
		var col_t: Array = p.tab[p.corona]
		if col_t.is_empty():
			_scrivi("Rivoluzione caotica di %s: %d dissidenti soppressi, la classe dirigente resta." % [nome(g), n])
			_fine_attivita_se(g)
			return
		var f: Dictionary = col_t.pop_back()
		f.o = 1 - int(f.o)
		f.d = false
		nuova = banda(f)[0]
		p.tab[nuova].append(f)
		_scrivi("Rivoluzione caotica di %s: «%s» si capovolge, la classe dirigente passa alla %s." % [nome(g), carta(f)[0], D.DISC_NOME[nuova]])
	else:
		_scrivi("Rivoluzione quieta di %s: la classe dirigente passa alla %s (%d dissidenti soppressi)." % [nome(g), D.DISC_NOME[nuova], n])
	var vecchia := str(p.corona)
	p.corona = nuova
	_trasferisci_inv(g, vecchia, nuova)
	_fine_attivita_se(g)

func _fine_attivita_se(g: int) -> void:
	if s.fase == "attivita" and attivo() == g:
		s.slot = {"fine": true}

func _controlla_diaspora() -> void:
	for g in s.giocatori.size():
		if segnalini(g) > 0:
			continue
		var p0: int = MAPPA.partenza[col(g)]
		var best := -1
		var bd := 1e9
		var o: Dictionary = MAPPA.spot[p0]
		for sp in MAPPA.spot:
			var spi := int(sp)
			if not terra(spi) or s.migr.has(str(spi)):
				continue
			var ok := false
			for h in esagoni_di_spot(spi):
				if abitabile(int(h)):
					ok = true
			if not ok:
				continue
			var q: Dictionary = MAPPA.spot[spi]
			var dd: float = Vector2(q.x, q.y).distance_squared_to(Vector2(o.x, o.y))
			if dd < bd:
				bd = dd
				best = spi
		if best >= 0:
			s.migr[str(best)] = g
			if int(s.giocatori[g].pool) > 0:
				s.giocatori[g].pool = int(s.giocatori[g].pool) - 1
			_scrivi("  Diaspora: %s riparte da un nuovo spot." % nome(g))

# ================================================================ cometa e globalizzazione
func _cometa(g: int) -> void:
	var c: Dictionary = s.sfide.pop_front()
	var e := int(c.e)
	_scrivi("%s reclama la %s." % [nome(g), D.COMETE[e]])
	if e == 3:
		_fine_partita("cometa")
		return
	for v in _ordine_da(g):
		caos(v, 1)
	# mercato rinnovato
	for d in D.DISC:
		for r in 3:
			var cc = s.mercato[d][r]
			if cc != null and (cc.anz as Dictionary).is_empty():
				s.mercato[d][r] = null
	s.epoca = e + 1
	_prepara_mazzi(e + 1)
	_rifornisci()
	var chiave: String = D.COMETA_PUNTI[e]
	var disc: String = ["C", "P", "I"][e]
	for v in s.giocatori.size():
		var n := 0
		for w in s.giocatori.size():
			if w != v and _misura(w, chiave) < _misura(v, chiave):
				n += 1
		if n > 0:
			s.giocatori[v].gettoni[disc] = int(s.giocatori[v].gettoni[disc]) + n
			_scrivi("  %s prende %d gettoni vittoria (%s)." % [nome(v), n, D.DISC_NOME[disc]])
	s.giocatori[g].bell = int(s.giocatori[g].bell) + 1
	_scrivi("Inizia l'epoca %s." % D.EPOCA_NOME[e + 1])

func _misura(g: int, k: String) -> int:
	match k:
		"mist": return int(s.giocatori[g].mist)
		"urb": return urbanizzazione(g)
		"div": return diversita(g)
	return 0

# ================================================================ 2. attività
func _attivita() -> void:
	var g := attivo()
	s.fase = "attivita"
	if s.slot.is_empty():
		s.slot = {"col": s.giocatori[g].corona, "pos": 0}
	if s.slot.get("fine", false):
		s.fase = ""
		s.slot = {}
		return
	var opz := opzioni_slot(g)
	if opz.is_empty():
		_slot_avanti(g)
		s.coda.push_front({"t": "attivita"})
		return
	opz.append({"k": "salta", "t": "Salta"})
	s.rich = {"g": g, "tipo": "attivita", "testo": descrivi_slot(g), "opz": opz}

## elenco delle carte attive nella colonna: fondazioni dalla più recente, poi le due righe della placca
func slot_lista(g: int, d: String) -> Array:
	var p: Dictionary = s.giocatori[g]
	var a := []
	var col_t: Array = p.tab[d]
	for i in range(col_t.size() - 1, -1, -1):
		a.append({"f": i})
	a.append({"pl": 1})
	a.append({"pl": 0})
	if av():
		for i in (inv_di(g)[d] as Array).size():
			a.append({"iv": i})
	return a

func slot_corrente(g: int) -> Dictionary:
	var l := slot_lista(g, str(s.slot.col))
	var pos := int(s.slot.pos)
	if pos >= l.size():
		return {}
	return l[pos]

func descrivi_slot(g: int) -> String:
	var sl := slot_corrente(g)
	if sl.is_empty():
		return ""
	var d := str(s.slot.col)
	if sl.has("f"):
		return "Attività: fondazione «%s»" % carta(s.giocatori[g].tab[d][int(sl.f)])[0]
	if sl.has("iv"):
		return "Attività: invenzione «%s»" % nome_idea(inv_di(g)[d][int(sl.iv)])
	return "Attività: placca della specie, %s, riga %d" % [D.DISC_NOME[d], 2 - int(sl.pl)]

func opzioni_slot(g: int) -> Array:
	var sl := slot_corrente(g)
	if sl.is_empty():
		return []
	var d := str(s.slot.col)
	var lista := []
	var em := []
	if sl.has("f"):
		var f: Dictionary = s.giocatori[g].tab[d][int(sl.f)]
		if f.d:
			return []
		lista = banda(f)[1]
	elif sl.has("iv"):
		var v: Dictionary = inv_di(g)[d][int(sl.iv)]
		lista = banda_inv(v)[1]
		for o in v.em:
			if int(o) != g:
				em.append(int(o))
	else:
		lista = D.PLACCA[d][int(sl.pl)]
	var opz := []
	for x in lista:
		var parti: PackedStringArray = str(x).split(">")
		var a: String = parti[0]
		var cons: String = parti[1] if parti.size() > 1 else ""
		if not azione_possibile(g, a):
			continue
		var o := {"k": "az", "a": a, "c": cons, "t": testo_opzione(x)}
		if not em.is_empty():
			o.em = em
		opz.append(o)
	return opz

func azione_possibile(g: int, a: String) -> bool:
	var p: Dictionary = s.giocatori[g]
	var base: String = a.split("*")[0]
	if D.NON_USATE.has(base) and not av():
		return false
	if a.length() >= 2 and D.TECH.has(a.left(1)) and a.substr(1).is_valid_int():
		return int(p.tech[a.left(1)]) < 5 and tv(g, a.left(1)) < int(a.substr(1))
	if a.contains("*"):
		var soglia := int(a.split("*")[1])
		if tv(g, "F") + tv(g, "E") < soglia:
			return false
	match base:
		"enc": return int(p.emo) > 0
		"abs": return int(p.voc) > 0
		"art": return int(p.mist) > 0
		"pre": return int(p.emo) + int(p.voc) + int(p.lib) > 0
		"dem": return true
		"caos": return true
		"sp": return not mosse_diffusione(g).is_empty()
		"war", "pred", "ens", "tra": return not mosse_transazione(g, base).is_empty()
		"dom", "cul", "pro", "lux", "met": return not mosse_urbanizza(g, base).is_empty()
		"spe": return int(p.lib) > 0 and _idee_mercato().size() > 0
		"arti": return int(p.lib) > 0 and _idee_mercato().size() > 0
		"inv": return not inventabili(g).is_empty()
		"lib": return anziani(g) >= tv(g, "N") and int(p.tech.N) < 5
		"ele": return intel(g) >= 1
		"con": return _fondazioni_tutte(g).size() > 0
		"cw": return intel(g) >= 1 and _vittime_cw(g).size() > 0
		"exo": return int(p.lib) > 0 and not bersagli_exo(g).is_empty()
		"rac": return not bersagli_rac(g).is_empty()
		"sci": return not candidati_lore(g, "I").is_empty()
		"pse": return not candidati_lore(g, "C").is_empty()
	return false

func _idee_mercato() -> Array:
	var a := []
	for d in D.DISC:
		for r in 3:
			if s.mercato[d][r] != null:
				a.append([d, r])
	return a

func inventabili(g: int) -> Array:
	var a := []
	for d in D.DISC:
		for r in 3:
			var c = s.mercato[d][r]
			if c == null:
				continue
			var mio := int((c.anz as Dictionary).get(str(g), 0))
			var tot := 0
			for k in c.anz:
				tot += int(c.anz[k])
			if mio >= 1 and tot >= r + 1:
				a.append([d, r])
	return a

func _fondazioni_tutte(g: int) -> Array:
	var a := []
	for d in D.DISC:
		for i in (s.giocatori[g].tab[d] as Array).size():
			a.append([d, i])
	return a

func _vittime_cw(g: int) -> Array:
	var a := []
	for v in s.giocatori.size():
		if v != g and benessere(v) < benessere(g):
			a.append(v)
	return a

func _slot_avanti(g: int) -> void:
	s.slot.pos = int(s.slot.pos) + 1
	var l := slot_lista(g, str(s.slot.col))
	if int(s.slot.pos) >= l.size():
		s.slot = {"fine": true}

## seconda fase di un'azione con bersagli: s.rich tipo "bersaglio"
func _esegui_azione(g: int, a: String, cons: String) -> void:
	var base: String = a.split("*")[0]
	var p: Dictionary = s.giocatori[g]
	s.slot.cons = cons
	match base:
		"sp":
			var mm := mosse_diffusione(g)
			var opz := []
			for m in mm:
				opz.append({"k": "sp", "m": m, "t": _testo_mossa(g, m), "spot": int(m.a)})
			s.rich = {"g": g, "tipo": "bersaglio", "testo": "Diffondere: scegli dove", "opz": opz, "az": "sp"}
			return
		"war", "pred", "ens", "tra":
			var mm2 := mosse_transazione(g, base)
			var opz2 := []
			for m in mm2:
				opz2.append({"k": "tr", "m": m, "t": _testo_transazione(g, m), "spot": int(m.a)})
			s.rich = {"g": g, "tipo": "bersaglio", "testo": "%s: scegli il bersaglio" % D.AZ[base], "opz": opz2, "az": base}
			return
		"dom", "cul", "pro", "lux", "met":
			var mu := mosse_urbanizza(g, base)
			var opz3 := []
			for m in mu:
				var rr: Dictionary = es(int(m.h)).ris[int(m.r)]
				opz3.append({"k": "urb", "m": m, "t": "Città su %s (%s)" % [rr.n, nome_esagono(int(m.h))], "hex": int(m.h)})
			s.rich = {"g": g, "tipo": "bersaglio", "testo": "%s: scegli la città" % D.AZ[base], "opz": opz3, "az": base}
			return
		"spe":
			s.coda.push_front({"t": "spec", "g": g, "n": tv(g, "N")})
		"arti":
			s.coda.push_front({"t": "spec", "g": g, "n": 1})
		"inv":
			s.coda.push_front({"t": "inventa", "g": g})
		"lib":
			_togli_anziani_spesi(g, tv(g, "N"))
			avanza_tech(g, "N", 99)
			_scrivi("%s usa la biblioteca." % nome(g))
		"ele":
			var opz4 := []
			for d in D.DISC:
				opz4.append({"k": "ele", "d": d, "t": "Classe dirigente: %s" % D.DISC_NOME[d] + (" (resta)" if d == p.corona else "")})
			s.rich = {"g": g, "tipo": "bersaglio", "testo": "Eleggere: scegli la classe dirigente", "opz": opz4, "az": "ele"}
			return
		"con":
			var opz5 := []
			for x in _fondazioni_tutte(g):
				var f: Dictionary = p.tab[x[0]][x[1]]
				var altra: String = carta(f)[2 if int(f.o) == 1 else 3][0]
				opz5.append({"k": "con", "d": x[0], "i": x[1], "t": "Capovolgi «%s» (%s a %s)" % [carta(f)[0], D.DISC_NOME[x[0]], D.DISC_NOME[altra]]})
			s.rich = {"g": g, "tipo": "bersaglio", "testo": "Costituzione: scegli la fondazione", "opz": opz5, "az": "con"}
			return
		"exo":
			var opz7 := []
			for x in bersagli_exo(g):
				var v: Dictionary = inv_di(int(x[0]))[x[1]][int(x[2])]
				opz7.append({"k": "exo", "v": int(x[0]), "d": x[1], "i": int(x[2]), "t": "Emissario su «%s» di %s" % [nome_idea(v), nome(int(x[0]))]})
			s.rich = {"g": g, "tipo": "bersaglio", "testo": "Esogamia: scegli l'invenzione avversaria", "opz": opz7, "az": "exo"}
			return
		"rac":
			var opz8 := []
			for x in bersagli_rac(g):
				var v2: Dictionary = inv_di(g)[x[0]][int(x[1])]
				opz8.append({"k": "rac", "d": x[0], "i": int(x[1]), "o": int(x[2]), "t": "Caccia l'emissario di %s da «%s»" % [nome(int(x[2])), nome_idea(v2)]})
			s.rich = {"g": g, "tipo": "bersaglio", "testo": "Razzismo: scegli l'emissario", "opz": opz8, "az": "rac"}
			return
		"sci", "pse":
			var opz9 := []
			for k in candidati_lore(g, "I" if base == "sci" else "C"):
				opz9.append({"k": "sci", "l": k, "t": "Prendi «%s» dalla tradizione" % nome_idea(s.lore[k])})
			s.rich = {"g": g, "tipo": "bersaglio", "testo": "%s: scegli l'idea dalla tradizione" % D.AZ[base], "opz": opz9, "az": base}
			return
		"cw":
			var opz6 := []
			for v in _vittime_cw(g):
				opz6.append({"k": "cw", "v": v, "t": "Caos a %s" % nome(v)})
			s.rich = {"g": g, "tipo": "bersaglio", "testo": "Guerra fredda: scegli l'avversario", "opz": opz6, "az": "cw"}
			return
		_:
			avanzamento(g, a)
	_conseguente(g)

func _conseguente(g: int) -> void:
	var cons := str(s.slot.get("cons", ""))
	s.slot.cons = ""
	if cons != "":
		_scrivi("  conseguente: %s." % _nome_az(cons))
		match cons:
			"dom", "pro", "cul":
				if not mosse_urbanizza(g, cons).is_empty():
					_esegui_azione(g, cons, "")
					return
			"pse", "exo", "sci", "rac":
				if av() and azione_possibile(g, cons):
					_esegui_azione(g, cons, "")
					return
			"pred":
				if not mosse_transazione(g, "pred").is_empty():
					_esegui_azione(g, "pred", "")
					return
			_:
				avanzamento(g, cons)

func _togli_anziani_spesi(g: int, n: int) -> void:
	_togli_anziani(g, n)

func _testo_mossa(_g: int, m: Dictionary) -> String:
	var da := "dalla città di %s" % nome_esagono(int(m.h)) if int(m.h) >= 0 else ("nuovo migrante" if m.nuovo else "migrante")
	return "%s verso %s" % [da, _nome_spot(int(m.a))]

func _nome_spot(sp: int) -> String:
	var hh := esagoni_di_spot(sp)
	var nomi := []
	for h in hh:
		var e := es(int(h))
		if not (e.ris as Array).is_empty():
			nomi.append(str(e.ris[0].n))
	if nomi.is_empty():
		return "spot %d" % sp
	return "spot fra " + ", ".join(nomi.slice(0, 2))

func _testo_transazione(_g: int, m: Dictionary) -> String:
	var v := nome(int(m.vittima))
	var cosa := ("il migrante di %s" % v) if m.bers == "m" else ("la città di %s su %s" % [v, nome_esagono(int(m.hc))])
	return "%s contro %s" % [D.AZ[m.tipo], cosa]

func _muovi(g: int, m: Dictionary) -> void:
	var p: Dictionary = s.giocatori[g]
	if bool(m.nuovo):
		if int(p.pool) > 0:
			p.pool = int(p.pool) - 1
	else:
		s.migr.erase(str(m.da))
	s.migr[str(m.a)] = g
	s.mossi.append(int(m.a))

func _diffondi(g: int, m: Dictionary) -> void:
	_muovi(g, m)
	_scrivi("%s si diffonde verso %s." % [nome(g), _nome_spot(int(m.a))])

func _transazione(g: int, m: Dictionary) -> void:
	var p: Dictionary = s.giocatori[g]
	var v := int(m.vittima)
	var tipo: String = m.tipo
	# il migrante parte
	if bool(m.nuovo):
		if int(p.pool) > 0:
			p.pool = int(p.pool) - 1
	else:
		s.migr.erase(str(m.da))
	var dest := int(m.a)
	match tipo:
		"tra":
			p.pool = int(p.pool) + 1
			_scrivi("%s commercia con %s: entrambi ricevono una negoziazione." % [nome(g), nome(v)])
			s.coda.push_front({"t": "neg", "g": v, "v": g})
			s.coda.push_front({"t": "neg", "g": g, "v": v})
		"war":
			if m.bers == "m":
				var mg := tv(g, "M")
				var mv := tv(v, "M")
				var corazza: bool = p.corazza and s.epoca == 0
				var perde_v := mg >= mv or corazza
				var perde_g := mv >= mg and not corazza
				_scrivi("%s attacca il migrante di %s (metallurgia %d contro %d)." % [nome(g), nome(v), mg, mv])
				if perde_v:
					s.migr.erase(str(dest))
					_caos_da(v, dest)
				if perde_g:
					_caos_da(g, dest)
				elif perde_v:
					s.migr[str(dest)] = g
					s.mossi.append(dest)
				else:
					p.pool = int(p.pool) + 1
			else:
				var hc := int(m.hc)
				p.pool = int(p.pool) + 1
				if tv(g, "M") > tv(v, "M") or (p.corazza and s.epoca == 0):
					_scrivi("%s assedia e conquista la città di %s." % [nome(g), nome(v)])
					var r := int(s.citta[str(hc)].r)
					_distruggi_citta(hc, true)
					_nuova_citta(g, hc, r)
				else:
					_scrivi("%s distrugge la città di %s con la bomba." % [nome(g), nome(v)])
					_distruggi_citta(hc, true)
		"pred":
			if m.bers == "m":
				_scrivi("%s converte il migrante di %s." % [nome(g), nome(v)])
				_togli_migrante(dest, false)
				s.migr[str(dest)] = g
				s.mossi.append(dest)
			else:
				var hc2 := int(m.hc)
				p.pool = int(p.pool) + 1
				_scrivi("%s converte la città di %s." % [nome(g), nome(v)])
				var r2 := int(s.citta[str(hc2)].r)
				_distruggi_citta(hc2, false)
				_nuova_citta(g, hc2, r2)
		"ens":
			if m.bers == "m":
				_scrivi("%s schiavizza il migrante di %s." % [nome(g), nome(v)])
				s.migr.erase(str(dest))
				_caos_da(v, dest)
				s.migr[str(dest)] = g
				s.mossi.append(dest)
			else:
				var hc3 := int(m.hc)
				p.pool = int(p.pool) + 1
				_scrivi("%s schiavizza la città di %s." % [nome(g), nome(v)])
				var r3 := int(s.citta[str(hc3)].r)
				_distruggi_citta(hc3, true)
				_nuova_citta(g, hc3, r3)
	# moralità
	var cm: String = D.FILO[s.filo].caos
	if cm != "" and cm == tipo:
		_scrivi("  la filosofia (%s) condanna l'azione: %s subisce un caos." % [D.FILO[s.filo].n, nome(g)])
		caos(g, 1)
	_controlla_diaspora()

func _nuova_citta(g: int, h: int, r: int) -> void:
	var p: Dictionary = s.giocatori[g]
	if int(p.citta) <= 0:
		return
	p.citta = int(p.citta) - 1
	s.citta[str(h)] = {"g": g, "r": r}
	s.nuove.append(h)

func _urbanizza(g: int, m: Dictionary) -> void:
	var p: Dictionary = s.giocatori[g]
	s.migr.erase(str(m.sp))
	p.pool = int(p.pool) + 1
	_nuova_citta(g, int(m.h), int(m.r))
	var rr: Dictionary = es(int(m.h)).ris[int(m.r)]
	_scrivi("%s fonda una città su %s (urbanizzazione %d)." % [nome(g), rr.n, urbanizzazione(g)])

func _chiedi_spec(g: int, n: int) -> void:
	if n <= 0 or int(s.giocatori[g].lib) <= 0:
		_conseguente(g)
		return
	var opz := []
	for x in _idee_mercato():
		var c: Dictionary = s.mercato[x[0]][x[1]]
		opz.append({"k": "spec", "d": x[0], "r": x[1], "t": "Anziano su «%s» (%s, riga %d)" % [D.IDEE[int(c.e)][c.d][int(c.i)][0], D.DISC_NOME[x[0]], int(x[1]) + 1]})
	opz.append({"k": "basta", "t": "Basta così"})
	s.rich = {"g": g, "tipo": "spec", "testo": "Specializzare: metti un anziano (ancora %d)" % n, "opz": opz, "n": n}

func _chiedi_inventa(g: int, eureka := false) -> void:
	var opz := []
	for x in inventabili(g):
		var c: Dictionary = s.mercato[x[0]][x[1]]
		var idea: Array = D.IDEE[int(c.e)][c.d][int(c.i)]
		opz.append({"k": "inv", "d": x[0], "r": x[1], "t": "Inventa «%s»: Eureka %s" % [idea[0], ", ".join((idea[1] as Array).map(func(y): return _nome_az(y)))]})
	if opz.is_empty():
		if not eureka:
			_conseguente(g)
		return
	s.rich = {"g": g, "tipo": "inventa", "testo": "Inventare: scegli l'idea", "opz": opz, "eureka": eureka}

func _inventa(g: int, d: String, r: int) -> void:
	var c: Dictionary = s.mercato[d][r]
	var idea: Array = D.IDEE[int(c.e)][c.d][int(c.i)]
	_scrivi("%s inventa «%s»." % [nome(g), idea[0]])
	s.mercato[d][r] = null
	var altri := []
	for k in c.anz:
		var v := int(k)
		s.giocatori[v].lib = int(s.giocatori[v].lib) + int(c.anz[k])
		if v != g:
			altri.append(v)
	var nuovi := []
	var cull := int(idea_av(c).get("cull", 0)) if av() else 0
	for x in idea[1]:
		nuovi.append({"t": "eureka", "g": g, "x": x})
	if cull > 0:
		nuovi.append({"t": "eureka", "g": g, "x": "cull%d" % cull})
	if av():
		nuovi.append({"t": "rivendica", "g": g, "c": {"e": int(c.e), "d": str(c.d), "i": int(c.i)}})
	for v in _ordine_da(g):
		if altri.has(v):
			for x in idea[1]:
				nuovi.append({"t": "eureka", "g": v, "x": x})
			if cull > 0:
				nuovi.append({"t": "eureka", "g": v, "x": "cull%d" % cull})
	s.coda = nuovi + s.coda

func _chiedi_negoziazione(g: int, v: int) -> void:
	var p: Dictionary = s.giocatori[g]
	var opz := []
	for t in D.TECH:
		if tv(v, t) > tv(g, t) and int(p.tech[t]) < 5:
			opz.append({"k": "neg_t", "x": t, "t": "+1 %s" % D.TECH_NOME[t]})
	for k in [["emo", "emozioni"], ["voc", "vocabolario"], ["mist", "misticismo"]]:
		if int(p[k[0]]) > 0:
			opz.append({"k": "neg_p", "x": k[0], "t": "Una pedina da %s al Libero Arbitrio" % k[1]})
	if dissidenti(g) > 0:
		opz.append({"k": "neg_d", "t": "Togli un dissidente senza conseguenze"})
	if opz.is_empty():
		return
	s.rich = {"g": g, "tipo": "neg", "testo": "Negoziazione con %s" % nome(v), "opz": opz}

# ================================================================ 3. impronta
func _impronta() -> void:
	var g := attivo()
	s.fase = ""
	var f := tv(g, "F")
	for id in MAPPA.es:
		var h := int(id)
		var guard := 0
		while occupanti(h) > f and guard < 8:
			guard += 1
			var mie := []
			for sp in es(h).v:
				if int(s.migr.get(str(sp), -1)) == g:
					mie.append(int(sp))
			if not mie.is_empty():
				s.migr.erase(str(mie[0]))
				_caos_da(g, mie[0])
				_scrivi("  Impronta: %s perde un migrante sovraffollato." % nome(g))
			elif s.citta.has(str(h)) and int(s.citta[str(h)].g) == g:
				_distruggi_citta(h, true)
				_scrivi("  Impronta: %s perde una città sovraffollata." % nome(g))
			else:
				break
	_controlla_diaspora()

# ================================================================ scelte
func scegli(k: int) -> void:
	if s.rich.is_empty():
		return
	var r: Dictionary = s.rich
	var g := int(r.g)
	if k < 0 or k >= (r.opz as Array).size():
		return
	var x: Dictionary = r.opz[k]
	s.rich = {}
	match r.tipo:
		"sfida":
			match x.k:
				"sfida": _sfida(g)
				"cometa":
					s.pass_cometa = 0
					_cometa(g)
				"glob":
					s.giocatori[g].bell = int(s.giocatori[g].bell) - 1
					_scrivi("%s usa la globalizzazione." % nome(g))
					s.coda.push_front({"t": "filo", "g": g, "passi": 2})
				"passa":
					if cima().get("t", "") == "cometa":
						s.pass_cometa = int(s.pass_cometa) + 1
						if int(s.pass_cometa) >= s.giocatori.size() * 2:
							s.pass_cometa = 0
							_scrivi("Nessuno reclama la cometa: la reclama %s." % nome(g))
							_cometa(g)
		"clima":
			_applica_clima(x, str(r.a))
		"offerta":
			if x.k == "offri":
				var a: Dictionary = s.asta
				a.migliore = g
				a.spesa = int(x.n)
				a.valore = int(x.n) + bonus_offerta(g, int(a.e), int(a.i))
				_scrivi("  %s offre %d (vale %d)." % [nome(g), int(x.n), int(a.valore)])
			else:
				_scrivi("  %s passa." % nome(g))
		"piazza":
			_piazza(g, r.carta, int(x.o))
		"bonus_e":
			avanza_tech(g, str(x.x), 99)
		"filo":
			if str(x.p) != s.filo:
				s.filo = str(x.p)
				_scrivi("  La filosofia va su %s." % D.FILO[s.filo].n)
		"attivita":
			_slot_avanti(g)
			s.coda.push_front({"t": "attivita"})
			if x.k != "salta":
				for o in x.get("em", []):
					s.coda.push_front({"t": "neg", "g": int(o), "v": g})
					_scrivi("  %s ha un emissario sulla carta: riceve una negoziazione." % nome(int(o)))
				_esegui_azione(g, str(x.a), str(x.c))
		"bersaglio":
			match x.k:
				"sp": _diffondi(g, x.m)
				"tr": _transazione(g, x.m)
				"urb": _urbanizza(g, x.m)
				"ele":
					_elegge(g, str(x.d))
				"con":
					var p: Dictionary = s.giocatori[g]
					var f: Dictionary = p.tab[x.d][int(x.i)]
					p.tab[x.d].remove_at(int(x.i))
					f.o = 1 - int(f.o)
					f.d = false
					p.tab[banda(f)[0]].append(f)
					_scrivi("%s capovolge «%s» con la costituzione." % [nome(g), carta(f)[0]])
				"exo":
					inv_di(int(x.v))[x.d][int(x.i)].em.append(g)
					s.giocatori[g].lib = int(s.giocatori[g].lib) - 1
					_scrivi("%s mette un emissario su «%s» di %s." % [nome(g), nome_idea(inv_di(int(x.v))[x.d][int(x.i)]), nome(int(x.v))])
				"rac":
					inv_di(g)[x.d][int(x.i)].em.erase(int(x.o))
					s.giocatori[int(x.o)].lib = int(s.giocatori[int(x.o)].lib) + 1
					_scrivi("%s caccia l'emissario di %s." % [nome(g), nome(int(x.o))])
				"sci":
					var c: Dictionary = s.lore[int(x.l)]
					s.lore.remove_at(int(x.l))
					var p3: Dictionary = s.giocatori[g]
					var j := idea_av(c)
					var o := 0 if str(j.su[0]) == p3.corona else 1
					inv_di(g)[p3.corona].insert(0, {"e": int(c.e), "d": str(c.d), "i": int(c.i), "o": o, "em": []})
					if s.fase == "attivita" and s.slot.has("col") and str(s.slot.col) == p3.corona and int(s.slot.pos) > (p3.tab[p3.corona] as Array).size() + 1:
						s.slot.pos = int(s.slot.pos) + 1
					_scrivi("%s prende «%s» dalla tradizione come invenzione." % [nome(g), nome_idea(c)])
					_limite_inv(g)
				"cw":
					_spendi_intel(g, 1)
					_scrivi("%s fa guerra fredda contro %s." % [nome(g), nome(int(x.v))])
					caos(int(x.v), 1)
			_conseguente(g)
		"spec":
			if x.k == "spec":
				var c: Dictionary = s.mercato[x.d][int(x.r)]
				c.anz[str(g)] = int((c.anz as Dictionary).get(str(g), 0)) + 1
				s.giocatori[g].lib = int(s.giocatori[g].lib) - 1
				_scrivi("  %s mette un anziano su «%s»." % [nome(g), D.IDEE[int(c.e)][c.d][int(c.i)][0]])
				s.coda.push_front({"t": "spec", "g": g, "n": int(r.n) - 1})
			else:
				_conseguente(g)
		"inventa":
			_inventa(g, str(x.d), int(x.r))
			if not bool(r.get("eureka", false)):
				_conseguente(g)
		"neg":
			var p2: Dictionary = s.giocatori[g]
			match x.k:
				"neg_t": avanza_tech(g, str(x.x), 99)
				"neg_p":
					p2[x.x] = int(p2[x.x]) - 1
					p2.lib = int(p2.lib) + 1
				"neg_d":
					if p2.diss_cor:
						p2.diss_cor = false
					else:
						for d in D.DISC:
							var fatto := false
							for f2 in p2.tab[d]:
								if f2.d:
									f2.d = false
									fatto = true
									break
							if fatto:
								break
					p2.pool = int(p2.pool) + 1
	_avanza()

func _elegge(g: int, d: String) -> void:
	var p: Dictionary = s.giocatori[g]
	var n := intel(g)
	_spendi_intel(g, n)
	var q := sopprimi_tutti(g, true)
	_scrivi("%s spende %d anzian%s ed elegge la %s (%d dissident%s soppress%s)." % [nome(g), n, "o" if n == 1 else "i", D.DISC_NOME[d], q, "e" if q == 1 else "i", "o" if q == 1 else "i"])
	if d != p.corona:
		var vecchio_col := str(p.corona)
		p.corona = d
		_trasferisci_inv(g, vecchio_col, d)
		if s.fase == "attivita" and not s.slot.get("fine", false) and s.slot.has("col"):
			var vecchia := slot_lista(g, str(s.slot.col)).size()
			var restanti: int = vecchia - int(s.slot.pos)
			var nuova := slot_lista(g, d).size()
			s.slot = {"col": d, "pos": maxi(0, nuova - restanti), "cons": s.slot.get("cons", "")}
		elif vecchio_col == "":
			pass

# ================================================================ fine
func _fine_partita(perche: String) -> void:
	s.fine = true
	s.rich = {}
	s.perche = perche
	var cl := []
	for g in s.giocatori.size():
		var d := punti(g)
		d.g = g
		cl.append(d)
	cl.sort_custom(func(a, b): return a.totale > b.totale or (a.totale == b.totale and a.somma > b.somma))
	s.classifica = cl
	s.storia.append(_istantanea())
	var motivo: String = {"cometa": "è arrivata la Cometa IV", "mazzo": "le sfide sono finite", "limite": "limite di turni"}.get(perche, perche)
	_scrivi("=== Fine della partita (%s). Vince %s con %d punti (%s). ===" % [motivo, nome(int(cl[0].g)), int(cl[0].totale), D.DISC_NOME.get(cl[0].quale, "")])

## risultato per la campagna: punti ultimi (uno per ogni giocatore con meno punti)
func risultato_campagna() -> Array:
	var a := []
	for g in s.giocatori.size():
		var n := 0
		for w in s.giocatori.size():
			if w != g and int(punti(w).totale) < int(punti(g).totale):
				n += 1
		a.append({"nome": nome(g), "col": col(g), "punti": int(punti(g).totale), "ult": int(s.giocatori[g].ult) + n})
	return a
