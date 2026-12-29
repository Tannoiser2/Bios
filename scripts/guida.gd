class_name Guida
extends RefCounted
## Tutorial a turni guidati: nei primi tre turni si gioca la mossa evidenziata, con la spiegazione
## di ogni passaggio; poi si gioca liberamente con un suggerimento quando arriva qualcosa di nuovo.

const TURNI_GUIDATI := 3
var consigliata := -1
var visti := {}
var _ultimo := ""

func guidato(m: Motore) -> bool:
	return int(m.s.turno) <= TURNI_GUIDATI

func permetti(m: Motore, k: int) -> bool:
	if not guidato(m) or consigliata < 0:
		return true
	return k == consigliata

func mostra_avviso(t: Tavolo) -> void:
	_bolla(t, "Mossa evidenziata", "Nei primi turni del tutorial gioca la mossa evidenziata in verde: così vedi passo passo come funziona. Dal turno %d sarai libero di scegliere." % (TURNI_GUIDATI + 1))

## Chiamata dopo ogni scelta: se tocca a te, prepara la mossa consigliata e la spiegazione.
func passo(m: Motore, t: Tavolo) -> void:
	consigliata = -1
	var r: Dictionary = m.s.rich
	if r.is_empty() or m.s.giocatori[int(r.g)].ia:
		return
	var c := IA.consiglio(m)
	if c.is_empty():
		return
	consigliata = int(c.k)
	t.aiuto_k = consigliata
	t.aggiorna(m)
	var chiave := _argomento(m, r, r.opz[consigliata])
	if chiave == "" or visti.has(chiave):
		if guidato(m):
			var sc: Dictionary = r.opz[consigliata]
			_bolla(t, "Mossa consigliata", "%s\n%s" % [sc.t, c.perche])
		return
	visti[chiave] = true
	var tx: Array = TESTI[chiave]
	_bolla(t, tx[0], tx[1] + ("\n\nMossa evidenziata: " + str(r.opz[consigliata].t) if guidato(m) else ""))

func _argomento(m: Motore, r: Dictionary, o: Dictionary) -> String:
	var t := int(m.s.turno)
	if r.tipo == "azione":
		if not visti.has("inizio"):
			return "inizio"
		if o.k == "muta":
			return "muta"
		if o.k == "popola":
			return "popola"
		if o.k == "promuovi":
			return "speciazione" if o.spec != "" else "promuovi"
		if t >= 2 and not visti.has("eventi") and int(m.s.carta) > 0:
			return "eventi"
		if t >= 4 and not visti.has("emozioni"):
			return "emozioni"
		return ""
	if r.tipo == "disperdi":
		if not visti.has("disperdi"):
			return "disperdi"
		if o.get("esito", "") == "vince" and not visti.has("contesa"):
			return "contesa"
		if o.get("r", "") == "C" and not visti.has("carnivoro"):
			return "carnivoro"
		return ""
	if r.tipo == "atrofia":
		return "atrofia"
	if r.tipo == "malattia":
		return "malattia"
	if r.tipo == "madre":
		return "madre"
	if r.tipo == "neotenia":
		return "neotenia"
	if r.tipo == "endotermo":
		return "endotermo"
	if r.tipo == "strumento":
		return "strumento"
	return ""

func _bolla(t: Tavolo, titolo: String, testo: String) -> void:
	# nella colonna di sinistra, sotto le decisioni: la mappa resta libera
	var w := t._ri.position.x - 20
	var fs := 20
	var h := 96.0 + UI.font_txt.get_multiline_string_size(testo, HORIZONTAL_ALIGNMENT_LEFT, w - 40, fs).y
	while h > t.H * 0.5 and fs > 15:
		fs -= 1
		h = 96.0 + UI.font_txt.get_multiline_string_size(testo, HORIZONTAL_ALIGNMENT_LEFT, w - 40, fs).y
	var p := UI.pannello(Color(0.99, 0.97, 0.9), UI.LIME, 4, 16, true)
	UI.metti(t.strato, p, Rect2(8, t.H - 160 - h - 56, w, h + 56))
	UI.metti(p, UI.titolo(titolo.to_upper(), 22), Rect2(20, 14, w - 40, 30))
	UI.metti(p, UI.testo(testo, fs), Rect2(20, 50, w - 40, h - 40))
	var b := UI.bottone("Ho capito", func(): p.queue_free(), 22, UI.LIME)
	UI.metti(p, b, Rect2(w - 200, h + 2, 180, 46))

const TESTI := {
	"inizio": ["Benvenuto nell'Ordoviciano", "Sei i Vertebrati (Bianco). Il tuo archetipo, la cupola bianca, vive su Gondwana. A destra vedi le schede dei phylum; in basso l'esposizione delle mutazioni, che costano 0, 2, 4, 6 e 8. Ogni turno hai 2 azioni: mutare, promuovere, popolare, neotenia. Il costo delle mutazioni che una specie prende in un turno non può superare i suoi creeple non nati: all'inizio ne hai 6."],
	"muta": ["Mutare", "Prendi una carta dall'esposizione e mettila nel tableau di una specie. Porta con sé uno o due organi extra (i cubetti con il +). Gli organi fanno vincere le contese: giallo e rosso per il «corridore» del bioma quando c'è un carnivoro, verde per l'umidità, blu per avere più figli e più punti di dispersione, bianco per resistere al mutageno."],
	"popola": ["Popolare", "Un non nato più uno per ogni organo blu passano fra i «nuovi nati»: nella fase di dispersione li metterai in mappa partendo da una madre della stessa forma. I creeple in mappa sono punti alla fine e decidono i fossili di fine era."],
	"promuovi": ["Promuovere", "Giri una mutazione sul lato promosso scegliendo uno dei due orientamenti. Gli organi extra del lato non promosso diventano organi basali del genotipo: non li perderai più con le radiazioni, ma contano per il limite del mutageno e se ne perdi uno la specie si estingue. Il nuovo orientamento può dare altri organi extra e mezze faccine di emozione."],
	"speciazione": ["Nuova specie", "Se l'orientamento mostra una sagoma (nuotatore, volatore, scavatore, corazzato) nasce una nuova specie: la carta diventa il suo genotipo, eredita gli organi basali della madre e uno dei creeple della madre viene sostituito da quello nuovo. Le forme diverse vivono in biomi diversi e sono prede di predatori diversi."],
	"disperdi": ["Dispersione", "Ogni nuovo nato parte da una madre della stessa forma (anche in pericolo o appena piazzata) e si muove con i suoi punti di dispersione: 1 più un punto per organo blu. Entrare in un bioma costa 1 o 2 punti secondo la tabella; le coste permettono la zattera verso ovest. Poi scegli: erbivoro (parte bassa dell'esagono) o carnivoro (parte alta). Verde = posto libero, giallo = vinci la contesa, rosso = la perdi."],
	"contesa": ["Contese", "Ogni bioma regge un solo erbivoro e un solo carnivoro. Fra due erbivori perde: quello mangiabile dal carnivoro presente, poi chi ha meno organi del colore corridore (se c'è un carnivoro), poi chi ha meno organi verdi, infine chi ha il numero scheletrico più alto. Il perdente finisce in pericolo (sdraiato) e, se può, diventa carnivoro sul vincitore."],
	"carnivoro": ["Carnivori", "Un carnivoro deve avere una preda adatta: un erbivoro della sua stessa forma oppure un archetipo, mai della sua stessa specie. I carnivori non uccidono le prede (sono migliaia di individui): vivono finché la preda resta. Fra due carnivori perde chi ha meno organi corridore, poi il numero scheletrico più basso."],
	"eventi": ["Eventi", "Ogni turno si gira una carta evento: in alto c'è l'ordine di gioco del turno. Nel gioco Dente e Artiglio contano tre eventi: mutageno (troppi organi si perdono), radiazione (si perde un organo extra di certi colori) ed epidemia (la specie più numerosa perde metà dei creeple). Dopo 5 eventi finisce l'era."],
	"emozioni": ["Emozioni e linguaggio", "Le carte promosse hanno mezze faccine colorate: una testa (a destra) e una coda (a sinistra). Quando una testa combacia con la coda dello stesso colore nasce un'emozione: vale 1 punto e dimezza il costo delle mutazioni di quel colore. Tre emozioni di almeno due colori in una specie = linguaggio: 3 punti in più e la partita finisce."],
	"atrofia": ["Atrofia", "Un evento ti toglie organi. Scegli quale cubetto perdere: di solito conviene sacrificare l'organo su una carta poco utile. Una mutazione che resta senza organi extra si scarta, a meno che sia nella personalità. Perdere un organo basale fa estinguere la specie."],
	"malattia": ["Epidemia", "La tua specie è la più numerosa e perde metà dei creeple. Scegli chi muore: prima quelli già in pericolo, poi quelli meno utili."],
	"madre": ["Il primo della nuova specie", "Scegli quale creeple della specie madre diventa il primo della nuova specie. Conviene un posto dove la nuova forma può vivere: un nuotatore in mare o palude, un volatore in erbe o palude."],
	"neotenia": ["Neotenia", "Puoi togliere un organo basale da ogni specie: serve a stare sotto il limite del mutageno e a non estinguerti."],
	"endotermo": ["Endotermi", "Le specie con un organo bianco sono endoterme: se finiscono in pericolo possono spostarsi in un posto libero prima delle sepolture e salvarsi."],
	"strumento": ["Strumenti", "Un'emozione viola (curiosità) ti fa prendere uno strumento: il tuo carnivoro può cacciare la forma indicata e il tuo erbivoro diventa immangiabile per i carnivori di quella forma. Vale anche 1 punto."],
}
