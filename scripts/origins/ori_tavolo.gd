class_name OriTavolo
extends Control
## Tavolo 2D di Bios: Origins: mappa della Terra (spostabile e ingrandibile), mazzo delle sfide e filosofia,
## mercato delle idee, schede dei giocatori, pannello delle decisioni con il diario.

signal scelta(k: int)
signal menu
signal regole

const D = preload("res://scripts/origins/ori_dati.gd")
const DISC_COL := {"C": Color(0.93, 0.91, 0.86), "P": Color(0.74, 0.60, 0.80), "I": Color(0.72, 0.10, 0.39)}
const DISC_TESTO := {"C": Color(0.13, 0.12, 0.12), "P": Color(0.13, 0.12, 0.12), "I": Color.WHITE}
const FILO_COL := Color(0.45, 0.22, 0.55)

var m: OriMotore
var locali := []
var mappa: OriMappa
var strato: Control
var _pannello: Control
var W := 1920.0
var H := 1080.0
var _bers_mappa := {}
var _bers_mercato := {}     # "C0" -> [k]
var _pagina := 0
var _ultimo_tipo := ""
# tutorial: guida
var guida := false
var consiglio := -1
var _chiave_cons := ""
var fasi_viste := {}
var _cons_mercato := ""

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var f := UI.quadro(UI.img("origins/sfondo.webp"), size, true)
	f.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(f)
	mappa = OriMappa.new()
	add_child(mappa)
	mappa.tocca.connect(_tocca_mappa)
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

func mio_turno() -> bool:
	if m == null:
		return false
	var g := m.chi_sceglie()
	return g >= 0 and locali.has(g)

# ================================================================ disegno generale
func aggiorna(mm: OriMotore) -> void:
	m = mm
	W = size.x
	H = size.y
	UI.svuota(_pannello)
	var tipo := str(m.s.rich.get("tipo", ""))
	if tipo != _ultimo_tipo:
		_pagina = 0
		_ultimo_tipo = tipo
	_calcola_bersagli()
	_calcola_consiglio()
	var top := clampf(H * 0.06, 46, 66)
	_barra(Rect2(0, 0, W, top))
	var dx := clampf(W * 0.31, 400, 620)
	var dec_h := clampf(H * 0.25, 190, 290)
	var bw := W - dx - 24
	mappa.position = Vector2(8, top + 6)
	mappa.size = Vector2(bw, H - top - dec_h - 20)
	mappa.bersagli = _bers_mappa
	mappa.consiglio = ""
	_cons_mercato = ""
	if consiglio >= 0:
		for ch in _bers_mappa:
			if (_bers_mappa[ch] as Array).has(consiglio):
				mappa.consiglio = ch
		for ch in _bers_mercato:
			if (_bers_mercato[ch] as Array).has(consiglio):
				_cons_mercato = ch
	mappa.imposta(m)
	var cornice := UI.pannello(Color.TRANSPARENT, Color(0.1, 0.08, 0.06), 3, 6, false)
	cornice.mouse_filter = MOUSE_FILTER_IGNORE
	UI.metti(_pannello, cornice, Rect2(mappa.position - Vector2(2, 2), mappa.size + Vector2(4, 4)))
	UI.metti(_pannello, UI.bottone("Mappa intera", func(): mappa.adatta(), 15, UI.CARTA2), Rect2(mappa.position.x + 8, mappa.position.y + 8, 130, 34))
	_decisione(Rect2(8, H - dec_h - 8, bw, dec_h))
	var x0 := W - dx - 8
	var y := top + 6
	var mazzo_h := clampf(H * 0.15, 120, 170)
	_mazzo(Rect2(x0, y, dx, mazzo_h))
	y += mazzo_h + 6
	var merc_h := clampf(H * 0.24, 190, 270)
	_mercato(Rect2(x0, y, dx, merc_h))
	y += merc_h + 6
	_giocatori(Rect2(x0, y, dx, H - y - 8))
	if guida and mio_turno() and not m.s.rich.is_empty() and not fasi_viste.has(str(m.s.rich.tipo)):
		fasi_viste[str(m.s.rich.tipo)] = true
		mostra_fase(str(m.s.rich.tipo))
	elif guida and mio_turno() and m.av() and str(m.s.rich.get("tipo", "")) == "attivita" and m.slot_corrente(m.chi_sceglie()).has("iv") and not fasi_viste.has("invenzione"):
		fasi_viste["invenzione"] = true
		mostra_fase("invenzione")

func _calcola_consiglio() -> void:
	if not guida or m.s.rich.is_empty() or not mio_turno():
		consiglio = -1
		_chiave_cons = ""
		return
	var r: Dictionary = m.s.rich
	var ch := "%d|%d|%s|%s|%d" % [int(m.s.giro), int(m.s.turno), r.tipo, r.testo, (r.opz as Array).size()]
	if ch == _chiave_cons:
		return
	_chiave_cons = ch
	consiglio = OriIA.scegli(m.copia(), 3) if (r.opz as Array).size() > 1 else 0

func mostra_fase(tipo: String) -> void:
	var f: Array = OriGuida.fase(tipo)
	var dim := Vector2(minf(W * 0.62, 900), minf(H * 0.62, 520))
	var p := _finestra(dim)
	var r: Rect2 = p.get_meta("r")
	UI.metti(p, UI.titolo(("La guida · %s" % f[0]).to_upper(), 26 if r.size.x > 700 else 20), Rect2(24, 18, r.size.x - 48, 40))
	var fs := 21 if r.size.x > 700 else 17
	while fs > 13 and UI.font_txt.get_multiline_string_size(f[1], HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 48, fs).y > r.size.y - 160:
		fs -= 1
	UI.metti(p, UI.testo(f[1], fs), Rect2(24, 70, r.size.x - 48, r.size.y - 150))
	UI.metti(p, UI.bottone("Ho capito", chiudi, 24, UI.LIME), Rect2(r.size.x - 244, r.size.y - 74, 220, 56))

func _pannello_guida(r: Rect2) -> void:
	UI.metti(_pannello, UI.pannello(Color(0.12, 0.17, 0.14), Color(0.85, 0.7, 0.2), 2, 10, false), r)
	var x := r.position.x + 12
	var w := r.size.x - 24
	var y := r.position.y + 8
	var fs := int(clampf(r.size.y * 0.068, 13, 18))
	var rich: Dictionary = m.s.rich
	if m.s.fine or rich.is_empty() or not mio_turno():
		UI.metti(_pannello, UI.testo("LA GUIDA", fs + 2, Color(0.95, 0.8, 0.3), UI.font_cond_b, false), Rect2(x, y, w, fs + 8))
		y += fs + 10
		var chi := "" if rich.is_empty() else "È il turno di %s: guarda cosa fa, qui sotto il diario della partita." % m.nome(int(rich.g))
		var max_r := int((r.end.y - y - fs * 2.6) / (fs + 3))
		var t := chi + "\n" + "\n".join(m.s.diario.slice(-maxi(1, max_r)))
		var l := UI.testo(t, fs - 1, Color(0.88, 0.88, 0.80), UI.font_cond, true)
		l.clip_text = true
		l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		UI.metti(_pannello, l, Rect2(x, y, w, r.end.y - y - 8))
		return
	var f: Array = OriGuida.fase(str(rich.tipo))
	UI.metti(_pannello, UI.testo(("La guida · " + f[0]).to_upper(), fs + 1, Color(0.95, 0.8, 0.3), UI.font_cond_b, false), Rect2(x, y, w, fs + 8))
	y += fs + 10
	var bh := clampf(r.size.y * 0.17, 34, 46)
	var cons := ""
	if consiglio >= 0 and consiglio < (rich.opz as Array).size():
		cons = "Ti consiglio: %s.\n%s" % [str(rich.opz[consiglio].t), OriGuida.perche(m, consiglio)]
		if mappa.consiglio != "":
			cons += "\nÈ il punto cerchiato di verde sulla mappa."
		elif _cons_mercato != "":
			cons += "\nÈ l'idea bordata di verde nel mercato."
	var hh := r.end.y - y - bh - 14
	var fs2 := fs
	while fs2 > 11 and UI.font_txt.get_multiline_string_size(cons, HORIZONTAL_ALIGNMENT_LEFT, w, fs2).y > hh:
		fs2 -= 1
	var l2 := UI.testo(cons, fs2, Color(0.95, 0.94, 0.88), UI.font_txt, true)
	l2.clip_text = true
	UI.metti(_pannello, l2, Rect2(x, y, w, hh))
	var by := r.end.y - bh - 8
	var t2 := str(rich.tipo)
	UI.metti(_pannello, UI.bottone("Spiegami la fase", func(): mostra_fase(t2), int(bh * 0.4), UI.CARTA2), Rect2(x, by, w * 0.45, bh))
	if consiglio >= 0:
		var kk := consiglio
		UI.metti(_pannello, UI.bottone("Fai la mossa consigliata", func(): chiudi(); scelta.emit(kk), int(bh * 0.4), UI.OCRA), Rect2(x + w * 0.47, by, w * 0.53, bh))

func _barra(r: Rect2) -> void:
	var b := UI.pannello(Color(0.10, 0.07, 0.05, 0.94), Color.TRANSPARENT, 0, 0, false)
	UI.metti(_pannello, b, r)
	var s: Dictionary = m.s
	var fs := int(clampf(r.size.y * 0.42, 17, 27))
	UI.metti(_pannello, UI.titolo("BIOS: ORIGINS", fs, Color(0.96, 0.92, 0.82)), Rect2(16, r.size.y * 0.2, fs * 9.0, r.size.y * 0.62))
	var att := m.attivo() if int(s.att) >= 0 else 0
	var info := "Epoca %s · Giro %d · Turno di %s · Filosofia: %s" % [D.EPOCA_NOME[int(s.epoca)], int(s.giro) + 1, m.nome(att), D.FILO[s.filo].n]
	var no: String = D.FILO[s.filo].no
	if no != "":
		info += " (niente punteggio %s)" % D.DISC_NOME[no].to_lower()
	var il := UI.testo(info, int(fs * 0.78), Color(0.88, 0.84, 0.74), UI.font_cond_b, false)
	il.clip_text = true
	UI.metti(_pannello, il, Rect2(24 + fs * 9.0, r.size.y * 0.24, W - fs * 9.0 - 300, r.size.y * 0.6))
	UI.metti(_pannello, UI.bottone("Regole", func(): regole.emit(), int(fs * 0.75)), Rect2(W - 236, 6, 108, r.size.y - 12))
	UI.metti(_pannello, UI.bottone("Menu", func(): menu.emit(), int(fs * 0.75)), Rect2(W - 120, 6, 108, r.size.y - 12))

func _calcola_bersagli() -> void:
	_bers_mappa = {}
	_bers_mercato = {}
	if m.s.rich.is_empty() or not mio_turno():
		return
	var o: Array = m.s.rich.opz
	for k in o.size():
		var x: Dictionary = o[k]
		var ch := ""
		if x.has("spot"):
			ch = "s%d" % int(x.spot)
		elif x.has("hex"):
			ch = "h%d" % int(x.hex)
		elif m.s.rich.tipo == "clima" and x.has("h"):
			ch = "h%d" % int(x.h)
		if ch != "":
			if not _bers_mappa.has(ch):
				_bers_mappa[ch] = []
			_bers_mappa[ch].append(k)
			continue
		if x.k in ["spec", "inv"]:
			var cm := "%s%d" % [x.d, int(x.r)]
			if not _bers_mercato.has(cm):
				_bers_mercato[cm] = []
			_bers_mercato[cm].append(k)

# ================================================================ mazzo delle sfide e filosofia
func _mazzo(r: Rect2) -> void:
	UI.metti(_pannello, UI.pannello(Color(0.95, 0.92, 0.86, 0.96), Color.TRANSPARENT, 0, 12, true), r)
	var c := m.cima()
	var ch := r.size.y - 16
	var cw := ch * 520.0 / 340.0
	cw = minf(cw, r.size.x * 0.48)
	ch = cw * 340.0 / 520.0
	var rc := Rect2(r.position.x + 8, r.position.y + 8, cw, ch)
	if c.is_empty():
		UI.metti(_pannello, UI.testo("Mazzo finito", 18), rc)
	elif c.t == "sfida":
		UI.metti(_pannello, UI.quadro(UI.img("origins/ch%d_%02d.webp" % [int(c.e) + 1, int(c.i)]), rc.size), rc)
		var ee := int(c.e)
		var ii := int(c.i)
		var bt := _bottone_invisibile(func(): lente_sfida(ee, ii))
		UI.metti(_pannello, bt, rc)
	else:
		var ec := int(c.e)
		UI.metti(_pannello, Disegno.new(func(ci: Control): disegna_cometa(ci, ec)), rc)
		UI.metti(_pannello, _bottone_invisibile(func(): lente_cometa(ec)), rc)
	# quante sfide fino alla cometa
	var n := 0
	for x in m.s.sfide:
		if x.t == "cometa":
			break
		n += 1
	var tx := r.position.x + 16 + cw
	var tw := r.size.x - cw - 24
	var testo := ("In cima al mazzo:\n" + ("cometa!" if n == 0 else "%d sfid%s prima della cometa" % [n, "a" if n == 1 else "e"]))
	UI.metti(_pannello, UI.testo(testo, int(clampf(r.size.y * 0.12, 13, 17)), UI.INCHIOSTRO, UI.font_cond_b), Rect2(tx, r.position.y + 6, tw, r.size.y * 0.36))
	var fr := Rect2(tx, r.position.y + r.size.y * 0.38, tw, r.size.y * 0.6)
	UI.metti(_pannello, Disegno.new(_disegna_filo), fr)
	UI.metti(_pannello, _bottone_invisibile(lente_filosofia), fr)

func _bottone_invisibile(cb: Callable) -> Button:
	var bt := Button.new()
	bt.flat = true
	bt.focus_mode = FOCUS_NONE
	bt.pressed.connect(cb)
	return bt

## diagramma della filosofia: centro e tre bracci (Industria in alto, Politica a sinistra, Cultura a destra)
func _disegna_filo(ci: Control) -> void:
	var w := ci.size.x
	var h := ci.size.y
	var fs := int(clampf(h * 0.15, 11, 16))
	ci.draw_string(UI.font_cond_b, Vector2(0, fs), "Filosofia: " + str(D.FILO[m.s.filo].n), HORIZONTAL_ALIGNMENT_CENTER, w, fs, UI.INCHIOSTRO)
	var passo := minf(w / 7.5, (h - fs - 4) * 0.36)
	var c := Vector2(w / 2, h - passo * 0.4)
	var pos := {"S": c}
	for k in 3:
		pos["I%d" % (k + 1)] = c + Vector2(0, -passo * 0.66 * (k + 1))
		pos["P%d" % (k + 1)] = c + Vector2(-passo * (k + 1), 0)
		pos["C%d" % (k + 1)] = c + Vector2(passo * (k + 1), 0)
	for k in pos:
		var p: Vector2 = pos[k]
		var dd: Dictionary = D.FILO[k]
		var col: Color = DISC_COL.get(dd.fav, Color(0.2, 0.2, 0.2))
		var rr := passo * 0.3
		ci.draw_circle(p, rr, col)
		ci.draw_arc(p, rr, 0, TAU, 20, Color(0.1, 0.1, 0.1), 1.5)
		if dd.no != "":
			ci.draw_line(p + Vector2(-rr * 0.6, -rr * 0.6), p + Vector2(rr * 0.6, rr * 0.6), Color(0.1, 0.1, 0.1, 0.6), 2)
	var q: Vector2 = pos[m.s.filo]
	var lato := passo * 0.34
	ci.draw_rect(Rect2(q - Vector2(lato, lato) / 2, Vector2(lato, lato)), FILO_COL)
	ci.draw_rect(Rect2(q - Vector2(lato, lato) / 2, Vector2(lato, lato)), Color.WHITE, false, 2)

static func disegna_cometa(ci: Control, e: int) -> void:
	var w := ci.size.x
	var h := ci.size.y
	var col: Color = [Color(0.12, 0.11, 0.11), Color(0.74, 0.60, 0.80), Color(0.93, 0.91, 0.86), Color(0.72, 0.10, 0.39)][e]
	ci.draw_rect(Rect2(0, 0, w, h), Color(0.95, 0.91, 0.82))
	ci.draw_rect(Rect2(0, 0, w, h * 0.24), col)
	var tc := Color.WHITE if e in [0, 3] else UI.INCHIOSTRO
	var nomi := ["L'ETÀ DEL POLITEISMO", "L'ETÀ DEGLI IMPERI", "L'ETÀ DELLA RAGIONE", "ESOGLOBALIZZAZIONE"]
	var fs := int(clampf(h * 0.1, 9, 26))
	ci.draw_string(UI.font_tit, Vector2(w * 0.04, h * 0.17), nomi[e], HORIZONTAL_ALIGNMENT_LEFT, w * 0.9, fs, tc)
	ci.draw_string(UI.font_tit, Vector2(0, h * 0.42), D.COMETE[e].to_upper(), HORIZONTAL_ALIGNMENT_CENTER, w, int(fs * 1.2), UI.INCHIOSTRO)
	var righe := ["Fine dell'epoca %s: non va all'asta." % D.EPOCA_NOME[e], "Chi la reclama: tutti subiscono un caos,", "si rinnova il mercato, punteggio della cometa."] if e < 3 else ["Fine della partita:", "chi la reclama chiude subito il gioco", "con il punteggio finale."]
	for i in righe.size():
		ci.draw_string(UI.font_txt, Vector2(w * 0.05, h * (0.58 + i * 0.13)), righe[i], HORIZONTAL_ALIGNMENT_LEFT, w * 0.9, int(fs * 0.72), UI.INCHIOSTRO)
	ci.draw_rect(Rect2(0, 0, w, h), Color(0.1, 0.1, 0.1), false, 2)

# ================================================================ mercato delle idee
func _mercato(r: Rect2) -> void:
	UI.metti(_pannello, UI.pannello(Color(0.16, 0.13, 0.10, 0.94), Color.TRANSPARENT, 0, 12, true), r)
	var fs := int(clampf(r.size.y * 0.075, 13, 18))
	UI.metti(_pannello, UI.testo("MERCATO DELLE IDEE · la riga in alto chiede 3 anziani, quella in basso 1", fs - 2, Color(0.88, 0.84, 0.74), UI.font_cond_b, false), Rect2(r.position.x + 10, r.position.y + 4, r.size.x - 20, fs + 6))
	var y0 := r.position.y + fs + 12
	var cw := (r.size.x - 16 - 12) / 3.0
	var rh := (r.end.y - y0 - 8 - 8) / 3.0
	for ci in 3:
		var d: String = D.DISC[ci]
		for row in 3:
			var c = m.s.mercato[d][row]
			var rr := Rect2(r.position.x + 8 + ci * (cw + 6), y0 + (2 - row) * (rh + 4), cw, rh)
			if c == null:
				var vu := UI.pannello(Color(1, 1, 1, 0.06), Color(1, 1, 1, 0.15), 1, 8, false)
				UI.metti(_pannello, vu, rr)
				continue
			var cc: Dictionary = c
			var chiave := "%s%d" % [d, row]
			var evid := _bers_mercato.has(chiave)
			var cons := chiave == _cons_mercato and _cons_mercato != ""
			UI.metti(_pannello, Disegno.new(func(dc: Control): _disegna_idea(dc, cc, evid, cons)), rr)
			var dd := d
			var rw := row
			UI.metti(_pannello, _bottone_invisibile(func(): _tocca_idea(dd, rw)), rr)

func _disegna_idea(ci: Control, c: Dictionary, evid: bool, cons := false) -> void:
	var w := ci.size.x
	var h := ci.size.y
	var d: String = c.d
	var idea: Array = D.IDEE[int(c.e)][d][int(c.i)]
	ci.draw_rect(Rect2(0, 0, w, h), Color(0.95, 0.91, 0.82))
	ci.draw_rect(Rect2(0, 0, w, h * 0.32), DISC_COL[d])
	var fs := int(clampf(h * 0.2, 10, 17))
	ci.draw_string(UI.font_cond_b, Vector2(5, h * 0.25), str(idea[0]).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, w - 10, fs, DISC_TESTO[d])
	var eur := ", ".join((idea[1] as Array).map(func(x): return m._nome_az(x)))
	ci.draw_string(UI.font_cond, Vector2(5, h * 0.55), "Eureka: " + eur, HORIZONTAL_ALIGNMENT_LEFT, w - 10, int(fs * 0.9), UI.INCHIOSTRO)
	# anziani
	var x := 8.0
	var rr := minf(h * 0.13, 9)
	for k in c.anz:
		var g := int(k)
		for i in int(c.anz[k]):
			var p := Vector2(x + rr, h - rr - 5)
			ci.draw_circle(p, rr, UI.GIOCATORE[m.col(g)])
			ci.draw_arc(p, rr, 0, TAU, 16, Color(0.95, 0.9, 0.7) if m.col(g) == "B" else Color(0.1, 0.1, 0.1), 1.5)
			x += rr * 2 + 3
	ci.draw_rect(Rect2(0, 0, w, h), Color(1, 0.8, 0.1) if evid else Color(0.1, 0.1, 0.1), false, 4 if evid else 1)
	if cons:
		ci.draw_rect(Rect2(3, 3, w - 6, h - 6), Color(0.2, 0.85, 0.35), false, 6)

func _tocca_idea(d: String, row: int) -> void:
	var ch := "%s%d" % [d, row]
	var opz: Array = _bers_mercato.get(ch, [])
	if opz.size() == 1:
		chiudi()
		scelta.emit(int(opz[0]))
		return
	lente_idea(d, row)

# ================================================================ giocatori
func _giocatori(r: Rect2) -> void:
	var s: Dictionary = m.s
	var n: int = s.giocatori.size()
	var h := (r.size.y - (n - 1) * 6) / n
	var y := r.position.y
	for g in s.ordine:
		_scheda(int(g), Rect2(r.position.x, y, r.size.x, h))
		y += h + 6

func _scheda(g: int, r: Rect2) -> void:
	var p: Dictionary = m.s.giocatori[g]
	var c: String = p.col
	var attivo: bool = int(m.s.att) >= 0 and m.attivo() == g
	UI.metti(_pannello, UI.pannello(Color(0.95, 0.92, 0.86, 0.96), Color(1, 0.8, 0.1) if attivo else Color.TRANSPARENT, 3 if attivo else 0, 12, true), r)
	UI.metti(_pannello, UI.pannello(UI.GIOCATORE[c], Color(0, 0, 0, 0.3), 1, 10, false), Rect2(r.position.x + 6, r.position.y + 6, r.size.x - 12, minf(32, r.size.y * 0.24)))
	var fs := int(clampf(r.size.y * 0.12, 12, 18))
	var pt := m.punti(g)
	var tit := "%s · %s · Corona %d: %s" % [p.nome, D.SPECIE[c], int(p.cn), D.DISC_NOME[p.corona]]
	var tl := UI.testo(tit, fs, UI.TESTO_SU[c], UI.font_cond_b, false)
	tl.clip_text = true
	UI.metti(_pannello, tl, Rect2(r.position.x + 14, r.position.y + 8, r.size.x - 120, minf(30, r.size.y * 0.22)))
	var pl := UI.testo("%d punti" % int(pt.totale), fs, UI.TESTO_SU[c], UI.font_cond_b, false)
	pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	UI.metti(_pannello, pl, Rect2(r.end.x - 120, r.position.y + 8, 106, minf(30, r.size.y * 0.22)))
	var y := r.position.y + minf(32, r.size.y * 0.24) + 10
	var gg := g
	UI.metti(_pannello, Disegno.new(func(ci: Control): _disegna_scheda(ci, gg)), Rect2(r.position.x + 8, y, r.size.x - 16, r.end.y - y - 6))
	UI.metti(_pannello, _bottone_invisibile(func(): tableau(gg)), r)

func _disegna_scheda(ci: Control, g: int) -> void:
	var p: Dictionary = m.s.giocatori[g]
	var w := ci.size.x
	var h := ci.size.y
	var fs := int(clampf(h * 0.2, 11, 16))
	var lh := fs + 4
	var righe := [
		"Cervello: emozioni %d · vocabolario %d · libero arbitrio %d · misticismo %d" % [int(p.emo), int(p.voc), int(p.lib), int(p.mist)],
		"Anziani %d · città %d (urbanizzazione %d) · migranti %d in mappa, %d in riserva" % [m.anziani(g), m.citta_di(g).size(), m.urbanizzazione(g), m.migranti_di(g).size(), int(p.pool)],
		"Dissidenti %d · diversità %d · fondazioni C %d, P %d, I %d · presagi %d" % [m.dissidenti(g), m.diversita(g), (p.tab.C as Array).size(), (p.tab.P as Array).size(), (p.tab.I as Array).size(), int(p.bell)]]
	if m.av():
		righe[1] = "Anziani %d · emissari %d · invenzioni %d · città %d · migranti %d (+%d in riserva)" % [m.anziani(g), m.emissari(g), m.n_invenzioni(g), m.citta_di(g).size(), m.migranti_di(g).size(), int(p.pool)]
	var y := 0.0
	for t in righe:
		if y + lh > h:
			break
		ci.draw_string(UI.font_cond, Vector2(0, y + fs), t, HORIZONTAL_ALIGNMENT_LEFT, w, fs, UI.INCHIOSTRO)
		y += lh
	# tecnologie
	if y + lh * 1.2 <= h + 2:
		var bw := w / 6.0
		for i in 6:
			var t: String = D.TECH[i]
			var rr := Rect2(i * bw + 1, y + 2, bw - 3, minf(lh * 1.3, h - y - 2))
			ci.draw_rect(rr, Color(0.25, 0.22, 0.2))
			var nome: String = D.TECH_NOME[t].left(5) + "."
			ci.draw_string(UI.font_cond_b, Vector2(rr.position.x + 4, rr.position.y + rr.size.y * 0.72), "%s %d" % [nome, m.tv(g, t)], HORIZONTAL_ALIGNMENT_LEFT, rr.size.x - 6, int(fs * 0.92), Color(0.95, 0.92, 0.84))

# ================================================================ decisione
func _decisione(r: Rect2) -> void:
	UI.metti(_pannello, UI.pannello(Color(0.96, 0.94, 0.89, 0.97), Color.TRANSPARENT, 0, 12, true), r)
	var s: Dictionary = m.s
	var rich: Dictionary = s.rich
	var dw := r.size.x * (0.42 if guida else 0.33)
	if guida:
		_pannello_guida(Rect2(r.end.x - dw - 8, r.position.y + 8, dw, r.size.y - 16))
	else:
		UI.metti(_pannello, UI.pannello(Color(0.14, 0.12, 0.10), Color.TRANSPARENT, 0, 10, false), Rect2(r.end.x - dw - 8, r.position.y + 8, dw, r.size.y - 16))
		var fs_d := int(clampf(r.size.y * 0.065, 12, 16))
		var max_r := int((r.size.y - 24) / (fs_d + 4))
		var dl := UI.testo("\n".join(s.diario.slice(-max_r)), fs_d, Color(0.88, 0.85, 0.78), UI.font_cond, true)
		dl.clip_text = true
		dl.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		UI.metti(_pannello, dl, Rect2(r.end.x - dw, r.position.y + 12, dw - 16, r.size.y - 24))
	var lw := r.size.x - dw - 32
	var x0 := r.position.x + 14
	if s.fine:
		UI.metti(_pannello, UI.titolo("PARTITA FINITA", 26), Rect2(x0, r.position.y + 12, lw, 36))
		return
	if rich.is_empty():
		return
	var g := int(rich.g)
	var c: String = m.col(g)
	UI.metti(_pannello, UI.pannello(UI.GIOCATORE[c], Color.TRANSPARENT, 0, 8, false), Rect2(x0, r.position.y + 10, lw, 34))
	var tit := UI.testo("%s · %s" % [_fase(rich.tipo), m.nome(g)], int(clampf(r.size.y * 0.085, 15, 21)), UI.TESTO_SU[c], UI.font_cond_b, false)
	tit.clip_text = true
	UI.metti(_pannello, tit, Rect2(x0 + 10, r.position.y + 13, lw - 20, 30))
	if not mio_turno():
		UI.metti(_pannello, UI.testo("Tocca a %s%s..." % [m.nome(g), " (IA)" if s.giocatori[g].ia else ""], 20, UI.GRIGIO, UI.font_cond_b, false), Rect2(x0, r.position.y + 54, lw, 30))
		return
	var y := r.position.y + 50
	# carta in gioco (asta, orientamento)
	var cx := x0
	var carta_r := Rect2()
	if rich.tipo in ["offerta", "piazza"]:
		var ee := -1
		var ii := -1
		if rich.tipo == "offerta":
			ee = int(s.asta.e)
			ii = int(s.asta.i)
		else:
			ee = int(rich.carta.e)
			ii = int(rich.carta.i)
		var chh := r.end.y - y - 10
		var cww := chh * 520.0 / 340.0
		carta_r = Rect2(x0, y, cww, chh)
		UI.metti(_pannello, UI.quadro(UI.img("origins/ch%d_%02d.webp" % [ee + 1, ii]), carta_r.size), carta_r)
		var e2 := ee
		var i2 := ii
		UI.metti(_pannello, _bottone_invisibile(func(): lente_sfida(e2, i2)), carta_r)
		cx = x0 + cww + 12
	elif rich.tipo == "attivita" and m.av():
		var sl := m.slot_corrente(g)
		if sl.has("iv"):
			var v: Dictionary = m.inv_di(g)[str(m.s.slot.col)][int(sl.iv)]
			var chh2 := r.end.y - y - 10
			var cww2 := chh2 * 340.0 / 520.0
			UI.metti(_pannello, Disegno.new(func(dc: Control): _disegna_invenzione(dc, v)), Rect2(x0, y, cww2, chh2))
			cx = x0 + cww2 + 12
	var aw := lw - (cx - x0)
	var spiega: String = rich.testo
	if not _bers_mappa.is_empty():
		spiega += ". Tocca un punto evidenziato sulla mappa."
	elif not _bers_mercato.is_empty():
		spiega += ". Tocca un'idea evidenziata nel mercato."
	var fs_t := int(clampf(r.size.y * 0.07, 14, 18))
	UI.metti(_pannello, UI.testo(spiega, fs_t, UI.INCHIOSTRO, UI.font_txt, true), Rect2(cx, y, aw, fs_t * 2.6))
	y += fs_t * 2.6 + 4
	var libere := []
	for k in (rich.opz as Array).size():
		var dentro := false
		for ch in _bers_mappa:
			if (_bers_mappa[ch] as Array).has(k):
				dentro = true
		for ch in _bers_mercato:
			if (_bers_mercato[ch] as Array).has(k):
				dentro = true
		if not dentro:
			libere.append(k)
	var disp_h := r.end.y - y - 8
	var n := libere.size()
	if n == 0:
		return
	var cols := clampi(int(aw / 250.0), 1, 4)
	var bh := 44.0
	var per_pag := maxi(1, int(disp_h / (bh + 6)) * cols)
	var pagine := ceili(float(n) / per_pag)
	if pagine > 1:
		per_pag = maxi(1, per_pag - 2)
		pagine = ceili(float(n) / per_pag)
	_pagina = clampi(_pagina, 0, pagine - 1)
	var vis := libere.slice(_pagina * per_pag, (_pagina + 1) * per_pag)
	var righe_b := ceili(float(vis.size() + (2 if pagine > 1 else 0)) / cols)
	bh = minf(48, disp_h / maxi(1, righe_b) - 6)
	var bwid := aw / cols - 8
	var fsb := int(clampf(bh * 0.4, 12, 18))
	var i := 0
	for k in vis:
		var x: Dictionary = rich.opz[k]
		var colb := UI.CARTA2 if x.k in ["passa", "salta", "basta"] else UI.CARTA
		if x.k in ["sfida", "cometa", "offri"]:
			colb = UI.LIME
		if guida:
			colb = UI.OCRA if k == consiglio else UI.CARTA
		var kk: int = k
		var b := UI.bottone(x.t, func(): chiudi(); scelta.emit(kk), fsb, colb)
		b.clip_text = true
		b.autowrap_mode = TextServer.AUTOWRAP_OFF
		b.tooltip_text = x.t
		UI.metti(_pannello, b, Rect2(cx + (i % cols) * (bwid + 8), y + (i / cols) * (bh + 6), bwid, bh))
		i += 1
	if pagine > 1:
		var pi := i
		var bp := UI.bottone("Precedenti", func(): _pagina -= 1; aggiorna(m), fsb, UI.CARTA2)
		bp.disabled = _pagina == 0
		UI.metti(_pannello, bp, Rect2(cx + (pi % cols) * (bwid + 8), y + (pi / cols) * (bh + 6), bwid, bh))
		pi += 1
		var bs := UI.bottone("Altre (%d/%d)" % [_pagina + 1, pagine], func(): _pagina += 1; aggiorna(m), fsb, UI.CARTA2)
		bs.disabled = _pagina >= pagine - 1
		UI.metti(_pannello, bs, Rect2(cx + (pi % cols) * (bwid + 8), y + (pi / cols) * (bh + 6), bwid, bh))

func _fase(t: String) -> String:
	return {"sfida": "1. Sfida", "clima": "Evento: clima", "offerta": "Asta", "piazza": "Nuova fondazione", "bonus_e": "Bonus dell'energia",
		"filo": "Filosofia", "attivita": "2. Attività", "bersaglio": "2. Attività", "spec": "Specializzare", "inventa": "Inventare", "neg": "Negoziazione"}.get(t, t)

func _tocca_mappa(ch: String) -> void:
	if ch.begins_with("i"):
		lente_esagono(int(ch.substr(1)))
		return
	var opz: Array = _bers_mappa.get(ch, [])
	if opz.is_empty():
		return
	if opz.size() == 1:
		chiudi()
		scelta.emit(int(opz[0]))
		return
	var f := _finestra(Vector2(minf(W * 0.6, 860), minf(H * 0.85, 140 + opz.size() * 58 + 70)))
	var r: Rect2 = f.get_meta("r")
	UI.metti(f, UI.titolo("SCEGLI LA MOSSA", 24), Rect2(20, 16, r.size.x - 40, 34))
	var y := 64.0
	var bh := minf(52, (r.size.y - 150) / opz.size() - 6)
	for k in opz:
		var x: Dictionary = m.s.rich.opz[k]
		var kk: int = k
		var b := UI.bottone(x.t, func(): chiudi(); scelta.emit(kk), int(clampf(bh * 0.4, 13, 20)), UI.CARTA)
		b.clip_text = true
		UI.metti(f, b, Rect2(20, y, r.size.x - 40, bh))
		y += bh + 6
	UI.metti(f, UI.bottone("Annulla", chiudi, 19, UI.CARTA2), Rect2(r.size.x - 220, r.size.y - 66, 200, 50))

# ================================================================ finestre
func _finestra(dim: Vector2) -> Control:
	chiudi()
	var velo := ColorRect.new()
	velo.color = Color(0, 0, 0, 0.6)
	velo.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	velo.mouse_filter = MOUSE_FILTER_STOP
	velo.gui_input.connect(func(ev): if ev is InputEventMouseButton and ev.pressed: chiudi())
	strato.add_child(velo)
	dim = Vector2(minf(dim.x, W - 20), minf(dim.y, H - 20))
	var p := UI.pannello(UI.CARTA, UI.INCHIOSTRO, 2, 16, true)
	UI.metti(strato, p, Rect2((Vector2(W, H) - dim) / 2, dim))
	p.set_meta("r", Rect2(Vector2.ZERO, dim))
	return p

func chiudi() -> void:
	UI.svuota(strato)

func spiega_sfida(e: int, i: int) -> String:
	var cd: Array = D.SFIDE[e][i]
	var righe := ["Epoca %s%s." % [D.EPOCA_NOME[e], " · religiosa: chi offre aggiunge il suo misticismo" if cd[1] else ""]]
	righe.append("Eventi a tutti, nell'ordine: %s (%s), poi %s (%s): %s." % [D.EV_NOME[cd[4]], D.EV_SPIEGA[cd[4]].trim_suffix("."), D.EV_NOME[cd[5]], cd[6], D.EV_SPIEGA[cd[5]].trim_suffix(".")])
	righe.append("Eureka per chi la vince: %s." % ", ".join((cd[7] as Array).map(func(x): return m._nome_az(x))))
	if cd[8] != "":
		righe.append("Requisito per tenerla come fondazione: %s almeno %s." % [D.TECH_NOME[str(cd[8]).left(1)], str(cd[8]).substr(1)])
	for o in 2:
		var b: Array = cd[2 + o]
		var op := (b[1] as Array).map(func(x): return m.testo_opzione(x) + (" (gioco avanzato, non usata)" if D.NON_USATE.has(str(x).split(">")[0]) and not m.av() else ""))
		righe.append("%s (%s): %s%s." % ["Orientata in su" if o == 0 else "Capovolta", D.DISC_NOME[b[0]], " / ".join(op), "; ha uno spazio per un dissidente" if b[2] else ""])
	return "\n".join(righe)

func lente_sfida(e: int, i: int) -> void:
	var f := _finestra(Vector2(minf(W * 0.9, 1400), minf(H * 0.9, 860)))
	var r: Rect2 = f.get_meta("r")
	var cw := minf(r.size.x * 0.5, (r.size.y - 100) * 520.0 / 340.0)
	var ch := cw * 340.0 / 520.0
	UI.metti(f, UI.quadro(UI.img("origins/ch%d_%02d.webp" % [e + 1, i]), Vector2(cw, ch)), Rect2(20, 20, cw, ch))
	var fs := int(clampf(r.size.y * 0.026, 15, 21))
	var tx := spiega_sfida(e, i)
	var tw := r.size.x - cw - 60
	while fs > 12 and UI.font_txt.get_multiline_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, tw, fs).y > r.size.y - 120:
		fs -= 1
	UI.metti(f, UI.titolo(str(D.SFIDE[e][i][0]).to_upper(), 24), Rect2(cw + 40, 20, tw, 34))
	UI.metti(f, UI.testo(tx, fs), Rect2(cw + 40, 64, tw, r.size.y - 140))
	UI.metti(f, UI.bottone("Chiudi", chiudi, 22), Rect2(r.size.x - 200, r.size.y - 66, 180, 50))

func lente_cometa(e: int) -> void:
	var f := _finestra(Vector2(minf(W * 0.8, 1100), minf(H * 0.8, 640)))
	var r: Rect2 = f.get_meta("r")
	var cw := minf(r.size.x * 0.5, (r.size.y - 100) * 520.0 / 340.0)
	var ch := cw * 340.0 / 520.0
	var ee := e
	UI.metti(f, Disegno.new(func(ci: Control): disegna_cometa(ci, ee)), Rect2(20, 20, cw, ch))
	var tx := "Se la reclami (invece di sfidare gli dei):\n1. tutti, a partire da te, subiscono un caos;\n2. le idee del mercato senza anziani escono e arrivano quelle dell'epoca seguente;\n3. punteggio della cometa: %s\n4. tieni la cometa come presagio: nella fase della sfida puoi scartarla per spostare la filosofia di uno o due passi (globalizzazione)." % D.COMETA_SPIEGA[e] if e < 3 else "La Cometa IV chiude la partita: chi la reclama va subito al punteggio finale. Conviene reclamarla quando si è in testa."
	UI.metti(f, UI.testo(tx, int(clampf(r.size.y * 0.032, 15, 21))), Rect2(cw + 40, 20, r.size.x - cw - 60, r.size.y - 100))
	UI.metti(f, UI.bottone("Chiudi", chiudi, 22), Rect2(r.size.x - 200, r.size.y - 66, 180, 50))

func lente_idea(d: String, row: int) -> void:
	var c = m.s.mercato[d][row]
	if c == null:
		return
	var idea: Array = D.IDEE[int(c.e)][d][int(c.i)]
	var f := _finestra(Vector2(minf(W * 0.8, 1000), minf(H * 0.9, 780)))
	var r: Rect2 = f.get_meta("r")
	var ch := r.size.y - 100
	var cw := ch * 340.0 / 520.0
	UI.metti(f, UI.quadro(UI.img("origins/%s.webp" % idea[2]), Vector2(cw, ch)), Rect2(20, 20, cw, ch))
	var anz := []
	for k in c.anz:
		anz.append("%s %d" % [m.nome(int(k)), int(c.anz[k])])
	var tx := "%s, epoca %s, riga %d del mercato: per inventarla servono almeno %d anzian%s, almeno uno tuo.\n\nEureka: %s.\n\nAnziani sopra: %s.\n\nChi la inventa riceve l'Eureka, e la ricevono anche gli altri che hanno anziani qui; tutti gli anziani tornano al Libero Arbitrio e l'idea si scarta (gioco base)." % [D.DISC_NOME[d], D.EPOCA_NOME[int(c.e)], row + 1, row + 1, "o" if row == 0 else "i", ", ".join((idea[1] as Array).map(func(x): return m._nome_az(x))), ", ".join(anz) if not anz.is_empty() else "nessuno"]
	UI.metti(f, UI.titolo(str(idea[0]).to_upper(), 24), Rect2(cw + 40, 20, r.size.x - cw - 60, 34))
	UI.metti(f, UI.testo(tx, int(clampf(r.size.y * 0.028, 15, 20))), Rect2(cw + 40, 64, r.size.x - cw - 60, r.size.y - 140))
	var opz: Array = _bers_mercato.get("%s%d" % [d, row], [])
	var y := r.size.y - 66
	for k in opz:
		var kk: int = k
		UI.metti(f, UI.bottone(m.s.rich.opz[k].t, func(): chiudi(); scelta.emit(kk), 18, UI.LIME), Rect2(cw + 40, y - 60, r.size.x - cw - 60, 50))
		y -= 56
	UI.metti(f, UI.bottone("Chiudi", chiudi, 22), Rect2(r.size.x - 200, r.size.y - 66, 180, 50))

func lente_filosofia() -> void:
	var f := _finestra(Vector2(minf(W * 0.8, 1100), minf(H * 0.85, 740)))
	var r: Rect2 = f.get_meta("r")
	UI.metti(f, UI.titolo("LA FILOSOFIA", 26), Rect2(20, 16, r.size.x - 40, 36))
	UI.metti(f, Disegno.new(_disegna_filo), Rect2(20, 64, r.size.x * 0.42, r.size.y * 0.5))
	var tx := "Il cubetto viola parte dal centro. Ogni casella favorisce una disciplina (il suo colore): chi ha quella classe dirigente aggiunge 1 alle offerte nelle aste.\n\nIn alto (Industria): legge naturale, abolizionismo, libertà; crisi = guerra civile; nelle ultime due niente punteggio politico e un caos a chi schiavizza.\nA sinistra (Politica): legge umana, agnosticismo, uguaglianza; crisi = crisi economica; nelle ultime due niente punteggio culturale e un caos a chi predica.\nA destra (Cultura): legge soprannaturale, pacifismo, unità; crisi = genocidio; nelle ultime due niente punteggio industriale e un caos a chi fa la guerra.\nAl centro la crisi è la guerra civile.\n\nSi sposta con la demagogia (0 o 1 passo) e con la globalizzazione (1 o 2 passi, scartando un presagio)."
	UI.metti(f, UI.testo(tx, int(clampf(r.size.y * 0.026, 14, 19))), Rect2(r.size.x * 0.45, 64, r.size.x * 0.55 - 24, r.size.y - 140))
	UI.metti(f, UI.bottone("Chiudi", chiudi, 22), Rect2(r.size.x - 200, r.size.y - 66, 180, 50))

func lente_esagono(h: int) -> void:
	var e := m.es(h)
	var f := _finestra(Vector2(minf(W * 0.6, 760), minf(H * 0.7, 480)))
	var r: Rect2 = f.get_meta("r")
	var righe := []
	var tipo: String = {"L": "Terra", "S": "Piattaforma continentale (può allagarsi)", "O": "Oceano permanente (inabitabile)", "I": "Ghiaccio permanente (inabitabile)"}.get(e.tipo, "")
	righe.append(tipo)
	var cl := m.clima(h)
	if m.s.chit.has(str(h)):
		righe.append("Chip clima: %s (l'esagono non è abitabile)." % m._nome_clima(cl))
	elif e.anello != "":
		righe.append("Anello %s: può ricevere un chip clima di quel tipo." % m._nome_clima(e.anello))
	for rr in e.ris:
		var cls: String = {"guerra": "animale da guerra (addomesticare)", "lavoro": "animale da lavoro (addomesticare)", "bianco": "orticoltura (coltivare)", "lusso": "lusso (prospezione)", "metallo": "metallo (prospezione)", "petrolio": "petrolio (prospezione)", "uranio": "uranio (prospezione)"}.get(rr.c, rr.c)
		var req := ""
		if rr.req != null:
			req = ", serve %s %d" % [D.TECH_NOME[str(rr.req[0])], int(rr.req[1])]
		righe.append("Risorsa: %s · %s%s" % [rr.n, cls, req])
	if e.cat != "":
		righe.append("Rischio di catastrofe: %s." % e.cat)
	if m.s.citta.has(str(h)):
		var c: Dictionary = m.s.citta[str(h)]
		righe.append("Città di %s su %s." % [m.nome(int(c.g)), e.ris[int(c.r)].n])
	righe.append("Segnalini nell'esagono: %d." % m.occupanti(h))
	UI.metti(f, UI.titolo(m.nome_esagono(h).to_upper(), 24), Rect2(20, 16, r.size.x - 40, 34))
	UI.metti(f, UI.testo("\n".join(righe), int(clampf(r.size.y * 0.045, 15, 20))), Rect2(20, 62, r.size.x - 40, r.size.y - 140))
	UI.metti(f, UI.bottone("Chiudi", chiudi, 22), Rect2(r.size.x - 200, r.size.y - 66, 180, 50))

## tableau di un giocatore: placca della specie e fondazioni nelle tre colonne
func tableau(g: int) -> void:
	var p: Dictionary = m.s.giocatori[g]
	var f := _finestra(Vector2(W - 40, H - 40))
	var r: Rect2 = f.get_meta("r")
	UI.metti(f, UI.titolo(("%s · %s" % [p.nome, D.SPECIE[p.col]]).to_upper(), 26), Rect2(20, 14, r.size.x - 240, 36))
	var invs := []
	if m.av():
		for d in D.DISC:
			for x in m.inv_di(g)[d]:
				invs.append(x)
	var pw := r.size.x - 40
	var ph := pw * 341.0 / 1560.0
	ph = minf(ph, r.size.y * (0.22 if not invs.is_empty() else 0.3))
	pw = ph * 1560.0 / 341.0
	var px := (r.size.x - pw) / 2
	UI.metti(f, UI.quadro(UI.img("origins/placca_%s.webp" % p.col), Vector2(pw, ph)), Rect2(px, 56, pw, ph))
	# corona sulla colonna dirigente
	var ci := D.DISC.find(p.corona)
	UI.metti(f, UI.pannello(Color.TRANSPARENT, Color(1, 0.8, 0.1), 5, 10, false), Rect2(px + ci * pw / 3.0, 56, pw / 3.0, ph))
	if p.diss_cor:
		UI.metti(f, UI.testo("Dissidente sulla corona", 16, UI.ROSSO, UI.font_cond_b, false), Rect2(px + ci * pw / 3.0 + 10, 60, pw / 3.0, 22))
	var y0 := 56 + ph + 10
	if not invs.is_empty():
		var ih := minf(r.size.y * 0.24, 230.0)
		var iw := ih * 340.0 / 520.0
		UI.metti(f, UI.testo("Invenzioni (si usano dopo la placca, dalla più vecchia):", 17, UI.INCHIOSTRO, UI.font_cond_b, false), Rect2(20, y0, 420, 24))
		var xx := 20.0
		for x in invs:
			var rr0 := Rect2(xx, y0 + 26, iw, ih)
			var x2: Dictionary = x
			UI.metti(f, Disegno.new(func(dc: Control): _disegna_invenzione(dc, x2)), rr0)
			xx += iw + 8
			if xx + iw > r.size.x - 20:
				break
		y0 += ih + 34
	var colw := pw / 3.0
	for k in 3:
		var d: String = D.DISC[k]
		var lista: Array = p.tab[d]
		var n := lista.size()
		if n == 0:
			continue
		var disp := r.size.y - y0 - 80
		var cw := colw - 16
		var chh := cw * 340.0 / 520.0
		var passo := minf(chh * 0.55, (disp - chh) / maxi(1, n - 1)) if n > 1 else 0.0
		if passo < 18 and n > 1:
			passo = 18
			chh = disp - passo * (n - 1)
			cw = chh * 520.0 / 340.0
		for i in n:
			var fo: Dictionary = lista[n - 1 - i]
			var rr := Rect2(px + k * colw + 8, y0 + i * passo, cw, chh)
			var fo2 := fo
			UI.metti(f, Disegno.new(func(dc: Control): _disegna_fondazione(dc, fo2)), rr)
			var e2 := int(fo.e)
			var i2 := int(fo.i)
			UI.metti(f, _bottone_invisibile(func(): lente_sfida(e2, i2)), rr)
	var pt := m.punti(g)
	var riass := "Punteggio: culturale %d · politico %d · industriale %d · conta il migliore%s: %d." % [int(pt.C), int(pt.P), int(pt.I), (" non bloccato dalla filosofia" if m.filo_no() != "" else ""), int(pt.totale)]
	UI.metti(f, UI.testo(riass, 18, UI.INCHIOSTRO, UI.font_cond_b, false), Rect2(20, r.size.y - 56, r.size.x - 260, 30))
	UI.metti(f, UI.bottone("Chiudi", chiudi, 22), Rect2(r.size.x - 200, r.size.y - 66, 180, 50))

func _disegna_invenzione(ci: Control, x: Dictionary) -> void:
	var tex := UI.img("origins/%s.webp" % m.img_idea(x))
	var w := ci.size.x
	var h := ci.size.y
	if int(x.o) == 1:
		ci.draw_set_transform(Vector2(w, h), PI, Vector2.ONE)
	if tex:
		ci.draw_texture_rect(tex, Rect2(0, 0, w, h), false)
	ci.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	ci.draw_rect(Rect2(0, 0, w, h), Color(0.1, 0.1, 0.1), false, 2)
	var xx := 10.0
	for o in x.em:
		var c := Vector2(xx, h - 12)
		ci.draw_circle(c, 9, UI.GIOCATORE[m.col(int(o))])
		ci.draw_arc(c, 9, 0, TAU, 16, Color(0.95, 0.9, 0.7) if m.col(int(o)) == "B" else Color(0.1, 0.1, 0.1), 2)
		xx += 22

func _disegna_fondazione(ci: Control, fo: Dictionary) -> void:
	var tex := UI.img("origins/ch%d_%02d.webp" % [int(fo.e) + 1, int(fo.i)])
	var w := ci.size.x
	var h := ci.size.y
	if int(fo.o) == 1:
		ci.draw_set_transform(Vector2(w, h), PI, Vector2.ONE)
	if tex:
		ci.draw_texture_rect(tex, Rect2(0, 0, w, h), false)
	ci.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	ci.draw_rect(Rect2(0, 0, w, h), Color(0.1, 0.1, 0.1), false, 2)
	if fo.d:
		ci.draw_rect(Rect2(0, 0, w, h), Color(0.8, 0.1, 0.1, 0.25))
		ci.draw_string(UI.font_cond_b, Vector2(0, h * 0.55), "DISSIDENTE: SPENTA", HORIZONTAL_ALIGNMENT_CENTER, w, int(clampf(h * 0.14, 12, 26)), Color(0.75, 0.05, 0.05))
