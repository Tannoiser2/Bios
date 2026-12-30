class_name OriGuida
extends RefCounted
## La guida del tutorial di Bios: Origins: spiega ogni fase la prima volta che capita,
## consiglia la mossa (la stessa che sceglierebbe l'IA esperta) e dice perché.

const D = preload("res://scripts/origins/ori_dati.gd")

const INTRO := [
	["Benvenuto in Bios: Origins", "In questo tutorial guidi i Sapiens (il colore nero) contro due IA facili, per tutta la partita: dall'uscita dall'Africa fino alla cometa di Halley.\n\nNon devi sapere niente in anticipo. A ogni decisione la guida, nel riquadro scuro in basso a destra, ti spiega cosa stai facendo e ti consiglia una mossa: il bottone consigliato è colorato d'oro, e se il consiglio è un punto della mappa o un'idea del mercato lo vedi cerchiato di verde.\n\nPuoi seguire il consiglio o fare di testa tua: la partita è vera."],
	["Come si vince", "Alla fine ognuno calcola tre punteggi e tiene il migliore:\n• culturale (misticismo, impronta, energia e i gettoni della cometa I);\n• politico (le tue città sulla mappa, metallurgia, immunologia e i gettoni della cometa II);\n• industriale (le fondazioni senza dissidenti, marittimo, informazione e i gettoni della cometa III).\n\nPer farli crescere servono tre cose: diffondere i migranti e fondare città, avere anziani (pedine sapienti) per vincere le carte sfida, e tenere a bada il caos, che crea dissidenti."],
	["Lo schermo", "• Al centro la mappa della Terra: si trascina con un dito o il mouse, si ingrandisce pizzicando o con la rotella. Toccando un esagono vedi cosa contiene.\n• In alto a destra il mazzo delle sfide: la carta in cima è quella che puoi conquistare (toccala per ingrandirla). Sotto c'è la filosofia.\n• Poi il mercato delle idee, dove gli anziani inventano nuove tecnologie.\n• Più in basso le schede dei giocatori: tocca la tua per vedere cervello, tecnologie e fondazioni.\n• In basso a sinistra le decisioni, in basso a destra la guida.\n\nTutto pronto: tocca «Inizia»."],
]

const INTRO_AV := [
	["Il gioco avanzato", "Questo tutorial usa il gioco avanzato: tutto quello del gioco base, più le invenzioni e gli emissari.\n\n• Quando inventi un'idea, dopo l'Eureka puoi tenerla nel tableau come invenzione, se hai i requisiti scritti accanto a «REQ.» (la menopausa, cioè al massimo 2 emozioni, una tecnologia o una città su un tipo di risorsa) e se uno dei due versi della carta è del colore della tua classe dirigente.\n• Le invenzioni sono carte azione in più: le usi nelle attività dopo la placca della specie. Se ne tengono al massimo quante la tua informazione.\n• Le idee che non tieni finiscono nella tradizione: scienza e pseudoscienza le possono ripescare.\n• Con l'esogamia metti un tuo emissario sulle invenzioni degli altri: ogni volta che le usano tu ricevi una negoziazione, e l'emissario conta come un anziano nelle aste."],
]

const FASI := {
	"invenzione": ["Le invenzioni", "Questa è una tua invenzione: dopo la placca della specie usi anche le idee che hai inventato, dalla più vecchia alla più recente, con le stesse regole delle fondazioni (al massimo un'azione per carta). Se sulla carta c'è l'emissario di un avversario, quando la usi lui riceve una negoziazione. Nelle rivoluzioni le invenzioni che hanno un verso del colore della nuova classe dirigente passano con lei, le altre finiscono nella tradizione."],

	"sfida": ["La sfida agli dei", "Ogni turno comincia qui. Se hai almeno un anziano puoi sfidare gli dei per la carta in cima al mazzo: si applicano a tutti i suoi due eventi, poi c'è un'asta in cui si offrono anziani. Chi vince prende l'Eureka (un progresso) e, se ha il requisito, mette la carta tra le sue fondazioni. Se in cima c'è una cometa puoi reclamarla: finisce l'epoca e si danno i gettoni vittoria. Puoi anche non sfidare e passare alle attività."],
	"offerta": ["L'asta", "Si fa un solo giro di offerte. Ogni anziano offerto vale 1; nelle carte religiose si aggiunge il misticismo, e chi ha la classe dirigente favorita dalla filosofia aggiunge 1. Gli anziani offerti dal vincitore si spendono (tornano nelle emozioni), quelli degli altri no. Non svenarti: gli anziani servono anche per inventare."],
	"piazza": ["La nuova fondazione", "Hai vinto la carta e la metti tra le tue fondazioni. Scegli il verso: la banda in alto decide la colonna (cultura, politica o industria). Se la colonna non è quella della tua classe dirigente c'è una rivoluzione quieta: i dissidenti vengono soppressi e la corona passa alla nuova colonna. Le carte della colonna dirigente sono le attività che userai ogni turno."],
	"clima": ["Un evento del clima", "La carta sposta un chip clima (raffreddamento, riscaldamento, foreste...). L'esagono dove lo metti diventa inabitabile e la città che c'era viene distrutta: conviene colpire gli avversari e lasciare libere le tue zone."],
	"filo": ["La filosofia", "La filosofia è il segnalino al centro del diagramma in alto a destra. In alto favorisce l'industria, a sinistra la politica, a destra la cultura. Chi ha la classe dirigente favorita vince più facilmente le aste; le caselle in fondo ai bracci bloccano un punteggio per tutti."],
	"bonus_e": ["Il bonus dell'energia", "L'energia arrivata a 6 o a 7 dà un avanzamento in un'altra tecnologia a tua scelta."],
	"attivita": ["Le attività", "Ora usi le carte della colonna della tua classe dirigente, dalla fondazione più recente fino alla placca della specie. Su ogni carta fai al massimo una delle azioni. Diffondere muove i migranti, Addomesticare, Coltivare e Prospezione li trasformano in città, Preghiera, Encefalizzare e Astrazione fanno crescere il cervello, Specializzare crea gli anziani. Le carte spente da un dissidente non si usano."],
	"bersaglio": ["Dove agire", "Scegli dove si applica l'azione: i punti possibili sono cerchiati di giallo sulla mappa (o elencati sotto). Toccane uno."],
	"spec": ["Specializzare", "Le pedine del Libero Arbitrio vanno sulle idee del mercato e diventano anziani. Gli anziani servono per offrire nelle aste e per inventare. Mettili sulle idee che vorrai inventare: la riga in basso chiede 1 anziano, quella in mezzo 2, quella in alto 3."],
	"inventa": ["Inventare", "Un'idea con abbastanza anziani (almeno uno tuo) si può inventare: chi inventa riceve l'Eureka, e lo ricevono anche gli altri giocatori che hanno anziani lì. Poi gli anziani tornano al Libero Arbitrio."],
	"neg": ["La negoziazione", "Un commercio è andato a buon fine: scegli il vantaggio, un progresso, una pedina al Libero Arbitrio o un dissidente tolto."],
}

const AZ_PERCHE := {
	"sp": "I migranti sparsi sulla mappa preparano le città: è da lì che vengono i punti politici e le risorse.",
	"dom": "Una città nuova vale punti politici (urbanizzazione) e allarga la tua presenza.",
	"cul": "Una città nuova vale punti politici (urbanizzazione) e allarga la tua presenza.",
	"pro": "Una città su un minerale vale punti e apre tecnologie potenti.",
	"lux": "Una città su un lusso vale punti politici.",
	"pre": "Il misticismo conta nel punteggio culturale e aiuta nelle aste delle carte religiose.",
	"enc": "Il vocabolario alimenta il Libero Arbitrio, da cui nascono gli anziani.",
	"abs": "Le pedine del Libero Arbitrio sono quelle che diventano anziani.",
	"art": "Riporta una pedina al Libero Arbitrio per farne un anziano.",
	"spe": "Gli anziani sono la moneta del gioco: aste e invenzioni.",
	"inv": "Un'invenzione ti dà subito l'Eureka.",
	"lib": "Più informazione vuol dire più anziani per ogni specializzazione e punti industriali.",
	"ele": "Cambiare classe dirigente cambia le carte che usi ogni turno.",
	"dem": "Spostare la filosofia verso la tua classe dirigente ti aiuta nelle aste.",
	"war": "Togliere spazio a un avversario e prendere il suo posto.",
	"pred": "Convertire un segnalino nemico senza combattere.",
	"ens": "Prendere un segnalino nemico grazie alle tue città.",
	"tra": "Il commercio dà una negoziazione a entrambi: un vantaggio sicuro.",
	"met": "Una città su un metallo vale punti politici e alza la metallurgia con il conseguente.",
	"exo": "Un emissario sulle invenzioni altrui ti porta negoziazioni e conta nelle aste.",
	"rac": "Togli all'avversario le negoziazioni che riceve dalle tue carte.",
	"sci": "Un'invenzione in più dalla tradizione.",
	"pse": "Un'invenzione in più dalla tradizione.",
}

## spiegazione della fase (titolo, testo)
static func fase(tipo: String) -> Array:
	return FASI.get(tipo, ["Decisione", "Scegli una delle opzioni."])

## il perché del consiglio
static func perche(m: OriMotore, k: int) -> String:
	var r: Dictionary = m.s.rich
	if r.is_empty() or k < 0 or k >= (r.opz as Array).size():
		return ""
	var x: Dictionary = r.opz[k]
	var g := int(r.g)
	var p: Dictionary = m.s.giocatori[g]
	match str(x.k):
		"sfida":
			return "Hai %d anzian%s: la carta in cima ti serve (Eureka e una fondazione nuova) e puoi vincerne l'asta." % [m.anziani(g), "o" if m.anziani(g) == 1 else "i"]
		"cometa":
			return "Reclamando la cometa chiudi l'epoca nel momento giusto per te: tieni la carta come presagio e si contano i gettoni vittoria."
		"glob":
			return "Con un presagio sposti la filosofia verso la tua classe dirigente: le prossime aste diventano più facili."
		"passa":
			if r.tipo == "sfida":
				return "Ora non conviene sfidare: la carta non ti serve abbastanza o non hai anziani per l'asta. Passa alle attività."
			if r.tipo == "offerta":
				return "Questa carta non vale gli anziani che dovresti spendere: lasciala agli altri e tieniti gli anziani."
			return "Meglio non fare niente qui."
		"offri":
			return "La carta vale per te circa questa offerta: di più sarebbe uno spreco di anziani, di meno rischieresti di perderla."
		"orienta":
			return "Con questo verso la carta va nella colonna che ti dà le attività più utili adesso."
		"az":
			var a := str(x.a).split(">")[0].split("*")[0]
			if x.has("em"):
				return "%s %s Attenzione: sulla carta c'è un emissario avversario, che riceverà una negoziazione." % [D.AZ_SPIEGA.get(a, ""), AZ_PERCHE.get(a, "")]
			var t: String = AZ_PERCHE.get(a, "")
			if t == "" and a.length() >= 2 and D.TECH.has(a.left(1)):
				t = "Una tecnologia in più: alza i tuoi punteggi e apre nuove possibilità."
			return "%s %s" % [D.AZ_SPIEGA.get(a, ""), t]
		"salta":
			return "Nessuna azione di questa carta migliora la tua posizione: saltala."
		"basta":
			return "Ti conviene fermarti qui e tenere le pedine rimaste."
		"sp":
			return "Questo spot ti avvicina a esagoni abitabili e liberi, dove poi potrai fondare città."
		"tr":
			return "Il bersaglio più debole tra quelli possibili."
		"urb":
			return "Qui la città è al sicuro e su una risorsa che puoi sfruttare."
		"spec":
			return "Un anziano su questa idea: potrai inventarla presto e intanto hai un anziano per le aste."
		"inv":
			return "Inventarla ora ti dà subito l'Eureka, e gli anziani tornano al Libero Arbitrio."
		"tech", "neg_t":
			return "È la tecnologia che ti serve di più adesso."
		"dest":
			return "Il chip clima finisce dove fa più danno agli altri e meno a te."
		"exo":
			return "Un emissario sull'invenzione di un avversario: ogni volta che lui la usa ricevi una negoziazione, e l'emissario conta come un anziano nelle aste e nelle elezioni."
		"rac":
			return "Cacci l'emissario: l'avversario non riceverà più negoziazioni quando usi questa carta."
		"sci":
			return "Recuperi dalla tradizione un'idea di cui hai i requisiti: diventa subito una tua invenzione."
		"filo":
			return "Così la filosofia favorisce la tua classe dirigente (%s)." % D.DISC_NOME[p.corona]
	return "Ho provato tutte le scelte in una simulazione: questa lascia la tua specie nella posizione migliore."
