class_name GenMotore
extends RefCounted
## Motore di Bios: Genesis (seconda edizione). Lo stato è un dizionario JSON (s); le decisioni passano da s.rich
## (chi sceglie, tipo, opzioni) e scegli(k). Tutto il resto procede da solo con la coda dei compiti (s.coda).

const D = preload("res://scripts/genesis/gen_dati.gd")

var s := {}
var rng := RandomNumberGenerator.new()

# ================================================================ preparazione
## cfg: {giocatori: [{col, nome, ia, liv}], seme, corta (partita corta), macro (variante macro C4)}
func nuova(cfg: Dictionary) -> void:
	rng.seed = int(cfg.get("seme", randi()))
	var gg := []
	var n: int = cfg.giocatori.size()
	for x in cfg.giocatori:
		gg.append({"col": x.col, "nome": x.nome, "ia": bool(x.get("ia", false)), "liv": int(x.get("liv", 2)),
			"pool": {"R": 0, "Y": 0, "G": 0, "B": 0}, "bionti": 3 if n >= 4 else 4, "par_libero": true, "trofei": 0,
			"medea": false, "ent": 1, "genesi": x.get("genesi", {})})
	for p in gg:
		p.pool[p.col] = 1
	s = {"gioco": "genesis", "giocatori": gg, "turno": 0, "fase": "", "eventi": [], "scarti": [], "cor": [],
		"clima_st": [], "clima": "C", "ozono": false, "acqua": false, "crisi": false, "attive": [false, false, false, false],
		"righe": [[], [], [], []], "rif": {}, "mazzi_rif": [[], [], [], []], "mazzi_mut": [[], [], [], []],
		"macro_pub": [0, 1, 2, 3, 4, 5, 6, 7], "org": {}, "nid": 1, "ordine": [], "diario": [], "rich": {}, "coda": [],
		"fine": false, "armageddon": false, "classifica": [], "storia": [], "dadi": [], "macro_var": bool(cfg.get("macro", false)),
		"corta": bool(cfg.get("corta", false)), "campagna": bool(cfg.get("campagna", false)), "perche": ""}
	# mazzo degli eventi: 3 adeani su 6, poi archeano, poi proterozoico meno l'ultima carta (4 nella partita corta)
	var ad := [37, 38, 39, 40, 41, 42]
	var ar := [43, 44, 45, 46, 47, 48, 49]
	var pr := [50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60]
	_mescola(ad)
	_mescola(ar)
	_mescola(pr)
	ad = ad.slice(0, 3)
	var mazzo: Array = ad + ar + pr
	for i in (4 if s.corta else 1):
		mazzo.pop_back()
	s.eventi = mazzo
	# rifugi per terra
	for i in D.RIFUGI.size():
		s.mazzi_rif[int(D.RIFUGI[i].riga)].append(i)
	for r in 4:
		_mescola(s.mazzi_rif[r])
	# mutazioni: 4 mazzi da 5
	var mu := range(20)
	_mescola(mu)
	for r in 4:
		s.mazzi_mut[r] = mu.slice(r * 5, r * 5 + 5)
	_scrivi("Inizia Bios: Genesis. %d giocatori, %d eventi." % [n, mazzo.size()])
	s.coda = [{"t": "turno"}]
	_avanza()

func _mescola(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t

func copia() -> GenMotore:
	var c := GenMotore.new()
	c.s = s.duplicate(true)
	c.rng.seed = rng.seed
	c.rng.state = rng.state
	return c

func salva_stato() -> Dictionary:
	var d := s.duplicate(true)
	d.rng_seme = str(rng.seed)
	d.rng_stato = str(rng.state)
	return d

func carica_stato(d: Dictionary) -> void:
	s = GenMotore.intero(d.duplicate(true))
	rng.seed = int(str(d.get("rng_seme", "1")))
	rng.state = int(str(d.get("rng_stato", "1")))

## Il JSON trasforma gli interi in float: li riporta interi (le chiavi dei dizionari restano stringhe).
static func intero(v):
	if v is float and v == floorf(v):
		return int(v)
	if v is Array:
		var a := []
		for x in v:
			a.append(intero(x))
		return a
	if v is Dictionary:
		var d := {}
		for k in v:
			d[k] = intero(v[k])
		return d
	return v

func _scrivi(t: String) -> void:
	s.diario.append(t)
	if s.diario.size() > 400:
		s.diario = s.diario.slice(-300)

func nome(g: int) -> String:
	return str(s.giocatori[g].nome)

func col(g: int) -> String:
	return str(s.giocatori[g].col)

func g_di_col(c: String) -> int:
	for g in s.giocatori.size():
		if s.giocatori[g].col == c:
			return g
	return -1

func chi_sceglie() -> int:
	if s.fine or s.rich.is_empty():
		return -1
	return int(s.rich.g)

func limite_pool() -> int:
	return 12 / s.giocatori.size()

func dado() -> int:
	return rng.randi_range(1, 6)

func tira(n: int) -> Array:
	var a := []
	for i in n:
		a.append(dado())
	a.sort()
	return a

# ================================================================ catalizzatori
func dai_cat(g: int, c: String, n := 1) -> void:
	if g < 0 or n <= 0:
		return
	var p: Dictionary = s.giocatori[g].pool
	var lim := limite_pool()
	var persi := 0
	for i in n:
		if int(p[c]) < lim:
			p[c] = int(p[c]) + 1
		else:
			persi += 1
	# ogni due che non entrano, uno di un altro colore sotto il limite
	for i in persi / 2:
		var best := ""
		for c2 in D.COLORI:
			if int(p[c2]) < lim and (best == "" or int(p[c2]) < int(p[best])):
				best = c2
		if best != "":
			p[best] = int(p[best]) + 1

func tot_cat(g: int) -> int:
	var t := 0
	for c in D.COLORI:
		t += int(s.giocatori[g].pool[c])
	return t

## Si può pagare un catalizzatore del colore c (camaleonte: uno qualsiasi; chemioselettività: due uguali)?
func pagabile(g: int, c: String, cam := false) -> bool:
	var p: Dictionary = s.giocatori[g].pool
	if c == "*" or cam:
		return tot_cat(g) >= 1
	if int(p[c]) >= 1:
		return true
	for c2 in D.COLORI:
		if int(p[c2]) >= 2:
			return true
	return false

func paga(g: int, c: String, cam := false) -> bool:
	var p: Dictionary = s.giocatori[g].pool
	if c != "*" and int(p[c]) >= 1:
		p[c] = int(p[c]) - 1
		return true
	if c == "*" or cam:
		var best := ""
		for c2 in D.COLORI:
			if int(p[c2]) >= 1 and (best == "" or int(p[c2]) > int(p[best])):
				best = c2
		if best == "":
			return false
		p[best] = int(p[best]) - 1
		return true
	var b2 := ""
	for c2 in D.COLORI:
		if int(p[c2]) >= 2 and (b2 == "" or int(p[c2]) > int(p[b2])):
			b2 = c2
	if b2 == "":
		return false
	p[b2] = int(p[b2]) - 2
	return true

# ================================================================ organismi
func _nuovo_id() -> String:
	var i := "o%d" % int(s.nid)
	s.nid = int(s.nid) + 1
	return i

func org(id: String) -> Dictionary:
	return s.org.get(id, {})

func organismi_di(g: int) -> Array:
	## organismi nel tableau di g (batteri e macroorganismi), nell'ordine
	var a := []
	for id in s.org:
		var o: Dictionary = s.org[id]
		if int(o.tab) == g and o.tipo != "par":
			a.append(id)
	return a

func micro(o: Dictionary) -> bool:
	return o.tipo == "bat" or o.tipo == "par"

func lato_mut(m: Dictionary) -> Array:
	var d: Dictionary = D.MUTAZIONI[int(m.c)]
	return d.ab if m.p else d.aa

func nome_mut(m: Dictionary) -> String:
	var d: Dictionary = D.MUTAZIONI[int(m.c)]
	return str(d.b if m.p else d.a)

func dati_macro(o: Dictionary) -> Dictionary:
	return D.MACRO[int(o.mac.i)]["t" if o.mac.terr else "m"]

func nome_org(o: Dictionary) -> String:
	if o.is_empty():
		return "?"
	if o.tipo == "bat":
		return str(D.RIFUGI[int(o.card)].b)
	if o.tipo == "par":
		return str(D.PARASSITI[o.pc][int(o.lato)].n)
	return str(dati_macro(o).n)

## Bionti presenti nell'organismo (per i macro: trofico ed endosimbionti), come indici di giocatore.
func bionti_org(o: Dictionary) -> Array:
	if o.tipo == "mac":
		var a := []
		if int(o.mac.trof) >= 0:
			a.append(int(o.mac.trof))
		for c in D.COLORI:
			if int(o.mac.endo[c]) >= 0:
				a.append(int(o.mac.endo[c]))
		return a
	return o.bionti.duplicate()

func cromosomi(o: Dictionary) -> Dictionary:
	var k := {"R": 0, "Y": 0, "G": 0, "B": 0}
	if o.tipo == "mac":
		var dm := dati_macro(o)
		for i in 4:
			k[D.COLORI[i]] += int(dm.sis[i])
		for i in dm.org.size():
			if o.mac.org[i]:
				k[dm.org[i][0]] += 1
		for g in bionti_org(o):
			k[col(g)] += 1
		return k
	for c in o.get("cubi", []):
		k[c] += 1
	for c in o.get("mal", []):
		k[c.col] += 1
	for g in o.bionti:
		k[col(g)] += 1
	for m in o.mut:
		if m.base:
			k[D.MUTAZIONI[int(m.c)].col] += 1
		if m.p and m.piu:
			k[D.MUTAZIONI[int(m.c)].piu] += 1
	return k

func abil(o: Dictionary, a: String) -> int:
	var n := 0
	if o.tipo == "mac":
		var dm := dati_macro(o)
		for i in dm.org.size():
			if o.mac.org[i]:
				n += (dm.org[i][2] as Array).count(a)
		for c in D.COLORI:
			if int(o.mac.endo[c]) >= 0:
				n += (dm.endo[c] as Array).count(a)
		return n
	for m in o.mut:
		if a == "fis" and int(m.get("t", 0)) >= int(s.turno):
			continue
		n += lato_mut(m).count(a)
	if a == "inq" and o.tipo == "par" and D.PARASSITI[o.pc][int(o.lato)].get("inq", false):
		n += 1
	return n

## Cubetti dell'organismo (non bionti): quelli contano per i punti e per i dadi.
func n_cubi(o: Dictionary) -> int:
	if o.tipo == "mac":
		var dm := dati_macro(o)
		var t := 0
		for x in dm.sis:
			t += int(x)
		for f in o.mac.org:
			if f:
				t += 1
		return t
	var t2: int = o.get("cubi", []).size() + o.get("mal", []).size()
	for m in o.mut:
		t2 += (1 if m.base else 0) + (1 if m.p and m.piu else 0)
	return t2

## Giocatore che controlla l'organismo (per i parassiti, il proprietario della carta).
func controllo(o: Dictionary) -> int:
	if o.tipo == "par":
		return int(o.own)
	return int(o.tab)

func riga_casa(o: Dictionary) -> int:
	if o.tipo == "par":
		var h := org(o.ospite)
		return riga_casa(h) if not h.is_empty() else 1
	if o.tipo == "mac":
		return 3 if o.mac.terr else 1
	return int(o.home)

## Il pool da cui spende e in cui guadagna l'organismo: quello del tableau in cui si trova.
func pool_di(o: Dictionary) -> int:
	if o.tipo == "par":
		var h := org(o.ospite)
		return pool_di(h) if not h.is_empty() else int(o.own)
	return int(o.tab)

func colore_cat(o: Dictionary) -> String:
	if o.tipo == "par":
		return str(o.pc)
	if o.tipo == "bat":
		return str(D.RIFUGI[int(o.card)].col)
	return col(int(o.tab))

# ================================================================ righe, entropia, wantonness
func righe_ok(g: int) -> Array:
	var ok := [false, false, false, false]
	for r in 4:
		if s.attive[r]:
			ok[r] = true
	for r in 4:
		for rid in s.righe[r]:
			if (s.rif[rid].ob as Array).has(g):
				ok[r] = true
	var spora := false
	for id in s.org:
		var o: Dictionary = s.org[id]
		if bionti_org(o).has(g):
			ok[riga_casa(o)] = true
			if o.tipo != "mac" and abil(o, "spo") > 0:
				spora = true
	if spora:
		ok = [true, true, true, true]
	return ok

func bionti_su_rifugi(g: int) -> int:
	var n := 0
	for r in 4:
		for rid in s.righe[r]:
			n += (s.rif[rid].ob as Array).count(g)
	return n

func calcola_entropia(g: int) -> int:
	var best := 0
	for id in s.org:
		var o: Dictionary = s.org[id]
		if bionti_org(o).has(g):
			best = maxi(best, int(cromosomi(o).G))
	return 1 if best == 0 else best + 1

func wanton(g: int) -> int:
	var n := 0
	for id in s.org:
		var o: Dictionary = s.org[id]
		if micro(o) and o.bionti.has(g):
			n += abil(o, "hgt")
	return n

func n_organismi(g: int) -> int:
	return organismi_di(g).size()

# ================================================================ ciclo dei compiti
func _avanza() -> void:
	var guardia := 0
	while s.rich.is_empty() and not s.fine and not s.coda.is_empty():
		guardia += 1
		if guardia > 5000:
			push_error("Genesis: troppi passi")
			return
		var t: Dictionary = s.coda.pop_front()
		_esegui(t)

func _esegui(t: Dictionary) -> void:
	match t.t:
		"turno": _inizio_turno()
		"evento": _fase_eventi()
		"gaia": _chiedi_gaia(int(t.g))
		"gaia_esito": _esito_gaia()
		"assegna": _chiedi_assegna(int(t.g))
		"autocat": _fase_autocat()
		"rif": _autocat(str(t.rid))
		"darwin": _fase_darwin()
		"acquisti": _chiedi_acquisti(int(t.g))
		"trofici": _fase_trofici()
		"sbarco": _chiedi_sbarco(int(t.g), str(t.id))
		"affollati": _affollati()
		"fine_turno": _fine_turno()

func _inizio_turno() -> void:
	if s.eventi.is_empty():
		_fine_partita()
		return
	s.turno = int(s.turno) + 1
	for g in s.giocatori.size():
		s.giocatori[g].ent = calcola_entropia(g)
	s.coda = [{"t": "evento"}]

func _metti_coda_turno() -> void:
	for g in s.ordine:
		s.coda.append({"t": "assegna", "g": g})
	s.coda.append({"t": "autocat"})
	s.coda.append({"t": "darwin"})
	for g in s.ordine:
		s.coda.append({"t": "acquisti", "g": g})
	s.coda.append({"t": "trofici"})
	s.coda.append({"t": "fine_turno"})

# ================================================================ fase 1: eventi
func _fase_eventi() -> void:
	s.fase = "eventi"
	var carte := []
	var c := int(s.eventi.pop_front())
	carte.append(c)
	while D.EVENTI[c].get("scossa", false) and not s.eventi.is_empty():
		c = int(s.eventi.pop_front())
		carte.append(c)
	s.cor = carte
	for x in carte:
		s.scarti.append(x)
	var princ := -1
	for x in carte:
		if not D.EVENTI[x].get("scossa", false):
			princ = x
	var era: int = D.EVENTI[carte[0]].era
	_scrivi("— Turno %d (%s): %s." % [int(s.turno), D.ERA_NOME[era], ", ".join(carte.map(func(x): return D.EVENTI[x].n))])
	for x in carte:
		if D.EVENTI[x].get("scossa", false) and s.acqua:
			s.acqua = false
			_scrivi("La scossa riavvia la tettonica: finisce il mondo d'acqua tropicale.")
	# ordine dei giocatori
	if princ >= 0:
		var ordc: Array = (D.EVENTI[princ].o as Array).duplicate()
		for cc in D.COLORI:
			if not ordc.has(cc):
				ordc.append(cc)
		var ordg := []
		for cc in ordc:
			var g := g_di_col(cc)
			if g >= 0:
				ordg.append(g)
		# primo giocatore «sfrenato»: chi ha più HGT di tutti si mette per primo
		var best := -1
		var bv := 0
		var pari := false
		for g in ordg:
			var w := wanton(g)
			if w > bv:
				bv = w
				best = g
				pari = false
			elif w == bv and w > 0:
				pari = true
		if best >= 0 and not pari and ordg[0] != best:
			ordg.erase(best)
			ordg.push_front(best)
			_scrivi("%s è il più sfrenato (HGT) e gioca per primo." % nome(best))
		s.ordine = ordg
		# terre attive
		var t: Array = D.EVENTI[princ].t
		for r in 4:
			s.attive[r] = bool(t[r])
		if s.acqua:
			s.attive[3] = false
	elif s.ordine.is_empty():
		s.ordine = range(s.giocatori.size())
	# rimescolo dei mazzi mutazione accanto alle terre attive
	for r in 4:
		if s.attive[r] and s.mazzi_mut[r].size() > 1:
			s.mazzi_mut[r].append(s.mazzi_mut[r].pop_front())
	# icone: X e O2 si sommano su tutte le carte e si applicano alla prima occorrenza
	var tot_x := 0
	var tot_o := 0
	for x in carte:
		tot_x += (D.EVENTI[x].i as Array).count("X")
		tot_o += (D.EVENTI[x].i as Array).count("O2")
	var x_fatto := false
	var o_fatto := false
	var buco := false
	for x in carte:
		if (D.EVENTI[x].i as Array).has("buco_ozono"):
			buco = true
	for x in carte:
		var scudo := (D.EVENTI[x].i as Array).has("scudo_cometa")
		for ic in D.EVENTI[x].i:
			match ic:
				"cielo": _nuovo_rifugio(true)
				"terra": _nuovo_rifugio(false)
				"flagello": _flagello(scudo)
				"X":
					if not x_fatto:
						x_fatto = true
						_estremofili(tot_x, scudo)
				"O2":
					if not o_fatto:
						o_fatto = true
						_picco_o2(tot_o, -1, "")
				"cancro": _cancro()
				"siccita": _siccita()
				"caldo", "freddo":
					s.clima_st.append("W" if ic == "caldo" else "C")
					s.clima = "W" if ic == "caldo" else "C"
				"ozono":
					s.ozono = true
					_scrivi("Si forma lo strato d'ozono: da ora gli eventi UV non contano.")
				"mondo_acqua":
					s.acqua = true
					s.attive[3] = false
					_scrivi("Mondo d'acqua tropicale: i continenti sono spenti fino alla prossima scossa.")
				_:
					if str(ic).begins_with("uv"):
						if s.ozono and not buco:
							_scrivi("UV ignorati: c'è lo strato d'ozono.")
						else:
							_uv(int(str(ic).substr(2)))
	# Armageddon: le ultime quattro icone del clima uguali (tre caldi con il mondo d'acqua)
	if _armageddon():
		for g in s.ordine:
			s.coda.append({"t": "gaia", "g": g})
		s.coda.append({"t": "gaia_esito"})
		s.voti = {}
	_metti_coda_turno()

func _armageddon() -> bool:
	var st: Array = s.clima_st
	if s.acqua and st.size() >= 3 and st.slice(-3) == ["W", "W", "W"]:
		return true
	if st.size() < 4:
		return false
	var u: Array = st.slice(-4)
	return u == ["W", "W", "W", "W"] or u == ["C", "C", "C", "C"]

func _nuovo_rifugio(cielo: bool) -> void:
	var ordine := [0, 1, 2, 3] if cielo else [3, 2, 1, 0]
	for r in ordine:
		if not s.attive[r]:
			continue
		if r == 3 and s.acqua:
			continue
		if s.mazzi_rif[r].is_empty():
			continue
		var id := int(s.mazzi_rif[r].pop_front())
		var rid := "r%d" % id
		s.rif[rid] = {"id": id, "riga": r, "oc": [], "ob": [], "dis": (D.RIFUGI[id].manna as Array).duplicate(), "enz": []}
		s.righe[r].append(rid)
		_scrivi("Nuovo rifugio (%s): %s." % [D.RIGHE[r], D.RIFUGI[id].n])
		return

func _flagello(scudo: bool) -> void:
	for r in 4:
		for rid in (s.righe[r] as Array).duplicate():
			var f: Dictionary = s.rif[rid]
			var d: Dictionary = D.RIFUGI[int(f.id)]
			if d.get("res", false) or (scudo and r == 0):
				continue
			if not f.enz.is_empty():
				f.enz.pop_back()
				continue
			var tolto := false
			for c in d.ger:
				if f.dis.has(c):
					f.dis.erase(c)
					tolto = true
					break
				if f.oc.has(c):
					f.oc.erase(c)
					tolto = true
					break
			if f.dis.is_empty() and f.oc.is_empty():
				_togli_rifugio(rid, "deserto")

func _togli_rifugio(rid: String, perche: String) -> void:
	var f: Dictionary = s.rif[rid]
	for g in f.ob:
		s.giocatori[int(g)].bionti = int(s.giocatori[int(g)].bionti) + 1
	s.righe[int(f.riga)].erase(rid)
	s.rif.erase(rid)
	if perche == "deserto":
		_scrivi("%s resta senza manna e scompare." % D.RIFUGI[int(f.id)].n)

func _estremofili(n: int, scudo: bool) -> void:
	_scrivi("Crisi degli estremofili di forza %d." % n)
	for id in s.org.keys():
		if not s.org.has(id):
			continue
		var o: Dictionary = s.org[id]
		if scudo and riga_casa(o) == 0:
			continue
		var sc: int = int(cromosomi(o).R) + abil(o, "cal")
		if n > sc:
			atrofia(id, n - sc, "calore")

## Picco d'ossigeno su tutti (src < 0) o, per l'inquinamento, sugli altri organismi della stessa riga.
func _picco_o2(n: int, riga: int, src: String) -> void:
	if n <= 0:
		return
	if src == "":
		_scrivi("Picco d'ossigeno di forza %d." % n)
	for id in s.org.keys():
		if not s.org.has(id) or id == src:
			continue
		var o: Dictionary = s.org[id]
		if riga >= 0 and riga_casa(o) != riga:
			continue
		var vit: int = (o.get("ant", []) as Array).count("G")
		var sc: int = int(cromosomi(o).G) + abil(o, "o2") + vit
		var danni := n - sc
		while danni > 0 and not (o.get("ant", []) as Array).is_empty():
			# gli antiossidanti si consumano: prima quelli non verdi
			var a: Array = o.ant
			var k := -1
			for i in a.size():
				if a[i] != "G":
					k = i
			if k < 0:
				k = a.size() - 1
			a.remove_at(k)
			danni -= 1
		if danni > 0:
			atrofia(id, danni, "ossigeno")

func _uv(lim: int) -> void:
	_scrivi("Radiazione UV: al massimo %d mutazioni od organi per organismo." % lim)
	for id in s.org.keys():
		if not s.org.has(id):
			continue
		var o: Dictionary = s.org[id]
		if o.tipo == "mac":
			if abil(o, "uv") > 0:
				continue
			var dm := dati_macro(o)
			var pieni := []
			for i in dm.org.size():
				if o.mac.org[i]:
					pieni.append(i)
			# perde prima gli organi senza abilità
			pieni.sort_custom(func(a, b): return (dm.org[a][2] as Array).size() < (dm.org[b][2] as Array).size())
			while pieni.size() > lim:
				var i: int = pieni.pop_front()
				o.mac.org[i] = false
		else:
			while o.mut.size() > lim:
				var k := _mut_peggiore(o, abil(o, "imm") == 0)
				_scarta_mut(id, k)
	_pulisci()

## Indice della mutazione meno preziosa (sane prima delle malate se serve).
func _mut_peggiore(o: Dictionary, sane_prima: bool) -> int:
	var best := -1
	var bv := 1e9
	for i in o.mut.size():
		var m: Dictionary = o.mut[i]
		var malata: bool = not m.base or (m.p and not m.piu)
		var v := lato_mut(m).size() * 2.0 + (3.0 if m.p else 0.0)
		if sane_prima and malata:
			v += 100.0
		if v < bv:
			bv = v
			best = i
	return best

func _cancro() -> void:
	for id in s.org.keys():
		if not s.org.has(id):
			continue
		var o: Dictionary = s.org[id]
		if o.tipo != "mac":
			continue
		var n_org := 0
		for f in o.mac.org:
			if f:
				n_org += 1
		var dd := tira(n_org + 2 * bionti_org(o).size())
		var soglia := 6 if abil(o, "can") > 0 else 5
		var err := 0
		var uno := 0
		for v in dd:
			if v >= soglia:
				err += 1
			if v == 1:
				uno += 1
		var g := int(o.tab)
		for i in uno:
			var best := "R"
			for c in D.COLORI:
				if int(s.giocatori[g].pool[c]) < int(s.giocatori[g].pool[best]):
					best = c
			dai_cat(g, best)
		var ecc: int = err - int(cromosomi(o).B)
		_scrivi("Cancro su %s: %s." % [nome_org(o), str(dd)])
		if ecc > 0:
			atrofia(id, ecc, "cancro")

func _siccita() -> void:
	for id in s.org.keys():
		if not s.org.has(id):
			continue
		var o: Dictionary = s.org[id]
		if o.tipo == "mac" and o.mac.terr and abil(o, "sic") == 0:
			atrofia(id, 1, "siccità")

# ================================================================ Gaia e Medea
func _chiedi_gaia(g: int) -> void:
	s.rich = {"g": g, "tipo": "gaia", "testo": "Armageddon! Le ultime icone del clima sono uguali: voti Gaia (si salva la Terra) o Medea (la partita finisce)?",
		"opz": [{"t": "Gaia: salviamo la Terra", "k": "gaia"}, {"t": "Medea: la partita finisce (perdi metà dei punti)", "k": "medea"}]}

func _esito_gaia() -> void:
	var medea := false
	for g in s.voti:
		if s.voti[g] == "medea":
			medea = true
			s.giocatori[int(g)].medea = true
	if medea:
		s.armageddon = true
		_scrivi("Armageddon: qualcuno ha votato Medea. La partita finisce dopo questo turno.")
	else:
		_scrivi("Tutti votano Gaia: Armageddon scongiurato. Ognuno paga un catalizzatore o subisce un'atrofia.")
		for g in s.giocatori.size():
			if tot_cat(g) > 0:
				paga(g, "*")
			else:
				var ids := organismi_di(g)
				if not ids.is_empty():
					atrofia(ids[0], 1, "Gaia")

# ================================================================ fase 2: assegnazione
func _chiedi_assegna(g: int) -> void:
	s.fase = "assegna"
	var o := opz_assegna(g)
	s.rich = {"g": g, "tipo": "assegna", "testo": "%s: assegna bionti e catalizzatori." % nome(g), "opz": o}

func opz_assegna(g: int) -> Array:
	var o := []
	var p: Dictionary = s.giocatori[g]
	var ok := righe_ok(g)
	var su_rif := bionti_su_rifugi(g)
	# bionti sui rifugi
	if int(p.bionti) > 0 and su_rif < int(p.ent):
		for r in 4:
			if not ok[r]:
				continue
			for rid in s.righe[r]:
				var d: Dictionary = D.RIFUGI[int(s.rif[rid].id)]
				if d.get("profonda", false) and tot_cat(g) < 1:
					continue
				o.append({"k": "bionte", "rid": rid, "t": "Bionte su %s" % d.n})
	# ritirare un bionte da un rifugio in una riga attiva
	for r in 4:
		if not s.attive[r]:
			continue
		for rid in s.righe[r]:
			if (s.rif[rid].ob as Array).has(g):
				o.append({"k": "ritira", "rid": rid, "t": "Ritira il bionte da %s" % D.RIFUGI[int(s.rif[rid].id)].n})
	# enzimi
	for r in 4:
		if not ok[r]:
			continue
		for rid in s.righe[r]:
			var f: Dictionary = s.rif[rid]
			var d2: Dictionary = D.RIFUGI[int(f.id)]
			if f.enz.size() >= (d2.slot as Array).size():
				continue
			for c in D.COLORI:
				if int(p.pool[c]) > 0:
					o.append({"k": "enzima", "rid": rid, "c": c, "t": "Enzima %s su %s" % [D.NOME_COLORE[c].to_lower(), d2.n]})
	# parassita
	if p.par_libero and int(p.bionti) > 0:
		for x in _bersagli_parassita(g):
			o.append(x)
	# antiossidanti
	for id in organismi_di(g):
		var og: Dictionary = s.org[id]
		if og.tipo == "mac" and og.mac.terr:
			continue
		for c in D.COLORI:
			if int(p.pool[c]) > 0:
				o.append({"k": "antiox", "id": id, "c": c, "t": "%s %s su %s" % ["Vitamina" if c == "G" else "Antiossidante", D.NOME_COLORE[c].to_lower(), nome_org(og)]})
	# HGT
	var mosse := wanton(g) - int(p.get("hgt_usati", 0))
	if mosse > 0:
		for id in s.org:
			var a: Dictionary = s.org[id]
			if not micro(a) or not a.bionti.has(g):
				continue
			o.append({"k": "hgt", "da": id, "a": "", "t": "HGT: riporta un bionte da %s nella riserva" % nome_org(a)})
			for id2 in s.org:
				if id2 == id:
					continue
				var b: Dictionary = s.org[id2]
				if not micro(b) or not ok[riga_casa(b)]:
					continue
				if b.tipo == "par" and b.bionti.size() >= 3:
					continue
				var padrone := controllo(b)
				if padrone != g and wanton(padrone) > wanton(g):
					continue
				o.append({"k": "hgt", "da": id, "a": id2, "t": "HGT: sposta un bionte da %s a %s" % [nome_org(a), nome_org(b)]})
	o.append({"k": "passa", "t": "Fine dell'assegnazione"})
	return o

## Ospiti possibili per il parassita di g: organismi altrui (o parassiti, come iperparassita) con cubetti da rubare.
func _bersagli_parassita(g: int) -> Array:
	var o := []
	var c := col(g)
	var ok := righe_ok(g)
	for id in s.org:
		var h: Dictionary = s.org[id]
		if not ok[riga_casa(h)]:
			continue
		if h.tipo != "par" and int(h.tab) == g:
			continue
		if h.tipo == "par" and int(h.own) == g:
			continue
		for lato in 2:
			var cols: Array = D.PARASSITI[c][lato].c
			var ruba := _cubi_rubabili(h, cols)
			if ruba.is_empty():
				continue
			var inc := org(h.get("parassita", ""))
			if not inc.is_empty():
				if int(inc.own) == g:
					continue
				if int(h.get("tab", -1)) == g and h.tipo != "par":
					continue
				# soppianta solo se avrà più cubetti malati dell'attuale
				var possibili := ruba.size() + mini(2, inc.mal.size())
				if mini(2, possibili) <= inc.mal.size():
					continue
			var nm: String = D.PARASSITI[c][lato].n
			o.append({"k": "parassita", "id": id, "lato": lato, "t": "%s %s su %s (%s)" % ["Soppianta con" if not inc.is_empty() else "Parassita", nm, nome_org(h), nome(controllo(h))]})
	return o

## Cubetti che un parassita con quei colori può rubare all'ospite: [{col, tipo, i, quale}], al massimo uno per colore.
func _cubi_rubabili(h: Dictionary, cols: Array) -> Array:
	var r := []
	var usati := []
	for cc in cols:
		if usati.has(cc):
			continue
		if h.tipo == "mac":
			var dm := dati_macro(h)
			for i in dm.org.size():
				if h.mac.org[i] and dm.org[i][0] == cc:
					r.append({"col": cc, "tipo": "org", "i": i, "quale": ""})
					usati.append(cc)
					break
		else:
			for m in h.mut:
				var d: Dictionary = D.MUTAZIONI[int(m.c)]
				if m.base and d.col == cc:
					r.append({"col": cc, "tipo": "mut", "u": m.u, "quale": "base"})
					usati.append(cc)
					break
				if m.p and m.piu and d.piu == cc:
					r.append({"col": cc, "tipo": "mut", "u": m.u, "quale": "piu"})
					usati.append(cc)
					break
	return r

func _applica_assegna(g: int, x: Dictionary) -> void:
	var p: Dictionary = s.giocatori[g]
	match x.k:
		"bionte":
			var f: Dictionary = s.rif[x.rid]
			if D.RIFUGI[int(f.id)].get("profonda", false):
				paga(g, "*")
			p.bionti = int(p.bionti) - 1
			f.ob.append(g)
			_scrivi("%s mette un bionte su %s." % [nome(g), D.RIFUGI[int(f.id)].n])
		"ritira":
			var f2: Dictionary = s.rif[x.rid]
			f2.ob.erase(g)
			p.bionti = int(p.bionti) + 1
		"enzima":
			var f3: Dictionary = s.rif[x.rid]
			p.pool[x.c] = int(p.pool[x.c]) - 1
			f3.enz.append(x.c)
			_scrivi("%s mette un enzima %s su %s." % [nome(g), D.NOME_COLORE[x.c].to_lower(), D.RIFUGI[int(f3.id)].n])
		"parassita":
			_attacca_parassita(g, str(x.id), int(x.lato))
		"antiox":
			p.pool[x.c] = int(p.pool[x.c]) - 1
			s.org[x.id].ant.append(x.c)
		"hgt":
			p.hgt_usati = int(p.get("hgt_usati", 0)) + 1
			var a: Dictionary = s.org[x.da]
			a.bionti.erase(g)
			if x.a == "":
				p.bionti = int(p.bionti) + 1
				_scrivi("%s riporta con l'HGT un bionte da %s." % [nome(g), nome_org(a)])
			else:
				var b: Dictionary = s.org[x.a]
				b.bionti.append(g)
				_scrivi("%s sposta con l'HGT un bionte da %s a %s." % [nome(g), nome_org(a), nome_org(b)])
			_controlla_bionti(x.da)
	_pulisci()

func _attacca_parassita(g: int, hid: String, lato: int) -> void:
	var p: Dictionary = s.giocatori[g]
	var h: Dictionary = s.org[hid]
	var c := col(g)
	var cols: Array = D.PARASSITI[c][lato].c
	var pid := _nuovo_id()
	var par := {"id": pid, "tipo": "par", "own": g, "pc": c, "lato": lato, "bionti": [g], "mut": [], "mal": [], "ant": [],
		"ospite": hid, "parassita": "", "tab": int(h.get("tab", -1)) if h.tipo != "par" else int(h.tab)}
	p.bionti = int(p.bionti) - 1
	p.par_libero = false
	var inc_id: String = h.get("parassita", "")
	if inc_id != "" and s.org.has(inc_id):
		# soppianta: il vecchio restituisce i cubetti malati e deve trovare un altro ospite
		var inc: Dictionary = s.org[inc_id]
		var ruba_inc: Array = inc.mal.duplicate()
		_restituisci_malati(inc_id)
		_scrivi("%s soppianta %s su %s." % [D.PARASSITI[c][lato].n, nome_org(inc), nome_org(h)])
		s.org[pid] = par
		h.parassita = pid
		_ruba(pid, hid, cols)
		inc.ospite = ""
		_riattacca(inc_id)
	else:
		s.org[pid] = par
		h.parassita = pid
		_ruba(pid, hid, cols)
		_scrivi("%s attacca %s a %s di %s." % [nome(g), D.PARASSITI[c][lato].n, nome_org(h), nome(controllo(h))])
	if abil(par, "inq") > 0:
		_picco_o2(int(cromosomi(par).G), riga_casa(par), pid)
	_pulisci()

func _ruba(pid: String, hid: String, cols: Array) -> void:
	var par: Dictionary = s.org[pid]
	var h: Dictionary = s.org[hid]
	for x in _cubi_rubabili(h, cols):
		if par.mal.size() >= 2:
			break
		_prendi_cubo(par, h, x)

func _prendi_cubo(par: Dictionary, h: Dictionary, x: Dictionary) -> void:
	if x.tipo == "org":
		h.mac.org[int(x.i)] = false
		par.mal.append({"col": x.col, "tipo": "org", "i": int(x.i), "da": h.id})
	else:
		for m in h.mut:
			if m.u == x.u:
				if x.quale == "base":
					m.base = false
				else:
					m.piu = false
		par.mal.append({"col": x.col, "tipo": "mut", "u": x.u, "quale": x.quale, "da": h.id})

func _restituisci_malati(pid: String) -> void:
	var par: Dictionary = s.org[pid]
	var h := org(par.get("ospite", ""))
	for x in par.mal:
		if h.is_empty() or x.da != h.id:
			continue
		if x.tipo == "org":
			h.mac.org[int(x.i)] = true
		else:
			for m in h.mut:
				if m.u == x.u:
					if x.quale == "base":
						m.base = true
					else:
						m.piu = true
	par.mal = []

## Il parassita soppiantato prova subito un altro ospite; se non lo trova si estingue.
func _riattacca(pid: String) -> void:
	var par: Dictionary = s.org[pid]
	var g := int(par.own)
	var best := ""
	var bn := 0
	for id in s.org:
		var h: Dictionary = s.org[id]
		if id == pid or h.get("parassita", "") != "":
			continue
		if h.tipo != "par" and int(h.tab) == g:
			continue
		if not righe_ok(g)[riga_casa(h)]:
			continue
		var n := _cubi_rubabili(h, D.PARASSITI[par.pc][int(par.lato)].c).size()
		if n > bn:
			bn = n
			best = id
	if best == "":
		_scrivi("%s non trova un nuovo ospite e si estingue." % nome_org(par))
		estingui(pid)
		return
	par.ospite = best
	s.org[best].parassita = pid
	par.tab = int(s.org[best].tab)
	_ruba(pid, best, D.PARASSITI[par.pc][int(par.lato)].c)
	_scrivi("%s si attacca a %s." % [nome_org(par), nome_org(s.org[best])])

# ================================================================ fase 3: rolli autocatalitici
func _fase_autocat() -> void:
	s.fase = "autocat"
	for r in 4:
		for rid in s.righe[r]:
			if not (s.rif[rid].ob as Array).is_empty():
				s.coda.push_front({"t": "rif", "rid": rid})
	# l'ordine giusto: dall'alto a sinistra (push_front ha invertito)
	var nuovi := []
	var resto := []
	for t in s.coda:
		if t.t == "rif":
			nuovi.append(t)
		else:
			resto.append(t)
	nuovi.reverse()
	s.coda = nuovi + resto

func _autocat(rid: String) -> void:
	if not s.rif.has(rid):
		return
	var f: Dictionary = s.rif[rid]
	var d: Dictionary = D.RIFUGI[int(f.id)]
	if f.ob.is_empty():
		return
	var conc := []
	for g in f.ob:
		if not conc.has(int(g)):
			conc.append(int(g))
	var prog: int = conc[0]
	if conc.size() > 1:
		var bv := -1
		for g in conc:
			var v: int = (f.enz as Array).count(col(g)) + (f.oc as Array).count(col(g))
			var pos: int = (d.ger as Array).find(col(g))
			if v > bv or (v == bv and pos < (d.ger as Array).find(col(prog))):
				bv = v
				prog = g
	var n_dadi: int = f.oc.size() + 2 * f.ob.size()
	var dd := tira(n_dadi)
	if conc.size() == 1 and d.col == col(prog) and not _doppi(dd) and n_dadi >= 2:
		dd = tira(n_dadi)
	# vita
	var facce: Array = d.caldo if s.clima == "W" else d.freddo
	var vita := 0
	for v in dd:
		if facce.has(v):
			vita += 1
	var pc := col(prog)
	for i in vita:
		if f.dis.is_empty():
			break
		var c := ""
		if f.dis.has(pc):
			c = pc
		else:
			for cc in d.ger:
				if f.dis.has(cc):
					c = cc
					break
		f.dis.erase(c)
		f.oc.append(c)
	# morte: solo le facce scoperte dagli enzimi
	var scop: Array = (d.slot as Array).slice(f.enz.size())
	var fm := []
	var fe := []
	for sl in scop:
		if sl.is_empty():
			continue
		if sl[1] == "M":
			fm.append(int(sl[0]))
		else:
			fe.append(int(sl[0]))
	var morti_m := 0
	var morti_e := 0
	for v in dd:
		if fm.has(v):
			morti_m += 1
		if fe.has(v):
			morti_e += 1
	var altri := conc.filter(func(x): return x != prog)
	var k_altro := 0
	for i in morti_m:
		# chi muore: prima i bionti stranieri, poi i cubetti, per ultimi i propri bionti
		var straniero := -1
		for g in f.ob:
			if int(g) != prog:
				straniero = int(g)
				break
		if straniero >= 0 and conc.size() > 1:
			f.ob.erase(straniero)
			s.giocatori[straniero].bionti = int(s.giocatori[straniero].bionti) + 1
			dai_cat(straniero, col(straniero))
		elif not f.oc.is_empty():
			var c2 := ""
			for cc in d.ger:
				if f.oc.has(cc) and cc != pc:
					c2 = cc
			if c2 == "":
				c2 = f.oc[0]
			f.oc.erase(c2)
			f.dis.append(c2)
			var chi := prog
			if not altri.is_empty():
				chi = altri[k_altro % altri.size()]
				k_altro += 1
			dai_cat(chi, c2)
		elif not f.ob.is_empty():
			var gb := int(f.ob[0])
			f.ob.remove_at(0)
			s.giocatori[gb].bionti = int(s.giocatori[gb].bionti) + 1
			dai_cat(gb, col(gb))
	for i in morti_e:
		if not f.enz.is_empty():
			f.enz.pop_back()
	s.dadi = [{"rid": rid, "dadi": dd, "g": prog}]
	_scrivi("Rollo autocatalitico su %s (%s): %s, %d vita, %d morti della manna, %d degli enzimi." % [d.n, nome(prog), str(dd), vita, morti_m, morti_e])
	if f.dis.is_empty() and f.oc.is_empty() and f.ob.is_empty():
		_togli_rifugio(rid, "deserto")
		return
	# vita darwiniana: doppi e il progenote ha ancora un bionte
	if _doppi(dd) and (f.ob as Array).has(prog) and n_organismi(prog) < 4:
		s.rich = {"g": prog, "tipo": "vita", "rid": rid, "testo": "Doppi su %s! Crei la vita darwiniana e prendi la placca come batterio?" % d.n,
			"opz": [{"k": "si", "t": "Sì, crea il batterio %s" % d.b}, {"k": "no", "t": "No, resta sul rifugio"}]}

func _doppi(dd: Array) -> bool:
	for i in range(1, dd.size()):
		if dd[i] == dd[i - 1]:
			return true
	return false

func _crea_vita(g: int, rid: String) -> void:
	var f: Dictionary = s.rif[rid]
	var id := _nuovo_id()
	var o := {"id": id, "tipo": "bat", "tab": g, "card": int(f.id), "home": int(f.riga), "cubi": (f.oc as Array).duplicate(),
		"bionti": (f.ob as Array).duplicate(), "mut": [], "ant": [], "parassita": ""}
	s.org[id] = o
	s.righe[int(f.riga)].erase(rid)
	s.rif.erase(rid)
	_scrivi("%s crea la vita darwiniana: %s." % [nome(g), D.RIFUGI[int(f.id)].b])

# ================================================================ fase 4: rollo di Darwin
func _fase_darwin() -> void:
	s.fase = "darwin"
	s.dadi = []
	for g in s.ordine:
		for id in organismi_di(g):
			_darwin_catena(id)
	# parassiti di organismi già passati (ad esempio sui macro)
	for id in s.org.keys():
		if s.org.has(id) and s.org[id].tipo == "par" and int(s.org[id].get("dw", -1)) != int(s.turno):
			_darwin(id)

func _darwin_catena(id: String) -> void:
	if not s.org.has(id):
		return
	var o: Dictionary = s.org[id]
	var par: String = o.get("parassita", "")
	if micro(o):
		_darwin(id)
	if par != "" and s.org.has(par):
		_darwin_catena(par)

func _darwin(id: String) -> void:
	if not s.org.has(id):
		return
	var o: Dictionary = s.org[id]
	o.dw = int(s.turno)
	var k := cromosomi(o)
	var n_dadi: int = n_cubi(o) + 2 * o.bionti.size()
	var dd := tira(n_dadi)
	var dna: bool = abil(o, "dna") > 0 or bool(s.macro_var)
	var soglia := 6 if dna else 5
	# rilanci di specificità: i dadi d'errore, cominciando dai 6
	var ril: int = k.Y
	if ril > 0:
		var nuovi := []
		for i in range(dd.size() - 1, -1, -1):
			if ril > 0 and int(dd[i]) >= soglia:
				dd[i] = dado()
				ril -= 1
		dd.sort()
	var uno := dd.count(1)
	var gp := pool_di(o)
	var cc := colore_cat(o)
	var guadagno: int = uno * int(k.R)
	for v in range(1, 7):
		guadagno += dd.count(v) / 3
	dai_cat(gp, cc, guadagno)
	var err := 0
	for v in dd:
		if int(v) >= soglia:
			err += 1
	var scudo: int = int(k.B) + (1 if s.macro_var and abil(o, "dna") > 0 else 0)
	var ecc := err - scudo
	s.dadi.append({"id": id, "dadi": dd})
	_scrivi("Rollo di Darwin di %s (%s): %s, %d catalizzatori, %d errori." % [nome_org(o), nome(controllo(o)), str(dd), guadagno, err])
	if ecc > 0:
		atrofia(id, ecc, "catastrofe degli errori")

# ================================================================ atrofia ed estinzione
func atrofia(id: String, n: int, perche: String) -> void:
	for i in n:
		if not s.org.has(id):
			return
		var o: Dictionary = s.org[id]
		if o.tipo == "mac":
			_atrofia_macro(id)
		else:
			_atrofia_micro(id)
	if s.org.has(id):
		_scrivi("%s subisce %d atrofi%s (%s)." % [nome_org(s.org[id]), n, "a" if n == 1 else "e", perche])
	else:
		_scrivi("Atrofia (%s): un organismo si estingue." % perche)
	_pulisci()

func _atrofia_micro(id: String) -> void:
	var o: Dictionary = s.org[id]
	# 1. cubetti delle mutazioni: prima il cubetto base delle promosse, poi le non promosse meno preziose
	for m in o.mut:
		if m.p and m.base:
			m.base = false
			return
	var best := -1
	var bv := 1e9
	for i in o.mut.size():
		var m: Dictionary = o.mut[i]
		if not m.p and m.base:
			var v := lato_mut(m).size()
			if v < bv:
				bv = v
				best = i
	if best >= 0:
		_scarta_mut(id, best)
		return
	for i in o.mut.size():
		var m2: Dictionary = o.mut[i]
		if m2.p and m2.piu:
			m2.piu = false
			_retrocedi(id, i)
			return
	# 2. cubetti cromosomici (per i parassiti, i cubetti malati)
	if not o.get("cubi", []).is_empty():
		o.cubi.pop_back()
		return
	if not o.get("mal", []).is_empty():
		var x: Dictionary = o.mal.pop_back()
		_perdi_malato(x)
		return
	# 3. bionti: prima gli stranieri
	if o.bionti.is_empty():
		estingui(id)
		return
	var padrone := controllo(o)
	var k := -1
	for i in o.bionti.size():
		if int(o.bionti[i]) != padrone:
			k = i
	if k < 0:
		k = 0
	var g := int(o.bionti[k])
	o.bionti.remove_at(k)
	s.giocatori[g].bionti = int(s.giocatori[g].bionti) + 1
	dai_cat(g, col(g))
	_controlla_bionti(id)

## Un cubetto malato perso dal parassita: la mutazione che l'aveva perso viene scartata o retrocessa; l'organo resta perso.
func _perdi_malato(x: Dictionary) -> void:
	if x.tipo != "mut" or not s.org.has(x.da):
		return
	var h: Dictionary = s.org[x.da]
	for i in h.mut.size():
		if h.mut[i].u == x.u:
			if x.quale == "base":
				_scarta_mut(h.id, i)
			else:
				_retrocedi(h.id, i)
			return

func _retrocedi(id: String, i: int) -> void:
	var o: Dictionary = s.org[id]
	var m: Dictionary = o.mut[i]
	m.p = false
	m.piu = false
	if not m.base:
		_scarta_mut(id, i)

func _scarta_mut(id: String, i: int) -> void:
	var o: Dictionary = s.org[id]
	if i < 0 or i >= o.mut.size():
		return
	var m: Dictionary = o.mut[i]
	o.mut.remove_at(i)
	s.mazzi_mut[riga_casa(o)].append(int(m.c))
	# se un parassita aveva un cubetto di questa mutazione, lo perde
	for pid in s.org:
		var p: Dictionary = s.org[pid]
		if p.tipo != "par":
			continue
		for j in range(p.mal.size() - 1, -1, -1):
			if p.mal[j].get("u", "") == m.u:
				p.mal.remove_at(j)

func _atrofia_macro(id: String) -> void:
	var o: Dictionary = s.org[id]
	var dm := dati_macro(o)
	for i in dm.org.size():
		if o.mac.org[i] and (dm.org[i][2] as Array).is_empty():
			o.mac.org[i] = false
			return
	for i in dm.org.size():
		if o.mac.org[i]:
			o.mac.org[i] = false
			return
	for c in D.COLORI:
		var g := int(o.mac.endo[c])
		if g >= 0:
			o.mac.endo[c] = -1
			s.giocatori[g].bionti = int(s.giocatori[g].bionti) + 1
			dai_cat(g, col(g))
			return
	var gt := int(o.mac.trof)
	o.mac.trof = -1
	if gt >= 0:
		s.giocatori[gt].bionti = int(s.giocatori[gt].bionti) + 1
		dai_cat(gt, col(gt))
	_estingui_macro(id)

## Dopo che un organismo perde bionti: estinzione o passaggio al tableau di un bionte straniero (comandeering).
func _controlla_bionti(id: String) -> void:
	if not s.org.has(id):
		return
	var o: Dictionary = s.org[id]
	if o.tipo == "mac":
		return
	if o.bionti.is_empty():
		estingui(id)
		return
	var padrone := controllo(o)
	if not o.bionti.has(padrone):
		var nuovo := int(o.bionti[0])
		if o.tipo == "bat":
			o.tab = nuovo
		else:
			o.own = nuovo
		_scrivi("%s passa sotto il controllo di %s." % [nome_org(o), nome(nuovo)])

func estingui(id: String) -> void:
	if not s.org.has(id):
		return
	var o: Dictionary = s.org[id]
	if o.tipo == "mac":
		_estingui_macro(id)
		return
	_scrivi("%s si estingue." % nome_org(o))
	var home := riga_casa(o)
	for m in o.mut:
		s.mazzi_mut[home].append(int(m.c))
	o.mut = []
	for g in o.bionti:
		s.giocatori[int(g)].bionti = int(s.giocatori[int(g)].bionti) + 1
		dai_cat(int(g), col(int(g)))
	o.bionti = []
	var par: String = o.get("parassita", "")
	if o.tipo == "par":
		_restituisci_malati(id)
		var h := org(o.ospite)
		if not h.is_empty():
			h.parassita = ""
		s.giocatori[int(o.own)].par_libero = true
	else:
		s.giocatori[int(o.tab)].trofei = int(s.giocatori[int(o.tab)].trofei) + 1
	s.org.erase(id)
	if par != "" and s.org.has(par):
		s.org[par].ospite = ""
		estingui(par)

func _estingui_macro(id: String) -> void:
	var o: Dictionary = s.org[id]
	var dm := dati_macro(o)
	_scrivi("Il macroorganismo %s si estingue e torna batterio." % dm.n)
	s.giocatori[int(o.tab)].trofei = int(s.giocatori[int(o.tab)].trofei) + 1
	var cubi := []
	for i in 4:
		for k in int(dm.sis[i]):
			cubi.append(D.COLORI[i])
	for i in dm.org.size():
		if o.mac.org[i]:
			cubi.append(dm.org[i][0])
	var bi := []
	for c in D.COLORI:
		if int(o.mac.endo[c]) >= 0:
			bi.append(int(o.mac.endo[c]))
	var par: String = o.get("parassita", "")
	o.tipo = "bat"
	o.erase("mac")
	o.cubi = cubi
	o.bionti = bi
	o.mut = []
	o.parassita = ""
	if par != "" and s.org.has(par):
		s.org[par].ospite = ""
		estingui(par)
	if bi.is_empty():
		estingui(id)
	else:
		_controlla_bionti(id)

## Pulizia generale: parassiti senza ospite, organismi senza bionti.
func _pulisci() -> void:
	for id in s.org.keys():
		if not s.org.has(id):
			continue
		var o: Dictionary = s.org[id]
		if o.tipo == "par" and (o.ospite == "" or not s.org.has(o.ospite)):
			estingui(id)
		elif o.tipo != "mac" and o.bionti.is_empty():
			estingui(id)

# ================================================================ fase 5: acquisti
func _chiedi_acquisti(g: int) -> void:
	s.fase = "acquisti"
	var p: Dictionary = s.giocatori[g]
	if not p.has("diritti") or int(p.get("dir_turno", -1)) != int(s.turno):
		var d := {}
		for id in s.org:
			var o: Dictionary = s.org[id]
			var n := bionti_org(o).count(g)
			if n == 0:
				continue
			if micro(o) and abil(o, "fis") > 0:
				n *= 2
			d[id] = n
		p.diritti = d
		p.dir_turno = int(s.turno)
		p.sesso = {}
	var o := opz_acquisti(g)
	if o.size() <= 1:
		p.diritti = {}
		return
	s.rich = {"g": g, "tipo": "acquisti", "testo": "%s: acquisti (uno per ogni bionte nell'organismo)." % nome(g), "opz": o}

func opz_acquisti(g: int) -> Array:
	var p: Dictionary = s.giocatori[g]
	var r := []
	for id in p.diritti:
		if int(p.diritti[id]) <= 0 or not s.org.has(id):
			continue
		var o: Dictionary = s.org[id]
		var gp := pool_di(o)
		var cam: bool = micro(o) and abil(o, "nuc") > 0
		var nm := nome_org(o)
		if micro(o):
			var righe := [false, false, false, false]
			for rr in 4:
				righe[rr] = bool(s.attive[rr])
			righe[riga_casa(o)] = true
			if abil(o, "spo") > 0:
				righe = [true, true, true, true]
			for rr in 4:
				if not righe[rr] or s.mazzi_mut[rr].is_empty():
					continue
				var top := int(s.mazzi_mut[rr][0])
				var cc: String = D.MUTAZIONI[top].col
				if pagabile(gp, cc, cam):
					r.append({"k": "mut", "id": id, "riga": rr, "t": "%s: compra «%s» (%s, mazzo %s)" % [nm, D.MUTAZIONI[top].a, D.NOME_COLORE[cc].to_lower(), D.RIGHE[rr]]})
				if abil(o, "sex") > int(p.sesso.get(id, 0)) and s.mazzi_mut[rr].size() > 1:
					r.append({"k": "sesso", "id": id, "riga": rr, "t": "%s: sesso, rimescola il mazzo %s" % [nm, D.RIGHE[rr]]})
			for i in o.mut.size():
				var m: Dictionary = o.mut[i]
				if not m.p:
					var cc2: String = D.MUTAZIONI[int(m.c)].col
					if pagabile(gp, cc2, cam):
						r.append({"k": "promuovi", "id": id, "u": m.u, "t": "%s: promuovi «%s» in «%s»" % [nm, D.MUTAZIONI[int(m.c)].a, D.MUTAZIONI[int(m.c)].b]})
			if o.tipo == "bat" and pagabile(gp, "*"):
				for mi in s.macro_pub:
					if _macro_possibile(o, int(mi)):
						r.append({"k": "macro", "id": id, "mi": int(mi), "t": "%s diventa %s (macroorganismo marino)" % [nm, D.MACRO[int(mi)].m.n]})
		else:
			var dm := dati_macro(o)
			for i in dm.org.size():
				if o.mac.org[i] or _organo_malato(o, i):
					continue
				var cc3: String = dm.org[i][0]
				if pagabile(gp, cc3):
					r.append({"k": "organo", "id": id, "i": i, "t": "%s: organo %s (%s)" % [nm, dm.org[i][1], D.NOME_COLORE[cc3].to_lower()]})
		# Regina Rossa contro il proprio parassita o il proprio ospite
		for x in _regina_rossa(o, gp, cam):
			r.append(x)
	r.append({"k": "passa", "t": "Fine degli acquisti"})
	return r

func _organo_malato(o: Dictionary, i: int) -> bool:
	var par := org(o.get("parassita", ""))
	if par.is_empty():
		return false
	for x in par.mal:
		if x.tipo == "org" and int(x.i) == i:
			return true
	return false

func _macro_possibile(o: Dictionary, mi: int) -> bool:
	var sis: Array = D.MACRO[mi].m.sis
	var k := {"R": 0, "Y": 0, "G": 0, "B": 0}
	for c in o.cubi:
		k[c] += 1
	for m in o.mut:
		if m.base:
			k[D.MUTAZIONI[int(m.c)].col] += 1
		if m.p and m.piu:
			k[D.MUTAZIONI[int(m.c)].piu] += 1
	for i in 4:
		if int(k[D.COLORI[i]]) < int(sis[i]):
			return false
	return true

func _regina_rossa(o: Dictionary, gp: int, cam: bool) -> Array:
	var r := []
	var rq := abil(o, "rq")
	if rq <= 0:
		return r
	var nm := nome_org(o)
	var par := org(o.get("parassita", ""))
	if not par.is_empty() and rq > abil(par, "rq"):
		var gratis := col(int(o.tab)) == "Y" if o.tipo != "par" else col(int(o.own)) == "Y"
		if not par.mal.is_empty():
			for j in par.mal.size():
				var cc: String = par.mal[j].col
				if gratis or pagabile(gp, cc, cam):
					r.append({"k": "rq_osp", "id": o.id, "j": j, "t": "%s: Regina Rossa, riprende il cubetto %s da %s" % [nm, D.NOME_COLORE[cc].to_lower(), nome_org(par)]})
					break
		elif not par.bionti.is_empty():
			var gb := int(par.bionti[0])
			if gratis or pagabile(gp, col(gb), cam):
				r.append({"k": "rq_biont", "id": o.id, "t": "%s: Regina Rossa, ruba un bionte a %s" % [nm, nome_org(par)]})
	if o.tipo == "par":
		var h := org(o.ospite)
		if not h.is_empty() and rq > abil(h, "rq") and o.mal.size() < 2:
			var liberi: Array = (D.PARASSITI[o.pc][int(o.lato)].c as Array).duplicate()
			for x in o.mal:
				liberi.erase(x.col)
			var ruba := _cubi_rubabili(h, liberi)
			if not ruba.is_empty() and pagabile(gp, ruba[0].col, cam):
				r.append({"k": "rq_par", "id": o.id, "t": "%s: Regina Rossa, ruba un cubetto %s a %s" % [nm, D.NOME_COLORE[ruba[0].col].to_lower(), nome_org(h)]})
	return r

func _applica_acquisto(g: int, x: Dictionary) -> void:
	var p: Dictionary = s.giocatori[g]
	var o: Dictionary = s.org[x.id]
	var gp := pool_di(o)
	var cam: bool = micro(o) and abil(o, "nuc") > 0
	if x.k == "sesso":
		p.sesso[x.id] = int(p.sesso.get(x.id, 0)) + 1
		s.mazzi_mut[int(x.riga)].append(s.mazzi_mut[int(x.riga)].pop_front())
		return
	p.diritti[x.id] = int(p.diritti[x.id]) - 1
	match x.k:
		"mut":
			var c := int(s.mazzi_mut[int(x.riga)].pop_front())
			paga(gp, D.MUTAZIONI[c].col, cam)
			var m := {"u": _nuovo_id(), "c": c, "p": false, "base": true, "piu": false, "t": int(s.turno)}
			o.mut.append(m)
			_scrivi("%s compra la mutazione «%s» per %s." % [nome(g), D.MUTAZIONI[c].a, nome_org(o)])
			if D.MUTAZIONI[c].aa.has("inq"):
				_picco_o2(int(cromosomi(o).G), riga_casa(o), o.id)
		"promuovi":
			for m in o.mut:
				if m.u == x.u:
					paga(gp, D.MUTAZIONI[int(m.c)].col, cam)
					m.p = true
					m.piu = true
					_scrivi("%s promuove «%s» in «%s»." % [nome(g), D.MUTAZIONI[int(m.c)].a, D.MUTAZIONI[int(m.c)].b])
					if D.MUTAZIONI[int(m.c)].ab.has("inq"):
						_picco_o2(int(cromosomi(o).G), riga_casa(o), o.id)
		"macro":
			paga(gp, "*")
			_diventa_macro(x.id, int(x.mi), g)
		"organo":
			var dm := dati_macro(o)
			paga(gp, dm.org[int(x.i)][0])
			o.mac.org[int(x.i)] = true
			_scrivi("%s aggiunge l'organo %s a %s." % [nome(g), dm.org[int(x.i)][1], dm.n])
			s.trof_cambio = true
			_controlla_sbarco(x.id)
		"rq_osp":
			var par: Dictionary = s.org[o.parassita]
			var mx: Dictionary = par.mal[int(x.j)]
			if not ((col(int(o.tab)) == "Y" and o.tipo != "par") or (o.tipo == "par" and col(int(o.own)) == "Y")):
				paga(gp, mx.col, cam)
			par.mal.remove_at(int(x.j))
			if mx.tipo == "org":
				if o.tipo == "mac":
					o.mac.org[int(mx.i)] = true
			else:
				for m in o.mut:
					if m.u == mx.u:
						if mx.quale == "base":
							m.base = true
						else:
							m.piu = true
			_scrivi("%s usa la Regina Rossa contro %s." % [nome_org(o), nome_org(par)])
		"rq_biont":
			var par2: Dictionary = s.org[o.parassita]
			var gb := int(par2.bionti[0])
			if not ((col(int(o.tab)) == "Y" and o.tipo != "par") or (o.tipo == "par" and col(int(o.own)) == "Y")):
				paga(gp, col(gb), cam)
			par2.bionti.remove_at(0)
			if o.tipo == "mac":
				if int(o.mac.endo[col(gb)]) < 0:
					o.mac.endo[col(gb)] = gb
				else:
					s.giocatori[gb].bionti = int(s.giocatori[gb].bionti) + 1
			else:
				o.bionti.append(gb)
			_scrivi("%s ruba un bionte a %s con la Regina Rossa." % [nome_org(o), nome_org(par2)])
			_controlla_bionti(par2.id)
		"rq_par":
			var h: Dictionary = s.org[o.ospite]
			var liberi: Array = (D.PARASSITI[o.pc][int(o.lato)].c as Array).duplicate()
			for mm in o.mal:
				liberi.erase(mm.col)
			var ruba := _cubi_rubabili(h, liberi)
			if not ruba.is_empty():
				paga(gp, ruba[0].col, cam)
				_prendi_cubo(o, h, ruba[0])
				_scrivi("%s ruba un cubetto a %s con la Regina Rossa." % [nome_org(o), nome_org(h)])
	_pulisci()

func _diventa_macro(id: String, mi: int, g: int) -> void:
	var o: Dictionary = s.org[id]
	var sis: Array = D.MACRO[mi].m.sis
	var resto := []
	# scarta i cubetti richiesti: prima quelli delle mutazioni (che si perdono comunque), poi quelli della placca
	var serve := {"R": int(sis[0]), "Y": int(sis[1]), "G": int(sis[2]), "B": int(sis[3])}
	var tutti := []
	for m in o.mut:
		if m.base:
			tutti.append(D.MUTAZIONI[int(m.c)].col)
		if m.p and m.piu:
			tutti.append(D.MUTAZIONI[int(m.c)].piu)
	tutti.append_array(o.cubi)
	for c in tutti:
		if int(serve[c]) > 0:
			serve[c] = int(serve[c]) - 1
		else:
			resto.append(c)
	var home := riga_casa(o)
	for m in o.mut:
		s.mazzi_mut[home].append(int(m.c))
	s.macro_pub.erase(mi)
	var dm: Dictionary = D.MACRO[mi].m
	var organi := []
	for i in dm.org.size():
		organi.append(false)
	for c in resto:
		for i in dm.org.size():
			if not organi[i] and dm.org[i][0] == c:
				organi[i] = true
				break
	var endo := {"R": -1, "Y": -1, "G": -1, "B": -1}
	var padrone := int(o.tab)
	var bi: Array = o.bionti.duplicate()
	var trof := -1
	if bi.has(padrone):
		trof = padrone
		bi.erase(padrone)
	elif not bi.is_empty():
		trof = int(bi.pop_front())
	# parassiti: i loro bionti diventano endosimbionti, la carta torna al proprietario
	var par: String = o.get("parassita", "")
	if par != "" and s.org.has(par):
		var po: Dictionary = s.org[par]
		_restituisci_malati(par)
		for gb in po.bionti:
			bi.append(int(gb))
		for m in po.mut:
			s.mazzi_mut[home].append(int(m.c))
		s.giocatori[int(po.own)].par_libero = true
		var iper: String = po.get("parassita", "")
		s.org.erase(par)
		if iper != "" and s.org.has(iper):
			s.org[iper].ospite = id
			o.parassita = iper
			_restituisci_malati(iper)
		else:
			o.parassita = ""
	for gb in bi:
		var cb := col(int(gb))
		if int(endo[cb]) < 0:
			endo[cb] = int(gb)
		else:
			s.giocatori[int(gb)].bionti = int(s.giocatori[int(gb)].bionti) + 1
			dai_cat(int(gb), cb)
	o.tipo = "mac"
	o.mac = {"i": mi, "terr": false, "org": organi, "trof": trof, "endo": endo, "liv": ""}
	o.erase("cubi")
	o.bionti = []
	o.mut = []
	o.ant = []
	s.trof_cambio = true
	_scrivi("%s crea il macroorganismo %s!" % [nome(g), dm.n])
	if not s.crisi:
		s.crisi = true
		o.mac.liv = "P"
		var tolti := 0
		while not s.eventi.is_empty() and int(D.EVENTI[int(s.eventi[0])].era) < 2:
			s.eventi.pop_front()
			tolti += 1
		_scrivi("Primo macroorganismo: crisi dell'ossigeno, si salta all'Età dell'Ossigeno (%d eventi scartati)." % tolti)
	_controlla_sbarco(id)

## Approdo: un macro marino con tutti gli organi pieni (contano anche quelli malati) diventa terrestre.
func _controlla_sbarco(id: String) -> void:
	var o: Dictionary = s.org[id]
	if o.tipo != "mac" or o.mac.terr:
		return
	var dm := dati_macro(o)
	for i in dm.org.size():
		if not o.mac.org[i] and not _organo_malato(o, i):
			return
	var par := org(o.get("parassita", ""))
	if not par.is_empty():
		for j in range(par.mal.size() - 1, -1, -1):
			if par.mal[j].tipo == "org":
				par.mal.remove_at(j)
	o.mac.terr = true
	var dt := dati_macro(o)
	var organi := []
	for i in dt.org.size():
		organi.append(false)
	o.mac.org = organi
	o.ant = []
	# gli endosimbionti devono stare nei cerchi del lato terrestre (stessi colori)
	s.trof_cambio = true
	_scrivi("%s approda sulla terraferma: diventa %s!" % [dm.n, dt.n])

func metabolismo(o: Dictionary) -> int:
	var k := cromosomi(o)
	return int(k.R) + int(k.Y)

# ================================================================ livelli trofici
func _fase_trofici() -> void:
	s.fase = "trofici"
	for g in s.giocatori.size():
		s.giocatori[g].diritti = {}
		s.giocatori[g].hgt_usati = 0
	_riordina_trofici()
	# oceano affollato: chi può prova lo sbarco
	var marini := _ecosistema(false)
	if marini.size() > 3:
		for g in s.ordine:
			for id in marini:
				if int(s.org[id].tab) == g and _costo_sbarco(id) >= 0:
					s.coda.push_front({"t": "sbarco", "g": g, "id": id})
		s.coda.push_front({"t": "affollati"})
		# gli sbarchi vanno prima del controllo dell'affollamento
		var sb := []
		var al := []
		for t in s.coda:
			if t.t == "sbarco":
				sb.append(t)
			else:
				al.append(t)
		s.coda = sb + al
	elif _ecosistema(true).size() > 3:
		s.coda.push_front({"t": "affollati"})

func _ecosistema(terr: bool) -> Array:
	var a := []
	for id in s.org:
		var o: Dictionary = s.org[id]
		if o.tipo == "mac" and bool(o.mac.terr) == terr:
			a.append(id)
	return a

func _riordina_trofici() -> void:
	for terr in [false, true]:
		var a := _ecosistema(terr)
		var chiavi := {}
		for id in a:
			chiavi[id] = metabolismo(s.org[id]) * 10 + rng.randi_range(0, 9)
		a.sort_custom(func(x, y): return chiavi[x] < chiavi[y])
		var liv := ["P", "H", "C"]
		for i in a.size():
			s.org[a[i]].mac.liv = liv[i] if i < 3 else ""

## Catalizzatori che servono per completare gli organi e approdare (-1 se non bastano).
func _costo_sbarco(id: String) -> int:
	var o: Dictionary = s.org[id]
	var dm := dati_macro(o)
	var g := int(o.tab)
	var p: Dictionary = (s.giocatori[g].pool as Dictionary).duplicate()
	var n := 0
	for i in dm.org.size():
		if o.mac.org[i] or _organo_malato(o, i):
			continue
		var c: String = dm.org[i][0]
		if int(p[c]) >= 1:
			p[c] = int(p[c]) - 1
		else:
			var ok := false
			for c2 in D.COLORI:
				if int(p[c2]) >= 2:
					p[c2] = int(p[c2]) - 2
					ok = true
					break
			if not ok:
				return -1
		n += 1
	return n

func _chiedi_sbarco(g: int, id: String) -> void:
	if not s.org.has(id) or s.org[id].mac.terr or _costo_sbarco(id) < 0:
		return
	s.rich = {"g": g, "tipo": "sbarco", "id": id, "testo": "L'oceano è sovraffollato: %s può approdare comprando gli organi che mancano (%d catalizzatori)." % [nome_org(s.org[id]), _costo_sbarco(id)],
		"opz": [{"k": "si", "t": "Approda sulla terraferma"}, {"k": "no", "t": "Resta nell'oceano"}]}

func _affollati() -> void:
	for terr in [false, true]:
		var a := _ecosistema(terr)
		while a.size() > 3:
			a.sort_custom(func(x, y): return metabolismo(s.org[x]) < metabolismo(s.org[y]))
			var id: String = a.pop_front()
			_scrivi("Ecosistema sovraffollato: %s ha il metabolismo più basso e si estingue." % nome_org(s.org[id]))
			_estingui_macro(id)
			a = _ecosistema(terr)
	_riordina_trofici()

# ================================================================ fine turno e fine partita
func _fine_turno() -> void:
	s.storia.append(_istantanea())
	if s.armageddon or s.eventi.is_empty():
		_fine_partita()
		return
	s.coda = [{"t": "turno"}]

func _istantanea() -> Dictionary:
	var pt := []
	for g in s.giocatori.size():
		pt.append(int(punti(g).totale))
	var orgs := []
	for id in s.org:
		var o: Dictionary = s.org[id]
		orgs.append({"t": o.tipo, "g": controllo(o), "n": nome_org(o)})
	return {"turno": int(s.turno), "punti": pt, "org": orgs, "eventi": (s.cor as Array).duplicate()}

func punti(g: int) -> Dictionary:
	var cubi := 0
	var bionti := 0
	var macro := 0
	for id in s.org:
		var o: Dictionary = s.org[id]
		if controllo(o) == g:
			cubi += n_cubi(o)
		var bo := bionti_org(o)
		bionti += bo.count(g)
		if o.tipo == "mac" and bo.has(g):
			var quota := 12 if _al_vertice(id) else 6
			var chi := []
			for x in bo:
				if not chi.has(x):
					chi.append(x)
			macro += quota / chi.size()
	var trofei := int(s.giocatori[g].trofei)
	var tot := cubi + bionti + trofei + macro
	if s.giocatori[g].medea:
		tot = int(ceil(tot / 2.0))
	return {"cubi": cubi, "bionti": bionti, "trofei": trofei, "macro": macro, "totale": tot}

func _al_vertice(id: String) -> bool:
	var o: Dictionary = s.org[id]
	var eco := _ecosistema(bool(o.mac.terr))
	var best := ""
	for x in eco:
		var lv := str(s.org[x].mac.liv)
		var rank := {"P": 1, "H": 2, "C": 3}.get(lv, 0)
		if best == "" or rank > {"P": 1, "H": 2, "C": 3}.get(str(s.org[best].mac.liv), 0):
			best = x
	return best == id

func _fine_partita() -> void:
	s.fine = true
	s.rich = {}
	s.fase = "fine"
	if s.perche == "":
		s.perche = "armageddon" if s.armageddon else "eventi"
	var cl := []
	for g in s.giocatori.size():
		var p := punti(g)
		p.g = g
		p.cat = tot_cat(g)
		cl.append(p)
	cl.sort_custom(func(a, b): return a.totale > b.totale or (a.totale == b.totale and a.cat > b.cat))
	s.classifica = cl
	_scrivi("Fine della partita. Vince %s con %d punti." % [nome(int(cl[0].g)), int(cl[0].totale)])

## Risultato per la campagna (Bios: Megafauna): per ogni giocatore il suo macroorganismo migliore.
func risultato_campagna() -> Array:
	var a := []
	for g in s.giocatori.size():
		var best := ""
		var bv := -1
		for id in s.org:
			var o: Dictionary = s.org[id]
			if o.tipo == "mac" and int(o.mac.trof) == g:
				var v := n_cubi(o) + (100 if o.mac.terr else 0)
				if v > bv:
					bv = v
					best = id
		var ge := {"punti": int(punti(g).totale), "macro": "", "organi": {}, "bionti": {}, "endo": [], "bianchi": [], "vinto": false}
		if best != "":
			var o2: Dictionary = s.org[best]
			var dm := dati_macro(o2)
			ge.macro = str(dm.k)
			for i in dm.org.size():
				if o2.mac.org[i]:
					var c: String = dm.org[i][0]
					ge.organi[c] = int(ge.organi.get(c, 0)) + 1
			for c in D.COLORI:
				var ge_b := int(o2.mac.endo[c])
				if ge_b >= 0:
					ge.bionti[c] = int(ge.bionti.get(c, 0)) + 1
					if ge_b != g:
						ge.endo.append(col(ge_b))
		if not s.classifica.is_empty() and int(s.classifica[0].g) == g:
			ge.vinto = true
		a.append({"nome": nome(g), "col": col(g), "genesi": ge})
	return a

# ================================================================ decisioni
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
		"assegna":
			if x.k == "passa":
				pass
			else:
				_applica_assegna(g, x)
				s.coda.push_front({"t": "assegna", "g": g})
		"vita":
			if x.k == "si" and s.rif.has(r.rid):
				_crea_vita(g, r.rid)
		"acquisti":
			if x.k == "passa":
				s.giocatori[g].diritti = {}
			else:
				_applica_acquisto(g, x)
				s.coda.push_front({"t": "acquisti", "g": g})
		"gaia":
			s.voti[str(g)] = x.k
		"sbarco":
			if x.k == "si" and s.org.has(r.id):
				var o: Dictionary = s.org[r.id]
				var dm := dati_macro(o)
				for i in dm.org.size():
					if not o.mac.org[i] and not _organo_malato(o, i):
						paga(int(o.tab), dm.org[i][0])
						o.mac.org[i] = true
				_controlla_sbarco(r.id)
	_avanza()
