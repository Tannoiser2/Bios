class_name OriMappa
extends Control
## La mappa della Terra di Bios: Origins: esagoni, chip clima, città, migranti, bersagli delle scelte.
## Si sposta trascinando, si ingrandisce con la rotella o pizzicando, ruota con due dita (nel verso delle dita)
## o con il tasto destro; doppio clic per rimetterla intera. Staccando le dita la mappa resta ferma.

signal tocca(chiave: String)

const R := 110.5
const CLIMA_COL := {"W": Color(0.95, 0.97, 1.0), "B": Color(0.25, 0.55, 0.85), "O": Color(0.93, 0.58, 0.18), "G": Color(0.30, 0.66, 0.30)}

var m: OriMotore
var consiglio := ""         # bersaglio consigliato dalla guida del tutorial
var bersagli := {}          # "s123" / "h45" -> [indici opzioni]
var evid_spot := -1          # ultimo spot toccato (per l'evidenziazione)
var off := Vector2.ZERO
var zoom := 0.4
var ang := 0.0
var _auto := true
var _tex: Texture2D
var _tocchi := {}
var _base := {}
var _premuto := false
var _trascina := false
var _ruota := false
var _press_pos := Vector2.ZERO
var _t := 0.0

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	clip_contents = true
	_tex = UI.img("origins/mappa.webp")
	resized.connect(func(): if _auto: adatta())

func imposta(mm: OriMotore) -> void:
	m = mm
	if _auto:
		adatta()
	queue_redraw()

func _process(dt: float) -> void:
	if not bersagli.is_empty():
		_t += dt
		queue_redraw()

func larg() -> float:
	return float(OriMotore.MAPPA.get("larg", 3064.0))

func alt() -> float:
	return float(OriMotore.MAPPA.get("alt", 1360.0))

func adatta() -> void:
	if size.x < 10:
		return
	zoom = minf(size.x / larg(), size.y / alt())
	ang = 0.0
	off = size / 2 - Vector2(larg(), alt()) / 2 * zoom
	_auto = true
	queue_redraw()

func _xf() -> Transform2D:
	var c := size / 2
	return Transform2D(0, c) * Transform2D(ang, Vector2.ZERO) * Transform2D(0, off - c) * Transform2D().scaled(Vector2(zoom, zoom))

func mondo_da_schermo(p: Vector2) -> Vector2:
	return _xf().affine_inverse() * p

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.06, 0.12, 0.2))
	if m == null:
		return
	draw_set_transform_matrix(_xf())
	if _tex:
		draw_texture_rect(_tex, Rect2(0, 0, larg(), alt()), false)
	var es: Dictionary = OriMotore.MAPPA.es
	var spot: Dictionary = OriMotore.MAPPA.spot
	# chip clima
	for k in m.s.chit:
		var e: Dictionary = es[int(k)]
		var c := Vector2(e.cx, e.cy)
		var col: Color = CLIMA_COL.get(m.s.chit[k], Color.WHITE)
		draw_circle(c, R * 0.62, Color(col, 0.78))
		draw_arc(c, R * 0.62, 0, TAU, 48, Color(0.1, 0.1, 0.1, 0.8), 5)
	# bersagli esagoni
	var puls := 0.5 + 0.5 * sin(_t * 5.0)
	for ch in bersagli:
		if str(ch).begins_with("h"):
			var e2: Dictionary = es[int(str(ch).substr(1))]
			draw_arc(Vector2(e2.cx, e2.cy), R * 0.8, 0, TAU, 48, Color(1, 0.85, 0.1, 0.6 + 0.4 * puls), 10 + 4 * puls)
	# città
	for k in m.s.citta:
		var e3: Dictionary = es[int(k)]
		var c3 := Vector2(e3.cx, e3.cy + R * 0.18)
		var g := int(m.s.citta[k].g)
		var cc: Color = UI.GIOCATORE[m.col(g)]
		var rr := Rect2(c3 - Vector2(34, 22), Vector2(68, 44))
		draw_rect(Rect2(rr.position + Vector2(5, 6), rr.size), Color(0, 0, 0, 0.45))
		draw_rect(rr, cc)
		draw_rect(rr, Color(0.95, 0.9, 0.7) if m.col(g) == "B" else Color(0.1, 0.1, 0.1), false, 4)
		draw_rect(Rect2(rr.position + Vector2(4, 4), Vector2(rr.size.x - 8, 8)), cc.lightened(0.3))
	# migranti
	for k in m.s.migr:
		var sp: Dictionary = spot.get(int(k), {})
		if sp.is_empty():
			continue
		var g2 := int(m.s.migr[k])
		var c4 := Vector2(sp.x, sp.y)
		_omino(c4, UI.GIOCATORE[m.col(g2)], m.col(g2) == "B", (m.s.mossi as Array).has(int(k)))
	# bersagli spot
	for ch in bersagli:
		if str(ch).begins_with("s"):
			var sp2: Dictionary = spot.get(int(str(ch).substr(1)), {})
			if sp2.is_empty():
				continue
			var c5 := Vector2(sp2.x, sp2.y)
			draw_circle(c5, 20, Color(1, 0.85, 0.1, 0.35 + 0.3 * puls))
			draw_arc(c5, 30, 0, TAU, 32, Color(1, 0.85, 0.1, 0.7 + 0.3 * puls), 7)
	# consiglio della guida
	if consiglio != "":
		var cc2 := Vector2.ZERO
		var ok := false
		if consiglio.begins_with("s"):
			var sp3: Dictionary = spot.get(int(consiglio.substr(1)), {})
			if not sp3.is_empty():
				cc2 = Vector2(sp3.x, sp3.y)
				ok = true
		elif es.has(int(consiglio.substr(1))):
			var e4: Dictionary = es[int(consiglio.substr(1))]
			cc2 = Vector2(e4.cx, e4.cy)
			ok = true
		if ok:
			var rr2 := (R * 0.95 if consiglio.begins_with("h") else 44.0) + 6 * puls
			draw_arc(cc2, rr2, 0, TAU, 48, Color(0.1, 0.1, 0.1, 0.7), 16)
			draw_arc(cc2, rr2, 0, TAU, 48, Color(0.25, 0.95, 0.4), 10)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _omino(c0: Vector2, col: Color, scuro: bool, mosso: bool) -> void:
	draw_set_transform_matrix(_xf() * Transform2D(0, Vector2(1.35, 1.35), 0, c0))
	var c := Vector2.ZERO
	var bordo := Color(0.95, 0.9, 0.75) if scuro else Color(0.08, 0.08, 0.08)
	draw_circle(c + Vector2(4, 5), 25, Color(0, 0, 0, 0.4))
	# corpo a campana e testa
	var corpo := PackedVector2Array([c + Vector2(-20, 22), c + Vector2(-13, -2), c + Vector2(13, -2), c + Vector2(20, 22)])
	draw_colored_polygon(corpo, col)
	draw_polyline(PackedVector2Array([corpo[0], corpo[1], corpo[2], corpo[3], corpo[0]]), bordo, 3.5)
	draw_circle(c + Vector2(0, -12), 11, col)
	draw_arc(c + Vector2(0, -12), 11, 0, TAU, 20, bordo, 3.5)
	if mosso:
		draw_arc(c, 31, 0, TAU, 28, Color(1, 1, 1, 0.55), 3)
	draw_set_transform_matrix(_xf())

# ---------------------------------------------------------------- tocchi
func _tocco(p: Vector2) -> void:
	if m == null:
		return
	var w := mondo_da_schermo(p)
	var best := ""
	var bd := 1e9
	var spot: Dictionary = OriMotore.MAPPA.spot
	var es: Dictionary = OriMotore.MAPPA.es
	for ch in bersagli:
		var c := Vector2.ZERO
		var lim := 0.0
		if str(ch).begins_with("s"):
			var sp: Dictionary = spot.get(int(str(ch).substr(1)), {})
			if sp.is_empty():
				continue
			c = Vector2(sp.x, sp.y)
			lim = 60.0
		else:
			var e: Dictionary = es[int(str(ch).substr(1))]
			c = Vector2(e.cx, e.cy)
			lim = R
		var d := c.distance_to(w)
		if d < lim and d < bd:
			bd = d
			best = ch
	if best != "":
		tocca.emit(best)
		return
	# nessun bersaglio: informazioni sull'esagono
	for id in es:
		var e2: Dictionary = es[id]
		if Vector2(e2.cx, e2.cy).distance_to(w) < R * 0.9:
			tocca.emit("i%d" % int(id))
			return

func _gui_input(ev: InputEvent) -> void:
	if m == null:
		return
	if ev is InputEventScreenTouch:
		if ev.pressed:
			_tocchi[ev.index] = ev.position
		else:
			if _tocchi.size() == 1 and not _trascina:
				_tocco(ev.position)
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
				_sposta(ev.relative)
		elif _tocchi.size() >= 2:
			_trascina = true
			var k: Array = _tocchi.keys()
			_gesto(_base.get(k[0], _tocchi[k[0]]), _base.get(k[1], _tocchi[k[1]]), _tocchi[k[0]], _tocchi[k[1]])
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
					_tocco(ev.position)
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
			ang += (ev.position - c).angle() - (ev.position - ev.relative - c).angle()
			_auto = false
			queue_redraw()
		elif _premuto:
			if ev.position.distance_to(_press_pos) > 8:
				_trascina = true
			if _trascina:
				_sposta(ev.relative)
	elif ev is InputEventMagnifyGesture:
		_zoom_a(ev.position, ev.factor)
	elif ev is InputEventPanGesture:
		_sposta(-ev.delta * 8)

func _sposta(d: Vector2) -> void:
	off += d.rotated(-ang)
	_auto = false
	queue_redraw()

func _zoom_a(p: Vector2, f: float) -> void:
	var w := mondo_da_schermo(p)
	zoom = clampf(zoom * f, 0.1, 3.0)
	_sposta(p - _xf() * w)

func _gesto(a0: Vector2, b0: Vector2, a1: Vector2, b1: Vector2) -> void:
	var c0 := (a0 + b0) / 2
	var c1 := (a1 + b1) / 2
	var d0 := b0 - a0
	var d1 := b1 - a1
	if d0.length() < 5 or d1.length() < 5:
		return
	var w := mondo_da_schermo(c0)
	zoom = clampf(zoom * d1.length() / d0.length(), 0.1, 3.0)
	ang += d0.angle_to(d1)
	off += (c1 - _xf() * w).rotated(-ang)
	_auto = false
	queue_redraw()
