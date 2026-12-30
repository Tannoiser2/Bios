class_name Guida
extends RefCounted
## Tutorial per l'intera partita. A ogni tua decisione il riquadro della guida (a destra, sotto le
## schede dei phylum) spiega che cosa sta succedendo, ti consiglia una mossa e ti dice perché,
## con i numeri della situazione. La mossa consigliata è evidenziata ma sei sempre libero di sceglierne un'altra.

var consigliata := -1
var visti := {}

func permetti(_m: Motore, _k: int) -> bool:
	return true

## Chiamata dopo ogni scelta: aggiorna il riquadro della guida.
func passo(m: Motore, t: Tavolo) -> void:
	consigliata = -1
	t.aiuto_k = -1
	var r: Dictionary = m.s.rich
	if m.s.fine:
		t.guida_dati = {"titolo": "Partita finita", "testo": "Guarda la classifica: per ogni phylum vedi da dove vengono i punti. Puoi rivedere la partita col replay o rigiocare il tutorial scegliendo mosse diverse."}
		return
	if r.is_empty():
		return
	var g := int(r.g)
	if m.s.giocatori[g].ia:
		t.guida_dati = {"titolo": "Tocca a %s" % m.s.giocatori[g].nome, "testo": "L'avversario sta decidendo. Segui le sue mosse sulla mappa e nel diario in basso a sinistra: anche lui deve far nascere creeple, disperderli e vincere le contese."}
		t.aggiorna(m)
		return
	var c := IA.consiglio(m)
	if c.is_empty():
		return
	consigliata = int(c.k)
	t.aiuto_k = consigliata
	var novita := ""
	var chiave := _argomento(m, r, r.opz[consigliata])
	if chiave != "" and not visti.has(chiave):
		visti[chiave] = true
		novita = TESTI[chiave][1]
	var titolo := FASE.get(r.tipo, "La tua scelta")
	if chiave != "" and novita != "":
		titolo = TESTI[chiave][0]
	t.guida_dati = {
		"titolo": titolo,
		"testo": novita if novita != "" else _promemoria(m, r),
		"consiglio": str(r.opz[consigliata].t),
		"perche": spiega(m, g, consigliata),
		"k": consigliata,
	}
	t.aggiorna(m)

const FASE := {
	"azione": "Le tue azioni", "disperdi": "Disperdi i nuovi nati", "atrofia": "Perdi un organo",
	"malattia": "Epidemia", "madre": "La nuova specie", "neotenia": "Neotenia",
	"endotermo": "Endotermi", "strumento": "Uno strumento", "seppellisci": "Sepolture",
	"medea": "Le scelte di Medea", "taglia": "La taglia",
}

func _promemoria(m: Motore, r: Dictionary) -> String:
	match r.tipo:
		"azione":
			return "Hai %d azioni in questo turno. Prendere carte dà organi, promuoverle li rende stabili e può creare nuove specie, popolare fa nascere i creeple che poi disperdi in mappa." % int(m.s.azioni)
		"disperdi":
			return "Sulla mappa: verde posto libero, giallo vinci la contesa, rosso la perdi. In basso nell'esagono gli erbivori, in alto i carnivori."
	return ""

## Il perché della mossa: confronta la situazione prima e dopo la scelta.
func spiega(m: Motore, g: int, k: int) -> String:
	var r: Dictionary = m.s.rich
	var o: Dictionary = r.opz[k]
	var prima := _foto(m, g)
	var c := m.copia()
	c.scegli(g, k)
	var dopo := _foto(c, g)
	var righe := []
	match o.k:
		"muta":
			if int(o.costo) == 0:
				righe.append("Costa 0: non consuma i non nati di questo turno.")
		"popola":
			righe.append("Fai nascere %d creeple: nella fase di dispersione li metterai in mappa. Ogni creeple in mappa vale 1 punto a fine partita e conta per i fossili di fine era." % (int(dopo.neo) - int(prima.neo)))
			if int(prima.mappa) <= 2:
				righe.append("Hai ancora pochi creeple in mappa: è il momento di crescere.")
		"promuovi":
			if str(o.spec) != "":
				righe.append("Nasce la specie dei %s: avrà 7 creeple suoi da far nascere, quindi molti più punti possibili, e può vivere dove gli altri non possono." % Motore.NOME_FORMA_PL[o.spec])
				righe.append(_dove_vive(o.spec))
			else:
				righe.append("Gli organi extra della carta diventano basali: non li perderai più con le radiazioni.")
		"neotenia":
			righe.append("Togli organi basali per stare sotto il limite del mutageno, che altrimenti potrebbe farti estinguere.")
		"taglia":
			righe.append("Cambi la taglia delle tue specie: una specie più grande si disperde più lontano (taglia più organi blu) e vince le contese di taglia; attento alle carte con una taglia massima bassa.")
		"cresce":
			righe.append("Crescendo guadagni un punto di dispersione e vinci le contese di taglia fra erbivori.")
		"cala":
			righe.append("Rimpicciolendo salvi le carte con una taglia massima bassa e ti avvicini alla taglia delle prede dei tuoi carnivori.")
		"medea":
			righe.append("Con la carta Medea decidi tu dove vanno i dischi del clima e a fine partita vale 1 punto, ma costa tutte le azioni del turno.")
		"pb":
			righe.append("I bianchi nelle nuvole cambiano l'albedo e il cuore verde del Verde; nell'atmosfera scaldano il clima.")
		"gun":
			righe.append("Il grilletto facile sposta tutti i dischi di quel colore: un colpo forte sul clima.")
		"passa":
			righe.append("Non c'è un'azione utile: conviene risparmiare i non nati.")
		"metti":
			var es := str(o.esito)
			var ruolo := "erbivoro" if o.r == "E" else "carnivoro"
			if es == "libero":
				righe.append("Lì non c'è un altro %s: il tuo creeple si stabilisce senza combattere." % ruolo)
			elif es == "vince":
				righe.append("C'è già un %s, ma con i tuoi organi vinci la contesa: il rivale finisce in pericolo." % ruolo)
			elif es == "perde":
				righe.append("Attenzione: lì perderesti la contesa. È consigliata solo perché le alternative sono peggiori.")
			if o.r == "C":
				righe.append("Da carnivoro vive sopra una preda adatta senza togliere posto agli erbivori.")
		"torna":
			righe.append("Nessun posto conviene: il creeple torna fra i non nati e potrai farlo nascere più avanti.")
	# organi guadagnati
	for col in ["Y", "R", "G", "B", "W"]:
		var d := int(dopo.org[col]) - int(prima.org[col])
		if d > 0:
			righe.append("+%d organo %s: %s" % [d, NOME_ORG[col], SERVE_ORG[col]])
	var de := int(dopo.emo) - int(prima.emo)
	if de > 0:
		righe.append("Forma %s: 1 punto e le mutazioni di quel colore costano la metà." % ("un'emozione" if de == 1 else "%d emozioni" % de))
	var dp := int(dopo.punti) - int(prima.punti)
	if dp > 0 and o.k != "popola":
		righe.append("Subito +%d %s." % [dp, "punto" if dp == 1 else "punti"])
	if righe.is_empty():
		match r.tipo:
			"madre":
				righe.append("Conviene un posto dove la nuova forma può vivere e non ha rivali vicini.")
			"atrofia":
				righe.append("È l'organo che ti serve meno in questo momento.")
			"malattia":
				righe.append("Così perdi i creeple meno importanti.")
			_:
				righe.append("È la scelta che ti lascia nella posizione migliore per il resto della partita.")
	return "\n".join(righe)

const NOME_ORG := {"Y": "giallo", "R": "rosso", "G": "verde", "B": "blu", "W": "bianco"}
const SERVE_ORG := {
	"Y": "fa vincere le contese in erbe e mare quando c'è un carnivoro.",
	"R": "fa vincere le contese in palude quando c'è un carnivoro.",
	"G": "fa vincere le contese fra erbivori senza carnivori.",
	"B": "un figlio e un punto di dispersione in più.",
	"W": "alza il limite del mutageno e rende endotermi.",
}

func _dove_vive(f: String) -> String:
	var sicuro := " A differenza degli archetipi, li possono mangiare solo carnivori della loro stessa forma."
	match f:
		"swimmer":
			return "I nuotatori sono gli unici che vivono in mare (e anche in palude)." + sicuro
		"flyer":
			return "I volatori attraversano il mare con poca spesa e vivono in erbe e palude." + sicuro
		"burrower", "armored":
			return "Vivono in erbe e palude come gli archetipi." + sicuro
	return ""

func _foto(m: Motore, g: int) -> Dictionary:
	var p: Dictionary = m.s.giocatori[g]
	var org := {"Y": 0, "R": 0, "G": 0, "B": 0, "W": 0}
	var emo := 0
	var neo := 0
	for f in p.specie:
		var sp: Dictionary = p.specie[f]
		for col in org:
			org[col] += m.organi(sp, col)
		emo += m.emozioni(sp).size()
		neo += int(sp.neo)
	return {"org": org, "emo": emo, "neo": neo, "mappa": m.creeple_in_mappa(g), "punti": int(m.punti(g).totale)}

func _argomento(m: Motore, r: Dictionary, o: Dictionary) -> String:
	var t := int(m.s.turno)
	if m.ach():
		if not visti.has("ach_inizio") and r.tipo == "azione":
			visti["inizio"] = true
			return "ach_inizio"
		if t >= 1 and not visti.has("serbatoio") and visti.has("ach_inizio") and r.tipo == "azione":
			return "serbatoio"
		if int(m.s.get("bio_carta", 0)) > 0 and not visti.has("biosfera"):
			return "biosfera"
		if r.tipo == "medea" and not visti.has("medea"):
			return "medea"
		if (r.tipo == "taglia" or o.get("k", "") == "taglia") and not visti.has("taglia"):
			return "taglia"
		if r.tipo == "disperdi" and not visti.has("dischi"):
			return "dischi"
	if r.tipo == "azione":
		if not visti.has("inizio"):
			return "inizio"
		if int(m.s.era) == 2 and not visti.has("era2"):
			return "era2"
		if t >= 2 and not visti.has("eventi"):
			return "eventi"
		if o.k == "muta":
			return "muta"
		if o.k == "popola":
			return "popola"
		if o.k == "promuovi":
			return "speciazione" if str(o.spec) != "" else "promuovi"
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
	if TESTI.has(r.tipo):
		return r.tipo
	return ""

const TESTI := {
	"inizio": ["Benvenuto nell'Ordoviciano", "Tu guidi i Vertebrati (bianco): la tua cupola è l'archetipo su Gondwana. Vince chi ha più punti dopo 11 turni: si fanno soprattutto con i creeple in mappa. Il turno ha 4 fasi (in alto): eventi, azioni, dispersione, sepolture. Ora fai 2 azioni. In basso le carte mutazione, che costano 0, 2, 4, 6 o 8 non nati."],
	"muta": ["Prendere una mutazione", "Tocca una carta in basso e scegli la specie: la carta porta uno o due organi (i cubetti col +). Gli organi decidono chi vince le contese per un posto in mappa. In un turno una specie non può spendere più dei suoi creeple non nati."],
	"popola": ["Popolare", "Fa nascere un creeple, più uno per ogni organo blu. I nuovi nati restano in attesa: li metti in mappa nella fase di dispersione, partendo da un tuo creeple della stessa forma."],
	"promuovi": ["Promuovere", "Tocca la scheda del tuo phylum: giri una carta sul lato promosso. I suoi organi diventano basali, cioè stabili, e il nuovo lato può dare altri organi e mezze faccine di emozione."],
	"speciazione": ["Una nuova specie", "Se il lato promosso mostra una sagoma (nuotatore, volatore, scavatore, corazzato) nasce una nuova specie con 7 creeple suoi. Più specie hai, più creeple puoi mettere in mappa: è il modo principale per fare punti."],
	"disperdi": ["Dispersione", "Ogni nuovo nato parte da un tuo creeple della stessa forma e si muove: entrare in un bioma costa 1 o 2 punti, e hai 1 punto più uno per organo blu. Ogni esagono ospita un erbivoro (in basso) e un carnivoro (in alto). Sulla mappa: verde posto libero, giallo vinci, rosso perdi."],
	"contesa": ["Contese", "Se due erbivori vogliono lo stesso esagono ne resta uno. Perde, nell'ordine: chi è mangiabile dal carnivoro presente, chi ha meno organi corridore (giallo in erbe e mare, rosso in palude), chi ha meno verdi, chi ha il numero scheletrico più alto. Chi perde va in pericolo e alle sepolture muore, se non trova di meglio."],
	"carnivoro": ["Carnivori", "Un carnivoro sta sopra una preda adatta: un erbivoro della sua stessa forma o un archetipo, mai della sua specie. Vive finché la preda resta lì, e non toglie posto agli erbivori."],
	"eventi": ["Eventi e sepolture", "A ogni turno si gira una carta evento (in alto a sinistra): dice l'ordine di gioco e cosa succede. Contano il mutageno (troppi organi e si perdono), la radiazione (si perde un organo di certi colori) e l'epidemia (la specie più numerosa perde metà dei creeple). A fine turno, nelle sepolture, i creeple in pericolo muoiono."],
	"era2": ["Seconda era", "È finita la prima era: chi aveva più creeple ha preso fossili, che valgono 1 punto l'uno. Ora mancano 5 eventi alla fine: conviene riempire la mappa e tenere i creeple al sicuro."],
	"emozioni": ["Emozioni e linguaggio", "Le carte promosse hanno mezze faccine colorate sui bordi. Se due mezze faccine dello stesso colore combaciano nasce un'emozione: 1 punto e mutazioni di quel colore a metà prezzo. Tre emozioni di almeno due colori in una specie danno il linguaggio: 3 punti e la partita finisce subito."],
	"atrofia": ["Perdi un organo", "Un evento ti toglie un organo: scegli quale cubetto sacrificare, di solito quello sulla carta meno utile. Se perdi un organo basale la specie si estingue."],
	"malattia": ["Epidemia", "La tua specie è la più numerosa e perde metà dei creeple. Scegli chi muore: prima quelli già in pericolo, poi quelli nei posti meno sicuri."],
	"madre": ["Il primo della nuova specie", "Scegli quale creeple della specie madre diventa il primo della nuova specie: meglio in un bioma dove la nuova forma può vivere."],
	"neotenia": ["Neotenia", "Puoi togliere un organo basale da ogni specie: serve a stare sotto il limite del mutageno."],
	"endotermo": ["Endotermi", "Le specie con un organo bianco possono salvare un creeple in pericolo spostandolo in un posto libero prima delle sepolture."],
	"ach_inizio": ["Benvenuto nel gioco completo", "Questa è la partita Achterbahn, le montagne russe: oltre alle regole del gioco base ci sono il clima, i continenti che vanno alla deriva, la taglia e Medea. Tu guidi i Vertebrati (bianco). Le azioni di questo turno dipendono dall'ossigeno nel pannello del clima accanto alla mappa: tocca il pannello per vedere il serbatoio grande."],
	"serbatoio": ["Il serbatoio del clima", "Tre riserve di dischi: l'ossigeno (verdi) dà le azioni ad Arancio, Nero e Bianco e il limite di organi al mutageno; le nuvole (bianchi) danno il limite del Verde; l'atmosfera (neri e bianchi) decide il clima e le azioni del Verde. Con 13 dischi nell'atmosfera la partita finisce per effetto serra."],
	"biosfera": ["La carta biosfera", "Accanto all'evento c'è una carta biosfera, pescata dal mazzo del clima attuale. Le sue frecce spostano dischi fra il serbatoio, la terraferma e le piattaforme al largo; l'icona in alto a destra dell'evento (deriva o cratere) colpisce il cratone in alto a sinistra della carta. Tocca le carte per ingrandirle."],
	"medea": ["Medea", "Hai la carta Medea: il supercattivo decide dove scendono e da dove salgono i dischi del clima. Metti foreste e ghiacci dove fanno male agli avversari e bene a te, e ricorda che il grilletto facile, con il Verde in gioco, ti costa la carta."],
	"taglia": ["La taglia", "Ogni specie ha un dado della taglia da 1 a 6. Con l'azione Taglia ogni specie cresce o rimpicciolisce di 1: più grande si disperde più lontano e vince le contese di taglia; a taglia 6 è endoterma. Ma le carte con una taglia massima più bassa si perdono."],
	"dischi": ["Foreste, montagne e ghiacci", "I dischi sulla mappa cambiano il bioma: verde foresta (ci vivono tutti tranne i nuotatori, corridore rosso), nero montagna e bianco ghiaccio (non ci vive nessuno). I nuotatori vivono anche nelle fioriture al largo. Le zattere partono solo nelle latitudini con il vento, nel suo verso."],
	"strumento": ["Uno strumento", "Un'emozione di curiosità ti fa prendere uno strumento: vale 1 punto, il tuo carnivoro può cacciare una forma in più e il tuo erbivoro diventa immangiabile per quella forma."],
}
