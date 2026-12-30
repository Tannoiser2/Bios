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

func imposta(mm: Motore) -> void:
	var prima := m == null
	m = mm
	if prima or (_auto and m.ach()):
		adatta()
	queue_redraw()

func centro_esagono(i: int) -> Vector2:
	var e: Dictionary = m.s.esagoni[i]
	var q := float(e.q)
	var r := float(e.r)
	var x := q + r / 2.0
	if m.ach():
		# globo cilindrico: si taglia nel tratto di oceano più largo, così ogni continente resta intero
		x = fposmod(x - _cucitura(), float(m.circ()))
	return Vector2(R * sqrt(3.0) * x, R * 1.5 * r)

var _cuc_chiave := ""
var _cuc := 0.0
func _cucitura() -> float:
	var xs := []
	var k := ""
	for e in m.s.esagoni:
		if not e.has("off"):
			var x := fposmod(float(e.q) + float(e.r) / 2.0, float(m.circ()))
			xs.append(x)
			k += "%d," % int(x * 2)
	if k == _cuc_chiave:
		return _cuc
	_cuc_chiave = k
	xs.sort()
	var best := -1.0
	for j in xs.size():
		var a: float = xs[j]
		var b: float = xs[(j + 1) % xs.size()] + (float(m.circ()) if j == xs.size() - 1 else 0.0)
		if b - a > best:
			best = b - a
			_cuc = a + (b - a) / 2.0 - 1.0
	return _cuc

func _limiti() -> Rect2:
	if m.ach():
		# le terre emerse con un po' di oceano intorno, e tutte le latitudini
		var xa := 1e9
		var xb := -1e9
		for i in m.s.esagoni.size():
			var c := centro_esagono(i)
			xa = minf(xa, c.x)
			xb = maxf(xb, c.x)
		xa -= R * 2.6
		xb += R * 2.6
		return Rect2(xa, R * 1.5 * -0.75, xb - xa, R * 1.5 * 8.5)
	var r := Rect2()
	var primo := true
	for i in m.s.esagoni.size():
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
	if m.ach():
		# il globo è largo: almeno metà dell'altezza piena, il resto si vede trascinando
		zoom = maxf(zoom, (size.y - 40) / b.size.y * 0.6)
	zoom = clampf(zoom, 0.05, 2.0)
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
		var e: Dictionary = m.s.esagoni[i]
		if e.get("cop", false):
			continue
		var d := w.distance_to(centro_esagono(i))
		if e.has("off"):
			d /= 0.6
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
	var ach := m.ach()
	if ach:
		_latitudini()
	# ombra del continente
	for i in s.esagoni.size():
		if s.esagoni[i].has("off"):
			continue
		var c := centro_esagono(i)
		draw_colored_polygon(_esa(c + Vector2(6, 10), R * 1.02), Color(0, 0, 0, 0.35))
	if ach:
		_piattaforme()
	for i in s.esagoni.size():
		var e: Dictionary = s.esagoni[i]
		if e.has("off"):
			continue
		var c := centro_esagono(i)
		var t := UI.img("mappa/%s_%d.webp" % [e.cr, int(e.k)])
		if t:
			var w := R * sqrt(3.0)
			var h := w * float(t.get_height()) / float(t.get_width())
			draw_texture_rect(t, Rect2(c - Vector2(w, h) / 2, Vector2(w, h)), false)
		else:
			draw_colored_polygon(_esa(c, R), UI.BIOMA_COL[e.b])
	if ach:
		_dischi()
	# bordi dei cratoni e degli esagoni
	for i in s.esagoni.size():
		if s.esagoni[i].has("off"):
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
		var rr := R * (0.55 if s.esagoni[int(i)].has("off") else 0.97)
		draw_colored_polygon(_esa(c, rr), Color(col.r, col.g, col.b, 0.22))
		var p3 := _esa(c, rr * 0.97)
		p3.append(p3[0])
		draw_polyline(p3, col, 7.0)
	if sopra >= 0:
		var p4 := _esa(centro_esagono(sopra), R * (0.55 if s.esagoni[sopra].has("off") else 0.97))
		p4.append(p4[0])
		draw_polyline(p4, Color.WHITE, 4.0)
	# creeple
	for i in s.esagoni.size():
		var e: Dictionary = s.esagoni[i]
		if e.get("cop", false):
			continue
		var c := centro_esagono(i)
		var sc := 0.55 if e.has("off") else 1.0
		if m.pianeta():
			# tre livelli: carnivori in alto, erbivori al centro, piante in basso
			_disegna_gruppo(e.C, c + Vector2(0, -R * 0.48 * sc), s, sc * 0.8)
			_disegna_gruppo(e.E, c + Vector2(0, R * 0.04 * sc), s, sc * 0.8)
			_disegna_gruppo(e.P, c + Vector2(0, R * 0.52 * sc), s, sc * 0.8)
		else:
			_disegna_gruppo(e.C, c + Vector2(0, -R * 0.40 * sc), s, sc)
			_disegna_gruppo(e.E, c + Vector2(0, R * 0.36 * sc), s, sc)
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

func _disegna_gruppo(lista: Array, c: Vector2, s: Dictionary, sc := 1.0) -> void:
	var n := lista.size()
	if n == 0:
		return
	var alt := R * 0.42 * sc
	var passo := alt * 1.25
	var x0 := -passo * (n - 1) / 2.0
	for k in n:
		var cr: Dictionary = lista[k]
		var col: String = s.giocatori[int(cr.g)].col
		var p := c + Vector2(x0 + passo * k, 0)
		if n > 2:
			p = c + Vector2(x0 * 0.7 + passo * 0.7 * k, 0)
		UI.disegna_creeple(self, p, alt * (0.8 if cr.p else 1.0), cr.f, col, cr.p, _xf_vera())

## Fasce delle latitudini (gioco Achterbahn): colore dell'umidità, numero e venti ai due lati.
func _latitudini() -> void:
	var u: String = Motore.DATI.riserve.strisce[m.striscia()].u
	if m.pianeta():
		u = "GGGGGGGG"
	var lim := _limiti()
	var x0 := lim.position.x
	var x1 := lim.end.x
	for lat in 8:
		var yc := R * 1.5 * lat
		var rr := Rect2(x0, yc - R * 0.75, x1 - x0, R * 1.5)
		var umido: bool = u[lat] == "G"
		if m.pianeta():
			draw_rect(rr, Color(0.75, 0.40, 0.25, 0.10) if lat % 2 == 0 else Color(0.75, 0.40, 0.25, 0.18))
		else:
			draw_rect(rr, Color(0.30, 0.55, 0.25, 0.22) if umido else Color(0.92, 0.95, 1.0, 0.20))
		draw_line(Vector2(x0, rr.position.y), Vector2(x1, rr.position.y), Color(1, 1, 1, 0.18), 3.0)
		if lat == 4:
			draw_line(Vector2(x0, rr.position.y), Vector2(x1, rr.position.y), Color(1, 1, 1, 0.55), 6.0)
		var f := UI.font_cond_b
		for xl in [x0 + R * 0.25, x1 - R * 1.35]:
			draw_rect(Rect2(xl, yc - R * 0.32, R * 0.64, R * 0.64), Color(0.55, 0.78, 0.35) if umido and not m.pianeta() else Color(0.97, 0.97, 0.95))
			draw_string(f, Vector2(xl + R * 0.15, yc + R * 0.18), str(lat), HORIZONTAL_ALIGNMENT_LEFT, -1, int(R * 0.5), UI.INCHIOSTRO)
		var v = Motore.DATI.riserve.venti.get(str(lat))
		var dirs := []
		if m.s.get("vento", false):
			dirs = [1, -1]
		elif m.pianeta():
			dirs = [1] if m.s.gioco == "marte" else [-1]
		elif v != null:
			dirs = [int(v)]
		for d in dirs:
			for xa in [x0 + R * 1.25, x1 - R * 2.0]:
				_freccia(Vector2(xa + (R * 0.35 if d < 0 else 0.0), yc), d, R * 0.55)

func _freccia(p: Vector2, d: int, l: float) -> void:
	var col := Color(1, 1, 1, 0.85)
	var a := p
	var b := p + Vector2(l * d, 0)
	draw_line(a, b - Vector2(l * 0.3 * d, 0), col, l * 0.16)
	draw_colored_polygon(PackedVector2Array([b, b - Vector2(l * 0.38 * d, -l * 0.26), b - Vector2(l * 0.38 * d, l * 0.26)]), col)

## Piattaforme al largo: mezzaluna a est del cratone, con il disco nero (carbonio) e verde (fioritura).
func _piattaforme() -> void:
	for e in m.s.esagoni:
		if not e.has("off") or e.get("cop", false):
			continue
		var c := centro_esagono(int(e.id))
		draw_circle(c, R * 0.52, Color(0.80, 0.90, 0.95, 0.55))
		draw_arc(c, R * 0.52, 0, TAU, 32, Color(1, 1, 1, 0.8), 3.0)
		var d: String = e.get("d", "")
		if e.get("olimpo", false):
			draw_arc(c, R * 0.52, 0, TAU, 32, Color(0.85, 0.2, 0.15), 6.0)
			draw_string(UI.font_cond_b, c + Vector2(-R * 0.5, R * 0.42), "OLYMPUS", HORIZONTAL_ALIGNMENT_CENTER, R, int(R * 0.22), Color.WHITE)
		if d.contains("N"):
			_disco(c + Vector2(-R * 0.18, -R * 0.02), "N", 0.85)
		if d.contains("V"):
			_disco(c + Vector2(R * 0.16, -R * 0.12), "V", 0.85)

func _dischi() -> void:
	for e in m.s.esagoni:
		if e.has("off"):
			continue
		var d: String = e.get("d", "")
		if d != "":
			_disco(centro_esagono(int(e.id)) + Vector2(-R * 0.58, -R * 0.05), d, 1.0)

func _disco(c: Vector2, d: String, sc: float) -> void:
	var col: Color = {"V": Color(0.30, 0.72, 0.30, 0.92), "N": Color(0.10, 0.10, 0.10), "B": Color(0.96, 0.96, 0.96)}[d]
	var r := R * 0.24 * sc
	draw_circle(c + Vector2(3, 5), r, Color(0, 0, 0, 0.35))
	draw_circle(c, r, col)
	draw_arc(c, r, 0, TAU, 28, Color(0, 0, 0, 0.7) if d != "N" else Color(0.6, 0.6, 0.6), 3.0)
	draw_arc(c, r * 0.62, 0, TAU, 28, Color(1, 1, 1, 0.25), 2.0)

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
	zoom = clampf(zoom * f, 0.05, 3.0)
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
	zoom = clampf(zoom * d1.length() / d0.length(), 0.05, 3.0)
	ang += d0.angle_to(d1)
	var dopo := _xf_vera() * w
	off += (c1 - dopo).rotated(-ang)
	_auto = false
	queue_redraw()
