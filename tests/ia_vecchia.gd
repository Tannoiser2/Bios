class_name IAVecchia
extends RefCounted
## Giocatori artificiali e consigli. Ogni scelta viene provata su una copia della partita
## e si tiene quella che lascia il phylum in condizioni migliori (popolazione, organi utili, emozioni, rischi).
## livello 1: sceglie spesso d'istinto; 2: valuta ogni mossa; 3: guarda anche il turno degli altri.

const PESO := {"mappa": 10.0, "pericolo": 0.8, "neo": 6.5, "fossile": 10.0, "emozione": 7.0, "ospite": 9.0}

## Restituisce l'indice dell'opzione scelta per la richiesta in corso.
static func scegli(m: Motore, liv := 2) -> int:
	var r: Dictionary = m.s.rich
	if r.is_empty():
		return -1
	var o: Array = r.opz
	if o.size() == 1:
		return 0
	var g := int(r.g)
	match r.tipo:
		"azione":
			return _azione(m, g, liv)
		"disperdi":
			return _migliore(m, g, liv, 1)
		"endotermo":
			return _migliore(m, g, liv, 0)
		_:
			return _migliore(m, g, liv, 0)

## Prova ogni opzione su una copia e valuta il risultato. passi: quante scelte successive simulare.
static func _migliore(m: Motore, g: int, liv: int, passi: int) -> int:
	var o: Array = m.s.rich.opz
	var best := -1e9
	var bi := 0
	for k in o.size():
		var c := m.copia()
		c.scegli(g, k)
		_finisci(c, g, passi)
		var v := valore(c, g)
		if o[k].get("esito", "") == "perde":
			v -= 12.0
		elif o[k].get("k", "") == "torna":
			v -= 4.0
		if liv <= 1:
			v += randf_range(-6.0, 6.0)
		elif liv == 2:
			v += randf_range(-1.0, 1.0)
		if v > best:
			best = v
			bi = k
	return bi

## Completa con scelte rapide le decisioni successive dello stesso giocatore (sotto-scelte, altre dispersioni).
static func _finisci(c: Motore, g: int, passi: int) -> void:
	var giri := 0
	while not c.s.fine and not c.s.rich.is_empty() and giri < 40:
		giri += 1
		var r: Dictionary = c.s.rich
		if int(r.g) != g:
			return
		if r.tipo == "azione" or r.tipo == "disperdi":
			if passi <= 0:
				return
			passi -= 1
			c.scegli(g, _rapida(c, g))
		else:
			c.scegli(g, _rapida(c, g))

## Scelta veloce senza simulazioni (per le sotto-scelte durante le prove).
static func _rapida(c: Motore, g: int) -> int:
	var r: Dictionary = c.s.rich
	var o: Array = r.opz
	match r.tipo:
		"atrofia":
			# perde l'organo sulla carta meno preziosa: prima le non promosse, mai i basali se può
			var bi := 0
			var bv := 1e9
			for k in o.size():
				var v := 0.0
				if o[k].k == "bas":
					v = 1000.0
				else:
					var sp: Dictionary = c.specie(g, r.f)
					var mm := c._mut(sp, o[k].u)
					if mm.is_empty():
						continue
					v = (30.0 if mm.p else 10.0) - mm.piu.size() * 3.0
					if o[k].c == "B":
						v += 4.0
					if o[k].c == "W":
						v += 6.0
				if v < bv:
					bv = v
					bi = k
			return bi
		"malattia":
			for k in o.size():
				if o[k].p:
					return k
			for k in o.size():
				if o[k].r == "C":
					return k
			return 0
		"madre":
			for k in o.size():
				if o[k].vive and not o[k].p:
					return k
			return 0
		"neotenia":
			var sp2: Dictionary = c.specie(g, r.f)
			if sp2 != null and c.organi_tot(sp2) > 4:
				for k in o.size():
					if o[k].k == "scarta" and o[k].c != "B" and o[k].c != "W":
						return k
			return 0
		"ospite":
			var bi2 := 0
			var bv2 := -1e9
			for k in o.size():
				var v2 := float(c.conta_mappa(int(o[k].g), o[k].f)) + (5.0 if int(o[k].g) != g else -5.0)
				if v2 > bv2:
					bv2 = v2
					bi2 = k
			return bi2
		"strumento":
			return _strumento(c, g, o)
		"disperdi":
			var bi3 := o.size() - 1
			var bv3 := -1e9
			for k in o.size():
				var x: Dictionary = o[k]
				var v3 := -50.0
				if x.k == "metti":
					v3 = {"libero": 10.0, "vince": 8.0, "perde": -20.0}.get(x.esito, 0.0)
					if x.r == "C":
						v3 += 1.0
				if v3 > bv3:
					bv3 = v3
					bi3 = k
			return bi3
		"endotermo":
			return 0
		"resuscita":
			return 0
		"azione":
			for k in o.size():
				if o[k].k == "popola":
					return k
			return o.size() - 1
	return 0

static func _strumento(c: Motore, g: int, o: Array) -> int:
	# lo strumento che apre più prede o protegge di più
	var bi := 0
	var bv := -1e9
	for k in o.size():
		if o[k].k != "strumento":
			continue
		var forma: String = Motore.STRUMENTO_FORMA[o[k].n]
		var v := 0.0
		for e in c.s.esagoni:
			for x in e.E:
				if x.f == forma and int(x.g) != g:
					v += 2.0
			for x in e.C:
				if x.f == forma and int(x.g) != g:
					v += 1.0
		if v > bv:
			bv = v
			bi = k
	return bi

## Scelta di un'azione: prova ciascuna e valuta anche cosa può fare con le azioni rimaste e con la dispersione.
static func _azione(m: Motore, g: int, liv: int) -> int:
	var o: Array = m.s.rich.opz
	if o[0].k == "resuscita":
		return 0
	var best := -1e9
	var bi := o.size() - 1
	for k in o.size():
		var c := m.copia()
		c.scegli(g, k)
		# completa il turno con mosse rapide: azioni rimaste e dispersione dei nuovi nati
		_simula_resto(c, g, liv)
		var v := valore(c, g)
		if liv <= 1:
			v += randf_range(-8.0, 8.0)
		elif liv == 2:
			v += randf_range(-1.5, 1.5)
		if o[k].k == "passa":
			v -= 3.0
		if v > best:
			best = v
			bi = k
	return bi

static func _simula_resto(c: Motore, g: int, liv: int) -> void:
	var giri := 0
	while not c.s.fine and not c.s.rich.is_empty() and giri < 60:
		giri += 1
		var r: Dictionary = c.s.rich
		if int(r.g) != g:
			# gli altri giocatori: si ferma prima della dispersione altrui (livello 3 continua)
			if liv < 3 or r.tipo == "azione":
				return
			c.scegli(int(r.g), _rapida(c, int(r.g)))
			continue
		if r.tipo == "azione":
			c.scegli(g, _azione_rapida(c, g))
		else:
			c.scegli(g, _rapida(c, g))

## Azione rapida per le simulazioni: popola se ha poco in mappa, altrimenti la mutazione più utile.
static func _azione_rapida(c: Motore, g: int) -> int:
	var o: Array = c.s.rich.opz
	var bi := o.size() - 1
	var bv := -1e9
	for k in o.size():
		var x: Dictionary = o[k]
		var v := 0.0
		match x.k:
			"popola":
				v = 6.0 + float(x.n) * 3.0
			"muta":
				v = 4.0 - float(x.costo) * 0.4
			"promuovi":
				v = 5.0 if x.spec == "" else 7.0
			"neotenia":
				v = -2.0
			"passa":
				v = -10.0
		if v > bv:
			bv = v
			bi = k
	return bi

## Quanto sta bene il giocatore g in questa situazione.
static func valore(c: Motore, g: int) -> float:
	var s: Dictionary = c.s
	var p: Dictionary = s.giocatori[g]
	var v := 0.0
	var mia_mappa := 0
	for e in s.esagoni:
		for r in ["E", "C"]:
			for x in e[r]:
				if int(x.g) == g:
					if x.p:
						v += PESO.pericolo
					else:
						v += PESO.mappa
						mia_mappa += 1
				else:
					v -= 2.2 if not x.p else 0.6
	v += float(p.fossili + p.archivio.size()) * PESO.fossile
	if p.lazzaro:
		v -= 25.0
	var era := int(s.era)
	var rischio_mutageno := 2.5 + era
	for f in p.specie:
		var sp: Dictionary = p.specie[f]
		v += float(sp.neo) * PESO.neo
		var em := c.emozioni(sp)
		v += em.size() * PESO.emozione
		if c.ha_linguaggio(sp):
			v += 40.0
		var n := float(c.conta_mappa(g, f))
		# organi che vincono le contese, pesati sul numero di creeple che ne beneficiano
		var forza := 0.0
		forza += c.organi(sp, "Y") * 1.3 + c.organi(sp, "R") * 1.2 + c.organi(sp, "G") * 1.5
		forza += c.organi(sp, "B") * 2.2 + c.organi(sp, "W") * 2.0
		v += forza * (0.6 + 0.25 * minf(n, 6.0))
		# carte non promosse: potenziale (promozioni, emozioni)
		for mm in sp.mut:
			if not mm.p:
				v += 2.0
				for ori in ["A", "B"]:
					var od: Dictionary = Motore.MUT[int(mm.c)][ori]
					if od.forma != "" and p.specie.get(od.forma) == null:
						v += 1.2
			for x in mm.get("osp", []):
				v += PESO.ospite
		# troppi organi: rischio di estinzione col mutageno
		var lim := rischio_mutageno + 2.0 * c.organi(sp, "W")
		var bas: float = sp.bas.size()
		if bas > lim - 0.5:
			v -= (bas - lim + 1.0) * 9.0
		var tot := float(c.organi_tot(sp))
		if tot > lim + 1.0:
			v -= (tot - lim - 1.0) * 1.5
		v += float(sp.str.size()) * 8.0
		v += 3.0  # la specie esiste (fossile in tableau)
	if s.fine:
		var cl: Array = s.get("classifica", [])
		if not cl.is_empty() and int(cl[0].g) == g:
			v += 100.0
	return v

## Consiglio per un giocatore umano: indice dell'opzione e una frase che spiega.
static func consiglio(m: Motore) -> Dictionary:
	var r: Dictionary = m.s.rich
	if r.is_empty():
		return {}
	var k := scegli(m, 3)
	var o: Dictionary = r.opz[k]
	var perche := ""
	match o.k:
		"popola":
			perche = "Più creeple in mappa vogliono dire più punti e più fossili a fine era."
		"muta":
			perche = "Gli organi extra fanno vincere le contese: il giallo e il rosso per il «corridore», il verde per l'umidità."
		"promuovi":
			perche = "Promuovere rende gli organi basali (non li perdi con le radiazioni) e può formare emozioni." if o.spec == "" else "Una nuova specie può occupare biomi che l'archetipo non sfrutta."
		"metti":
			perche = {"libero": "Lì non c'è concorrenza: il creeple si stabilisce subito.", "vince": "Vinci la contesa e scacci il rivale.", "perde": "Attenzione: qui perderesti la contesa."}.get(o.get("esito", ""), "")
		"neotenia":
			perche = "Con meno organi basali rischi meno l'estinzione quando arriva un mutageno."
		_:
			perche = ""
	return {"k": k, "t": o.t, "perche": perche}
