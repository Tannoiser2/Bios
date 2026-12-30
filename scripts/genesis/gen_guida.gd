class_name GenGuida
extends RefCounted
## La guida del tutorial di Bios: Genesis: spiega ogni fase la prima volta che capita,
## consiglia la mossa (quella dell'IA esperta) e dice perché.

const INTRO := [
	["Benvenuto in Bios: Genesis", "Quattro miliardi di anni fa la Terra è una palla di roccia e acqua calda. Tu sei il Rosso, il metabolismo: la proprietà della vita che trasforma le molecole in energia. Giochi una partita intera contro due IA facili.\n\nA ogni decisione la guida, nel riquadro scuro in basso a destra, ti spiega cosa stai facendo e ti consiglia una mossa: il bottone consigliato è color oro, e se il consiglio riguarda un rifugio o un organismo lo vedi bordato di verde sul tabellone.\n\nPuoi seguire il consiglio o fare di testa tua: la partita è vera."],
	["Da molecole a organismi", "Si comincia con i bionti (le cupole del tuo colore) e i catalizzatori (i dischetti).\n• Metti i bionti sui rifugi: lì i dadi animano la manna e nasce la vita autocatalitica.\n• Con un doppio ai dadi il rifugio diventa un batterio: la vita darwiniana.\n• I batteri comprano mutazioni con i catalizzatori, e alla fine possono diventare macroorganismi, prima marini e poi terrestri.\n\nVince chi ha più punti: un punto per ogni cubetto e ogni bionte nei tuoi organismi, uno per ogni trofeo, e 6 o 12 punti per ogni macroorganismo."],
	["Lo schermo", "• A sinistra il tabellone: in alto gli eventi, poi le quattro righe delle terre (cosmo, oceano, costa, continente) con i rifugi e i mazzi delle mutazioni. Tocca un rifugio o un organismo per guardarlo da vicino.\n• A destra le schede dei giocatori con i loro organismi e catalizzatori: toccale per vedere tutto il tableau.\n• In basso a sinistra le decisioni, in basso a destra la guida.\n\nTutto pronto: tocca «Inizia»."],
]

const FASI := {
	"assegna": ["L'assegnazione", "È il tuo momento di piazzare. Puoi:\n• mettere un bionte su un rifugio di una terra attiva (le terre attive le decide l'evento): è il primo passo per creare la vita;\n• mettere catalizzatori come enzimi nelle caselle del rifugio: coprono le facce di morte dei dadi e proteggono la manna;\n• attaccare il tuo parassita a un organismo altrui per rubargli cubetti;\n• proteggere i tuoi organismi con antiossidanti per i picchi d'ossigeno;\n• spostare bionti con l'HGT.\nQuando hai finito tocca «Fine dell'assegnazione»."],
	"vita": ["La vita darwiniana", "Sul rifugio è uscito un doppio! Puoi prendere la placca come batterio: la manna organizzata e i bionti diventano i suoi cromosomi. Un batterio tira i dadi di Darwin ogni turno, guadagna catalizzatori e compra mutazioni: di solito conviene accettare."],
	"acquisti": ["Gli acquisti", "Ogni bionte in un organismo fa un acquisto, pagato con i catalizzatori del tableau:\n• una mutazione dalla cima di un mazzo, pagando il colore della carta;\n• la promozione di una mutazione, che aggiunge un cubetto;\n• il salto a macroorganismo marino, se il batterio ha i cubetti richiesti;\n• gli organi di un macroorganismo: con tutti gli organi approda sulla terraferma.\nDue catalizzatori uguali valgono uno di qualsiasi colore."],
	"gaia": ["L'Armageddon", "Quattro icone del clima uguali di fila: la Terra è al limite. Se tutti votano Gaia ognuno paga un catalizzatore e si continua; se qualcuno vota Medea la partita finisce subito e chi ha votato Medea perde metà dei punti."],
	"sbarco": ["L'oceano sovraffollato", "L'ecosistema marino ha già tre livelli: un nuovo arrivo farebbe estinguere il più lento. Il tuo macroorganismo può salvarsi approdando sulla terraferma, se paga gli organi che mancano."],
}

static func fase(tipo: String) -> Array:
	return FASI.get(tipo, ["Decisione", "Scegli una delle opzioni."])

static func perche(m: GenMotore, k: int) -> String:
	var r: Dictionary = m.s.rich
	if r.is_empty() or k < 0 or k >= (r.opz as Array).size():
		return ""
	var x: Dictionary = r.opz[k]
	match str(x.k):
		"bionte":
			return "Un bionte su questo rifugio tira due dadi in più nel rollo autocatalitico: è da qui che nasce il tuo primo batterio."
		"ritira":
			return "Il bionte qui rischia troppo: meglio riprenderlo e usarlo altrove."
		"enzima":
			return "L'enzima copre una faccia di morte del rifugio: i dadi faranno meno danni alla manna e ai bionti."
		"antiox":
			return "Un antiossidante protegge l'organismo nel prossimo picco d'ossigeno, evitando un'atrofia."
		"hgt":
			return "Spostare il bionte dove serve di più: ogni bionte in un organismo vale un acquisto e un punto."
		"parassita":
			return "Il parassita ruba cubetti all'ospite e li usa per i suoi dadi: punti per te, danni per l'avversario."
		"passa":
			if r.tipo == "assegna":
				return "Hai fatto quello che conveniva: le altre mosse costerebbero più di quanto rendono. Chiudi l'assegnazione."
			return "Tieni i catalizzatori rimasti per il prossimo turno: gli acquisti possibili non valgono la spesa."
		"si":
			if r.tipo == "vita":
				return "Un batterio è vita darwiniana: tira i dadi di Darwin, guadagna catalizzatori e può comprare mutazioni. Accetta!"
			return "Approdare salva il tuo macroorganismo dall'estinzione e conquista un nuovo ecosistema."
		"no":
			return "Conviene aspettare: per ora resta dove sei."
		"gaia":
			return "Con Gaia la partita continua pagando un solo catalizzatore: con Medea perderesti metà dei punti."
		"medea":
			return "Sei così avanti che chiudere ora la partita ti conviene, anche perdendo metà dei punti."
		"mut":
			return "Questa mutazione aggiunge cubetti al batterio: più dadi di Darwin, più catalizzatori e più punti."
		"sesso":
			return "Rimescolare il mazzo porta in cima una mutazione migliore per te."
		"promuovi":
			return "La promozione aggiunge un cubetto e un'abilità: rende di più di una mutazione nuova."
		"macro":
			return "Diventare un macroorganismo vale 6 punti (12 al vertice della catena) ed è il grande salto della partita."
		"organo":
			return "Ogni organo avvicina lo sbarco sulla terraferma, dove gli ecosistemi sono liberi."
		"rq_osp", "rq_biont", "rq_par":
			return "La Regina Rossa: la corsa agli armamenti tra parassita e ospite, qui la vinci tu."
	return "Ho provato le scelte in una simulazione: questa lascia i tuoi organismi nella posizione migliore."
