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
const BIOMA := {"mare": "Mare", "erba": "Erbe", "palude": "Palude", "alto": "Altopiano", "bacino": "Bacino", "largo": "Piattaforma"}
const COSTO := {
	"mare": {"arch": 2, "burrower": 2, "armored": 2, "swimmer": 1, "flyer": 1},
	"erba": {"arch": 1, "burrower": 1, "armored": 1, "swimmer": 2, "flyer": 1},
	"palude": {"arch": 1, "burrower": 1, "armored": 1, "swimmer": 1, "flyer": 1},
	"foresta": {"arch": 1, "burrower": 1, "armored": 1, "swimmer": 2, "flyer": 1},
	"monte": {"arch": 2, "burrower": 2, "armored": 2, "swimmer": 2, "flyer": 1},
	"ghiaccio": {"arch": 2, "burrower": 2, "armored": 2, "swimmer": 2, "flyer": 1},
	"fioritura": {"arch": 99, "burrower": 99, "armored": 99, "swimmer": 1, "flyer": 99},
	"terra": {"arch": 1, "burrower": 1, "armored": 1, "swimmer": 2, "flyer": 1},
	"acqua": {"arch": 2, "burrower": 2, "armored": 2, "swimmer": 1, "flyer": 1},
	"largo_p": {"arch": 99, "burrower": 99, "armored": 99, "swimmer": 1, "flyer": 99},
	"largo": {"arch": 99, "burrower": 99, "armored": 99, "swimmer": 99, "flyer": 99}}
const ABITA := {
	"mare": ["swimmer"],
	"erba": ["arch", "burrower", "armored", "flyer"],
	"palude": ["arch", "burrower", "armored", "swimmer", "flyer"],
	"foresta": ["arch", "burrower", "armored", "flyer"],
	"monte": [], "ghiaccio": [], "fioritura": ["swimmer"], "largo": [],
	"terra": ["arch", "burrower", "armored", "flyer"], "acqua": ["swimmer"], "largo_p": ["swimmer"]}
const ZATTERA := {"arch": 3, "burrower": 3, "armored": 3, "swimmer": 1, "flyer": 1}
const CORR_PIANTA := {"arch": "R", "swimmer": "Y", "burrower": "R", "armored": "Y"}
const NOME_PIANTA := {"arch": "Pianta di palude", "swimmer": "Alga", "burrower": "Tubero", "armored": "Cactus"}
const CRATONI_PIANETA := {"marte": ["Tharsis", "Arabia"], "venere": ["Aphrodite", "Ishtar"]}
const MAPPA_CRATONI := {"marte": {"Gondwana": "Tharsis", "Laurentia": "Arabia"}, "venere": {"Baltica": "Aphrodite", "Siberia": "Ishtar"}}
const CORRIDORE := {"terra": "Y", "acqua": "Y", "largo_p": "Y", "mare": "Y", "erba": "Y", "palude": "R", "foresta": "R", "monte": "Y", "ghiaccio": "Y", "fioritura": "Y", "largo": "Y"}
const NOME_BIOMA := {"terra": "Terraferma", "acqua": "Mare", "largo_p": "Piattaforma al largo", "mare": "Mare", "erba": "Erbe", "palude": "Palude", "foresta": "Foresta", "monte": "Montagna", "ghiaccio": "Ghiaccio", "fioritura": "Fioritura al largo", "largo": "Piattaforma al largo"}
const NOME_DISCO := {"V": "verde", "N": "nero", "B": "bianco"}
const CIRC := 24              # circonferenza del globo (in esagoni) nel gioco Achterbahn sulla Terra
const RUOLI := ["P", "E", "C"] # piante (solo su Marte e Venere), erbivori, carnivori
const NOME_RIS := {"ox": "Ossigeno", "nub": "Nuvole", "atm": "Atmosfera", "mappa": "terraferma", "costa": "piattaforme al largo", "semi": "nuvole o atmosfera"}
const COSTI_ESPOSTE := [0, 2, 4, 6, 8]
const STRUMENTO_FORMA := {"Pietra": "armored", "Campana": "swimmer", "Rete": "flyer", "Bastone": "burrower"}
const NOME_STRUMENTO := {"Pietra": "Pietra", "Campana": "Campana subacquea", "Rete": "Rete", "Bastone": "Bastone"}
const ERE := 2
const AZIONI := 2
const VICINI := [Vector2i(1, 0), Vector2i(1, -1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(-1, 1), Vector2i(0, 1)]

var s := {}
var rng := RandomNumberGenerator.new()
var _idx := {}                # Vector2i(x2, r) -> indice esagono di terraferma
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
		"azioni": 0, "attivo": -1, "storia": [], "gioco": str(cfg.get("gioco", "dente")),
		"lunga": bool(cfg.get("lunga", false)), "campagna": bool(cfg.get("campagna", false))}
	var cols := []
	for g in cfg.giocatori:
		cols.append(g.col)
	for g in cfg.giocatori:
		var p := {"col": g.col, "nome": g.get("nome", NOME_COLORE[g.col]), "ia": bool(g.get("ia", false)),
			"liv": int(g.get("liv", 2)), "skel": SCHELETRO[g.col], "specie": {}, "fossili": 0,
			"archivio": [], "lazzaro": false, "genesi": g.get("genesi", {})}
		s.giocatori.append(p)
	if pianeta():
		_prepara_pianeta()
	elif ach():
		_prepara_achterbahn()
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
		if pianeta():
			break
		var p: Dictionary = s.giocatori[i]
		p.specie["arch"] = _nuova_specie("arch", "arch")
		var cr: String = CRATONE_DI[p.col]
		var part := int(DATI.cratoni[cr].partenza)
		for e in s.esagoni:
			if e.cr == cr and int(e.k) == part and not e.has("off"):
				e.E.append({"g": i, "f": "arch", "p": false})
	if pianeta():
		_giocatori_pianeta()
	if s.campagna:
		_campagna()
	if pianeta():
		pass
	elif ach():
		var mi := 0
		for i in s.giocatori.size():
			if int(s.giocatori[i].skel) < int(s.giocatori[mi].skel):
				mi = i
		s.medea = mi
		_scrivi("Gioco Achterbahn: clima Eden, cratoni all'equatore. %s ha la carta Medea." % nome(mi))
	if not pianeta():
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
				"b": dc.biomi[k], "P": [], "E": [], "C": []})
	_indicizza()

func _indicizza() -> void:
	_idx.clear()
	for e in s.esagoni:
		if not e.has("off"):
			_idx[_chiave(int(e.q), int(e.r))] = int(e.id)

## Chiave di posizione: colonna doppia (2q+r) e riga; nel gioco Achterbahn il globo si richiude.
func _chiave(q: int, r: int) -> Vector2i:
	var x2 := 2 * q + r
	if ach():
		x2 = posmod(x2, 2 * circ())
	return Vector2i(x2, r)

func ach() -> bool:
	return s.get("gioco", "dente") != "dente"

## Marte o Venere (parte K e L del regolamento).
func pianeta() -> bool:
	return s.get("gioco", "dente") in ["marte", "venere"]

func circ() -> int:
	return 16 if pianeta() else CIRC

func _nuova_specie(f: String, gen) -> Dictionary:
	return {"f": f, "gen": gen, "bas": [], "mut": [], "pers": [], "neo": 0, "spesa": 0, "lim": 0, "emo0": {}, "str": [], "taglia": 1}

func _nuova_era_mazzo() -> void:
	var tutte := []
	for e in DATI.eventi:
		tutte.append(e.id)
	_mescola(tutte)
	s.et_mazzo = tutte.slice(0, 5)
	# era III (partita lunga, A6a): la cometa di Chicxulub è fra le carte
	if int(s.era) >= 3:
		var cx := 0
		for e in DATI.eventi:
			if int(e.chicxulub):
				cx = int(e.id)
		if cx > 0 and not s.et_mazzo.has(cx):
			s.et_mazzo[rng.randi_range(0, 4)] = cx

func ere() -> int:
	return 3 if pianeta() or s.get("lunga", false) else ERE

# ================================================================ campagna della trilogia Bios (C2, C3)
## Macroorganismi di Bios: Genesis: colore del phylum e se è marino.
const MACRO := {
	"muschi": ["G", false, "Muschi"], "funghi": ["G", false, "Funghi"], "dickinsonia": ["G", true, "Dickinsonia"], "alghe": ["G", true, "Alghe"],
	"lumache": ["O", false, "Lumache"], "lombrichi": ["O", false, "Lombrichi"], "brachiopodi": ["O", true, "Brachiopodi"], "platelminti": ["O", true, "Platelminti"],
	"euripteridi": ["B", false, "Euripteridi"], "insetti": ["B", false, "Insetti"], "trilobiti": ["B", true, "Trilobiti"], "chetognati": ["B", true, "Chetognati"],
	"anfibi": ["W", false, "Anfibi"], "stelle": ["W", true, "Stelle marine"], "onicofori": ["O", false, "Onicofori"], "opabinia": ["O", true, "Opabinia"],
}

## Applica il risultato di Bios: Genesis a ogni giocatore: organi basali, mutazioni dei bionti, archetipo marino, endosimbionti.
func _campagna() -> void:
	var solo: bool = s.gioco == "marte"
	for i in s.giocatori.size():
		var p: Dictionary = s.giocatori[i]
		var ge: Dictionary = p.get("genesi", {})
		if solo:
			_campagna_solo(i, ge)
			continue
		if ge.is_empty() or str(ge.get("macro", "")) == "":
			# C2j: senza macroorganismo, al primo turno solo carte a costo zero
			p.solo_zero = true
			continue
		var marino := bool(MACRO[ge.macro][1])
		var sp: Dictionary = p.specie["arch"]
		var org: Dictionary = ge.get("organi", {})
		if marino:
			# C2g: un solo organo iniziale e il nuotatore al posto della cupola, in un mare del suo cratone
			var best := ""
			for c in ["R", "Y", "G", "B"]:
				if int(org.get(c, 0)) > 0 and (best == "" or int(org.get(c, 0)) > int(org.get(best, 0))):
					best = c
			if best != "":
				sp.bas.append(best)
			_marino(i)
		else:
			for c in ["R", "Y", "G", "B"]:
				var n := int(org.get(c, 0))
				if (ge.get("bianchi", []) as Array).has(c) and n >= 2:
					n -= 2
					sp.bas.append("W")
				for k in n:
					sp.bas.append(c)
		# C2f: una mutazione non promossa per ogni bionte, con un organo extra
		var bio_n: Dictionary = ge.get("bionti", {})
		for c in ["R", "Y", "G", "B"]:
			for k in int(bio_n.get(c, 0)):
				_dote_mutazione(sp, c)
		p.archivio.append("genesi")
		p.genesi_punti = int(ge.get("punti", 0))
		_scrivi("Campagna: %s arriva da Bios: Genesis con %s (%d punti)." % [nome(i), MACRO[ge.macro][2], int(p.genesi_punti)])
	# C2k: endosimbionti, l'ospite dà un suo creeple al genotipo dell'endosimbionte
	for i in s.giocatori.size():
		var ge2: Dictionary = s.giocatori[i].get("genesi", {})
		for col in ge2.get("endo", []):
			for j in s.giocatori.size():
				if j != i and s.giocatori[j].col == col and s.giocatori[j].specie.has("arch"):
					var fo := "swimmer" if s.giocatori[i].specie.has("swimmer") else "arch"
					var spj: Dictionary = s.giocatori[j].specie["arch"]
					if not spj.has("osp"):
						spj.osp = []
					spj.osp.append({"g": i, "f": fo})
					_scrivi("  Endosimbionte: un creeple di %s vive sul genotipo di %s." % [nome(i), nome(j)])

func _dote_mutazione(sp: Dictionary, col: String) -> void:
	var mz := "ry" if col in ["R", "Y"] else "bg"
	for k in range(s.mazzo[mz].size() - 1, -1, -1):
		var id := int(s.mazzo[mz][k])
		if MUT[id].col == col:
			s.mazzo[mz].remove_at(k)
			var piu: String = MUT[id].piu
			sp.mut.append({"u": _uid(), "c": id, "p": false, "o": "", "piu": [piu[0] if piu != "" else col], "osp": []})
			return

## L'archetipo marino: specie di nuotatori con il genotipo dell'archetipo (lato marino), in un mare del cratone.
func _marino(i: int) -> void:
	var p: Dictionary = s.giocatori[i]
	var sp: Dictionary = p.specie["arch"]
	p.specie.erase("arch")
	sp.f = "swimmer"
	sp.gen = "marino"
	p.specie["swimmer"] = sp
	var cr: String = CRATONE_DI[p.col]
	var mare := -1
	for e in s.esagoni:
		if not e.has("off") and e.cr == cr and e.b == "mare":
			mare = int(e.id)
			break
	for e in s.esagoni:
		for c in e.E.duplicate():
			if int(c.g) == i:
				e.E.erase(c)
	if mare >= 0:
		s.esagoni[mare].E.append({"g": i, "f": "swimmer", "p": false})

## Campagna in solitario (C3): vittoria o sconfitta in Bios: Genesis.
func _campagna_solo(i: int, ge: Dictionary) -> void:
	var p: Dictionary = s.giocatori[i]
	if ge.is_empty():
		return
	if not bool(ge.get("vinto", false)):
		# C3b: si parte normalmente, ma il primo turno ha un evento
		if p.col != "G":
			s.ordoviciano_evento = true
			_scrivi("Campagna: Genesis persa, l'Ordoviciano non è noioso: al primo turno si gira un evento.")
		return
	var macro := str(ge.get("macro", ""))
	if macro == "" or p.col == "G":
		return
	if MACRO[macro][0] == "G":
		# C3a: vittoria come pianta, la pianta la giochi tu (K0e)
		var gv := verde()
		if gv >= 0:
			s.giocatori[gv].auto = false
			s.giocatori[gv].ia = false
		_scrivi("Campagna: Genesis vinta come pianta, giochi anche la pianta.")
	elif not bool(MACRO[macro][1]):
		# vittoria da terrestre: le mutazioni dei bionti arriveranno con la resurrezione, senza organi basali
		p.dote = ge.get("bionti", {})
		_scrivi("Campagna: Genesis vinta da terrestre, l'archetipo risorgerà con le mutazioni dei bionti.")
	else:
		_scrivi("Campagna: Genesis vinta da marino, l'animale parte come archetipo di terra.")

## Giocatori che contano nella classifica (sui pianeti con più animali la pianta è automatica e non gareggia).
func in_gara(g: int) -> bool:
	return not s.giocatori[g].get("fuori", false)

func verde() -> int:
	for i in s.giocatori.size():
		if s.giocatori[i].col == "G":
			return i
	return -1

func carica_stato(d: Dictionary) -> void:
	carica()
	s = intero(d)
	for e in s.esagoni:
		if not e.has("P"):
			e.P = []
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
	return _idx.get(_chiave(q, r), -1)

## Esagoni di terraferma confinanti (le piattaforme al largo non contano).
func vicini(i: int) -> Array:
	var e: Dictionary = s.esagoni[i]
	var v := []
	if e.has("off"):
		return v
	for d in VICINI:
		var j := esagono(int(e.q) + d.x, int(e.r) + d.y)
		if j >= 0:
			v.append(j)
	return v

## Passi di movimento a piedi: i vicini, più le piattaforme al largo collegate (F3b).
func passi_da(i: int) -> Array:
	var e: Dictionary = s.esagoni[i]
	if not ach():
		return vicini(i)
	if e.has("off"):
		var v := []
		if e.get("cop", false):
			return v
		v.append(int(e.ospite))
		for x in s.esagoni:
			if x.has("off") and x.cr == e.cr and absi(int(x.off) - int(e.off)) == 1 and not x.get("cop", false):
				v.append(int(x.id))
		return v
	var v2 := vicini(i)
	for x in s.esagoni:
		if x.has("off") and int(x.ospite) == i and not x.get("cop", false):
			v2.append(int(x.id))
	return v2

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

## Destinazioni della zattera dall'esagono i (vuoto se non è una costa ventosa).
func zattere(i: int) -> Array:
	if not ach():
		var z := zattera(i)
		return [] if z < 0 else [z]
	var e: Dictionary = s.esagoni[i]
	if e.has("off"):
		return []
	var r := int(e.r)
	var dirs := []
	if s.get("vento", false):
		dirs = [1, -1]
	elif pianeta():
		# K7d: su Marte venti da ovest in tutte le latitudini, su Venere sempre verso ovest
		dirs = [1] if s.gioco == "marte" else [-1]
	else:
		var v = DATI.riserve.venti.get(str(r))
		if v != null:
			dirs = [int(v)]
	var res := []
	for d in dirs:
		var q := int(e.q)
		if esagono(q + d, r) >= 0:
			continue
		for k in range(2, circ() + 1):
			var j := esagono(q + d * k, r)
			if j >= 0:
				if j != i and not res.has(j):
					res.append(j)
				break
	return res

func conta_mappa(g: int, f: String, anche_pericolo := true) -> int:
	var n := 0
	for e in s.esagoni:
		for ruolo in RUOLI:
			for c in e[ruolo]:
				if int(c.g) == g and c.f == f and (anche_pericolo or not c.p):
					n += 1
	return n

func conta_ospitati(g: int, f: String) -> int:
	var n := 0
	for p in s.giocatori:
		for k in p.specie:
			for o in p.specie[k].get("osp", []):
				if int(o.g) == g and o.f == f:
					n += 1
			for m in p.specie[k].mut:
				for o in m.get("osp", []):
					if int(o.g) == g and o.f == f:
						n += 1
	return n

## Non nati di una specie: i 7 creeple di quella forma meno quelli in mappa, appena nati od ospiti altrui.
func non_nati(g: int, f: String) -> int:
	var sp = s.giocatori[g].specie.get(f)
	var neo: int = int(sp.neo) if sp else 0
	var tot := 7
	if pianeta() and s.giocatori[g].col == "G":
		tot = 0 if f == "flyer" else 5
	return maxi(0, tot - conta_mappa(g, f) - conta_ospitati(g, f) - neo)

## Sui pianeti l'ossigeno è fatto dai creeple verdi non nati (K3g, K4).
func _sincronizza_ossigeno() -> void:
	if not pianeta():
		return
	var g := verde()
	var n := 0
	if g >= 0:
		for f in ["arch", "burrower", "swimmer", "armored"]:
			n += non_nati(g, f)
	s.ris.ox = clampi(n, 0, 18)

func popolazione(g: int) -> int:
	var n := 0
	for e in s.esagoni:
		for ruolo in RUOLI:
			for c in e[ruolo]:
				if int(c.g) == g:
					n += 1
	return n + ospiti_di(g)

func ospiti_di(g: int) -> int:
	var n := 0
	for k in s.giocatori[g].specie:
		n += s.giocatori[g].specie[k].get("osp", []).size()
		for m in s.giocatori[g].specie[k].mut:
			n += m.get("osp", []).size()
	return n

func creeple_in_mappa(g: int) -> int:
	var n := 0
	for e in s.esagoni:
		for ruolo in RUOLI:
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

func taglia(sp: Dictionary) -> int:
	return int(sp.get("taglia", 1))

func punti_dispersione(sp: Dictionary) -> int:
	return taglia(sp) + organi(sp, "B")

## Veleno (J3): una carta promossa con la vedova nera, o il genotipo stesso.
func velenosa(sp: Dictionary) -> bool:
	if not ach():
		return false
	if typeof(sp.gen) != TYPE_STRING and int(MUT[int(sp.gen.c)][sp.gen.o].veleno):
		return true
	for m in sp.mut:
		if m.p and int(orient(m).veleno):
			return true
	return false

## Endotermo (I1): almeno un organo bianco, o taglia 6 nel gioco Achterbahn.
func endotermo(sp: Dictionary) -> bool:
	return organi(sp, "W") > 0 or (ach() and taglia(sp) >= 6)

## Taglia massima del genotipo (J1): l'archetipo arriva a 6.
func max_genotipo(sp: Dictionary) -> int:
	if typeof(sp.gen) == TYPE_STRING:
		return 6
	return int(MUT[int(sp.gen.c)][sp.gen.o].max)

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
## Bioma effettivo: il disco sull'esagono prevale sul colore (F3). Al largo: fioritura o niente.
func bio(i: int) -> String:
	var e: Dictionary = s.esagoni[i]
	if pianeta():
		if e.has("off"):
			return "largo_p" if (e.get("d", "").contains("N") and not e.get("cop", false) and not e.get("olimpo", false)) else "largo"
		match e.get("d", ""):
			"B":
				return "acqua"
			"N":
				return "monte"
		return "terra"
	if e.has("off"):
		return "fioritura" if (e.get("d", "") == "NV" and not e.get("cop", false)) else "largo"
	match e.get("d", ""):
		"V":
			return "foresta"
		"N":
			return "monte"
		"B":
			return "ghiaccio"
	return e.b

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
	# preda velenosa (F4b): serve essere velenosi o più grandi
	if sph and spc and velenosa(sph) and not velenosa(spc) and taglia(spc) <= taglia(sph):
		return false
	var forma_ok: bool = c.f == "arch" or c.f == f
	# K2b: chi ha almeno 2 organi verdi mangia i cactus
	if pianeta() and c.f == "armored" and spc and organi(spc, "G") >= 2:
		forma_ok = true
	for t in strc:
		if STRUMENTO_FORMA[t] == c.f:
			forma_ok = true
	if not forma_ok:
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

## Sui pianeti l'erbivoro ha bisogno di una pianta da mangiare (K2, K7).
func puo_erbivoro(i: int, g: int, f: String) -> bool:
	if not abitabile(f, bio(i)):
		return false
	if not pianeta():
		return true
	for c in s.esagoni[i].P:
		if commestibile(g, f, c):
			return true
	return false

## Distanza dall'acqua sui pianeti: 0 nel mare, 1 accanto al mare o a un'alga al largo, 2 un passo più in là.
func dist_acqua(i: int) -> int:
	if bio(i) == "acqua":
		return 0
	var v1 := vicini(i)
	for j in v1:
		if bio(j) == "acqua":
			return 1
	for x in s.esagoni:
		if x.has("off") and int(x.ospite) == i and not x.get("cop", false):
			for c in x.P:
				if not c.p and c.f == "swimmer":
					return 1
	for j in v1:
		for k in vicini(j):
			if bio(k) == "acqua":
				return 2
	return 9

## La pianta aliena di questa forma può vivere qui? (K7b)
func pianta_ok(i: int, f: String) -> bool:
	var b := bio(i)
	match f:
		"swimmer":
			return b == "acqua" or b == "largo_p"
		"arch", "burrower":
			return b == "terra" and dist_acqua(i) == 1
		"armored":
			return b == "terra" and dist_acqua(i) <= 2 and dist_acqua(i) >= 1
	return false

func puo_pianta(i: int, g: int, f: String) -> bool:
	return pianeta() and s.giocatori[g].col == "G" and pianta_ok(i, f)

func corridore(i: int) -> String:
	if pianeta():
		for c in s.esagoni[i].P:
			if not c.p:
				return CORR_PIANTA.get(c.f, "Y")
	return CORRIDORE[bio(i)]

func preda_adatta(i: int, g: int, f: String) -> bool:
	for c in s.esagoni[i].E:
		if commestibile(g, f, c):
			return true
	return false

func puo_carnivoro(i: int, g: int, f: String) -> bool:
	var e: Dictionary = s.esagoni[i]
	if pianeta() and s.giocatori[g].col == "G":
		return false
	if not preda_adatta(i, g, f):
		return false
	if abitabile(f, bio(i)):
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
	var altri: Array = {"P": ["E"], "E": ["C", "P"], "C": ["E"]}[ruolo]
	for altro in altri:
		for c in s.esagoni[i][altro]:
			if int(c.g) == g and c.f == f:
				return true
	return false

## Contesa fra erbivori (G3-G7): restituisce il perdente.
func perdente_erbivori(i: int, a: Dictionary, b: Dictionary) -> Dictionary:
	# K2a: sui pianeti la contesa fra erbivori segue le regole dei carnivori, con la pianta come preda
	if pianeta():
		return perdente_carnivori(i, a, b, "P")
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
		var rc: String = corridore(i)
		var oa := organi(spa, rc)
		var ob := organi(spb, rc)
		if oa != ob:
			return a if oa < ob else b
	var um := umidita(i)
	var ga := organi(spa, um)
	var gb := organi(spb, um)
	if ga != gb:
		return a if ga < gb else b
	if ach() and taglia(spa) != taglia(spb):
		return a if taglia(spa) < taglia(spb) else b
	if int(a.g) != int(b.g):
		return a if scheletro(int(a.g), spa) > scheletro(int(b.g), spb) else b
	# stesso colore: sceglie il proprietario (resta la specie con più organi, poi chi c'era già)
	if organi_tot(spa) != organi_tot(spb):
		return a if organi_tot(spa) < organi_tot(spb) else b
	return a

## Contesa fra carnivori (H3-H6).
func perdente_carnivori(i: int, a: Dictionary, b: Dictionary, prede := "E") -> Dictionary:
	var e: Dictionary = s.esagoni[i]
	var spa: Dictionary = specie(int(a.g), a.f)
	var spb: Dictionary = specie(int(b.g), b.f)
	var rc: String = corridore(i)
	var oa := organi(spa, rc)
	var ob := organi(spb, rc)
	if oa != ob:
		return a if oa < ob else b
	if ach():
		var ta := taglia(spa)
		var tb := taglia(spb)
		var pr := _preda_di(i, a, b, prede)
		if not pr.is_empty():
			var tp := taglia(specie(int(pr.g), pr.f))
			if absi(ta - tp) != absi(tb - tp):
				return a if absi(ta - tp) > absi(tb - tp) else b
		if ta != tb:
			return a if ta < tb else b
	if int(a.g) != int(b.g):
		return a if scheletro(int(a.g), spa) < scheletro(int(b.g), spb) else b
	if organi_tot(spa) != organi_tot(spb):
		return a if organi_tot(spa) < organi_tot(spb) else b
	return a

## La preda dei carnivori in contesa: l'erbivoro vivo che entrambi possono mangiare (o il primo adatto).
func _preda_di(i: int, a: Dictionary, b: Dictionary, prede := "E") -> Dictionary:
	var e: Dictionary = s.esagoni[i]
	for c in _vivi(e[prede]):
		if commestibile(int(a.g), a.f, c) and commestibile(int(b.g), b.f, c):
			return c
	for c in _vivi(e[prede]):
		if commestibile(int(a.g), a.f, c) or commestibile(int(b.g), b.f, c):
			return c
	return {}

## Contesa fra due piante (K8d, con le regole degli erbivori): più organi verdi, poi la taglia; a parità resta quella che c'era.
func perdente_piante(_i: int, a: Dictionary, b: Dictionary) -> Dictionary:
	var spa: Dictionary = specie(int(a.g), a.f)
	var spb: Dictionary = specie(int(b.g), b.f)
	if organi(spa, "G") != organi(spb, "G"):
		return a if organi(spa, "G") < organi(spb, "G") else b
	if taglia(spa) != taglia(spb):
		return a if taglia(spa) < taglia(spb) else b
	if organi_tot(spa) != organi_tot(spb):
		return a if organi_tot(spa) < organi_tot(spb) else b
	return a

## Nicchia di umidità (G5): nel gioco Dente e Artiglio è sempre verde; in Achterbahn è il colore del dado della latitudine.
func umidita(i: int) -> String:
	if not ach() or pianeta():
		return "G"
	var u: String = DATI.riserve.strisce[striscia()].u
	return u[clampi(lat_esagono(i), 0, 7)]

func lat_esagono(i: int) -> int:
	return clampi(int(s.esagoni[i].r), 0, 7)

## Dopo ogni cambiamento in un esagono: contese, scambi trofici e carnivori senza prede.
func risolvi_esagono(i: int, nuovo = null) -> void:
	var e: Dictionary = s.esagoni[i]
	if pianeta():
		# piante fuori habitat appassiscono (K7c); due piante: contesa, il perdente può diventare erbivoro
		for c in e.P:
			if not c.p and not pianta_ok(i, c.f):
				c.p = true
		var vp := _vivi(e.P)
		while vp.size() > 1:
			var a0: Dictionary = vp[0]
			var b0: Dictionary = vp[1]
			if nuovo != null and vp.has(nuovo) and nuovo != a0:
				a0 = nuovo
				b0 = vp[0]
			var pp := perdente_piante(i, a0, b0)
			pp.p = true
			_scrivi("  Contesa fra piante in %s: perde %s." % [nome_esagono(i), NOME_PIANTA.get(pp.f, NOME_FORMA[pp.f])])
			vp = _vivi(e.P)
			if puo_erbivoro(i, int(pp.g), pp.f) and not _cannibale(i, int(pp.g), pp.f, "E"):
				e.P.erase(pp)
				pp.p = false
				e.E.append(pp)
	# erbivori in un bioma inabitabile (o, sui pianeti, senza una pianta da mangiare)
	for c in e.E:
		if not c.p and not puo_erbivoro(i, int(c.g), c.f):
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
		if puo_carnivoro(i, int(perso.g), perso.f) and commestibile(int(perso.g), perso.f, vinto) and not _cannibale_dopo(i, perso):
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
	if e.has("off"):
		if e.get("olimpo", false):
			return "Olympus Mons"
		return "costa di %s (%s)" % [e.cr, ["nord", "centro", "sud"][int(e.off)]]
	var n := int(e.n)
	return "%s %s" % [e.cr, ("centro" if n == 0 else str(n))]

# ================================================================ avanzamento
## Porta avanti il gioco finché serve una scelta o la partita è finita.
func avanza() -> void:
	var giri := 0
	while s.rich.is_empty() and not s.fine:
		_sincronizza_ossigeno()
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
	_sincronizza_ossigeno()
	# Venere con più animali: la pianta automatica la guida chi ha la carta Medea (L2b)
	if not s.rich.is_empty() and pianeta() and s.get("l2", false) and int(s.rich.g) == verde():
		s.rich.per = verde()
		s.rich.g = int(s.get("medea", 0))

func _dopo(t: Dictionary) -> void:
	# mette un compito subito dopo quello in corso
	s.coda.insert(1, t)

func _prima(t: Dictionary) -> void:
	s.coda.push_front(t)

func _nuovo_turno() -> void:
	s.turno = int(s.turno) + 1
	s.esito = {}
	s.vento = false
	s.bio_carta = 0
	if int(s.turno) == 1 and not s.get("ordoviciano_evento", false):
		var ord := range(s.giocatori.size())
		ord.sort_custom(func(a, b): return int(s.giocatori[a].skel) > int(s.giocatori[b].skel))
		s.ordine = ord
		s.carta = 0
		_scrivi("— Turno 1 (Ordoviciano noioso): niente eventi.")
	else:
		var id: int = s.et_mazzo.pop_front()
		s.carta = id
		var ev: Dictionary = ET[id]
		_scrivi("— Turno %d, era %s: %s." % [int(s.turno), ["I", "II", "III"][clampi(int(s.era) - 1, 0, 2)], ev.n])
		if int(ev.chicxulub) and int(s.era) >= 3:
			s.chicxulub = true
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
			_eventi_achterbahn(ev)
		else:
			if int(ev.mutageno):
				s.coda.append({"t": "mutageno"})
			if ev.rad != "":
				s.coda.append({"t": "radiazione", "col": ev.rad})
			if int(ev.epidemia):
				s.coda.append({"t": "epidemia"})
		s.coda.append({"t": "controlla"})
	s.danza = false
	# la cometa di Chicxulub chiude la partita dopo gli eventi: restano endotermi e sepolture
	if not s.get("chicxulub", false):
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
	if t.has("cond") and not _cond_ok(t.cond):
		_scrivi("  Mutageno annullato (serve %s)." % NOME_COND[t.cond])
		return true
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
			_scrivi("  Mutageno: limite di organi dal cuore scuro dell'ossigeno (%d) e, per il Verde, dal cuore verde delle nuvole (%d); +2 per ogni organo bianco." % [cuore_scuro(), cuore_verde()])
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
				var lg := lim
				if ach():
					lg = cuore_verde() if usa_cuore_verde(g, sp) else cuore_scuro()
				var mx: int = lg + 2 * organi(sp, "W")
				var ecc: int = organi_tot(sp) - mx
				if ecc > 0:
					nuovi.append({"t": "atrofia", "g": g, "f": f, "n": ecc, "perche": "mutageno"})
		for i in range(nuovi.size() - 1, -1, -1):
			_dopo(nuovi[i])
	return true

func _t_radiazione(t: Dictionary) -> bool:
	if t.has("cond") and not _cond_ok(t.cond):
		_scrivi("  Radiazione annullata (serve %s)." % NOME_COND[t.cond])
		return true
	var nuovi := []
	var gruppi := [t.col]
	if t.get("doppia", false):
		gruppi = []
		for ch in t.col:
			gruppi.append(ch)
	for g in s.ordine:
		for f in FORME:
			var sp = specie(g, f)
			if sp == null:
				continue
			for cols in gruppi:
				if not _piu_di_colori(sp, cols).is_empty():
					nuovi.append({"t": "atrofia", "g": g, "f": f, "n": 1, "col": cols, "perche": "radiazione"})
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
			a.append({"u": m.u, "j": -1, "c": mo})
	return a

func opzioni_atrofia(t: Dictionary) -> Array:
	var sp = specie(int(t.g), t.f)
	if sp == null:
		return []
	var cols: String = t.get("col", "RYGBW")
	var o := []
	for x in _piu_di_colori(sp, cols):
		var m := _mut(sp, x.u)
		if int(x.j) < 0:
			o.append({"k": "mostro", "u": x.u, "j": -1, "c": x.c, "t": ("Mostro %s su «%s»: la specie scende a taglia %d" % [ORGANO_BREVE[x.c], nome_mut(m), taglia(sp) - 1]) if taglia(sp) > 1 else ("Mostro %s su «%s»: si toglie il segnalino" % [ORGANO_BREVE[x.c], nome_mut(m)])})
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
			_scrivi("  %s: %s rimpiccioliscono a taglia %d (atrofia del mostro)." % [nome(g), ART_PL[t.f], taglia(sp)])
			return
		m.mostro = ""
		_scrivi("  %s: %s perdono il mostro di «%s»." % [nome(g), ART_PL[t.f], nome_mut(m)])
	else:
		m.piu.remove_at(int(o.j))
		_scrivi("  %s: %s perdono l'organo %s di «%s»." % [nome(g), ART_PL[t.f], ORGANO_BREVE[o.c], nome_mut(m)])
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
			if pianeta() and s.giocatori[g].col == "G":
				continue
			for f in FORME:
				if specie(g, f) != null:
					mx = maxi(mx, conta_mappa(g, f))
		var nuovi := []
		if mx > 1:
			for g in s.ordine:
				if pianeta() and s.giocatori[g].col == "G":
					continue
				for f in FORME:
					if specie(g, f) != null and conta_mappa(g, f) == mx:
						nuovi.append({"t": "malattia", "g": g, "f": f, "n": mx / 2})
		_scrivi(("  Epidemia: le specie più numerose (%d creeple) perdono metà dei loro creeple." % mx) if mx > 1 else "  Epidemia: nessuna specie abbastanza numerosa.")
		for i in range(nuovi.size() - 1, -1, -1):
			_dopo(nuovi[i])
	return true

func opzioni_malattia(t: Dictionary) -> Array:
	var o := []
	for e in s.esagoni:
		for ruolo in RUOLI:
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
		s.azioni = azioni_di(g)
		t.n0 = int(s.azioni)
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
	if ach() and int(s.azioni) == int(t.get("n0", 0)) and int(s.get("medea", -1)) != g and not s.get("medea_fissa", false) and not (pianeta() and s.giocatori[g].col == "G"):
		o.insert(o.size() - 1, {"k": "medea", "t": "Medea: usa tutte le azioni per prendere la carta del supercattivo"})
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
	if p.lazzaro and pianeta() and p.col == "G":
		return [{"k": "passa", "t": "Passa (la pianta non può resuscitare)"}]
	if p.lazzaro:
		o.append({"k": "resuscita", "t": "Resuscita il tuo archetipo"})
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
				if p.get("solo_zero", false) and int(s.turno) == 1 and c > 0:
					continue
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
				if od.forma != "":
					if specie(g, od.forma) != null or conta_mappa(g, od.forma) > 0:
						continue
					if conta_mappa(g, f) == 0:
						continue
					# E3e: la figlia troppo piccola per la madre diventa un kiwi, se l'archetipo è libero
					if ach() and int(od.max) < taglia(sp) and (specie(g, "arch") != null or f == "arch" or conta_mappa(g, "arch") > 0):
						continue
					# K3d: sui pianeti la pianta non diventa volatore
					if pianeta() and p.col == "G" and od.forma == "flyer":
						continue
					o.append({"k": "promuovi", "f": f, "u": m.u, "o": ori, "c": int(m.c), "spec": od.forma,
						"t": "Speciazione: «%s» crea una nuova specie di %s" % [od.n, NOME_FORMA_PL[od.forma]]})
				else:
					if ach() and int(od.max) < taglia(sp):
						continue
					o.append({"k": "promuovi", "f": f, "u": m.u, "o": ori, "c": int(m.c), "spec": "",
						"t": "Promuovi «%s» in «%s» (%s)" % [MUT[int(m.c)].n, od.n, NOME_FORMA_PL[f]]})
		# popola
		var nn := non_nati(g, f)
		if nn > 0:
			var q := mini(nn, 1 + organi(sp, "B"))
			o.append({"k": "popola", "f": f, "n": q, "t": "Popola: %d nuov%s %s" % [q, "o" if q == 1 else "i", NOME_FORMA[f] if q == 1 else NOME_FORMA_PL[f]]})
	if ach() and not p.specie.is_empty():
		o.append({"k": "taglia", "t": "Taglia: ogni specie può crescere o rimpicciolire di un punto"})
	var bas := false
	for f in p.specie:
		if not p.specie[f].bas.is_empty():
			bas = true
	if bas:
		o.append({"k": "neotenia", "t": "Neotenia: ogni specie può scartare un organo basale"})
	o.append({"k": "passa", "t": "Passa (rinuncia alle azioni rimaste)"})
	if p.get("auto", false):
		o = _vincoli_pianta(o)
	return o

## Regole della pianta semiautomatica (K8b): prima la carta della pianta carnivora più economica,
## poi la promozione al veleno o al mutualismo; poi azioni libere.
func _vincoli_pianta(o: Array) -> Array:
	var horror := []
	var pos_min := 9
	for x in o:
		if x.k == "muta" and x.r == "ry":
			pos_min = mini(pos_min, int(x.i))
	if pos_min < 9:
		for x in o:
			if x.k == "muta" and x.r == "ry" and int(x.i) == pos_min:
				horror.append(x)
		return horror
	var tratti := []
	for x in o:
		if x.k == "promuovi" and x.spec == "":
			var od: Dictionary = MUT[int(x.c)][x.o]
			if int(od.veleno) or int(od.mutualismo):
				tratti.append(x)
	if not tratti.is_empty():
		return tratti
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
		"taglia":
			_scrivi("%s cambia la taglia delle sue specie." % nome(g))
			var nt := []
			for f in FORME:
				if specie(g, f) != null:
					nt.append({"t": "taglia", "g": g, "f": f})
			for i in range(nt.size() - 1, -1, -1):
				_prima(nt[i])
		"medea":
			if s.get("medea_fissa", false):
				return
			s.medea = g
			s.azioni = 0
			_scrivi("%s usa tutte le azioni e prende la carta Medea: ora decide lui le scelte del clima." % nome(g))
			return
		"promuovi":
			_promuovi(g, o)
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
		var fi := _nuova_specie(od.forma, {"c": int(m.c), "o": o.o})
		fi.bas = sp.bas.duplicate()
		fi.taglia = taglia(sp)
		if od.recessione != "" and fi.bas.has(od.recessione):
			fi.bas.erase(od.recessione)
		var forma: String = od.forma
		if ach() and int(od.max) < taglia(sp):
			# E3e: kiwi, la figlia nasce con la forma dell'archetipo
			forma = "arch"
			fi.f = "arch"
			s.giocatori[g].archivio.erase("arch")
			if int(od.fossile):
				s.giocatori[g].archivio.append("m%d%s" % [int(m.c), o.o])
			fi.gen = "arch"
			_scrivi("%s: la nuova specie è troppo grande per «%s» e diventa un kiwi con la forma dell'archetipo." % [nome(g), od.n])
		s.giocatori[g].specie[forma] = fi
		fi.lim = 0
		_scrivi("%s: speciazione! «%s» genera %s." % [nome(g), od.n, ART_PL[forma]])
		_prima({"t": "madre", "g": g, "f": o.f, "fi": forma})
		return
	for ch in od.piu:
		m.piu.append(ch)
	if ach() and od.get("mostro", "") != "":
		m.mostro = od.mostro
		_scrivi("  Mostro %s: vale tanti organi quanto la taglia della specie." % ORGANO_BREVE[od.mostro])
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
		for ruolo in RUOLI:
			for c in e[ruolo]:
				if int(c.g) == int(t.g) and c.f == t.f:
					var ok := _figlia_vive(int(e.id), ruolo, int(t.g), t.fi)
					var dup := false
					for x in o:
						if x.e == int(e.id) and x.r == ruolo and x.p == c.p:
							dup = true
					if not dup:
						o.append({"k": "madre", "e": int(e.id), "r": ruolo, "p": c.p, "vive": ok,
							"t": "%s in %s%s" % [{"C": "Carnivoro", "E": "Erbivoro", "P": "Pianta"}[ruolo], nome_esagono(int(e.id)), "" if ok else " (la figlia sarà in pericolo)"]})
	return o

func _figlia_vive(i: int, ruolo: String, g: int, f: String) -> bool:
	var e: Dictionary = s.esagoni[i]
	if ruolo == "E":
		return puo_erbivoro(i, g, f)
	if ruolo == "P":
		return pianta_ok(i, f)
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
		for ruolo in RUOLI:
			for c in e[ruolo]:
				if int(c.g) == g and c.f == t.f:
					mia = true
		if mia:
			for ruolo in RUOLI:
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
		if _vivi(e.E).is_empty() and puo_erbivoro(i, g, "arch"):
			o.append({"k": "dove", "e": i, "r": "E", "t": "Erbivoro in %s (%s)" % [nome_esagono(i), NOME_BIOMA[bio(i)]]})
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
	if p.has("dote"):
		for c in ["R", "Y", "G", "B"]:
			for k in int(p.dote.get(c, 0)):
				_dote_mutazione(p.specie["arch"], c)
		p.erase("dote")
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
		for ruolo in RUOLI:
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
		for pj in _passi_costo(i, f):
			var nc: int = best[i] + pj[1]
			if nc <= dp and (not best.has(pj[0]) or nc < best[pj[0]]):
				best[pj[0]] = nc
				if not coda.has(pj[0]):
					coda.append(pj[0])
	return best

func _passi_costo(i: int, f: String) -> Array:
	var passi := []
	for j in passi_da(i):
		var c := int(COSTO[bio(j)][f])
		if c < 50:
			passi.append([j, c])
	for z in zattere(i):
		passi.append([z, int(ZATTERA[f]) + int(COSTO[bio(z)][f])])
	return passi

func opzioni_disperdi(g: int) -> Array:
	var o := []
	for f in FORME:
		var sp = specie(g, f)
		if sp == null or int(sp.neo) <= 0:
			continue
		var rag := raggiungibili(g, f)
		for i in rag:
			var e: Dictionary = s.esagoni[i]
			var erb := puo_erbivoro(i, g, f) and not _cannibale(i, g, f, "E")
			if erb:
				o.append({"k": "metti", "f": f, "e": i, "r": "E", "esito": esito_piazza(g, f, i, "E"),
					"t": "%s erbivoro in %s (%s)" % [NOME_FORMA[f], nome_esagono(i), NOME_BIOMA[bio(i)]]})
			# piante (K7b); la pianta automatica dove c'è già una pianta deve fare l'erbivoro (K8d)
			if puo_pianta(i, g, f) and not _cannibale(i, g, f, "P") and not (erb and s.giocatori[g].get("auto", false) and not _vivi(e.P).is_empty()):
				o.append({"k": "metti", "f": f, "e": i, "r": "P", "esito": esito_piazza(g, f, i, "P"),
					"t": "%s come pianta in %s (%s)" % [NOME_PIANTA.get(f, NOME_FORMA[f]), nome_esagono(i), NOME_BIOMA[bio(i)]]})
			if puo_carnivoro(i, g, f) and not _cannibale(i, g, f, "C"):
				o.append({"k": "metti", "f": f, "e": i, "r": "C", "esito": esito_piazza(g, f, i, "C"),
					"t": "%s carnivoro in %s (%s)" % [NOME_FORMA[f], nome_esagono(i), NOME_BIOMA[bio(i)]]})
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
	var perso: Dictionary
	if r == "E":
		perso = perdente_erbivori(i, c, altri[0])
	elif r == "P":
		perso = perdente_piante(i, c, altri[0])
	else:
		perso = perdente_carnivori(i, c, altri[0])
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
	_scrivi("  %s: %s %s in %s." % [nome(g), NOME_FORMA[o.f], {"C": "carnivoro", "E": "erbivoro", "P": "pianta"}[o.r], nome_esagono(int(o.e))])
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
		if sp == null or not endotermo(sp):
			continue
		for e in s.esagoni:
			for ruolo in RUOLI:
				for c in e[ruolo]:
					if int(c.g) == g and c.f == f and c.p and not c.get("mosso", false):
						var da := int(e.id)
						var rag := _raggiungibili_da(da, f, punti_dispersione(sp))
						for i in rag:
							var d: Dictionary = s.esagoni[i]
							if _vivi(d.E).is_empty() and puo_erbivoro(i, g, f) and not _cannibale(i, g, f, "E"):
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
		for pj in _passi_costo(i, f):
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
		for c in e.P + e.E + e.C:
			c.erase("mosso")
		# piante in pericolo: si rialza la migliore se l'habitat va bene e non c'è un'altra pianta viva
		if _vivi(e.P).is_empty():
			var cp := []
			for c in e.P:
				if c.p and pianta_ok(i, c.f):
					cp.append(c)
			if not cp.is_empty():
				var vp: Dictionary = cp[0]
				for k in range(1, cp.size()):
					var pp := perdente_piante(i, vp, cp[k])
					vp = cp[k] if pp == vp else vp
				vp.p = false
		# erbivori in pericolo
		if _vivi(e.E).is_empty():
			var cand := []
			for c in e.E:
				if c.p and puo_erbivoro(i, int(c.g), c.f):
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
		for ruolo in RUOLI:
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
		for ruolo in RUOLI:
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
			var osp0 := []
			for x in q.specie[k].get("osp", []):
				if not (int(x.g) == g and x.f == f):
					osp0.append(x)
			q.specie[k].osp = osp0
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
	if s.get("chicxulub", false):
		_punteggio_finale("chicxulub")
		return true
	if fine_era:
		if int(s.era) >= ere():
			_punteggio_finale("ere")
			return true
		if s.get("gioco", "") != "marte":
			_premi_fossili()
		s.era = int(s.era) + 1
		_nuova_era_mazzo()
		_scrivi("=== Inizia l'era %s ===" % ("II, il Mesozoico" if int(s.era) == 2 else "III, il Cenozoico"))
	s.storia.append(_istantanea())
	return true

func _istantanea() -> Dictionary:
	var pop := []
	for g in s.giocatori.size():
		pop.append(popolazione(g))
	var mappa := []
	for e in s.esagoni:
		var a := []
		for r in RUOLI:
			for c in e[r]:
				a.append([int(c.g), c.f, r])
		mappa.append(a)
	var ist := {"turno": int(s.turno), "pop": pop, "mappa": mappa}
	if ach():
		var geo := []
		for e in s.esagoni:
			geo.append([int(e.q), int(e.r), e.get("d", ""), e.get("cop", false)])
		ist.geo = geo
		ist.ris = s.ris.duplicate()
	return ist

func _premi_fossili() -> void:
	var pop := []
	for g in s.giocatori.size():
		pop.append(popolazione(g))
	# Venere (L1b): ogni creeple animale vale 2 di popolazione
	if s.get("gioco", "") == "venere":
		for g in s.giocatori.size():
			if s.giocatori[g].col != "G":
				pop[g] = popolazione(g) * 2
	_scrivi("Fine dell'era: premi fossili per popolazione %s." % str(pop))
	for g in s.giocatori.size():
		if not in_gara(g):
			continue
		var n := 0
		for h in s.giocatori.size():
			if in_gara(h) and pop[h] < pop[g]:
				n += 1
		s.giocatori[g].fossili = int(s.giocatori[g].fossili) + n
		if n > 0:
			_scrivi("  %s riceve %d fossil%s." % [nome(g), n, "e" if n == 1 else "i"])

func punti(g: int) -> Dictionary:
	var p: Dictionary = s.giocatori[g]
	var d := {"fossili": int(p.fossili), "archivio": p.archivio.size(), "mappa": creeple_in_mappa(g), "ospiti": ospiti_di(g), "emozioni": 0, "linguaggio": 0, "tableau": 0}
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
	if ach() and int(s.get("medea", -1)) == g:
		d.tableau += 1
	if s.get("campagna", false):
		d.campagna = int(p.get("genesi_punti", 0))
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
		if not in_gara(g):
			continue
		var d := punti(g)
		d.g = g
		cl.append(d)
	cl.sort_custom(func(a, b): return a.totale > b.totale or (a.totale == b.totale and a.mappa > b.mappa))
	s.classifica = cl
	s.perche = perche
	s.storia.append(_istantanea())
	var motivo: String = {"linguaggio": "linguaggio", "serra": "effetto serra galoppante", "chicxulub": "cometa di Chicxulub", "mari": "i mari sono evaporati", "pianta": "la pianta si è estinta"}.get(perche, "fine dell'ultima era")
	if pianeta():
		s.verdetto = _verdetto(perche, cl)
		_scrivi("=== Fine della partita (%s). %s ===" % [motivo, s.verdetto])
	else:
		_scrivi("=== Fine della partita (%s). Vince %s con %d punti. ===" % [motivo, nome(int(cl[0].g)), int(cl[0].totale)])

func mari() -> int:
	var n := 0
	for e in s.esagoni:
		if not e.has("off") and e.get("d", "") == "B":
			n += 1
	return n

## Esito delle partite su Marte e Venere (K0c, K0d, L1c, L2c).
func _verdetto(perche: String, cl: Array) -> String:
	if mari() == 0 or perche == "mari":
		return "Sconfitta per tutti: i mari sono evaporati."
	if s.gioco == "marte":
		var a := -1
		for i in s.giocatori.size():
			if s.giocatori[i].col != "G":
				a = i
		if perche == "pianta" or verde() < 0 or s.giocatori[verde()].specie.is_empty():
			return "Sconfitta: la pianta si è estinta."
		if a < 0 or s.giocatori[a].lazzaro:
			return "Sconfitta: l'animale non è sopravvissuto."
		var pt := int(punti(a).totale)
		if pt >= 15:
			return "Vittoria decisiva di %s con %d punti: i mari ci sono ancora." % [nome(a), pt]
		return "Vittoria di %s (%d punti, per la vittoria decisiva ne servono 15): i mari ci sono ancora." % [nome(a), pt]
	for d in cl:
		var p: Dictionary = s.giocatori[int(d.g)]
		if p.lazzaro or p.specie.is_empty():
			return "Nessuno vince: %s si è estinto." % p.nome
	return "Vince %s con %d punti." % [nome(int(cl[0].g)), int(cl[0].totale)]

# ================================================================ Achterbahn: riserve e clima
func n_atm() -> int:
	return int(s.ris.atmK) + int(s.ris.atmW)

func livello() -> int:
	return int(DATI.riserve.atm_liv[n_atm()])

func nome_livello() -> String:
	return DATI.riserve.livelli[livello()]

func striscia() -> int:
	return mini(livello(), 5)

## Mazzo della biosfera secondo l'atmosfera: troppo freddo, riccioli d'oro, troppo caldo.
func clima() -> String:
	var lv := livello()
	if lv <= 1:
		return "freddo"
	if lv <= 3:
		return "ricc"
	return "caldo"

func cuore_scuro() -> int:
	return int(DATI.riserve.ox_cuore[int(s.ris.ox)])

func cuore_verde() -> int:
	return int(DATI.riserve.nub_cuore[int(s.ris.nub)])

func ossigeno_pct() -> int:
	return int(DATI.riserve.ox_pct[int(s.ris.ox)])

func albedo() -> String:
	return DATI.riserve.nub_alb[int(s.ris.nub)]

func usa_cuore_verde(g: int, sp: Dictionary) -> bool:
	var sk := scheletro(g, sp)
	if sk == 5:
		return false
	if sk == 0:
		return true
	return s.giocatori[g].col == "G"

func azioni_di(g: int) -> int:
	if not ach():
		return AZIONI
	if s.giocatori[g].col == "G":
		if s.get("galoppante", false):
			return 5
		var n := int(DATI.riserve.atm_cog[n_atm()])
		if s.get("danza", false):
			n -= 1
		return maxi(1, n)
	return int(DATI.riserve.ox_cog[int(s.ris.ox)])

func _cond_ok(c: String) -> bool:
	match c:
		"prec":
			return int(s.ris.nub) >= 3
		"nuvole":
			return int(s.ris.nub) >= 7
		"microbi":
			return int(s.ris.ox) >= 6
		"fuoco":
			return int(s.ris.ox) <= 5
	return true

const NOME_COND := {"prec": "precipitazioni", "nuvole": "cielo coperto", "microbi": "microbi", "fuoco": "incendi"}

func _ris_ha(r: String, col: String) -> bool:
	match r:
		"ox":
			return col == "V" and int(s.ris.ox) > 0
		"nub":
			return col == "B" and int(s.ris.nub) > 0
		"atm":
			return (col == "N" and int(s.ris.atmK) > 0) or (col == "B" and int(s.ris.atmW) > 0)
	return false

func _ris_conta(r: String, col: String) -> int:
	match r:
		"ox":
			return int(s.ris.ox) if col == "V" else 0
		"nub":
			return int(s.ris.nub) if col == "B" else 0
		"atm":
			return int(s.ris.atmK) if col == "N" else (int(s.ris.atmW) if col == "B" else 0)
	return 0

func _ris_togli(r: String, col: String) -> void:
	match r:
		"ox":
			s.ris.ox = int(s.ris.ox) - 1
		"nub":
			s.ris.nub = int(s.ris.nub) - 1
		"atm":
			if col == "N":
				s.ris.atmK = int(s.ris.atmK) - 1
			else:
				s.ris.atmW = int(s.ris.atmW) - 1

## Un disco entra in una riserva (liberazione). Il nero va sempre in atmosfera, il verde nell'ossigeno.
func _ris_metti(col: String, dove: String) -> void:
	if col == "V":
		s.ris.ox = mini(18, int(s.ris.ox) + 1)
		return
	if col == "N":
		if n_atm() >= 13:
			if int(s.ris.atmW) > 0:
				s.ris.atmW = int(s.ris.atmW) - 1
				s.ris.nub = mini(12, int(s.ris.nub) + 1)
			else:
				return
		s.ris.atmK = int(s.ris.atmK) + 1
		return
	# bianco: nuvole o atmosfera
	if dove == "atm" and n_atm() < 13:
		s.ris.atmW = int(s.ris.atmW) + 1
	elif int(s.ris.nub) < 12:
		s.ris.nub = int(s.ris.nub) + 1
	elif n_atm() < 13:
		s.ris.atmW = int(s.ris.atmW) + 1

## Libera il disco dell'esagono i (verso la sua riserva). pb: dove vanno i bianchi.
func _libera(i: int, pb: String, solo_verde := false) -> void:
	var e: Dictionary = s.esagoni[i]
	if e.get("olimpo", false) and not e.get("cop", false):
		return
	var d: String = e.get("d", "")
	if d == "":
		return
	if e.has("off"):
		if solo_verde:
			if d == "NV":
				e.d = "N"
				_ris_metti("V", "")
			return
		if d.contains("V"):
			_ris_metti("V", "")
		_ris_metti("N", "")
		e.d = ""
		return
	_ris_metti(d, pb)
	e.d = ""

## Un disco può scendere su questo esagono? (gerarchia di Damocle: nero batte bianco, entrambi battono il verde)
func _degas_ok(i: int, col: String) -> bool:
	var e: Dictionary = s.esagoni[i]
	var d: String = e.get("d", "")
	if e.has("off"):
		if e.get("cop", false):
			return false
		if col == "N":
			return d == ""
		if col == "V":
			return d == "N"
		return false
	match col:
		"N":
			return d != "N"
		"B":
			return d == "" or d == "V"
		"V":
			return d == ""
	return false

func _degas(i: int, col: String, pb: String) -> void:
	var e: Dictionary = s.esagoni[i]
	if e.has("off"):
		e.d = "N" if col == "N" else "NV"
		return
	if e.get("d", "") != "":
		_libera(i, pb)
	e.d = col

## Prende un disco di quel colore da una riserva per farlo scendere sulla mappa (D14 se manca).
func _preleva(col: String, pb: String) -> bool:
	var ordine := ["ox"] if col == "V" else (["atm"] if col == "N" else ([pb, "atm" if pb == "nub" else "nub"]))
	for r in ordine:
		if _ris_ha(r, col):
			_ris_togli(r, col)
			return true
	return false

func terra() -> Array:
	var a := []
	for e in s.esagoni:
		if not e.has("off"):
			a.append(int(e.id))
	return a

func piattaforme() -> Array:
	var a := []
	for e in s.esagoni:
		if e.has("off"):
			a.append(int(e.id))
	return a

# ---------------------------------------------------------------- geografia
func _prepara_achterbahn() -> void:
	s.ris = {"ox": 14, "nub": 6, "atmK": 3, "atmW": 3}
	s.cratoni = {}
	s.continenti = []
	var ordine := ["Laurentia", "Baltica", "Siberia", "Gondwana"]
	_mescola(ordine)
	var pos: Array = DATI.posizioni
	for ci in 4:
		var cr: String = ordine[ci]
		var x := ci * 6
		var r := 4
		var q := x - 2
		s.cratoni[cr] = {"q": q, "r": r, "dado": true, "x0": float(x)}
		s.continenti.append([cr])
		var dc: Dictionary = DATI.cratoni[cr]
		for k in 7:
			var d := ""
			if k == 3:
				d = "N" if cr == "Siberia" else "B"
			s.esagoni.append({"id": s.esagoni.size(), "q": q + int(pos[k][0]), "r": r + int(pos[k][1]), "cr": cr, "k": k,
				"n": int(pos[k][2]), "b": dc.biomi[k], "P": [], "E": [], "C": [], "d": d})
	for cr in ordine:
		for j in 3:
			var host := -1
			for e in s.esagoni:
				if not e.has("off") and e.cr == cr and int(e.k) == [1, 4, 6][j]:
					host = int(e.id)
			s.esagoni.append({"id": s.esagoni.size(), "off": j, "cr": cr, "ospite": host, "q": 0, "r": 0, "k": -1, "n": -1,
				"b": "largo", "P": [], "E": [], "C": [], "d": ("NV" if j == 2 else ("N" if j == 0 else "")), "cop": false})
	s.bio = {"caldo": [], "ricc": [], "freddo": []}
	s.bio_scarti = {"caldo": [], "ricc": [], "freddo": []}
	for b in DATI.biosfera:
		s.bio[b.mazzo].append(int(b.id))
	for k in s.bio:
		_mescola(s.bio[k])
	_aggiorna_geo("nub")

## Marte o Venere (K3): due cratoni all'equatore, mari nei bacini, carbonio al largo sulla costa ovest.
func _prepara_pianeta() -> void:
	var marte: bool = s.gioco == "marte"
	s.ris = {"ox": 18, "nub": 1 if marte else 3, "atmK": 0 if marte else 6, "atmW": 1 if marte else 3}
	s.cratoni = {}
	s.continenti = []
	var pos: Array = DATI.posizioni
	var crs: Array = CRATONI_PIANETA[s.gioco]
	for ci in 2:
		var cr: String = crs[ci]
		var x := ci * 8
		s.cratoni[cr] = {"q": x - 2, "r": 4, "dado": true, "x0": float(x)}
		s.continenti.append([cr])
		var dc: Dictionary = DATI.cratoni[cr]
		for k in 7:
			s.esagoni.append({"id": s.esagoni.size(), "q": x - 2 + int(pos[k][0]), "r": 4 + int(pos[k][1]), "cr": cr, "k": k,
				"n": int(pos[k][2]), "b": dc.biomi[k], "P": [], "E": [], "C": [], "d": "B" if dc.biomi[k] == "bacino" else ""})
	for cr in crs:
		for j in 3:
			var host := -1
			for e in s.esagoni:
				if not e.has("off") and e.cr == cr and int(e.k) == [0, 2, 5][j]:
					host = int(e.id)
			var x := {"id": s.esagoni.size(), "off": j, "cr": cr, "ospite": host, "q": 0, "r": 0, "k": -1, "n": -1,
				"b": "largo", "P": [], "E": [], "C": [], "d": "N", "cop": false}
			if marte and cr == "Tharsis" and j == 0:
				x.olimpo = true
			s.esagoni.append(x)
	s.bio = {"caldo": [], "ricc": [], "freddo": []}
	s.bio_scarti = {"caldo": [], "ricc": [], "freddo": []}
	for b in DATI.biosfera:
		s.bio[b.mazzo].append(int(b.id))
	for k in s.bio:
		_mescola(s.bio[k])
	_aggiorna_geo("nub")

func _giocatori_pianeta() -> void:
	var gv := verde()
	var animali := []
	for i in s.giocatori.size():
		if i != gv:
			animali.append(i)
			s.giocatori[i].lazzaro = true
	# la pianta: due archetipi accanto al mare (K3e)
	var p: Dictionary = s.giocatori[gv]
	p.specie["arch"] = _nuova_specie("arch", "arch")
	var cand := []
	for e in s.esagoni:
		if not e.has("off") and pianta_ok(int(e.id), "arch"):
			cand.append(int(e.id))
	_mescola(cand)
	for k in mini(2, cand.size()):
		s.esagoni[cand[k]].P.append({"g": gv, "f": "arch", "p": false})
	var marte: bool = s.gioco == "marte"
	s.l2 = not marte and animali.size() >= 2
	if marte:
		s.medea = animali[0]
		s.medea_fissa = true
		p.auto = bool(p.ia)
	elif s.l2:
		var mi: int = animali[0]
		for i in animali:
			if int(s.giocatori[i].skel) < int(s.giocatori[mi].skel):
				mi = i
		s.medea = mi
		p.auto = true
		p.fuori = true
	else:
		s.medea = gv
		s.medea_fissa = true
		s.semina = animali[0]
	_sincronizza_ossigeno()
	if marte:
		_scrivi("Solitario su Marte: Tharsis e Arabia all'equatore, quattro mari nei bacini. %s è l'animale e tiene la carta Medea; la pianta è %s." % [nome(animali[0]), "semiautomatica" if p.auto else "giocata da te"])
	elif s.l2:
		_scrivi("Venere, partita fra animali: la pianta è automatica e la guida chi ha la carta Medea (ora %s)." % nome(int(s.medea)))
	else:
		_scrivi("Venere, pianta contro animale: %s è la pianta e tiene Medea, %s decide la semina delle nuvole." % [nome(gv), nome(animali[0])])
	_scrivi("Gli animali partono come Lazzaro: al primo turno resuscitano l'archetipo. Vince chi ha più punti, ma solo se i mari non evaporano.")

## Ricalcola le posizioni degli esagoni dai cratoni e le piattaforme coperte (D3d).
func _aggiorna_geo(pb: String) -> void:
	var pos: Array = DATI.posizioni
	for e in s.esagoni:
		if not e.has("off"):
			var c: Dictionary = s.cratoni[e.cr]
			e.q = int(c.q) + int(pos[int(e.k)][0])
			e.r = int(c.r) + int(pos[int(e.k)][1])
	_indicizza()
	for e in s.esagoni:
		if e.has("off"):
			var h: Dictionary = s.esagoni[int(e.ospite)]
			e.q = int(h.q) + (-1 if pianeta() else 1)
			e.r = int(h.r)
			var cop := esagono(int(e.q), int(e.r)) >= 0
			if cop and not e.get("cop", false):
				_libera(int(e.id), pb)
				for c in e.P + e.E + e.C:
					c.p = true
				if not silenzioso:
					_scrivi("  La piattaforma al largo di %s viene sommersa dalla collisione." % e.cr)
			e.cop = cop

func cont_di(cr: String) -> Array:
	for c in s.continenti:
		if c.has(cr):
			return c
	return [cr]

func _x_cr(cr: String) -> float:
	return float(s.cratoni[cr].q) + float(s.cratoni[cr].r) / 2.0

func _muovi_cont(cont: Array, dq: int, dr: int) -> void:
	for cr in cont:
		s.cratoni[cr].q = int(s.cratoni[cr].q) + dq
		s.cratoni[cr].r = int(s.cratoni[cr].r) + dr

func _chiavi_cont(cont: Array) -> Dictionary:
	var d := {}
	var pos: Array = DATI.posizioni
	for cr in cont:
		var c: Dictionary = s.cratoni[cr]
		for k in 7:
			d[_chiave(int(c.q) + int(pos[k][0]), int(c.r) + int(pos[k][1]))] = true
	return d

func _sovrapposto(cont: Array) -> bool:
	var mie := _chiavi_cont(cont)
	for c in s.continenti:
		if c == cont:
			continue
		for k in _chiavi_cont(c):
			if mie.has(k):
				return true
	return false

## Tiene ogni continente nella striscia del globo (per disegnarlo intero).
func _normalizza() -> void:
	for c in s.continenti:
		var x := _x_cr(c[0])
		if x >= circ() - 3:
			_muovi_cont(c, -circ(), 0)
		elif x < -3:
			_muovi_cont(c, circ(), 0)

func _t_deriva(t: Dictionary) -> bool:
	var cr: String = t.cr
	if not s.cratoni[cr].dado:
		_scrivi("  Deriva in latitudine: %s non ha il dado della latitudine, nessun effetto." % cr)
		return true
	var c: Dictionary = s.cratoni[cr]
	var nr := clampi(int(c.r) + int(t.n), 1, 6)
	var dr := nr - int(c.r)
	if dr == 0:
		_scrivi("  Deriva in latitudine: %s è già al limite." % cr)
		return true
	var cont := cont_di(cr)
	var nq := int(round(float(c.x0) - float(nr) / 2.0))
	var dq := nq - int(c.q)
	_muovi_cont(cont, dq, dr)
	var giri := 0
	while _sovrapposto(cont) and giri < circ():
		_muovi_cont(cont, 1, 0)
		giri += 1
	_normalizza()
	_aggiorna_geo(_pb(t))
	_scrivi("  Deriva in latitudine: %s si sposta verso %s, ora alla latitudine %d." % [_nome_cont(cont), "nord" if dr < 0 else "sud", nr])
	return true

func _nome_cont(cont: Array) -> String:
	return cont[0] if cont.size() == 1 else "il continente di " + ", ".join(cont)

func _t_cratere(t: Dictionary) -> bool:
	if not t.has("dado"):
		t.dado = rng.randi_range(1, 6)
	var d := int(t.dado)
	s.dadi = [d]
	for e in s.esagoni:
		if not e.has("off") and e.cr == t.cr and (int(e.n) == d if not t.get("olimpo", false) else int(e.k) == 0):
			if e.get("d", "") == "N":
				_scrivi("  Cratere su %s (dado %d): c'è già una montagna." % [t.cr, d])
				return true
			if not t.has("pb") and e.get("d", "") == "B":
				if _chiedi_pb(t, "Il cratere libera un disco bianco: dove va?"):
					return false
			if _preleva("N", "nub"):
				_degas(int(e.id), "N", _pb(t))
				if t.get("olimpo", false):
					_scrivi("  Vulcanismo: nasce una montagna accanto all'Olympus Mons, in %s." % nome_esagono(int(e.id)))
				else:
					_scrivi("  Cratere su %s (dado %d): nasce una montagna in %s." % [t.cr, d, nome_esagono(int(e.id))])
			return true
	return true

func _t_collisione(t: Dictionary) -> bool:
	var cr: String = t.cr
	var dir := int(t.dir)
	if not s.cratoni[cr].dado:
		_scrivi("  Collisione: %s non ha il dado della latitudine, nessun effetto." % cr)
		return true
	var M := cont_di(cr)
	var righe := {}
	for e in s.esagoni:
		if not e.has("off") and M.has(e.cr):
			righe[int(e.r)] = true
	var altri := false
	for e in s.esagoni:
		if not e.has("off") and not M.has(e.cr) and righe.has(int(e.r)):
			altri = true
	if not altri:
		# sorpasso: scambia la posizione con il continente più vicino in quella direzione
		var best: Array = []
		var bd := 1e9
		var xm := _x_cr(M[0])
		for c in s.continenti:
			if c == M:
				continue
			var dx := fposmod((_x_cr(c[0]) - xm) * dir, float(circ()))
			if dx > 0.01 and dx < bd:
				bd = dx
				best = c
		if best.is_empty():
			return true
		var passo := int(round(bd)) * dir
		_muovi_cont(M, passo, 0)
		_muovi_cont(best, -passo, 0)
		var giri := 0
		while (_sovrapposto(M) or _sovrapposto(best)) and giri < circ():
			_muovi_cont(M, dir, 0)
			giri += 1
		_normalizza()
		_aggiorna_geo("nub")
		for x in M:
			s.cratoni[x].x0 = _x_cr(x)
		for x in best:
			s.cratoni[x].x0 = _x_cr(x)
		_scrivi("  Sorpasso: %s scivola oltre %s verso %s." % [_nome_cont(M), _nome_cont(best), "est" if dir > 0 else "ovest"])
		return true
	if not t.has("pb"):
		if _chiedi_pb(t, "Collisione: dove vanno i dischi bianchi liberati dalle montagne?"):
			return false
	var pb := _pb(t)
	var urtato: Array = []
	var giri2 := 0
	while urtato.is_empty() and giri2 < 2 * circ():
		giri2 += 1
		for e in s.esagoni:
			if e.has("off") or not M.has(e.cr):
				continue
			var j := esagono(int(e.q) + dir, int(e.r))
			if j >= 0 and not M.has(s.esagoni[j].cr):
				urtato = cont_di(s.esagoni[j].cr)
				break
		if urtato.is_empty():
			_muovi_cont(M, dir, 0)
			_indicizza_cont()
	_normalizza()
	_aggiorna_geo(pb)
	if urtato.is_empty():
		return true
	# orogenesi: montagne nel continente urtato, lungo il contatto
	var monti := 0
	for e in s.esagoni:
		if e.has("off") or not urtato.has(e.cr):
			continue
		var tocca := false
		for j2 in vicini(int(e.id)):
			if M.has(s.esagoni[j2].cr):
				tocca = true
		if tocca and e.get("d", "") != "N" and _preleva("N", pb):
			_degas(int(e.id), "N", pb)
			monti += 1
	for x in urtato:
		s.cratoni[x].dado = false
	var nuovo: Array = M + urtato
	s.continenti.erase(M)
	s.continenti.erase(urtato)
	s.continenti.append(nuovo)
	for x in nuovo:
		s.cratoni[x].x0 = _x_cr(x)
	_scrivi("  Collisione! %s urta %s: %d montagn%s, l'urtato perde il dado della latitudine." % [_nome_cont(M), _nome_cont(urtato), monti, "a" if monti == 1 else "e"])
	return true

func _indicizza_cont() -> void:
	var pos: Array = DATI.posizioni
	for e in s.esagoni:
		if not e.has("off"):
			var c: Dictionary = s.cratoni[e.cr]
			e.q = int(c.q) + int(pos[int(e.k)][0])
			e.r = int(c.r) + int(pos[int(e.k)][1])
	_indicizza()

func _t_rift(_t: Dictionary) -> bool:
	for c in s.continenti.duplicate():
		if c.size() < (2 if pianeta() else 3):
			continue
		var cs: Array = c.duplicate()
		cs.sort_custom(func(a, b): return _x_cr(a) < _x_cr(b))
		s.continenti.erase(c)
		for k in cs.size():
			var cr: String = cs[k]
			var r0 := int(s.cratoni[cr].r)
			var r1 := clampi(r0, 1, 6)
			s.cratoni[cr].r = r1
			s.cratoni[cr].q = int(s.cratoni[cr].q) + 2 * k - int((r1 - r0) / 2.0)
			s.cratoni[cr].dado = true
			s.continenti.append([cr])
		for cr in cs:
			var giri := 0
			while _sovrapposto([cr]) and giri < circ():
				_muovi_cont([cr], 1, 0)
				giri += 1
			s.cratoni[cr].x0 = _x_cr(cr)
		_scrivi("  Spaccatura della Pangea: %s tornano cratoni separati, ognuno con il suo dado." % ", ".join(cs))
	_normalizza()
	_aggiorna_geo("nub")
	return true

# ---------------------------------------------------------------- eventi della biosfera
func _eventi_achterbahn(ev: Dictionary) -> void:
	if pianeta():
		_eventi_pianeta(ev)
		return
	for x in ev.ev:
		s.coda.append(_compito(x))
	if ev.angolo != "stabile":
		var mz := clima()
		if s.bio[mz].is_empty():
			s.bio[mz] = s.bio_scarti[mz].duplicate()
			s.bio_scarti[mz].clear()
			_mescola(s.bio[mz])
		var id: int = s.bio[mz].pop_back()
		s.bio_carta = id
		s.bio_scarti[mz].append(id)
		var bc: Dictionary = BIO[id]
		_scrivi("  Carta biosfera (%s): %s, cratone %s." % [{"freddo": "troppo freddo", "ricc": "riccioli d'oro", "caldo": "troppo caldo"}[mz], bc.n, bc.cr])
		if ev.angolo == "cratere":
			s.coda.append({"t": "cratere", "cr": bc.cr})
		else:
			var n: int = {"nord1": -1, "nord2": -2, "sud1": 1, "sud2": 2}[ev.angolo]
			s.coda.append({"t": "deriva", "cr": bc.cr, "n": n})
		for x in bc.ev:
			s.coda.append(_compito(x))
	else:
		_scrivi("  Biosfera stabile: nessuna carta biosfera.")
	s.coda.append({"t": "fine_eventi", "lv": livello()})

func _pesca_biosfera() -> Dictionary:
	var mz := clima()
	if s.bio[mz].is_empty():
		s.bio[mz] = s.bio_scarti[mz].duplicate()
		s.bio_scarti[mz].clear()
		_mescola(s.bio[mz])
	var id: int = s.bio[mz].pop_back()
	s.bio_carta = id
	s.bio_scarti[mz].append(id)
	var bc: Dictionary = BIO[id]
	_scrivi("  Carta biosfera (%s): %s." % [{"freddo": "troppo freddo", "ricc": "riccioli d'oro", "caldo": "troppo caldo"}[mz], bc.n])
	return bc

## Eventi su Marte e Venere (K1, K5): niente climax, dischi verdi ignorati, tettonica a lumaca, danza della pioggia.
func _eventi_pianeta(ev: Dictionary) -> void:
	var bc := _pesca_biosfera()
	var mappa: Dictionary = MAPPA_CRATONI[s.gioco]
	var moti := []
	var volcani := ["Ultra-Plinian VEI 8 Eruption Winter", "Flood Basalt Traps", "Ring of Fire"]
	for x in ev.ev:
		var c := _compito_pianeta(x, mappa, moti)
		if not c.is_empty():
			s.coda.append(c)
	# icona dell'angolo: il cratere colpisce il cratone della carta biosfera (su Marte i vulcani vicino all'Olympus Mons)
	match ev.angolo:
		"cratere":
			if s.gioco == "marte" and volcani.has(ev.en):
				s.coda.append({"t": "cratere", "cr": "Tharsis", "olimpo": true})
			elif mappa.has(bc.cr):
				s.coda.append({"t": "cratere", "cr": mappa[bc.cr]})
			else:
				_scrivi("  Il cratere colpirebbe %s, che non c'è su questo pianeta." % bc.cr)
		"stabile":
			# tettonica a lumaca (K5h): ora si fanno i movimenti della carta precedente
			var prima: Array = s.get("lumaca", [])
			if not prima.is_empty() and s.et_mazzo.size() < 4:
				_scrivi("  Tettonica a lumaca: si muovono ora i continenti della carta precedente.")
				for m in prima:
					s.coda.append(m)
		_:
			if mappa.has(bc.cr):
				var n: int = {"nord1": -1, "nord2": -2, "sud1": 1, "sud2": 2}[ev.angolo]
				moti.append({"t": "deriva", "cr": mappa[bc.cr], "n": n})
	for x in bc.ev:
		var c2 := _compito_pianeta(x, mappa, moti)
		if not c2.is_empty():
			s.coda.append(c2)
	s.lumaca = moti
	if not moti.is_empty():
		_scrivi("  Tettonica a lumaca: i continenti si muoveranno solo con la prossima biosfera stabile.")
	s.coda.append({"t": "danza"})
	s.coda.append({"t": "fine_eventi", "lv": livello()})

func _compito_pianeta(x: Dictionary, mappa: Dictionary, moti: Array) -> Dictionary:
	var c := _compito(x)
	match c.t:
		"clima":
			return {}
		"diluvio":
			# K5c: solo dal clima tiepido in su, e allora evapora un disco bianco
			if livello() >= 4:
				return {"t": "ris", "da": "mappa", "a": "semi", "col": "B", "gun": 0, "cond": "", "ombra": 0}
			return {}
		"collisione":
			if mappa.has(c.cr):
				c.cr = mappa[c.cr]
				moti.append(c)
			return {}
		"radiazione":
			# K5f: niente campo magnetico, si perdono organi di entrambi i colori
			return {"t": "radiazione", "col": c.col, "doppia": true}
		"ris":
			if c.col == "V":
				if int(c.gun) and (c.da == "mappa" or c.da == "costa"):
					return {"t": "pianta_gun"}
				return {}
			if int(c.get("ombra", 0)):
				# K5a: l'ombra pluviometrica fa sublimare un disco bianco
				return {"t": "ris", "da": "mappa", "a": "semi", "col": "B", "gun": 0, "cond": "", "ombra": 0}
	return c

## Grilletto facile verde su un pianeta (K5d): Medea può far estinguere una specie di pianta che non sia l'archetipo.
func _t_pianta_gun(t: Dictionary) -> bool:
	var gv := verde()
	if gv < 0:
		return true
	var cand := []
	for f in s.giocatori[gv].specie:
		if f != "arch":
			cand.append(f)
	if cand.is_empty():
		return true
	if not t.has("deciso"):
		var g := int(s.get("medea", 0))
		t.deciso = true
		s.rich = {"g": g, "tipo": "medea", "testo": "Medea (%s): grilletto facile sui dischi verdi. Spari e fai estinguere una specie di pianta?" % nome(g),
			"opz": [{"k": "gun", "v": true, "t": "Spara: si estingue una specie della pianta"}, {"k": "gun", "v": false, "t": "Non sparare"}]}
		return false
	if t.get("tutti", false):
		cand.sort_custom(func(a, b): return conta_mappa(gv, a) < conta_mappa(gv, b))
		_scrivi("  Medea spara: si estingue una specie della pianta.")
		estingui(gv, cand[0])
	return true

## Danza della pioggia (K6): Medea fa piovere su un bacino e può spostare una montagna al largo; la pianta perde un'azione.
func _t_danza(t: Dictionary) -> bool:
	var g := int(s.get("medea", -1))
	if g < 0:
		return true
	if not t.has("fase"):
		var lim := cuore_verde() if s.giocatori[g].col == "G" else cuore_scuro()
		if popolazione(g) <= lim or int(s.ris.nub) <= 0:
			return true
		var o := [{"k": "danza", "v": "no", "t": "Niente danza della pioggia"}]
		for e in s.esagoni:
			if not e.has("off") and e.b == "bacino" and e.get("d", "") == "":
				o.append({"k": "danza", "v": "pioggia", "e": int(e.id), "t": "Pioggia su %s (torna il mare; la pianta avrà un'azione in meno)" % nome_esagono(int(e.id))})
		if o.size() == 1:
			return true
		t.fase = "pioggia"
		s.rich = {"g": g, "tipo": "medea", "testo": "Medea (%s): la tua popolazione supera il limite di organi, puoi fare la danza della pioggia." % nome(g), "opz": o}
		return false
	if t.fase == "monte":
		var o2 := [{"k": "danza", "v": "fine", "t": "Nessuna erosione"}]
		for e in s.esagoni:
			if not e.has("off") and e.get("d", "") == "N":
				for x in s.esagoni:
					if x.has("off") and not x.get("cop", false) and x.get("d", "") == "":
						o2.append({"k": "danza", "v": "monte", "e": int(e.id), "a": int(x.id), "t": "Montagna da %s a %s" % [nome_esagono(int(e.id)), nome_esagono(int(x.id))]})
		if o2.size() == 1:
			return true
		t.fase = "fatto"
		s.rich = {"g": g, "tipo": "medea", "testo": "Medea: vuoi anche spostare una montagna al largo (erosione)?", "opz": o2}
		return false
	return true

func _r_danza(t: Dictionary, o: Dictionary) -> void:
	match o.v:
		"no", "fine":
			t.fase = "fatto"
		"pioggia":
			s.ris.nub = int(s.ris.nub) - 1
			s.esagoni[int(o.e)].d = "B"
			s.danza = true
			_scrivi("  Danza della pioggia: piove su %s, che torna mare." % nome_esagono(int(o.e)))
			risolvi_esagono(int(o.e))
			t.fase = "monte"
		"monte":
			s.esagoni[int(o.e)].d = ""
			s.esagoni[int(o.a)].d = "N"
			_scrivi("  Erosione: la montagna di %s finisce al largo." % nome_esagono(int(o.e)))
			t.fase = "fatto"

func _compito(x: Dictionary) -> Dictionary:
	var c: Dictionary = x.duplicate(true)
	if c.t == "ris":
		c.col = {"K": "N", "W": "B", "G": "V"}[x.col]
	return c

func _t_vento(_t: Dictionary) -> bool:
	s.vento = true
	_scrivi("  Vento forte: questo turno le zattere partono da ogni latitudine, in entrambe le direzioni.")
	return true

func _t_fine_eventi(t: Dictionary) -> bool:
	if livello() != int(t.lv):
		if pianeta():
			_scrivi("  Il clima cambia: ora è %s." % nome_livello())
		else:
			_scrivi("  Il clima cambia: ora è %s (striscia «%s»)." % [nome_livello(), DATI.riserve.strisce[striscia()].n])
	if pianeta():
		# K5e: niente serra galoppante su Marte; su Venere solo con tutti i 24 dischi in cielo
		if s.gioco == "venere" and int(s.ris.nub) + n_atm() >= 24 and not s.get("galoppante", false):
			s.galoppante = true
			_scrivi("SERRA GALOPPANTE UMIDA: tutti i dischi sono in cielo, questo è l'ultimo turno.")
		if mari() == 0:
			_punteggio_finale("mari")
		elif verde() >= 0 and s.giocatori[verde()].specie.is_empty():
			_punteggio_finale("pianta")
		return true
	if n_atm() >= 13 and not s.get("galoppante", false):
		s.galoppante = true
		_scrivi("EFFETTO SERRA GALOPPANTE: l'atmosfera è piena, questo è l'ultimo turno (il Verde ha 5 azioni).")
	return true

func _pb(t: Dictionary) -> String:
	return t.get("pb", "nub")

## Chiede a Medea dove vanno (o da dove vengono) i dischi bianchi di questo evento. true se ha chiesto.
func _chiedi_pb(t: Dictionary, testo: String) -> bool:
	var g := int(s.get("semina", s.get("medea", 0)))
	t.chiede = "pb"
	s.rich = {"g": g, "tipo": "medea", "testo": "Medea (%s): %s" % [nome(g), testo], "opz": [
		{"k": "pb", "v": "nub", "t": "Nelle nuvole (albedo %s, cuore verde %d)" % [albedo(), cuore_verde()]},
		{"k": "pb", "v": "atm", "t": "Nell'atmosfera (clima %s)" % nome_livello()}]}
	return true

func _lat_terra(lat: int, base: String) -> Array:
	var a := []
	for e in s.esagoni:
		if not e.has("off") and e.b == base and lat_esagono(int(e.id)) == lat:
			a.append(int(e.id))
	return a

func _t_clima(t: Dictionary) -> bool:
	var u: String = DATI.riserve.strisce[striscia()].u
	if not t.has("pb"):
		var bianchi := false
		for lat in t.lat:
			for i in _lat_terra(int(lat), "erba"):
				var d: String = s.esagoni[i].get("d", "")
				if (u[int(lat)] == "G" and d == "B") or (u[int(lat)] == "W" and d == ""):
					bianchi = true
		if bianchi:
			_chiedi_pb(t, "Climax: dove vanno i dischi bianchi liberati, o da dove vengono i ghiacci?")
			return false
	var pb := _pb(t)
	var foreste := 0
	var ghiacci := 0
	for lat in t.lat:
		var hs := _lat_terra(int(lat), "erba")
		var umido: bool = u[int(lat)] == "G"
		for i in hs:
			var d: String = s.esagoni[i].get("d", "")
			if (umido and d == "B") or (not umido and d == "V"):
				_libera(i, pb)
		for i in hs:
			if s.esagoni[i].get("d", "") == "":
				var col := "V" if umido else "B"
				if _preleva(col, pb):
					_degas(i, col, pb)
					if umido:
						foreste += 1
					else:
						ghiacci += 1
	_scrivi("  Climax nelle latitudini %s: %d foreste, %d ghiacci sulle erbe." % [", ".join(t.lat.map(func(x): return str(int(x)))), foreste, ghiacci])
	return true

func _t_diluvio(t: Dictionary) -> bool:
	var mari := []
	for e in s.esagoni:
		if not e.has("off") and e.b == "mare":
			mari.append(int(e.id))
	var freddo := clima() == "freddo"
	if not t.has("pb"):
		var bianchi := false
		for i in mari:
			if s.esagoni[i].get("d", "") == "B" or (freddo and DATI.riserve.strisce[striscia()].u[lat_esagono(i)] == "W"):
				bianchi = true
		if bianchi:
			_chiedi_pb(t, "Diluvio: dove vanno i dischi bianchi, o da dove vengono i ghiacci?")
			return false
	var pb := _pb(t)
	for i in mari:
		_libera(i, pb)
	if freddo:
		var u: String = DATI.riserve.strisce[striscia()].u
		for i in mari:
			var col := "V" if u[lat_esagono(i)] == "G" else "B"
			if _preleva(col, pb):
				_degas(i, col, pb)
		_scrivi("  Diluvio nel freddo: il mare si ritira, i mari diventano foreste o ghiacci.")
	else:
		_scrivi("  Diluvio: il mare sale e libera i dischi dai mari dei cratoni.")
	return true

# ---------------------------------------------------------------- frecce del serbatoio (D10)
func _hex_col(i: int, col: String) -> bool:
	var e: Dictionary = s.esagoni[i]
	if e.get("olimpo", false):
		return false
	var d: String = e.get("d", "")
	if e.has("off"):
		if e.get("cop", false):
			return false
		return d.contains(col)
	return d == col

func _sorgenti(t: Dictionary, d14: bool) -> Array:
	var o := []
	var col: String = t.col
	match t.da:
		"ox", "nub", "atm":
			if _ris_ha(t.da, col):
				o.append({"k": "ris", "r": t.da, "t": "Dalla riserva %s" % NOME_RIS[t.da]})
		"mappa":
			for i in terra():
				if _hex_col(i, col):
					o.append({"k": "esa", "e": i, "t": "Da %s (%s)" % [nome_esagono(i), NOME_BIOMA[bio(i)]]})
		"costa":
			for i in piattaforme():
				if _hex_col(i, col):
					o.append({"k": "esa", "e": i, "t": "Da %s" % nome_esagono(i)})
	if o.is_empty() and d14:
		# D14: riserva vuota, Medea prende il disco da un'altra riserva e poi da un esagono
		for r in ["ox", "nub", "atm"]:
			if r != t.da and r != t.a and _ris_ha(r, col):
				o.append({"k": "ris", "r": r, "t": "Dalla riserva %s (riserva vuota)" % NOME_RIS[r]})
		if o.is_empty():
			for e in s.esagoni:
				var i := int(e.id)
				if _hex_col(i, col) and not (t.da == "mappa" and not e.has("off")) and not (t.da == "costa" and e.has("off")):
					o.append({"k": "esa", "e": i, "t": "Da %s (riserva vuota)" % nome_esagono(i)})
	return o

func _ombra_ok(i: int) -> bool:
	var e: Dictionary = s.esagoni[i]
	if int(e.k) == 3:
		return true
	for m in terra():
		if s.esagoni[m].get("d", "") != "N":
			continue
		var v = DATI.riserve.venti.get(str(lat_esagono(m)))
		if v == null:
			continue
		var q := int(s.esagoni[m].q)
		var r := int(s.esagoni[m].r)
		var sotto := [Vector2i(q + 1, r), Vector2i(q + 1, r - 1), Vector2i(q, r + 1)] if int(v) > 0 else [Vector2i(q - 1, r), Vector2i(q, r - 1), Vector2i(q - 1, r + 1)]
		for p in sotto:
			if esagono(p.x, p.y) == i:
				return true
	return false

func _destinazioni(t: Dictionary) -> Array:
	var o := []
	var col: String = t.col
	match t.a:
		"ox", "nub", "atm":
			o.append({"k": "ris", "r": t.a, "t": "Nella riserva %s" % NOME_RIS[t.a]})
		"semi":
			o.append({"k": "ris", "r": _pb(t), "t": "Nella riserva %s" % NOME_RIS[_pb(t)]})
		"mappa":
			for i in terra():
				if _degas_ok(i, col) and (not int(t.get("ombra", 0)) or col != "B" or _ombra_ok(i)):
					var d: String = s.esagoni[i].get("d", "")
					o.append({"k": "esa", "e": i, "t": "Su %s (%s%s)" % [nome_esagono(i), NOME_BIOMA[bio(i)], ", libera il disco " + NOME_DISCO[d] if d != "" else ""]})
		"costa":
			for i in piattaforme():
				if _degas_ok(i, col):
					o.append({"k": "esa", "e": i, "t": "Su %s" % nome_esagono(i)})
	return o

func _t_ris(t: Dictionary) -> bool:
	var g := int(s.get("medea", 0))
	if not t.has("via"):
		t.via = true
		if not _cond_ok(t.get("cond", "")):
			_scrivi("  Freccia %s: annullata (serve %s)." % [_testo_freccia(t), NOME_COND[t.cond]])
			return true
	if t.col == "B" and not t.has("pb") and (t.a == "semi" or t.a == "mappa" or t.da == "mappa" or t.da == "costa"):
		_chiedi_pb(t, "%s: dove vanno i dischi bianchi (o da dove li prendi)?" % _testo_freccia(t))
		return false
	if int(t.get("gun", 0)) and not t.has("tutti"):
		var n := _sorgenti(t, false).size()
		if t.da in ["ox", "nub", "atm"]:
			n = _ris_conta(t.da, t.col)
		if n <= 1:
			t.tutti = false
		else:
			t.chiede = "gun"
			s.rich = {"g": g, "tipo": "medea", "testo": "Medea (%s): grilletto facile! %s. Sposti tutti i dischi (%d) o uno solo?" % [nome(g), _testo_freccia(t), n],
				"opz": [{"k": "gun", "v": true, "t": "Spara: sposta tutti i dischi (%d)%s" % [n, ", poi passi la carta Medea" if _rimbalzo() else ""]},
					{"k": "gun", "v": false, "t": "Sposta un solo disco"}]}
			return false
	if not t.has("n"):
		if t.get("tutti", false):
			t.n = _ris_conta(t.da, t.col) if t.da in ["ox", "nub", "atm"] else _sorgenti(t, false).size()
			if _rimbalzo():
				_dopo({"t": "rimbalzo"})
		else:
			t.n = 1
		t.fatti = 0
	while int(t.n) > 0:
		if not t.has("src"):
			var cs := _sorgenti(t, not t.get("tutti", false))
			if cs.is_empty():
				t.n = 0
				break
			if cs.size() == 1 or t.get("tutti", false):
				t.src = cs[0]
			else:
				t.chiede = "src"
				s.rich = {"g": g, "tipo": "medea", "testo": "Medea (%s): %s. Da dove prendi il disco %s?" % [nome(g), _testo_freccia(t), NOME_DISCO[t.col]], "opz": cs}
				return false
		if not t.has("dst"):
			var ds := _destinazioni(t)
			# non si rimette un disco nello stesso posto
			if t.src.k == "esa":
				ds = ds.filter(func(x): return not (x.k == "esa" and int(x.e) == int(t.src.e)))
			if ds.is_empty():
				t.erase("src")
				t.n = 0
				break
			if ds.size() == 1:
				t.dst = ds[0]
			else:
				t.chiede = "dst"
				s.rich = {"g": g, "tipo": "medea", "testo": "Medea (%s): %s. Dove metti il disco %s?" % [nome(g), _testo_freccia(t), NOME_DISCO[t.col]], "opz": ds}
				return false
		_sposta_disco(t)
		if pianeta():
			controlla_tutto()
		t.erase("src")
		t.erase("dst")
		t.n = int(t.n) - 1
		t.fatti = int(t.fatti) + 1
	if int(t.fatti) == 0:
		_scrivi("  Freccia %s: nessun disco da spostare." % _testo_freccia(t))
	else:
		_scrivi("  Freccia %s: %d disc%s spostat%s." % [_testo_freccia(t), int(t.fatti), "o" if int(t.fatti) == 1 else "hi", "o" if int(t.fatti) == 1 else "i"])
	return true

func _rimbalzo() -> bool:
	for p in s.giocatori:
		if p.col == "G":
			return s.giocatori.size() > 1
	return false

func _testo_freccia(t: Dictionary) -> String:
	return "disco %s da %s a %s" % [NOME_DISCO[t.col], NOME_RIS[t.da].to_lower() if t.da in ["ox", "nub", "atm"] else NOME_RIS[t.da], NOME_RIS[t.a].to_lower() if t.a in ["ox", "nub", "atm"] else NOME_RIS[t.a]]

func _sposta_disco(t: Dictionary) -> void:
	var col: String = t.col
	var pb := _pb(t)
	var src: Dictionary = t.src
	if src.k == "ris":
		_ris_togli(src.r, col)
	else:
		var i := int(src.e)
		var e: Dictionary = s.esagoni[i]
		if e.has("off"):
			if col == "V":
				e.d = "N"
			else:
				if e.d == "NV":
					_ris_metti("V", "")
				e.d = ""
		else:
			e.d = ""
	var dst: Dictionary = t.dst
	if dst.k == "ris":
		_ris_metti(col, dst.r)
	else:
		_degas(int(dst.e), col, pb)

func _t_rimbalzo(t: Dictionary) -> bool:
	if t.get("fatto", false):
		return true
	var g := int(s.get("medea", 0))
	var o := []
	for h in s.giocatori.size():
		if h != g:
			o.append({"k": "dai", "g": h, "t": "Dai la carta Medea a %s" % nome(h)})
	if o.size() == 1:
		_r_medea(t, o[0])
		return true
	t.chiede = "dai"
	s.rich = {"g": g, "tipo": "medea", "testo": "Medea (%s): hai sparato, ora devi cedere la carta Medea (rimbalzo). A chi?" % nome(g), "opz": o}
	return false

func _r_medea(t: Dictionary, o: Dictionary) -> void:
	match o.k:
		"pb":
			t.pb = o.v
		"gun":
			t.tutti = o.v
			if o.v:
				_scrivi("  Medea spara: grilletto facile su tutti i dischi.")
		"esa", "ris":
			if t.get("chiede", "") == "src":
				t.src = o
			else:
				t.dst = o
		"dai":
			s.medea = int(o.g)
			_scrivi("  Rimbalzo: la carta Medea passa a %s." % nome(int(o.g)))
			t.fatto = true
	t.erase("chiede")

# ---------------------------------------------------------------- taglia e kiwi
func _t_taglia(t: Dictionary) -> bool:
	var g := int(t.g)
	var sp = specie(g, t.f)
	if sp == null:
		return true
	var tg := taglia(sp)
	var o := [{"k": "resta", "v": tg, "t": "%s: restano di taglia %d" % [NOME_FORMA_PL[t.f], tg]}]
	if tg < 6:
		o.append({"k": "cresce", "v": tg + 1, "t": "%s: crescono a taglia %d%s" % [NOME_FORMA_PL[t.f], tg + 1, _effetto_taglia(g, sp, tg + 1)]})
	if tg > 1 and not s.giocatori[g].get("auto", false):
		o.append({"k": "cala", "v": tg - 1, "t": "%s: rimpiccioliscono a taglia %d" % [NOME_FORMA_PL[t.f], tg - 1]})
	s.rich = {"g": g, "tipo": "taglia", "testo": "Taglia %s (ora %d): più grandi disperdono più lontano e vincono le contese di taglia." % [DEI[t.f], tg], "opz": o, "f": t.f}
	return false

func _effetto_taglia(g: int, sp: Dictionary, nt: int) -> String:
	var perse := []
	for m in sp.mut:
		if m.p and int(orient(m).max) < nt:
			perse.append(nome_mut(m))
	var t := ""
	if not perse.is_empty():
		t += " (perdono «%s»)" % "», «".join(perse)
	if max_genotipo(sp) < nt:
		if _kiwi_possibile(g, sp.f):
			t += " (diventano un kiwi: forma dell'archetipo)"
		else:
			t += " (troppo grandi per il genotipo: si estinguono!)"
	return t

func _kiwi_possibile(g: int, f: String) -> bool:
	return f != "arch" and specie(g, "arch") == null and conta_mappa(g, "arch") == 0

func _r_taglia(t: Dictionary, o: Dictionary) -> void:
	var g := int(t.g)
	var sp = specie(g, t.f)
	if sp == null or o.k == "resta":
		return
	sp.taglia = int(o.v)
	_scrivi("  %s passano a taglia %d." % [ART_PL_M[t.f], int(o.v)])
	if typeof(sp.gen) == TYPE_STRING and sp.gen == "marino" and not specie(g, "arch"):
		# C2g: il primo cambio di taglia gira la carta sul lato terrestre (kiwi)
		var pg: Dictionary = s.giocatori[g]
		pg.specie.erase(t.f)
		sp.f = "arch"
		sp.gen = "arch"
		pg.specie["arch"] = sp
		for e in s.esagoni:
			for ruolo in RUOLI:
				for c in e[ruolo]:
					if int(c.g) == g and c.f == t.f:
						c.f = "arch"
		_scrivi("  L'archetipo marino di %s esce dal mare: ora è un archetipo di terra." % nome(g))
		controlla_tutto()
		return
	_verifica_taglia(g, t.f)
	controlla_tutto()
	_estinzioni()

func _verifica_taglia(g: int, f: String) -> void:
	var sp = specie(g, f)
	if sp == null:
		return
	var tg := taglia(sp)
	for m in sp.mut.duplicate():
		if m.p and int(orient(m).max) < tg:
			if sp.pers.has(m.u):
				m.piu = []
				m.mostro = ""
				_scrivi("    «%s» perde i suoi organi (resta nella personalità)." % nome_mut(m))
			else:
				_scarta_mut(g, sp, m)
				_scrivi("    «%s» non regge la nuova taglia e viene scartata." % nome_mut(m))
	if max_genotipo(sp) < tg:
		if _kiwi_possibile(g, f):
			_kiwi(g, f)
		else:
			_scrivi("    Il genotipo non regge la taglia %d." % tg)
			estingui(g, f)

func _kiwi(g: int, f: String) -> void:
	var p: Dictionary = s.giocatori[g]
	var sp: Dictionary = p.specie[f]
	var od: Dictionary = MUT[int(sp.gen.c)][sp.gen.o]
	if int(od.fossile):
		p.archivio.append("m%d%s" % [int(sp.gen.c), sp.gen.o])
	else:
		s.scarti[MUT[int(sp.gen.c)].mazzo].append(int(sp.gen.c))
	p.archivio.erase("arch")
	p.specie.erase(f)
	sp.gen = "arch"
	sp.f = "arch"
	p.specie["arch"] = sp
	for e in s.esagoni:
		for ruolo in RUOLI:
			for c in e[ruolo]:
				if int(c.g) == g and c.f == f:
					c.f = "arch"
	for q in s.giocatori:
		for k in q.specie:
			for m in q.specie[k].mut:
				for x in m.get("osp", []):
					if int(x.g) == g and x.f == f:
						x.f = "arch"
	_scrivi("  Kiwi! %s di %s perdono la loro forma e tornano archetipi (con organi e mutazioni)." % [ART_PL[f], nome(g)])

# ================================================================ scelte
## Applica la scelta k (indice fra s.rich.opz) del giocatore g. Restituisce false se non è il suo turno.
func scegli(g: int, k: int) -> bool:
	if s.rich.is_empty() or (int(s.rich.g) != g and int(s.rich.get("per", -1)) != g):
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
		"medea":
			if t.t == "danza":
				_r_danza(t, scelta)
			elif t.t == "pianta_gun":
				t.tutti = scelta.v
			else:
				_r_medea(t, scelta)
	avanza()
	return true

func chi_sceglie() -> int:
	if s.rich.is_empty():
		return -1
	return int(s.rich.g)
