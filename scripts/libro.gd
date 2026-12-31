class_name Libro
extends Control
## Regolamento illustrato completo, letto da un file di testo con una marcatura semplice e impaginato
## da solo come un libro, a due colonne (una sola su schermi stretti), senza barre di scorrimento.
##   # Capitolo            -> nuovo capitolo (compare nell'indice, comincia una pagina nuova)
##   ## Sezione            -> titolo di sezione, il testo continua nella stessa pagina
##   [img percorso | didascalia]   -> illustrazione (percorso sotto assets/img/)
##   - voce                -> elenco puntato
##   > testo               -> riquadro (esempio, nota della versione digitale)
##   riga vuota            -> nuovo paragrafo

signal chiudi

var titolo_libro := ""
var copertina := ""
var capitoli := []        # [{t, pag}]
var pagine := []          # [{cap, el:[{k, x, col, y, h}]}]
var pag := -1             # -1 = indice
var _c: Control
var _blocchi := []        # [{k: "cap"|"h"|"p"|"v"|"e"|"i", x, cap, img?}]
var _dim := Vector2.ZERO
# stato della lettura
var _para := ""
var _tipo := "p"
var _cap := ""

static func apri(padre: Node, file: String, titolo: String, cop: String) -> Libro:
	var l := Libro.new()
	l.titolo_libro = titolo
	l.copertina = cop
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	padre.add_child(l)
	l._leggi(file)
	l.mostra()
	return l

func _chiudi_para() -> void:
	if _para.strip_edges() != "":
		_blocchi.append({"k": _tipo, "x": _para.strip_edges(), "cap": _cap})
	_para = ""
	_tipo = "p"

func _leggi(file: String) -> void:
	var f := FileAccess.open(file, FileAccess.READ)
	if f == null:
		return
	for riga in f.get_as_text().split("\n"):
		var r := riga.strip_edges(false, true)
		if r.begins_with("## "):
			_chiudi_para()
			_blocchi.append({"k": "h", "x": r.substr(3).strip_edges(), "cap": _cap})
		elif r.begins_with("# "):
			_chiudi_para()
			_cap = r.substr(2).strip_edges()
			_blocchi.append({"k": "cap", "x": _cap, "cap": _cap})
		elif r.begins_with("[img ") and r.ends_with("]"):
			_chiudi_para()
			var p := r.substr(5, r.length() - 6).split("|")
			_blocchi.append({"k": "i", "x": p[1].strip_edges() if p.size() > 1 else "", "img": p[0].strip_edges(), "cap": _cap})
		elif r.strip_edges() == "":
			_chiudi_para()
		elif r.begins_with("- "):
			_chiudi_para()
			_blocchi.append({"k": "v", "x": r.substr(2).strip_edges(), "cap": _cap})
		elif r.begins_with("> "):
			if _tipo != "e":
				_chiudi_para()
				_tipo = "e"
			_para += ("\n" if _para != "" else "") + r.substr(2)
		else:
			if _tipo == "e":
				_chiudi_para()
			_para += (" " if _para != "" else "") + r.strip_edges()
	_chiudi_para()

func _fs() -> int:
	return int(clampf(minf(size.y * 0.021, size.x * 0.0135), 14, 26))

func _colonne() -> int:
	return 2 if size.x >= 1000 else 1

func _cw() -> float:
	var n := _colonne()
	return (size.x - 96 - (n - 1) * 44) / n

func _top() -> float:
	return 36.0 + _fs() * 2.9

func _area_h() -> float:
	return size.y - _top() - 110

## altezza di un blocco in una colonna larga w
func _alt(b: Dictionary, w: float, fs: int) -> float:
	var f: Font = UI.font_txt
	match str(b.k):
		"h":
			return UI.font_cond_b.get_multiline_string_size(str(b.x).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, w, int(fs * 1.15)).y + fs * 0.9
		"v":
			return f.get_multiline_string_size(str(b.x), HORIZONTAL_ALIGNMENT_LEFT, w - 20, fs).y * 1.04 + fs * 0.3
		"e":
			return f.get_multiline_string_size(str(b.x), HORIZONTAL_ALIGNMENT_LEFT, w - 32, fs).y * 1.04 + 24 + fs * 0.6
		"i":
			var tex := UI.img(str(b.img))
			if tex == null:
				return 0.0
			var ts := tex.get_size()
			var ih := minf(w * ts.y / ts.x, _area_h() * 0.5)
			var cap := 0.0 if str(b.x) == "" else UI.font_cond.get_multiline_string_size(str(b.x), HORIZONTAL_ALIGNMENT_CENTER, w, int(fs * 0.82)).y + 6
			return ih + cap + fs * 0.8
		_:
			return f.get_multiline_string_size(str(b.x), HORIZONTAL_ALIGNMENT_LEFT, w, fs).y * 1.04 + fs * 0.6

## divide un paragrafo troppo lungo in due pezzi: quello che entra in h_max e il resto
func _taglia(b: Dictionary, w: float, fs: int, h_max: float) -> Array:
	var frasi: PackedStringArray = str(b.x).split(". ")
	var cur := ""
	for i in frasi.size():
		var fr := frasi[i] + ("." if i < frasi.size() - 1 else "")
		var prova := (cur + " " + fr).strip_edges()
		if _alt({"k": b.k, "x": prova}, w, fs) > h_max:
			if cur == "":
				return []
			var resto := " ".join(frasi.slice(i))
			var b1 := b.duplicate()
			b1.x = cur
			var b2 := b.duplicate()
			b2.x = resto
			return [b1, b2]
		cur = prova
	return [b]

func _impagina() -> void:
	pagine = []
	capitoli = []
	var fs := _fs()
	var cw := _cw()
	var ncol := _colonne()
	var area := _area_h()
	var pg := {}
	var col := 0
	var y := 0.0
	var coda := _blocchi.duplicate()
	var i := 0
	while i < coda.size():
		var b: Dictionary = coda[i]
		if b.k == "cap":
			pg = {"cap": b.x, "el": []}
			pagine.append(pg)
			capitoli.append({"t": b.x, "pag": pagine.size() - 1})
			col = 0
			y = 0.0
			i += 1
			continue
		if pg.is_empty():
			pg = {"cap": "", "el": []}
			pagine.append(pg)
		var h := _alt(b, cw, fs)
		# un titolo di sezione non resta da solo in fondo alla colonna
		var serve := h
		if b.k == "h" and i + 1 < coda.size():
			var nx: Dictionary = coda[i + 1]
			serve += _alt(nx, cw, fs) if nx.k == "i" else minf(_alt(nx, cw, fs), fs * 4.5)
		if y > 0 and y + serve > area:
			# prova a spezzare un paragrafo lungo
			if b.k in ["p", "v", "e"] and area - y > fs * 4:
				var pezzi := _taglia(b, cw, fs, area - y)
				if pezzi.size() == 2:
					coda[i] = pezzi[0]
					coda.insert(i + 1, pezzi[1])
					continue
			col += 1
			y = 0.0
			if col >= ncol:
				pg = {"cap": pg.cap, "el": [], "segue": true}
				pagine.append(pg)
				col = 0
			continue
		if h > area and b.k in ["p", "v", "e"]:
			var pezzi2 := _taglia(b, cw, fs, area)
			if pezzi2.size() == 2:
				coda[i] = pezzi2[0]
				coda.insert(i + 1, pezzi2[1])
				continue
		pg.el.append({"b": b, "col": col, "y": y, "h": h})
		y += h
		i += 1

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and _c != null and size != _dim:
		mostra()

func _unhandled_input(e: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if e is InputEventKey and e.pressed:
		if e.keycode in [KEY_RIGHT, KEY_PAGEDOWN, KEY_SPACE]:
			vai(pag + 1)
			accept_event()
		elif e.keycode in [KEY_LEFT, KEY_PAGEUP]:
			vai(pag - 1)
			accept_event()
		elif e.keycode == KEY_ESCAPE:
			if pag >= 0:
				vai(-1)
			else:
				chiudi.emit()
			accept_event()

func vai(p: int) -> void:
	pag = clampi(p, -1, pagine.size() - 1)
	mostra()

func mostra() -> void:
	if size.x < 10:
		size = get_viewport_rect().size
	if size != _dim or pagine.is_empty():
		# dopo un cambio di dimensioni resta sullo stesso capitolo
		var cap_prima := "" if pag < 0 or pag >= pagine.size() else str(pagine[pag].cap)
		_dim = size
		_impagina()
		if cap_prima != "":
			for c in capitoli:
				if c.t == cap_prima:
					pag = c.pag
					break
	if _c:
		_c.queue_free()
	_c = Control.new()
	_c.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_c)
	var W := size.x
	var H := size.y
	UI.metti(_c, UI.pannello(Color(0.08, 0.075, 0.065, 0.96), Color.TRANSPARENT, 0, 0, false), Rect2(0, 0, W, H))
	UI.metti(_c, UI.pannello(UI.CARTA, Color.TRANSPARENT, 0, 16, true), Rect2(16, 16, W - 32, H - 32))
	if pag < 0:
		_indice(W, H)
	else:
		_pagina(W, H)
	_barra(W, H)

func _indice(W: float, H: float) -> void:
	var cw := minf(H * 0.24, W * 0.16)
	if copertina != "":
		UI.metti(_c, UI.quadro(UI.img(copertina), Vector2(cw, cw)), Rect2(40, 40, cw, cw))
	UI.metti(_c, UI.titolo(("Regolamento · %s" % titolo_libro).to_upper(), int(clampf(H * 0.034, 22, 38))), Rect2(60 + cw, 44, W - cw - 120, 50))
	UI.metti(_c, UI.testo("Il regolamento completo e illustrato, capitolo per capitolo. Tocca un capitolo per aprirlo, poi sfoglia con «Avanti» e «Indietro» (o con le frecce della tastiera). %d pagine in tutto." % pagine.size(), int(clampf(H * 0.02, 15, 21)), UI.GRIGIO), Rect2(60 + cw, 100, W - cw - 120, 90))
	var n := capitoli.size()
	var col := 2 if n > 7 and W >= 800 else 1
	var y0 := maxf(60 + cw, 200)
	var righe := ceili(float(n) / col)
	var bh := minf((H - y0 - 110) / righe - 8, 64)
	var bw := (W - 100 - (col - 1) * 20) / col
	for i in n:
		var c := i / righe
		var r := i % righe
		var p: int = capitoli[i].pag
		var b := UI.bottone("%d. %s" % [i + 1, capitoli[i].t], func(): vai(p), int(clampf(bh * 0.38, 14, 22)))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.clip_text = true
		UI.metti(_c, b, Rect2(50 + c * (bw + 20), y0 + r * (bh + 8), bw, bh))

func _pagina(W: float, H: float) -> void:
	var pg: Dictionary = pagine[pag]
	var fs := _fs()
	var cw := _cw()
	var tit := str(pg.cap) + ("  (segue)" if pg.get("segue", false) else "")
	UI.metti(_c, UI.titolo(tit.to_upper(), int(fs * 1.4)), Rect2(48, 34, W - 100, fs * 2.0))
	var top := _top()
	# filetto sotto il titolo e fra le colonne
	UI.metti(_c, UI.pannello(UI.OCRA, Color.TRANSPARENT, 0, 0, false), Rect2(48, top - fs * 0.55, W - 96, 2))
	if _colonne() == 2:
		UI.metti(_c, UI.pannello(Color(0.62, 0.52, 0.30, 0.35), Color.TRANSPARENT, 0, 0, false), Rect2(48 + cw + 21, top, 1, _area_h()))
	for e in pg.el:
		var b: Dictionary = e.b
		var x := 48.0 + int(e.col) * (cw + 44)
		var y := top + float(e.y)
		var h := float(e.h)
		var t: String = str(b.x)
		match str(b.k):
			"h":
				var l := UI.testo(t.to_upper(), int(fs * 1.15), Color(0.45, 0.28, 0.10), UI.font_cond_b)
				UI.metti(_c, l, Rect2(x, y + fs * 0.25, cw, h))
			"v":
				UI.metti(_c, UI.testo("•", fs, UI.INCHIOSTRO), Rect2(x + 2, y, 16, fs * 1.4))
				UI.metti(_c, UI.testo(t, fs, UI.INCHIOSTRO, UI.font_txt), Rect2(x + 20, y, cw - 20, h))
			"e":
				var hh := h - fs * 0.6
				UI.metti(_c, UI.pannello(Color(0.88, 0.84, 0.72), Color(0.62, 0.52, 0.30), 2, 8, false), Rect2(x, y, cw, hh))
				UI.metti(_c, UI.testo(t, fs, UI.INCHIOSTRO, UI.font_txt), Rect2(x + 16, y + 12, cw - 32, hh - 20))
			"i":
				var tex := UI.img(str(b.img))
				if tex:
					var ts := tex.get_size()
					var ih := minf(cw * ts.y / ts.x, _area_h() * 0.5)
					var iw := ih * ts.x / ts.y
					UI.metti(_c, UI.quadro(tex, Vector2(iw, ih)), Rect2(x + (cw - iw) / 2, y, iw, ih))
					if t != "":
						var l2 := UI.testo(t, int(fs * 0.82), UI.GRIGIO, UI.font_cond, true)
						l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
						UI.metti(_c, l2, Rect2(x, y + ih + 4, cw, h - ih - 4))
			_:
				UI.metti(_c, UI.testo(t, fs, UI.INCHIOSTRO, UI.font_txt), Rect2(x, y, cw, h))

func _barra(W: float, H: float) -> void:
	var by := H - 92
	var bh := 56.0
	var bw := minf(160, (W - 120) / 5)
	UI.metti(_c, UI.bottone("Chiudi", func(): chiudi.emit(), 22, UI.CARTA2), Rect2(40, by, bw, bh))
	if pag >= 0:
		UI.metti(_c, UI.bottone("Indice", func(): vai(-1), 22), Rect2(50 + bw, by, bw, bh))
		var l := UI.testo("Pagina %d di %d" % [pag + 1, pagine.size()], 20, UI.GRIGIO, UI.font_cond_b, false)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UI.metti(_c, l, Rect2(W / 2 - 100, by + 14, 200, 30))
		if pag > 0:
			UI.metti(_c, UI.bottone("Indietro", func(): vai(pag - 1), 22), Rect2(W - 50 - 2 * bw - 10, by, bw, bh))
		if pag < pagine.size() - 1:
			UI.metti(_c, UI.bottone("Avanti", func(): vai(pag + 1), 22, UI.LIME), Rect2(W - 50 - bw, by, bw, bh))
	else:
		UI.metti(_c, UI.bottone("Comincia a leggere", func(): vai(0), 22, UI.LIME), Rect2(W - 330, by, 280, bh))
