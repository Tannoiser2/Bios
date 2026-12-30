class_name OriMain
extends Control
## Bios: Origins dentro l'app: preparazione dei posti, partita (contro l'IA o tutti IA), regolamento a pagine,
## fine partita con il tabellone da rivedere, LOG per l'IA e chiusura della campagna della trilogia.

const D = preload("res://scripts/origins/ori_dati.gd")
const NOMI_IA := {"B": "Lucy", "W": "Krapina", "O": "Altai", "G": "Flores"}

signal esci

var rete: Rete
var tav: OriTavolo
var m: OriMotore
var strato: Control
var schermata := ""
var scelte := {"posti": []}
var in_campagna := false
var campagna_dati := {}      # colore -> dati da Megafauna (forma, emozioni, ult, nome, punti_prec)
var registro := []
var _attesa := 0.0
var _pagina_regole := 0
var _rivedi_i := -1
var tutorial := false
var solo_regole := false
var _pagina_intro := 0
var tutorial_av := false

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	OriMotore.carica_mappa()
	tav = OriTavolo.new()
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
	var t := rete.carica("origins_scelte") if rete else ""
	var j = JSON.parse_string(t) if t != "" else null
	if j is Dictionary:
		scelte.merge(j, true)
	if scelte.posti.size() != 4:
		scelte.posti = [{"col": "B", "tipo": "umano", "nome": ""}, {"col": "W", "tipo": "ia2", "nome": ""}, {"col": "O", "tipo": "ia2", "nome": ""}, {"col": "G", "tipo": "nessuno", "nome": ""}]
	resized.connect(_ridisegna)

func _dim() -> Vector2:
	return get_viewport_rect().size

func _ridisegna() -> void:
	match schermata:
		"prepara": prepara()
		"fine": _fine()
		"regole": regole(_pagina_regole)
		"intro": tutorial_intro(_pagina_intro)

func _pagina() -> Control:
	UI.svuota(strato)
	tav.visible = false
	var c := Control.new()
	c.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	strato.add_child(c)
	var s := UI.quadro(UI.img("origins/sfondo.webp"), _dim(), true)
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
	UI.metti(c, UI.quadro(UI.img("origins/copertina.webp"), Vector2(cw, cw)), Rect2(px + 24, py + 20, cw, cw))
	var tx := px + 44 + cw
	UI.metti(c, UI.titolo("BIOS: ORIGINS" if not in_campagna else "CAMPAGNA · 3. BIOS: ORIGINS", 34 if pw > 1200 else 26), Rect2(tx, py + 24, pw - cw - 70, 44))
	var intro := "L'evoluzione della coscienza, da 100.000 anni fa a oggi. Ogni giocatore guida una specie umana (sapiens, neanderthal, denisova, hobbit): si diffonde sulla Terra, fonda città, sfida gli dei per conquistare le carte che diventano le fondazioni della sua civiltà, e cerca di vincere in cultura, politica o industria. Da 2 a 4 posti, anche tutti IA (tu guardi)."
	intro += " Gioco avanzato: le idee inventate restano nel tableau come invenzioni, con emissari, tradizione, scienza e pseudoscienza." if bool(scelte.get("avanzato", false)) else " Gioco base: le idee inventate danno solo l'Eureka."
	if in_campagna:
		intro += " In campagna ognuno porta da Megafauna la forma del suo creeple e le emozioni, che diventano vocabolario."
	UI.metti(c, UI.testo(intro, 19 if pw > 1200 else 16, UI.GRIGIO), Rect2(tx, py + 72, pw - cw - 70, cw - 56))
	var y := py + 40 + cw
	var colw := (pw - 48) / 4.0
	var basso := py + ph - 96
	var tipi := [["umano", "Umano"], ["ia1", "IA facile"], ["ia2", "IA normale"], ["ia3", "IA esperta"], ["nessuno", "Nessuno"]]
	for i in 4:
		var x := px + 24 + i * colw
		var pp: Dictionary = scelte.posti[i]
		var att: bool = pp.tipo != "nessuno"
		var colp: Color = UI.GIOCATORE[pp.col]
		UI.metti(c, UI.pannello(colp if att else Color(0.8, 0.78, 0.74), Color(0, 0, 0, 0.3), 2, 14, false), Rect2(x, y, colw - 12, basso - y))
		var tc: Color = UI.TESTO_SU[pp.col] if att else UI.INCHIOSTRO
		var iw := colw - 40
		UI.metti(c, UI.titolo(("%s · %s" % [D.SPECIE[pp.col], D.PARTENZA_NOME[pp.col]]).to_upper(), 17 if colw > 300 else 13, tc), Rect2(x + 14, y + 12, iw, 26))
		var yy := y + 44
		var bh := clampf((basso - yy - 60) / 5.0 - 4, 30, 42)
		if att:
			var nome := LineEdit.new()
			nome.text = str(pp.get("nome", ""))
			nome.placeholder_text = NOMI_IA[pp.col] if pp.tipo != "umano" else D.SPECIE[pp.col]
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
		if in_campagna and campagna_dati.has(pp.col):
			var cd: Dictionary = campagna_dati[pp.col]
			var tt2 := "Da Megafauna: %s, %d emozioni, %d punti ultimi" % [str(cd.get("forma_nome", "")), int(cd.get("emozioni", 0)), int(cd.get("ult", 0))]
			UI.metti(c, UI.testo(tt2, 15, tc, UI.font_cond_b, true), Rect2(x + 14, basso - 52, iw, 46))
	var by := py + ph - 80
	var n_att := _attivi().size()
	UI.metti(c, UI.bottone("Indietro", func(): esci.emit(), 24), Rect2(px + 24, by, 200, 58))
	UI.metti(c, UI.bottone("Regolamento", func(): regole(), 22, UI.CARTA2), Rect2(px + 244, by + 5, 220, 48))
	var avz := bool(scelte.get("avanzato", false))
	UI.metti(c, UI.bottone("Gioco avanzato" if avz else "Gioco base", func(): scelte.avanzato = not avz; prepara(), 22, UI.OCRA if avz else UI.CARTA), Rect2(px + 484, by + 5, 240, 48))
	var spa := "Invenzioni, emissari, esogamia, razzismo, scienza e pseudoscienza." if avz else "Le idee inventate danno solo l'Eureka."
	UI.metti(c, UI.testo(spa, 17, UI.GRIGIO, UI.font_cond_b, true), Rect2(px + 744, by + 2, maxf(120, pw - 744 - 344), 56))
	var via := UI.bottone("Inizia", _nuova, 28, UI.LIME if n_att >= 2 else UI.CARTA2)
	via.disabled = n_att < 2
	UI.metti(c, via, Rect2(px + pw - 324, by, 300, 58))
	if n_att < 2:
		UI.metti(c, UI.testo("Servono almeno 2 posti occupati.", 20, UI.ROSSO, UI.font_cond_b, false), Rect2(px + pw - 324, by - 34, 300, 30))

# ================================================================ tutorial
func tutorial_intro(pag := 0) -> void:
	schermata = "intro"
	var pagine: Array = OriGuida.INTRO.slice(0, 2) + (OriGuida.INTRO_AV if tutorial_av else []) + OriGuida.INTRO.slice(2)
	_pagina_intro = clampi(pag, 0, pagine.size() - 1)
	var c := _pagina()
	var W := _dim().x
	var H := _dim().y
	var pw := minf(W - 40, 1200)
	var ph := minf(H - 40, 820)
	var px := (W - pw) / 2
	var py := (H - ph) / 2
	UI.metti(c, UI.pannello(UI.CARTA, Color.TRANSPARENT, 0, 18, true), Rect2(px, py, pw, ph))
	var cw := minf(ph * 0.3, pw * 0.2)
	UI.metti(c, UI.quadro(UI.img("origins/copertina.webp"), Vector2(cw, cw)), Rect2(px + 24, py + 24, cw, cw))
	var p: Array = pagine[_pagina_intro]
	var tx := px + 48 + cw
	UI.metti(c, UI.titolo(("Tutorial · %s" % p[0]).to_upper(), 30 if pw > 1000 else 22), Rect2(tx, py + 30, pw - cw - 80, 44))
	var fs := 23 if pw > 1000 and ph > 700 else 18
	while fs > 13 and UI.font_txt.get_multiline_string_size(p[1], HORIZONTAL_ALIGNMENT_LEFT, pw - cw - 80, fs).y > ph - 200:
		fs -= 1
	UI.metti(c, UI.testo(p[1], fs), Rect2(tx, py + 90, pw - cw - 80, ph - 190))
	var by := py + ph - 82
	UI.metti(c, UI.bottone("Menu", func(): esci.emit(), 22, UI.CARTA2), Rect2(px + 24, by, 180, 58))
	UI.metti(c, UI.testo("Pagina %d di %d" % [_pagina_intro + 1, pagine.size()], 20, UI.GRIGIO, UI.font_cond_b, false), Rect2(px + pw / 2 - 80, by + 16, 200, 30))
	if _pagina_intro > 0:
		UI.metti(c, UI.bottone("Indietro", func(): tutorial_intro(_pagina_intro - 1), 22), Rect2(px + pw - 450, by, 200, 58))
	if _pagina_intro < pagine.size() - 1:
		UI.metti(c, UI.bottone("Avanti", func(): tutorial_intro(_pagina_intro + 1), 22, UI.LIME), Rect2(px + pw - 230, by, 200, 58))
	else:
		UI.metti(c, UI.bottone("Inizia", _avvia_tutorial, 24, UI.LIME), Rect2(px + pw - 230, by, 200, 58))

func _avvia_tutorial() -> void:
	tutorial = true
	in_campagna = false
	var gg := [{"col": "B", "nome": "Tu", "ia": false, "liv": 2}, {"col": "W", "nome": NOMI_IA["W"], "ia": true, "liv": 1}, {"col": "O", "nome": NOMI_IA["O"], "ia": true, "liv": 1}]
	m = OriMotore.new()
	m.nuova({"giocatori": gg, "seme": 2026, "campagna": false, "avanzato": tutorial_av})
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
		rete.salva("origins_scelte", JSON.stringify(scelte))
	var gg := []
	for i in _attivi():
		var pp: Dictionary = scelte.posti[i]
		var ia: bool = pp.tipo != "umano"
		var nome: String = str(pp.get("nome", ""))
		if nome == "":
			nome = NOMI_IA[pp.col] if ia else D.SPECIE[pp.col]
		var x := {"col": pp.col, "nome": nome, "ia": ia, "liv": int(str(pp.tipo).right(1)) if ia else 2}
		if in_campagna and campagna_dati.has(pp.col):
			x.megafauna = campagna_dati[pp.col]
		gg.append(x)
	m = OriMotore.new()
	m.nuova({"giocatori": gg, "seme": randi(), "campagna": in_campagna, "avanzato": bool(scelte.get("avanzato", false))})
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
	tav.mappa.adatta()
	tav.aggiorna(m)
	_salva()

func riprendi(j: String) -> bool:
	var d = JSON.parse_string(j)
	if not (d is Dictionary) or not d.has("s"):
		return false
	m = OriMotore.new()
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
	rete.salva("bios_origins", JSON.stringify({"s": m.salva_stato(), "campagna": in_campagna, "registro": registro}))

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
		var att := (0.55 if m.s.rich.tipo in ["bersaglio", "piazza"] else 0.35) * (2.6 if tutorial else 1.0)
		if _attesa >= att and not (tutorial and tav.strato.get_child_count() > 0):
			_attesa = 0.0
			_applica(g, OriIA.scegli(m, int(m.s.giocatori[g].liv)))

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
	var d := {"gioco": "Bios: Origins 2a ed. (%s)" % ("gioco avanzato" if m.av() else "gioco base"), "data": Time.get_datetime_string_from_system(), "giocatori": m.s.giocatori.map(func(p): return {"col": p.col, "nome": p.nome, "ia": p.ia, "liv": p.liv}),
		"decisioni": registro, "storia": m.s.storia, "classifica": m.s.classifica, "diario": m.s.diario}
	if in_campagna:
		d.campagna = m.risultato_campagna()
	rete.scarica("origins_log_%d.json" % (Time.get_unix_time_from_system() as int), JSON.stringify(d, " "))

# ================================================================ fine partita
func _fine() -> void:
	schermata = "fine"
	if rete and not tutorial:
		rete.salva("bios_origins", "")
	var c := _pagina()
	var W := _dim().x
	var H := _dim().y
	var pw := minf(W - 40, 1400)
	var ph := minf(H - 40, 880)
	var px := (W - pw) / 2
	var py := (H - ph) / 2
	UI.metti(c, UI.pannello(UI.CARTA, Color.TRANSPARENT, 0, 18, true), Rect2(px, py, pw, ph))
	var cl: Array = m.s.classifica
	var vin: Dictionary = m.s.giocatori[int(cl[0].g)]
	UI.metti(c, UI.titolo(("Vince %s" % vin.nome).to_upper(), 38, UI.GIOCATORE[vin.col] if vin.col != "W" else UI.INCHIOSTRO), Rect2(px + 30, py + 24, pw - 60, 50))
	var perche: String = {"cometa": "È arrivata la Cometa di Halley: punteggio finale.", "mazzo": "Le sfide sono finite.", "limite": "Raggiunto il limite di turni."}.get(m.s.perche, "")
	var no := m.filo_no()
	if no != "":
		perche += " La filosofia (%s) blocca il punteggio %s." % [D.FILO[m.s.filo].n, D.DISC_NOME[no].to_lower()]
	UI.metti(c, UI.testo(perche, 21, UI.GRIGIO), Rect2(px + 30, py + 80, pw - 60, 34))
	var cols := ["", "Culturale", "Politico", "Industriale", "Punti"]
	var keys := ["", "C", "P", "I", "totale"]
	if in_campagna:
		cols.append("Punti ultimi")
		keys.append("ult")
	var ris := m.risultato_campagna()
	var cw := (pw - 60) / cols.size()
	var y := py + 126
	for i in cols.size():
		var l := UI.testo(cols[i], 22, UI.INCHIOSTRO, UI.font_cond_b, false)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UI.metti(c, l, Rect2(px + 30 + i * cw, y, cw, 30))
	y += 40
	for dd in cl:
		var p: Dictionary = m.s.giocatori[int(dd.g)]
		UI.metti(c, UI.pannello(UI.GIOCATORE[p.col], Color(0, 0, 0, 0.3), 1, 10, false), Rect2(px + 30, y, pw - 60, 50))
		for i in cols.size():
			var t := ""
			if i == 0:
				t = "%s (%s)" % [p.nome, D.SPECIE[p.col]]
			elif keys[i] == "ult":
				t = str(int(ris[int(dd.g)].ult))
			else:
				t = str(int(dd.get(keys[i], 0)))
				if keys[i] == dd.quale:
					t += " *"
			var l2 := UI.testo(t, 24, UI.TESTO_SU[p.col], UI.font_cond_b, false)
			l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			UI.metti(c, l2, Rect2(px + 30 + i * cw, y + 10, cw, 32))
		y += 58
	var nota := "* il punteggio che conta: il migliore dei tre non bloccato dalla filosofia (a parità vince la somma dei tre)."
	if in_campagna:
		var best := -1
		var chi := ""
		for x in ris:
			if int(x.ult) > best:
				best = int(x.ult)
				chi = str(x.nome)
		nota += "\nCampagna della trilogia: un punto ultimo per ogni giocatore battuto in ogni gioco. Vince la trilogia %s con %d punti ultimi." % [chi, best]
	UI.metti(c, UI.testo(nota, 18, UI.GRIGIO), Rect2(px + 30, y + 4, pw - 60, 60))
	var gr_h := py + ph - 110 - (y + 70)
	if gr_h > 80:
		UI.metti(c, Disegno.new(_grafico), Rect2(px + 30, y + 70, pw - 60, gr_h))
	var by := py + ph - 86
	var voci := [["Menu", func(): esci.emit(), UI.CARTA], ["Rivedi il tabellone", func(): _rivedi(-1), UI.OCRA], ["Scarica il LOG per l'IA", _scarica_log, UI.LIME]]
	var bw := (pw - 60 - (voci.size() - 1) * 16) / voci.size()
	for i in voci.size():
		UI.metti(c, UI.bottone(voci[i][0], voci[i][1], 21 if bw > 260 else 17, voci[i][2]), Rect2(px + 30 + i * (bw + 16), by, bw, 60))

func _grafico(ci: Control) -> void:
	var st: Array = m.s.storia
	var w := ci.size.x
	var h := ci.size.y
	ci.draw_rect(Rect2(0, 0, w, h), Color(1, 1, 1, 0.55))
	ci.draw_string(UI.font_cond_b, Vector2(8, 20), "Punti giro per giro", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, UI.INCHIOSTRO)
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
		var col: Color = UI.GIOCATORE[m.col(g)]
		if m.col(g) == "W":
			ci.draw_polyline(pts, Color(0.2, 0.2, 0.2), 6.0, true)
		ci.draw_polyline(pts, col, 4.0, true)

## il tabellone a fine partita, sfogliabile giro per giro
func _rivedi(i: int) -> void:
	schermata = "tabellone"
	_rivedi_i = i
	UI.svuota(strato)
	tav.visible = true
	tav.locali = []
	var st: Array = m.s.storia
	var copia := m.copia()
	if i >= 0 and i < st.size():
		var x: Dictionary = st[i]
		copia.s.migr = x.migr.duplicate()
		copia.s.citta = x.citta.duplicate(true)
		copia.s.chit = x.chit.duplicate()
		copia.s.filo = x.filo
		copia.s.epoca = int(x.epoca)
		copia.s.diario = ["Giro %d di %d." % [int(x.giro) + 1, st.size()]]
	copia.s.rich = {}
	tav.aggiorna(copia)
	var W := _dim().x
	var H := _dim().y
	var by := H - 76
	var bw := 230.0
	var voci := [["Giro precedente", func(): _rivedi(maxi(0, (st.size() - 1 if _rivedi_i < 0 else _rivedi_i) - 1)), UI.CARTA],
		["Giro successivo", func(): _rivedi(-1 if _rivedi_i < 0 or _rivedi_i + 1 >= st.size() else _rivedi_i + 1), UI.CARTA],
		["Stato finale", func(): _rivedi(-1), UI.OCRA], ["Risultati", func(): _fine(), UI.LIME]]
	for k in voci.size():
		UI.metti(strato, UI.bottone(voci[k][0], voci[k][1], 20, voci[k][2]), Rect2(20 + k * (bw + 12), by, bw, 58))

# ================================================================ regolamento a pagine
const REGOLE := [
	["Lo scopo", "Bios: Origins racconta l'evoluzione della coscienza umana, dall'uscita dall'Africa (100.000 anni fa) alla cometa di Halley. Ogni giocatore guida una specie: Sapiens (nero, parte dallo Zimbabwe), Neanderthal (bianco, Spagna), Denisova (arancio, Cina), Hobbit (verde, Indonesia).\n\nAlla fine ognuno calcola tre punteggi e tiene il migliore:\n• culturale: gettoni della cometa I + misticismo + impronta + energia;\n• politico: gettoni della cometa II + urbanizzazione (le città in mappa) + metallurgia + immunologia;\n• industriale: gettoni della cometa III + diversità (le fondazioni senza dissidente) + marittimo + informazione.\nLa filosofia può bloccare uno dei tre punteggi per tutti. A parità vince chi ha la somma più alta.\n\nLa partita finisce quando qualcuno reclama la Cometa IV."],
	["Il cervello e gli anziani", "Ogni giocatore ha 7 pedine. All'inizio stanno sulla placca del cervello: 4 nelle emozioni, 2 nel vocabolario, 1 nel Libero Arbitrio.\n• Encefalizzare: un'emozione va nel vocabolario.\n• Astrazione: dal vocabolario al Libero Arbitrio.\n• Preghiera: una pedina del cervello va nel misticismo (che conta per il punteggio culturale e nelle aste delle carte religiose).\n• Arte: dal misticismo al Libero Arbitrio.\n\nCon Specializzare le pedine del Libero Arbitrio vanno sulle idee del mercato e diventano anziani. Gli anziani servono per le offerte nelle aste e per inventare: un'idea della riga in basso si inventa con 1 anziano, quella in mezzo con 2, quella in alto con 3 (almeno uno tuo). Chi inventa riceve l'Eureka dell'idea, e la ricevono anche gli altri che hanno anziani lì; poi gli anziani tornano al Libero Arbitrio.\n\nLa Biblioteca spende tanti anziani quanta è l'informazione per alzarla di uno; Eleggere li spende tutti per cambiare la classe dirigente."],
	["Il turno: 1. la sfida", "All'inizio del turno puoi:\n• Sfidare gli dei, se in cima al mazzo c'è una carta sfida e hai almeno un anziano. Si applicano a tutti i due eventi della carta, poi c'è un'asta: un giro solo a partire da te, si offrono anziani. Nelle carte religiose (stella) ognuno aggiunge il suo misticismo; chi ha la classe dirigente favorita dalla filosofia aggiunge 1. Chi vince spende gli anziani, prende l'Eureka e, se ha il requisito, mette la carta come fondazione scegliendo il verso: la banda in alto decide la colonna (cultura, politica o industria). Se la colonna non è quella della classe dirigente c'è una rivoluzione quieta: si sopprimono i dissidenti e la corona passa alla nuova colonna.\n• Reclamare la cometa, se è in cima al mazzo: tutti subiscono un caos, il mercato passa all'epoca seguente, chi ha più misticismo (I), città (II) o diversità (III) degli altri prende gettoni vittoria, e chi l'ha reclamata la tiene come presagio.\n• Globalizzazione: scarta un presagio e sposta la filosofia di uno o due passi.\n\nI dittatori saltano l'asta: la carta va a chi ha più misticismo (destra) o più dissidenti (sinistra) e la sua Purga scarta le altre fondazioni della colonna."],
	["2. le attività", "Poi usi le carte della colonna della classe dirigente, dalla fondazione più recente fino alla placca della specie (due righe): su ogni carta al massimo una delle azioni separate dalla barra. Una fondazione con un dissidente sull'arcobaleno è spenta. Un conseguente (la freccia) si applica dopo l'azione.\n\n• Diffondere: un migrante (o uno nuovo sopra un tuo migrante o una tua città) si muove lungo i lati degli esagoni per tanti spot quanta è l'energia; può attraversare spot d'acqua fino al marittimo, ma deve finire sulla terra. Non si passa fra due esagoni inabitabili (chip clima, oceani e ghiacci) salvo con la tecnologia giusta, né sugli spot dei nemici. Un migrante già mosso o una città nuova non si diffondono di nuovo, a meno di avere una città su un animale da guerra, petrolio o uranio.\n• Addomesticare, coltivare, prospezione: un tuo migrante diventa una città in un esagono abitabile che tocca, su una risorsa marrone, bianca o nera (con la tecnologia richiesta).\n• Guerra, predicare, schiavizzare, commerciare: transazioni contro un migrante nemico o una città vicina (metallurgia, misticismo o urbanizzazione più alta)."],
	["3. impronta, eventi e caos", "Alla fine del turno, in ogni esagono che ha più segnalini (migranti e città di tutti) della tua impronta perdi i tuoi in eccesso, con caos. Poi il mercato scala verso il basso e si riempie.\n\nEventi delle sfide:\n• malattie di folla e zoonosi: chi ha urbanizzazione (o impronta) maggiore dell'immunologia perde metà città e metà anziani, poi +1 immunologia;\n• carestia: urbanizzazione maggiore dell'impronta, stessa perdita;\n• inquinamento: urbanizzazione maggiore dell'energia, un caos e un anziano o una città;\n• catastrofe: l'esagono indicato perde città e migranti;\n• raffreddamento, riscaldamento, deforestazione, forestazione: chi sfida sposta un chip clima girato su un nuovo esagono (la città lì è distrutta);\n• crisi: genocidio, guerra civile o crisi economica secondo la filosofia.\n\nCaos: un tuo migrante diventa dissidente su uno spazio di dissenso della colonna dirigente (la corona o una fondazione). Se non c'è posto scoppia la rivoluzione caotica: si sopprimono i dissidenti (ognuno costa un anziano o una città), la fondazione più recente si capovolge e la classe dirigente cambia; le attività finiscono."],
	["Tecnologie e filosofia", "Tecnologie (gli Eureka e le carte le alzano):\n• Impronta 1-8: segnalini per esagono; con 3 si attraversano i deserti.\n• Energia 3-8: lunghezza della diffusione; con 5 i ghiacci; a 6 e a 7 dà un avanzamento in un'altra tecnologia; con 8 la bomba distrugge le città nemiche.\n• Metallurgia 1-6: forza in guerra.\n• Immunologia 1-10: contro le malattie; con 4 si attraversano le giungle.\n• Marittimo 0-8: spot d'acqua attraversabili; con 2 i mari.\n• Informazione 1-6: anziani per specializzazione e costo della biblioteca.\n\nLa filosofia parte dal centro. In alto (legge naturale, abolizionismo, libertà) favorisce l'industria; a sinistra (legge umana, agnosticismo, uguaglianza) la politica; a destra (legge soprannaturale, pacifismo, unità) la cultura. Le due caselle più lontane di ogni braccio bloccano un punteggio (politico, culturale, industriale) e danno un caos a chi schiavizza, predica o fa la guerra. Si sposta con la demagogia e la globalizzazione."],
	["Il gioco avanzato", "Scegliendo «Gioco avanzato» nella preparazione:\n• Invenzioni: chi inventa un'idea, dopo l'Eureka, la tiene nel tableau se ha i requisiti (REQ.: menopausa, cioè al massimo 2 emozioni; tecnologie; tipo di città) e se uno dei due versi dell'idea è del colore della sua classe dirigente. Le invenzioni si usano nelle attività dopo la placca, dalla più vecchia; se ne tengono al massimo quante l'informazione. Le altre idee finiscono nella tradizione (lore).\n• Cull: alcune Eureka obbligano a scartare nella tradizione un'idea del tableau dell'epoca indicata o precedente.\n• Emissari: con l'esogamia metti una pedina del Libero Arbitrio come emissario su un'invenzione di un avversario. Quando lui usa quella carta, tu ricevi una negoziazione. Gli emissari contano come anziani nelle aste, nell'eleggere, nella guerra fredda e nelle soppressioni. Il razzismo caccia un emissario avversario dal tuo tableau.\n• Scienza e pseudoscienza: prendi dalla tradizione un'idea industriale (scienza) o culturale (pseudoscienza) di cui hai i requisiti e la metti come invenzione più vecchia.\n• Rivoluzioni: le invenzioni che hanno un verso del colore della nuova classe dirigente si girano e passano con lei, le altre vanno nella tradizione (e i loro emissari tornano ai proprietari).\n• Clima (cicli di Milankovitch): un raffreddamento senza mari diventa deforestazione, un riscaldamento senza ghiacci diventa forestazione. Se dopo un raffreddamento restano mari, si guarda una carta avanzata dell'epoca: se anche lei raffredda arriva l'era glaciale e tutti i mari ghiacciano (lo stesso, al contrario, per il riscaldamento).\n• Requisiti di città sulle idee: il cubo vale una città qualsiasi; poi animali da guerra, animali da lavoro, biocarburante (la lampada: balena, foca, cera d'api, colza, jojoba, cocco, arachide), orticoltura, metallo, petrolio, uranio. Alcune idee hanno la prospezione solo di metallo."],
	["Questa versione e la campagna", "Il gioco base: le idee inventate danno solo l'Eureka e si scartano; niente emissari, esogamia, razzismo, scienza e pseudoscienza. Oltre alle azioni del gioco base ci sono le transazioni della placca e delle carte (guerra, predicare, schiavizzare, commerciare) e le azioni artigiano, costituzione e guerra fredda. Le scelte minori (quali anziani o città perdere, quale migrante diventa dissidente) le fa il gioco con le priorità del regolamento.\n\nCampagna della trilogia: dopo Genesis e Megafauna, ogni giocatore porta in Origins la forma del creeple che ha sviluppato il linguaggio (o con più emozioni): gli scavatori partono con immunologia 2, i volatori con marittimo 2, i corazzati vincono i pareggi in guerra nell'epoca I. Si hanno 7 migranti invece di 12 e tante emozioni quante ne aveva la specie diventano vocabolario. In ogni gioco si prende un punto ultimo per ogni giocatore battuto: chi ne ha di più vince la trilogia."],
]

var _origine_regole := ""

func regole(pag := 0) -> void:
	if schermata != "regole":
		_origine_regole = schermata
	schermata = "regole"
	_pagina_regole = clampi(pag, 0, REGOLE.size() - 1)
	var c := _pagina()
	var W := _dim().x
	var H := _dim().y
	var pw := minf(W - 40, 1300)
	var ph := minf(H - 40, 880)
	var px := (W - pw) / 2
	var py := (H - ph) / 2
	UI.metti(c, UI.pannello(UI.CARTA, Color.TRANSPARENT, 0, 18, true), Rect2(px, py, pw, ph))
	var p: Array = REGOLE[_pagina_regole]
	UI.metti(c, UI.titolo(("Regolamento · %s" % p[0]).to_upper(), 30 if pw > 1000 else 22), Rect2(px + 30, py + 24, pw - 60, 44))
	var fs := 22 if ph > 760 and pw > 1100 else 17
	var testo: String = p[1]
	while fs > 12 and UI.font_txt.get_multiline_string_size(testo, HORIZONTAL_ALIGNMENT_LEFT, pw - 60, fs).y > ph - 190:
		fs -= 1
	UI.metti(c, UI.testo(testo, fs), Rect2(px + 30, py + 84, pw - 60, ph - 180))
	var by := py + ph - 80
	UI.metti(c, UI.bottone("Chiudi", _chiudi_regole, 24), Rect2(px + 30, by, 200, 58))
	UI.metti(c, UI.testo("Pagina %d di %d" % [_pagina_regole + 1, REGOLE.size()], 20, UI.GRIGIO, UI.font_cond_b, false), Rect2(px + pw / 2 - 80, by + 16, 200, 30))
	var prec := UI.bottone("Indietro", func(): regole(_pagina_regole - 1), 22)
	prec.disabled = _pagina_regole == 0
	UI.metti(c, prec, Rect2(px + pw - 450, by, 200, 58))
	var succ := UI.bottone("Avanti", func(): regole(_pagina_regole + 1), 22, UI.LIME)
	succ.disabled = _pagina_regole == REGOLE.size() - 1
	UI.metti(c, succ, Rect2(px + pw - 230, by, 200, 58))

func _chiudi_regole() -> void:
	if solo_regole:
		esci.emit()
		return
	match _origine_regole:
		"gioco":
			if m != null and not m.s.fine:
				_entra()
				return
		"fine":
			_fine()
			return
		"tabellone":
			_rivedi(_rivedi_i)
			return
	if m != null and m.s.fine:
		_fine()
	else:
		prepara()
