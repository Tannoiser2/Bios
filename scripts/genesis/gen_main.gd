class_name GenMain
extends Control
## Bios: Genesis dentro l'app: preparazione dei posti, partita (sullo schermo, contro l'IA o tutti IA),
## regolamento a pagine, fine partita con il tabellone da rivedere, LOG per l'IA e passaggio alla campagna.

const D = preload("res://scripts/genesis/gen_dati.gd")
const NOMI_IA := {"R": "Proteina", "Y": "Membrana", "G": "Pigmento", "B": "Replicatore"}

signal esci
signal campagna(risultato: Array)

var rete: Rete
var tav: GenTavolo
var m: GenMotore
var strato: Control
var schermata := ""
var scelte := {"posti": [], "corta": false, "macro": false}
var in_campagna := false
var registro := []
var _attesa := 0.0
var _pagina_regole := 0
var tutorial := false
var solo_regole := false
var _pagina_intro := 0

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	tav = GenTavolo.new()
	add_child(tav)
	tav.visible = false
	tav.scelta.connect(_scelta)
	tav.menu.connect(_menu_partita)
	tav.regole.connect(func(): regole())
	strato = Control.new()
	strato.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	strato.mouse_filter = MOUSE_FILTER_IGNORE
	strato.z_index = 100
	add_child(strato)
	var t := rete.carica("genesis_scelte") if rete else ""
	var j = JSON.parse_string(t) if t != "" else null
	if j is Dictionary:
		scelte.merge(j, true)
	if scelte.posti.size() != 4:
		scelte.posti = [{"col": "R", "tipo": "umano", "nome": ""}, {"col": "Y", "tipo": "ia2", "nome": ""}, {"col": "G", "tipo": "ia2", "nome": ""}, {"col": "B", "tipo": "ia2", "nome": ""}]
	resized.connect(_ridisegna)

func _dim() -> Vector2:
	return get_viewport_rect().size

func _ridisegna() -> void:
	match schermata:
		"prepara": prepara()
		"fine": _fine()
		"regole": pass
		"intro": tutorial_intro(_pagina_intro)

func _pagina() -> Control:
	UI.svuota(strato)
	tav.visible = false
	var c := Control.new()
	c.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	strato.add_child(c)
	var s := UI.quadro(UI.img("genesis/sfondo.webp"), _dim(), true)
	s.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	c.add_child(s)
	return c

# ================================================================ preparazione
func prepara() -> void:
	schermata = "prepara"
	var c := _pagina()
	var W := _dim().x
	var H := _dim().y
	var pw := minf(W - 40, 1500)
	var ph := minf(H - 40, 900)
	var px := (W - pw) / 2
	var py := (H - ph) / 2
	UI.metti(c, UI.pannello(UI.CARTA, Color.TRANSPARENT, 0, 18, true), Rect2(px, py, pw, ph))
	var cw := minf(ph * 0.34, pw * 0.2)
	UI.metti(c, UI.quadro(UI.img("genesis/copertina.webp"), Vector2(cw, cw)), Rect2(px + 24, py + 20, cw, cw))
	var tx := px + 44 + cw
	UI.metti(c, UI.titolo("BIOS: GENESIS" if not in_campagna else "CAMPAGNA · 1. BIOS: GENESIS", 34 if pw > 1200 else 26), Rect2(tx, py + 24, pw - cw - 70, 44))
	var intro := "L'origine della vita, da 4,5 a 0,5 miliardi di anni fa. Ognuno è una proprietà della vita (rosso metabolismo, giallo specificità, verde entropia, blu ereditarietà): crea la vita autocatalitica sui rifugi, poi i batteri darwiniani, le mutazioni, i parassiti e infine i macroorganismi. Da 2 a 4 posti, anche tutti IA (tu guardi)."
	if in_campagna:
		intro += " Alla fine i macroorganismi passano a Bios: Megafauna."
	UI.metti(c, UI.testo(intro, 19 if pw > 1200 else 16, UI.GRIGIO), Rect2(tx, py + 72, pw - cw - 70, cw - 56))
	var y := py + 40 + cw
	var colw := (pw - 48) / 4.0
	var basso := py + ph - 96
	var tipi := [["umano", "Umano"], ["ia1", "IA facile"], ["ia2", "IA normale"], ["ia3", "IA esperta"], ["nessuno", "Nessuno"]]
	for i in 4:
		var x := px + 24 + i * colw
		var pp: Dictionary = scelte.posti[i]
		var att: bool = pp.tipo != "nessuno"
		var colp: Color = GenTavolo.COL[pp.col]
		UI.metti(c, UI.pannello(colp if att else Color(0.8, 0.78, 0.74), Color(0, 0, 0, 0.3), 2, 14, false), Rect2(x, y, colw - 12, basso - y))
		var tc: Color = GenTavolo.TESTO_SU[pp.col] if att else UI.INCHIOSTRO
		var iw := colw - 40
		UI.metti(c, UI.titolo(("%s · %s" % [D.NOME_COLORE[pp.col], D.PROPRIETA[pp.col]]).to_upper(), 17 if colw > 300 else 14, tc), Rect2(x + 14, y + 12, iw, 26))
		var yy := y + 44
		var bh := clampf((basso - yy - 60) / 5.0 - 4, 30, 42)
		if att:
			var nome := LineEdit.new()
			nome.text = str(pp.get("nome", ""))
			nome.placeholder_text = NOMI_IA[pp.col] if pp.tipo != "umano" else D.NOME_COLORE[pp.col]
			nome.add_theme_font_override("font", UI.font_cond_b)
			nome.add_theme_font_size_override("font_size", 20)
			nome.max_length = 16
			nome.add_theme_color_override("font_color", UI.INCHIOSTRO)
			nome.add_theme_color_override("font_placeholder_color", Color(0.45, 0.43, 0.40))
			var ii0: int = i
			nome.text_changed.connect(func(t: String): scelte.posti[ii0].nome = t.strip_edges())
			UI.metti(c, nome, Rect2(x + 14, yy, iw, 40))
		yy += 48
		for tp in tipi:
			var ii: int = i
			var tt: String = tp[0]
			UI.metti(c, UI.bottone(tp[1], func(): scelte.posti[ii].tipo = tt; prepara(), 19, UI.OCRA if pp.tipo == tp[0] else UI.CARTA), Rect2(x + 14, yy, iw, bh))
			yy += bh + 4
	var by := py + ph - 80
	var n_att := _attivi().size()
	UI.metti(c, UI.bottone("Indietro", func(): esci.emit(), 24), Rect2(px + 24, by, 200, 58))
	var ow := minf(260, (pw - 24 - 200 - 300 - 60) / 2.0)
	var ox := px + 244
	UI.metti(c, UI.bottone("Partita corta", func(): scelte.corta = not scelte.corta; prepara(), 18, UI.OCRA if scelte.corta else UI.CARTA2), Rect2(ox, by + 5, ow, 48))
	UI.metti(c, UI.bottone("Variante macro (più facile)", func(): scelte.macro = not scelte.macro; prepara(), 18, UI.OCRA if scelte.macro else UI.CARTA2), Rect2(ox + ow + 10, by + 5, ow, 48))
	var via := UI.bottone("Inizia", _nuova, 28, UI.LIME if n_att >= 2 else UI.CARTA2)
	via.disabled = n_att < 2
	UI.metti(c, via, Rect2(px + pw - 324, by, 300, 58))
	if n_att < 2:
		UI.metti(c, UI.testo("Servono almeno 2 posti occupati.", 20, UI.ROSSO, UI.font_cond_b, false), Rect2(px + pw - 324, by - 34, 300, 30))

# ================================================================ tutorial
func tutorial_intro(pag := 0) -> void:
	schermata = "intro"
	_pagina_intro = clampi(pag, 0, GenGuida.INTRO.size() - 1)
	var c := _pagina()
	var W := _dim().x
	var H := _dim().y
	var pw := minf(W - 40, 1200)
	var ph := minf(H - 40, 820)
	var px := (W - pw) / 2
	var py := (H - ph) / 2
	UI.metti(c, UI.pannello(UI.CARTA, Color.TRANSPARENT, 0, 18, true), Rect2(px, py, pw, ph))
	var cw := minf(ph * 0.3, pw * 0.2)
	UI.metti(c, UI.quadro(UI.img("genesis/copertina.webp"), Vector2(cw, cw)), Rect2(px + 24, py + 24, cw, cw))
	var p: Array = GenGuida.INTRO[_pagina_intro]
	var tx := px + 48 + cw
	UI.metti(c, UI.titolo(("Tutorial · %s" % p[0]).to_upper(), 30 if pw > 1000 else 22), Rect2(tx, py + 30, pw - cw - 80, 44))
	var fs := 23 if pw > 1000 and ph > 700 else 18
	while fs > 13 and UI.font_txt.get_multiline_string_size(p[1], HORIZONTAL_ALIGNMENT_LEFT, pw - cw - 80, fs).y > ph - 200:
		fs -= 1
	UI.metti(c, UI.testo(p[1], fs), Rect2(tx, py + 90, pw - cw - 80, ph - 190))
	var by := py + ph - 82
	UI.metti(c, UI.bottone("Menu", func(): esci.emit(), 22, UI.CARTA2), Rect2(px + 24, by, 180, 58))
	UI.metti(c, UI.testo("Pagina %d di %d" % [_pagina_intro + 1, GenGuida.INTRO.size()], 20, UI.GRIGIO, UI.font_cond_b, false), Rect2(px + pw / 2 - 80, by + 16, 200, 30))
	if _pagina_intro > 0:
		UI.metti(c, UI.bottone("Indietro", func(): tutorial_intro(_pagina_intro - 1), 22), Rect2(px + pw - 450, by, 200, 58))
	if _pagina_intro < GenGuida.INTRO.size() - 1:
		UI.metti(c, UI.bottone("Avanti", func(): tutorial_intro(_pagina_intro + 1), 22, UI.LIME), Rect2(px + pw - 230, by, 200, 58))
	else:
		UI.metti(c, UI.bottone("Inizia", _avvia_tutorial, 24, UI.LIME), Rect2(px + pw - 230, by, 200, 58))

func _avvia_tutorial() -> void:
	tutorial = true
	in_campagna = false
	var gg := [{"col": "R", "nome": "Tu", "ia": false, "liv": 2}, {"col": "Y", "nome": NOMI_IA["Y"], "ia": true, "liv": 1}, {"col": "G", "nome": NOMI_IA["G"], "ia": true, "liv": 1}]
	m = GenMotore.new()
	m.nuova({"giocatori": gg, "seme": 2026, "corta": false, "macro": true, "campagna": false})
	registro = []
	tav.guida = true
	tav.fasi_viste = {}
	_entra()

func _attivi() -> Array:
	var a := []
	for i in 4:
		if scelte.posti[i].tipo != "nessuno":
			a.append(i)
	return a

func _nuova() -> void:
	if rete:
		rete.salva("genesis_scelte", JSON.stringify(scelte))
	var gg := []
	for i in _attivi():
		var pp: Dictionary = scelte.posti[i]
		var ia: bool = pp.tipo != "umano"
		var nome: String = str(pp.get("nome", ""))
		if nome == "":
			nome = NOMI_IA[pp.col] if ia else D.NOME_COLORE[pp.col]
		gg.append({"col": pp.col, "nome": nome, "ia": ia, "liv": int(str(pp.tipo).right(1)) if ia else 2})
	m = GenMotore.new()
	m.nuova({"giocatori": gg, "seme": randi(), "corta": scelte.corta, "macro": scelte.macro or in_campagna, "campagna": in_campagna})
	registro = []
	_entra()

func _entra() -> void:
	schermata = "gioco"
	UI.svuota(strato)
	tav.visible = true
	tav.locali = []
	for g in m.s.giocatori.size():
		if not m.s.giocatori[g].ia:
			tav.locali.append(g)
	tav.aggiorna(m)
	_salva()

func riprendi(j: String) -> bool:
	var d = JSON.parse_string(j)
	if not (d is Dictionary) or not d.has("s"):
		return false
	m = GenMotore.new()
	m.carica_stato(d.s)
	in_campagna = bool(d.get("campagna", false))
	registro = d.get("registro", [])
	if m.s.fine:
		_fine()
	else:
		_entra()
	return true

func _salva() -> void:
	if rete == null or m == null or tutorial:
		return
	rete.salva("bios_genesis", JSON.stringify({"s": m.salva_stato(), "campagna": in_campagna, "registro": registro}))

# ================================================================ partita
func _scelta(k: int) -> void:
	if m == null or schermata != "gioco":
		return
	var g := m.chi_sceglie()
	if g < 0 or not tav.locali.has(g):
		return
	_applica(g, k)

func _applica(g: int, k: int) -> void:
	var r: Dictionary = m.s.rich
	if not r.is_empty() and k >= 0 and k < (r.opz as Array).size():
		registro.append({"turno": int(m.s.turno), "g": g, "tipo": r.tipo, "scelta": r.opz[k].t, "n": (r.opz as Array).size()})
	m.scegli(k)
	tav.chiudi()
	tav.aggiorna(m)
	_salva()
	if m.s.fine:
		await get_tree().create_timer(1.5).timeout
		_fine()

func _process(d: float) -> void:
	if m == null or schermata != "gioco" or m.s.fine:
		return
	var g := m.chi_sceglie()
	if g < 0:
		return
	if m.s.giocatori[g].ia:
		_attesa += d
		var att := (0.5 if m.s.rich.tipo == "acquisti" else 0.35) * (2.6 if tutorial else 1.0)
		if _attesa >= att and not (tutorial and tav.strato.get_child_count() > 0):
			_attesa = 0.0
			_applica(g, GenIA.scegli(m, int(m.s.giocatori[g].liv)))

func _menu_partita() -> void:
	var f := tav._finestra(Vector2(620, 520))
	var r: Rect2 = f.get_meta("r")
	UI.metti(f, UI.titolo("MENU", 30), Rect2(24, 18, 400, 40))
	var y := 84.0
	var voci := [["Riprendi a giocare", func(): tav.chiudi()], ["Regolamento", func(): tav.chiudi(); regole()],
		["Schermo intero", func(): rete.schermo_intero(); tav.chiudi()], ["Scarica il LOG della partita", func(): _scarica_log()],
		["Torna al menu iniziale", func(): tav.chiudi(); schermata = ""; esci.emit()]]
	for v in voci:
		UI.metti(f, UI.bottone(v[0], v[1], 24), Rect2(24, y, r.size.x - 48, 62))
		y += 74

func _scarica_log() -> void:
	if rete == null or m == null:
		return
	var d := {"gioco": "Bios: Genesis", "giocatori": m.s.giocatori, "decisioni": registro, "storia": m.s.storia, "classifica": m.s.classifica, "diario": m.s.diario}
	rete.scarica("genesis_log_%d.json" % (Time.get_unix_time_from_system() as int), JSON.stringify(d, " "))

# ================================================================ fine partita
func _fine() -> void:
	schermata = "fine"
	if rete and not tutorial:
		rete.salva("bios_genesis", "")
	var c := _pagina()
	var W := _dim().x
	var H := _dim().y
	var pw := minf(W - 40, 1400)
	var ph := minf(H - 40, 860)
	var px := (W - pw) / 2
	var py := (H - ph) / 2
	UI.metti(c, UI.pannello(UI.CARTA, Color.TRANSPARENT, 0, 18, true), Rect2(px, py, pw, ph))
	var cl: Array = m.s.classifica
	var vin: Dictionary = m.s.giocatori[int(cl[0].g)]
	UI.metti(c, UI.titolo(("Vince %s" % vin.nome).to_upper(), 38, GenTavolo.COL[vin.col].darkened(0.2)), Rect2(px + 30, py + 24, pw - 60, 50))
	var perche := "Armageddon: la Terra è perduta (chi ha votato Medea perde metà dei punti)." if m.s.armageddon else "Gli eventi sono finiti: arriva l'esplosione del Cambriano."
	UI.metti(c, UI.testo(perche, 21, UI.GRIGIO), Rect2(px + 30, py + 80, pw - 60, 34))
	var cols := ["", "Cubetti", "Bionti", "Trofei", "Macro", "Totale"]
	var keys := ["", "cubi", "bionti", "trofei", "macro", "totale"]
	var cw := (pw - 60) / cols.size()
	var y := py + 130
	for i in cols.size():
		var l := UI.testo(cols[i], 22, UI.INCHIOSTRO, UI.font_cond_b, false)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UI.metti(c, l, Rect2(px + 30 + i * cw, y, cw, 30))
	y += 40
	for dd in cl:
		var p: Dictionary = m.s.giocatori[int(dd.g)]
		UI.metti(c, UI.pannello(GenTavolo.COL[p.col], Color(0, 0, 0, 0.3), 1, 10, false), Rect2(px + 30, y, pw - 60, 50))
		for i in cols.size():
			var t: String = p.nome + (" (Medea)" if p.medea else "") if i == 0 else str(int(dd.get(keys[i], 0)))
			var l2 := UI.testo(t, 24, GenTavolo.TESTO_SU[p.col], UI.font_cond_b, false)
			l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			UI.metti(c, l2, Rect2(px + 30 + i * cw, y + 10, cw, 32))
		y += 58
	# macroorganismi sopravvissuti
	var mac := []
	for id in m.s.org:
		var o: Dictionary = m.s.org[id]
		if o.tipo == "mac":
			mac.append("%s di %s (%s)" % [m.nome_org(o), m.nome(int(o.tab)), "terrestre" if o.mac.terr else "marino"])
	var tm := "Macroorganismi alla fine: " + (", ".join(mac) if not mac.is_empty() else "nessuno") + "."
	UI.metti(c, UI.testo(tm, 20, UI.INCHIOSTRO), Rect2(px + 30, y + 6, pw - 60, 56))
	# andamento dei punti turno per turno
	var gr_h := py + ph - 110 - (y + 66)
	if gr_h > 80:
		UI.metti(c, Disegno.new(_grafico), Rect2(px + 30, y + 66, pw - 60, gr_h))
	var by := py + ph - 86
	var voci := [["Menu", func(): esci.emit(), UI.CARTA], ["Rivedi il tabellone", _rivedi, UI.OCRA], ["Scarica il LOG per l'IA", _scarica_log, UI.LIME]]
	if in_campagna:
		voci.append(["Continua in Bios: Megafauna", func(): campagna.emit(m.risultato_campagna()), UI.LIME])
	var bw := (pw - 60 - (voci.size() - 1) * 16) / voci.size()
	for i in voci.size():
		UI.metti(c, UI.bottone(voci[i][0], voci[i][1], 21 if bw > 260 else 17, voci[i][2]), Rect2(px + 30 + i * (bw + 16), by, bw, 60))

func _grafico(ci: Control) -> void:
	var st: Array = m.s.storia
	var w := ci.size.x
	var h := ci.size.y
	ci.draw_rect(Rect2(0, 0, w, h), Color(1, 1, 1, 0.55))
	ci.draw_string(UI.font_cond_b, Vector2(8, 20), "Punti turno per turno", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, UI.INCHIOSTRO)
	if st.size() < 2:
		return
	var mx := 1
	for x in st:
		for v in x.punti:
			mx = maxi(mx, int(v))
	for g in m.s.giocatori.size():
		var pts := PackedVector2Array()
		for i in st.size():
			pts.append(Vector2(20 + (w - 40) * i / float(st.size() - 1), h - 14 - (h - 44) * int(st[i].punti[g]) / float(mx)))
		ci.draw_polyline(pts, GenTavolo.COL[m.col(g)], 4.0, true)

func _rivedi() -> void:
	schermata = "tabellone"
	UI.svuota(strato)
	tav.visible = true
	tav.locali = []
	tav.aggiorna(m)
	var b := UI.bottone("Torna ai risultati", func(): _fine(), 22, UI.LIME)
	var W := _dim().x
	var H := _dim().y
	UI.metti(strato, b, Rect2(20, H - 80, 280, 60))

# ================================================================ regolamento illustrato completo
func regole(_pag := 0) -> void:
	var torna_gioco := schermata == "gioco"
	schermata = "regole"
	var c := _pagina()
	var lib := Libro.apri(c, "res://assets/regole/genesis.txt", "Bios: Genesis", "genesis/copertina.webp")
	lib.chiudi.connect(func():
		if solo_regole:
			esci.emit()
		elif m != null and not m.s.fine and torna_gioco:
			_entra()
		elif m != null and m.s.fine:
			_fine()
		else:
			prepara())
