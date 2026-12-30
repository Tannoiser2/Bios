class_name UI
extends RefCounted
## Tema, colori, font e piccoli mattoni dell'interfaccia (etichette, pulsanti, riquadri, icone disegnate).
## Nessun simbolo Unicode speciale: le icone (cubetti, dadi, creeple) sono disegnate o immagini.

const CARTA := Color(0.95, 0.93, 0.88)
const CARTA2 := Color(0.88, 0.85, 0.78)
const INCHIOSTRO := Color(0.13, 0.12, 0.12)
const GRIGIO := Color(0.42, 0.40, 0.37)
const SCURO := Color(0.09, 0.085, 0.075, 0.92)
const OCRA := Color(0.95, 0.73, 0.11)
const LIME := Color(0.77, 0.81, 0.23)
const ROSSO := Color(0.88, 0.27, 0.23)
const VERDE := Color(0.42, 0.75, 0.29)
const BLU := Color(0.12, 0.66, 0.88)
const VIOLA := Color(0.56, 0.31, 0.64)
const ORGANO := {"R": Color(0.88, 0.27, 0.23), "Y": Color(0.95, 0.76, 0.11), "G": Color(0.42, 0.75, 0.29), "B": Color(0.12, 0.66, 0.88), "W": Color(0.96, 0.96, 0.95), "P": Color(0.56, 0.31, 0.64)}
const GIOCATORE := {"G": Color(0.16, 0.62, 0.30), "O": Color(0.94, 0.49, 0.13), "B": Color(0.17, 0.17, 0.17), "W": Color(0.93, 0.91, 0.87)}
const TESTO_SU := {"G": Color.WHITE, "O": Color.WHITE, "B": Color.WHITE, "W": Color(0.13, 0.12, 0.12)}
const BIOMA_COL := {"mare": Color(0.30, 0.70, 0.80), "erba": Color(0.55, 0.66, 0.24), "palude": Color(0.50, 0.38, 0.22)}

static var font_tit: Font
static var font_txt: Font
static var font_gras: Font
static var font_cond: Font
static var font_cond_b: Font
static var _cache := {}

static func carica_font() -> void:
	if font_tit:
		return
	font_tit = load("res://assets/font/Montserrat-ExtraBold.ttf")
	font_txt = load("res://assets/font/Barlow-Medium.ttf")
	font_gras = load("res://assets/font/Barlow-Bold.ttf")
	font_cond = load("res://assets/font/BarlowCondensed-SemiBold.ttf")
	font_cond_b = load("res://assets/font/BarlowCondensed-Bold.ttf")

static func tema() -> Theme:
	carica_font()
	var t := Theme.new()
	t.default_font = font_txt
	t.default_font_size = 24
	t.set_color("font_color", "Label", INCHIOSTRO)
	t.set_stylebox("normal", "Button", stile(CARTA, INCHIOSTRO, 2, 10))
	t.set_stylebox("hover", "Button", stile(Color(1, 0.97, 0.88), OCRA, 3, 10))
	t.set_stylebox("pressed", "Button", stile(CARTA2, OCRA, 3, 10))
	t.set_stylebox("disabled", "Button", stile(Color(0.8, 0.78, 0.74, 0.6), GRIGIO, 1, 10))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", INCHIOSTRO)
	t.set_color("font_hover_color", "Button", INCHIOSTRO)
	t.set_color("font_pressed_color", "Button", INCHIOSTRO)
	t.set_color("font_disabled_color", "Button", GRIGIO)
	t.set_font("font", "Button", font_cond)
	t.set_font_size("font_size", "Button", 26)
	t.set_stylebox("normal", "LineEdit", stile(Color.WHITE, INCHIOSTRO, 2, 8))
	t.set_stylebox("focus", "LineEdit", stile(Color.WHITE, OCRA, 3, 8))
	t.set_color("font_color", "LineEdit", INCHIOSTRO)
	t.set_font_size("font_size", "LineEdit", 28)
	return t

static func stile(fondo: Color, bordo: Color = Color.TRANSPARENT, sp := 0, raggio := 8, ombra := false) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fondo
	s.border_color = bordo
	s.set_border_width_all(sp)
	s.set_corner_radius_all(raggio)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	if ombra:
		s.shadow_color = Color(0, 0, 0, 0.45)
		s.shadow_size = 10
		s.shadow_offset = Vector2(0, 4)
	return s

static func img(nome: String) -> Texture2D:
	if _cache.has(nome):
		return _cache[nome]
	var p := "res://assets/img/" + nome
	var t: Texture2D = load(p) if ResourceLoader.exists(p) else null
	_cache[nome] = t
	return t

static func carta(id: int, retro := false) -> Texture2D:
	return img("carte/m%02d_%s.webp" % [id, "b" if retro else "f"])

static func testo(t: String, dim := 24, col := INCHIOSTRO, f: Font = null, a_capo := true) -> Label:
	carica_font()
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", dim)
	l.add_theme_color_override("font_color", col)
	l.add_theme_font_override("font", f if f else font_txt)
	if a_capo:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func titolo(t: String, dim := 40, col := INCHIOSTRO) -> Label:
	carica_font()
	var l := testo(t, dim, col, font_tit, false)
	return l

static func bottone(t: String, cb: Callable, dim := 26, col := CARTA, bordo := INCHIOSTRO, testo_col := INCHIOSTRO) -> Button:
	carica_font()
	var b := Button.new()
	b.text = t
	b.add_theme_font_size_override("font_size", dim)
	b.add_theme_stylebox_override("normal", stile(col, bordo, 2, 10))
	b.add_theme_stylebox_override("hover", stile(col.lightened(0.12), OCRA, 3, 10))
	b.add_theme_stylebox_override("pressed", stile(col.darkened(0.1), OCRA, 3, 10))
	b.add_theme_color_override("font_color", testo_col)
	b.add_theme_color_override("font_hover_color", testo_col)
	b.add_theme_color_override("font_pressed_color", testo_col)
	b.add_theme_font_override("font", font_cond)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.pressed.connect(cb)
	b.focus_mode = Control.FOCUS_NONE
	return b

static func pannello(col := CARTA, bordo := Color.TRANSPARENT, sp := 0, raggio := 14, ombra := true) -> Panel:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", stile(col, bordo, sp, raggio, ombra))
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	return p

static func metti(padre: Node, n: Control, r: Rect2) -> Control:
	padre.add_child(n)
	n.position = r.position
	n.size = r.size
	n.custom_minimum_size = Vector2.ZERO
	return n

static func svuota(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()

static func quadro(t: Texture2D, dim: Vector2, copri := false) -> TextureRect:
	var r := TextureRect.new()
	r.texture = t
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if copri else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.size = dim
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

# ---------------------------------------------------------------- icone disegnate
## Cubetto organo in prospettiva (come i cubetti di legno del gioco).
static func disegna_cubo(ci: CanvasItem, c: Vector2, lato: float, col: Color, piu := false) -> void:
	var h := lato * 0.5
	var p := PackedVector2Array([c + Vector2(-h, -h * 0.55), c + Vector2(0, -h), c + Vector2(h, -h * 0.55), c + Vector2(0, -h * 0.1)])
	ci.draw_colored_polygon(p, col.lightened(0.25))
	var sx := PackedVector2Array([c + Vector2(-h, -h * 0.55), c + Vector2(0, -h * 0.1), c + Vector2(0, h), c + Vector2(-h, h * 0.5)])
	ci.draw_colored_polygon(sx, col)
	var dx := PackedVector2Array([c + Vector2(0, -h * 0.1), c + Vector2(h, -h * 0.55), c + Vector2(h, h * 0.5), c + Vector2(0, h)])
	ci.draw_colored_polygon(dx, col.darkened(0.22))
	var bordo := PackedVector2Array([c + Vector2(-h, -h * 0.55), c + Vector2(0, -h), c + Vector2(h, -h * 0.55), c + Vector2(h, h * 0.5), c + Vector2(0, h), c + Vector2(-h, h * 0.5), c + Vector2(-h, -h * 0.55)])
	ci.draw_polyline(bordo, Color(0, 0, 0, 0.55), maxf(1.0, lato * 0.06))
	if piu:
		ci.draw_line(c + Vector2(-h * 0.3, h * 0.25), c + Vector2(h * 0.3, h * 0.25), Color.WHITE, 2.0)
		ci.draw_line(c + Vector2(0, -h * 0.05), c + Vector2(0, h * 0.55), Color.WHITE, 2.0)

## Faccia di dado con i puntini.
static func disegna_dado(ci: CanvasItem, r: Rect2, n: int, col := Color.WHITE, punto := INCHIOSTRO) -> void:
	var sb := stile(col, INCHIOSTRO, 2, int(r.size.x * 0.18))
	ci.draw_style_box(sb, r)
	var c := r.get_center()
	var d := r.size.x * 0.26
	var rp := r.size.x * 0.09
	var pos := {1: [Vector2.ZERO], 2: [Vector2(-1, -1), Vector2(1, 1)], 3: [Vector2(-1, -1), Vector2.ZERO, Vector2(1, 1)],
		4: [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)], 5: [Vector2(-1, -1), Vector2(1, -1), Vector2.ZERO, Vector2(-1, 1), Vector2(1, 1)],
		6: [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 0), Vector2(1, 0), Vector2(-1, 1), Vector2(1, 1)],
		7: [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 0), Vector2(1, 0), Vector2(-1, 1), Vector2(1, 1), Vector2.ZERO]}
	if n == 7:
		d = r.size.x * 0.28
		rp = r.size.x * 0.075
	for v in pos.get(clampi(n, 0, 7), []):
		ci.draw_circle(c + v * d, rp, punto)

## Creeple 2D (sagoma della forma) del colore del giocatore. pericolo: sdraiato.
static func disegna_creeple(ci: CanvasItem, c: Vector2, alt: float, forma: String, colg: String, pericolo := false, base := Transform2D.IDENTITY, bordo_col := Color(0, 0, 0, 0.9)) -> void:
	var t := img("pedine/%s.webp" % forma)
	var tb := img("pedine/%s_bordo.webp" % forma)
	if t == null:
		return
	var asp := float(t.get_width()) / float(t.get_height())
	var dim := Vector2(alt * asp, alt)
	var col: Color = GIOCATORE[colg]
	if pericolo:
		ci.draw_set_transform_matrix(base * Transform2D(PI / 2.0, c))
		ci.draw_texture_rect(tb, Rect2(-dim / 2, dim), false, bordo_col)
		ci.draw_texture_rect(t, Rect2(-dim / 2, dim), false, col.lerp(Color(0.6, 0.6, 0.6), 0.35))
		ci.draw_set_transform_matrix(base)
	else:
		ci.draw_texture_rect(tb, Rect2(c - dim / 2, dim), false, bordo_col if colg != "B" else Color(0.85, 0.82, 0.75))
		ci.draw_texture_rect(t, Rect2(c - dim / 2, dim), false, col)

## Mezza faccina dell'emozione (testa o coda) disegnata.
static func disegna_emozione(ci: CanvasItem, c: Vector2, r: float, col: String, testa: bool) -> void:
	var cc: Color = ORGANO[col]
	ci.draw_circle(c, r, cc)
	ci.draw_arc(c, r, 0, TAU, 24, Color(0, 0, 0, 0.6), 1.5)
	var dx := -1.0 if testa else 1.0
	ci.draw_circle(c + Vector2(dx * r * 0.35, -r * 0.2), r * 0.16, Color.WHITE)
	ci.draw_line(c + Vector2(dx * r * 0.55, r * 0.3), c + Vector2(dx * r * 0.05, r * 0.3), Color.WHITE, maxf(1.5, r * 0.15))

static func esadecimale(c: Color) -> String:
	return "#" + c.to_html(false)
