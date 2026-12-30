extends Control
## Menu, preparazione, partita (sullo schermo, tutorial), IA, rete e salvataggi.

const NOMI_IA := {"G": "Gaia", "O": "Ostrea", "B": "Blatta", "W": "Wallace"}
const VERSIONE_SALVA := 1

var rete: Rete
var tav: Tavolo
var _strato_tav: Control      # finestre del tavolo (prestate al tabellone di fine partita)
var strato: Control
var m: Motore
var modo := ""                  # locale, tv, tutorial
var schermata := "splash"
var scelte := {"posti": [], "audio": true, "nome": "Giocatore", "casuali": true, "gioco": "dente", "campagna": false, "lunga": false}
var posti_tv := []              # TV: {g, uid, nome}
var url_stanza := ""
var codice_partita := ""
var salvata := ""
var registro := []              # tutte le decisioni della partita (LOG per l'IA)
var guida: Guida
var _attesa_ia := 0.0
var _v := 0                     # versione dello stato (per i telefoni)
var _pubblica := false
var _replay := -1.0
var errore := ""

func _ready() -> void:
	randomize()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = UI.tema()
	Motore.carica()
	tav = Tavolo.new()
	add_child(tav)
	tav.visible = false
	tav.scelta.connect(_scelta_locale)
	tav.menu.connect(_menu_partita)
	tav.regole.connect(func(): _regole())
	tav.consiglio.connect(_consiglio)
	strato = Control.new()
	strato.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	strato.mouse_filter = MOUSE_FILTER_IGNORE
	strato.z_index = 100
	add_child(strato)
	rete = Rete.new()
	add_child(rete)
	rete.evento.connect(_evento)
	var t := rete.carica("bios_scelte")
	var j = JSON.parse_string(t) if t != "" else null
	if j is Dictionary:
		scelte.merge(Motore.intero(j), true)
	salvata = rete.carica("bios_partita")
	codice_partita = rete.carica("bios_codice")
	if codice_partita == "":
		codice_partita = _nuovo_codice()
		rete.salva("bios_codice", codice_partita)
	resized.connect(_ridisegna)
	_splash()

func _dim() -> Vector2:
	return get_viewport_rect().size

func _nuovo_codice() -> String:
	var L := "ABCDEFGHJKLMNPQRSTUVWXYZ"
	var c := ""
	for i in 6:
		c += L[randi() % L.length()]
	return c

func _ridisegna() -> void:
	match schermata:
		"splash": _splash()
		"menu": _menu()
		"prepara": _prepara()
		"stanza": _stanza()
		"fine": _fine()
		"tabellone": _rivedi_tabellone()
		"gioco":
			if m:
				tav.aggiorna(m)

func _pagina(sfondo := "sfondo_menu.webp") -> Control:
	if _strato_tav and tav and tav.strato != _strato_tav:
		tav.strato = _strato_tav
	UI.svuota(strato)
	tav.visible = false
	var c := Control.new()
	c.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	strato.add_child(c)
	var s := UI.quadro(UI.img(sfondo), _dim(), true)
	s.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	c.add_child(s)
	return c

# ---------------------------------------------------------------- splash
func _splash() -> void:
	schermata = "splash"
	var c := _pagina()
	var W := _dim().x
	var H := _dim().y
	var cw := minf(W * 0.9, H * 1.9)
	var ch := cw * 418.0 / 1480.0
	var cop := UI.quadro(UI.img("copertina.webp"), Vector2(cw, ch))
	UI.metti(c, cop, Rect2((W - cw) / 2, H * 0.38, cw, ch))
	var lw := minf(W * 0.78, 1300)
	var lh := lw * 123.0 / 1340.0
	UI.metti(c, UI.quadro(UI.img("logo.webp"), Vector2(lw, lh)), Rect2((W - lw) / 2, H * 0.08, lw, lh))
	var se := UI.testo("SECONDA EDIZIONE", 30, UI.CARTA2, UI.font_cond_b, false)
	se.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.metti(c, se, Rect2(0, H * 0.08 - 40, W, 40))
	var mt := UI.titolo("MUTA, CREA SPECIE, POPOLA", 44, UI.LIME)
	mt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.metti(c, mt, Rect2(0, H * 0.08 + lh + 16, W, 56))
	var au := UI.testo("di Phil Eklund, Jon Manker e Andrew Doull · Sierra Madre Games", 24, UI.CARTA2, UI.font_cond, false)
	au.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.metti(c, au, Rect2(0, H * 0.38 + ch + 14, W, 34))
	var tp := UI.testo("Tocca per cominciare", 30, UI.OCRA, UI.font_cond_b, false)
	tp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.metti(c, tp, Rect2(0, H - 70, W, 40))
	var tw := tp.create_tween().set_loops()
	tw.tween_property(tp, "modulate:a", 0.35, 0.9)
	tw.tween_property(tp, "modulate:a", 1.0, 0.9)
	var bt := Button.new()
	bt.flat = true
	bt.focus_mode = FOCUS_NONE
	bt.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	bt.pressed.connect(func(): tw.kill(); _menu())
	c.add_child(bt)
	var q := rete.parametri()
	if q.has("riprendi"):
		_carica_codice(str(q.riprendi))

# ---------------------------------------------------------------- menu
var _sotto_menu := ""

func _menu() -> void:
	schermata = "menu"
	m = null
	modo = ""
	var c := _pagina()
	var W := _dim().x
	var H := _dim().y
	if _sotto_menu in ["", "gen", "ori"]:
		_lato_trilogia(c, W, H)
	else:
		_lato_megafauna(c, W, H)
	_bottoni_menu(c, W, H)

func _lato_trilogia(c: Control, W: float, H: float) -> void:
	var lw := W * 0.48
	UI.metti(c, UI.titolo("BIOS · LA TRILOGIA", int(clampf(W * 0.03, 30, 60)), UI.CARTA), Rect2(W * 0.05, H * 0.08, lw, 70))
	UI.metti(c, UI.testo("Tre giochi di Phil Eklund sull'evoluzione: l'origine della vita, gli animali e le piante, la coscienza umana. Si giocano da soli o in campagna, portando i risultati da un gioco all'altro.", int(clampf(W * 0.0125, 17, 25)), UI.CARTA2), Rect2(W * 0.05, H * 0.08 + 80, lw, 120))
	var y := H * 0.33
	var hh := minf(H * 0.5, (H - y - 43) / 1.535)
	var gw := hh
	var ow := hh * 465.0 / 520.0
	var tot := gw + ow + 24
	if tot > lw:
		var k := lw / tot
		hh *= k
		gw *= k
		ow *= k
	UI.metti(c, UI.quadro(UI.img("genesis/copertina.webp"), Vector2(gw, hh)), Rect2(W * 0.05, y, gw, hh))
	UI.metti(c, UI.quadro(UI.img("origins/copertina.webp"), Vector2(ow, hh)), Rect2(W * 0.05 + gw + 24, y, ow, hh))
	var mw := gw + ow + 24
	var mh := mw * 418.0 / 1480.0
	UI.metti(c, UI.quadro(UI.img("copertina.webp"), Vector2(mw, mh)), Rect2(W * 0.05, minf(y + hh + 16, H - mh - 20), mw, mh))

func _lato_megafauna(c: Control, W: float, H: float) -> void:
	var lw := minf(W * 0.5, 820)
	var lh := lw * 123.0 / 1340.0
	UI.metti(c, UI.quadro(UI.img("logo.webp"), Vector2(lw, lh)), Rect2(W * 0.05, H * 0.07, lw, lh))
	var mt := UI.titolo("MUTA, CREA SPECIE, POPOLA", 30, UI.LIME)
	UI.metti(c, mt, Rect2(W * 0.05, H * 0.07 + lh + 10, lw, 40))
	var intro := UI.testo("Dall'invasione delle terre emerse, 450 milioni di anni fa, fino alla fine del Mesozoico. Guida il tuo phylum (piante e funghi, molluschi, artropodi o vertebrati) attraverso mutazioni, nuove specie ed emozioni, e popola il supercontinente prima degli altri.", 25, UI.CARTA)
	UI.metti(c, intro, Rect2(W * 0.05, H * 0.07 + lh + 64, lw, 200))
	var cw := minf(W * 0.45, 760)
	var ch := cw * 418.0 / 1480.0
	UI.metti(c, UI.quadro(UI.img("copertina.webp"), Vector2(cw, ch)), Rect2(W * 0.05, H - ch - H * 0.06, cw, ch))

func _bottoni_menu(c: Control, W: float, H: float) -> void:
	var x := W * 0.58
	var w := W - x - W * 0.05
	var B := []
	if _sotto_menu == "":
		if salvata != "":
			B.append(["Riprendi Bios: Megafauna", "Continua la partita di Megafauna da dove eri rimasto", func(): _riprendi(salvata)])
		var sg := rete.carica("bios_genesis")
		if sg != "":
			B.append(["Riprendi Bios: Genesis", "Continua la partita di Genesis in corso", func(): _genesis(false, sg)])
		var so := rete.carica("bios_origins")
		if so != "":
			B.append(["Riprendi Bios: Origins", "Continua la partita di Origins in corso", func(): _origins(false, {}, so)])
		B.append(["Bios: Genesis", "1. L'origine della vita: partita, tutorial, regole", func(): _sotto_menu = "gen"; _menu()])
		B.append(["Bios: Megafauna", "2. Specie ed emozioni: partita, tutorial, regole", func(): _sotto_menu = "mega"; _menu()])
		B.append(["Bios: Origins", "3. L'evoluzione della coscienza: partita, tutorial, regole", func(): _sotto_menu = "ori"; _menu()])
		B.append(["Campagna della trilogia", "Genesis, Megafauna e Origins: i risultati passano da un gioco all'altro", func(): _genesis(true)])
	elif _sotto_menu == "gen":
		B.append(["Nuova partita di Genesis", "Da 4 miliardi di anni fa: contro l'IA, tra amici o tutti IA", func(): _genesis(false)])
		B.append(["Tutorial guidato", "Partita intera: la guida spiega ogni fase e consiglia le mosse", func(): _genesis(false, "", "tutorial")])
		B.append(["Regolamento illustrato", "Le regole di Bios: Genesis a pagine", func(): _genesis(false, "", "regole")])
		B.append(["Indietro", "Torna alla scelta del gioco della trilogia", func(): _sotto_menu = ""; _menu()])
	elif _sotto_menu == "ori":
		B.append(["Nuova partita di Origins", "Da 100.000 anni fa: contro l'IA, tra amici o tutti IA", func(): _origins(false)])
		B.append(["Tutorial guidato", "Partita intera: la guida spiega ogni fase e consiglia le mosse", func(): _origins(false, {}, "", "tutorial")])
		B.append(["Regolamento illustrato", "Le regole di Bios: Origins a pagine", func(): _origins(false, {}, "", "regole")])
		B.append(["Indietro", "Torna alla scelta del gioco della trilogia", func(): _sotto_menu = ""; _menu()])
	else:
		B.append(["Nuova partita", "Su questo schermo: contro l'IA o passandovi il dispositivo", func(): modo = "locale"; _prepara()])
		B.append(["Tutorial guidato", "Dente e Artiglio con una guida che consiglia ogni mossa", func(): _tutorial("dente")])
		B.append(["Tutorial Achterbahn", "Il gioco completo con il clima, guidato mossa per mossa", func(): _tutorial("achterbahn")])
		B.append(["Regolamento illustrato", "Le regole di Dente e Artiglio e del gioco completo Achterbahn", func(): _regole()])
		B.append(["Riprendi con un codice", "Partita salvata online: il tuo codice è %s" % codice_partita, func(): _chiedi_codice()])
		B.append(["Indietro", "Torna alla scelta del gioco della trilogia", func(): _sotto_menu = ""; _menu()])
	var bh := minf((H * 0.82) / B.size() - 12, 104)
	var y := H * 0.08
	for b in B:
		var bt := UI.bottone("", b[2], 30)
		UI.metti(c, bt, Rect2(x, y, w, bh))
		var t1 := UI.titolo(b[0].to_upper(), int(clampf(bh * 0.30, 20, 30)))
		UI.metti(bt, t1, Rect2(24, bh * 0.14, w - 48, bh * 0.42))
		var t2 := UI.testo(b[1], int(clampf(bh * 0.22, 16, 22)), UI.GRIGIO)
		UI.metti(bt, t2, Rect2(24, bh * 0.54, w - 48, bh * 0.44))
		y += bh + 12
	if errore != "":
		var e := UI.testo(errore, 22, UI.ROSSO)
		UI.metti(c, e, Rect2(x, H - 44, w, 34))

# ---------------------------------------------------------------- Bios: Genesis e campagna della trilogia
var gen: GenMain

func _genesis(camp: bool, ripresa := "", come := "") -> void:
	schermata = "genesis"
	UI.svuota(strato)
	tav.visible = false
	if gen:
		gen.queue_free()
	gen = GenMain.new()
	gen.rete = rete
	gen.in_campagna = camp
	add_child(gen)
	move_child(gen, strato.get_index())
	gen.esci.connect(func(): gen.queue_free(); gen = null; _sotto_menu = "" if camp else "gen"; _menu())
	gen.campagna.connect(_da_genesis)
	if come == "tutorial":
		gen.tutorial_intro()
	elif come == "regole":
		gen.solo_regole = true
		gen.regole()
	elif ripresa == "" or not gen.riprendi(ripresa):
		gen.prepara()

# ---------------------------------------------------------------- Bios: Origins
var ori: OriMain

func _origins(camp: bool, dati := {}, ripresa := "", come := "") -> void:
	schermata = "origins"
	UI.svuota(strato)
	tav.visible = false
	if ori:
		ori.queue_free()
	ori = OriMain.new()
	ori.rete = rete
	ori.in_campagna = camp
	ori.campagna_dati = dati
	add_child(ori)
	move_child(ori, strato.get_index())
	ori.esci.connect(func(): ori.queue_free(); ori = null; _sotto_menu = "" if camp else "ori"; _menu())
	if come == "tutorial":
		ori.tutorial_intro()
		return
	if come == "regole":
		ori.solo_regole = true
		ori.regole()
		return
	if ripresa == "" or not ori.riprendi(ripresa):
		if camp:
			# i posti seguono i colori dei phylum di Megafauna (stesse lettere)
			var posti := []
			for c in ["B", "W", "O", "G"]:
				if dati.has(c):
					posti.append({"col": c, "tipo": str(dati[c].get("tipo", "ia2")), "nome": str(dati[c].get("nome", ""))})
				else:
					posti.append({"col": c, "tipo": "nessuno", "nome": ""})
			ori.scelte.posti = posti
		ori.prepara()

## Fine di Megafauna in campagna: forma del creeple, emozioni e punti ultimi passano a Origins (C6).
func _verso_origins() -> void:
	var ris := _risultato_campagna()
	var dati := {}
	var punti := []
	for x in ris:
		punti.append(int(x.punti))
	for g in ris.size():
		var x: Dictionary = ris[g]
		var p: Dictionary = m.s.giocatori[g]
		var forma := ""
		var nome_f := ""
		var emo := -1
		var con_ling := false
		for f in Motore.FORME:
			var sp = p.specie.get(f)
			if sp == null:
				continue
			var ne: int = m.emozioni(sp).size()
			var ling: bool = m.ha_linguaggio(sp)
			if (ling and not con_ling) or (ling == con_ling and ne > emo):
				forma = f
				nome_f = Motore.NOME_FORMA_PL[f]
				emo = ne
				con_ling = ling
		var ult := 0
		for q in m.s.giocatori:
			if int(q.get("genesi_punti", 0)) < int(p.get("genesi_punti", 0)):
				ult += 1
		for y in punti:
			if int(y) < int(x.punti):
				ult += 1
		dati[str(p.col)] = {"forma": forma, "forma_nome": nome_f if nome_f != "" else "nessuna specie", "emozioni": maxi(0, emo), "ult": ult,
			"nome": p.nome, "tipo": ("umano" if not p.ia else "ia%d" % int(p.get("liv", 2)))}
	rete.salva("bios_partita", "")
	salvata = ""
	_origins(true, dati)

## Fine di Genesis in campagna: i macroorganismi decidono i phylum di Megafauna, il resto diventa la dote iniziale.
func _da_genesis(ris: Array) -> void:
	var tipi := {}
	if gen:
		for pp in gen.scelte.posti:
			tipi[pp.col] = pp.tipo
		gen.queue_free()
		gen = null
	modo = "locale"
	scelte.campagna = true
	scelte.trilogia = true
	if scelte.get("gioco", "dente") not in ["dente", "achterbahn"]:
		scelte.gioco = "achterbahn"
	var usati := []
	var posti := []
	# prima chi ha un macroorganismo (il suo colore è deciso), poi gli altri
	var ordine := []
	for x in ris:
		if str(x.genesi.get("macro", "")) != "":
			ordine.append(x)
	for x in ris:
		if str(x.genesi.get("macro", "")) == "":
			ordine.append(x)
	for x in ordine:
		var c := ""
		var mc := str(x.genesi.get("macro", ""))
		if mc != "" and not usati.has(Motore.MACRO[mc][0]):
			c = Motore.MACRO[mc][0]
		if c == "":
			for c2 in Motore.COLORI:
				if not usati.has(c2):
					c = c2
					break
		usati.append(c)
		posti.append({"col": c, "tipo": tipi.get(x.col, "ia2"), "nome": x.nome, "genesi": x.genesi})
	for c2 in Motore.COLORI:
		if not usati.has(c2):
			posti.append({"col": c2, "tipo": "nessuno"})
	scelte.posti = posti
	_salva_scelte()
	_prepara()

# ---------------------------------------------------------------- preparazione
func _prepara() -> void:
	schermata = "prepara"
	var c := _pagina()
	var W := _dim().x
	var H := _dim().y
	if scelte.posti.is_empty() or scelte.posti.size() != 4:
		scelte.posti = [{"col": "W", "tipo": "umano"}, {"col": "B", "tipo": "ia2"}, {"col": "O", "tipo": "ia2"}, {"col": "G", "tipo": "ia2"}]
	# vecchio formato con il numero di giocatori: i posti oltre il numero diventano «Nessuno»
	if scelte.has("n"):
		for i in range(int(scelte.n), 4):
			scelte.posti[i].tipo = "nessuno"
		scelte.erase("n")
	var p := UI.pannello(UI.CARTA, Color.TRANSPARENT, 0, 18, true)
	var pw := minf(W - 60, 1500)
	var ph := minf(H - 60, 900)
	var px := (W - pw) / 2
	var py := (H - ph) / 2
	UI.metti(c, p, Rect2(px, py, pw, ph))
	var tit := "Nuova partita su questo schermo" if modo == "locale" else "Partita sulla TV con i telefoni"
	# scelta del gioco: quattro pulsanti a destra del titolo
	var gioco: String = scelte.get("gioco", "dente")
	var giochi := [["dente", "Dente e Artiglio"], ["achterbahn", "Achterbahn"], ["marte", "Marte (solitario)"], ["venere", "Venere"]]
	var gw := minf(210, (pw - 60) * 0.62 / 4.0 - 6)
	var gx := px + pw - 30 - 4 * (gw + 6) + 6
	UI.metti(c, UI.titolo(("Nuova partita" if modo == "locale" else "Sulla TV").to_upper(), 34 if pw > 1300 else 26), Rect2(px + 30, py + 24, gx - px - 40, 44))
	for gi in giochi.size():
		var gid: String = giochi[gi][0]
		UI.metti(c, UI.bottone(giochi[gi][1], func(): scelte.gioco = gid; _prepara(), 19 if gw >= 170 else 17, UI.OCRA if gioco == gid else UI.CARTA), Rect2(gx + gi * (gw + 6), py + 20, gw, 48))
	var ach: bool = gioco != "dente"
	var sp := "Gioco Dente e Artiglio: 2 ere, 11 turni, da 2 a 4 phylum. Anche tutti IA: tu guardi."
	if gioco == "achterbahn":
		sp = "Gioco completo Achterbahn: clima, deriva dei continenti, taglia, mostri, veleno e Medea. Da 2 a 4 phylum, anche tutti IA."
	elif gioco == "marte":
		sp = "Solitario su Marte: tu sei un animale (il primo posto occupato che non è il Verde), il Verde è la pianta semiautomatica. Tieni in vita i mari."
	elif gioco == "venere":
		sp = "Venere: Verde e un animale giocano pianta contro animale; con 2 o 3 animali la pianta è automatica e la guida Medea."
	if modo == "tv":
		sp = ("Achterbahn. " if ach else "Dente e Artiglio. ") + "I posti «Telefono» si occupano inquadrando il QR code nella schermata successiva. Gli altri li gioca l'IA."
	UI.metti(c, UI.testo(sp, 22, UI.GRIGIO), Rect2(px + 30, py + 72, pw - 60, 34))
	# menu dei posti: per ognuno nome, chi lo gioca (o nessuno) e phylum
	var y := py + 116
	var colw := (pw - 60) / 4.0
	var basso := py + ph - 100
	for i in 4:
		var x := px + 30 + i * colw
		var pp: Dictionary = scelte.posti[i]
		var att: bool = pp.tipo != "nessuno"
		var box := UI.pannello(UI.GIOCATORE[pp.col] if att else Color(0.8, 0.78, 0.74), Color(0, 0, 0, 0.3), 2, 14, false)
		UI.metti(c, box, Rect2(x, y, colw - 16, basso - y))
		var tc: Color = UI.TESTO_SU[pp.col] if att else UI.INCHIOSTRO
		var iw := colw - 44
		UI.metti(c, UI.titolo(("POSTO %d · " % (i + 1)) + Motore.PHYLUM[pp.col].to_upper(), 20, tc), Rect2(x + 14, y + 12, iw, 28))
		var yy := y + 46
		var tipi := [["umano", "Umano" if modo == "locale" else "Telefono"], ["ia1", "IA facile"], ["ia2", "IA normale"], ["ia3", "IA esperta"], ["nessuno", "Nessuno"]]
		var bh := 40.0
		var fisso := 44 + tipi.size() * (bh + 4) + 50 + 8 + (46 if scelte.get("campagna", false) else 0)
		if att:
			var nome := LineEdit.new()
			nome.text = str(pp.get("nome", ""))
			nome.placeholder_text = NOMI_IA[pp.col] if pp.tipo != "umano" else (Motore.NOME_COLORE[pp.col] if modo == "locale" else "dal telefono")
			nome.add_theme_font_override("font", UI.font_cond_b)
			nome.add_theme_font_size_override("font_size", 21)
			nome.max_length = 16
			nome.add_theme_color_override("font_color", UI.INCHIOSTRO)
			nome.add_theme_color_override("font_placeholder_color", Color(0.45, 0.43, 0.40))
			var ii0: int = i
			nome.text_changed.connect(func(t: String): scelte.posti[ii0].nome = t.strip_edges())
			UI.metti(c, nome, Rect2(x + 14, yy, iw, 40))
			yy += 46
			var ih := minf(iw * 0.5, basso - yy - fisso)
			if ih >= 50:
				var ar := UI.quadro(UI.img("arch_%s.webp" % pp.col), Vector2(iw, ih), true)
				UI.metti(c, ar, Rect2(x + 14, yy, iw, ih))
				yy += ih + 8
		for tp in tipi:
			var ii: int = i
			var tt: String = tp[0]
			var bt := UI.bottone(tp[1], func(): scelte.posti[ii].tipo = tt; _prepara(), 20, UI.OCRA if pp.tipo == tp[0] else UI.CARTA)
			UI.metti(c, bt, Rect2(x + 14, yy, iw, bh))
			yy += bh + 4
		if att:
			var cambia := UI.bottone("Cambia phylum", func(): _cambia_colore(i), 19, UI.CARTA2)
			UI.metti(c, cambia, Rect2(x + 14, yy + 6, iw, 40))
			if scelte.get("campagna", false):
				var ge: Dictionary = pp.get("genesi", {})
				var mc := str(ge.get("macro", ""))
				var tg: String = "Genesis: " + (Motore.MACRO[mc][2] if mc != "" else "nessuno")
				var ii2: int = i
				UI.metti(c, UI.bottone(tg, func(): _genesi(ii2), 18, UI.LIME if mc != "" else UI.CARTA), Rect2(x + 14, yy + 52, iw, 40))
	var n_att := _attivi().size()
	if n_att < 2:
		UI.metti(c, UI.testo("Servono almeno 2 posti occupati.", 22, UI.ROSSO, UI.font_cond_b, false), Rect2(px + 30, py + ph - 128, pw - 60, 36))
	var by := py + ph - 86
	# campagna da Bios: Genesis (C2, C3) e partita lunga di tre ere (A6a)
	var tw := minf(220, (pw - 60 - 220 - 300 - 40) / 2.0)
	var tx := px + 30 + 220 + 20
	var camp: bool = scelte.get("campagna", false)
	UI.metti(c, UI.bottone("Campagna da Genesis", func(): scelte.campagna = not camp; _prepara(), 18, UI.OCRA if camp else UI.CARTA2), Rect2(tx, by + 6, tw, 48))
	if gioco == "dente" or gioco == "achterbahn":
		var lu: bool = scelte.get("lunga", false)
		UI.metti(c, UI.bottone("Partita lunga (3 ere)", func(): scelte.lunga = not lu; _prepara(), 18, UI.OCRA if lu else UI.CARTA2), Rect2(tx + tw + 10, by + 6, tw, 48))
	UI.metti(c, UI.bottone("Indietro", _menu, 26), Rect2(px + 30, by, 220, 60))
	var via := UI.bottone("Inizia" if modo == "locale" else "Apri la stanza", _avvia_preparata, 28, UI.LIME if _attivi().size() >= 2 else UI.CARTA2)
	via.disabled = _attivi().size() < 2
	UI.metti(c, via, Rect2(px + pw - 330, by, 300, 60))

## Indici dei posti occupati (non «Nessuno»), nell'ordine.
func _attivi() -> Array:
	var a := []
	for i in 4:
		if scelte.posti[i].tipo != "nessuno":
			a.append(i)
	return a

func _cambia_colore(i: int) -> void:
	var usati := []
	for k in _attivi():
		if k != i:
			usati.append(scelte.posti[k].col)
	var cols := Motore.COLORI
	var j := cols.find(scelte.posti[i].col)
	for d in range(1, 5):
		var c2: String = cols[(j + d) % 4]
		if not usati.has(c2):
			# scambia con il posto spento che lo aveva
			for k in 4:
				if k != i and scelte.posti[k].col == c2:
					scelte.posti[k].col = scelte.posti[i].col
			scelte.posti[i].col = c2
			break
	_prepara()

func _salva_scelte() -> void:
	rete.salva("bios_scelte", JSON.stringify(scelte))

func _avvia_preparata() -> void:
	_salva_scelte()
	if modo == "tv":
		posti_tv = []
		var att := _attivi()
		for j in att.size():
			if scelte.posti[att[j]].tipo == "umano":
				posti_tv.append({"g": j, "uid": "", "nome": ""})
		rete.avvia()
		_stanza()
		return
	_nuova_partita()

func _cfg() -> Dictionary:
	var gg := []
	var att := _attivi()
	for j in att.size():
		var pp: Dictionary = scelte.posti[att[j]]
		var ia: bool = pp.tipo != "umano"
		var nome: String = NOMI_IA[pp.col] if ia else Motore.NOME_COLORE[pp.col]
		if str(pp.get("nome", "")) != "":
			nome = str(pp.nome)
		if modo == "tv" and not ia:
			for pt in posti_tv:
				if int(pt.g) == j and pt.nome != "":
					nome = pt.nome
		gg.append({"col": pp.col, "nome": nome, "ia": ia, "liv": int(pp.tipo.right(1)) if ia else 2})
	var gioco: String = scelte.get("gioco", "dente")
	if gioco == "marte" or gioco == "venere":
		# serve sempre la pianta (il Verde); su Marte un solo animale
		var verdi := gg.filter(func(x): return x.col == "G")
		var animali := gg.filter(func(x): return x.col != "G")
		if verdi.is_empty():
			verdi = [{"col": "G", "nome": NOMI_IA["G"], "ia": true, "liv": 2}]
		if animali.is_empty():
			animali = [{"col": "W", "nome": "Bianco", "ia": false, "liv": 2}]
		var tieni := animali.slice(0, 1) if gioco == "marte" else animali
		var nuovo := []
		for x in gg:
			if tieni.has(x) or verdi.has(x):
				nuovo.append(x)
		for x in verdi + tieni:
			if not nuovo.has(x):
				nuovo.append(x)
		gg = nuovo
	var camp: bool = scelte.get("campagna", false)
	if camp:
		for j in att.size():
			var pp2: Dictionary = scelte.posti[att[j]]
			for x in gg:
				if x.col == pp2.col:
					x.genesi = pp2.get("genesi", {})
	return {"giocatori": gg, "seme": randi(), "gioco": gioco, "campagna": camp, "lunga": scelte.get("lunga", false) and (gioco == "dente" or gioco == "achterbahn")}

# ---------------------------------------------------------------- risultato di Bios: Genesis (campagna)
## Finestra per scrivere il risultato di Bios: Genesis di un posto: macroorganismo, punti, organi, bionti, endosimbionti.
func _genesi(i: int) -> void:
	var c := _pagina()
	var W := _dim().x
	var H := _dim().y
	var pp: Dictionary = scelte.posti[i]
	if not pp.has("genesi"):
		pp.genesi = {}
	var ge: Dictionary = pp.genesi
	var pw := minf(W - 40, 1400)
	var ph := minf(H - 40, 900)
	var px := (W - pw) / 2
	var py := (H - ph) / 2
	UI.metti(c, UI.pannello(UI.CARTA, Color.TRANSPARENT, 0, 18, true), Rect2(px, py, pw, ph))
	UI.metti(c, UI.titolo(("Bios: Genesis · posto %d · %s" % [i + 1, Motore.PHYLUM[pp.col]]).to_upper(), 26 if pw > 1100 else 21), Rect2(px + 24, py + 16, pw - 48, 36))
	var solo: bool = scelte.get("gioco", "") == "marte"
	var tx := "Scegli il macroorganismo con cui hai finito Bios: Genesis: decide il phylum. Poi i suoi organi (diventano organi basali), i bionti (una mutazione ciascuno) e i punti fatti."
	if solo:
		tx = "Solitario: dimmi se hai vinto la partita di Genesis e con quale macroorganismo. Vittoria da terrestre: l'archetipo risorge con le mutazioni dei bionti; vittoria da pianta: giochi anche la pianta; sconfitta: al primo turno si gira un evento."
	UI.metti(c, UI.testo(tx, 18, UI.GRIGIO), Rect2(px + 24, py + 54, pw - 48, 48))
	var y := py + 106
	# macroorganismi: 4 righe per colore, più «nessuno»
	var chiavi: Array = Motore.MACRO.keys()
	var bw := (pw - 48 - 5 * 6) / 6.0
	var bh := clampf((ph - 470) / 3.0, 34, 46)
	var k := 0
	for mc in chiavi + [""]:
		var d = Motore.MACRO.get(mc, ["", false, "Nessuno"])
		var et: String = d[2] + (" (marino)" if d[1] else "")
		var sel: bool = str(ge.get("macro", "")) == mc
		var mcc: String = mc
		UI.metti(c, UI.bottone(et, func(): _scegli_macro(i, mcc), 16 if bw < 200 else 18, UI.OCRA if sel else (UI.GIOCATORE[d[0]].lerp(UI.CARTA, 0.6) if d[0] != "" else UI.CARTA)), Rect2(px + 24 + (k % 6) * (bw + 6), y + (k / 6) * (bh + 6), bw, bh))
		k += 1
	y += 3 * (bh + 6) + 8
	var col1 := px + 24
	var col2 := px + pw / 2 + 12
	var cw := pw / 2 - 36
	# punti
	_contatore(c, Rect2(col1, y, cw, 40), "Punti di Genesis", ge, "punti", "", 0, 99, i)
	if solo:
		var vinto := bool(ge.get("vinto", false))
		UI.metti(c, UI.bottone("Genesis vinta", func(): ge.vinto = true; _genesi(i), 18, UI.OCRA if vinto else UI.CARTA), Rect2(col2, y, cw / 2 - 4, 40))
		UI.metti(c, UI.bottone("Genesis persa", func(): ge.vinto = false; _genesi(i), 18, UI.CARTA if vinto else UI.OCRA), Rect2(col2 + cw / 2 + 4, y, cw / 2 - 4, 40))
	elif str(ge.get("macro", "")) in ["onicofori", "opabinia"]:
		UI.metti(c, UI.testo("Onicofori e Opabinia: Arancio o Nero?", 18, UI.INCHIOSTRO, UI.font_cond_b, false), Rect2(col2, y + 8, cw / 2, 28))
		UI.metti(c, UI.bottone("Arancio", func(): _metti_colore(i, "O"); _genesi(i), 18, UI.OCRA if pp.col == "O" else UI.CARTA), Rect2(col2 + cw / 2, y, cw / 4 - 4, 40))
		UI.metti(c, UI.bottone("Nero", func(): _metti_colore(i, "B"); _genesi(i), 18, UI.OCRA if pp.col == "B" else UI.CARTA), Rect2(col2 + cw * 0.75, y, cw / 4 - 4, 40))
	y += 52
	var nomi := {"R": "rossi", "Y": "gialli", "G": "verdi", "B": "blu"}
	UI.metti(c, UI.testo("Organi del macroorganismo", 19, UI.INCHIOSTRO, UI.font_gras, false), Rect2(col1, y, cw, 28))
	UI.metti(c, UI.testo("Bionti (una mutazione ciascuno)", 19, UI.INCHIOSTRO, UI.font_gras, false), Rect2(col2, y, cw, 28))
	y += 32
	for cc in ["R", "Y", "G", "B"]:
		_contatore(c, Rect2(col1, y, cw, 38), "Organi " + nomi[cc], ge, "organi", cc, 0, 6, i)
		_contatore(c, Rect2(col2, y, cw, 38), "Bionti " + nomi[cc], ge, "bionti", cc, 0, 6, i)
		y += 44
	if not solo:
		# conversione in organi bianchi (C2i) ed endosimbionti (C2k)
		UI.metti(c, UI.testo("Due organi dello stesso colore diventano un bianco:", 18, UI.INCHIOSTRO, UI.font_cond_b, false), Rect2(col1, y + 8, cw * 0.55, 28))
		var bx := col1 + cw * 0.55
		var bwi := cw * 0.45 / 4 - 4
		for cc in ["R", "Y", "G", "B"]:
			var bi: Array = ge.get("bianchi", [])
			var on := bi.has(cc)
			var ok := int(ge.get("organi", {}).get(cc, 0)) >= 2
			var ccc: String = cc
			var b := UI.bottone(nomi[cc], func(): _commuta(ge, "bianchi", ccc); _genesi(i), 16, UI.OCRA if on else UI.CARTA)
			b.disabled = not ok
			UI.metti(c, b, Rect2(bx, y, bwi, 40))
			bx += bwi + 4
		var ex := col2
		UI.metti(c, UI.testo("Endosimbionti di:", 18, UI.INCHIOSTRO, UI.font_cond_b, false), Rect2(ex, y + 8, 150, 28))
		ex += 150
		for j in _attivi():
			if j == i:
				continue
			var cj: String = scelte.posti[j].col
			var on2: bool = (ge.get("endo", []) as Array).has(cj)
			UI.metti(c, UI.bottone(Motore.NOME_COLORE[cj], func(): _commuta(ge, "endo", cj); _genesi(i), 16, UI.OCRA if on2 else UI.CARTA), Rect2(ex, y, 96, 40))
			ex += 100
	UI.metti(c, UI.bottone("Fatto", func(): _salva_scelte(); _prepara(), 24, UI.LIME), Rect2(px + pw - 244, py + ph - 76, 220, 58))

func _contatore(c: Control, r: Rect2, testo: String, ge: Dictionary, chiave: String, sotto: String, mn: int, mx: int, i: int) -> void:
	var v := int(ge.get(chiave, 0)) if sotto == "" else int(ge.get(chiave, {}).get(sotto, 0))
	UI.metti(c, UI.testo(testo, 18, UI.INCHIOSTRO, UI.font_cond, false), Rect2(r.position.x, r.position.y + 6, r.size.x - 170, 28))
	var x := r.end.x - 160
	UI.metti(c, UI.bottone("-", func(): _cambia_val(ge, chiave, sotto, maxi(mn, v - 1)); _genesi(i), 22), Rect2(x, r.position.y, 48, r.size.y))
	var l := UI.testo(str(v), 22, UI.INCHIOSTRO, UI.font_cond_b, false)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.metti(c, l, Rect2(x + 52, r.position.y + 4, 52, 30))
	UI.metti(c, UI.bottone("+", func(): _cambia_val(ge, chiave, sotto, mini(mx, v + 1)); _genesi(i), 22), Rect2(x + 108, r.position.y, 48, r.size.y))

func _cambia_val(ge: Dictionary, chiave: String, sotto: String, v: int) -> void:
	if sotto == "":
		ge[chiave] = v
	else:
		if not ge.has(chiave):
			ge[chiave] = {}
		ge[chiave][sotto] = v

func _commuta(ge: Dictionary, chiave: String, v: String) -> void:
	var a: Array = ge.get(chiave, [])
	if a.has(v):
		a.erase(v)
	else:
		a.append(v)
	ge[chiave] = a

## Il macroorganismo decide il phylum del posto (C2a-e).
func _scegli_macro(i: int, mc: String) -> void:
	scelte.posti[i].genesi.macro = mc
	if mc != "":
		_metti_colore(i, Motore.MACRO[mc][0])
	_genesi(i)

func _metti_colore(i: int, col: String) -> void:
	if scelte.posti[i].col == col:
		return
	for k in 4:
		if k != i and scelte.posti[k].col == col:
			scelte.posti[k].col = scelte.posti[i].col
	scelte.posti[i].col = col

func _nuova_partita() -> void:
	m = Motore.new()
	m.nuova(_cfg())
	registro = []
	codice_partita = _nuovo_codice()
	rete.salva("bios_codice", codice_partita)
	guida = null
	_entra_gioco()

func _entra_gioco() -> void:
	schermata = "gioco"
	UI.svuota(strato)
	tav.visible = true
	tav.locali = []
	tav.guida_dati = {}
	tav.mappa.azzera_animazioni()
	for g in m.s.giocatori.size():
		if m.s.giocatori[g].ia:
			continue
		if modo == "tv":
			continue
		tav.locali.append(g)
	tav.aggiorna(m)
	_dopo_scelta()

# ---------------------------------------------------------------- stanza TV
func _stanza() -> void:
	schermata = "stanza"
	var c := _pagina()
	var W := _dim().x
	var H := _dim().y
	var p := UI.pannello(UI.CARTA, Color.TRANSPARENT, 0, 18, true)
	var pw := minf(W - 60, 1400)
	var ph := minf(H - 60, 860)
	var px := (W - pw) / 2
	var py := (H - ph) / 2
	UI.metti(c, p, Rect2(px, py, pw, ph))
	UI.metti(c, UI.titolo("INQUADRA IL CODICE CON IL TELEFONO", 32), Rect2(px + 30, py + 24, pw - 60, 44))
	var qs := minf(ph - 220, pw * 0.42)
	var qr := QR.new()
	qr.dati = rete.qr(url_stanza) if url_stanza != "" else ""
	UI.metti(c, qr, Rect2(px + 30, py + 90, qs, qs))
	var tx := "Stanza %s\n%s" % [rete.codice if rete.codice != "" else "...", url_stanza if url_stanza != "" else "Apertura della stanza su Firebase..."]
	if not rete.web:
		tx = "La stanza online si apre solo nella versione web del gioco."
	UI.metti(c, UI.testo(tx, 22, UI.GRIGIO), Rect2(px + 30, py + 100 + qs, qs, 90))
	var x := px + 60 + qs
	var y := py + 100
	UI.metti(c, UI.testo("Posti dei telefoni:", 26, UI.INCHIOSTRO, UI.font_gras), Rect2(x, y, pw - qs - 90, 36))
	y += 46
	var pronti := true
	for pt in posti_tv:
		var col: String = scelte.posti[_attivi()[int(pt.g)]].col
		var b := UI.pannello(UI.GIOCATORE[col], Color(0, 0, 0, 0.3), 2, 12, false)
		UI.metti(c, b, Rect2(x, y, pw - qs - 90, 60))
		var nm: String = pt.nome if pt.uid != "" else "in attesa di un telefono..."
		if pt.uid == "":
			pronti = false
		UI.metti(c, UI.testo("%s: %s" % [Motore.PHYLUM[col], nm], 24, UI.TESTO_SU[col], UI.font_cond_b, false), Rect2(x + 16, y + 14, pw - qs - 120, 34))
		y += 70
	var ia := 0
	for i in _attivi():
		if scelte.posti[i].tipo != "umano":
			ia += 1
	UI.metti(c, UI.testo("Posti dell'IA: %d" % ia, 22, UI.GRIGIO), Rect2(x, y + 10, pw - qs - 90, 34))
	UI.metti(c, UI.bottone("Annulla", func(): rete.chiudi(); _prepara(), 24), Rect2(px + pw - 560, py + ph - 86, 220, 60))
	var go := UI.bottone("Si comincia", func(): _avvia_tv(), 26, UI.LIME if pronti else UI.CARTA2)
	go.disabled = not pronti and rete.web
	UI.metti(c, go, Rect2(px + pw - 320, py + ph - 86, 290, 60))

func _avvia_tv() -> void:
	m = Motore.new()
	m.nuova(_cfg())
	registro = []
	codice_partita = rete.codice if rete.codice != "" else _nuovo_codice()
	rete.salva("bios_codice", codice_partita)
	_entra_gioco()

func _evento(e: Dictionary) -> void:
	match e.e:
		"stanza":
			url_stanza = e.url
			if schermata == "stanza":
				_stanza()
		"entra":
			if schermata == "stanza":
				var gia := false
				for pt in posti_tv:
					if pt.uid == e.uid:
						pt.nome = e.nome
						gia = true
				if not gia:
					for pt in posti_tv:
						if pt.uid == "":
							pt.uid = e.uid
							pt.nome = e.nome
							break
				_stanza()
			_pubblica = true
		"esce":
			pass
		"azione":
			_azione_remota(e)
		"campionato":
			if str(e.get("dati", "")) != "":
				_riprendi(str(e.dati))
			else:
				errore = "Nessuna partita salvata con il codice %s." % e.get("codice", "")
				_menu()
		"errore":
			errore = str(e.get("msg", ""))
			if schermata == "menu":
				_menu()

func _seggio(uid: String) -> int:
	for pt in posti_tv:
		if pt.uid == uid:
			return int(pt.g)
	return -1

func _azione_remota(e: Dictionary) -> void:
	if m == null or schermata != "gioco":
		return
	var g := _seggio(str(e.uid))
	var p = JSON.parse_string(str(e.p)) if e.p is String else e.p
	if g < 0 or not (p is Dictionary):
		return
	if int(p.get("v", -1)) != _v:
		return
	if e.k == "scelta":
		_applica(g, int(p.k))

# ---------------------------------------------------------------- ciclo di gioco
func _scelta_locale(k: int) -> void:
	if m == null:
		return
	var g := m.chi_sceglie()
	if guida and not guida.permetti(m, k):
		guida.mostra_avviso(tav)
		return
	_applica(g, k)

func _applica(g: int, k: int) -> void:
	var r: Dictionary = m.s.rich
	if r.is_empty() or int(r.g) != g:
		return
	var o: Dictionary = r.opz[k]
	registro.append({"turno": int(m.s.turno), "era": int(m.s.era), "g": g, "col": m.s.giocatori[g].col, "tipo": r.tipo, "scelta": o.duplicate(), "opzioni": r.opz.size()})
	if not m.scegli(g, k):
		return
	tav.aiuto_k = -1
	_dopo_scelta()

func _dopo_scelta() -> void:
	_v += 1
	tav.chiudi()
	tav.aggiorna(m)
	_pubblica = true
	_salva()
	if guida:
		guida.passo(m, tav)
	if m.s.fine:
		await get_tree().create_timer(1.2).timeout
		_fine()

func _process(d: float) -> void:
	if _pubblica and rete.web and modo == "tv":
		_pubblica = false
		_manda_stato()
	if m == null or schermata != "gioco" or m.s.fine:
		return
	var g := m.chi_sceglie()
	if g < 0:
		return
	if m.s.giocatori[g].ia:
		_attesa_ia += d
		var t := 0.55 if m.s.rich.tipo == "azione" else 0.35
		if guida:
			t *= 2.5  # nel tutorial l'avversario gioca più piano, per seguirlo
		if _attesa_ia >= t:
			_attesa_ia = 0.0
			var k := IA.scegli(m, int(m.s.giocatori[g].liv))
			_applica(g, k)

func _manda_stato() -> void:
	if m == null:
		rete.stato({"v": _v, "attesa": true, "posti": posti_tv})
		return
	var s: Dictionary = m.s.duplicate(false)
	s.diario = m.s.diario.slice(-12)
	s.storia = []
	var punti := []
	for g in m.s.giocatori.size():
		punti.append(m.punti(g))
	rete.stato({"v": _v, "s": s, "posti": posti_tv, "punti": punti})

func _salva() -> void:
	if m == null or modo == "tutorial":
		return
	var d := {"versione": VERSIONE_SALVA, "modo": modo, "s": m.salva_stato(), "posti_tv": posti_tv, "registro": registro, "codice": codice_partita}
	var j := JSON.stringify(d)
	rete.salva("bios_partita", j)
	salvata = j
	if rete.web:
		rete.salva_campionato(codice_partita, j)
		if modo == "tv":
			rete.salva_stanza(j)

func _riprendi(j: String) -> void:
	var d = JSON.parse_string(j)
	if not (d is Dictionary) or not d.has("s"):
		errore = "Il salvataggio non si legge."
		_menu()
		return
	m = Motore.new()
	m.carica_stato(d.s)
	modo = str(d.get("modo", "locale"))
	if modo == "tv":
		modo = "locale"   # i telefoni si ricollegano solo aprendo una nuova stanza
		for g in m.s.giocatori.size():
			pass
	registro = d.get("registro", [])
	codice_partita = str(d.get("codice", codice_partita))
	guida = null
	_entra_gioco()

func _chiedi_codice() -> void:
	var c := _pagina()
	var W := _dim().x
	var H := _dim().y
	var p := UI.pannello(UI.CARTA, Color.TRANSPARENT, 0, 18, true)
	UI.metti(c, p, Rect2(W / 2 - 360, H / 2 - 170, 720, 340))
	UI.metti(c, UI.titolo("RIPRENDI CON UN CODICE", 30), Rect2(W / 2 - 330, H / 2 - 150, 660, 40))
	UI.metti(c, UI.testo("Scrivi il codice di 6 lettere della partita (lo trovi nel Menu durante il gioco).", 22, UI.GRIGIO), Rect2(W / 2 - 330, H / 2 - 100, 660, 60))
	var le := LineEdit.new()
	le.max_length = 6
	le.placeholder_text = "ABCDEF"
	UI.metti(c, le, Rect2(W / 2 - 330, H / 2 - 30, 660, 60))
	UI.metti(c, UI.bottone("Indietro", _menu, 24), Rect2(W / 2 - 330, H / 2 + 70, 240, 60))
	UI.metti(c, UI.bottone("Carica", func(): _carica_codice(le.text.strip_edges().to_upper()), 26, UI.LIME), Rect2(W / 2 + 90, H / 2 + 70, 240, 60))

func _carica_codice(cod: String) -> void:
	if cod.length() != 6:
		return
	if not rete.web:
		errore = "Il caricamento online funziona nella versione web."
		_menu()
		return
	rete.chiedi_campionato(cod)

# ---------------------------------------------------------------- menu in partita, consiglio
func _menu_partita() -> void:
	var f := tav._finestra(Vector2(640, 600))
	var r: Rect2 = f.get_meta("r")
	UI.metti(f, UI.titolo("MENU", 30), Rect2(24, 18, 400, 40))
	UI.metti(f, UI.testo("Codice della partita: %s\nCon questo codice la riprendi da qualsiasi dispositivo (menu iniziale, «Riprendi con un codice»)." % codice_partita, 21, UI.GRIGIO), Rect2(24, 64, r.size.x - 48, 90))
	var y := 170.0
	var voci := [["Riprendi a giocare", func(): tav.chiudi()], ["Regolamento", func(): tav.chiudi(); _regole()],
		["Schermo intero", func(): rete.schermo_intero(); tav.chiudi()], ["Scarica il LOG della partita", func(): _scarica_log()],
		["Torna al menu iniziale", func(): tav.chiudi(); rete.chiudi(); _menu()]]
	for v in voci:
		UI.metti(f, UI.bottone(v[0], v[1], 24), Rect2(24, y, r.size.x - 48, 62))
		y += 74

func _consiglio() -> void:
	if m == null or not tav._mio_turno():
		return
	var c := IA.consiglio(m)
	if c.is_empty():
		return
	tav.aiuto_k = int(c.k)
	tav.aggiorna(m)
	var f := tav._finestra(Vector2(640, 300))
	UI.metti(f, UI.titolo("CONSIGLIO", 28), Rect2(24, 18, 500, 36))
	UI.metti(f, UI.testo("%s\n%s" % [c.t, c.perche], 23), Rect2(24, 64, 592, 150))
	UI.metti(f, UI.bottone("Va bene", func(): tav.chiudi(), 24), Rect2(420, 226, 196, 56))

func _scarica_log() -> void:
	if m == null:
		return
	var d := {"gioco": "Bios: Megafauna 2a ed. - " + {"dente": "Dente e Artiglio", "achterbahn": "Achterbahn", "marte": "Solitario su Marte", "venere": "Venere"}.get(str(m.s.get("gioco", "dente")), ""), "data": Time.get_datetime_string_from_system(),
		"giocatori": m.s.giocatori.map(func(p): return {"col": p.col, "nome": p.nome, "ia": p.ia, "liv": p.liv}),
		"decisioni": registro, "classifica": m.s.get("classifica", []), "storia": m.s.storia, "finale": m.salva_stato()}
	if m.s.get("campagna", false):
		d.risultato_campagna = _risultato_campagna()
	var dove := rete.scarica("bios_log_%s.json" % codice_partita, JSON.stringify(d, " "))
	if dove != "":
		print("LOG salvato in ", dove)

## Riassunto per continuare la campagna (Bios: Origins): punti e specie sopravvissute di ogni phylum.
func _risultato_campagna() -> Array:
	var a := []
	for g in m.s.giocatori.size():
		var p: Dictionary = m.s.giocatori[g]
		var sp_ris := {}
		for f in p.specie:
			var sp: Dictionary = p.specie[f]
			var mut := []
			for mm in sp.mut:
				mut.append(m.nome_mut(mm))
			sp_ris[Motore.NOME_FORMA[f]] = {"in_mappa": m.conta_mappa(g, f), "organi_basali": sp.bas, "mutazioni": mut,
				"emozioni": m.emozioni(sp).map(func(c): return Motore.EMOZIONE[c]), "linguaggio": m.ha_linguaggio(sp), "strumenti": sp.str, "taglia": m.taglia(sp)}
		a.append({"nome": p.nome, "phylum": Motore.PHYLUM[p.col], "punti": int(m.punti(g).totale), "lazzaro": p.lazzaro, "specie": sp_ris})
	return a

# ---------------------------------------------------------------- fine partita e replay
func _fine() -> void:
	schermata = "fine"
	rete.salva("bios_partita", "")
	salvata = ""
	var c := _pagina()
	var W := _dim().x
	var H := _dim().y
	var cl: Array = m.s.classifica
	var p := UI.pannello(UI.CARTA, Color.TRANSPARENT, 0, 18, true)
	var pw := minf(W - 60, 1500)
	var ph := minf(H - 60, 900)
	var px := (W - pw) / 2
	var py := (H - ph) / 2
	UI.metti(c, p, Rect2(px, py, pw, ph))
	var vin: Dictionary = m.s.giocatori[int(cl[0].g)]
	var titolo_fine := ("VINCE %s" % vin.nome).to_upper()
	var vd := str(m.s.get("verdetto", ""))
	if vd.begins_with("Sconfitta"):
		titolo_fine = "PARTITA PERSA"
	elif vd.begins_with("Nessuno"):
		titolo_fine = "NESSUN VINCITORE"
	elif vd.begins_with("Vittoria decisiva"):
		titolo_fine = "VITTORIA DECISIVA"
	elif vd.begins_with("Vittoria"):
		titolo_fine = "VITTORIA"
	UI.metti(c, UI.titolo(titolo_fine, 40, UI.GIOCATORE[vin.col] if vin.col != "W" else UI.INCHIOSTRO), Rect2(px + 30, py + 24, pw - 60, 52))
	var perche: String = {"linguaggio": "Un phylum ha acquisito il linguaggio.", "serra": "Effetto serra galoppante: l'atmosfera è piena, la partita finisce.", "chicxulub": "La cometa di Chicxulub chiude il Cenozoico.", "mari": "I mari sono evaporati.", "pianta": "La pianta si è estinta."}.get(m.s.perche, "L'ultima era è finita: conteggio finale.")
	if m.s.has("verdetto"):
		perche += " " + str(m.s.verdetto)
	UI.metti(c, UI.testo(perche, 21, UI.GRIGIO), Rect2(px + 30, py + 78, pw - 60, 58))
	var cols := ["", "Fossili", "Archivio", "In mappa", "Ospiti", "Emozioni", "Linguaggio", "Tableau", "Totale"]
	var keys := ["", "fossili", "archivio", "mappa", "ospiti", "emozioni", "linguaggio", "tableau", "totale"]
	if m.s.get("campagna", false):
		cols.insert(8, "Genesis")
		keys.insert(8, "campagna")
	var cw := (pw - 60) / cols.size()
	var y := py + 140
	for i in cols.size():
		var l := UI.testo(cols[i], 22, UI.INCHIOSTRO, UI.font_cond_b, false)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UI.metti(c, l, Rect2(px + 30 + i * cw, y, cw, 30))
	y += 40
	for d in cl:
		var pg: Dictionary = m.s.giocatori[int(d.g)]
		var b := UI.pannello(UI.GIOCATORE[pg.col], Color(0, 0, 0, 0.3), 1, 10, false)
		UI.metti(c, b, Rect2(px + 30, y, pw - 60, 50))
		for i in cols.size():
			var t: String = pg.nome if i == 0 else str(int(d.get(keys[i], 0)))
			var l2 := UI.testo(t, 24, UI.TESTO_SU[pg.col], UI.font_cond_b, false)
			l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			UI.metti(c, l2, Rect2(px + 30 + i * cw, y + 10, cw, 32))
		y += 58
	# andamento della popolazione
	var gr := Disegno.new(_grafico)
	UI.metti(c, gr, Rect2(px + 30, y + 16, pw - 60, py + ph - y - 130))
	var by := py + ph - 86
	var bw := (pw - 60 - 3 * 16) / 4.0
	var fs := 22 if bw >= 260 else 18
	var trilogia: bool = bool(scelte.get("trilogia", false)) and m.s.get("campagna", false)
	if trilogia:
		bw = (pw - 60 - 4 * 16) / 5.0
		fs = 20 if bw >= 240 else 16
	UI.metti(c, UI.bottone("Menu", func(): rete.chiudi(); _menu(), fs), Rect2(px + 30, by, bw, 60))
	UI.metti(c, UI.bottone("Rivedi il tabellone", _rivedi_tabellone, fs, UI.OCRA), Rect2(px + 30 + (bw + 16), by, bw, 60))
	UI.metti(c, UI.bottone("Replay della partita", _avvia_replay, fs, UI.OCRA), Rect2(px + 30 + 2 * (bw + 16), by, bw, 60))
	UI.metti(c, UI.bottone("Scarica il risultato" if m.s.get("campagna", false) else "Scarica il LOG per l'IA", _scarica_log, fs, UI.LIME), Rect2(px + 30 + 3 * (bw + 16), by, bw, 60))
	if trilogia:
		UI.metti(c, UI.bottone("Continua in Bios: Origins", _verso_origins, fs, UI.LIME), Rect2(px + 30 + 4 * (bw + 16), by, bw, 60))

# il tabellone a fine partita: si parte dallo stato finale e si può sfogliare turno per turno
func _applica_storia(copia, x: Dictionary) -> void:
	for k in copia.s.esagoni.size():
		copia.s.esagoni[k].P = []
		copia.s.esagoni[k].E = []
		copia.s.esagoni[k].C = []
		for cr in x.mappa[k]:
			copia.s.esagoni[k][cr[2]].append({"g": int(cr[0]), "f": cr[1], "p": false})
		if x.has("geo"):
			var gg: Array = x.geo[k]
			copia.s.esagoni[k].q = int(gg[0])
			copia.s.esagoni[k].r = int(gg[1])
			copia.s.esagoni[k].d = str(gg[2])
			copia.s.esagoni[k].cop = bool(gg[3])
	if x.has("ris"):
		copia.s.ris = x.ris.duplicate()

func _animali_finali(c: Control, r: Rect2) -> void:
	tav.m = m
	tav.W = _dim().x
	tav.H = _dim().y
	var tit := UI.testo("ANIMALI A FINE PARTITA · tocca un giocatore per le sue carte", 17, UI.CARTA, UI.font_cond_b, false)
	tit.clip_text = true
	UI.metti(c, tit, Rect2(r.position.x, r.position.y - 4, r.size.x, 24))
	var ordine := []
	for d in m.s.classifica:
		ordine.append(int(d.g))
	var n := ordine.size()
	var y0 := r.position.y + 24
	var h := (r.end.y - y0 - (n - 1) * 8) / n
	for g in ordine:
		var p: Dictionary = m.s.giocatori[g]
		var col: String = p.col
		var rr := Rect2(r.position.x, y0, r.size.x, h)
		UI.metti(c, UI.pannello(UI.CARTA, Color.TRANSPARENT, 0, 12, true), rr)
		UI.metti(c, UI.pannello(UI.GIOCATORE[col], Color.TRANSPARENT, 0, 10, false), Rect2(rr.position, Vector2(rr.size.x, 36)))
		var nm := UI.testo("%s · %s" % [p.nome, Motore.PHYLUM[col]], 20, UI.TESTO_SU[col], UI.font_cond_b, false)
		nm.clip_text = true
		UI.metti(c, nm, Rect2(rr.position.x + 10, rr.position.y + 4, rr.size.x - 120, 30))
		var pt := UI.testo("%d punti" % int(m.punti(g).totale), 20, UI.TESTO_SU[col], UI.font_cond_b, false)
		pt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		UI.metti(c, pt, Rect2(rr.end.x - 110, rr.position.y + 4, 100, 30))
		var y := rr.position.y + 40
		var righe: int = maxi(1, p.specie.size())
		var rh := minf(62, (rr.end.y - y - 6) / righe)
		if p.specie.is_empty():
			UI.metti(c, UI.testo("Nessuna specie in vita", 17, UI.GRIGIO, UI.font_cond, false), Rect2(rr.position.x + 12, y, rr.size.x - 24, 24))
		for f in Motore.FORME:
			if p.specie.get(f) == null:
				continue
			UI.metti(c, Disegno.new(tav._disegna_specie.bind(g, f, rh)), Rect2(rr.position.x + 8, y, rr.size.x - 16, rh))
			y += rh
		var bt := Button.new()
		bt.flat = true
		bt.focus_mode = FOCUS_NONE
		var gg: int = g
		bt.pressed.connect(func(): tav.tableau(gg))
		UI.metti(c, bt, rr)
		y0 += h + 8
	# le finestre del tableau si aprono sopra questa pagina
	if not _strato_tav:
		_strato_tav = tav.strato
	var ov := Control.new()
	ov.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ov.z_index = 50
	c.add_child(ov)
	tav.strato = ov

func _rivedi_tabellone() -> void:
	schermata = "tabellone"
	var c := _pagina("oceano.webp")
	var W := _dim().x
	var H := _dim().y
	# colonna destra: gli animali di ogni giocatore come sono a fine partita
	var colw := clampf(W * 0.3, 300, 520)
	var mp := Mappa.new()
	UI.metti(c, mp, Rect2(0, 60, W - colw - 10, H - 140))
	_animali_finali(c, Rect2(W - colw - 10, 60, colw, H - 140))
	var finale = m.copia()
	var copia = m.copia()
	mp.azzera_animazioni()
	mp.imposta(copia)
	var st: Array = m.s.storia
	var et := UI.titolo("", 30, UI.CARTA)
	UI.metti(c, et, Rect2(30, 14, W - 60, 40))
	var idx := [st.size()]  # st.size() = stato finale
	var mostra := func():
		if idx[0] >= st.size():
			copia.s = finale.s.duplicate(true)
			var pop := []
			for d in m.s.classifica:
				pop.append("%s %d" % [m.s.giocatori[int(d.g)].nome, int(d.totale)])
			et.text = "TABELLONE FINALE   ·   " + "   ".join(pop)
		else:
			var x: Dictionary = st[idx[0]]
			_applica_storia(copia, x)
			var pop2 := []
			for g in m.s.giocatori.size():
				pop2.append("%s %d" % [m.s.giocatori[g].nome, int(x.pop[g])])
			et.text = "TURNO %d   ·   %s" % [int(x.turno), "   ".join(pop2)]
		mp.imposta(copia)
	mostra.call()
	var bw := minf(240.0, (W - 40 - 3 * 16) / 4.0)
	var fs := 22 if bw >= 200 else 17
	var by := H - 72
	UI.metti(c, UI.bottone("Risultati", func(): _fine(), fs), Rect2(20, by, bw, 56))
	UI.metti(c, UI.bottone("Turno precedente", func():
		idx[0] = maxi(0, idx[0] - 1)
		mostra.call(), fs, UI.OCRA), Rect2(W / 2 - bw - 8, by, bw, 56))
	UI.metti(c, UI.bottone("Turno successivo", func():
		idx[0] = mini(st.size(), idx[0] + 1)
		mostra.call(), fs, UI.OCRA), Rect2(W / 2 + 8, by, bw, 56))
	UI.metti(c, UI.bottone("Stato finale", func():
		idx[0] = st.size()
		mostra.call(), fs, UI.LIME), Rect2(W - 20 - bw, by, bw, 56))

func _grafico(cv: Control) -> void:
	var st: Array = m.s.storia
	if st.size() < 2:
		return
	var sz := cv.size
	cv.draw_rect(Rect2(Vector2.ZERO, sz), Color(1, 1, 1, 0.5))
	var mx := 1
	for x in st:
		for v in x.pop:
			mx = maxi(mx, int(v))
	cv.draw_string(UI.font_cond_b, Vector2(10, 24), "Popolazione turno per turno", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, UI.INCHIOSTRO)
	for g in m.s.giocatori.size():
		var pts := PackedVector2Array()
		for i in st.size():
			pts.append(Vector2(40 + (sz.x - 60) * i / (st.size() - 1), sz.y - 20 - (sz.y - 50) * float(st[i].pop[g]) / mx))
		var col: Color = UI.GIOCATORE[m.s.giocatori[g].col]
		if m.s.giocatori[g].col == "W":
			col = Color(0.6, 0.58, 0.5)
		cv.draw_polyline(pts, col, 4.0, true)

## Replay continuo: la mappa passa da un turno all'altro senza fermarsi.
func _avvia_replay() -> void:
	if m.s.storia.size() < 2:
		return
	schermata = "replay"
	var c := _pagina("oceano.webp")
	var mp := Mappa.new()
	var W := _dim().x
	var H := _dim().y
	UI.metti(c, mp, Rect2(0, 60, W, H - 140))
	var copia := m.copia()
	mp.imposta(copia)
	var et := UI.titolo("", 32, UI.CARTA)
	UI.metti(c, et, Rect2(30, 14, W - 60, 40))
	UI.metti(c, UI.bottone("Fine replay", func(): _fine(), 24), Rect2(W - 240, H - 72, 220, 56))
	var st: Array = m.s.storia
	# replay continuo: ricomincia da capo finché non lo si chiude
	while schermata == "replay":
		for i in st.size():
			if schermata != "replay":
				return
			var x: Dictionary = st[i]
			_applica_storia(copia, x)
			var pop := []
			for g in m.s.giocatori.size():
				pop.append("%s %d" % [m.s.giocatori[g].nome, int(x.pop[g])])
			et.text = "TURNO %d   ·   %s" % [int(x.turno), "   ".join(pop)]
			mp.imposta(copia)  # anima cratoni e creeple fra un turno e l'altro
			await get_tree().create_timer(1.1).timeout
		await get_tree().create_timer(1.2).timeout

# ---------------------------------------------------------------- regolamento e tutorial
func _regole() -> void:
	var r := Regole.new()
	r.chiudi.connect(func(): r.queue_free())
	r.z_index = 300
	add_child(r)

func _tutorial(gioco := "dente") -> void:
	modo = "tutorial"
	m = Motore.new()
	m.nuova({"giocatori": [{"col": "W", "nome": "Tu", "ia": false}, {"col": "B", "nome": "Blatta", "ia": true, "liv": 1}], "seme": 4242 if gioco == "dente" else 777, "gioco": gioco})
	registro = []
	guida = Guida.new()
	_entra_gioco()
