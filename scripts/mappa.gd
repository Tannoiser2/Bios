class_name Mappa
extends Control
## Il supercontinente: esagoni con la grafica dei cratoni, creeple, evidenziazioni delle scelte.
## Si sposta trascinando, si ingrandisce con la rotella o pizzicando, si ruota con due dita
## (nel verso delle dita) o con il tasto destro; staccando le dita la mappa resta ferma dov'è.

signal tocca_esagono(i: int, alto: bool)
signal sopra_esagono(i: int)

const R := 138.6               # raggio dell'esagono alla scala 1 (le tessere sono larghe 240 px)
var m: Motore
var evid := {}                 # id esagono -> {col: Color, testo: String}
var segna := {}                # id -> Color: contorno leggero (es. madri)
var sopra := -1
var off := Vector2.ZERO
var zoom := 1.0
var ang := 0.0
var _auto := true
var _tocchi := {}
var _base := {}
var _premuto := false
var _trascina := false
var _ruota := false
var _press_pos := Vector2.ZERO
var animazioni := []           # {e, r, f, col, t}: creeple che compaiono

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	clip_contents = true
	resized.connect(func(): if _auto: adatta())

var _firma := ""

func imposta(mm: Motore) -> void:
	var prima := m == null
	m = mm
	# nel gioco Achterbahn i continenti si spostano: se la mappa cambia forma si reinquadra
	var firma := str(m.s.get("cratoni", "")) + str(m.s.get("terre", ""))
	if prima or (firma != _firma and _auto):
		adatta()
	_firma = firma
	queue_redraw()

func centro_esagono(i: int) -> Vector2:
	var e: Dictionary = m.s.esagoni[i]
	var q := float(e.q)
	var r := float(e.r)
	return Vector2(R * sqrt(3.0) * (q + r / 2.0), R * 1.5 * r)

## L'esagono si vede? (al largo: solo se lo scaffale non è coperto da un cratone)
func visibile(i: int) -> bool:
	var e: Dictionary = m.s.esagoni[i]
	if not e.get("off", false):
		return true
	return m._idx.get(Vector2i(int(e.q), int(e.r)), -1) == i

func _limiti() -> Rect2:
	var r := Rect2()
	var primo := true
	if m.ach():
		# la striscia delle latitudini a sinistra
		var mn := 999.0
		for i in m.s.esagoni.size():
			mn = minf(mn, centro_esagono(i).x)
		r = Rect2(Vector2(mn - R * 2.6, -R * 1.0), Vector2(R, R * 1.5 * 7 + R * 2.0))
		primo = false
	for i in m.s.esagoni.size():
		if not visibile(i):
			continue
		var c := centro_esagono(i)
		var b := Rect2(c - Vector2(R * 0.9, R), Vector2(R * 1.8, R * 2))
		if primo:
			r = b
			primo = false
		else:
			r = r.merge(b)
	return r

## Inquadra tutto il supercontinente.
func adatta() -> void:
	if m == null or size.x < 10:
		return
	var b := _limiti()
	zoom = minf((size.x - 40) / b.size.x, (size.y - 40) / b.size.y)
	zoom = clampf(zoom, 0.06, 2.0)
	ang = 0.0
	off = size / 2 - b.get_center() * zoom
	_auto = true
	queue_redraw()

func _xf_vera() -> Transform2D:
	var rot := Transform2D(ang, Vector2.ZERO)
	var sca := Transform2D().scaled(Vector2(zoom, zoom))
	var c := size / 2
	# punto mondo p -> c + rot*(zoom*p + off - c)
	return Transform2D(0, c) * rot * Transform2D(0, off - c) * sca

func mondo_da_schermo(p: Vector2) -> Vector2:
	return _xf_vera().affine_inverse() * p

func esagono_in(p: Vector2) -> Array:
	if m == null:
		return [-1, false]
	var w := mondo_da_schermo(p)
	var best := -1
	var bd := 1e9
	for i in m.s.esagoni.size():
		if not visibile(i):
			continue
		var d := w.distance_to(centro_esagono(i))
		if d < bd:
			bd = d
			best = i
	if bd > R * 0.95:
		return [-1, false]
	return [best, w.y < centro_esagono(best).y - R * 0.05]

func _draw() -> void:
	if m == null:
		return
	draw_set_transform_matrix(_xf_vera())
	var s: Dictionary = m.s
	if m.ach():
		_disegna_latitudini()
	# ombra del continente
	for i in s.esagoni.size():
		if s.esagoni[i].get("off", false):
			continue
		var c := centro_esagono(i)
		draw_colored_polygon(_esa(c + Vector2(6, 10), R * 1.02), Color(0, 0, 0, 0.35))
	for i in s.esagoni.size():
		var e: Dictionary = s.esagoni[i]
		var c := centro_esagono(i)
		if e.get("off", false):
			if visibile(i):
				_disegna_largo(e, c)
			continue
		var t := UI.img("mappa/%s_%d.webp" % [e.cr, int(e.k)])
		if t:
			var w := R * sqrt(3.0)
			var h := w * float(t.get_height()) / float(t.get_width())
			draw_texture_rect(t, Rect2(c - Vector2(w, h) / 2, Vector2(w, h)), false)
		else:
			draw_colored_polygon(_esa(c, R), UI.BIOMA_COL[e.b])
	# dischi del clima e dadi della latitudine
	if m.ach():
		for i in s.esagoni.size():
			var e: Dictionary = s.esagoni[i]
			if not e.get("off", false) and e.get("d", "") != "":
				_disegna_disco(centro_esagono(i) + Vector2(R * 0.52, -R * 0.05), R * 0.24, e.d)
		for cr in s.cratoni:
			if s.cratoni[cr].dado:
				for i in s.esagoni.size():
					var e2: Dictionary = s.esagoni[i]
					if e2.cr == cr and not e2.get("off", false) and int(e2.k) == 3:
						UI.disegna_dado(self, Rect2(centro_esagono(i) + Vector2(-R * 0.70, -R * 0.23), Vector2(R * 0.36, R * 0.36)), int(s.cratoni[cr].r), Color(0.45, 0.30, 0.18), Color.WHITE)
	# bordi dei cratoni e degli esagoni
	for i in s.esagoni.size():
		if s.esagoni[i].get("off", false):
			continue
		var c := centro_esagono(i)
		var p := _esa(c, R)
		p.append(p[0])
		draw_polyline(p, Color(0, 0, 0, 0.35), 2.0)
	# segni leggeri
	for i in segna:
		var p2 := _esa(centro_esagono(int(i)), R * 0.96)
		p2.append(p2[0])
		draw_polyline(p2, segna[i], 6.0)
	# evidenziazioni
	for i in evid:
		var c := centro_esagono(int(i))
		var col: Color = evid[i].col
		draw_colored_polygon(_esa(c, R * 0.97), Color(col.r, col.g, col.b, 0.22))
		var p3 := _esa(c, R * 0.94)
		p3.append(p3[0])
		draw_polyline(p3, col, 7.0)
	if sopra >= 0:
		var p4 := _esa(centro_esagono(sopra), R * 0.97)
		p4.append(p4[0])
		draw_polyline(p4, Color.WHITE, 4.0)
	# creeple
	for i in s.esagoni.size():
		if not visibile(i):
			continue
		var e: Dictionary = s.esagoni[i]
		var c := centro_esagono(i)
		_disegna_gruppo(e.C, c + Vector2(0, -R * 0.40), s)
		_disegna_gruppo(e.E, c + Vector2(0, R * 0.36), s)
	# etichette delle evidenziazioni (sempre dritte)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	for i in evid:
		var tx: String = evid[i].get("testo", "")
		if tx == "":
			continue
		var sp := _xf_vera() * (centro_esagono(int(i)) + Vector2(0, R * 0.02))
		var f := UI.font_cond_b
		var fs := int(clampf(30 * zoom * 1.4, 16, 34))
		var w := f.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var r := Rect2(sp - Vector2(w / 2 + 10, fs * 0.62), Vector2(w + 20, fs * 1.3))
		draw_style_box(UI.stile(Color(0.08, 0.07, 0.06, 0.82), evid[i].col, 2, 8), r)
		draw_string(f, Vector2(r.position.x + 10, r.position.y + fs * 0.98), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)

## Uno scaffale al largo: mezza luna d'acqua con il carbonio (nero) e la fioritura (verde).
func _disegna_largo(e: Dictionary, c: Vector2) -> void:
	var p := _esa(c, R * 0.92)
	draw_colored_polygon(p, Color(0.62, 0.82, 0.86, 0.55))
	p.append(p[0])
	draw_polyline(p, Color(1, 1, 1, 0.6), 3.0)
	var d: String = e.get("d", "")
	if d.begins_with("B"):
		_disegna_disco(c + Vector2(0, -R * 0.02), R * 0.34, "B")
	if d == "BG":
		_disegna_disco(c + Vector2(R * 0.06, -R * 0.10), R * 0.30, "G")

func _disegna_disco(c: Vector2, r: float, col: String) -> void:
	var fondo: Color = {"G": Color(0.25, 0.72, 0.30, 0.92), "B": Color(0.08, 0.08, 0.08), "W": Color(0.97, 0.97, 0.95)}[col]
	draw_circle(c + Vector2(r * 0.12, r * 0.18), r, Color(0, 0, 0, 0.35))
	draw_circle(c, r, fondo)
	draw_arc(c, r, 0, TAU, 32, Color(0, 0, 0, 0.7) if col != "B" else Color(0.5, 0.5, 0.5), maxf(2.0, r * 0.12))
	draw_arc(c, r * 0.62, 0, TAU, 24, Color(1, 1, 1, 0.25) if col != "W" else Color(0, 0, 0, 0.12), maxf(1.5, r * 0.08))

## Striscia delle latitudini (C1j): una fascia per latitudine, verde umida o bianca arida, venti e equatore.
func _disegna_latitudini() -> void:
	var fasce := m.striscia()
	var mn := 999.0
	var mx := -999.0
	for i in m.s.esagoni.size():
		if visibile(i):
			mn = minf(mn, centro_esagono(i).x)
			mx = maxf(mx, centro_esagono(i).x)
	var x0 := mn - R * 2.5
	var x1 := mx + R * 1.2
	for lat in 8:
		var y := R * 1.5 * lat
		var umida := fasce[lat] == "G"
		var col := Color(0.35, 0.62, 0.25, 0.16) if umida else Color(0.92, 0.95, 1.0, 0.13)
		draw_rect(Rect2(x0, y - R * 0.75, x1 - x0, R * 1.5), col)
		draw_line(Vector2(x0, y - R * 0.75), Vector2(x1, y - R * 0.75), Color(1, 1, 1, 0.10), 2.0)
		# dado della latitudine
		var dc := Vector2(x0 + R * 0.55, y)
		UI.disegna_dado(self, Rect2(dc - Vector2(R * 0.31, R * 0.31), Vector2(R * 0.62, R * 0.62)), lat, Color(0.42, 0.68, 0.27) if umida else Color(0.97, 0.97, 0.95), Color(0.1, 0.1, 0.1))
		# vento
		var w = Motore.DATI.serbatoio.vento.get(str(lat), "")
		if m.s.get("vento", false):
			_freccia(Vector2(x0 + R * 1.35, y - R * 0.22), -1)
			_freccia(Vector2(x0 + R * 1.35, y + R * 0.22), 1)
		elif w != "":
			_freccia(Vector2(x0 + R * 1.35, y), 1 if w == "E" else -1)
	# equatore
	var ye := R * 1.5 * 3.5
	draw_line(Vector2(x0, ye), Vector2(x1, ye), Color(1, 1, 1, 0.55), 4.0)
	draw_string(UI.font_cond_b, Vector2(x0 + R * 0.2, ye - 8), "EQUATORE", HORIZONTAL_ALIGNMENT_LEFT, -1, int(R * 0.22), Color(1, 1, 1, 0.8))

func _freccia(c: Vector2, verso: int) -> void:
	var l := R * 0.55
	var a := c - Vector2(l * 0.5 * verso, 0)
	var b := c + Vector2(l * 0.5 * verso, 0)
	draw_line(a, b - Vector2(R * 0.12 * verso, 0), Color.WHITE, R * 0.08)
	var t := PackedVector2Array([b, b - Vector2(R * 0.22 * verso, -R * 0.14), b - Vector2(R * 0.22 * verso, R * 0.14)])
	draw_colored_polygon(t, Color.WHITE)

func _disegna_gruppo(lista: Array, c: Vector2, s: Dictionary) -> void:
	var n := lista.size()
	if n == 0:
		return
	var alt := R * 0.42
	var passo := alt * 1.25
	var x0 := -passo * (n - 1) / 2.0
	for k in n:
		var cr: Dictionary = lista[k]
		var col: String = s.giocatori[int(cr.g)].col
		var p := c + Vector2(x0 + passo * k, 0)
		if n > 2:
			p = c + Vector2(x0 * 0.7 + passo * 0.7 * k, 0)
		UI.disegna_creeple(self, p, alt * (0.8 if cr.p else 1.0), cr.f, col, cr.p, _xf_vera())

func _esa(c: Vector2, r: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for k in 6:
		var a := deg_to_rad(60.0 * k - 30.0)
		p.append(c + Vector2(cos(a), sin(a)) * r)
	return p

# ---------------------------------------------------------------- gesti
func _gui_input(ev: InputEvent) -> void:
	if m == null:
		return
	if ev is InputEventScreenTouch:
		if ev.pressed:
			_tocchi[ev.index] = ev.position
		else:
			if _tocchi.size() == 1 and not _trascina:
				var h := esagono_in(ev.position)
				if h[0] >= 0:
					tocca_esagono.emit(h[0], h[1])
			_tocchi.erase(ev.index)
			if _tocchi.is_empty():
				_trascina = false
		_base = _tocchi.duplicate()
		accept_event()
		return
	if ev is InputEventScreenDrag:
		_tocchi[ev.index] = ev.position
		if _tocchi.size() == 1:
			var d: Vector2 = ev.position - _base.get(ev.index, ev.position)
			if d.length() > 8 or _trascina:
				_trascina = true
				_sposta_schermo(ev.relative)
		elif _tocchi.size() >= 2:
			_trascina = true
			var k: Array = _tocchi.keys()
			var a0: Vector2 = _base.get(k[0], _tocchi[k[0]])
			var b0: Vector2 = _base.get(k[1], _tocchi[k[1]])
			var a1: Vector2 = _tocchi[k[0]]
			var b1: Vector2 = _tocchi[k[1]]
			_gesto(a0, b0, a1, b1)
			_base = _tocchi.duplicate()
		accept_event()
		return
	if ev is InputEventMouseButton:
		if ev.button_index == MOUSE_BUTTON_WHEEL_UP and ev.pressed:
			_zoom_a(ev.position, 1.12)
		elif ev.button_index == MOUSE_BUTTON_WHEEL_DOWN and ev.pressed:
			_zoom_a(ev.position, 1.0 / 1.12)
		elif ev.button_index == MOUSE_BUTTON_LEFT:
			if ev.double_click:
				adatta()
				return
			if ev.pressed:
				_premuto = true
				_trascina = false
				_press_pos = ev.position
			else:
				if _premuto and not _trascina and _tocchi.is_empty():
					var h2 := esagono_in(ev.position)
					if h2[0] >= 0:
						tocca_esagono.emit(h2[0], h2[1])
				_premuto = false
				_trascina = false
		elif ev.button_index == MOUSE_BUTTON_RIGHT:
			_ruota = ev.pressed
		accept_event()
	elif ev is InputEventMouseMotion:
		if not _tocchi.is_empty():
			return
		if _ruota:
			var c := size / 2
			var a1: float = (ev.position - ev.relative - c).angle()
			var a2: float = (ev.position - c).angle()
			ang += a2 - a1
			_auto = false
			queue_redraw()
		elif _premuto:
			if ev.position.distance_to(_press_pos) > 8:
				_trascina = true
			if _trascina:
				_sposta_schermo(ev.relative)
		var h3 := esagono_in(ev.position)
		if h3[0] != sopra:
			sopra = h3[0]
			sopra_esagono.emit(sopra)
			queue_redraw()
	elif ev is InputEventMagnifyGesture:
		_zoom_a(ev.position, ev.factor)
	elif ev is InputEventPanGesture:
		_sposta_schermo(-ev.delta * 8)

## Spostamento in coordinate di schermo: si converte nello spazio prima della rotazione.
func _sposta_schermo(d: Vector2) -> void:
	off += d.rotated(-ang)
	_auto = false
	queue_redraw()

func _zoom_a(p: Vector2, f: float) -> void:
	var w := mondo_da_schermo(p)
	zoom = clampf(zoom * f, 0.06, 3.0)
	# mantiene fermo il punto sotto il cursore
	var dopo := _xf_vera() * w
	_sposta_schermo(p - dopo)

## Due dita: zoom, rotazione nel verso delle dita e spostamento del baricentro.
func _gesto(a0: Vector2, b0: Vector2, a1: Vector2, b1: Vector2) -> void:
	var c0 := (a0 + b0) / 2
	var c1 := (a1 + b1) / 2
	var d0 := b0 - a0
	var d1 := b1 - a1
	if d0.length() < 5 or d1.length() < 5:
		return
	var w := mondo_da_schermo(c0)
	zoom = clampf(zoom * d1.length() / d0.length(), 0.06, 3.0)
	ang += d0.angle_to(d1)
	var dopo := _xf_vera() * w
	off += (c1 - dopo).rotated(-ang)
	_auto = false
	queue_redraw()
