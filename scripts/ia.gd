class_name IA
extends RefCounted
## Giocatori artificiali e consigli. Ogni scelta viene provata su una copia della partita
## e si tiene quella che lascia il phylum in condizioni migliori (popolazione, organi utili, emozioni, rischi).
## livello 1: sceglie spesso d'istinto; 2: valuta ogni mossa; 3: guarda anche il turno degli altri.


## Restituisce l'indice dell'opzione scelta per la richiesta in corso.
static func scegli(m: Motore, liv := 2) -> int:
	var r: Dictionary = m.s.rich
	if r.is_empty():
		return -1
	var o: Array = r.opz
	if o.size() == 1:
		return 0
	# la pianta automatica di Venere: Medea la guida, ma la mossa si valuta dal punto di vista della pianta
	var g := int(r.get("per", r.g))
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
		if int(r.get("per", r.g)) != g:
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
	# la pianta automatica guidata da Medea (Venere): le specie sono della pianta
	g = int(r.get("per", g))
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
## Con due azioni da fare (livello 2 e 3) prova anche le coppie: per esempio prendere una carta e promuoverla subito.
static func _azione(m: Motore, g: int, liv: int) -> int:
	var o: Array = m.s.rich.opz
	if o[0].k == "resuscita":
		return 0
	var rumore := 8.0 if liv <= 1 else (1.0 if liv == 2 else 0.0)
	var t0 := Time.get_ticks_msec()
	var budget := 500 if liv == 2 else 900
	var vals := []
	var copie := []
	for k in o.size():
		var c := m.copia()
		c.scegli(g, k)
		var c2 := c.copia() if liv >= 2 else null
		_simula_resto(c, g, liv)
		var v := valore(c, g)
		if o[k].k == "passa":
			v -= 3.0
		vals.append(v)
		copie.append(c2)
	if liv >= 2 and int(m.s.azioni) >= 2:
		# le K prime azioni più promettenti, più ogni carta che permette una speciazione
		var idx := range(o.size())
		idx.sort_custom(func(x, y): return vals[x] > vals[y])
		var kk := 6 if liv == 2 else 10
		var scelte := idx.slice(0, kk)
		for k in o.size():
			if o[k].k == "muta" and not scelte.has(k) and _carta_speciazione(m, g, int(o[k].c)):
				scelte.append(k)
		for k in scelte:
			if Time.get_ticks_msec() - t0 > budget:
				break
			var c2: Motore = copie[k]
			if c2 == null or c2.s.fine or c2.s.rich.is_empty() or int(c2.s.rich.get("per", c2.s.rich.g)) != g or c2.s.rich.tipo != "azione":
				continue
			var o2: Array = c2.s.rich.opz
			var best2 := -1e9
			for k2 in o2.size():
				var c3 := c2.copia()
				c3.scegli(g, k2)
				_simula_resto(c3, g, liv)
				var v2 := valore(c3, g)
				if o2[k2].k == "passa":
					v2 -= 3.0
				best2 = maxf(best2, v2)
			vals[k] = maxf(vals[k], best2)
	var best := -1e9
	var bi := o.size() - 1
	for k in o.size():
		var v: float = vals[k] + randf_range(-rumore, rumore)
		if v > best:
			best = v
			bi = k
	return bi

static func _carta_speciazione(m: Motore, g: int, id: int) -> bool:
	for ori in ["A", "B"]:
		var od: Dictionary = Motore.MUT[id][ori]
		if od.forma != "" and int(od.max) >= 1 and m.specie(g, od.forma) == null:
			return true
	return false

static func _simula_resto(c: Motore, g: int, liv: int) -> void:
	var giri := 0
	while not c.s.fine and not c.s.rich.is_empty() and giri < 60:
		giri += 1
		var r: Dictionary = c.s.rich
		if int(r.get("per", r.g)) != g:
			# gli altri giocatori: si ferma prima della dispersione altrui (livello 3 continua)
			if liv < 3 or r.tipo == "azione":
				return
			c.scegli(int(r.get("per", r.g)), _rapida(c, int(r.get("per", r.g))))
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

## Pesi della valutazione (in decimi di punto). Regolati con i tornei IA contro IA (tests/torneo.gd).
static var W := {
	"mappa": 10.0, "mappa_fut": 3.0, "pericolo": 2.0, "neo": 7.0, "punto": 10.0,
	"emozione": 10.0, "emozione_fut": 6.0, "linguaggio": 60.0, "potenziale": 5.0,
	"rango": 7.0, "forza": 1.0, "carta": 1.5, "rischio": 8.0, "lazzaro": 25.0,
	"avv": 0.6, "strumento": 4.0, "specie": 30.0, "spazio": 3.0, "medea": 2.0, "taglia": 2.0, "mari": 30.0, "pianta": 8.0,
}

## Quanto sta bene il giocatore g: la sua stima meno quella del rivale più forte.
static func valore(c: Motore, g: int) -> float:
	var s: Dictionary = c.s
	if s.fine and c.pianeta() and (c.mari() == 0 or str(s.get("verdetto", "")).begins_with("Sconfitta")):
		return -2000.0
	if s.fine:
		var cl: Array = s.get("classifica", [])
		var mio := 0.0
		var altro := -1e9
		for d in cl:
			if int(d.g) == g:
				mio = float(d.totale)
			else:
				altro = maxf(altro, float(d.totale))
		return (mio - altro) * 10.0 + (200.0 if mio > altro else 0.0)
	var pop := []
	for h in s.giocatori.size():
		pop.append(c.popolazione(h))
	var gs := g
	# su Venere chi è Medea guida la pianta automatica: la valuta come se fosse sua solo per i mari
	var mia := stima(c, gs, pop)
	var altro2 := -1e9
	for h in s.giocatori.size():
		if h != gs and c.in_gara(h):
			altro2 = maxf(altro2, stima(c, h, pop))
	if altro2 < -1e8:
		altro2 = 0.0
	var v := mia - float(W.avv) * altro2
	if c.pianeta():
		# senza mari perdono tutti; su Marte serve anche che la pianta sopravviva
		v += float(c.mari()) * float(W.mari)
		var gv := c.verde()
		if s.gioco == "marte" and gv >= 0 and gv != g:
			var vive := 0
			for e in s.esagoni:
				for x in e.P + e.E:
					if int(x.g) == gv and not x.p:
						vive += 1
			v += float(vive) * float(W.pianta)
			if s.giocatori[gv].specie.is_empty():
				v -= 300.0
	return v

## Stima del punteggio finale del giocatore g (in decimi di punto).
static func stima(c: Motore, g: int, pop: Array) -> float:
	var s: Dictionary = c.s
	var p: Dictionary = s.giocatori[g]
	var resto := clampf((11.0 - float(s.turno)) / 10.0, 0.0, 1.0)
	var v := 0.0
	for e in s.esagoni:
		for r in Motore.RUOLI:
			for x in e[r]:
				if int(x.g) == g:
					v += float(W.pericolo) if x.p else float(W.mappa) + float(W.mappa_fut) * resto
	var pt := c.punti(g)
	v += float(int(pt.fossili) + int(pt.archivio) + int(pt.ospiti) + int(pt.tableau)) * float(W.punto)
	if int(s.linguaggio) == g:
		v += float(W.linguaggio) * 3.0
	if p.lazzaro:
		v -= float(W.lazzaro)
	if c.ach() and int(s.get("medea", -1)) == g:
		# la carta Medea vale un punto solo se la si tiene fino alla fine
		v -= float(W.punto) * resto * 0.9
		v += float(W.medea)
	# premi fossili di fine era I: quanti rivali ha sotto di sé in popolazione
	if int(s.era) == 1:
		var sotto := 0.0
		for h in pop.size():
			if h != g:
				if pop[h] < pop[g]:
					sotto += 1.0
				elif pop[h] == pop[g]:
					sotto += 0.4
		var vicino := clampf(1.0 - float(s.et_mazzo.size()) / 5.0, 0.3, 1.0)
		v += sotto * float(W.rango) * vicino
	var rischio_mutageno := 2.5 + float(s.era)
	for f in p.specie:
		var sp: Dictionary = p.specie[f]
		if c.ach():
			rischio_mutageno = float(c.cuore_verde() if c.usa_cuore_verde(g, sp) else c.cuore_scuro()) - 0.5
			v += float(c.taglia(sp) - 1) * float(W.taglia) * (0.5 + 0.5 * resto)
		v += float(sp.neo) * float(W.neo)
		var em := c.emozioni(sp)
		v += em.size() * (float(W.emozione) + float(W.emozione_fut) * resto)
		if c.ha_linguaggio(sp):
			v += float(W.linguaggio)
		var n := float(c.conta_mappa(g, f))
		var forza := c.organi(sp, "Y") * 1.3 + c.organi(sp, "R") * 1.2 + c.organi(sp, "G") * 1.5
		forza += c.organi(sp, "B") * 2.2 + c.organi(sp, "W") * 2.0
		v += forza * float(W.forza) * (0.6 + 0.25 * minf(n, 6.0)) * (0.4 + 0.6 * resto)
		var np := 0
		for mm in sp.mut:
			if not mm.p:
				np += 1
				v += float(W.carta) * resto
				for ori in ["A", "B"]:
					var od: Dictionary = Motore.MUT[int(mm.c)][ori]
					if od.forma != "" and p.specie.get(od.forma) == null:
						v += 1.2 * resto
		if np > 0 and resto > 0.0:
			v += float(_potenziale(c, sp, em.size())) * float(W.potenziale) * resto
		var lim := rischio_mutageno + 2.0 * c.organi(sp, "W")
		var bas: float = sp.bas.size()
		if bas > lim - 0.5:
			v -= (bas - lim + 1.0) * float(W.rischio) * resto
		var tot := float(c.organi_tot(sp))
		if tot > lim + 1.0:
			v -= (tot - lim - 1.0) * 1.5 * resto
		v += float(sp.str.size()) * float(W.strumento)
		# una specie in più vuol dire altri creeple da far nascere
		v += float(W.specie) * resto
		v += float(c.non_nati(g, f)) * float(W.spazio) * resto
	return v

## Quante emozioni in più darebbe la migliore promozione possibile di una carta non promossa.
static func _potenziale(c: Motore, sp: Dictionary, ora: int) -> int:
	var prom := []
	for m in sp.mut:
		if m.p:
			prom.append([c.orient(m).testa, c.orient(m).coda])
	var best := 0
	for m in sp.mut:
		if m.p:
			continue
		for ori in ["A", "B"]:
			var od: Dictionary = Motore.MUT[int(m.c)][ori]
			if od.forma != "" or int(od.max) < 1:
				continue
			var h: String = od.testa
			var t: String = od.coda
			var g := 0
			for x in prom:
				if h != "" and x[1] == h:
					g += 1
				if t != "" and x[0] == t:
					g += 1
			best = maxi(best, mini(g, 2))
	# solo stima: la catena reale può non usarle tutte
	return best if best > 0 else 0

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
