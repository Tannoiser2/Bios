class_name Tavolo
extends Control
## Il tavolo: barra delle fasi, carta evento, pannello delle decisioni, mappa, esposizione delle
## mutazioni, phylum dei giocatori. Ogni scelta del motore diventa un tocco su carte, esagoni o pulsanti.

signal scelta(k: int)            # indice dell'opzione scelta
signal menu
signal regole
signal consiglio

var m: Motore
var locali := []                 # posti che si giocano da questo schermo
var mappa: Mappa
var strato: Control              # finestre sopra il tavolo
var forma_disp := ""             # forma scelta nella dispersione
var aiuto := ""                  # frase del consiglio
var aiuto_k := -1
var W := 1920.0
var H := 1080.0
var _ri: Rect2                   # zona della mappa
var _due_file := false
var guida_dati := {}            # tutorial: riquadro della guida (titolo, testo, consiglio, perche, k)
var _pannello: Control
var _fondo: TextureRect
var _ultima_riga := ""

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_fondo = UI.quadro(UI.img("oceano.webp"), size, true)
	_fondo.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(_fondo)
	mappa = Mappa.new()
	add_child(mappa)
	mappa.tocca_esagono.connect(_esagono)
	_pannello = Control.new()
	_pannello.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_pannello.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_pannello)
	strato = Control.new()
	strato.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	strato.mouse_filter = MOUSE_FILTER_IGNORE
	strato.z_index = 50
	add_child(strato)
	resized.connect(func(): if m: aggiorna(m))

## Ridisegna tutto dallo stato del motore.
func aggiorna(mm: Motore) -> void:
	m = mm
	W = size.x
	H = size.y
	UI.svuota(_pannello)
	var L := clampf(W * 0.235, 300, 470)
	var Rw := clampf(W * 0.225, 290, 460)
	var top := 66.0
	var cx := L + 10
	var cw := W - L - Rw - 20
	# esposizione: due file da cinque carte, una sotto l'altra se c'è spazio, altrimenti in riga
	var cardw := minf((cw - 120) / 10.0 - 6, 150)
	var cardh := cardw * 1.527
	var disph := cardh + 58
	_due_file = cardw < 90
	if _due_file:
		# schermo stretto (iPad): due file da cinque, con il nome della fila a sinistra
		cardw = minf((cw - 130) / 5.0 - 6, 150)
		cardh = cardw * 1.527
		var maxh := H * 0.36
		if 2 * (cardh + 22) + 16 > maxh:
			cardh = (maxh - 16) / 2.0 - 22
			cardw = cardh / 1.527
		disph = 2 * (cardh + 22) + 16
	_ri = Rect2(cx, top + 4, cw, H - top - disph - 12)
	var serb := Rect2()
	if m.ach():
		# tabellone del serbatoio: accanto alle carte esposte se c'è posto, altrimenti a sinistra della mappa
		var larg_carte := 5 * (cardw + 6) + (130.0 if _due_file else 0.0) + (0.0 if _due_file else 5 * (cardw + 6) + 24)
		var libero := cw - larg_carte - 30
		var hb := disph - 12
		if libero >= hb * 0.40:
			serb = Rect2(cx + cw - minf(libero, hb * 0.482) - 8, H - disph + 2, minf(libero, hb * 0.482), hb)
		else:
			# schermo stretto: serbatoio compatto, tre colonne di dischi (si tocca per il tabellone intero)
			var sh := _ri.size.y
			var sw := 78.0
			serb = Rect2(_ri.position, Vector2(sw, sh))
			_ri = Rect2(_ri.position + Vector2(sw + 8, 0), Vector2(_ri.size.x - sw - 8, _ri.size.y))
	mappa.position = _ri.position
	mappa.size = _ri.size
	mappa.imposta(m)
	_barra(Rect2(0, 0, W, top))
	_colonna_sinistra(Rect2(8, top + 6, L - 8, H - top - 12))
	_esposizione(Rect2(cx, H - disph - 4, cw, disph), cardw, cardh)
	_giocatori(Rect2(W - Rw, top + 6, Rw - 8, H - top - 12))
	if m.ach():
		_serbatoio(serb)
	_evidenzia()

# ---------------------------------------------------------------- barra in alto
func _barra(r: Rect2) -> void:
	var b := UI.pannello(UI.SCURO, Color.TRANSPARENT, 0, 0, true)
	UI.metti(_pannello, b, r)
	var lg := UI.quadro(UI.img("logo.webp"), Vector2(250, 26))
	UI.metti(_pannello, lg, Rect2(14, 18, 250, 30))
	var s: Dictionary = m.s
	var era := "Era I · Paleozoico" if int(s.era) == 1 else "Era II · Mesozoico"
	var t := UI.testo("Turno %d di 11   %s" % [int(s.turno), era], 24, UI.CARTA, UI.font_cond, false)
	UI.metti(_pannello, t, Rect2(282, 18, 340, 32))
	# fasi
	var fasi := [["eventi", "Eventi"], ["azioni", "Azioni"], ["disperdi", "Dispersione"], ["seppellisci", "Sepolture"]]
	var cur := _fase()
	var x := 640.0
	for f in fasi:
		var att: bool = f[0] == cur
		var w := 150.0
		var p := UI.pannello(UI.OCRA if att else Color(1, 1, 1, 0.08), Color.TRANSPARENT, 0, 16, false)
		UI.metti(_pannello, p, Rect2(x, 14, w, 38))
		var l := UI.testo(f[1], 24, UI.INCHIOSTRO if att else UI.CARTA2, UI.font_cond_b, false)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UI.metti(_pannello, l, Rect2(x, 16, w, 34))
		x += w + 8
	var bx := W - 12
	for d in [["Menu", func(): menu.emit()], ["Regole", func(): regole.emit()], ["Consiglio", func(): consiglio.emit()]]:
		var bt := UI.bottone(d[0], d[1], 22, Color(1, 1, 1, 0.1), UI.CARTA2, UI.CARTA)
		bx -= 132
		UI.metti(_pannello, bt, Rect2(bx, 12, 124, 42))

func _fase() -> String:
	var r: Dictionary = m.s.rich
	if r.is_empty():
		return "seppellisci" if m.s.fine else ""
	match r.tipo:
		"azione", "neotenia", "madre", "ospite", "strumento", "resuscita", "taglia":
			return "azioni"
		"disperdi":
			return "disperdi"
		"endotermo":
			return "seppellisci"
		_:
			return "eventi"

# ---------------------------------------------------------------- colonna sinistra: evento, decisione, diario
func _colonna_sinistra(r: Rect2) -> void:
	var s: Dictionary = m.s
	var y := r.position.y
	var ew := r.size.x
	var eh := ew * 524.0 / 800.0
	if m.ach() and int(s.carta) > 0:
		# carta ET e carta biosfera affiancate
		var mw := (ew - 8) / 2.0
		var mh := mw * 524.0 / 800.0
		var ct2 := UI.quadro(UI.img("carte/et%02d.webp" % int(s.carta)), Vector2(mw, mh))
		UI.metti(_pannello, ct2, Rect2(r.position.x, y, mw, mh))
		var b2 := Button.new()
		b2.flat = true
		b2.focus_mode = FOCUS_NONE
		b2.pressed.connect(func(): lente_evento(int(s.carta)))
		UI.metti(_pannello, b2, Rect2(r.position.x, y, mw, mh))
		var bx2 := r.position.x + mw + 8
		if int(s.get("bio", 0)) > 0:
			var bio := int(s.bio)
			UI.metti(_pannello, UI.quadro(UI.img("carte/bio%d.webp" % bio), Vector2(mw, mh)), Rect2(bx2, y, mw, mh))
			var b3 := Button.new()
			b3.flat = true
			b3.focus_mode = FOCUS_NONE
			b3.pressed.connect(func(): lente_bio(bio))
			UI.metti(_pannello, b3, Rect2(bx2, y, mw, mh))
		else:
			var pp := UI.pannello(Color(0.12, 0.11, 0.1, 0.85), Color.TRANSPARENT, 0, 10, false)
			UI.metti(_pannello, pp, Rect2(bx2, y, mw, mh))
			var lt := UI.testo("Biosfera stabile" if mh < 110 else "Biosfera stabile: nessuna carta biosfera in questo turno.", 17 if mh < 110 else 19, UI.CARTA, UI.font_cond_b)
			lt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			lt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			UI.metti(_pannello, lt, Rect2(bx2 + 8, y + 4, mw - 16, mh - 8))
		eh = mh
	elif int(s.carta) > 0:
		var ct := UI.quadro(UI.img("carte/et%02d.webp" % int(s.carta)), Vector2(ew, eh))
		UI.metti(_pannello, ct, Rect2(r.position.x, y, ew, eh))
		var bt := Button.new()
		bt.flat = true
		bt.focus_mode = FOCUS_NONE
		bt.pressed.connect(func(): lente_evento(int(s.carta)))
		UI.metti(_pannello, bt, Rect2(r.position.x, y, ew, eh))
	else:
		var p := UI.pannello(UI.CARTA)
		UI.metti(_pannello, p, Rect2(r.position.x, y, ew, eh))
		var tt := UI.titolo("ORDOVICIANO", 30, UI.INCHIOSTRO)
		UI.metti(_pannello, tt, Rect2(r.position.x + 20, y + 18, ew - 40, 40))
		var tx := UI.testo("Primo turno: nessun evento. Le coste sono appena state invase da funghi e piccole piante; nell'entroterra non c'è ancora vita. Si gioca dal phylum con lo scheletro più alto.", 21, UI.GRIGIO)
		UI.metti(_pannello, tx, Rect2(r.position.x + 20, y + 62, ew - 40, eh - 70))
	y += eh + 10
	var dh := r.size.y - eh - 10 - 150
	_decisione(Rect2(r.position.x, y, ew, dh))
	_diario(Rect2(r.position.x, y + dh + 8, ew, 142))

func _diario(r: Rect2) -> void:
	var p := UI.pannello(Color(0.06, 0.06, 0.05, 0.8), Color.TRANSPARENT, 0, 12, false)
	UI.metti(_pannello, p, r)
	var righe: Array = m.s.diario.slice(-5)
	var y := r.position.y + 8
	for t in righe:
		var l := UI.testo(t.strip_edges(), 17, UI.CARTA2, UI.font_txt, false)
		l.clip_text = true
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		UI.metti(_pannello, l, Rect2(r.position.x + 12, y, r.size.x - 24, 24))
		y += 26

func _mio_turno() -> bool:
	var r: Dictionary = m.s.rich
	return not r.is_empty() and locali.has(int(r.g))

func _decisione(r: Rect2) -> void:
	var p := UI.pannello(UI.CARTA, Color.TRANSPARENT, 0, 14, true)
	UI.metti(_pannello, p, r)
	var s: Dictionary = m.s
	var x := r.position.x + 16
	var w := r.size.x - 32
	var y := r.position.y + 12
	if s.fine:
		var t := UI.titolo("Partita finita", 30)
		UI.metti(_pannello, t, Rect2(x, y, w, 40))
		return
	var rq: Dictionary = s.rich
	if rq.is_empty():
		return
	var g := int(rq.g)
	var col: String = s.giocatori[g].col
	# chi sceglie
	var band := UI.pannello(UI.GIOCATORE[col], Color(0, 0, 0, 0.4), 2, 10, false)
	UI.metti(_pannello, band, Rect2(x, y, w, 44))
	var nm := UI.testo(m.nome(g) + "  ·  " + Motore.PHYLUM[col], 24, UI.TESTO_SU[col], UI.font_cond_b, false)
	UI.metti(_pannello, nm, Rect2(x + 12, y + 6, w - 24, 34))
	y += 52
	var testo: String = rq.testo
	if rq.tipo == "azione":
		testo = "Azioni rimaste: %d" % int(s.azioni)
	var tl := UI.testo(testo, 22, UI.INCHIOSTRO, UI.font_gras)
	UI.metti(_pannello, tl, Rect2(x, y, w, 56))
	y += 58
	if not _mio_turno():
		var at := UI.testo("Tocca a %s: sceglie dal suo telefono." % m.nome(g) if not s.giocatori[g].ia else "%s sta pensando..." % m.nome(g), 22, UI.GRIGIO)
		UI.metti(_pannello, at, Rect2(x, y, w, 60))
		return
	var o: Array = rq.opz
	var bott := []      # [testo, k o callable, colore]
	match rq.tipo:
		"azione":
			var aiuto_testo := "Tocca una carta dell'esposizione per mutare, o la scheda di un phylum per promuovere."
			if s.giocatori[g].lazzaro:
				aiuto_testo = "Non hai più creeple: resuscita l'archetipo."
			var at2 := UI.testo(aiuto_testo, 19, UI.GRIGIO)
			UI.metti(_pannello, at2, Rect2(x, y, w, 50))
			y += 52
			var prom := false
			for k in o.size():
				var op: Dictionary = o[k]
				match op.k:
					"popola", "neotenia", "resuscita", "taglia":
						bott.append([op.t, k, UI.CARTA])
					"medea":
						bott.append([op.t, k, Color(0.93, 0.62, 0.60)])
					"promuovi":
						prom = true
			if prom:
				bott.append(["Promuovi una mutazione...", func(): tableau(g), UI.LIME])
			for k in o.size():
				if o[k].k == "passa":
					bott.append(["Passa", k, UI.CARTA2])
		"disperdi":
			var forme := {}
			for op in o:
				forme[op.f] = true
			if forma_disp == "" or not forme.has(forma_disp):
				forma_disp = forme.keys()[0]
			var bx := x
			for f in Motore.FORME:
				if not forme.has(f):
					continue
				var sp = m.specie(g, f)
				var n := int(sp.neo) if sp else 0
				var att: bool = f == forma_disp
				var bt := UI.bottone("%s  %d" % [Motore.NOME_FORMA_PL[f], n], func(): forma_disp = f; aggiorna(m), 20, UI.OCRA if att else UI.CARTA2)
				UI.metti(_pannello, bt, Rect2(bx, y, (w - 8) / 2.0 - 4, 46))
				bx += (w - 8) / 2.0 + 4
				if bx > x + w - 20:
					bx = x
					y += 52
			if bx != x:
				y += 52
			var spg = m.specie(g, forma_disp)
			var at3 := UI.testo("Tocca un esagono evidenziato: in alto carnivoro, in basso erbivoro. Punti di dispersione: %d." % (m.punti_dispersione(spg) if spg else 1), 19, UI.GRIGIO)
			UI.metti(_pannello, at3, Rect2(x, y, w, 52))
			y += 54
			_legenda(Rect2(x, y, w, 30))
			y += 36
			for k in o.size():
				if o[k].k == "torna" and o[k].f == forma_disp:
					bott.append(["Torna fra i non nati", k, UI.CARTA2])
		_:
			for k in o.size():
				bott.append([o[k].t, k, UI.CARTA])
	# pulsanti: tutti visibili, testo più piccolo se sono tanti
	var spazio := r.end.y - y - 10
	var n := bott.size()
	if n == 0:
		return
	var colonne := 1 if n * 50 <= spazio else 2
	var righe := ceili(float(n) / colonne)
	var bh := clampf(spazio / righe - 6, 34, 58)
	var fs := 22 if bh >= 48 else (19 if bh >= 40 else 17)
	var bw := (w - 6 * (colonne - 1)) / colonne
	for i in n:
		var b: Array = bott[i]
		var cb: Callable
		if b[1] is Callable:
			cb = b[1]
		else:
			var kk: int = b[1]
			cb = func(): scelta.emit(kk)
		var colore: Color = b[2]
		if not (b[1] is Callable) and int(b[1]) == aiuto_k:
			colore = UI.LIME
		var bt := UI.bottone(b[0], cb, fs, colore)
		UI.metti(_pannello, bt, Rect2(x + (i % colonne) * (bw + 6), y + (i / colonne) * (bh + 6), bw, bh))

func _legenda(r: Rect2) -> void:
	var voci := [[Color(0.35, 0.85, 0.4), "libero"], [UI.OCRA, "vinci la contesa"], [UI.ROSSO, "perdi"]]
	var x := r.position.x
	for v in voci:
		var d := Disegno.new(func(c: Control): c.draw_rect(Rect2(0, 6, 18, 18), v[0]))
		UI.metti(_pannello, d, Rect2(x, r.position.y, 20, 30))
		var l := UI.testo(v[1], 18, UI.GRIGIO, UI.font_cond, false)
		UI.metti(_pannello, l, Rect2(x + 24, r.position.y + 2, 140, 26))
		x += 34 + UI.font_cond.get_string_size(v[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 18

# ---------------------------------------------------------------- esposizione delle mutazioni
func _esposizione(r: Rect2, cw: float, ch: float) -> void:
	var p := UI.pannello(Color(0.07, 0.07, 0.06, 0.78), Color.TRANSPARENT, 0, 14, false)
	UI.metti(_pannello, p, r)
	var s: Dictionary = m.s
	var x := r.position.x + 10
	var opz := _opzioni_muta()
	for riga in ["ry", "bg"]:
		var y0 := r.position.y + 26
		var x0 := x
		var et := UI.testo("METABOLISMO" if riga == "ry" else "DARWIN", 17, UI.OCRA if riga == "ry" else UI.BLU, UI.font_cond_b, false)
		if _due_file:
			y0 = r.position.y + 8 + (0.0 if riga == "ry" else ch + 22)
			x0 = r.position.x + 120
			UI.metti(_pannello, et, Rect2(r.position.x + 10, y0 + ch / 2 - 11, 108, 22))
		else:
			UI.metti(_pannello, et, Rect2(x, r.position.y + 4, cw * 5, 22))
		for i in 5:
			var id := int(s.esp[riga][i])
			var cr := Rect2(x0 + i * (cw + 6), y0, cw, ch)
			var costo := UI.testo("costo %d" % Motore.COSTI_ESPOSTE[i], 16, UI.CARTA2, UI.font_cond, false)
			costo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			UI.metti(_pannello, costo, Rect2(cr.position.x, cr.end.y + 2, cw, 22))
			if id <= 0:
				continue
			var t := UI.quadro(UI.carta(id), cr.size)
			UI.metti(_pannello, t, cr)
			var scegli: Array = opz.get("%s%d" % [riga, i], [])
			if not scegli.is_empty():
				var cons: bool = scegli.has(aiuto_k)
				var sel := Disegno.new(func(c: Control): c.draw_rect(Rect2(Vector2.ZERO, c.size).grow(3 if cons else 2), UI.OCRA if cons else UI.LIME, false, 8.0 if cons else 4.0))
				UI.metti(_pannello, sel, cr)
			var bt := Button.new()
			bt.flat = true
			bt.focus_mode = FOCUS_NONE
			bt.pressed.connect(func(): _tocca_carta(id, scegli))
			UI.metti(_pannello, bt, cr)
		x += 5 * (cw + 6) + 24

func _opzioni_muta() -> Dictionary:
	var d := {}
	if not _mio_turno() or m.s.rich.tipo != "azione":
		return d
	var o: Array = m.s.rich.opz
	for k in o.size():
		if o[k].k == "muta":
			var ch := "%s%d" % [o[k].r, int(o[k].i)]
			if not d.has(ch):
				d[ch] = []
			d[ch].append(k)
	return d

## Carta toccata: grande, con i pulsanti per prenderla (uno per specie che può permettersela).
func _tocca_carta(id: int, scegli: Array) -> void:
	var f := _finestra(Vector2(minf(W * 0.82, 1180), minf(H * 0.86, 860)))
	var r: Rect2 = f.get_meta("r")
	var ch := r.size.y - 120
	var cw := ch / 1.527
	var mc: Dictionary = Motore.MUT[id]
	UI.metti(f, UI.quadro(UI.carta(id), Vector2(cw, ch)), Rect2(20, 20, cw, ch))
	UI.metti(f, UI.quadro(UI.carta(id, true), Vector2(cw, ch)), Rect2(40 + cw, 20, cw, ch))
	var x := 60 + cw * 2
	var w := r.size.x - x - 20
	var y := 24.0
	UI.metti(f, UI.titolo(mc.n.to_upper(), 30), Rect2(x, y, w, 40))
	y += 46
	var info := "Organi extra: %s.\nPromossa: «%s» oppure «%s»." % [_organi_testo(mc.piu), mc.A.n, mc.B.n]
	if int(mc.horror):
		info += "\nIcona della pianta carnivora: il Verde può prenderla anche se è rossa o gialla."
	var it := UI.testo(info, 22, UI.INCHIOSTRO)
	UI.metti(f, it, Rect2(x, y, w, 130))
	y += 134
	for ori in ["A", "B"]:
		var tx := UI.testo(_descr_orient(mc[ori]), 20, UI.GRIGIO)
		UI.metti(f, tx, Rect2(x, y, w, 70))
		y += 72
	var by := r.size.y - 76
	var o: Array = m.s.rich.opz if not m.s.rich.is_empty() else []
	var bw := (r.size.x - 40) / maxf(1, scegli.size() + 1) - 8
	var bx := 20.0
	for k in scegli:
		var op: Dictionary = o[k]
		var kk: int = k
		var bt := UI.bottone("Prendila %s (costo %d)" % [Motore.AI_[op.f], int(op.costo)], func(): chiudi(); scelta.emit(kk), 22, UI.LIME)
		UI.metti(f, bt, Rect2(bx, by, bw, 56))
		bx += bw + 8
	var chb := UI.bottone("Chiudi", chiudi, 22)
	UI.metti(f, chb, Rect2(bx, by, bw if not scegli.is_empty() else 200, 56))

func _organi_testo(p: String) -> String:
	var a := []
	for c in p:
		a.append(Motore.ORGANO_BREVE[c])
	return ", ".join(a) if not a.is_empty() else "nessuno"

func _descr_orient(od: Dictionary) -> String:
	var t := "«%s»: taglia massima %d" % [od.n, int(od.max)]
	if od.forma != "":
		t += ", crea una nuova specie di %s" % Motore.NOME_FORMA_PL[od.forma].to_lower()
	if od.piu != "":
		t += ", organi extra " + _organi_testo(od.piu)
	if od.testa != "":
		t += ", testa di %s" % Motore.EMOZIONE[od.testa]
	if od.coda != "":
		t += ", coda di %s" % Motore.EMOZIONE[od.coda]
	if int(od.mutualismo):
		t += ", mutualismo"
	if od.recessione != "":
		t += ", recessione " + Motore.ORGANO_BREVE[od.recessione]
	if int(od.scheletro) >= 0:
		t += ", numero scheletrico %d" % int(od.scheletro)
	if m != null and m.ach():
		if int(od.veleno):
			t += ", velenosa (solo carnivori velenosi o più grandi la mangiano)"
		if od.mostro != "":
			t += ", mostro %s (vale tanti organi quanto la taglia)" % Motore.ORGANO_BREVE[od.mostro]
	elif int(od.veleno) or od.mostro != "":
		t += " (veleno e mostri non contano nel gioco Dente e Artiglio)"
	return t + "."

# ---------------------------------------------------------------- giocatori
func _giocatori(r: Rect2) -> void:
	var s: Dictionary = m.s
	var n: int = s.giocatori.size()
	var h := (r.size.y - (n - 1) * 8) / n
	if not guida_dati.is_empty():
		# tutorial: schede compatte in alto, sotto il riquadro della guida
		h = minf(h, 150)
		var yg := r.position.y + n * (h + 8)
		_riquadro_guida(Rect2(r.position.x, yg, r.size.x, r.end.y - yg))
	var y := r.position.y
	for g in s.ordine:
		_scheda(g, Rect2(r.position.x, y, r.size.x, h))
		y += h + 8

func _riquadro_guida(r: Rect2) -> void:
	var d := guida_dati
	var pn := UI.pannello(Color(0.99, 0.97, 0.9), UI.LIME, 4, 14, true)
	UI.metti(_pannello, pn, r)
	var w := r.size.x - 28
	var ha_k := d.has("k") and int(d.k) >= 0
	var basso := 62.0 if ha_k else 12.0
	var testo := str(d.get("testo", ""))
	var cons := ""
	if d.has("consiglio"):
		cons = "TI CONSIGLIO: " + str(d.consiglio) + "\n" + str(d.get("perche", ""))
	# riduce il carattere finché tutto entra nel riquadro, senza barre di scorrimento
	var fs := 19
	var disp := r.size.y - 50 - basso
	while fs > 13:
		var h1 := UI.font_txt.get_multiline_string_size(testo, HORIZONTAL_ALIGNMENT_LEFT, w, fs).y if testo != "" else 0.0
		var h2 := UI.font_txt.get_multiline_string_size(cons, HORIZONTAL_ALIGNMENT_LEFT, w, fs).y if cons != "" else 0.0
		if (h1 + h2) * 1.1 + 24 <= disp:
			break
		fs -= 1
	UI.metti(pn, UI.titolo(str(d.get("titolo", "")).to_upper(), 20), Rect2(14, 10, w, 30))
	var y := 46.0
	if testo != "":
		var t1 := UI.testo(testo, fs)
		var h1b := UI.font_txt.get_multiline_string_size(testo, HORIZONTAL_ALIGNMENT_LEFT, w, fs).y
		h1b *= 1.1
		UI.metti(pn, t1, Rect2(14, y, w, h1b + 4))
		y += h1b + 18
	if cons != "":
		var fondo := Disegno.new(func(c: Control): c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(0.79, 0.84, 0.27, 0.22)))
		var h2b := UI.font_txt.get_multiline_string_size(cons, HORIZONTAL_ALIGNMENT_LEFT, w, fs).y * 1.1
		UI.metti(pn, fondo, Rect2(8, y - 4, w + 12, h2b + 10))
		UI.metti(pn, UI.testo(cons, fs), Rect2(14, y, w, h2b + 4))
	if ha_k:
		var kk := int(d.k)
		var b := UI.bottone("Gioca la mossa consigliata", func(): chiudi(); scelta.emit(kk), 19, UI.LIME)
		UI.metti(pn, b, Rect2(14, r.size.y - 56, w, 46))

func _scheda(g: int, r: Rect2) -> void:
	var s: Dictionary = m.s
	var p: Dictionary = s.giocatori[g]
	var col: String = p.col
	var attivo: bool = not s.rich.is_empty() and int(s.rich.g) == g
	var pn := UI.pannello(UI.CARTA, UI.OCRA if attivo else Color.TRANSPARENT, 4 if attivo else 0, 12, true)
	UI.metti(_pannello, pn, r)
	var band := UI.pannello(UI.GIOCATORE[col], Color.TRANSPARENT, 0, 10, false)
	UI.metti(_pannello, band, Rect2(r.position.x, r.position.y, r.size.x, 40))
	var nm := UI.testo("%s · %s" % [p.nome, Motore.PHYLUM[col]], 22, UI.TESTO_SU[col], UI.font_cond_b, false)
	nm.clip_text = true
	UI.metti(_pannello, nm, Rect2(r.position.x + 12, r.position.y + 5, r.size.x - 130, 32))
	var pt := m.punti(g)
	if m.ach() and int(s.get("medea", -1)) == g:
		var md := UI.pannello(Color(0.55, 0.08, 0.10), Color.WHITE, 2, 8, false)
		UI.metti(_pannello, md, Rect2(r.end.x - 212, r.position.y + 7, 84, 28))
		var ml := UI.testo("MEDEA", 18, Color.WHITE, UI.font_cond_b, false)
		ml.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UI.metti(_pannello, ml, Rect2(r.end.x - 212, r.position.y + 8, 84, 26))
		nm.size.x = r.size.x - 230
	var sc := UI.testo("%d punti" % int(pt.totale), 22, UI.TESTO_SU[col], UI.font_cond_b, false)
	sc.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	UI.metti(_pannello, sc, Rect2(r.end.x - 120, r.position.y + 5, 108, 32))
	var y := r.position.y + 46
	var info := "In mappa %d · fossili %d · archivio %d%s" % [m.creeple_in_mappa(g), int(p.fossili), p.archivio.size(), " · LAZZARO" if p.lazzaro else ""]
	var il := UI.testo(info, 17, UI.GRIGIO, UI.font_cond, false)
	UI.metti(_pannello, il, Rect2(r.position.x + 12, y, r.size.x - 24, 22))
	y += 24
	var righe: int = p.specie.size()
	var rh := minf(46, (r.end.y - y - 6) / maxf(1, righe))
	for f in Motore.FORME:
		var sp = p.specie.get(f)
		if sp == null:
			continue
		var riga := Disegno.new(_disegna_specie.bind(g, f, rh))
		UI.metti(_pannello, riga, Rect2(r.position.x + 8, y, r.size.x - 16, rh))
		y += rh
	var bt := Button.new()
	bt.flat = true
	bt.focus_mode = FOCUS_NONE
	bt.tooltip_text = ""
	bt.pressed.connect(func(): tableau(g))
	UI.metti(_pannello, bt, r)

func _disegna_specie(c: Control, g: int, f: String, rh: float) -> void:
	var sp = m.specie(g, f)
	if sp == null:
		return
	var col: String = m.s.giocatori[g].col
	var h := rh
	UI.disegna_creeple(c, Vector2(h * 0.55, h * 0.5), h * 0.62, f, col, false)
	var fnt := UI.font_cond_b
	var fs := int(clampf(h * 0.48, 14, 22))
	var tx := "%d" % m.conta_mappa(g, f)
	c.draw_string(fnt, Vector2(h * 1.15, h * 0.68), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UI.INCHIOSTRO)
	var sub := "+%d" % int(sp.neo) if int(sp.neo) > 0 else ""
	c.draw_string(UI.font_cond, Vector2(h * 1.15 + 26, h * 0.68), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, fs - 4, UI.GRIGIO)
	# cubetti per colore: basali pieni, extra con il +
	var x := h * 1.15 + 58
	if m.ach():
		# dado della taglia, poi veleno
		var ld := clampf(h * 0.5, 12, 22)
		UI.disegna_dado(c, Rect2(x, h * 0.5 - ld / 2, ld, ld), m.taglia(sp), UI.GIOCATORE[col] if col != "W" else Color(0.85, 0.83, 0.78), UI.TESTO_SU[col] if col != "W" else UI.INCHIOSTRO)
		x += ld + 8
		if m.velenosa(sp):
			c.draw_circle(Vector2(x + ld * 0.4, h * 0.5), ld * 0.4, Color(0.1, 0.1, 0.1))
			c.draw_circle(Vector2(x + ld * 0.4, h * 0.5), ld * 0.18, UI.ROSSO)
			x += ld + 4
	var lato := clampf(h * 0.42, 10, 20)
	for cc in ["R", "Y", "G", "B", "W"]:
		var nb := 0
		for o in sp.bas:
			if o == cc:
				nb += 1
		var tot := m.organi(sp, cc)
		if tot == 0:
			continue
		var mostro := false
		for mm in sp.mut:
			if mm.get("mostro", "") == cc:
				mostro = true
		UI.disegna_cubo(c, Vector2(x + lato * 0.5, h * 0.5), lato, UI.ORGANO[cc], false)
		if mostro:
			c.draw_arc(Vector2(x + lato * 0.5, h * 0.5), lato * 0.78, 0, TAU, 20, UI.ROSSO, 2.5)
		var lab := "%d" % tot
		if tot > nb:
			lab = "%d" % tot if nb == 0 else "%d" % tot
		c.draw_string(fnt, Vector2(x + lato + 3, h * 0.66), lab, HORIZONTAL_ALIGNMENT_LEFT, -1, fs - 2, UI.INCHIOSTRO)
		x += lato + 22
	# emozioni e strumenti
	var em := m.emozioni(sp)
	for e in em:
		UI.disegna_emozione(c, Vector2(x + lato * 0.5, h * 0.5), lato * 0.5, e, true)
		x += lato + 4
	if not sp.str.is_empty():
		c.draw_string(fnt, Vector2(x + 4, h * 0.66), ", ".join(sp.str.map(func(t): return Motore.NOME_STRUMENTO[t])), HORIZONTAL_ALIGNMENT_LEFT, -1, fs - 4, UI.VIOLA)

# ---------------------------------------------------------------- mappa: evidenziazioni e tocchi
func _evidenzia() -> void:
	mappa.evid = {}
	mappa.segna = {}
	var rq: Dictionary = m.s.rich
	if rq.is_empty():
		mappa.queue_redraw()
		return
	var g := int(rq.g)
	var o: Array = rq.opz
	var verde := Color(0.35, 0.85, 0.4)
	match rq.tipo:
		"disperdi":
			var per := {}
			for op in o:
				if op.k != "metti" or op.f != forma_disp:
					continue
				var i := int(op.e)
				if not per.has(i):
					per[i] = []
				per[i].append(op)
			for i in per:
				var lettere := []
				var col := verde
				var cons := false
				for op in per[i]:
					lettere.append("C" if op.r == "C" else "E")
					if op.esito == "perde" and col == verde:
						col = UI.ROSSO
					elif op.esito == "vince":
						col = UI.OCRA
					if aiuto_k >= 0 and o.find(op) == aiuto_k:
						cons = true
				var tx := " ".join(lettere)
				if cons:
					tx = "Consigliato " + tx
					col = UI.LIME
				mappa.evid[i] = {"col": col, "testo": tx}
			# madri della forma scelta
			for e in m.s.esagoni:
				for rr in ["E", "C"]:
					for c in e[rr]:
						if int(c.g) == g and c.f == forma_disp:
							mappa.segna[int(e.id)] = Color(1, 1, 1, 0.55)
		"madre", "resuscita", "malattia", "endotermo", "medea_da", "medea_a":
			for op in o:
				if op.has("e"):
					mappa.evid[int(op.e)] = {"col": UI.OCRA, "testo": ""}
				if op.has("da"):
					mappa.segna[int(op.da)] = UI.ROSSO
	mappa.queue_redraw()

func _esagono(i: int, alto: bool) -> void:
	if not _mio_turno():
		_info_esagono(i)
		return
	var rq: Dictionary = m.s.rich
	var o: Array = rq.opz
	var cand := []
	for k in o.size():
		var op: Dictionary = o[k]
		if int(op.get("e", -1)) != i:
			continue
		if rq.tipo == "disperdi" and op.f != forma_disp:
			continue
		cand.append(k)
	if cand.is_empty():
		_info_esagono(i)
		return
	if cand.size() == 1:
		scelta.emit(cand[0])
		return
	# preferisce il ruolo indicato dal tocco (in alto carnivoro, in basso erbivoro)
	if rq.tipo == "disperdi":
		var vuoto := "C" if alto else "E"
		for k in cand:
			if o[k].r == vuoto:
				_conferma_piazza(k, cand)
				return
	_scegli_fra(cand)

func _conferma_piazza(k: int, cand: Array) -> void:
	_scegli_fra(cand, k)

func _scegli_fra(cand: Array, evidenziata := -1) -> void:
	var o: Array = m.s.rich.opz
	var f := _finestra(Vector2(620, 120 + cand.size() * 70))
	var r: Rect2 = f.get_meta("r")
	UI.metti(f, UI.titolo("Scegli", 28), Rect2(20, 16, 400, 36))
	var y := 64.0
	for k in cand:
		var op: Dictionary = o[k]
		var t: String = op.t
		if op.has("esito") and op.esito != "":
			t += " · " + {"libero": "posto libero", "vince": "vinci la contesa", "perde": "perdi la contesa"}[op.esito]
		var kk: int = k
		var bt := UI.bottone(t, func(): chiudi(); scelta.emit(kk), 21, UI.LIME if k == evidenziata else UI.CARTA)
		UI.metti(f, bt, Rect2(20, y, r.size.x - 40, 60))
		y += 68

func _info_esagono(i: int) -> void:
	var e: Dictionary = m.s.esagoni[i]
	var f := _finestra(Vector2(600, 400))
	UI.metti(f, UI.titolo(m.nome_esagono(i).to_upper(), 26), Rect2(20, 16, 560, 36))
	var b := m.bioma(e)
	var t := "Bioma: %s. Corridore: %s.\n" % [Motore.BIOMA[b], "giallo (inseguimento)" if Motore.CORRIDORE[b] == "Y" else "rosso (agguato)"]
	if m.ach():
		var dsc: String = e.get("d", "")
		if dsc != "" and not e.get("off", false):
			t = "Bioma: %s (%s sotto il disco). Corridore: %s.\n" % [Motore.BIOMA[b], Motore.BIOMA[e.b].to_lower(), "giallo (inseguimento)" if Motore.CORRIDORE[b] == "Y" else "rosso (agguato)"]
		t += "Latitudine %d, nicchia di umidità %s.\n" % [m.latitudine(int(e.r)), "verde (umida)" if m.umidita(i) == "G" else "bianca (arida)"]
	for rr in ["C", "E"]:
		for c in e[rr]:
			t += "%s %s di %s%s\n" % ["Carnivoro" if rr == "C" else "Erbivoro", Motore.NOME_FORMA[c.f].to_lower(), m.nome(int(c.g)), " (in pericolo)" if c.p else ""]
	if e.C.is_empty() and e.E.is_empty():
		t += "Nessun creeple."
	UI.metti(f, UI.testo(t, 21), Rect2(20, 60, 560, 260))
	UI.metti(f, UI.bottone("Chiudi", chiudi, 22), Rect2(420, 336, 160, 50))

# ---------------------------------------------------------------- finestre
func _finestra(dim: Vector2) -> Control:
	chiudi()
	var velo := ColorRect.new()
	velo.color = Color(0, 0, 0, 0.55)
	velo.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	velo.mouse_filter = MOUSE_FILTER_STOP
	velo.gui_input.connect(func(ev): if ev is InputEventMouseButton and ev.pressed: chiudi())
	strato.add_child(velo)
	dim = Vector2(minf(dim.x, W - 20), minf(dim.y, H - 20))
	var p := UI.pannello(UI.CARTA, UI.INCHIOSTRO, 2, 16, true)
	var r := Rect2((Vector2(W, H) - dim) / 2, dim)
	UI.metti(strato, p, r)
	p.set_meta("r", Rect2(Vector2.ZERO, dim))
	return p

func chiudi() -> void:
	UI.svuota(strato)

func lente_evento(id: int) -> void:
	var w := minf(W * 0.8, 1100)
	var f := _finestra(Vector2(w, w * 524 / 800 + 100))
	var r: Rect2 = f.get_meta("r")
	UI.metti(f, UI.quadro(UI.img("carte/et%02d.webp" % id), Vector2(w - 40, (w - 40) * 524 / 800)), Rect2(20, 20, w - 40, (w - 40) * 524 / 800))
	var ev: Dictionary = Motore.ET[id]
	if m.ach():
		var righe := [Motore.descrivi_alto(ev.alto)] + Motore.descrivi_passi(ev.passi)
		_lente_testo(f, r, righe, w)
		return
	var eff := []
	if int(ev.mutageno):
		eff.append("mutageno")
	if ev.rad != "":
		eff.append("radiazione " + ("metabolica e darwiniana" if ev.rad.length() > 2 else ("darwiniana" if ev.rad == "BG" else "metabolica")))
	if int(ev.epidemia):
		eff.append("epidemia")
	var t := "Nel gioco Dente e Artiglio conta: " + (", ".join(eff) if not eff.is_empty() else "solo l'ordine di gioco") + "."
	UI.metti(f, UI.testo(t, 22), Rect2(20, r.size.y - 70, w - 240, 56))
	UI.metti(f, UI.bottone("Chiudi", chiudi, 22), Rect2(w - 200, r.size.y - 70, 180, 52))

func _lente_testo(f: Control, r: Rect2, righe: Array, w: float) -> void:
	var t := "\n".join(righe)
	var fs := 21
	while fs > 14 and UI.font_txt.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, w - 260, fs).y > 92:
		fs -= 1
	UI.metti(f, UI.testo(t, fs), Rect2(20, r.size.y - 96, w - 250, 90))
	UI.metti(f, UI.bottone("Chiudi", chiudi, 22), Rect2(w - 200, r.size.y - 70, 180, 52))

func lente_bio(id: int) -> void:
	var w := minf(W * 0.8, 1100)
	var hh := (w - 40) * 524 / 800
	if hh + 130 > H - 20:
		hh = H - 150
		w = hh * 800 / 524 + 40
	var f := _finestra(Vector2(w, hh + 130))
	var r: Rect2 = f.get_meta("r")
	UI.metti(f, UI.quadro(UI.img("carte/bio%d.webp" % id), Vector2(w - 40, hh)), Rect2(20, 20, w - 40, hh))
	var b: Dictionary = Motore.BIO[id]
	var righe := ["Carta %s, cratone colpito: %s." % [Motore.NOME_MAZZO[b.mazzo], b.cr]] + Motore.descrivi_passi(b.passi)
	_lente_testo(f, r, righe, w)

## Tabellone del serbatoio: ossigeno, nuvole e atmosfera con i loro dischi (D10).
const POS_OSSIGENO := [[177, 1815], [250, 1727], [177, 1635], [250, 1545], [177, 1455], [250, 1363], [177, 1272], [104, 1180], [177, 1090], [104, 1000], [177, 908], [104, 818], [177, 727], [104, 635], [177, 545], [104, 450], [177, 360], [104, 270]]
const POS_NUVOLE := [1810, 1672, 1535, 1397, 1260, 1122, 985, 850, 712, 575, 437, 300]
const POS_ATMOSFERA := [1800, 1675, 1545, 1420, 1290, 1165, 1040, 910, 785, 655, 530, 400, 275]

func _serbatoio(r: Rect2) -> void:
	if r.size.x < 100:
		_serbatoio_compatto(r)
		return
	var tex := UI.img("serbatoio.webp")
	var sc := minf(r.size.x / 938.0, r.size.y / 1945.0)
	var dim := Vector2(938, 1945) * sc
	var rr := Rect2(r.position + Vector2((r.size.x - dim.x) / 2, 0), dim)
	var d := Disegno.new(func(c: Control): _disegna_serbatoio(c, tex, sc, false))
	UI.metti(_pannello, d, rr)
	var bt := Button.new()
	bt.flat = true
	bt.focus_mode = FOCUS_NONE
	bt.pressed.connect(lente_serbatoio)
	UI.metti(_pannello, bt, rr)
	# il clima sotto il tabellone, se resta spazio
	var resto := r.size.y - dim.y
	if resto > 30:
		var lt := UI.testo(Motore.NOME_CLIMA[m.clima()], 20, UI.CARTA, UI.font_cond_b, false)
		lt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UI.metti(_pannello, lt, Rect2(r.position.x, rr.end.y + 2, r.size.x, 28))

func _serbatoio_compatto(r: Rect2) -> void:
	var pn := UI.pannello(Color(0.07, 0.07, 0.06, 0.85), Color.TRANSPARENT, 0, 10, false)
	UI.metti(_pannello, pn, r)
	var d := Disegno.new(func(c: Control):
		var s: Dictionary = m.s
		var cols := [[Color(0.20, 0.45, 0.20), 18, int(s.serb.O)], [Color(0.55, 0.60, 0.66), 12, int(s.serb.N)], [Color(0.75, 0.42, 0.18), 13, s.serb.A.size()]]
		var cw := (c.size.x - 8) / 3.0
		var alto := c.size.y - 30
		for k in 3:
			var x := 4 + k * cw
			c.draw_rect(Rect2(x + 1, 22, cw - 2, alto), cols[k][0])
			var n: int = cols[k][1]
			var passo := alto / n
			var rd := minf(cw * 0.40, passo * 0.45)
			for j in n:
				var p := Vector2(x + cw / 2, 22 + alto - passo * (j + 0.5))
				if j < int(cols[k][2]):
					var colore := Color(0.25, 0.75, 0.30)
					if k == 1:
						colore = Color(0.97, 0.97, 0.95)
					elif k == 2:
						colore = Color(0.06, 0.06, 0.06) if s.serb.A[j] == "B" else Color(0.97, 0.97, 0.95)
					_disco(c, p, rd, colore)
				else:
					c.draw_arc(p, rd * 0.7, 0, TAU, 16, Color(1, 1, 1, 0.25), 1.0)
			c.draw_string(UI.font_cond_b, Vector2(x, 17), ["O2", "NUV", "ATM"][k], HORIZONTAL_ALIGNMENT_CENTER, cw, 13, UI.CARTA))
	UI.metti(_pannello, d, r)
	var bt := Button.new()
	bt.flat = true
	bt.focus_mode = FOCUS_NONE
	bt.pressed.connect(lente_serbatoio)
	UI.metti(_pannello, bt, r)

func _disegna_serbatoio(c: Control, tex: Texture2D, sc: float, grande: bool) -> void:
	if tex:
		c.draw_texture_rect(tex, Rect2(Vector2.ZERO, Vector2(938, 1945) * sc), false)
	var s: Dictionary = m.s
	var rd := 48.0 * sc
	for k in int(s.serb.O):
		var p: Array = POS_OSSIGENO[k]
		_disco(c, Vector2(p[0], p[1]) * sc, rd, Color(0.25, 0.72, 0.30))
	for k in int(s.serb.N):
		_disco(c, Vector2(441, POS_NUVOLE[k]) * sc, rd, Color(0.97, 0.97, 0.95))
	for k in s.serb.A.size():
		_disco(c, Vector2(726, POS_ATMOSFERA[k]) * sc, rd, Color(0.08, 0.08, 0.08) if s.serb.A[k] == "B" else Color(0.97, 0.97, 0.95))

func _disco(c: Control, p: Vector2, r: float, col: Color) -> void:
	c.draw_circle(p + Vector2(r * 0.1, r * 0.15), r, Color(0, 0, 0, 0.4))
	c.draw_circle(p, r, col)
	c.draw_arc(p, r, 0, TAU, 28, Color(0, 0, 0, 0.75), maxf(1.5, r * 0.1))
	c.draw_arc(p, r * 0.6, 0, TAU, 24, Color(1, 1, 1, 0.3) if col.v < 0.9 else Color(0, 0, 0, 0.15), maxf(1.0, r * 0.07))

func lente_serbatoio() -> void:
	var f := _finestra(Vector2(minf(W - 40, 1200), H - 40))
	var r: Rect2 = f.get_meta("r")
	var hh := r.size.y - 40
	var sc := hh / 1945.0
	var tex := UI.img("serbatoio.webp")
	var d := Disegno.new(func(c: Control): _disegna_serbatoio(c, tex, sc, true))
	UI.metti(f, d, Rect2(20, 20, 938 * sc, hh))
	var x := 40 + 938 * sc
	var w := r.size.x - x - 20
	var s: Dictionary = m.s
	var verde := -1
	for g in s.giocatori.size():
		if s.giocatori[g].col == "G":
			verde = g
	var t := "CLIMA: %s (carte biosfera «%s»).\n\n" % [Motore.NOME_CLIMA[m.clima()].to_upper(), Motore.NOME_MAZZO[m.mazzo_biosfera()]]
	t += "Ossigeno %d%% (%d dischi): %d azioni per turno, limite di organi %d ai mutageni (cuore scuro). %s.\n\n" % [m.ossigeno_perc(), int(s.serb.O), int(Motore.DATI.serbatoio.ossigeno.azioni[s.serb.O]), int(Motore.DATI.serbatoio.ossigeno.cuori[s.serb.O]), "Ci sono microbi" if m.microbi() else "Zona degli incendi"]
	t += "Nuvole: albedo %s (%d dischi), limite di organi %d per il Verde (cuore verde). %s.\n\n" % [m.albedo(), int(s.serb.N), int(Motore.DATI.serbatoio.nuvole.cuori[s.serb.N]), "Cielo coperto" if m.nuvoloso() else ("Precipitazioni" if m.precipitazioni() else "Niente precipitazioni")]
	t += "Atmosfera: %d dischi su 13. Il Verde ha %d azioni. Con l'atmosfera piena arriva la serra galoppante e la partita finisce.\n\n" % [s.serb.A.size(), int(Motore.DATI.serbatoio.atmosfera.azioni[s.serb.A.size()])]
	t += "Ogni organo bianco alza di 2 il limite di organi. I dischi passano da una riserva all'altra con gli eventi; Medea decide dove (ora è %s)." % m.nome(int(s.medea))
	var fs := 22
	while fs > 14 and UI.font_txt.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, w, fs).y > r.size.y - 360:
		fs -= 1
	UI.metti(f, UI.titolo("SERBATOIO", 30), Rect2(x, 24, w, 40))
	UI.metti(f, UI.testo(t, fs), Rect2(x, 74, w, r.size.y - 360))
	var mw := minf(w * 0.5, 180.0)
	UI.metti(f, UI.quadro(UI.img("medea.webp"), Vector2(mw, mw * 1028 / 673)), Rect2(x, r.size.y - 30 - mw * 1028 / 673, mw, mw * 1028 / 673))
	UI.metti(f, UI.bottone("Chiudi", chiudi, 22), Rect2(r.size.x - 200, r.size.y - 72, 180, 52))

## Il tableau di un giocatore: tutte le specie con genotipo, organi, mutazioni e personalità.
## Se è il turno di azione di quel giocatore, le mutazioni si promuovono da qui.
func tableau(g: int) -> void:
	var f := _finestra(Vector2(W - 40, H - 40))
	var r: Rect2 = f.get_meta("r")
	var s: Dictionary = m.s
	var p: Dictionary = s.giocatori[g]
	var col: String = p.col
	var band := UI.pannello(UI.GIOCATORE[col], Color.TRANSPARENT, 0, 12, false)
	UI.metti(f, band, Rect2(0, 0, r.size.x, 56))
	UI.metti(f, UI.testo("%s · %s (%s) · numero scheletrico %d" % [p.nome, Motore.PHYLUM[col], Motore.SOTTO[col], int(p.skel)], 26, UI.TESTO_SU[col], UI.font_cond_b, false), Rect2(20, 12, r.size.x - 240, 36))
	UI.metti(f, UI.bottone("Chiudi", chiudi, 22), Rect2(r.size.x - 180, 6, 166, 44))
	var promo := {}
	if _mio_turno() and int(s.rich.g) == g and s.rich.tipo == "azione":
		var o: Array = s.rich.opz
		for k in o.size():
			if o[k].k == "promuovi":
				var ch: String = o[k].u
				if not promo.has(ch):
					promo[ch] = []
				promo[ch].append(k)
	var specie := []
	for ff in Motore.FORME:
		if p.specie.has(ff):
			specie.append(ff)
	if specie.is_empty():
		UI.metti(f, UI.testo("Nessuna specie in vita: alla prossima azione può resuscitare l'archetipo.", 26), Rect2(30, 90, r.size.x - 60, 60))
		return
	var colw := (r.size.x - 20) / specie.size()
	var x := 10.0
	for ff in specie:
		_colonna_specie(f, g, ff, Rect2(x, 66, colw - 10, r.size.y - 76), promo)
		x += colw

func _colonna_specie(f: Control, g: int, ff: String, r: Rect2, promo: Dictionary) -> void:
	var sp: Dictionary = m.specie(g, ff)
	var col: String = m.s.giocatori[g].col
	var pn := UI.pannello(Color(1, 1, 1, 0.55), Color(0, 0, 0, 0.15), 1, 12, false)
	UI.metti(f, pn, r)
	var y := r.position.y + 8
	var testa := Disegno.new(func(c: Control):
		UI.disegna_creeple(c, Vector2(30, 24), 34, ff, col, false))
	UI.metti(f, testa, Rect2(r.position.x + 8, y, 60, 48))
	UI.metti(f, UI.titolo(Motore.NOME_FORMA_PL[ff].to_upper(), 24), Rect2(r.position.x + 70, y + 8, r.size.x - 80, 32))
	y += 50
	var info := "In mappa %d · non nati %d · nuovi nati %d · dispersione %d" % [m.conta_mappa(g, ff), m.non_nati(g, ff), int(sp.neo), m.punti_dispersione(sp)]
	if m.ach():
		info += " · taglia %d (massimo %d)%s%s" % [m.taglia(sp), m.max_genotipo(sp), " · velenosa" if m.velenosa(sp) else "", " · endoterma" if m.endotermo(sp) else ""]
	UI.metti(f, UI.testo(info, 18, UI.GRIGIO, UI.font_cond), Rect2(r.position.x + 10, y, r.size.x - 20, 46))
	y += 46
	# genotipo
	var gh := 50.0
	if typeof(sp.gen) == TYPE_STRING:
		var aw := minf(r.size.x - 20, 300)
		gh = aw * 0.6
		UI.metti(f, UI.quadro(UI.img("arch_%s.webp" % col), Vector2(aw, gh)), Rect2(r.position.x + 10, y, aw, gh))
		if r.size.x - aw - 30 >= 140:
			UI.metti(f, UI.testo("Genotipo: archetipo", 18, UI.INCHIOSTRO, UI.font_cond_b, false), Rect2(r.position.x + aw + 20, y + 4, r.size.x - aw - 30, 24))
		else:
			UI.metti(f, UI.testo("Genotipo: archetipo", 18, UI.INCHIOSTRO, UI.font_cond_b, false), Rect2(r.position.x + 10, y + gh + 2, aw, 24))
			gh += 26
	else:
		var od: Dictionary = Motore.MUT[int(sp.gen.c)][sp.gen.o]
		var gw := 110.0
		gh = gw * 1.527
		var q := UI.quadro(UI.carta(int(sp.gen.c), true), Vector2(gw, gh))
		if sp.gen.o == "B":
			q.pivot_offset = Vector2(gw, gh) / 2
			q.rotation = PI
		UI.metti(f, q, Rect2(r.position.x + 10, y, gw, gh))
		var idg := int(sp.gen.c)
		var bg := Button.new()
		bg.flat = true
		bg.focus_mode = FOCUS_NONE
		bg.pressed.connect(func(): lente_mutazione(idg))
		UI.metti(f, bg, Rect2(r.position.x + 10, y, gw, gh))
		UI.metti(f, UI.testo("Genotipo:\n%s" % od.n, 19, UI.INCHIOSTRO, UI.font_gras), Rect2(r.position.x + gw + 20, y + 4, r.size.x - gw - 30, 60))
	y += gh + 6
	# organi basali
	var bas := Disegno.new(func(c: Control):
		c.draw_string(UI.font_cond_b, Vector2(0, 20), "Basali:", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, UI.INCHIOSTRO)
		var xx := 70.0
		for o in sp.bas:
			UI.disegna_cubo(c, Vector2(xx, 14), 20, UI.ORGANO[o])
			xx += 26
		if sp.bas.is_empty():
			c.draw_string(UI.font_cond, Vector2(xx, 20), "nessuno", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, UI.GRIGIO))
	UI.metti(f, bas, Rect2(r.position.x + 10, y, r.size.x - 20, 30))
	y += 34
	# carte: prima la personalità, poi le altre
	var carte := []
	for u in sp.pers:
		var mm := m._mut(sp, u)
		if not mm.is_empty():
			carte.append(mm)
	for mm in sp.mut:
		if not carte.has(mm):
			carte.append(mm)
	var n := carte.size()
	if n == 0:
		UI.metti(f, UI.testo("Nessuna mutazione.", 19, UI.GRIGIO), Rect2(r.position.x + 10, y, r.size.x - 20, 30))
		return
	var spazio := r.end.y - y - 8
	var extra := 0.0
	if not promo.is_empty():
		extra = 100.0
	var per_riga := 1
	var cww := 0.0
	var chh := 0.0
	for pr in range(1, n + 1):
		var rr := ceili(float(n) / pr)
		var w1 := (r.size.x - 20) / pr - 6
		var h1 := (spazio / rr) - extra - 6
		var cw1 := minf(w1, h1 / 1.527)
		if cw1 > cww:
			cww = cw1
			per_riga = pr
	cww = minf(cww, 260)
	chh = cww * 1.527
	for i in n:
		var mm: Dictionary = carte[i]
		var cx := r.position.x + 10 + (i % per_riga) * (cww + 6)
		var cy := y + (i / per_riga) * (chh + extra + 6)
		var tex := UI.carta(int(mm.c), mm.p)
		var q := UI.quadro(tex, Vector2(cww, chh))
		if mm.p and mm.o == "B":
			q.pivot_offset = Vector2(cww, chh) / 2
			q.rotation = PI
		UI.metti(f, q, Rect2(cx, cy, cww, chh))
		if sp.pers.has(mm.u):
			var seg := Disegno.new(func(c: Control): c.draw_rect(Rect2(Vector2.ZERO, c.size), UI.VIOLA, false, 4))
			UI.metti(f, seg, Rect2(cx, cy, cww, chh))
		var piu := Disegno.new(func(c: Control):
			var xx := 12.0
			for o in mm.piu:
				UI.disegna_cubo(c, Vector2(xx, 12), 18, UI.ORGANO[o], true)
				xx += 22)
		UI.metti(f, piu, Rect2(cx, cy + chh - 26, cww, 26))
		var bt := Button.new()
		bt.flat = true
		bt.focus_mode = FOCUS_NONE
		var idc := int(mm.c)
		bt.pressed.connect(func(): lente_mutazione(idc))
		UI.metti(f, bt, Rect2(cx, cy, cww, chh))
		if promo.has(mm.u):
			var o: Array = m.s.rich.opz
			var ks: Array = promo[mm.u]
			var by := cy + chh + 4
			for k in ks:
				var op: Dictionary = o[k]
				var od2: Dictionary = Motore.MUT[int(op.c)][op.o]
				var kk: int = k
				var tb := UI.bottone(("Nuova specie: " if op.spec != "" else "Promuovi: ") + od2.n, func(): chiudi(); scelta.emit(kk), 17, UI.LIME if op.spec != "" else UI.OCRA)
				UI.metti(f, tb, Rect2(cx, by, cww, 46))
				by += 50

func lente_mutazione(id: int) -> void:
	_tocca_carta(id, [])
