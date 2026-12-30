class_name GenTavolo
extends Control
## Tavolo 2D di Bios: Genesis: in alto eventi e clima, a sinistra le quattro terre con i rifugi e i mazzi
## delle mutazioni, a destra i tableau dei giocatori, in basso la decisione. Le opzioni legate a un rifugio
## o a un organismo si scelgono toccandolo (evidenziato); le altre sono pulsanti.

const D = preload("res://scripts/genesis/gen_dati.gd")
const COL := {"R": Color(0.86, 0.26, 0.22), "Y": Color(0.95, 0.74, 0.12), "G": Color(0.36, 0.70, 0.27), "B": Color(0.13, 0.60, 0.86)}
const TESTO_SU := {"R": Color.WHITE, "Y": Color(0.13, 0.12, 0.12), "G": Color.WHITE, "B": Color.WHITE}
const MARE := Color(0.05, 0.12, 0.20, 0.86)

signal scelta(k: int)
signal menu
signal regole

var m: GenMotore
var locali := []
var strato: Control
var _pannello: Control
var W := 1920.0
var H := 1080.0
var _bersagli := {}       # chiave (rid o id) -> [indici delle opzioni]
var _ultimo := ""
# tutorial: guida
var guida := false
var consiglio := -1
var cons_chiave := ""
var _chiave_cons := ""
var fasi_viste := {}

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var f := UI.quadro(UI.img("genesis/sfondo.webp"), size, true)
	f.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(f)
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
	var g := m.chi_sceglie()
	return g >= 0 and locali.has(g)

# ================================================================ disegno generale
func aggiorna(mm: GenMotore) -> void:
	m = mm
	W = size.x
	H = size.y
	UI.svuota(_pannello)
	_calcola_bersagli()
	_calcola_consiglio()
	var top := clampf(H * 0.075, 52, 80)
	_barra(Rect2(0, 0, W, top))
	var dx := clampf(W * 0.36, 330, 700)
	var dec_h := clampf(H * 0.22, 170, 250)
	var bw := W - dx - 24
	_tabellone(Rect2(8, top + 6, bw, H - top - dec_h - 20))
	_decisione(Rect2(8, H - dec_h - 8, bw, dec_h))
	_giocatori(Rect2(W - dx - 8, top + 6, dx, H - top - 14))
	if guida and mio_turno() and not m.s.rich.is_empty() and not fasi_viste.has(str(m.s.rich.tipo)):
		fasi_viste[str(m.s.rich.tipo)] = true
		mostra_fase(str(m.s.rich.tipo))

func _calcola_consiglio() -> void:
	if not guida or m.s.rich.is_empty() or not mio_turno():
		consiglio = -1
		cons_chiave = ""
		_chiave_cons = ""
		return
	var r: Dictionary = m.s.rich
	var ch := "%d|%s|%s|%d|%d" % [int(m.s.get("turno", 0)), r.tipo, r.testo, (r.opz as Array).size(), m.s.diario.size()]
	if ch != _chiave_cons:
		_chiave_cons = ch
		consiglio = GenIA.scegli(m.copia(), 3) if (r.opz as Array).size() > 1 else 0
	cons_chiave = ""
	for c in _bersagli:
		if (_bersagli[c] as Array).has(consiglio):
			cons_chiave = c

func mostra_fase(tipo: String) -> void:
	var f: Array = GenGuida.fase(tipo)
	var dim := Vector2(minf(W * 0.62, 900), minf(H * 0.66, 560))
	var p := _finestra(dim)
	var r: Rect2 = p.get_meta("r")
	UI.metti(p, UI.titolo(("La guida · %s" % f[0]).to_upper(), 26 if r.size.x > 700 else 20), Rect2(24, 18, r.size.x - 48, 40))
	var fs := 21 if r.size.x > 700 else 17
	while fs > 13 and UI.font_txt.get_multiline_string_size(f[1], HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 48, fs).y > r.size.y - 160:
		fs -= 1
	UI.metti(p, UI.testo(f[1], fs), Rect2(24, 70, r.size.x - 48, r.size.y - 150))
	UI.metti(p, UI.bottone("Ho capito", chiudi, 24, UI.LIME), Rect2(r.size.x - 244, r.size.y - 74, 220, 56))

func _pannello_guida(r: Rect2) -> void:
	UI.metti(_pannello, UI.pannello(Color(0.10, 0.15, 0.17), Color(0.85, 0.7, 0.2), 2, 10, false), r)
	var x := r.position.x + 12
	var w := r.size.x - 24
	var y := r.position.y + 8
	var fs := int(clampf(r.size.y * 0.075, 13, 18))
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
	var f: Array = GenGuida.fase(str(rich.tipo))
	UI.metti(_pannello, UI.testo(("La guida · " + f[0]).to_upper(), fs + 1, Color(0.95, 0.8, 0.3), UI.font_cond_b, false), Rect2(x, y, w, fs + 8))
	y += fs + 10
	var bh := clampf(r.size.y * 0.19, 34, 46)
	var cons := ""
	if consiglio >= 0 and consiglio < (rich.opz as Array).size():
		cons = "Ti consiglio: %s.\n%s" % [str(rich.opz[consiglio].t), GenGuida.perche(m, consiglio)]
		if cons_chiave != "":
			cons += "\nTocca %s bordato di verde sul tabellone." % ("il rifugio" if cons_chiave.begins_with("r") else "l'organismo")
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
	var b := UI.pannello(Color(0.04, 0.07, 0.12, 0.92), Color.TRANSPARENT, 0, 0, false)
	UI.metti(_pannello, b, r)
	var s: Dictionary = m.s
	var era := 0
	if not s.cor.is_empty():
		era = int(D.EVENTI[int(s.cor[0])].era)
	var fs := int(clampf(r.size.y * 0.36, 18, 28))
	var t := UI.titolo("BIOS: GENESIS", fs, Color(0.95, 0.93, 0.88))
	UI.metti(_pannello, t, Rect2(16, r.size.y * 0.22, 300, r.size.y * 0.6))
	var info := "Turno %d · %s · %d eventi nel mazzo" % [int(s.turno), D.ERA_NOME[era], s.eventi.size()]
	var il := UI.testo(info, int(fs * 0.8), Color(0.8, 0.85, 0.9), UI.font_cond_b, false)
	UI.metti(_pannello, il, Rect2(16 + fs * 9.2, r.size.y * 0.26, 420, r.size.y * 0.6))
	# carte evento del turno
	var x := 16 + fs * 9.2 + 400
	var ch := r.size.y - 10
	var cw := ch * 600.0 / 391.0
	for c in s.cor:
		var q := UI.quadro(UI.img("genesis/ev%d.webp" % int(c)), Vector2(cw, ch))
		UI.metti(_pannello, q, Rect2(x, 5, cw, ch))
		var bt := Button.new()
		bt.flat = true
		bt.focus_mode = FOCUS_NONE
		bt.pressed.connect(lente_eventi)
		UI.metti(_pannello, bt, Rect2(x, 5, cw, ch))
		x += cw + 6
	# clima: ultime icone
	x += 10
	var cl := Disegno.new(func(ci: Control):
		var st: Array = s.clima_st.slice(-8)
		var rr := ci.size.y * 0.36
		for i in st.size():
			disegna_clima(ci, Vector2(rr + 4 + i * (rr * 2.2), ci.size.y / 2), rr, st[i] == "W"))
	UI.metti(_pannello, cl, Rect2(x, 0, r.size.y * 0.8 * 8 + 10, r.size.y))
	x += r.size.y * 0.8 * 8 + 16
	var flag := []
	flag.append("Clima " + ("caldo" if s.clima == "W" else "freddo"))
	if s.ozono:
		flag.append("strato d'ozono")
	if s.acqua:
		flag.append("mondo d'acqua")
	if s.crisi:
		flag.append("età dell'ossigeno")
	var fl := UI.testo(" · ".join(flag), int(fs * 0.7), Color(0.8, 0.85, 0.9), UI.font_cond, false)
	UI.metti(_pannello, fl, Rect2(x, r.size.y * 0.3, maxf(80, W - x - 260), r.size.y * 0.5))
	UI.metti(_pannello, UI.bottone("Regole", func(): regole.emit(), int(fs * 0.8)), Rect2(W - 236, 8, 108, r.size.y - 16))
	UI.metti(_pannello, UI.bottone("Menu", func(): menu.emit(), int(fs * 0.8)), Rect2(W - 120, 8, 108, r.size.y - 16))

static func disegna_clima(ci: CanvasItem, c: Vector2, r: float, caldo: bool) -> void:
	if caldo:
		ci.draw_circle(c, r, Color(0.88, 0.30, 0.22))
		for i in 10:
			var a := TAU * i / 10.0
			ci.draw_line(c + Vector2.from_angle(a) * r * 0.45, c + Vector2.from_angle(a) * r * 0.78, Color.WHITE, maxf(1.5, r * 0.12))
		ci.draw_circle(c, r * 0.3, Color.WHITE)
	else:
		ci.draw_circle(c, r, Color(0.36, 0.52, 0.62))
		for i in 6:
			var a := TAU * i / 6.0
			ci.draw_line(c, c + Vector2.from_angle(a) * r * 0.75, Color.WHITE, maxf(1.5, r * 0.12))
			var p := c + Vector2.from_angle(a) * r * 0.5
			ci.draw_line(p, p + Vector2.from_angle(a + 0.7) * r * 0.2, Color.WHITE, maxf(1.0, r * 0.08))
			ci.draw_line(p, p + Vector2.from_angle(a - 0.7) * r * 0.2, Color.WHITE, maxf(1.0, r * 0.08))

static func disegna_bionte(ci: CanvasItem, c: Vector2, r: float, cc: String) -> void:
	var col: Color = COL[cc]
	var pts := PackedVector2Array()
	for i in 13:
		var a := PI + PI * i / 12.0
		pts.append(c + Vector2(cos(a) * r, sin(a) * r * 1.05))
	pts.append(c + Vector2(r, r * 0.35))
	pts.append(c + Vector2(-r, r * 0.35))
	ci.draw_colored_polygon(pts, col)
	pts.append(pts[0])
	ci.draw_polyline(pts, Color(0, 0, 0, 0.75), maxf(1.2, r * 0.1))
	ci.draw_circle(c + Vector2(-r * 0.35, -r * 0.45), r * 0.18, col.lightened(0.45))

static func disegna_disco(ci: CanvasItem, c: Vector2, r: float, cc: String) -> void:
	var col: Color = COL[cc]
	ci.draw_circle(c, r, col.darkened(0.25))
	ci.draw_circle(c, r * 0.84, col)
	ci.draw_arc(c, r, 0, TAU, 24, Color(0, 0, 0, 0.7), maxf(1.0, r * 0.1))

# ================================================================ tabellone: quattro terre
func _tabellone(r: Rect2) -> void:
	var s: Dictionary = m.s
	var rh := (r.size.y - 3 * 6) / 4.0
	for riga in 4:
		var y := r.position.y + riga * (rh + 6)
		var att: bool = s.attive[riga]
		var fondo := UI.quadro(UI.img("genesis/band%d_%s.webp" % [riga, "on" if att else "off"]), Vector2(r.size.x, rh), true)
		fondo.modulate = Color(1, 1, 1, 0.55 if att else 0.35)
		UI.metti(_pannello, fondo, Rect2(r.position.x, y, r.size.x, rh))
		var bordo := UI.pannello(Color(0, 0, 0, 0.35 if att else 0.55), Color(0.95, 0.93, 0.88, 0.8) if att else Color(0, 0, 0, 0), 2, 10, false)
		bordo.mouse_filter = MOUSE_FILTER_IGNORE
		UI.metti(_pannello, bordo, Rect2(r.position.x, y, r.size.x, rh))
		var ic := rh * 0.62
		UI.metti(_pannello, UI.quadro(UI.img("genesis/lf%d_%s.webp" % [riga, "on" if att else "off"]), Vector2(ic, ic)), Rect2(r.position.x + 8, y + 6, ic, ic))
		var lab := UI.testo(D.RIGHE[riga].to_upper() + ("\nattiva" if att else "\nspenta"), int(clampf(rh * 0.13, 12, 18)), Color.WHITE if att else Color(0.75, 0.78, 0.8), UI.font_cond_b, false)
		UI.metti(_pannello, lab, Rect2(r.position.x + 8, y + ic + 6, ic + 20, rh - ic - 6))
		# mazzo delle mutazioni
		var mx := r.position.x + ic + 28
		var mh := rh - 12
		var mw := mh * 393.0 / 600.0
		if not s.mazzi_mut[riga].is_empty():
			var top := int(s.mazzi_mut[riga][0])
			UI.metti(_pannello, UI.quadro(UI.img("genesis/mut%da.webp" % top), Vector2(mw, mh)), Rect2(mx, y + 6, mw, mh))
			var nl := UI.testo("%d" % s.mazzi_mut[riga].size(), int(clampf(mh * 0.14, 12, 20)), Color.WHITE, UI.font_cond_b, false)
			UI.metti(_pannello, UI.pannello(Color(0, 0, 0, 0.7), Color.TRANSPARENT, 0, 6, false), Rect2(mx + mw - 30, y + mh - 22, 28, 24))
			UI.metti(_pannello, nl, Rect2(mx + mw - 26, y + mh - 22, 26, 24))
			var bt := Button.new()
			bt.flat = true
			bt.focus_mode = FOCUS_NONE
			var tt := top
			bt.pressed.connect(func(): lente_mutazione(tt, false))
			UI.metti(_pannello, bt, Rect2(mx, y + 6, mw, mh))
		else:
			var vuoto := UI.testo("mazzo\nvuoto", 14, Color(0.8, 0.8, 0.8), UI.font_cond, true)
			UI.metti(_pannello, vuoto, Rect2(mx, y + rh * 0.35, mw, rh * 0.4))
		# rifugi
		var rx := mx + mw + 10
		var disp := r.end.x - rx - 6
		var nr: int = s.righe[riga].size()
		var lato := minf(rh - 8, disp / maxf(1, nr) - 6) if nr > 0 else rh - 8
		for i in nr:
			var rid: String = s.righe[riga][i]
			var rr := Rect2(rx + i * (lato + 6), y + (rh - lato) / 2, lato, lato)
			_rifugio(rid, rr)
		if nr == 0:
			var t2 := UI.testo("Nessun rifugio in questa terra.", int(clampf(rh * 0.12, 13, 18)), Color(0.8, 0.82, 0.85), UI.font_cond, false)
			UI.metti(_pannello, t2, Rect2(rx, y + rh / 2 - 12, disp, 26))

func _rifugio(rid: String, r: Rect2) -> void:
	var f: Dictionary = m.s.rif[rid]
	var id := int(f.id)
	UI.metti(_pannello, UI.quadro(UI.img("genesis/ref%d.webp" % id), r.size), r)
	var sc := r.size.x / 600.0
	var d: Dictionary = D.RIFUGI[id]
	var ov := Disegno.new(func(ci: Control):
		# manna organizzata (cubetti e bionti) nella fascia in alto
		var x := 50.0
		var passo := minf(76.0, 520.0 / maxf(1, f.oc.size() + f.ob.size() * 1.3))
		for c in f.oc:
			UI.disegna_cubo(ci, Vector2(x, 66) * sc, 68 * sc, COL[c])
			x += passo
		for g in f.ob:
			disegna_bionte(ci, Vector2(x + 14, 80) * sc, 44 * sc, m.col(int(g)))
			x += passo * 1.3
		# enzimi nelle caselle
		var k: int = (d.slot as Array).size()
		for i in f.enz.size():
			var sp := minf(93.5, 495.0 / maxf(1, k - 1))
			var cx: float = 300.0 - (k - 1) * sp / 2.0 + i * sp
			disegna_disco(ci, Vector2(cx, 420) * sc, 40 * sc, f.enz[i])
		# manna disorganizzata in basso a destra
		var xd := 310.0
		var pd := minf(60.0, 270.0 / maxf(1, f.dis.size()))
		for c in f.dis:
			UI.disegna_cubo(ci, Vector2(xd, 545) * sc, 56 * sc, COL[c])
			xd += pd
		# dadi dell'ultimo rollo
		for dd in m.s.dadi:
			if dd.get("rid", "") == rid:
				var xx := 8.0
				for v in dd.dadi:
					UI.disegna_dado(ci, Rect2(Vector2(xx, 132) * sc, Vector2(40, 40) * sc), int(v))
					xx += 44)
	UI.metti(_pannello, ov, r)
	var opz: Array = _bersagli.get(rid, [])
	if not opz.is_empty() and mio_turno():
		var ev := UI.pannello(Color(1, 1, 1, 0), UI.OCRA, maxi(3, int(5 * sc * 2)), 6, false)
		ev.mouse_filter = MOUSE_FILTER_IGNORE
		UI.metti(_pannello, ev, r.grow(2))
	if cons_chiave == rid and rid != "":
		var ev2 := UI.pannello(Color(1, 1, 1, 0), Color(0.25, 0.9, 0.4), 7, 8, false)
		ev2.mouse_filter = MOUSE_FILTER_IGNORE
		UI.metti(_pannello, ev2, r.grow(7))
	var bt := Button.new()
	bt.flat = true
	bt.focus_mode = FOCUS_NONE
	bt.pressed.connect(func(): _tocca_bersaglio(rid))
	UI.metti(_pannello, bt, r)

# ================================================================ decisione
func _calcola_bersagli() -> void:
	_bersagli = {}
	if m.s.rich.is_empty():
		return
	var o: Array = m.s.rich.opz
	for k in o.size():
		var x: Dictionary = o[k]
		var chiave := ""
		if x.has("rid"):
			chiave = str(x.rid)
		elif x.has("id") and m.s.rich.tipo != "sbarco":
			chiave = str(x.id)
		if chiave == "":
			continue
		if not _bersagli.has(chiave):
			_bersagli[chiave] = []
		_bersagli[chiave].append(k)

func _decisione(r: Rect2) -> void:
	var p := UI.pannello(Color(0.96, 0.94, 0.89, 0.97), Color.TRANSPARENT, 0, 12, true)
	UI.metti(_pannello, p, r)
	var s: Dictionary = m.s
	var rich: Dictionary = s.rich
	var dw := r.size.x * (0.44 if guida else 0.34)
	if guida:
		_pannello_guida(Rect2(r.end.x - dw - 8, r.position.y + 8, dw, r.size.y - 16))
	else:
		# diario a destra
		var di := UI.pannello(Color(0.12, 0.13, 0.15), Color.TRANSPARENT, 0, 10, false)
		UI.metti(_pannello, di, Rect2(r.end.x - dw - 8, r.position.y + 8, dw, r.size.y - 16))
		var righe: Array = s.diario.slice(-7)
		var fs_d := int(clampf(r.size.y * 0.075, 12, 17))
		var dl := UI.testo("\n".join(righe), fs_d, Color(0.86, 0.84, 0.78), UI.font_cond, true)
		dl.clip_text = true
		dl.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		UI.metti(_pannello, dl, Rect2(r.end.x - dw, r.position.y + 12, dw - 16, r.size.y - 24))
	var lw := r.size.x - dw - 32
	var x0 := r.position.x + 14
	if s.fine:
		UI.metti(_pannello, UI.titolo("PARTITA FINITA", 26), Rect2(x0, r.position.y + 12, lw, 36))
		return
	if rich.is_empty():
		UI.metti(_pannello, UI.testo("...", 22), Rect2(x0, r.position.y + 12, lw, 36))
		return
	var g := int(rich.g)
	var band := UI.pannello(COL[m.col(g)], Color.TRANSPARENT, 0, 8, false)
	UI.metti(_pannello, band, Rect2(x0, r.position.y + 10, lw, 34))
	var tit := UI.testo(_titolo_fase(), int(clampf(r.size.y * 0.1, 15, 21)), TESTO_SU[m.col(g)], UI.font_cond_b, false)
	tit.clip_text = true
	UI.metti(_pannello, tit, Rect2(x0 + 10, r.position.y + 13, lw - 20, 30))
	if not mio_turno():
		var at := UI.testo("Tocca a %s%s..." % [m.nome(g), " (IA)" if m.s.giocatori[g].ia else ""], 20, UI.GRIGIO, UI.font_cond_b, false)
		UI.metti(_pannello, at, Rect2(x0, r.position.y + 54, lw, 30))
		return
	var testo: String = rich.testo
	var y := r.position.y + 50
	var spiega := testo
	if not _bersagli.is_empty():
		spiega += "  Tocca un rifugio o un organismo evidenziato per le sue mosse."
	var tl := UI.testo(spiega, int(clampf(r.size.y * 0.085, 14, 19)), UI.INCHIOSTRO, UI.font_txt, true)
	UI.metti(_pannello, tl, Rect2(x0, y, lw, 48))
	y += 50
	# pulsanti delle opzioni senza bersaglio
	var libere := []
	for k in (rich.opz as Array).size():
		var dentro := false
		for ch in _bersagli:
			if (_bersagli[ch] as Array).has(k):
				dentro = true
		if not dentro:
			libere.append(k)
	var disp_h := r.end.y - y - 10
	var n := libere.size()
	if n == 0:
		return
	var cols := clampi(int(lw / 260.0), 1, 4)
	var righe_b := ceili(float(n) / cols)
	while righe_b * 38 > disp_h and cols < 6:
		cols += 1
		righe_b = ceili(float(n) / cols)
	var bh := minf(52, disp_h / righe_b - 6)
	var bwid := lw / cols - 8
	var fsb := int(clampf(bh * 0.42, 13, 20))
	for i in n:
		var k: int = libere[i]
		var x: Dictionary = rich.opz[k]
		var colb := UI.LIME if x.k in ["si", "gaia"] else (UI.CARTA2 if x.k in ["passa", "no"] else UI.CARTA)
		if x.k == "medea":
			colb = Color(0.85, 0.5, 0.45)
		if guida:
			colb = UI.OCRA if k == consiglio else UI.CARTA
		var kk := k
		var b := UI.bottone(x.t, func(): chiudi(); scelta.emit(kk), fsb, colb)
		b.clip_text = true
		b.autowrap_mode = TextServer.AUTOWRAP_OFF
		b.tooltip_text = x.t
		UI.metti(_pannello, b, Rect2(x0 + (i % cols) * (bwid + 8), y + (i / cols) * (bh + 6), bwid, bh))

func _titolo_fase() -> String:
	var r: Dictionary = m.s.rich
	var g := int(r.g)
	var nomi := {"assegna": "Fase 2 · Assegnazione", "vita": "Fase 3 · Rollo autocatalitico", "acquisti": "Fase 5 · Acquisti", "gaia": "Armageddon · Gaia o Medea", "sbarco": "Oceano sovraffollato"}
	return "%s · %s (%s)" % [nomi.get(r.tipo, ""), m.nome(g), D.PROPRIETA[m.col(g)]]

func _tocca_bersaglio(ch: String) -> void:
	if not mio_turno():
		if ch.begins_with("r"):
			lente_rifugio(ch)
		else:
			lente_organismo(ch)
		return
	var opz: Array = _bersagli.get(ch, [])
	if opz.is_empty():
		if ch.begins_with("r"):
			lente_rifugio(ch)
		else:
			lente_organismo(ch)
		return
	var f := _finestra(Vector2(minf(W * 0.62, 900), minf(H * 0.8, 120 + opz.size() * 62 + 120)))
	var r: Rect2 = f.get_meta("r")
	var titolo := ""
	if ch.begins_with("r"):
		titolo = D.RIFUGI[int(m.s.rif[ch].id)].n
	else:
		titolo = m.nome_org(m.org(ch))
	UI.metti(f, UI.titolo(titolo.to_upper(), 24), Rect2(20, 16, r.size.x - 40, 34))
	var y := 64.0
	var bh := minf(54, (r.size.y - 150) / opz.size() - 6)
	for k in opz:
		var x: Dictionary = m.s.rich.opz[k]
		var kk: int = k
		var cb := UI.LIME if x.k in ["bionte", "macro", "parassita", "mut", "promuovi", "organo"] else UI.CARTA
		if guida:
			cb = UI.OCRA if k == consiglio else UI.CARTA
		var b := UI.bottone(x.t, func(): chiudi(); scelta.emit(kk), int(clampf(bh * 0.4, 14, 21)), cb)
		UI.metti(f, b, Rect2(20, y, r.size.x - 40, bh))
		y += bh + 6
	UI.metti(f, UI.bottone("Guarda da vicino", func(): (lente_rifugio(ch) if ch.begins_with("r") else lente_organismo(ch)), 19, UI.CARTA2), Rect2(20, r.size.y - 66, (r.size.x - 50) / 2, 50))
	UI.metti(f, UI.bottone("Annulla", chiudi, 19, UI.CARTA2), Rect2(30 + (r.size.x - 50) / 2, r.size.y - 66, (r.size.x - 50) / 2, 50))

# ================================================================ giocatori (tableau compatti)
func _giocatori(r: Rect2) -> void:
	var s: Dictionary = m.s
	var n: int = s.giocatori.size()
	var ordine: Array = s.ordine if not s.ordine.is_empty() else range(n)
	var h := (r.size.y - (n - 1) * 8) / n
	var y := r.position.y
	for g in ordine:
		_scheda(int(g), Rect2(r.position.x, y, r.size.x, h))
		y += h + 8

func _scheda(g: int, r: Rect2) -> void:
	var s: Dictionary = m.s
	var p: Dictionary = s.giocatori[g]
	var c: String = p.col
	var attivo: bool = not s.rich.is_empty() and int(s.rich.g) == g
	var pn := UI.pannello(Color(0.95, 0.93, 0.88, 0.96), UI.OCRA if attivo else Color.TRANSPARENT, 4 if attivo else 0, 12, true)
	UI.metti(_pannello, pn, r)
	var bh := clampf(r.size.y * 0.15, 28, 40)
	UI.metti(_pannello, UI.pannello(COL[c], Color.TRANSPARENT, 0, 10, false), Rect2(r.position.x, r.position.y, r.size.x, bh))
	var fs := int(clampf(bh * 0.55, 14, 22))
	var nm := UI.testo("%s · %s" % [p.nome, D.PROPRIETA[c]], fs, TESTO_SU[c], UI.font_cond_b, false)
	nm.clip_text = true
	UI.metti(_pannello, nm, Rect2(r.position.x + 10, r.position.y + bh * 0.15, r.size.x - 130, bh * 0.8))
	var pt := UI.testo("%d punti" % int(m.punti(g).totale), fs, TESTO_SU[c], UI.font_cond_b, false)
	pt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	UI.metti(_pannello, pt, Rect2(r.end.x - 120, r.position.y + bh * 0.15, 110, bh * 0.8))
	# riserva: catalizzatori, bionti liberi, parassita
	var y := r.position.y + bh + 4
	var rh := clampf(r.size.y * 0.13, 22, 34)
	var riserva := Disegno.new(func(ci: Control):
		var x := 8.0
		var rr := ci.size.y * 0.36
		for cc in D.COLORI:
			disegna_disco(ci, Vector2(x + rr, ci.size.y / 2), rr, cc)
			ci.draw_string(UI.font_cond_b, Vector2(x + rr * 2 + 3, ci.size.y * 0.72), str(int(p.pool[cc])), HORIZONTAL_ALIGNMENT_LEFT, -1, int(rr * 1.5), UI.INCHIOSTRO)
			x += rr * 2 + 24
		x += 8
		for i in int(p.bionti):
			disegna_bionte(ci, Vector2(x + rr, ci.size.y * 0.58), rr, c)
			x += rr * 2 + 4
		x += 8
		ci.draw_string(UI.font_cond, Vector2(x, ci.size.y * 0.72), ("parassita libero" if p.par_libero else "parassita in gioco") + (" · trofei %d" % int(p.trofei) if int(p.trofei) > 0 else "") + " · entropia %d" % int(p.ent), HORIZONTAL_ALIGNMENT_LEFT, ci.size.x - x - 4, int(rr * 1.25), UI.GRIGIO))
	UI.metti(_pannello, riserva, Rect2(r.position.x + 4, y, r.size.x - 8, rh))
	y += rh + 4
	# organismi
	var ids := m.organismi_di(g)
	var par_miei := []
	for id in s.org:
		if s.org[id].tipo == "par" and int(s.org[id].own) == g:
			par_miei.append(id)
	var tutti: Array = ids + par_miei
	var disp := r.end.y - y - 6
	if tutti.is_empty():
		var t := UI.testo("Nessun organismo. Crea la vita sui rifugi!", int(clampf(disp * 0.14, 13, 18)), UI.GRIGIO, UI.font_cond, true)
		UI.metti(_pannello, t, Rect2(r.position.x + 12, y + 4, r.size.x - 24, disp))
	else:
		var ow := (r.size.x - 12) / tutti.size() - 6
		var x := r.position.x + 8
		for id in tutti:
			_mini_org(str(id), Rect2(x, y, ow, disp))
			x += ow + 6
	var bt := Button.new()
	bt.flat = true
	bt.focus_mode = FOCUS_NONE
	bt.pressed.connect(func(): tableau(g))
	UI.metti(_pannello, bt, Rect2(r.position.x, r.position.y, r.size.x, bh + rh + 8))

func _mini_org(id: String, r: Rect2) -> void:
	var o: Dictionary = m.s.org[id]
	var tex := _tex_org(o)
	var asp := 1.476 if o.tipo == "mac" else (1.527 if o.tipo == "par" else 1.0)
	var muts: Array = o.get("mut", [])
	var spazio_mut := 0.0 if muts.is_empty() else 0.42
	var ih := minf(r.size.y * 0.7, r.size.x * (1.0 - spazio_mut) * asp)
	var iw := ih / asp
	UI.metti(_pannello, UI.quadro(tex, Vector2(iw, ih)), Rect2(r.position.x, r.position.y, iw, ih))
	if not muts.is_empty():
		var disp := r.size.x - iw - 6
		var mh := ih
		var mw := mh / 1.527
		var passo := minf(mw + 3, (disp - mw) / maxf(1, muts.size() - 1)) if muts.size() > 1 else 0.0
		if mw > disp:
			mw = disp
			mh = mw * 1.527
		for i in muts.size():
			var mu: Dictionary = muts[i]
			UI.metti(_pannello, UI.quadro(UI.img("genesis/mut%d%s.webp" % [int(mu.c), "b" if mu.p else "a"]), Vector2(mw, mh)), Rect2(r.position.x + iw + 6 + i * passo, r.position.y, mw, mh))
	var k := m.cromosomi(o)
	var info := Disegno.new(func(ci: Control):
		var lato := clampf(ci.size.y * 0.3, 10, 18)
		var x := 2.0
		for cc in D.COLORI:
			if int(k[cc]) == 0:
				continue
			UI.disegna_cubo(ci, Vector2(x + lato / 2, lato * 0.7), lato, COL[cc])
			ci.draw_string(UI.font_cond_b, Vector2(x + lato + 2, lato * 1.1), str(int(k[cc])), HORIZONTAL_ALIGNMENT_LEFT, -1, int(lato * 1.1), UI.INCHIOSTRO)
			x += lato + 18
		var riga2 := ""
		if o.tipo == "mac":
			riga2 = m.nome_org(o) + " · " + ("terrestre" if o.mac.terr else "marino") + (" · " + {"P": "pianta", "H": "erbivoro", "C": "carnivoro"}.get(str(o.mac.liv), "") if str(o.mac.liv) != "" else "")
		else:
			riga2 = m.nome_org(o)
			if o.tipo == "par":
				riga2 = m.nome_org(o) + " su " + m.nome_org(m.org(o.ospite))
		ci.draw_string(UI.font_cond, Vector2(2, lato * 2.3), riga2, HORIZONTAL_ALIGNMENT_LEFT, ci.size.x - 4, int(lato * 1.0), UI.GRIGIO))
	UI.metti(_pannello, info, Rect2(r.position.x, r.position.y + ih + 2, r.size.x, r.size.y - ih - 2))
	var opz: Array = _bersagli.get(id, [])
	if not opz.is_empty() and mio_turno():
		var ev := UI.pannello(Color(1, 1, 1, 0), UI.OCRA, 4, 6, false)
		ev.mouse_filter = MOUSE_FILTER_IGNORE
		UI.metti(_pannello, ev, r.grow(2))
	if cons_chiave == id and id != "":
		var ev2 := UI.pannello(Color(1, 1, 1, 0), Color(0.25, 0.9, 0.4), 6, 8, false)
		ev2.mouse_filter = MOUSE_FILTER_IGNORE
		UI.metti(_pannello, ev2, r.grow(6))
	var bt := Button.new()
	bt.flat = true
	bt.focus_mode = FOCUS_NONE
	bt.tooltip_text = m.nome_org(o)
	bt.pressed.connect(func(): _tocca_bersaglio(id))
	UI.metti(_pannello, bt, r)

func _tex_org(o: Dictionary) -> Texture2D:
	if o.tipo == "bat":
		return UI.img("genesis/bat%d.webp" % int(o.card))
	if o.tipo == "par":
		return UI.img("genesis/par%s%s.webp" % [o.pc, "a" if int(o.lato) == 0 else "b"])
	return UI.img("genesis/mac%d%s.webp" % [int(o.mac.i), "t" if o.mac.terr else "m"])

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

func lente_eventi() -> void:
	var s: Dictionary = m.s
	var n: int = maxi(1, s.cor.size())
	var f := _finestra(Vector2(W * 0.92, H * 0.88))
	var r: Rect2 = f.get_meta("r")
	var cw := minf((r.size.x - 40 - (n - 1) * 16) / n, 820)
	var ch := cw * 391.0 / 600.0
	ch = minf(ch, r.size.y * 0.55)
	cw = ch * 600.0 / 391.0
	var x := (r.size.x - (cw * n + (n - 1) * 16)) / 2
	for c in s.cor:
		UI.metti(f, UI.quadro(UI.img("genesis/ev%d.webp" % int(c)), Vector2(cw, ch)), Rect2(x, 20, cw, ch))
		var tx := _spiega_evento(int(c))
		UI.metti(f, UI.testo(tx, int(clampf(r.size.y * 0.024, 14, 20))), Rect2(x, 30 + ch, cw, r.size.y - ch - 110))
		x += cw + 16
	UI.metti(f, UI.bottone("Chiudi", chiudi, 22), Rect2(r.size.x - 200, r.size.y - 66, 180, 50))

func _spiega_evento(c: int) -> String:
	var e: Dictionary = D.EVENTI[c]
	var righe := ["%d · %s (%s)%s" % [c, e.n, D.ERA_NOME[int(e.era)], " · SCOSSA: si gira anche la carta seguente" if e.get("scossa", false) else ""]]
	if e.has("t"):
		var att := []
		for i in 4:
			if e.t[i]:
				att.append(D.RIGHE[i])
		righe.append("Terre attive: " + (", ".join(att) if not att.is_empty() else "nessuna"))
		righe.append("Ordine: " + ", ".join((e.o as Array).map(func(x): return D.NOME_COLORE[x])))
	var nomi := {"cielo": "+cielo: un rifugio dalla terra attiva più in alto", "terra": "+terra: un rifugio dalla terra attiva più in basso",
		"flagello": "flagello: ogni rifugio perde l'enzima più a destra (o una manna)", "X": "crisi degli estremofili (si sommano le X)",
		"O2": "picco d'ossigeno (si sommano)", "cancro": "cancro: rollo per ogni macroorganismo", "siccita": "siccità: atrofia per i macro terrestri senza scudo",
		"caldo": "clima caldo", "freddo": "clima freddo", "scudo_cometa": "rifugi e organismi del cosmo immuni", "ozono": "strato d'ozono: niente più UV",
		"mondo_acqua": "mondo d'acqua: continenti spenti fino alla prossima scossa, Armageddon con 3 soli", "buco_ozono": "buco nell'ozono: gli UV contano questo turno"}
	var ic := []
	for x in e.i:
		if str(x).begins_with("uv"):
			ic.append("UV: al massimo %s mutazioni od organi" % str(x).substr(2))
		else:
			ic.append(nomi.get(x, x))
	righe.append("Effetti: " + "; ".join(ic) + ".")
	return "\n".join(righe)

func lente_mutazione(c: int, promossa: bool) -> void:
	var f := _finestra(Vector2(minf(W * 0.7, 900), minf(H * 0.86, 760)))
	var r: Rect2 = f.get_meta("r")
	var ch := r.size.y - 110
	var cw := ch * 393.0 / 600.0
	cw = minf(cw, (r.size.x - 60) / 2)
	ch = cw * 600.0 / 393.0
	var d: Dictionary = D.MUTAZIONI[c]
	UI.metti(f, UI.quadro(UI.img("genesis/mut%da.webp" % c), Vector2(cw, ch)), Rect2(20, 20, cw, ch))
	UI.metti(f, UI.quadro(UI.img("genesis/mut%db.webp" % c), Vector2(cw, ch)), Rect2(40 + cw, 20, cw, ch))
	var tx := "«%s» (%s): %s.   Promossa «%s» (+%s): %s." % [d.a, D.NOME_COLORE[d.col].to_lower(), ", ".join((d.aa as Array).map(func(x): return D.ABIL_NOME[x])),
		d.b, D.NOME_COLORE[d.piu].to_lower(), ", ".join((d.ab as Array).map(func(x): return D.ABIL_NOME[x]))]
	UI.metti(f, UI.testo(tx, 18), Rect2(20, 26 + ch, r.size.x - 240, 70))
	UI.metti(f, UI.bottone("Chiudi", chiudi, 22), Rect2(r.size.x - 200, r.size.y - 66, 180, 50))

func lente_rifugio(rid: String) -> void:
	if not m.s.rif.has(rid):
		return
	var fdat: Dictionary = m.s.rif[rid]
	var d: Dictionary = D.RIFUGI[int(fdat.id)]
	var f := _finestra(Vector2(minf(W * 0.8, 1100), minf(H * 0.88, 720)))
	var r: Rect2 = f.get_meta("r")
	var lato := minf(r.size.y - 40, r.size.x * 0.55)
	var q := Rect2(20, 20, lato, lato)
	var vecchio := _pannello
	# ridisegna il rifugio grande dentro la finestra
	UI.metti(f, UI.quadro(UI.img("genesis/ref%d.webp" % int(fdat.id)), q.size), q)
	var sc := lato / 600.0
	var ov := Disegno.new(func(ci: Control):
		var x := 40.0
		for c in fdat.oc:
			UI.disegna_cubo(ci, Vector2(x, 70) * sc, 46 * sc, COL[c])
			x += 52
		for g in fdat.ob:
			disegna_bionte(ci, Vector2(x + 6, 78) * sc, 26 * sc, m.col(int(g)))
			x += 58
		var k: int = (d.slot as Array).size()
		for i in fdat.enz.size():
			var sp2 := minf(93.5, 495.0 / maxf(1, k - 1))
			disegna_disco(ci, Vector2(300.0 - (k - 1) * sp2 / 2.0 + i * sp2, 420) * sc, 40 * sc, fdat.enz[i])
		var xd := 300.0
		for c in fdat.dis:
			UI.disegna_cubo(ci, Vector2(xd, 548) * sc, 40 * sc, COL[c])
			xd += 46)
	UI.metti(f, ov, q)
	var morti := []
	for sl in d.slot:
		if not sl.is_empty():
			morti.append("%d %s" % [int(sl[0]), "manna" if sl[1] == "M" else "enzima"])
	var tx := "%s · rifugio %s\nColore %s (chi è di questo colore e non ha rivali rilancia una volta tutti i dadi).\nVita con clima caldo: %s; freddo: %s.\nMorte (caselle scoperte da sinistra a destra, gli enzimi le coprono): %s.\nGerarchia dei colori: %s.%s%s\nSe diventa batterio: %s." % [
		d.n, D.RIGHE[int(d.riga)].to_lower(), D.NOME_COLORE[d.col].to_lower(), str(d.caldo), str(d.freddo), ", ".join(morti),
		", ".join((d.ger as Array).map(func(x): return D.NOME_COLORE[x])), "\nResistente al flagello." if d.get("res", false) else "",
		"\nOgni bionte assegnato qui costa un catalizzatore." if d.get("profonda", false) else "", d.b]
	UI.metti(f, UI.testo(tx, int(clampf(r.size.y * 0.03, 15, 20))), Rect2(40 + lato, 24, r.size.x - lato - 60, r.size.y - 110))
	UI.metti(f, UI.bottone("Chiudi", chiudi, 22), Rect2(r.size.x - 200, r.size.y - 66, 180, 50))

func lente_organismo(id: String) -> void:
	var o := m.org(id)
	if o.is_empty():
		return
	var g := m.controllo(o)
	tableau(g if o.tipo != "par" else int(o.tab))

## Tableau di un giocatore: organismi grandi con mutazioni e parassiti.
func tableau(g: int) -> void:
	var f := _finestra(Vector2(W - 40, H - 40))
	var r: Rect2 = f.get_meta("r")
	var p: Dictionary = m.s.giocatori[g]
	var c: String = p.col
	UI.metti(f, UI.pannello(COL[c], Color.TRANSPARENT, 0, 12, false), Rect2(0, 0, r.size.x, 56))
	var pt := m.punti(g)
	UI.metti(f, UI.testo("%s · %s · %d punti (cubetti %d, bionti %d, trofei %d, macro %d)" % [p.nome, D.PROPRIETA[c], int(pt.totale), int(pt.cubi), int(pt.bionti), int(pt.trofei), int(pt.macro)], 24, TESTO_SU[c], UI.font_cond_b, false), Rect2(20, 12, r.size.x - 240, 36))
	UI.metti(f, UI.bottone("Chiudi", chiudi, 22), Rect2(r.size.x - 180, 6, 166, 44))
	var ids := m.organismi_di(g)
	if ids.is_empty():
		UI.metti(f, UI.testo("Nessun organismo nel tableau.", 24), Rect2(30, 90, r.size.x - 60, 40))
		return
	var rh := (r.size.y - 76) / ids.size()
	var y := 66.0
	for id in ids:
		_riga_tableau(f, str(id), Rect2(10, y, r.size.x - 20, rh - 8))
		y += rh

func _riga_tableau(f: Control, id: String, r: Rect2) -> void:
	var o: Dictionary = m.s.org[id]
	UI.metti(f, UI.pannello(Color(1, 1, 1, 0.5), Color(0, 0, 0, 0.15), 1, 10, false), r)
	var x := r.position.x + 8
	var h := r.size.y - 12
	# parassita a sinistra
	var par := m.org(o.get("parassita", ""))
	if not par.is_empty():
		var pw := minf(h / 1.527, 200)
		var ph := pw * 1.527
		UI.metti(f, UI.quadro(_tex_org(par), Vector2(pw, ph)), Rect2(x, r.position.y + 6, pw, ph))
		var parov := Disegno.new(func(ci: Control):
			var lato := pw * 0.13
			var xx := 6.0
			for mx in par.mal:
				UI.disegna_cubo(ci, Vector2(xx + lato / 2, ph - lato), lato, COL[mx.col])
				xx += lato + 4
			for gb in par.bionti:
				disegna_bionte(ci, Vector2(xx + lato, ph - lato * 0.9), lato * 0.6, m.col(int(gb)))
				xx += lato * 1.4)
		UI.metti(f, parov, Rect2(x, r.position.y + 6, pw, ph))
		x += pw + 10
	var asp := 1.476 if o.tipo == "mac" else 1.0
	var iw := minf(h / asp, r.size.x * 0.3)
	var ih := iw * asp
	UI.metti(f, UI.quadro(_tex_org(o), Vector2(iw, ih)), Rect2(x, r.position.y + 6, iw, ih))
	var ov := Disegno.new(func(ci: Control):
		var lato := iw * 0.08
		var xx := 6.0
		var yy := ih - lato * 1.2
		if o.tipo == "bat":
			for cc in o.cubi:
				UI.disegna_cubo(ci, Vector2(xx + lato / 2, yy), lato, COL[cc])
				xx += lato + 3
			for gb in o.bionti:
				disegna_bionte(ci, Vector2(xx + lato * 0.7, yy + lato * 0.2), lato * 0.6, m.col(int(gb)))
				xx += lato * 1.4
			for a in o.ant:
				disegna_disco(ci, Vector2(xx + lato * 0.6, yy), lato * 0.5, a)
				xx += lato * 1.3
		elif o.tipo == "mac":
			var dm := m.dati_macro(o)
			ci.draw_rect(Rect2(0, ih - lato * 2.6, iw, lato * 2.6), Color(1, 1, 1, 0.85))
			for i in dm.org.size():
				var cc: String = dm.org[i][0]
				UI.disegna_cubo(ci, Vector2(xx + lato / 2, yy), lato, COL[cc] if o.mac.org[i] else Color(0.8, 0.8, 0.8, 0.5))
				xx += lato + 3
			xx += 6
			if int(o.mac.trof) >= 0:
				disegna_bionte(ci, Vector2(xx + lato * 0.7, yy + lato * 0.2), lato * 0.7, m.col(int(o.mac.trof)))
				xx += lato * 1.6
			for cc in D.COLORI:
				if int(o.mac.endo[cc]) >= 0:
					disegna_bionte(ci, Vector2(xx + lato * 0.7, yy + lato * 0.2), lato * 0.55, m.col(int(o.mac.endo[cc])))
					xx += lato * 1.3
			for a in o.ant:
				disegna_disco(ci, Vector2(xx + lato * 0.6, yy), lato * 0.5, a)
				xx += lato * 1.3)
	UI.metti(f, ov, Rect2(x, r.position.y + 6, iw, ih))
	x += iw + 10
	# mutazioni a destra
	if micro(o):
		var mw := minf(minf(h / 1.527, 240.0), (r.end.x - x - 300) / maxf(1, o.mut.size()) - 6)
		mw = maxf(mw, 60)
		var mh := mw * 1.527
		for mu in o.mut:
			var tex := UI.img("genesis/mut%d%s.webp" % [int(mu.c), "b" if mu.p else "a"])
			UI.metti(f, UI.quadro(tex, Vector2(mw, mh)), Rect2(x, r.position.y + 6, mw, mh))
			var mo := Disegno.new(func(ci: Control):
				var lato := minf(mw * 0.14, 26.0)
				var d: Dictionary = D.MUTAZIONI[int(mu.c)]
				if mu.base:
					UI.disegna_cubo(ci, Vector2(lato, mh - lato), lato, COL[d.col])
				else:
					ci.draw_string(UI.font_cond_b, Vector2(4, mh - lato * 0.5), "malata", HORIZONTAL_ALIGNMENT_LEFT, -1, int(lato), UI.ROSSO)
				if mu.p:
					if mu.piu:
						UI.disegna_cubo(ci, Vector2(lato * 2.4, mh - lato), lato, COL[d.piu], true)
					else:
						ci.draw_string(UI.font_cond_b, Vector2(lato * 3, mh - lato * 0.5), "malata", HORIZONTAL_ALIGNMENT_LEFT, -1, int(lato), UI.ROSSO))
			UI.metti(f, mo, Rect2(x, r.position.y + 6, mw, mh))
			var bt := Button.new()
			bt.flat = true
			bt.focus_mode = FOCUS_NONE
			var cc2 := int(mu.c)
			var pp: bool = mu.p
			bt.pressed.connect(func(): lente_mutazione(cc2, pp))
			UI.metti(f, bt, Rect2(x, r.position.y + 6, mw, mh))
			x += mw + 6
	# riassunto a destra
	var k := m.cromosomi(o)
	var ab := []
	for a in D.ABIL_NOME:
		var n := m.abil(o, a)
		if n > 0:
			ab.append("%s%s" % [D.ABIL_NOME[a], " x%d" % n if n > 1 else ""])
	var tx := "%s\nCromosomi: rossi %d, gialli %d, verdi %d, blu %d.\nScudo al calore %d, all'ossigeno %d, errori bloccati %d.\n%s" % [
		m.nome_org(o), int(k.R), int(k.Y), int(k.G), int(k.B), int(k.R) + m.abil(o, "cal"), int(k.G) + m.abil(o, "o2") + (o.get("ant", []) as Array).count("G"), int(k.B),
		("Abilità: " + ", ".join(ab)) if not ab.is_empty() else "Nessuna abilità."]
	if o.tipo == "mac":
		var dm2 := m.dati_macro(o)
		var org_n := []
		for i in dm2.org.size():
			org_n.append("%s %s" % [dm2.org[i][1], "(pieno)" if o.mac.org[i] else "(vuoto)"])
		tx += "\nOrgani: " + ", ".join(org_n) + "."
	UI.metti(f, UI.testo(tx, int(clampf(h * 0.07, 14, 19))), Rect2(maxf(x, r.end.x - 300), r.position.y + 8, minf(290, r.end.x - x - 8), h))

func micro(o: Dictionary) -> bool:
	return o.tipo == "bat" or o.tipo == "par"
