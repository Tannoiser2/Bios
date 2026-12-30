class_name Mappa
extends Control
## Il supercontinente: esagoni con la grafica dei cratoni, creeple, evidenziazioni delle scelte.
## Si sposta trascinando, si ingrandisce con la rotella o pizzicando, si ruota con due dita
## (nel verso delle dita) o con il tasto destro; staccando le dita la mappa resta ferma dov'è.

signal tocca_esagono(i: int, alto: bool)
signal tocca_clima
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
# animazioni: i cratoni scivolano nella nuova posizione, i creeple viaggiano da dove erano
const DUR_CRATONE := 0.9
const DUR_CREEPLE := 0.55
var _anim_cr := {}             # cratone -> {da: Vector2, t: secondi passati}
var _anim_tok := {}            # chiave del gettone -> {da: Vector2, t, nasce: bool}
var _foto_cr := {}             # cratone -> centro disegnato allo stato precedente
var _foto_tok := []            # gettoni dello stato precedente
var _ultima_foto := false

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	clip_contents = true
	resized.connect(func(): if _auto: adatta())

func imposta(mm: Motore) -> void:
	var prima := m == null
	m = mm
	if prima or not _ultima_foto:
		_anim_cr = {}
		_anim_tok = {}
	else:
		_confronta()
	_foto()
	if prima:
		adatta()
	elif _auto and m.ach():
		# la vista segue dolcemente i continenti che si spostano
		var z0 := zoom
		var o0 := off
		var salva := _anim_cr
		_anim_cr = {}
		adatta()
		_anim_cr = salva
		if z0 != zoom or o0 != off:
			_cam = {"z0": z0, "o0": o0, "z1": zoom, "o1": off, "t": 0.0}
			zoom = z0
			off = o0
			set_process(true)
	queue_redraw()

var _cam := {}

## Centri dei cratoni e posizioni dei creeple ora, senza le animazioni in corso.
func _foto() -> void:
	var salva_cr := _anim_cr
	var salva_tok := _anim_tok
	_anim_cr = {}
	_anim_tok = {}
	_foto_cr = _centri_cratoni()
	_foto_tok = _gettoni()
	_anim_cr = salva_cr
	_anim_tok = salva_tok
	_ultima_foto = true

## Si dimentica dello stato precedente (per esempio quando si carica un'altra partita).
func azzera_animazioni() -> void:
	_ultima_foto = false
	_cuc_valida = false
	_cuc_chiave = ""
	_anim_cr = {}
	_anim_tok = {}

func _centri_cratoni() -> Dictionary:
	var d := {}
	if m == null:
		return d
	for i in m.s.esagoni.size():
		var e: Dictionary = m.s.esagoni[i]
		if not e.has("off") and int(e.k) == 3:
			d[str(e.cr)] = centro_esagono(i)
	return d

func _confronta() -> void:
	var salva_cr := _anim_cr
	var salva_tok := _anim_tok
	_anim_cr = {}
	_anim_tok = {}
	var nuovi_cr := _centri_cratoni()
	var nuovi_tok := _gettoni()
	_anim_cr = salva_cr
	_anim_tok = salva_tok
	var largo := _limiti().size.x
	for cr in nuovi_cr:
		if _foto_cr.has(cr):
			var da: Vector2 = _foto_cr[cr] - nuovi_cr[cr]
			# il globo gira: se il cratone ha passato la cucitura, va per la via più corta
			if da.x > largo / 2.0:
				da.x -= largo
			elif da.x < -largo / 2.0:
				da.x += largo
			if da.length() > 4.0:
				var passi := da.length() / (R * sqrt(3.0))
				_anim_cr[cr] = {"da": da + _resto_cr(cr), "t": 0.0, "dur": clampf(0.7 + passi * 0.09, 0.7, 1.8)}
	# creeple: chi è rimasto nello stesso posto non si muove; gli altri viaggiano dal posto lasciato libero
	var vecchi := _foto_tok.duplicate()
	var liberi := []
	for t in nuovi_tok:
		var j := -1
		for k in vecchi.size():
			var v: Dictionary = vecchi[k]
			if v.chiave_tipo == t.chiave_tipo and int(v.e) == int(t.e) and v.ruolo == t.ruolo:
				j = k
				break
		if j >= 0:
			vecchi.remove_at(j)
		else:
			liberi.append(t)
	for t in liberi:
		var best := -1
		var bd := 1e18
		for k in vecchi.size():
			var v: Dictionary = vecchi[k]
			if v.chiave_tipo == t.chiave_tipo:
				var dd: float = v.p.distance_squared_to(t.p)
				if dd < bd:
					bd = dd
					best = k
		if best >= 0:
			_anim_tok[t.chiave] = {"da": vecchi[best].p - t.p, "t": 0.0, "nasce": false}
			vecchi.remove_at(best)
		else:
			# nuovo nato: parte dal creeple più vicino della stessa specie, se c'è
			var orig := Vector2.INF
			var bd2 := 1e18
			for v in _foto_tok:
				if int(v.g) == int(t.g) and v.f == t.f:
					var d2: float = v.p.distance_squared_to(t.p)
					if d2 < bd2:
						bd2 = d2
						orig = v.p
			_anim_tok[t.chiave] = {"da": (orig - t.p) if orig != Vector2.INF else Vector2.ZERO, "t": 0.0, "nasce": true}
	set_process(true)

func _resto_cr(cr: String) -> Vector2:
	# se il cratone si stava già muovendo, parte da dove si trova adesso
	if not _anim_cr.has(cr):
		return Vector2.ZERO
	var a: Dictionary = _anim_cr[cr]
	return a.da * (1.0 - _facile(a.t / float(a.get("dur", DUR_CRATONE))))

static func _facile(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return 1.0 - pow(1.0 - x, 3.0)

func _process(dt: float) -> void:
	var vivo := false
	if not _cam.is_empty():
		_cam.t += dt
		var x := _facile(_cam.t / DUR_CRATONE)
		zoom = lerpf(_cam.z0, _cam.z1, x)
		off = _cam.o0.lerp(_cam.o1, x)
		if _cam.t >= DUR_CRATONE:
			_cam = {}
		else:
			vivo = true
	for cr in _anim_cr.keys():
		_anim_cr[cr].t += dt
		if _anim_cr[cr].t >= float(_anim_cr[cr].get("dur", DUR_CRATONE)):
			_anim_cr.erase(cr)
		else:
			vivo = true
	for k in _anim_tok.keys():
		_anim_tok[k].t += dt
		if _anim_tok[k].t >= DUR_CREEPLE:
			_anim_tok.erase(k)
		else:
			vivo = true
	queue_redraw()
	if not vivo:
		set_process(false)

func _sposta_cr(cr: String) -> Vector2:
	if not _anim_cr.has(cr):
		return Vector2.ZERO
	var a: Dictionary = _anim_cr[cr]
	return a.da * (1.0 - _facile(a.t / float(a.get("dur", DUR_CRATONE))))

## Tutti i creeple con la posizione in cui vanno disegnati.
func _gettoni() -> Array:
	var out := []
	if m == null:
		return out
	var s: Dictionary = m.s
	var conta := {}
	for i in s.esagoni.size():
		var e: Dictionary = s.esagoni[i]
		if e.get("cop", false):
			continue
		var c := centro_esagono(i)
		var sc := 0.55 if e.has("off") else 1.0
		var gruppi := []
		if m.pianeta():
			gruppi = [["C", c + Vector2(0, -R * 0.48 * sc), sc * 0.8], ["E", c + Vector2(0, R * 0.04 * sc), sc * 0.8], ["P", c + Vector2(0, R * 0.52 * sc), sc * 0.8]]
		else:
			gruppi = [["C", c + Vector2(0, -R * 0.40 * sc), sc], ["E", c + Vector2(0, R * 0.36 * sc), sc]]
		for gr in gruppi:
			var lista: Array = e.get(gr[0], [])
			var n := lista.size()
			var alt: float = R * 0.42 * gr[2]
			var passo := alt * 1.25
			var x0 := -passo * (n - 1) / 2.0
			for k in n:
				var cr: Dictionary = lista[k]
				var p: Vector2 = gr[1] + Vector2(x0 + passo * k, 0)
				if n > 2:
					p = gr[1] + Vector2(x0 * 0.7 + passo * 0.7 * k, 0)
				var tipo := "%d|%s" % [int(cr.g), str(cr.f)]
				var base := "%s|%d|%s" % [tipo, i, gr[0]]
				var nn: int = conta.get(base, 0)
				conta[base] = nn + 1
				out.append({"g": int(cr.g), "f": str(cr.f), "e": i, "ruolo": gr[0], "p": p, "alt": alt, "cr": cr,
					"chiave_tipo": tipo, "chiave": "%s|%d" % [base, nn]})
	return out

func centro_esagono(i: int) -> Vector2:
	var e: Dictionary = m.s.esagoni[i]
	var q := float(e.q)
	var r := float(e.r)
	var x := q + r / 2.0
	if m.ach():
		# globo cilindrico: si taglia nel tratto di oceano più largo, così ogni continente resta intero
		x = fposmod(x - _cucitura(), float(m.circ()))
		if e.has("off"):
			# la piattaforma al largo resta accanto al suo cratone anche se cade oltre la cucitura
			var xc := _x_cratone(str(e.cr))
			var c := float(m.circ())
			if x - xc > c / 2.0:
				x -= c
			elif xc - x > c / 2.0:
				x += c
		# gli oceani larghi si disegnano stretti, così i continenti stanno vicini sul tavolo
		x += float(_spostamenti().get(str(e.cr), 0.0))
		if not _anim_cr.is_empty():
			return Vector2(R * sqrt(3.0) * x, R * 1.5 * r) + _sposta_cr(str(e.cr))
	return Vector2(R * sqrt(3.0) * x, R * 1.5 * r)

func _x_cratone(cr: String) -> float:
	for e in m.s.esagoni:
		if not e.has("off") and str(e.cr) == cr and int(e.k) == 3:
			return fposmod(float(e.q) + float(e.r) / 2.0 - _cucitura(), float(m.circ()))
	return 0.0

const OCEANO_MAX := 2.8   # larghezza massima disegnata di un oceano fra due continenti (in esagoni)
var _sp_chiave := ""
var _sp := {}
## Di quanto spostare a sinistra ogni cratone perché gli oceani disegnati non superino OCEANO_MAX.
## Riguarda solo il disegno: le distanze del motore (deriva, zattere) restano quelle vere.
func _spostamenti() -> Dictionary:
	var cuc := _cucitura()
	# estensione di ogni cratone sulla striscia del globo
	var cr_x := {}
	var k := ""
	for e in m.s.esagoni:
		if e.has("off"):
			continue
		var x := fposmod(float(e.q) + float(e.r) / 2.0 - cuc, float(m.circ()))
		var cr := str(e.cr)
		if not cr_x.has(cr):
			cr_x[cr] = [x, x]
		cr_x[cr][0] = minf(cr_x[cr][0], x)
		cr_x[cr][1] = maxf(cr_x[cr][1], x)
		k += "%d;" % int(x * 2)
	if k == _sp_chiave:
		return _sp
	_sp_chiave = k
	_sp = {}
	# i cratoni che si toccano o si sovrappongono in longitudine formano un gruppo che resta unito
	var ord := cr_x.keys()
	ord.sort_custom(func(a, b): return cr_x[a][0] < cr_x[b][0])
	# anche l'oceano prima del primo continente si toglie: la posizione disegnata non dipende dalla cucitura
	var tolto := (float(cr_x[ord[0]][0]) - 1.0) if not ord.is_empty() else 0.0
	var fine_prec := -1e9
	for cr in ord:
		var gap: float = cr_x[cr][0] - fine_prec
		if fine_prec > -1e8 and gap > OCEANO_MAX:
			tolto += gap - OCEANO_MAX
		fine_prec = maxf(fine_prec, cr_x[cr][1])
		_sp[cr] = -tolto
	return _sp

func _continente(cr: String) -> int:
	var cs: Array = m.s.get("continenti", [])
	for i in cs.size():
		if cs[i].has(cr):
			return i
	return 100 + cr.hash() % 1000

var _cuc_chiave := ""
var _cuc := 0.0
var _cuc_valida := false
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
	# la cucitura resta dov'era finché passa in mezzo all'oceano: così la mappa non salta a ogni collisione
	if _cuc_valida:
		var ok := true
		var c := float(m.circ())
		for x in xs:
			var rel := fposmod(float(x) - _cuc, c)
			if rel < 0.75 or rel > c - 0.75:
				ok = false
				break
		if ok:
			return _cuc
	_cuc_valida = true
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
		if _con_serbatoio():
			xa -= _rett_serbatoio_w() + R * 0.6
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
		if _con_serbatoio():
			_serbatoio()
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
	# creeple (con le animazioni di spostamento e di nascita)
	var xf := _xf_vera()
	for t in _gettoni():
		var p: Vector2 = t.p
		var alt: float = t.alt
		var cr: Dictionary = t.cr
		if _anim_tok.has(t.chiave):
			var a: Dictionary = _anim_tok[t.chiave]
			var x := _facile(a.t / DUR_CREEPLE)
			p += a.da * (1.0 - x)
			if a.nasce and a.da == Vector2.ZERO:
				alt *= maxf(0.05, x)
			elif a.da.length() > 1.0:
				# un piccolo salto lungo il viaggio
				p.y -= sin(x * PI) * R * 0.35
		var col: String = s.giocatori[int(cr.g)].col
		UI.disegna_creeple(self, p, alt * (0.8 if cr.p else 1.0), cr.f, col, cr.p, xf)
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

# ---------------------------------------------------------------- serbatoio sul tavolo
const POS_OX := [[178, 1817], [250, 1729], [178, 1638], [250, 1547], [178, 1456], [250, 1365], [178, 1274], [105, 1182], [178, 1092], [105, 1001], [178, 910], [105, 820], [178, 728], [105, 637], [178, 546], [105, 452], [178, 362], [105, 270]]
const POS_NUB := [1800, 1664, 1528, 1390, 1253, 1117, 980, 843, 707, 570, 433, 297]
const POS_ATM := [1800, 1673, 1546, 1420, 1293, 1166, 1040, 913, 786, 659, 531, 404, 277]

func _con_serbatoio() -> bool:
	return m.ach() and not m.pianeta() and m.s.has("ris")

func _rett_serbatoio_w() -> float:
	return R * 1.5 * 8.5 * 938.0 / 1945.0

## Il tabellone del serbatoio, alla sinistra delle latitudini come sul tavolo vero.
func rett_serbatoio() -> Rect2:
	var h := R * 1.5 * 8.5
	var w := _rett_serbatoio_w()
	var lim := _limiti()
	return Rect2(lim.position.x, R * 1.5 * -0.75, w, h)

func _serbatoio() -> void:
	var r := rett_serbatoio()
	var tex := UI.img("serbatoio.webp")
	draw_rect(r.grow(R * 0.08), Color(0, 0, 0, 0.45))
	if tex:
		draw_texture_rect(tex, r, false)
	var sc := r.size.x / 938.0
	var ris: Dictionary = m.s.ris
	for k in mini(int(ris.ox), POS_OX.size()):
		_disco_serb(r.position + Vector2(POS_OX[k][0], POS_OX[k][1]) * sc, sc, Color(0.30, 0.72, 0.30))
	for k in mini(int(ris.nub), POS_NUB.size()):
		_disco_serb(r.position + Vector2(440, POS_NUB[k]) * sc, sc, Color(0.96, 0.96, 0.96))
	for k in mini(int(ris.atmK) + int(ris.atmW), POS_ATM.size()):
		_disco_serb(r.position + Vector2(725, POS_ATM[k]) * sc, sc, Color(0.1, 0.1, 0.1) if k < int(ris.atmK) else Color(0.96, 0.96, 0.96))

func _disco_serb(p: Vector2, sc: float, col: Color) -> void:
	var rr := 40.0 * sc
	draw_circle(p + Vector2(2, 3) * sc * 2, rr, Color(0, 0, 0, 0.4))
	draw_circle(p, rr, col)
	draw_arc(p, rr, 0, TAU, 24, Color(0, 0, 0, 0.7), maxf(2.0, 4.0 * sc))

func _su_serbatoio(p: Vector2) -> bool:
	return _con_serbatoio() and rett_serbatoio().has_point(mondo_da_schermo(p))

## Fasce delle latitudini (gioco Achterbahn): colore dell'umidità, numero e venti ai due lati.
func _latitudini() -> void:
	var u: String = Motore.DATI.riserve.strisce[m.striscia()].u
	if m.pianeta():
		u = "GGGGGGGG"
	var lim := _limiti()
	var x0 := lim.position.x
	if _con_serbatoio():
		x0 += _rett_serbatoio_w() + R * 0.6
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
				elif _su_serbatoio(ev.position):
					tocca_clima.emit()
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
					elif _su_serbatoio(ev.position):
						tocca_clima.emit()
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
			_cam = {}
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
	_cam = {}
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
	_cam = {}
	queue_redraw()
