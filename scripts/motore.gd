class_name Motore
extends RefCounted
## Regole di Bios: Megafauna (2ª edizione), gioco «Dente e Artiglio» (regolamento A8).
## Lo stato è un dizionario JSON: si salva, si manda ai telefoni e si copia per le simulazioni dell'IA.
## Il gioco avanza da solo finché non serve una scelta: allora s.rich dice chi deve scegliere e fra cosa.

static var DATI := {}
static var MUT := {}          # id -> mutazione
static var ET := {}           # id -> evento
static var BIO := {}          # id -> carta biosfera (Achterbahn)

const FORME := ["arch", "burrower", "armored", "swimmer", "flyer"]
const NOME_FORMA := {"arch": "Archetipo", "burrower": "Scavatore", "armored": "Corazzato", "swimmer": "Nuotatore", "flyer": "Volatore"}
const NOME_FORMA_PL := {"arch": "Archetipi", "burrower": "Scavatori", "armored": "Corazzati", "swimmer": "Nuotatori", "flyer": "Volatori"}
const ART_PL := {"arch": "gli Archetipi", "burrower": "gli Scavatori", "armored": "i Corazzati", "swimmer": "i Nuotatori", "flyer": "i Volatori"}
const ART_PL_M := {"arch": "Gli Archetipi", "burrower": "Gli Scavatori", "armored": "I Corazzati", "swimmer": "I Nuotatori", "flyer": "I Volatori"}
const DEI := {"arch": "degli Archetipi", "burrower": "degli Scavatori", "armored": "dei Corazzati", "swimmer": "dei Nuotatori", "flyer": "dei Volatori"}
const AI_ := {"arch": "agli Archetipi", "burrower": "agli Scavatori", "armored": "ai Corazzati", "swimmer": "ai Nuotatori", "flyer": "ai Volatori"}
const COLORI := ["G", "O", "B", "W"]
const NOME_COLORE := {"G": "Verde", "O": "Arancio", "B": "Nero", "W": "Bianco"}
const PHYLUM := {"G": "Citoscheletrici", "O": "Idroscheletrici", "B": "Esoscheletrici", "W": "Endoscheletrici"}
const SOTTO := {"G": "Ozifite: piante e funghi", "O": "Invertebrati molli", "B": "Artropodi", "W": "Vertebrati"}
const SCHELETRO := {"G": 1, "O": 2, "B": 3, "W": 4}
const CRATONE_DI := {"O": "Laurentia", "B": "Siberia", "G": "Baltica", "W": "Gondwana"}
const ORGANO := {"R": "nervoso (rosso)", "Y": "circolatorio (giallo)", "G": "digerente (verde)", "B": "riproduttivo (blu)", "W": "endotermico (bianco)", "P": "curiosità (viola)"}
const ORGANO_BREVE := {"R": "rosso", "Y": "giallo", "G": "verde", "B": "blu", "W": "bianco", "P": "viola"}
const EMOZIONE := {"R": "rabbia", "Y": "paura", "G": "felicità", "B": "gelosia", "P": "curiosità"}
const BIOMA := {"mare": "Mare", "erba": "Erbe", "palude": "Palude", "foresta": "Foresta", "montagna": "Montagna", "ghiaccio": "Ghiaccio", "fioritura": "Fioritura al largo", "largo": "Largo"}
const COSTO := {
	"mare": {"arch": 2, "burrower": 2, "armored": 2, "swimmer": 1, "flyer": 1},
	"erba": {"arch": 1, "burrower": 1, "armored": 1, "swimmer": 2, "flyer": 1},
	"palude": {"arch": 1, "burrower": 1, "armored": 1, "swimmer": 1, "flyer": 1},
	"foresta": {"arch": 1, "burrower": 1, "armored": 1, "swimmer": 2, "flyer": 1},
	"montagna": {"arch": 2, "burrower": 2, "armored": 2, "swimmer": 2, "flyer": 1},
	"ghiaccio": {"arch": 2, "burrower": 2, "armored": 2, "swimmer": 2, "flyer": 1},
	"fioritura": {"arch": 99, "burrower": 99, "armored": 99, "swimmer": 1, "flyer": 99},
	"largo": {"arch": 99, "burrower": 99, "armored": 99, "swimmer": 99, "flyer": 99}}
const ABITA := {
	"mare": ["swimmer"],
	"erba": ["arch", "burrower", "armored", "flyer"],
	"palude": ["arch", "burrower", "armored", "swimmer", "flyer"],
	"foresta": ["arch", "burrower", "armored", "flyer"],
	"montagna": [], "ghiaccio": [], "fioritura": ["swimmer"], "largo": []}
const ZATTERA := {"arch": 3, "burrower": 3, "armored": 3, "swimmer": 1, "flyer": 1}
const CORRIDORE := {"mare": "Y", "erba": "Y", "palude": "R", "foresta": "R", "montagna": "Y", "ghiaccio": "Y", "fioritura": "Y", "largo": "Y"}
const COSTI_ESPOSTE := [0, 2, 4, 6, 8]
const STRUMENTO_FORMA := {"Pietra": "armored", "Campana": "swimmer", "Rete": "flyer", "Bastone": "burrower"}
const NOME_STRUMENTO := {"Pietra": "Pietra", "Campana": "Campana subacquea", "Rete": "Rete", "Bastone": "Bastone"}
const ERE := 2
const AZIONI := 2
const VICINI := [Vector2i(1, 0), Vector2i(1, -1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(-1, 1), Vector2i(0, 1)]

var s := {}
var rng := RandomNumberGenerator.new()
var _idx := {}                # Vector2i -> indice esagono
var silenzioso := false       # nelle simulazioni non scrive il diario

static func carica() -> void:
	if not DATI.is_empty():
		return
	var t := FileAccess.get_file_as_string("res://assets/dati/carte.json")
	DATI = JSON.parse_string(t)
	for m in DATI.mutazioni:
		m.id = int(m.id)
		m.A.max = int(m.A.max)
		m.B.max = int(m.B.max)
		m.A.scheletro = int(m.A.scheletro)
		m.B.scheletro = int(m.B.scheletro)
		MUT[m.id] = m
	for e in DATI.eventi:
		e.id = int(e.id)
		ET[e.id] = e
	for b in DATI.get("biosfera", []):
		b.id = int(b.id)
		BIO[b.id] = b

## I numeri arrivati da JSON sono float: li riporta interi dove servono.
static func intero(v):
	if v is float and v == floor(v):
		return int(v)
	if v is Dictionary:
		var d := {}
		for k in v:
			d[k] = intero(v[k])
		return d
	if v is Array:
		var a := []
		for x in v:
			a.append(intero(x))
		return a
	return v

# ================================================================ preparazione
## cfg: {giocatori: [{col, nome, ia, liv}], seme}
func nuova(cfg: Dictionary) -> void:
	carica()
	rng.seed = int(cfg.get("seme", randi()))
	s = {"versione": 1, "turno": 0, "era": 1, "fase": "inizio", "giocatori": [], "esagoni": [],
		"mazzo": {"ry": [], "bg": []}, "scarti": {"ry": [], "bg": []}, "esp": {"ry": [], "bg": []},
		"et_mazzo": [], "carta": 0, "ordine": [], "coda": [], "rich": {}, "diario": [], "fine": false,
		"linguaggio": -1, "strumenti": [true, true, true, true], "uid": 0, "dadi": [], "esito": {},
		"azioni": 0, "attivo": -1, "storia": [], "gioco": str(cfg.get("gioco", "dente"))}
	var cols := []
	for g in cfg.giocatori:
		cols.append(g.col)
	for g in cfg.giocatori:
		var p := {"col": g.col, "nome": g.get("nome", NOME_COLORE[g.col]), "ia": bool(g.get("ia", false)),
			"liv": int(g.get("liv", 2)), "skel": SCHELETRO[g.col], "specie": {}, "fossili": 0,
			"archivio": [], "lazzaro": false}
		s.giocatori.append(p)
	if ach():
		_prepara_mappa_ach(bool(cfg.get("storica", false)))
		s.bio_mazzi = {"caldo": [], "riccioli": [], "freddo": []}
		s.bio_scarti = {"caldo": [], "riccioli": [], "freddo": []}
		for b in DATI.biosfera:
			s.bio_mazzi[b.mazzo].append(int(b.id))
		for k in s.bio_mazzi:
			_mescola(s.bio_mazzi[k])
		s.bio = 0
		s.vento = false
		s.galoppante = false
		var med := 0
		for i in s.giocatori.size():
			if int(s.giocatori[i].skel) < int(s.giocatori[med].skel):
				med = i
		s.medea = med
	else:
		_prepara_mappa(cols)
	# carte mutazione
	for m in DATI.mutazioni:
		s.mazzo[m.mazzo].append(m.id)
	for k in ["ry", "bg"]:
		_mescola(s.mazzo[k])
		for i in 5:
			s.esp[k].append(s.mazzo[k].pop_back())
	# eventi dell'era I
	_nuova_era_mazzo()
	# archetipi di partenza
	for i in s.giocatori.size():
		var p: Dictionary = s.giocatori[i]
		p.specie["arch"] = _nuova_specie("arch", "arch")
		var cr: String = CRATONE_DI[p.col]
		var part := int(DATI.cratoni[cr].partenza)
		p.specie["arch"].taglia = 1
		for e in s.esagoni:
			if e.cr == cr and not e.get("off", false) and int(e.k) == part:
				e.E.append({"g": i, "f": "arch", "p": false})
	if ach():
		_scrivi("Inizia la partita (Achterbahn): Ordoviciano, clima Eden. Medea è %s." % nome(int(s.medea)))
	else:
		_scrivi("Inizia la partita: Ordoviciano. Ogni phylum ha il suo archetipo sul proprio cratone.")
	s.fase = "turno"
	avanza()

func _mescola(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t

func _prepara_mappa(cols: Array) -> void:
	# Pangea del gioco Dente e Artiglio: i cratoni di partenza uniti a caso in un supercontinente
	var cr := []
	for c in cols:
		cr.append(CRATONE_DI[c])
	_mescola(cr)
	var offs := [Vector2i(2, 1), Vector2i(-1, 3), Vector2i(-3, 2), Vector2i(-2, -1), Vector2i(1, -3), Vector2i(3, -2)]
	var centri := [Vector2i.ZERO]
	while centri.size() < cr.size():
		var cand := []
		for c in centri:
			for o in offs:
				var n: Vector2i = c + o
				if not centri.has(n) and not cand.has(n):
					cand.append(n)
		centri.append(cand[rng.randi_range(0, cand.size() - 1)])
	var pos: Array = DATI.posizioni
	for i in cr.size():
		var dc: Dictionary = DATI.cratoni[cr[i]]
		for k in 7:
			var q: int = centri[i].x + int(pos[k][0])
			var r: int = centri[i].y + int(pos[k][1])
			s.esagoni.append({"id": s.esagoni.size(), "q": q, "r": r, "cr": cr[i], "k": k, "n": int(pos[k][2]),
				"b": dc.biomi[k], "E": [], "C": []})
	_indicizza()

func _indicizza() -> void:
	_idx.clear()
	# prima il largo, poi la terra: uno scaffale coperto da un cratone sparisce
	for e in s.esagoni:
		if e.get("off", false):
			_idx[Vector2i(int(e.q), int(e.r))] = int(e.id)
	for e in s.esagoni:
		if not e.get("off", false):
			_idx[Vector2i(int(e.q), int(e.r))] = int(e.id)

func _nuova_specie(f: String, gen) -> Dictionary:
	return {"f": f, "gen": gen, "bas": [], "mut": [], "pers": [], "neo": 0, "spesa": 0, "lim": 0, "emo0": {}, "str": []}

func _nuova_era_mazzo() -> void:
	var tutte := []
	for e in DATI.eventi:
		tutte.append(e.id)
	_mescola(tutte)
	s.et_mazzo = tutte.slice(0, 5)

func carica_stato(d: Dictionary) -> void:
	carica()
	s = intero(d)
	if s.has("rng"):
		rng.state = int(s.rng)
	_indicizza()

func salva_stato() -> Dictionary:
	s.rng = rng.state
	return s

func copia() -> Motore:
	var m := Motore.new()
	m.s = s.duplicate(true)
	m.rng.seed = rng.randi()
	m._idx = _idx.duplicate()
	m.silenzioso = true
	return m

func _scrivi(t: String) -> void:
	if silenzioso:
		return
	s.diario.append(t)
	if s.diario.size() > 400:
		s.diario = s.diario.slice(-400)

func _uid() -> String:
	s.uid = int(s.uid) + 1
	return "u%d" % int(s.uid)

func nome(g: int) -> String:
	return s.giocatori[g].nome

# ================================================================ mappa e creeple
func esagono(q: int, r: int) -> int:
	return _idx.get(Vector2i(q, r), -1)

func vicini(i: int) -> Array:
	var e: Dictionary = s.esagoni[i]
	var v := []
	var off_e: bool = e.get("off", false)
	for d in VICINI:
		var j := esagono(int(e.q) + d.x, int(e.r) + d.y)
		if j < 0:
			continue
		var o: Dictionary = s.esagoni[j]
		var off_o: bool = o.get("off", false)
		if off_e or off_o:
			# il largo si raggiunge solo dalla costa nella stessa riga o dal largo vicino dello stesso cratone
			if off_e and off_o:
				if e.cr != o.cr:
					continue
			elif d.y != 0:
				continue
		v.append(j)
	return v

## Traversate in zattera da un esagono: [[arrivo, costo], ...].
func zattere(i: int, f: String) -> Array:
	var res := []
	if not ach():
		var z := zattera(i)
		if z >= 0:
			res.append([z, int(ZATTERA[f]) + costo_bioma(s.esagoni[z], f)])
		return res
	var e: Dictionary = s.esagoni[i]
	if e.get("off", false):
		return res
	var r := int(e.r)
	var q := int(e.q)
	var dirs := []
	if s.get("vento", false):
		dirs = [1, -1]
	else:
		var w = DATI.serbatoio.vento.get(str(latitudine(r)), "")
		if w == "E":
			dirs = [1]
		elif w == "W":
			dirs = [-1]
	if dirs.is_empty():
		return res
	var riga := []
	for x in s.esagoni:
		if int(x.r) == r and _idx.get(Vector2i(int(x.q), r), -1) == int(x.id) and int(x.id) != i:
			riga.append(x)
	for dx in dirs:
		var vic := esagono(q + dx, r)
		if vic >= 0 and not s.esagoni[vic].get("off", false):
			continue  # non è una costa in questa direzione
		var avanti := []
		var dietro := []
		for x in riga:
			if (int(x.q) - q) * dx > 0:
				avanti.append(x)
			else:
				dietro.append(x)
		var ordina := func(a, b): return int(a.q) * dx < int(b.q) * dx
		avanti.sort_custom(ordina)
		dietro.sort_custom(ordina)
		for x in avanti + dietro:
			if x.get("off", false):
				if f == "swimmer" and bioma(x) == "fioritura":
					res.append([int(x.id), int(ZATTERA[f]) + 1])
				continue
			var c := costo_bioma(x, f)
			if c < 99:
				res.append([int(x.id), int(ZATTERA[f]) + c])
			break
	return res

## Zattera: dalla costa verso ovest (il vento soffia sempre a ovest nel gioco Dente e Artiglio),
## attraverso l'oceano fino alla prima costa della stessa latitudine (anche facendo il giro del globo).
func zattera(i: int) -> int:
	var e: Dictionary = s.esagoni[i]
	var r := int(e.r)
	var q := int(e.q)
	if esagono(q - 1, r) >= 0:
		return -1
	var minq := 99
	var maxq := -99
	for x in s.esagoni:
		if int(x.r) == r:
			minq = mini(minq, int(x.q))
			maxq = maxi(maxq, int(x.q))
	var k := q - 2
	while k >= minq:
		var j := esagono(k, r)
		if j >= 0:
			return j
		k -= 1
	var j2 := esagono(maxq, r)
	if j2 >= 0 and j2 != i:
		return j2
	return -1

func conta_mappa(g: int, f: String, anche_pericolo := true) -> int:
	var n := 0
	for e in s.esagoni:
		for ruolo in ["E", "C"]:
			for c in e[ruolo]:
				if int(c.g) == g and c.f == f and (anche_pericolo or not c.p):
					n += 1
	return n

func conta_ospitati(g: int, f: String) -> int:
	var n := 0
	for p in s.giocatori:
		for k in p.specie:
			for m in p.specie[k].mut:
				for o in m.get("osp", []):
					if int(o.g) == g and o.f == f:
						n += 1
	return n

## Non nati di una specie: i 7 creeple di quella forma meno quelli in mappa, appena nati od ospiti altrui.
func non_nati(g: int, f: String) -> int:
	var sp = s.giocatori[g].specie.get(f)
	var neo: int = int(sp.neo) if sp else 0
	return maxi(0, 7 - conta_mappa(g, f) - conta_ospitati(g, f) - neo)

func popolazione(g: int) -> int:
	var n := 0
	for e in s.esagoni:
		for ruolo in ["E", "C"]:
			for c in e[ruolo]:
				if int(c.g) == g:
					n += 1
	return n + ospiti_di(g)

func ospiti_di(g: int) -> int:
	var n := 0
	for k in s.giocatori[g].specie:
		for m in s.giocatori[g].specie[k].mut:
			n += m.get("osp", []).size()
	return n

func creeple_in_mappa(g: int) -> int:
	var n := 0
	for e in s.esagoni:
		for ruolo in ["E", "C"]:
			for c in e[ruolo]:
				if int(c.g) == g:
					n += 1
	return n

# ================================================================ organi, emozioni, strumenti
func specie(g: int, f: String):
	return s.giocatori[g].specie.get(f)

func orient(m: Dictionary) -> Dictionary:
	return MUT[int(m.c)][m.o]

func organi(sp: Dictionary, col: String) -> int:
	var n := 0
	for c in sp.bas:
		if c == col:
			n += 1
	for m in sp.mut:
		for c in m.piu:
			if c == col:
				n += 1
		if m.get("mostro", "") == col:
			n += taglia(sp)
	return n

func organi_tot(sp: Dictionary) -> int:
	var n: int = sp.bas.size()
	for m in sp.mut:
		n += m.piu.size()
		if m.get("mostro", "") != "":
			n += taglia(sp)
	return n

## Taglia della specie (dado della taglia): sempre 1 nel gioco Dente e Artiglio.
func taglia(sp) -> int:
	if sp == null:
		return 1
	return int(sp.get("taglia", 1))

func punti_dispersione(sp: Dictionary) -> int:
	return taglia(sp) + organi(sp, "B")

## Velenosa: una carta promossa (o il genotipo) col simbolo della vedova nera (J3), solo in Achterbahn.
func velenosa(sp) -> bool:
	if sp == null or not ach():
		return false
	if typeof(sp.gen) == TYPE_DICTIONARY and int(MUT[int(sp.gen.c)][sp.gen.o].veleno):
		return true
	for m in sp.mut:
		if m.p and int(orient(m).veleno):
			return true
	return false

func scheletro(g: int, sp: Dictionary) -> int:
	for m in sp.mut:
		if m.p and int(orient(m).scheletro) >= 0:
			return int(orient(m).scheletro)
	return int(s.giocatori[g].skel)

func strumenti(sp: Dictionary) -> Array:
	return sp.get("str", [])

## Emozioni della personalità: ogni coppia vicina in cui la testa a destra combacia con la coda a sinistra.
func emozioni(sp: Dictionary) -> Array:
	var res := []
	var cards := _carte_pers(sp)
	for i in range(cards.size() - 1):
		var h: String = orient(cards[i]).testa
		var t: String = orient(cards[i + 1]).coda
		if h != "" and h == t:
			res.append(h)
	return res

func _carte_pers(sp: Dictionary) -> Array:
	var a := []
	for u in sp.pers:
		for m in sp.mut:
			if m.u == u:
				a.append(m)
	return a

func conta_emozioni(sp: Dictionary) -> Dictionary:
	var d := {}
	for c in emozioni(sp):
		d[c] = int(d.get(c, 0)) + 1
	return d

func ha_linguaggio(sp: Dictionary) -> bool:
	var e := emozioni(sp)
	if e.size() < 3:
		return false
	var cols := {}
	for c in e:
		cols[c] = true
	return cols.size() >= 2

## Ricompone la personalità: la catena più lunga di carte promosse che tiene tutte quelle già dentro.
func _ricomponi_personalita(sp: Dictionary) -> int:
	var prima := emozioni(sp)
	var cand := []
	for m in sp.mut:
		if m.p and (orient(m).testa != "" or orient(m).coda != ""):
			cand.append(m)
	var obbl := {}
	for u in sp.pers:
		obbl[u] = true
	var migliore := [sp.pers.duplicate()]
	var migl_n := [prima.size()]
	for m in cand:
		_catena([m], cand, obbl, migliore, migl_n)
	sp.pers = migliore[0]
	var dopo := emozioni(sp)
	var nuove_viola := 0
	var pv := prima.count("P")
	var dv := dopo.count("P")
	if dv > pv:
		nuove_viola = dv - pv
	return nuove_viola

func _catena(cat: Array, cand: Array, obbl: Dictionary, migliore: Array, migl_n: Array) -> void:
	var tutti := true
	for u in obbl:
		var c := false
		for m in cat:
			if m.u == u:
				c = true
		if not c:
			tutti = false
	if tutti and cat.size() - 1 > migl_n[0]:
		migl_n[0] = cat.size() - 1
		var a := []
		for m in cat:
			a.append(m.u)
		migliore[0] = a
	var ult: Dictionary = cat[-1]
	var h: String = orient(ult).testa
	if h == "":
		return
	for m in cand:
		if cat.has(m):
			continue
		if orient(m).coda == h:
			cat.append(m)
			_catena(cat, cand, obbl, migliore, migl_n)
			cat.pop_back()
	# anche una catena che parte prima: aggiunge in testa
	var c0: Dictionary = cat[0]
	var t: String = orient(c0).coda
	if t == "" or cat.size() > 1:
		return

# ================================================================ abitabilità e prede
func abitabile(f: String, b: String) -> bool:
	return ABITA[b].has(f)

## Il carnivoro (g,f) può mangiare l'erbivoro c?
func commestibile(g: int, f: String, c: Dictionary) -> bool:
	if c.p:
		return false
	if int(c.g) == g and c.f == f:
		return false
	var spc = specie(g, f)
	var strc: Array = strumenti(spc) if spc else []
	var sph = specie(int(c.g), c.f)
	var strh: Array = strumenti(sph) if sph else []
	var forma_ok: bool = c.f == "arch" or c.f == f
	for t in strc:
		if STRUMENTO_FORMA[t] == c.f:
			forma_ok = true
	if not forma_ok:
		return false
	# preda velenosa (F4b): serve un carnivoro velenoso o più grande
	if velenosa(sph) and not velenosa(spc) and taglia(spc) <= taglia(sph):
		return false
	# erbivoro con strumento: immangiabile per i carnivori di quella forma, salvo carnivori con lo stesso strumento
	for t in strh:
		if STRUMENTO_FORMA[t] == f:
			var ok := false
			for t2 in strc:
				if STRUMENTO_FORMA[t2] == c.f:
					ok = true
			if not ok:
				return false
	return true

func preda_adatta(i: int, g: int, f: String) -> bool:
	for c in s.esagoni[i].E:
		if commestibile(g, f, c):
			return true
	return false

func puo_carnivoro(i: int, g: int, f: String) -> bool:
	var e: Dictionary = s.esagoni[i]
	if not preda_adatta(i, g, f):
		return false
	if abitabile(f, bioma(e)):
		return true
	# campana subacquea: il carnivoro può stare in mare se ci sono prede nuotatrici
	var sp = specie(g, f)
	if sp and strumenti(sp).has("Campana"):
		for c in e.E:
			if c.f == "swimmer" and commestibile(g, f, c):
				return true
	return false

func _vivi(lista: Array) -> Array:
	var a := []
	for c in lista:
		if not c.p:
			a.append(c)
	return a

func _cannibale(i: int, g: int, f: String, ruolo: String) -> bool:
	var altro := "C" if ruolo == "E" else "E"
	for c in s.esagoni[i][altro]:
		if int(c.g) == g and c.f == f:
			return true
	return false

## Contesa fra erbivori (G3-G7): restituisce il perdente.
func perdente_erbivori(i: int, a: Dictionary, b: Dictionary) -> Dictionary:
	var e: Dictionary = s.esagoni[i]
	var carn := _vivi(e.C)
	var spa: Dictionary = specie(int(a.g), a.f)
	var spb: Dictionary = specie(int(b.g), b.f)
	if not carn.is_empty():
		var k: Dictionary = carn[0]
		var ea := commestibile(int(k.g), k.f, a)
		var eb := commestibile(int(k.g), k.f, b)
		if ea and not eb:
			return a
		if eb and not ea:
			return b
		var rc: String = CORRIDORE[bioma(e)]
		var oa := organi(spa, rc)
		var ob := organi(spb, rc)
		if oa != ob:
			return a if oa < ob else b
	var um := umidita(i)
	var ga := organi(spa, um)
	var gb := organi(spb, um)
	if ga != gb:
		return a if ga < gb else b
	if taglia(spa) != taglia(spb):
		return a if taglia(spa) < taglia(spb) else b
	if int(a.g) != int(b.g):
		return a if scheletro(int(a.g), spa) > scheletro(int(b.g), spb) else b
	# stesso colore: sceglie il proprietario (resta la specie con più organi, poi chi c'era già)
	if organi_tot(spa) != organi_tot(spb):
		return a if organi_tot(spa) < organi_tot(spb) else b
	return a

## Contesa fra carnivori (H3-H6).
func perdente_carnivori(i: int, a: Dictionary, b: Dictionary) -> Dictionary:
	var e: Dictionary = s.esagoni[i]
	var spa: Dictionary = specie(int(a.g), a.f)
	var spb: Dictionary = specie(int(b.g), b.f)
	var rc: String = CORRIDORE[bioma(e)]
	var oa := organi(spa, rc)
	var ob := organi(spb, rc)
	if oa != ob:
		return a if oa < ob else b
	if ach():
		# H4: perde chi ha più differenza di taglia con la preda; H5: perde il più piccolo
		var preda := _vivi(e.E)
		if not preda.is_empty():
			var tp := taglia(specie(int(preda[0].g), preda[0].f))
			var da := absi(taglia(spa) - tp)
			var db := absi(taglia(spb) - tp)
			if da != db:
				return a if da > db else b
		if taglia(spa) != taglia(spb):
			return a if taglia(spa) < taglia(spb) else b
	if int(a.g) != int(b.g):
		return a if scheletro(int(a.g), spa) < scheletro(int(b.g), spb) else b
	if organi_tot(spa) != organi_tot(spb):
		return a if organi_tot(spa) < organi_tot(spb) else b
	return a

## Dopo ogni cambiamento in un esagono: contese, scambi trofici e carnivori senza prede.
func risolvi_esagono(i: int, nuovo = null) -> void:
	var e: Dictionary = s.esagoni[i]
	# erbivori in un bioma inabitabile
	for c in e.E:
		if not c.p and not abitabile(c.f, bioma(e)):
			c.p = true
	# contesa fra erbivori
	var vivi := _vivi(e.E)
	while vivi.size() > 1:
		var a: Dictionary = vivi[0]
		var b: Dictionary = vivi[1]
		if nuovo != null and vivi.has(nuovo) and nuovo != a:
			a = nuovo
			b = vivi[0]
		var perso := perdente_erbivori(i, a, b)
		var vinto: Dictionary = b if perso == a else a
		perso.p = true
		_scrivi("  Contesa fra erbivori in %s: %s %s supera %s %s." % [nome_esagono(i), NOME_FORMA[vinto.f], nome(int(vinto.g)), NOME_FORMA[perso.f], nome(int(perso.g))])
		# scambio trofico: il perdente diventa carnivoro se può mangiare il vincitore
		if commestibile(int(perso.g), perso.f, vinto) and abitabile(perso.f, bioma(e)) and not _cannibale_dopo(i, perso):
			e.E.erase(perso)
			perso.p = false
			e.C.append(perso)
			_scrivi("    %s %s si salva diventando carnivoro." % [NOME_FORMA[perso.f], nome(int(perso.g))])
		vivi = _vivi(e.E)
	# contesa fra carnivori
	var cv := _vivi(e.C)
	while cv.size() > 1:
		var a2: Dictionary = cv[0]
		var b2: Dictionary = cv[1]
		if nuovo != null and cv.has(nuovo) and nuovo != a2:
			a2 = nuovo
			b2 = cv[0]
		var perso2 := perdente_carnivori(i, a2, b2)
		perso2.p = true
		var vinto2: Dictionary = b2 if perso2 == a2 else a2
		_scrivi("  Contesa fra carnivori in %s: %s %s supera %s %s." % [nome_esagono(i), NOME_FORMA[vinto2.f], nome(int(vinto2.g)), NOME_FORMA[perso2.f], nome(int(perso2.g))])
		cv = _vivi(e.C)
	# carnivori senza prede adatte
	for c in e.C:
		if not c.p and not puo_carnivoro(i, int(c.g), c.f):
			c.p = true

func _cannibale_dopo(i: int, c: Dictionary) -> bool:
	for x in s.esagoni[i].E:
		if x != c and int(x.g) == int(c.g) and x.f == c.f:
			return true
	return false

func controlla_tutto() -> void:
	for i in s.esagoni.size():
		risolvi_esagono(i)

func nome_esagono(i: int) -> String:
	var e: Dictionary = s.esagoni[i]
	if e.get("off", false):
		return "%s, largo %s" % [e.cr, {"N": "nord", "M": "centro", "S": "sud"}[e.k]]
	var n := int(e.n)
	return "%s %s" % [e.cr, ("centro" if n == 0 else str(n))]

# ================================================================ avanzamento
## Porta avanti il gioco finché serve una scelta o la partita è finita.
func avanza() -> void:
	var giri := 0
	while s.rich.is_empty() and not s.fine:
		giri += 1
		if giri > 5000:
			push_error("Motore: troppi passi senza scelte")
			return
		if s.coda.is_empty():
			_nuovo_turno()
			continue
		var t: Dictionary = s.coda[0]
		var fatto: bool = call("_t_" + t.t, t)
		if fatto:
			s.coda.pop_front()

func _dopo(t: Dictionary) -> void:
	# mette un compito subito dopo quello in corso
	s.coda.insert(1, t)

func _prima(t: Dictionary) -> void:
	s.coda.push_front(t)

func _nuovo_turno() -> void:
	s.turno = int(s.turno) + 1
	s.esito = {}
	if int(s.turno) == 1:
		var ord := range(s.giocatori.size())
		ord.sort_custom(func(a, b): return int(s.giocatori[a].skel) > int(s.giocatori[b].skel))
		s.ordine = ord
		s.carta = 0
		_scrivi("— Turno 1 (Ordoviciano noioso): niente eventi.")
	else:
		var id: int = s.et_mazzo.pop_front()
		s.carta = id
		var ev: Dictionary = ET[id]
		_scrivi("— Turno %d, era %s: %s." % [int(s.turno), "I" if int(s.era) == 1 else "II", ev.n])
		var ord := []
		for c in ev.ordine:
			for i in s.giocatori.size():
				if s.giocatori[i].col == c:
					ord.append(i)
		for i in s.giocatori.size():
			if not ord.has(i):
				ord.append(i)
		s.ordine = ord
		if ach():
			_eventi_ach(ev)
		else:
			if int(ev.mutageno):
				s.coda.append({"t": "mutageno"})
			if ev.rad != "":
				s.coda.append({"t": "radiazione", "col": ev.rad})
			if int(ev.epidemia):
				s.coda.append({"t": "epidemia"})
		s.coda.append({"t": "controlla"})
	for g in s.ordine:
		s.coda.append({"t": "azioni", "g": g})
	for g in s.ordine:
		s.coda.append({"t": "disperdi", "g": g})
	for g in s.ordine:
		s.coda.append({"t": "endotermi", "g": g})
	s.coda.append({"t": "seppellisci"})
	s.coda.append({"t": "fine_turno"})

# ---------------------------------------------------------------- eventi
func _t_mutageno(t: Dictionary) -> bool:
	if not t.has("fatto"):
		t.fatto = true
		# rimescola l'esposizione: via le 8 carte non in cima ai mazzi
		for k in ["ry", "bg"]:
			for i in 4:
				if int(s.esp[k][i]) > 0:
					s.scarti[k].append(s.esp[k][i])
				s.esp[k][i] = 0
			_rifornisci(k)
		var lim := 0
		if ach():
			_scrivi("  Mutageno: limite di organi dai cuori (ossigeno %d, nuvole %d per il Verde), +2 per ogni organo bianco." % [int(DATI.serbatoio.ossigeno.cuori[s.serb.O]), int(DATI.serbatoio.nuvole.cuori[s.serb.N])])
		else:
			var n := 1 + int(s.era)
			var dadi := []
			for i in n:
				dadi.append(rng.randi_range(1, 6))
			lim = dadi.max()
			s.dadi = dadi
			_scrivi("  Mutageno: dadi %s, limite di organi %d (+2 per ogni organo bianco)." % [str(dadi), lim])
		var nuovi := []
		for g in s.ordine:
			for f in FORME:
				var sp = specie(g, f)
				if sp == null:
					continue
				var base: int = cuori(g, sp) if ach() else lim
				var mx: int = base + 2 * organi(sp, "W")
				var ecc: int = organi_tot(sp) - mx
				if ecc > 0:
					nuovi.append({"t": "atrofia", "g": g, "f": f, "n": ecc, "perche": "mutageno", "lim": mx})
		for i in range(nuovi.size() - 1, -1, -1):
			_dopo(nuovi[i])
	return true

func _t_radiazione(t: Dictionary) -> bool:
	var nuovi := []
	for g in s.ordine:
		for f in FORME:
			var sp = specie(g, f)
			if sp == null:
				continue
			if not _piu_di_colori(sp, t.col).is_empty():
				nuovi.append({"t": "atrofia", "g": g, "f": f, "n": 1, "col": t.col, "perche": "radiazione"})
	var testo := "metabolica e darwiniana" if t.col.length() > 2 else ("darwiniana (verde/blu)" if t.col == "BG" else "metabolica (rosso/giallo)")
	_scrivi("  Radiazione %s: ogni specie con un organo extra di quei colori ne perde uno." % testo)
	for i in range(nuovi.size() - 1, -1, -1):
		_dopo(nuovi[i])
	return true

func _piu_di_colori(sp: Dictionary, cols: String) -> Array:
	var a := []
	for m in sp.mut:
		for j in m.piu.size():
			if cols.contains(m.piu[j]):
				a.append({"u": m.u, "j": j, "c": m.piu[j]})
		var mo: String = m.get("mostro", "")
		if mo != "" and cols.contains(mo):
			a.append({"u": m.u, "j": -1, "c": mo, "mostro": true})
	return a

func opzioni_atrofia(t: Dictionary) -> Array:
	var sp = specie(int(t.g), t.f)
	if sp == null:
		return []
	var cols: String = t.get("col", "RYGBW")
	var o := []
	for x in _piu_di_colori(sp, cols):
		var m := _mut(sp, x.u)
		if x.get("mostro", false):
			var tg := taglia(sp)
			o.append({"k": "mostro", "u": x.u, "c": x.c, "t": "Mostro %s su «%s»: %s" % [ORGANO_BREVE[x.c], nome_mut(m), ("la specie cala a taglia %d" % (tg - 1)) if tg > 1 else "via il segnalino"]})
		else:
			o.append({"k": "piu", "u": x.u, "j": x.j, "c": x.c, "t": "Organo %s su «%s»" % [ORGANO_BREVE[x.c], nome_mut(m)]})
	if o.is_empty() and t.perche == "mutageno":
		var visti := {}
		for c in sp.bas:
			if not visti.has(c):
				visti[c] = true
				o.append({"k": "bas", "c": c, "t": "Organo basale %s (la specie si estingue)" % ORGANO_BREVE[c]})
	return o

func _t_atrofia(t: Dictionary) -> bool:
	var sp = specie(int(t.g), t.f)
	if sp == null or int(t.n) <= 0:
		return true
	var o := opzioni_atrofia(t)
	if o.is_empty():
		return true
	if o.size() == 1 and o[0].k != "bas":
		_applica_atrofia(t, o[0])
		return int(t.n) <= 0
	s.rich = {"g": t.g, "tipo": "atrofia", "testo": "%s: %s perdono %d organ%s (%s). Quale?" % [nome(int(t.g)), ART_PL[t.f], int(t.n), "o" if int(t.n) == 1 else "i", t.perche], "opz": o, "f": t.f}
	return false

func _applica_atrofia(t: Dictionary, o: Dictionary) -> void:
	var g := int(t.g)
	var sp: Dictionary = specie(g, t.f)
	t.n = int(t.n) - 1
	if o.k == "bas":
		_scrivi("  %s: %s perdono un organo basale %s e si estinguono." % [nome(g), ART_PL[t.f], ORGANO_BREVE[o.c]])
		t.n = 0
		estingui(g, t.f)
		return
	var m := _mut(sp, o.u)
	if m.is_empty():
		return
	if o.k == "mostro":
		if taglia(sp) > 1:
			sp.taglia = taglia(sp) - 1
			_scrivi("  %s: il mostro di «%s» si riduce: %s calano a taglia %d." % [nome(g), nome_mut(m), ART_PL[t.f], taglia(sp)])
		else:
			m.erase("mostro")
			_scrivi("  %s: %s perdono il segnalino mostro di «%s»." % [nome(g), ART_PL[t.f], nome_mut(m)])
	else:
		m.piu.remove_at(int(o.j))
		_scrivi("  %s: %s perdono l'organo %s di «%s»." % [nome(g), ART_PL[t.f], ORGANO_BREVE[o.c], nome_mut(m)])
	if t.has("lim"):
		t.n = maxi(0, organi_tot(sp) - int(t.lim))
	if m.piu.is_empty() and m.get("mostro", "") == "" and not sp.pers.has(m.u):
		_scarta_mut(g, sp, m)
		_scrivi("    «%s» resta senza organi e viene scartata." % nome_mut(m))

func _scarta_mut(g: int, sp: Dictionary, m: Dictionary) -> void:
	sp.mut.erase(m)
	sp.pers.erase(m.u)
	var mz: String = MUT[int(m.c)].mazzo
	s.scarti[mz].append(int(m.c))

func _t_epidemia(t: Dictionary) -> bool:
	if not t.has("fatto"):
		t.fatto = true
		var mx := 0
		for g in s.giocatori.size():
			for f in FORME:
				if specie(g, f) != null:
					mx = maxi(mx, conta_mappa(g, f))
		var nuovi := []
		if mx > 1:
			for g in s.ordine:
				for f in FORME:
					if specie(g, f) != null and conta_mappa(g, f) == mx:
						nuovi.append({"t": "malattia", "g": g, "f": f, "n": mx / 2})
		_scrivi("  Epidemia: le specie più numerose (%d creeple) perdono metà dei loro creeple." % mx)
		for i in range(nuovi.size() - 1, -1, -1):
			_dopo(nuovi[i])
	return true

func opzioni_malattia(t: Dictionary) -> Array:
	var o := []
	for e in s.esagoni:
		for ruolo in ["E", "C"]:
			for c in e[ruolo]:
				if int(c.g) == int(t.g) and c.f == t.f:
					var ch := "%d%s" % [int(e.id), ruolo]
					var gia := false
					for x in o:
						if x.ch == ch and x.p == c.p:
							gia = true
					if not gia:
						o.append({"k": "muore", "e": int(e.id), "r": ruolo, "p": c.p, "ch": ch,
							"t": "%s in %s%s" % ["Carnivoro" if ruolo == "C" else "Erbivoro", nome_esagono(int(e.id)), " (in pericolo)" if c.p else ""]})
	return o

func _t_malattia(t: Dictionary) -> bool:
	if int(t.n) <= 0 or specie(int(t.g), t.f) == null:
		_estinzioni()
		return true
	var o := opzioni_malattia(t)
	if o.is_empty():
		return true
	if o.size() == 1:
		_applica_malattia(t, o[0])
		return false if int(t.n) > 0 else _fine_malattia()
	s.rich = {"g": t.g, "tipo": "malattia", "testo": "%s: l'epidemia uccide %d dei tuoi %s. Scegli quale." % [nome(int(t.g)), int(t.n), NOME_FORMA_PL[t.f].to_lower()], "opz": o, "f": t.f}
	return false

func _fine_malattia() -> bool:
	_estinzioni()
	return true

func _applica_malattia(t: Dictionary, o: Dictionary) -> void:
	var e: Dictionary = s.esagoni[int(o.e)]
	for c in e[o.r]:
		if int(c.g) == int(t.g) and c.f == t.f and c.p == o.p:
			e[o.r].erase(c)
			break
	t.n = int(t.n) - 1
	risolvi_esagono(int(o.e))

func _t_controlla(_t: Dictionary) -> bool:
	controlla_tutto()
	_estinzioni()
	return true

# ---------------------------------------------------------------- azioni
func _t_azioni(t: Dictionary) -> bool:
	var g := int(t.g)
	if not t.has("via"):
		t.via = true
		s.azioni = azioni_max(g)
		s.azioni_tot = int(s.azioni)
		s.attivo = g
		for f in s.giocatori[g].specie:
			var sp: Dictionary = s.giocatori[g].specie[f]
			sp.spesa = 0
			sp.lim = non_nati(g, f)
			sp.emo0 = conta_emozioni(sp)
	if int(s.azioni) <= 0:
		_rifornisci("ry")
		_rifornisci("bg")
		s.attivo = -1
		return true
	var o := opzioni_azioni(g)
	s.rich = {"g": g, "tipo": "azione", "testo": "%s: %d azion%s" % [nome(g), int(s.azioni), "e" if int(s.azioni) == 1 else "i"], "opz": o}
	return false

func costo_carta(g: int, f: String, riga: String, pos: int) -> int:
	var sp: Dictionary = specie(g, f)
	var c: int = COSTI_ESPOSTE[pos]
	var id := int(s.esp[riga][pos])
	var col: String = MUT[id].col
	var ne := int(sp.emo0.get(col, 0))
	if ne >= 2:
		# la prima carta (costo 0) resta gratis, le altre costano 1
		return mini(c, 1)
	if ne == 1:
		return c / 2
	return c

func opzioni_azioni(g: int) -> Array:
	var p: Dictionary = s.giocatori[g]
	var o := []
	var medea_ok: bool = ach() and int(s.get("medea", -1)) != g and int(s.azioni) == int(s.get("azioni_tot", 0))
	if p.lazzaro:
		o.append({"k": "resuscita", "t": "Resuscita il tuo archetipo"})
		if medea_ok:
			o.append({"k": "medea", "t": "Medea: prendi la carta del supercattivo (usa tutte le azioni)"})
		o.append({"k": "passa", "t": "Passa"})
		return o
	for f in FORME:
		var sp = specie(g, f)
		if sp == null:
			continue
		# muta
		for riga in ["ry", "bg"]:
			for pos in 5:
				var id := int(s.esp[riga][pos])
				if id <= 0:
					continue
				var mc: Dictionary = MUT[id]
				if p.col == "G" and riga == "ry" and not int(mc.horror):
					continue
				var c := costo_carta(g, f, riga, pos)
				if c <= int(sp.lim) - int(sp.spesa):
					o.append({"k": "muta", "f": f, "r": riga, "i": pos, "c": id, "costo": c,
						"t": "Muta: «%s» %s (costo %d)" % [mc.n, AI_[f], c]})
		# promuovi / speciazione
		for m in sp.mut:
			if m.p:
				continue
			for ori in ["A", "B"]:
				var od: Dictionary = MUT[int(m.c)][ori]
				if int(od.max) < 1:
					continue
				var tg := taglia(sp)
				if od.forma != "":
					var forma: String = od.forma
					var kiwi := false
					if ach() and int(od.max) < tg:
						# la figlia è troppo grande per il genotipo: diventa un kiwi se l'archetipo è libero (E3e)
						if specie(g, "arch") != null or conta_mappa(g, "arch") > 0 or f == "arch":
							continue
						forma = "arch"
						kiwi = true
					if specie(g, forma) != null or conta_mappa(g, forma) > 0:
						continue
					if conta_mappa(g, f) == 0:
						continue
					o.append({"k": "promuovi", "f": f, "u": m.u, "o": ori, "c": int(m.c), "spec": forma, "kiwi": kiwi,
						"t": ("Speciazione: «%s» genera %s" % [od.n, ART_PL[forma]]) if not kiwi else ("Speciazione: «%s» genera un kiwi (nuovi Archetipi)" % od.n)})
				elif ach() and int(od.max) < tg:
					continue
				else:
					o.append({"k": "promuovi", "f": f, "u": m.u, "o": ori, "c": int(m.c), "spec": "",
						"t": "Promuovi «%s» in «%s» (%s)" % [MUT[int(m.c)].n, od.n, NOME_FORMA_PL[f]]})
		# popola
		var nn := non_nati(g, f)
		if nn > 0:
			var q := mini(nn, 1 + organi(sp, "B"))
			o.append({"k": "popola", "f": f, "n": q, "t": "Popola: %d nuov%s %s" % [q, "o" if q == 1 else "i", NOME_FORMA[f] if q == 1 else NOME_FORMA_PL[f]]})
	var bas := false
	for f in p.specie:
		if not p.specie[f].bas.is_empty():
			bas = true
	if bas:
		o.append({"k": "neotenia", "t": "Neotenia: ogni specie può scartare un organo basale"})
	if ach() and not p.specie.is_empty():
		o.append({"k": "taglia", "t": "Taglia: ogni specie cresce o cala di un passo"})
	if medea_ok:
		o.append({"k": "medea", "t": "Medea: prendi la carta del supercattivo (usa tutte le azioni)"})
	o.append({"k": "passa", "t": "Passa (rinuncia alle azioni rimaste)"})
	return o

func _rifornisci(riga: String) -> void:
	var a := []
	for x in s.esp[riga]:
		if int(x) > 0:
			a.append(int(x))
	while a.size() < 5:
		if s.mazzo[riga].is_empty():
			if s.scarti[riga].is_empty():
				break
			s.mazzo[riga] = s.scarti[riga].duplicate()
			s.scarti[riga].clear()
			_mescola(s.mazzo[riga])
		a.append(int(s.mazzo[riga].pop_back()))
	while a.size() < 5:
		a.append(0)
	s.esp[riga] = a

func _mut(sp: Dictionary, u: String) -> Dictionary:
	for m in sp.mut:
		if m.u == u:
			return m
	return {}

func nome_mut(m: Dictionary) -> String:
	var mc: Dictionary = MUT[int(m.c)]
	return mc[m.o].n if m.p else mc.n

func _fai_azione(g: int, o: Dictionary) -> void:
	var p: Dictionary = s.giocatori[g]
	match o.k:
		"passa":
			s.azioni = 0
			_scrivi("%s passa." % nome(g))
			return
		"muta":
			var sp: Dictionary = specie(g, o.f)
			var id := int(s.esp[o.r][o.i])
			s.esp[o.r][o.i] = 0
			var mc: Dictionary = MUT[id]
			var m := {"u": _uid(), "c": id, "p": false, "o": "", "piu": [], "osp": []}
			for ch in mc.piu:
				m.piu.append(ch)
			sp.mut.append(m)
			sp.spesa = int(sp.spesa) + int(o.costo)
			_scrivi("%s: %s prendono «%s»%s." % [nome(g), ART_PL[o.f], mc.n, "" if int(o.costo) == 0 else " (costo %d)" % int(o.costo)])
		"popola":
			var sp2: Dictionary = specie(g, o.f)
			var q := mini(non_nati(g, o.f), 1 + organi(sp2, "B"))
			sp2.neo = int(sp2.neo) + q
			_scrivi("%s popola: %d %s appena nat%s." % [nome(g), q, NOME_FORMA_PL[o.f] if q > 1 else NOME_FORMA[o.f], "i" if q > 1 else "o"])
		"neotenia":
			_scrivi("%s sceglie la neotenia." % nome(g))
			var nuovi := []
			for f in FORME:
				var sp3 = specie(g, f)
				if sp3 != null and not sp3.bas.is_empty():
					nuovi.append({"t": "neotenia", "g": g, "f": f})
			for i in range(nuovi.size() - 1, -1, -1):
				_prima(nuovi[i])
		"resuscita":
			_prima({"t": "resuscita", "g": g})
		"promuovi":
			_promuovi(g, o)
		"taglia":
			_scrivi("%s cambia la taglia delle sue specie." % nome(g))
			var nt := []
			for f in FORME:
				if specie(g, f) != null:
					nt.append({"t": "taglia", "g": g, "f": f})
			for i in range(nt.size() - 1, -1, -1):
				_prima(nt[i])
		"medea":
			s.medea = g
			s.azioni = 0
			_scrivi("%s usa tutte le azioni e prende la carta di Medea, il supercattivo." % nome(g))
			return
	s.azioni = int(s.azioni) - 1

func _promuovi(g: int, o: Dictionary) -> void:
	var sp: Dictionary = specie(g, o.f)
	var m := _mut(sp, o.u)
	var od: Dictionary = MUT[int(m.c)][o.o]
	for ch in m.piu:
		sp.bas.append(ch)
	m.piu = []
	m.p = true
	m.o = o.o
	if od.forma != "":
		# speciazione: la carta diventa il genotipo della figlia
		sp.mut.erase(m)
		var forma: String = o.get("spec", od.forma)
		if forma == "":
			forma = od.forma
		var fi := _nuova_specie(forma, {"c": int(m.c), "o": o.o})
		if o.get("kiwi", false):
			fi.gen = "arch"
			if int(od.fossile):
				s.giocatori[g].archivio.append("m%d%s" % [int(m.c), o.o])
			s.scarti[MUT[int(m.c)].mazzo].append(int(m.c))
			s.giocatori[g].archivio.erase("arch")
		fi.bas = sp.bas.duplicate()
		fi.taglia = taglia(sp)
		if od.recessione != "" and fi.bas.has(od.recessione):
			fi.bas.erase(od.recessione)
		s.giocatori[g].specie[forma] = fi
		fi.lim = 0
		_scrivi("%s: speciazione! «%s» genera %s%s." % [nome(g), od.n, ART_PL[forma], " (regola del kiwi)" if o.get("kiwi", false) else ""])
		_prima({"t": "madre", "g": g, "f": o.f, "fi": forma})
		return
	for ch in od.piu:
		m.piu.append(ch)
	if ach() and od.mostro != "":
		m.mostro = od.mostro
	_scrivi("%s promuove «%s» in «%s»." % [nome(g), MUT[int(m.c)].n, od.n])
	var viola := _ricomponi_personalita(sp)
	var em := emozioni(sp)
	if em.size() > 0:
		_scrivi("  Personalità %s: %s." % [DEI[o.f], ", ".join(em.map(func(c): return EMOZIONE[c]))])
	for i in viola:
		_prima({"t": "strumento", "g": g, "f": o.f})
	if int(od.mutualismo):
		_prima({"t": "ospite", "g": g, "f": o.f, "u": m.u})
	if ha_linguaggio(sp) and int(s.linguaggio) < 0:
		s.linguaggio = g
		_scrivi("%s: %s acquisiscono il LINGUAGGIO! La partita finisce alla fine di questo turno." % [nome(g), ART_PL[o.f]])

func _r_azione(t: Dictionary, o: Dictionary) -> void:
	_fai_azione(int(t.g), o)

# --- sotto-scelte delle azioni
func _t_neotenia(t: Dictionary) -> bool:
	var sp = specie(int(t.g), t.f)
	if sp == null or sp.bas.is_empty():
		return true
	var o := [{"k": "niente", "t": "Non scartare nulla"}]
	var visti := {}
	for c in sp.bas:
		if not visti.has(c):
			visti[c] = true
			o.append({"k": "scarta", "c": c, "t": "Scarta un organo basale %s" % ORGANO_BREVE[c]})
	s.rich = {"g": t.g, "tipo": "neotenia", "testo": "Neotenia %s: scarti un organo basale?" % DEI[t.f], "opz": o, "f": t.f}
	return false

func _r_neotenia(t: Dictionary, o: Dictionary) -> void:
	if o.k == "scarta":
		var sp: Dictionary = specie(int(t.g), t.f)
		sp.bas.erase(o.c)
		_scrivi("  %s scartano un organo basale %s." % [ART_PL_M[t.f], ORGANO_BREVE[o.c]])
	t.fatto = true

func opzioni_madre(t: Dictionary) -> Array:
	var o := []
	for e in s.esagoni:
		for ruolo in ["E", "C"]:
			for c in e[ruolo]:
				if int(c.g) == int(t.g) and c.f == t.f:
					var ok := _figlia_vive(int(e.id), ruolo, int(t.g), t.fi)
					var dup := false
					for x in o:
						if x.e == int(e.id) and x.r == ruolo and x.p == c.p:
							dup = true
					if not dup:
						o.append({"k": "madre", "e": int(e.id), "r": ruolo, "p": c.p, "vive": ok,
							"t": "%s in %s%s" % ["Carnivoro" if ruolo == "C" else "Erbivoro", nome_esagono(int(e.id)), "" if ok else " (la figlia sarà in pericolo)"]})
	return o

func _figlia_vive(i: int, ruolo: String, g: int, f: String) -> bool:
	var e: Dictionary = s.esagoni[i]
	if ruolo == "E":
		return abitabile(f, bioma(e))
	return puo_carnivoro(i, g, f)

func _t_madre(t: Dictionary) -> bool:
	var o := opzioni_madre(t)
	if o.is_empty():
		s.giocatori[int(t.g)].specie.erase(t.fi)
		return true
	if o.size() == 1:
		_r_madre(t, o[0])
		return true
	s.rich = {"g": t.g, "tipo": "madre", "testo": "Quale %s diventa il primo dei nuovi %s?" % [NOME_FORMA[t.f], NOME_FORMA_PL[t.fi]], "opz": o, "f": t.fi}
	return false

func _r_madre(t: Dictionary, o: Dictionary) -> void:
	var e: Dictionary = s.esagoni[int(o.e)]
	var g := int(t.g)
	for c in e[o.r]:
		if int(c.g) == g and c.f == t.f and c.p == o.p:
			c.f = t.fi
			c.p = false
			break
	if o.r == "E":
		risolvi_esagono(int(o.e))
	else:
		for c in e.C:
			if int(c.g) == g and c.f == t.fi and not puo_carnivoro(int(o.e), g, t.fi):
				c.p = true
		risolvi_esagono(int(o.e))
	var fi: Dictionary = specie(g, t.fi)
	fi.lim = non_nati(g, t.fi)
	if conta_mappa(g, t.f) == 0:
		_scrivi("  L'ultimo %s è diventato %s: la specie madre si estingue." % [NOME_FORMA[t.f], NOME_FORMA[t.fi]])
		estingui(g, t.f)
	t.fatto = true

func opzioni_ospite(t: Dictionary) -> Array:
	var g := int(t.g)
	var o := []
	var dove := {}
	for e in s.esagoni:
		var mia := false
		for ruolo in ["E", "C"]:
			for c in e[ruolo]:
				if int(c.g) == g and c.f == t.f:
					mia = true
		if mia:
			for ruolo in ["E", "C"]:
				for c in e[ruolo]:
					if not (int(c.g) == g and c.f == t.f):
						dove["%d|%s" % [int(c.g), c.f]] = true
	for k in dove:
		var parti: PackedStringArray = k.split("|")
		var hg := int(parti[0])
		var hf := parti[1]
		var sp = specie(hg, hf)
		if sp == null:
			continue
		if non_nati(hg, hf) + int(sp.neo) > 0:
			o.append({"k": "ospite", "g": hg, "f": hf, "t": "%s di %s" % [NOME_FORMA_PL[hf], nome(hg)]})
	return o

func _t_ospite(t: Dictionary) -> bool:
	var o := opzioni_ospite(t)
	if o.is_empty():
		_scrivi("  Mutualismo: nessuna specie ospite adatta.")
		return true
	if o.size() == 1:
		_r_ospite(t, o[0])
		return true
	s.rich = {"g": t.g, "tipo": "ospite", "testo": "Mutualismo: scegli la specie ospite (le togli un creeple non nato).", "opz": o, "f": t.f}
	return false

func _r_ospite(t: Dictionary, o: Dictionary) -> void:
	var sp: Dictionary = specie(int(t.g), t.f)
	var m := _mut(sp, t.u)
	var hs: Dictionary = specie(int(o.g), o.f)
	if non_nati(int(o.g), o.f) <= 0 and int(hs.neo) > 0:
		hs.neo = int(hs.neo) - 1
	m.osp.append({"g": int(o.g), "f": o.f})
	_scrivi("  Mutualismo: un creeple %s di %s vive ora come ospite %s." % [NOME_FORMA[o.f], nome(int(o.g)), DEI[t.f]])
	t.fatto = true

func opzioni_strumento(_t: Dictionary) -> Array:
	var o := []
	for i in 4:
		if s.strumenti[i]:
			for k in 2:
				var nm: String = DATI.strumenti[i][k]
				var gia := false
				for x in o:
					if x.n == nm:
						gia = true
				if not gia:
					o.append({"k": "strumento", "i": i, "n": nm, "t": "%s: caccia e respinge i %s" % [NOME_STRUMENTO[nm], NOME_FORMA_PL[STRUMENTO_FORMA[nm]]]})
	return o

func _t_strumento(t: Dictionary) -> bool:
	if specie(int(t.g), t.f) == null:
		return true
	var o := opzioni_strumento(t)
	if o.is_empty():
		return true
	o.append({"k": "niente", "t": "Nessuno strumento"})
	s.rich = {"g": t.g, "tipo": "strumento", "testo": "Curiosità! %s prendono uno strumento." % ART_PL_M[t.f], "opz": o, "f": t.f}
	return false

func _r_strumento(t: Dictionary, o: Dictionary) -> void:
	if o.k == "strumento":
		s.strumenti[int(o.i)] = false
		var sp: Dictionary = specie(int(t.g), t.f)
		sp.str.append(o.n)
		_scrivi("  %s usano %s." % [ART_PL_M[t.f], NOME_STRUMENTO[o.n].to_lower()])
		controlla_tutto()
	t.fatto = true

func opzioni_resuscita(t: Dictionary) -> Array:
	var o := []
	var g := int(t.g)
	for e in s.esagoni:
		var i := int(e.id)
		if _vivi(e.E).is_empty() and abitabile("arch", bioma(e)):
			o.append({"k": "dove", "e": i, "r": "E", "t": "Erbivoro in %s (%s)" % [nome_esagono(i), BIOMA[bioma(e)]]})
		if _vivi(e.C).is_empty() and puo_carnivoro(i, g, "arch"):
			o.append({"k": "dove", "e": i, "r": "C", "t": "Carnivoro in %s" % nome_esagono(i)})
	return o

func _t_resuscita(t: Dictionary) -> bool:
	var o := opzioni_resuscita(t)
	if o.is_empty():
		return true
	s.rich = {"g": t.g, "tipo": "resuscita", "testo": "Dove torna il tuo archetipo?", "opz": o, "f": "arch"}
	return false

func _r_resuscita(t: Dictionary, o: Dictionary) -> void:
	var g := int(t.g)
	var p: Dictionary = s.giocatori[g]
	p.lazzaro = false
	p.specie["arch"] = _nuova_specie("arch", "arch")
	p.archivio.erase("arch")
	s.esagoni[int(o.e)][o.r].append({"g": g, "f": "arch", "p": false})
	risolvi_esagono(int(o.e))
	p.specie["arch"].lim = non_nati(g, "arch")
	_scrivi("%s resuscita l'archetipo in %s." % [nome(g), nome_esagono(int(o.e))])
	t.fatto = true

# ---------------------------------------------------------------- dispersione
## Esagoni raggiungibili da una madre: costo minimo (Dijkstra) con i punti di dispersione.
func raggiungibili(g: int, f: String) -> Dictionary:
	var sp: Dictionary = specie(g, f)
	var dp := punti_dispersione(sp)
	var best := {}
	var coda := []
	for e in s.esagoni:
		for ruolo in ["E", "C"]:
			for c in e[ruolo]:
				if int(c.g) == g and c.f == f:
					best[int(e.id)] = 0
					coda.append(int(e.id))
	while not coda.is_empty():
		# estrae il più economico
		var bi := 0
		for k in coda.size():
			if best[coda[k]] < best[coda[bi]]:
				bi = k
		var i: int = coda[bi]
		coda.remove_at(bi)
		var passi := []
		for j in vicini(i):
			passi.append([j, int(costo_bioma(s.esagoni[j], f))])
		passi.append_array(zattere(i, f))
		for pj in passi:
			var nc: int = best[i] + pj[1]
			if nc <= dp and (not best.has(pj[0]) or nc < best[pj[0]]):
				best[pj[0]] = nc
				if not coda.has(pj[0]):
					coda.append(pj[0])
	return best

func opzioni_disperdi(g: int) -> Array:
	var o := []
	for f in FORME:
		var sp = specie(g, f)
		if sp == null or int(sp.neo) <= 0:
			continue
		var rag := raggiungibili(g, f)
		for i in rag:
			var e: Dictionary = s.esagoni[i]
			if abitabile(f, bioma(e)) and not _cannibale(i, g, f, "E"):
				o.append({"k": "metti", "f": f, "e": i, "r": "E", "esito": esito_piazza(g, f, i, "E"),
					"t": "%s erbivoro in %s (%s)" % [NOME_FORMA[f], nome_esagono(i), BIOMA[bioma(e)]]})
			if puo_carnivoro(i, g, f) and not _cannibale(i, g, f, "C"):
				o.append({"k": "metti", "f": f, "e": i, "r": "C", "esito": esito_piazza(g, f, i, "C"),
					"t": "%s carnivoro in %s (%s)" % [NOME_FORMA[f], nome_esagono(i), BIOMA[bioma(e)]]})
		o.append({"k": "torna", "f": f, "t": "%s: torna fra i non nati" % NOME_FORMA[f], "esito": ""})
	return o

## Cosa succede se il creeple va lì: libero, vince la contesa o perde (senza cambiare lo stato).
func esito_piazza(g: int, f: String, i: int, r: String) -> String:
	var e: Dictionary = s.esagoni[i]
	var altri := _vivi(e[r])
	if altri.is_empty():
		return "libero"
	var c := {"g": g, "f": f, "p": false}
	e[r].append(c)
	var perso: Dictionary = perdente_erbivori(i, c, altri[0]) if r == "E" else perdente_carnivori(i, c, altri[0])
	e[r].erase(c)
	return "perde" if perso == c else "vince"

func _t_disperdi(t: Dictionary) -> bool:
	var g := int(t.g)
	var o := opzioni_disperdi(g)
	if o.is_empty():
		return true
	# chi non ha più madri in mappa: i neonati tornano non nati
	var solo_torna := true
	for x in o:
		if x.k == "metti":
			solo_torna = false
	if solo_torna:
		for f in FORME:
			var sp = specie(g, f)
			if sp != null:
				sp.neo = 0
		return true
	s.attivo = g
	s.rich = {"g": g, "tipo": "disperdi", "testo": "%s: disperdi i nuovi nati (%d)." % [nome(g), _neonati(g)], "opz": o}
	return false

func _neonati(g: int) -> int:
	var n := 0
	for f in s.giocatori[g].specie:
		n += int(s.giocatori[g].specie[f].neo)
	return n

func _r_disperdi(t: Dictionary, o: Dictionary) -> void:
	var g := int(t.g)
	var sp: Dictionary = specie(g, o.f)
	sp.neo = int(sp.neo) - 1
	if o.k == "torna":
		_scrivi("  Un %s di %s non trova casa e torna fra i non nati." % [NOME_FORMA[o.f], nome(g)])
		return
	var c := {"g": g, "f": o.f, "p": false}
	s.esagoni[int(o.e)][o.r].append(c)
	_scrivi("  %s: %s %s in %s." % [nome(g), NOME_FORMA[o.f], "carnivoro" if o.r == "C" else "erbivoro", nome_esagono(int(o.e))])
	risolvi_esagono(int(o.e), c)

# ---------------------------------------------------------------- sepolture
func _t_endotermi(t: Dictionary) -> bool:
	var g := int(t.g)
	var o := opzioni_endotermi(g)
	if o.is_empty():
		return true
	s.rich = {"g": g, "tipo": "endotermo", "testo": "%s: i tuoi endotermi in pericolo possono spostarsi." % nome(g), "opz": o}
	return false

func opzioni_endotermi(g: int) -> Array:
	var o := []
	for f in FORME:
		var sp = specie(g, f)
		if not endotermo(sp):
			continue
		for e in s.esagoni:
			for ruolo in ["E", "C"]:
				for c in e[ruolo]:
					if int(c.g) == g and c.f == f and c.p and not c.get("mosso", false):
						var da := int(e.id)
						var rag := _raggiungibili_da(da, f, punti_dispersione(sp))
						for i in rag:
							var d: Dictionary = s.esagoni[i]
							if _vivi(d.E).is_empty() and abitabile(f, bioma(d)) and not _cannibale(i, g, f, "E"):
								o.append({"k": "sposta", "da": da, "dr": ruolo, "f": f, "e": i, "r": "E", "t": "%s da %s a erbivoro in %s" % [NOME_FORMA[f], nome_esagono(da), nome_esagono(i)]})
							if _vivi(d.C).is_empty() and puo_carnivoro(i, g, f) and not _cannibale(i, g, f, "C"):
								o.append({"k": "sposta", "da": da, "dr": ruolo, "f": f, "e": i, "r": "C", "t": "%s da %s a carnivoro in %s" % [NOME_FORMA[f], nome_esagono(da), nome_esagono(i)]})
						return o + [{"k": "resta", "da": da, "dr": ruolo, "f": f, "t": "%s in %s: resta dov'è" % [NOME_FORMA[f], nome_esagono(da)]}]
	return o

func _raggiungibili_da(da: int, f: String, dp: int) -> Dictionary:
	var best := {da: 0}
	var coda := [da]
	while not coda.is_empty():
		var i: int = coda.pop_front()
		var passi := []
		for j in vicini(i):
			passi.append([j, int(costo_bioma(s.esagoni[j], f))])
		passi.append_array(zattere(i, f))
		for pj in passi:
			var nc: int = best[i] + pj[1]
			if nc <= dp and (not best.has(pj[0]) or nc < best[pj[0]]):
				best[pj[0]] = nc
				coda.append(pj[0])
	return best

func _r_endotermo(t: Dictionary, o: Dictionary) -> void:
	var g := int(t.g)
	var e: Dictionary = s.esagoni[int(o.da)]
	var cc = null
	for c in e[o.dr]:
		if int(c.g) == g and c.f == o.f and c.p and not c.get("mosso", false):
			cc = c
			break
	if cc == null:
		return
	if o.k == "resta":
		cc.mosso = true
		return
	e[o.dr].erase(cc)
	cc.p = false
	cc.erase("mosso")
	s.esagoni[int(o.e)][o.r].append(cc)
	_scrivi("  Endotermo: %s di %s si sposta in %s." % [NOME_FORMA[o.f], nome(g), nome_esagono(int(o.e))])
	risolvi_esagono(int(o.e), cc)

func _t_seppellisci(_t: Dictionary) -> bool:
	var sepolti := 0
	for e in s.esagoni:
		var i := int(e.id)
		for c in e.E + e.C:
			c.erase("mosso")
		# erbivori in pericolo
		if _vivi(e.E).is_empty():
			var cand := []
			for c in e.E:
				if c.p and abitabile(c.f, bioma(e)):
					cand.append(c)
			if not cand.is_empty():
				var vinc: Dictionary = cand[0]
				for k in range(1, cand.size()):
					var pr := perdente_erbivori(i, vinc, cand[k])
					vinc = cand[k] if pr == vinc else vinc
				vinc.p = false
		# chi è ancora in pericolo può diventare carnivoro (scambio trofico)
		for c in e.E.duplicate():
			if c.p and _vivi(e.C).is_empty() and puo_carnivoro(i, int(c.g), c.f) and not _cannibale_dopo(i, c):
				e.E.erase(c)
				c.p = false
				e.C.append(c)
		if _vivi(e.C).is_empty():
			var cc := []
			for c in e.C:
				if c.p and puo_carnivoro(i, int(c.g), c.f):
					cc.append(c)
			if not cc.is_empty():
				var v2: Dictionary = cc[0]
				for k in range(1, cc.size()):
					var pr2 := perdente_carnivori(i, v2, cc[k])
					v2 = cc[k] if pr2 == v2 else v2
				v2.p = false
		for ruolo in ["E", "C"]:
			for c in e[ruolo].duplicate():
				if c.p:
					e[ruolo].erase(c)
					sepolti += 1
		risolvi_esagono(i)
	if sepolti > 0:
		_scrivi("Sepolture: %d creeple in pericolo tornano fra i non nati." % sepolti)
	_estinzioni()
	return true

func _estinzioni() -> void:
	for g in s.giocatori.size():
		for f in FORME:
			if specie(g, f) != null and conta_mappa(g, f) == 0:
				estingui(g, f)

func estingui(g: int, f: String) -> void:
	var p: Dictionary = s.giocatori[g]
	var sp = p.specie.get(f)
	if sp == null:
		return
	_scrivi("  Estinzione: %s di %s scompaiono." % [ART_PL[f], nome(g)])
	# via i creeple rimasti in mappa
	for e in s.esagoni:
		for ruolo in ["E", "C"]:
			for c in e[ruolo].duplicate():
				if int(c.g) == g and c.f == f:
					e[ruolo].erase(c)
	if typeof(sp.gen) == TYPE_STRING:
		p.archivio.append("arch")
	else:
		var od: Dictionary = MUT[int(sp.gen.c)][sp.gen.o]
		if int(od.fossile):
			p.archivio.append("m%d%s" % [int(sp.gen.c), sp.gen.o])
		s.scarti[MUT[int(sp.gen.c)].mazzo].append(int(sp.gen.c))
	for t in sp.str:
		p.archivio.append("str:" + t)
	for m in sp.mut:
		s.scarti[MUT[int(m.c)].mazzo].append(int(m.c))
	p.specie.erase(f)
	# i suoi creeple ospiti sulle carte altrui tornano a casa
	for q in s.giocatori:
		for k in q.specie:
			for m in q.specie[k].mut:
				var osp := []
				for x in m.get("osp", []):
					if not (int(x.g) == g and x.f == f):
						osp.append(x)
				m.osp = osp
	controlla_tutto()
	if p.specie.is_empty():
		p.lazzaro = true
		_scrivi("  %s non ha più creeple: diventa Lazzaro e potrà resuscitare l'archetipo." % nome(g))

# ---------------------------------------------------------------- fine turno, ere, punteggio
func _t_fine_turno(_t: Dictionary) -> bool:
	var fine_era: bool = s.et_mazzo.is_empty() and int(s.turno) > 1
	if int(s.linguaggio) >= 0:
		_punteggio_finale("linguaggio")
		return true
	if s.get("galoppante", false):
		_punteggio_finale("serra")
		return true
	if fine_era:
		if int(s.era) >= ERE:
			_punteggio_finale("ere")
			return true
		_premi_fossili()
		s.era = int(s.era) + 1
		_nuova_era_mazzo()
		_scrivi("=== Inizia l'era II, il Mesozoico ===")
	s.storia.append(_istantanea())
	return true

func _istantanea() -> Dictionary:
	var pop := []
	for g in s.giocatori.size():
		pop.append(popolazione(g))
	var mappa := []
	for e in s.esagoni:
		var a := []
		for r in ["E", "C"]:
			for c in e[r]:
				a.append([int(c.g), c.f, r])
		mappa.append(a)
	var ist := {"turno": int(s.turno), "pop": pop, "mappa": mappa}
	if ach():
		var dischi := []
		for e in s.esagoni:
			dischi.append(e.get("d", ""))
		ist.cratoni = s.cratoni.duplicate(true)
		ist.terre = s.terre.duplicate(true)
		ist.serb = s.serb.duplicate(true)
		ist.dischi = dischi
	return ist

func _premi_fossili() -> void:
	var pop := []
	for g in s.giocatori.size():
		pop.append(popolazione(g))
	_scrivi("Fine dell'era: premi fossili per popolazione %s." % str(pop))
	for g in s.giocatori.size():
		var n := 0
		for h in s.giocatori.size():
			if pop[h] < pop[g]:
				n += 1
		s.giocatori[g].fossili = int(s.giocatori[g].fossili) + n
		if n > 0:
			_scrivi("  %s riceve %d fossil%s." % [nome(g), n, "e" if n == 1 else "i"])

func punti(g: int) -> Dictionary:
	var p: Dictionary = s.giocatori[g]
	var d := {"fossili": int(p.fossili), "archivio": p.archivio.size(), "mappa": creeple_in_mappa(g), "ospiti": ospiti_di(g), "emozioni": 0, "linguaggio": 0, "tableau": 0}
	if ach():
		d.medea = 1 if int(s.get("medea", -1)) == g else 0
	for f in p.specie:
		var sp: Dictionary = p.specie[f]
		d.emozioni += emozioni(sp).size()
		if ha_linguaggio(sp):
			d.linguaggio = 3
		if typeof(sp.gen) == TYPE_STRING:
			d.tableau += 1
		elif int(MUT[int(sp.gen.c)][sp.gen.o].fossile):
			d.tableau += 1
		d.tableau += sp.str.size()
	var tot := 0
	for k in d:
		tot += int(d[k])
	d.totale = tot
	return d

func _punteggio_finale(perche: String) -> void:
	s.fine = true
	s.rich = {}
	var cl := []
	for g in s.giocatori.size():
		var d := punti(g)
		d.g = g
		cl.append(d)
	cl.sort_custom(func(a, b): return a.totale > b.totale or (a.totale == b.totale and a.mappa > b.mappa))
	s.classifica = cl
	s.perche = perche
	s.storia.append(_istantanea())
	var motivo: String = {"linguaggio": "linguaggio", "serra": "serra galoppante"}.get(perche, "fine del Mesozoico")
	_scrivi("=== Fine della partita (%s). Vince %s con %d punti. ===" % [motivo, nome(int(cl[0].g)), int(cl[0].totale)])

# ================================================================ Achterbahn: clima, cratoni, Medea
func ach() -> bool:
	return s.get("gioco", "dente") == "achterbahn"

## Bioma effettivo: il disco decide (F3); al largo c'è la fioritura se c'è il disco verde.
func bioma(e: Dictionary) -> String:
	if e.get("off", false):
		return "fioritura" if e.get("d", "") == "BG" else "largo"
	match e.get("d", ""):
		"G":
			return "foresta"
		"B":
			return "montagna"
		"W":
			return "ghiaccio"
	return e.b

func costo_bioma(e: Dictionary, f: String) -> int:
	return int(COSTO[bioma(e)][f])

func latitudine(r: int) -> int:
	return clampi(r, 0, 7)

## Colore della nicchia di umidità (G5): verde o bianco secondo la striscia delle latitudini.
func umidita(i: int) -> String:
	if not ach():
		return "G"
	return striscia()[latitudine(int(s.esagoni[i].r))]

func clima() -> String:
	return DATI.serbatoio.atmosfera.clima[s.serb.A.size()]

func striscia() -> String:
	var c := clima()
	if c == "galoppante":
		c = "serra"
	return DATI.serbatoio.strisce[c]

func mazzo_biosfera() -> String:
	var c := clima()
	if c in ["ghiacciaia", "glaciale"]:
		return "freddo"
	if c in ["fresco", "eden"]:
		return "riccioli"
	return "caldo"

const NOME_CLIMA := {"ghiacciaia": "Ghiacciaia", "glaciale": "Era glaciale", "fresco": "Fresco", "eden": "Eden", "caldo": "Caldo", "serra": "Serra", "galoppante": "Serra galoppante"}
const NOME_MAZZO := {"caldo": "Troppo caldo", "riccioli": "Riccioli d'oro", "freddo": "Troppo freddo"}
const NOME_RISERVA := {"O": "ossigeno", "N": "nuvole", "A": "atmosfera", "C": "continenti", "M": "largo", "S": "nuvole o atmosfera"}
const DA_RISERVA := {"O": "dall'ossigeno", "N": "dalle nuvole", "A": "dall'atmosfera", "C": "dai continenti", "M": "dal largo"}
const A_RISERVA := {"O": "all'ossigeno", "N": "alle nuvole", "A": "all'atmosfera", "C": "sui continenti", "M": "al largo", "S": "alle nuvole o all'atmosfera"}
const NOME_DISCO := {"G": "verde", "B": "nero", "W": "bianco"}
const NOME_DISCHI := {"G": "verdi", "B": "neri", "W": "bianchi"}
const MAX_RISERVA := {"O": 18, "N": 12, "A": 13}

func ossigeno_perc() -> int:
	var n: int = s.serb.O
	if n == 0:
		return 40
	return int(DATI.serbatoio.ossigeno.perc[n])

func albedo() -> String:
	var n: int = s.serb.N
	return "0" if n == 0 else str(DATI.serbatoio.nuvole.albedo[n])

func cuori(g: int, sp) -> int:
	var verde: bool = s.giocatori[g].col == "G"
	if sp != null:
		var sk := scheletro(g, sp)
		if sk == 5:
			verde = false
		elif sk == 0:
			verde = true
	if verde:
		return int(DATI.serbatoio.nuvole.cuori[s.serb.N])
	return int(DATI.serbatoio.ossigeno.cuori[s.serb.O])

func azioni_max(g: int) -> int:
	if not ach():
		return AZIONI
	if s.giocatori[g].col == "G":
		if s.get("galoppante", false):
			return 5
		return int(DATI.serbatoio.atmosfera.azioni[s.serb.A.size()])
	return int(DATI.serbatoio.ossigeno.azioni[s.serb.O])

func microbi() -> bool:
	return int(s.serb.O) > 6

func incendi() -> bool:
	return int(s.serb.O) <= 6

func precipitazioni() -> bool:
	return int(s.serb.N) >= 4

func nuvoloso() -> bool:
	return int(s.serb.N) >= 8

func endotermo(sp) -> bool:
	return sp != null and (organi(sp, "W") > 0 or (ach() and taglia(sp) >= 6))

func max_genotipo(sp: Dictionary) -> int:
	if typeof(sp.gen) == TYPE_STRING:
		return 6
	return int(MUT[int(sp.gen.c)][sp.gen.o].max)

# ---------------------------------------------------------------- preparazione Achterbahn
const SCAFFALI := {"N": [2, -1], "M": [2, 0], "S": [1, 1]}

func _prepara_mappa_ach(storica: bool) -> void:
	var nomi := ["Laurentia", "Baltica", "Siberia", "Gondwana"]
	if not storica:
		_mescola(nomi)
	s.cratoni = {}
	s.terre = []
	for k in nomi.size():
		s.cratoni[nomi[k]] = {"q": k * 6, "r": 4, "dado": true}
		s.terre.append([nomi[k]])
	var pos: Array = DATI.posizioni
	for cr in nomi:
		var dc: Dictionary = DATI.cratoni[cr]
		for k in 7:
			var e := {"id": s.esagoni.size(), "q": 0, "r": 0, "cr": cr, "k": k, "n": int(pos[k][2]),
				"b": dc.biomi[k], "E": [], "C": [], "d": ""}
			if k == 3:
				e.d = "B" if cr == "Siberia" else "W"
			s.esagoni.append(e)
		for sc in ["N", "M", "S"]:
			var e2 := {"id": s.esagoni.size(), "q": 0, "r": 0, "cr": cr, "k": sc, "n": -1, "b": "largo",
				"E": [], "C": [], "d": "", "off": true}
			if sc == "N":
				e2.d = "B"
			elif sc == "S":
				e2.d = "BG"
			s.esagoni.append(e2)
	s.serb = {"O": 14, "N": 6, "A": ["B", "B", "B", "W", "W", "W"]}
	_ricalcola_mappa()

## Posizione assoluta di un esagono dal suo cratone.
func _pos_esagono(e: Dictionary, cq: int, cr_r: int) -> Vector2i:
	if e.get("off", false):
		var o: Array = SCAFFALI[e.k]
		return Vector2i(cq + int(o[0]), cr_r + int(o[1]))
	var p: Array = DATI.posizioni[int(e.k)]
	return Vector2i(cq + int(p[0]), cr_r + int(p[1]))

## Ridispone le terre da ovest a est con il mare in mezzo e ricostruisce l'indice degli esagoni.
func _ricalcola_mappa() -> void:
	var limite := -999.0
	for gruppo in s.terre:
		var mn := 999.0
		var mx := -999.0
		for e in s.esagoni:
			if not gruppo.has(e.cr):
				continue
			var c: Dictionary = s.cratoni[e.cr]
			var p := _pos_esagono(e, int(c.q), int(c.r))
			var lon := p.x + p.y * 0.5
			mn = minf(mn, lon)
			mx = maxf(mx, lon)
		var sp := 0
		if limite > -999.0:
			sp = int(ceil(limite + 1.5 - mn))
		else:
			sp = int(round(-mn))
		for cr in gruppo:
			s.cratoni[cr].q = int(s.cratoni[cr].q) + sp
		limite = mx + sp
	s.giro = limite + 1.5
	for e in s.esagoni:
		var c: Dictionary = s.cratoni[e.cr]
		var p := _pos_esagono(e, int(c.q), int(c.r))
		e.q = p.x
		e.r = p.y
	_indicizza()

func _terra_di(cr: String) -> int:
	for k in s.terre.size():
		if s.terre[k].has(cr):
			return k
	return -1

func _righe_terra(gruppo: Array) -> Dictionary:
	var d := {}
	for e in s.esagoni:
		if gruppo.has(e.cr) and not e.get("off", false):
			d[int(e.r)] = true
	return d

func _celle_terra(gruppo: Array, dq: int) -> Dictionary:
	var d := {}
	for e in s.esagoni:
		if gruppo.has(e.cr) and not e.get("off", false):
			d[Vector2i(int(e.q) + dq, int(e.r))] = int(e.id)
	return d

# ---------------------------------------------------------------- dischi
## Libera un disco verso una riserva (verde: ossigeno; nero: atmosfera; bianco: nuvole o atmosfera).
func _libera_disco(col: String, verso := "") -> void:
	if col == "G":
		s.serb.O = mini(18, int(s.serb.O) + 1)
		return
	if col == "B":
		if s.serb.A.size() >= 13:
			var k: int = s.serb.A.find("W")
			if k >= 0:
				s.serb.A.remove_at(k)
				s.serb.N = mini(12, int(s.serb.N) + 1)
		if s.serb.A.size() < 13:
			s.serb.A.append("B")
		return
	if verso == "":
		verso = _medea_seme()
	if verso == "A" and s.serb.A.size() < 13:
		s.serb.A.append("W")
	elif int(s.serb.N) < 12:
		s.serb.N = int(s.serb.N) + 1
	else:
		s.serb.A.append("W")

## Prende un disco da una riserva; con la riserva vuota (D14) da un'altra riserva o dalla mappa.
func _prendi_disco(col: String, da: String, gun := false) -> bool:
	if _togli_da_riserva(col, da):
		return true
	if gun:
		return false
	for r in ["N", "A", "O"]:
		if r != da and _togli_da_riserva(col, r):
			return true
	# dalla mappa: Medea sceglie (qui il disco più lontano dalle sue creeple)
	var cand := []
	for e in s.esagoni:
		if _idx.get(Vector2i(int(e.q), int(e.r)), -1) != int(e.id):
			continue
		var d: String = e.get("d", "")
		if (col == "G" and d.contains("G")) or (col != "G" and d.begins_with(col)):
			cand.append(int(e.id))
	if cand.is_empty():
		return false
	var i: int = _medea_migliore(cand, "togli", col)
	_togli_disco_esagono(i, col, false)
	return true

func _togli_da_riserva(col: String, da: String) -> bool:
	match da:
		"O":
			if col == "G" and int(s.serb.O) > 0:
				s.serb.O = int(s.serb.O) - 1
				return true
		"N":
			if col == "W" and int(s.serb.N) > 0:
				s.serb.N = int(s.serb.N) - 1
				return true
		"A":
			var k: int = s.serb.A.find(col)
			if k >= 0:
				s.serb.A.remove_at(k)
				return true
	return false

## Toglie il disco di un esagono e lo libera (con il nero al largo se ne va anche il verde sopra).
func _togli_disco_esagono(i: int, col: String, libera := true, verso := "") -> void:
	var e: Dictionary = s.esagoni[i]
	var d: String = e.get("d", "")
	if e.get("off", false):
		if col == "G" and d == "BG":
			e.d = "B"
			if libera:
				_libera_disco("G")
			_pericolo_al_largo(i)
		elif col == "B" and d.begins_with("B"):
			e.d = ""
			if libera:
				_libera_disco("B")
				if d == "BG":
					_libera_disco("G")
			_pericolo_al_largo(i)
		return
	if d == "":
		return
	e.d = ""
	if libera:
		_libera_disco(d, verso)

func _pericolo_al_largo(i: int) -> void:
	for c in s.esagoni[i].E + s.esagoni[i].C:
		if not abitabile(c.f, bioma(s.esagoni[i])):
			c.p = true

## Posa un disco su un esagono continentale (disco di Damocle: libera quello che c'era sotto).
func _posa_disco(i: int, col: String) -> void:
	var e: Dictionary = s.esagoni[i]
	if e.get("off", false):
		if col == "B":
			e.d = "B"
		elif col == "G":
			e.d = "BG"
		return
	var d: String = e.get("d", "")
	if d != "":
		_libera_disco(d)
	e.d = col

func _gerarchia(col: String) -> int:
	return {"G": 1, "W": 2, "B": 3}.get(col, 0)

## Esagoni dove si può posare un disco (D10f, D12).
func bersagli_posa(col: String, dove: String, ombra: bool) -> Array:
	var a := []
	for e in s.esagoni:
		var i := int(e.id)
		if _idx.get(Vector2i(int(e.q), int(e.r)), -1) != i:
			continue
		var d: String = e.get("d", "")
		if dove == "M":
			if not e.get("off", false):
				continue
			if (col == "B" and d == "") or (col == "G" and d == "B"):
				a.append(i)
			continue
		if e.get("off", false):
			continue
		if col == "G" and d != "":
			continue
		if col != "G" and _gerarchia(d) >= _gerarchia(col):
			continue
		if ombra and col == "W" and not _in_ombra(i):
			continue
		a.append(i)
	return a

## Ombra pluviometrica: centro di un cratone o sottovento e accanto a una montagna (D12a).
func _in_ombra(i: int) -> bool:
	var e: Dictionary = s.esagoni[i]
	if int(e.k) == 3:
		return true
	for dx in [1, -1]:
		var j := esagono(int(e.q) - dx, int(e.r))
		if j < 0:
			continue
		var m: Dictionary = s.esagoni[j]
		if m.get("off", false) or m.get("d", "") != "B":
			continue
		var w = DATI.serbatoio.vento.get(str(latitudine(int(m.r))), "")
		if s.get("vento", false) or (w == "E" and dx == 1) or (w == "W" and dx == -1):
			return true
	return false

func sorgenti_togli(col: String, da: String) -> Array:
	var a := []
	for e in s.esagoni:
		var i := int(e.id)
		if _idx.get(Vector2i(int(e.q), int(e.r)), -1) != i:
			continue
		var d: String = e.get("d", "")
		if da == "M":
			if e.get("off", false) and ((col == "G" and d == "BG") or (col == "B" and d.begins_with("B"))):
				a.append(i)
		elif not e.get("off", false) and d == col:
			a.append(i)
	return a

# ---------------------------------------------------------------- Medea (decisioni automatiche)
func _medea_seme() -> String:
	# nuvole o atmosfera: tiene il clima vicino a Eden, a meno che Medea sia il Verde (più nuvole, più cuori)
	var m := int(s.get("medea", -1))
	if m >= 0 and s.giocatori[m].col == "G" and int(s.serb.N) < 7:
		return "N"
	return "A" if s.serb.A.size() < 6 else "N"

## Valore per Medea di colpire un esagono: creeple avversarie messe in pericolo contro le sue.
func _valore_medea(i: int, modo: String, col: String) -> float:
	var m := int(s.get("medea", -1))
	var e: Dictionary = s.esagoni[i]
	var dopo := ""
	var v := 0.0
	if modo == "posa":
		if col == "G":
			return rng.randf() * 0.1
		dopo = "montagna" if col == "B" else "ghiaccio"
	else:
		if e.get("off", false):
			dopo = "largo"
		else:
			return rng.randf() * 0.1 + (0.3 if e.E.is_empty() and e.C.is_empty() else 0.0)
	for c in e.E + e.C:
		if c.p:
			continue
		if not abitabile(c.f, dopo):
			v += -1.5 if int(c.g) == m else 1.0
	return v + rng.randf() * 0.1

func _medea_migliore(cand: Array, modo: String, col: String) -> int:
	var best: int = cand[0]
	var bv := -999.0
	for i in cand:
		var v := _valore_medea(i, modo, col)
		if v > bv:
			bv = v
			best = i
	return best

func _medea_umana() -> bool:
	var m := int(s.get("medea", -1))
	return m >= 0 and not s.giocatori[m].ia and not silenzioso

# ---------------------------------------------------------------- fase degli eventi Achterbahn
func _eventi_ach(ev: Dictionary) -> void:
	s.bio = 0
	s.vento = false
	if ev.alto != "stabile":
		var mz := mazzo_biosfera()
		if s.bio_mazzi[mz].is_empty():
			s.bio_mazzi[mz] = s.bio_scarti[mz].duplicate()
			s.bio_scarti[mz].clear()
			_mescola(s.bio_mazzi[mz])
		var id: int = s.bio_mazzi[mz].pop_back()
		s.bio_scarti[mz].append(id)
		s.bio = id
		_scrivi("  Biosfera (%s): %s, cratone %s." % [NOME_MAZZO[mz], BIO[id].n, BIO[id].cr])
	else:
		_scrivi("  Biosfera stabile: nessuna carta biosfera.")
	for p in ev.passi:
		s.coda.append({"t": "passo", "p": p})
	if int(s.bio) > 0:
		var cr: String = BIO[int(s.bio)].cr
		if ev.alto == "cratere":
			s.coda.append({"t": "passo", "p": {"t": "cratere", "cr": cr}})
		elif ev.alto.begins_with("N") or ev.alto.begins_with("S"):
			var n := int(ev.alto.substr(1))
			s.coda.append({"t": "passo", "p": {"t": "deriva", "cr": cr, "n": -n if ev.alto.begins_with("N") else n}})
		for p in BIO[int(s.bio)].passi:
			s.coda.append({"t": "passo", "p": p})
	s.coda.append({"t": "fine_eventi"})

func _t_passo(t: Dictionary) -> bool:
	var p: Dictionary = t.p
	match p.t:
		"gruppo":
			var ok := true
			var perche := ""
			match p.cond:
				"P":
					ok = precipitazioni()
					perche = "precipitazioni"
				"N":
					ok = nuvoloso()
					perche = "cielo coperto"
				"M":
					ok = microbi()
					perche = "microbi (ossigeno basso)"
				"F":
					ok = incendi()
					perche = "incendi (ossigeno alto)"
			if not ok:
				_scrivi("  Senza %s: gli eventi fra parentesi non avvengono." % perche)
				return true
			for k in range(p.passi.size() - 1, -1, -1):
				_dopo({"t": "passo", "p": p.passi[k]})
			return true
		"mutageno":
			_dopo({"t": "mutageno"})
		"rad":
			_dopo({"t": "radiazione", "col": p.col})
		"epidemia":
			_dopo({"t": "epidemia"})
		"vento":
			s.vento = true
			_scrivi("  Vento: in questo turno si naviga in zattera a est e a ovest in tutte le latitudini.")
		"climax":
			_climax(p.lat)
		"diluvio":
			_diluvio()
		"cratere":
			_cratere(p.cr)
		"deriva":
			_deriva(p.cr, int(p.n))
		"collisione":
			_collisione(p.cr, p.dir)
		"rift":
			_rift()
		"sposta":
			return _t_sposta(t)
	return true

func _climax(lats: Array) -> void:
	var fasce := striscia()
	for l in lats:
		var col: String = fasce[int(l)]
		var n := 0
		for e in s.esagoni:
			if e.get("off", false) or e.b != "erba" or latitudine(int(e.r)) != int(l):
				continue
			if _idx.get(Vector2i(int(e.q), int(e.r)), -1) != int(e.id):
				continue
			var altro := "W" if col == "G" else "G"
			if e.get("d", "") == altro:
				_togli_disco_esagono(int(e.id), altro)
		for e in s.esagoni:
			if e.get("off", false) or e.b != "erba" or latitudine(int(e.r)) != int(l) or e.get("d", "") != "":
				continue
			if _idx.get(Vector2i(int(e.q), int(e.r)), -1) != int(e.id):
				continue
			if _prendi_disco(col, "O" if col == "G" else _medea_seme_prendi()):
				e.d = col
				n += 1
		if n > 0:
			_scrivi("  Climax a latitudine %d (%s): %d esagon%s di erbe diventano %s." % [int(l), "umida" if col == "G" else "arida", n, "o" if n == 1 else "i", "foresta" if col == "G" else "ghiaccio"])
		else:
			_scrivi("  Climax a latitudine %d: nessuna erba libera." % int(l))

func _medea_seme_prendi() -> String:
	# da dove prendere un disco bianco: dalle nuvole o dall'atmosfera
	return "N" if int(s.serb.N) > 0 and (s.serb.A.count("W") == 0 or s.serb.A.size() <= 6) else "A"

func _diluvio() -> void:
	var cl := mazzo_biosfera()
	var fasce := striscia()
	var n := 0
	for e in s.esagoni:
		if e.get("off", false) or e.b != "mare":
			continue
		if _idx.get(Vector2i(int(e.q), int(e.r)), -1) != int(e.id):
			continue
		if e.get("d", "") != "":
			_togli_disco_esagono(int(e.id), e.d)
			n += 1
		if cl == "freddo":
			var col: String = fasce[latitudine(int(e.r))]
			if _prendi_disco(col, "O" if col == "G" else _medea_seme_prendi()):
				e.d = col
	if cl == "freddo":
		_scrivi("  Diluvio con clima troppo freddo: i mari diventano terra (foreste o ghiaccio).")
	else:
		_scrivi("  Diluvio: il mare sale e libera i dischi sui mari (%d)." % n)

func _cratere(cr: String) -> void:
	var dado := rng.randi_range(1, 6)
	s.dadi = [dado]
	for e in s.esagoni:
		if e.cr == cr and not e.get("off", false) and int(e.n) == dado:
			if e.get("d", "") == "B":
				_scrivi("  Cratere su %s %d (dado %d): c'è già una montagna." % [cr, dado, dado])
				return
			if _prendi_disco("B", "A"):
				_posa_disco(int(e.id), "B")
				_scrivi("  Cratere su %s %d (dado %d): nasce una montagna." % [cr, dado, dado])
			return

func _deriva(cr: String, n: int) -> void:
	var c: Dictionary = s.cratoni[cr]
	if not c.dado:
		_scrivi("  Deriva di %s annullata: il cratone non ha il dado della latitudine." % cr)
		return
	var nuovo := clampi(int(c.r) + n, 1, 6)
	var d := nuovo - int(c.r)
	if d == 0:
		_scrivi("  Deriva di %s: non può andare oltre." % cr)
		return
	for x in s.terre[_terra_di(cr)]:
		s.cratoni[x].r = int(s.cratoni[x].r) + d
	_ricalcola_mappa()
	_scrivi("  Deriva: %s si sposta di %d latitudin%s verso %s (ora %d)." % [cr, absi(d), "e" if absi(d) == 1 else "i", "nord" if d < 0 else "sud", nuovo])

func _collisione(cr: String, dir: String) -> void:
	var c: Dictionary = s.cratoni[cr]
	if not c.dado:
		_scrivi("  Collisione di %s annullata: il cratone non ha il dado della latitudine." % cr)
		return
	var n: int = s.terre.size()
	if n < 2:
		return
	var im := _terra_di(cr)
	var mov: Array = s.terre[im]
	var righe := _righe_terra(mov)
	var dx := 1 if dir == "E" else -1
	var it := -1
	for k in range(1, n):
		var j := posmod(im + dx * k, n)
		var rr := _righe_terra(s.terre[j])
		for r in righe:
			if rr.has(r):
				it = j
				break
		if it >= 0:
			break
	if it < 0:
		var j2 := posmod(im + dx, n)
		var tmp = s.terre[im]
		s.terre[im] = s.terre[j2]
		s.terre[j2] = tmp
		_ricalcola_mappa()
		_scrivi("  %s scivola accanto a %s verso %s senza scontrarsi." % [cr, ", ".join(s.terre[im]), "est" if dx > 0 else "ovest"])
		return
	var bers: Array = s.terre[it]
	var cb := _celle_terra(bers, 0)
	# parte lontano dal bersaglio e avanza finché tocca una costa nella stessa riga
	var mn := 999
	var mx := -999
	for v in cb:
		mn = mini(mn, v.x)
		mx = maxi(mx, v.x)
	var cm0 := _celle_terra(mov, 0)
	var mmn := 999
	var mmx := -999
	for v in cm0:
		mmn = mini(mmn, v.x)
		mmx = maxi(mmx, v.x)
	var dq: int = (mn - 12 - mmx) if dx > 0 else (mx + 12 - mmn)
	for passo in 80:
		var cm := _celle_terra(mov, dq + dx)
		var sovr := false
		for v in cm:
			if cb.has(v):
				sovr = true
		if sovr:
			break
		dq += dx
		var tocca := false
		for v in cm:
			if cb.has(Vector2i(v.x + dx, v.y)):
				tocca = true
		if tocca:
			break
	# applica lo spostamento
	for x in mov:
		s.cratoni[x].q = int(s.cratoni[x].q) + dq
	for e in s.esagoni:
		if mov.has(e.cr):
			e.q = int(e.q) + dq
	var terra_m := _celle_terra(mov, 0)
	var terra_b := _celle_terra(bers, 0)
	# scaffali al largo coperti: dischi liberati, nuotatori tornano fra i non nati (D3d)
	for e in s.esagoni:
		if not e.get("off", false):
			continue
		var pv := Vector2i(int(e.q), int(e.r))
		if (mov.has(e.cr) and terra_b.has(pv)) or (bers.has(e.cr) and terra_m.has(pv)):
			var d: String = e.get("d", "")
			if d.begins_with("B"):
				_togli_disco_esagono(int(e.id), "B")
			for ruolo in ["E", "C"]:
				for cc in e[ruolo].duplicate():
					e[ruolo].erase(cc)
			_scrivi("  Lo scaffale al largo di %s finisce sotto la collisione." % e.cr)
	# orogenesi: montagne sulla terra colpita accanto a quella che arriva (D3c)
	var monti := 0
	for v in terra_b:
		var ib: int = terra_b[v]
		for d in VICINI:
			if terra_m.has(v + d):
				if s.esagoni[ib].get("d", "") != "B" and _prendi_disco("B", "A"):
					_posa_disco(ib, "B")
					monti += 1
				break
	for x in bers:
		s.cratoni[x].dado = false
	var nuovo := []
	if dx > 0:
		nuovo = mov + bers
	else:
		nuovo = bers + mov
	s.terre[it] = nuovo
	s.terre.erase(mov)
	_ricalcola_mappa()
	_scrivi("  Collisione: %s si scontra con %s; nasc%s %d montagn%s." % [cr, ", ".join(bers), "e" if monti == 1 else "ono", monti, "a" if monti == 1 else "e"])

func _rift() -> void:
	for k in range(s.terre.size() - 1, -1, -1):
		var g: Array = s.terre[k]
		if g.size() < 3:
			continue
		var ord := g.duplicate()
		ord.sort_custom(func(a, b): return int(s.cratoni[a].q) + int(s.cratoni[a].r) * 0.5 < int(s.cratoni[b].q) + int(s.cratoni[b].r) * 0.5)
		s.terre.remove_at(k)
		for j in ord.size():
			var c: Dictionary = s.cratoni[ord[j]]
			c.dado = true
			c.r = clampi(int(c.r), 1, 6)
			s.terre.insert(k + j, [ord[j]])
		_scrivi("  Rottura della Pangea: %s si separano." % ", ".join(ord))
		_ricalcola_mappa()
		return
	_scrivi("  Rottura della Pangea: non c'è nessun supercontinente da rompere.")

## Spostamento di un disco (D10): eventuale «grilletto facile» e scelte di Medea.
func _t_sposta(t: Dictionary) -> bool:
	var p: Dictionary = t.p
	var m := int(s.get("medea", -1))
	if int(p.get("gun", 0)) and not t.has("gun"):
		var buono := _valore_gun(p)
		if _medea_umana():
			s.rich = {"g": m, "tipo": "medea_gun", "testo": "Medea: grilletto facile! Sposti tutti i dischi %s %s %s invece di uno solo?" % [NOME_DISCHI[p.c], DA_RISERVA[p.da], A_RISERVA[p.a]],
				"opz": [{"k": "si", "t": "Sì, tutti i dischi"}, {"k": "no", "t": "No, uno solo"}]}
			return false
		t.gun = m >= 0 and buono >= 1.0
	var tutti: bool = t.get("gun", false)
	if tutti and not t.has("ceduta"):
		t.ceduta = true
		_scrivi("  Medea preme il grilletto: si spostano tutti i dischi %s %s %s." % [NOME_DISCHI[p.c], DA_RISERVA[p.da], A_RISERVA[p.a]])
		if _verde_in_gioco() and s.giocatori.size() > 1:
			_dopo({"t": "cedi_medea"})
	if not tutti and _medea_umana():
		# Medea umana sceglie da dove e dove (superpotere della biosfera, D12) e nuvole o atmosfera (D13)
		if p.da in ["C", "M"] and not t.has("da_i"):
			var src := sorgenti_togli(p.c, p.da)
			if src.size() > 1:
				s.rich = {"g": m, "tipo": "medea_da", "testo": "Medea: da quale esagono togli il disco %s?" % NOME_DISCO[p.c], "opz": _opz_esagoni(src)}
				return false
		if p.a in ["C", "M"] and not t.has("a_i"):
			var dst := bersagli_posa(p.c, p.a, int(p.get("ombra", 0)) == 1)
			if dst.size() > 1:
				s.rich = {"g": m, "tipo": "medea_a", "testo": "Medea: su quale esagono metti il disco %s?" % NOME_DISCO[p.c], "opz": _opz_esagoni(dst)}
				return false
		if p.a == "S" and not t.has("seme"):
			s.rich = {"g": m, "tipo": "medea_seme", "testo": "Medea: il disco bianco va nelle nuvole o nell'atmosfera?",
				"opz": [{"k": "N", "t": "Nelle nuvole (più albedo e cuori per il Verde)"}, {"k": "A", "t": "Nell'atmosfera (più caldo)"}]}
			return false
	var n := 0
	var giri := 0
	var dove := []
	while giri < 30:
		giri += 1
		var r := _sposta_uno(p, tutti, t)
		if r == -2:
			break
		n += 1
		if r >= 0:
			dove.append(nome_esagono(r))
		if not tutti:
			break
	var arrivo: String = A_RISERVA[p.a]
	if not dove.is_empty():
		arrivo = "su " + ", ".join(dove)
	if n == 0:
		_scrivi("  Nessun disco %s da spostare %s %s." % [NOME_DISCO[p.c], DA_RISERVA[p.da], A_RISERVA[p.a]])
	elif not tutti:
		_scrivi("  Un disco %s passa %s %s." % [NOME_DISCO[p.c], DA_RISERVA[p.da], arrivo])
	else:
		_scrivi("    %d dischi spostati%s." % [n, "" if dove.is_empty() else " (" + ", ".join(dove) + ")"])
	return true

func _verde_in_gioco() -> bool:
	for q in s.giocatori:
		if q.col == "G":
			return true
	return false

func _valore_gun(p: Dictionary) -> float:
	var v := 0.0
	if p.da in ["C", "M"]:
		for i in sorgenti_togli(p.c, p.da):
			v += _valore_medea(i, "togli", p.c)
	if p.a in ["C", "M"] and p.c != "G":
		for i in bersagli_posa(p.c, p.a, int(p.get("ombra", 0)) == 1):
			v += maxf(0.0, _valore_medea(i, "posa", p.c))
	return v

## Sposta un disco: restituisce l'esagono d'arrivo, -1 se va in una riserva, -2 se non si può spostare.
func _opz_esagoni(lista: Array) -> Array:
	var o := []
	for i in lista:
		var e: Dictionary = s.esagoni[i]
		var chi := []
		for c in e.E + e.C:
			chi.append("%s %s" % [NOME_FORMA[c.f], nome(int(c.g))])
		o.append({"k": "esagono", "e": i, "t": "%s (%s)%s" % [nome_esagono(i), BIOMA[bioma(e)], "" if chi.is_empty() else ": " + ", ".join(chi)]})
	return o

func _sposta_uno(p: Dictionary, gun: bool, scelte := {}) -> int:
	var col: String = p.c
	var ombra := int(p.get("ombra", 0)) == 1
	var dest := []
	if p.a in ["C", "M"]:
		dest = bersagli_posa(col, p.a, ombra)
		if dest.is_empty():
			return -2
	# prende il disco
	if p.da in ["C", "M"]:
		var src := sorgenti_togli(col, p.da)
		if src.is_empty():
			if gun or not _prendi_disco(col, "A" if col != "G" else "O", false):
				return -2
		else:
			var i: int = int(scelte.get("da_i", -1))
			if not src.has(i):
				i = _medea_migliore(src, "togli", col)
			_togli_disco_esagono(i, col, false)
	elif not _prendi_disco(col, p.da, gun):
		return -2
	# lo mette
	if p.a in ["C", "M"]:
		var j: int = int(scelte.get("a_i", -1))
		if not dest.has(j):
			j = _medea_migliore(dest, "posa", col)
		_posa_disco(j, col)
		return j
	elif p.a == "S":
		_libera_disco(col, str(scelte.get("seme", "")))
	else:
		_metti_in_riserva(col, p.a)
	return -1

func _metti_in_riserva(col: String, r: String) -> void:
	match r:
		"O":
			if col == "G":
				_libera_disco("G")
			else:
				_libera_disco(col, "A")
		"N":
			if col == "W" and int(s.serb.N) < 12:
				s.serb.N = int(s.serb.N) + 1
			else:
				_libera_disco(col, "A")
		"A":
			if s.serb.A.size() < 13:
				s.serb.A.append(col)
			else:
				_libera_disco(col, "N")

func _t_cedi_medea(t: Dictionary) -> bool:
	var m := int(s.medea)
	var o := []
	for g in s.giocatori.size():
		if g != m:
			o.append({"k": "a", "g": g, "t": "Dai Medea a %s" % nome(g)})
	if o.is_empty():
		return true
	if _medea_umana():
		s.rich = {"g": m, "tipo": "cedi_medea", "testo": "Rimbalzo: Medea ha sparato e deve cedere la carta a un altro giocatore.", "opz": o}
		return false
	# l'IA la dà al giocatore che ha meno popolazione
	var best: Dictionary = o[0]
	for x in o:
		if popolazione(int(x.g)) < popolazione(int(best.g)):
			best = x
	_r_cedi_medea(t, best)
	return true

func _r_cedi_medea(_t: Dictionary, o: Dictionary) -> void:
	s.medea = int(o.g)
	_scrivi("  La carta di Medea passa a %s." % nome(int(o.g)))

func _t_fine_eventi(_t: Dictionary) -> bool:
	if s.serb.A.size() >= 13 and not s.get("galoppante", false):
		s.galoppante = true
		_scrivi("  L'atmosfera è piena: SERRA GALOPPANTE! La partita finisce alla fine di questo turno; il Verde ha 5 azioni.")
	_scrivi("  Clima: %s; ossigeno %d%%, albedo %s, %d dischi nell'atmosfera." % [NOME_CLIMA[clima()], ossigeno_perc(), albedo(), s.serb.A.size()])
	return true

# ---------------------------------------------------------------- taglia
func opzioni_taglia(t: Dictionary) -> Array:
	var sp = specie(int(t.g), t.f)
	var o := []
	if sp == null:
		return o
	var tg := taglia(sp)
	o.append({"k": "resta", "t": "Resta di taglia %d" % tg, "n": tg})
	if tg < 6:
		o.append({"k": "cresci", "t": "Cresce a taglia %d%s" % [tg + 1, _nota_taglia(int(t.g), sp, tg + 1)], "n": tg + 1})
	if tg > 1:
		o.append({"k": "cala", "t": "Cala a taglia %d%s" % [tg - 1, _nota_taglia(int(t.g), sp, tg - 1)], "n": tg - 1})
	return o

func _nota_taglia(g: int, sp: Dictionary, n: int) -> String:
	var perse := 0
	for m in sp.mut:
		if m.p and int(orient(m).max) < n:
			perse += 1
	var t := ""
	if perse > 0:
		t += " (perde %d mutazion%s)" % [perse, "e" if perse == 1 else "i"]
	if max_genotipo(sp) < n:
		t += " (supera il genotipo: %s)" % ("diventa un kiwi" if specie(g, "arch") == null and sp.f != "arch" else "si estingue")
	return t

func _t_taglia(t: Dictionary) -> bool:
	var o := opzioni_taglia(t)
	if o.size() <= 1:
		return true
	s.rich = {"g": t.g, "tipo": "taglia", "testo": "Taglia %s: ora %d. Cresce, cala o resta?" % [DEI[t.f], taglia(specie(int(t.g), t.f))], "opz": o, "f": t.f}
	return false

func _r_taglia(t: Dictionary, o: Dictionary) -> void:
	if o.k != "resta":
		_cambia_taglia(int(t.g), t.f, int(o.n))
	t.fatto = true

func _cambia_taglia(g: int, f: String, n: int) -> void:
	var sp: Dictionary = specie(g, f)
	sp.taglia = n
	_scrivi("  %s passano a taglia %d." % [ART_PL_M[f], n])
	for m in sp.mut.duplicate():
		if m.p and int(orient(m).max) < n:
			if sp.pers.has(m.u):
				m.piu = []
				m.erase("mostro")
				_scrivi("    «%s» supera la taglia massima: perde gli organi ma resta nella personalità." % nome_mut(m))
			else:
				_scarta_mut(g, sp, m)
				_scrivi("    «%s» supera la taglia massima e viene scartata." % nome_mut(m))
	if max_genotipo(sp) < n:
		_kiwi_o_estinzione(g, f)
	controlla_tutto()
	_estinzioni()

## Regola del kiwi (E6b): il genotipo troppo grande diventa archetipo se l'archetipo è estinto.
func _kiwi_o_estinzione(g: int, f: String) -> void:
	var p: Dictionary = s.giocatori[g]
	var sp: Dictionary = p.specie[f]
	if f == "arch":
		return
	if p.specie.has("arch") or conta_mappa(g, "arch") > 0:
		_scrivi("    Il genotipo non regge la nuova taglia: %s si estinguono." % ART_PL[f])
		estingui(g, f)
		return
	var od: Dictionary = MUT[int(sp.gen.c)][sp.gen.o]
	if int(od.fossile):
		p.archivio.append("m%d%s" % [int(sp.gen.c), sp.gen.o])
	s.scarti[MUT[int(sp.gen.c)].mazzo].append(int(sp.gen.c))
	sp.gen = "arch"
	sp.f = "arch"
	p.specie.erase(f)
	p.specie["arch"] = sp
	p.archivio.erase("arch")
	for e in s.esagoni:
		for ruolo in ["E", "C"]:
			for c in e[ruolo]:
				if int(c.g) == g and c.f == f:
					c.f = "arch"
	for q in s.giocatori:
		for k in q.specie:
			for m in q.specie[k].mut:
				for x in m.get("osp", []):
					if int(x.g) == g and x.f == f:
						x.f = "arch"
	_scrivi("    Regola del kiwi: %s diventano Archetipi." % ART_PL[f])

# ================================================================ scelte
## Applica la scelta k (indice fra s.rich.opz) del giocatore g. Restituisce false se non è il suo turno.
func scegli(g: int, k: int) -> bool:
	if s.rich.is_empty() or int(s.rich.g) != g:
		return false
	var o: Array = s.rich.opz
	if k < 0 or k >= o.size():
		return false
	var scelta: Dictionary = o[k]
	var tipo: String = s.rich.tipo
	var t: Dictionary = s.coda[0]
	s.rich = {}
	match tipo:
		"azione":
			_r_azione(t, scelta)
		"atrofia":
			_applica_atrofia(t, scelta)
			if int(t.n) <= 0:
				s.coda.erase(t)
				_estinzioni()
		"malattia":
			_applica_malattia(t, scelta)
			if int(t.n) <= 0:
				s.coda.erase(t)
				_estinzioni()
		"neotenia":
			_r_neotenia(t, scelta)
			s.coda.erase(t)
		"madre":
			_r_madre(t, scelta)
			s.coda.erase(t)
		"ospite":
			_r_ospite(t, scelta)
			s.coda.erase(t)
		"strumento":
			_r_strumento(t, scelta)
			s.coda.erase(t)
		"resuscita":
			_r_resuscita(t, scelta)
			s.coda.erase(t)
		"disperdi":
			_r_disperdi(t, scelta)
		"endotermo":
			_r_endotermo(t, scelta)
		"taglia":
			_r_taglia(t, scelta)
			s.coda.erase(t)
		"medea_gun":
			t.gun = scelta.k == "si"
		"medea_da":
			t.da_i = int(scelta.e)
		"medea_a":
			t.a_i = int(scelta.e)
		"medea_seme":
			t.seme = scelta.k
		"cedi_medea":
			_r_cedi_medea(t, scelta)
			s.coda.erase(t)
	avanza()
	return true

func chi_sceglie() -> int:
	if s.rich.is_empty():
		return -1
	return int(s.rich.g)

# ================================================================ descrizioni per l'interfaccia
## Spiega in parole gli eventi di una carta (ET o biosfera) del gioco Achterbahn.
static func descrivi_passi(passi: Array) -> Array:
	var a := []
	for p in passi:
		match p.t:
			"gruppo":
				var cond: String = {"P": "se ci sono precipitazioni (almeno 4 dischi nelle nuvole)", "N": "se il cielo è coperto (almeno 8 dischi nelle nuvole)", "M": "se ci sono microbi (più di 6 dischi nell'ossigeno)", "F": "se ci sono incendi (6 dischi o meno nell'ossigeno)"}[p.cond]
				var dentro := descrivi_passi(p.passi)
				a.append("Solo %s: %s" % [cond, "; ".join(dentro.map(func(x): return x[0].to_lower() + x.substr(1).trim_suffix(".")))] + ".")
			"mutageno":
				a.append("Mutageno: si scartano le 8 carte esposte e ogni specie scende al limite di organi dei cuori.")
			"rad":
				a.append("Radiazione %s: ogni specie perde un organo extra %s." % ["metabolica" if p.col == "RY" else "darwiniana", "rosso o giallo" if p.col == "RY" else "verde o blu"])
			"epidemia":
				a.append("Epidemia: la specie più numerosa perde metà dei creeple.")
			"vento":
				a.append("Vento: in questo turno si va in zattera a est e a ovest in tutte le latitudini.")
			"climax":
				a.append("Climax alle latitudini %s: le erbe libere diventano foreste (latitudini umide) o ghiaccio (aride)." % ", ".join(p.lat.map(func(x): return str(int(x)))))
			"diluvio":
				a.append("Diluvio: se fa caldo o è Riccioli d'oro si liberano i dischi sui mari; se fa troppo freddo i mari diventano foreste o ghiaccio.")
			"collisione":
				a.append("Collisione o deriva verso %s di %s (solo se ha il dado della latitudine)." % ["est" if p.dir == "E" else "ovest", p.cr])
			"rift":
				a.append("Rottura della Pangea: un supercontinente di 3 o più cratoni si separa.")
			"sposta":
				var t := "Un disco %s passa %s %s" % [NOME_DISCO[p.c], DA_RISERVA[p.da], A_RISERVA[p.a]]
				if int(p.get("gun", 0)):
					t += " (grilletto facile: Medea può spostarli tutti)"
				if int(p.get("ombra", 0)):
					t += ", in un'ombra pluviometrica"
				a.append(t + ".")
	return a

static func descrivi_alto(alto: String) -> String:
	match alto:
		"stabile":
			return "Biosfera stabile: niente carta biosfera."
		"cratere":
			return "Cratere sul cratone della carta biosfera: col dado nasce una montagna."
		"N1":
			return "Deriva: il cratone della carta biosfera sale di una latitudine verso nord."
		"S1":
			return "Deriva: il cratone della carta biosfera scende di una latitudine verso sud."
		"S2":
			return "Deriva: il cratone della carta biosfera scende di due latitudini verso sud."
	return ""
