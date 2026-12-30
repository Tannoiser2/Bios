class_name Regole
extends Control
## Regolamento illustrato di Bios: Megafauna (giochi «Dente e Artiglio» e «Achterbahn»), a pagine (niente barre di scorrimento).

signal chiudi

var pag := 0
var _c: Control

const PAGINE := [
	{"t": "Il gioco", "ill": "copertina", "x": "Bios: Megafauna racconta l'invasione delle terre emerse, da 450 milioni di anni fa alla fine del Mesozoico. Ogni giocatore guida un phylum: Verde (citoscheletrici: piante e funghi), Arancio (idroscheletrici: molluschi e vermi), Nero (esoscheletrici: artropodi) o Bianco (endoscheletrici: vertebrati).\n\nDa un archetipo iniziale nascono nuove specie con forme diverse: nuotatori, volatori, scavatori e corazzati. Le mutazioni danno organi che fanno vincere le contese per il cibo; le emozioni e il linguaggio danno punti.\n\nSi può giocare in due modi. «Dente e Artiglio» (regola A8): il clima non si simula, i continenti non si muovono e tutti i creeple hanno taglia 1; è il gioco consigliato per cominciare. «Achterbahn» (in tedesco «montagne russe») è il gioco completo: clima, deriva dei continenti, taglia, veleno, mostri e Medea. Le prime pagine spiegano le regole comuni, le pagine dedicate ad Achterbahn spiegano cosa cambia."},
	{"t": "Cosa c'è sul tavolo", "ill": "tavolo", "x": "Al centro il supercontinente: i cratoni dei giocatori uniti fra loro. Ogni esagono è un bioma: Mare (azzurro), Erbe (verde) o Palude (marrone). Il cubetto disegnato in cima all'esagono è il suo «corridore»: giallo (inseguimento) per Mare ed Erbe, rosso (agguato) per la Palude.\n\nOgni esagono ha due posti: in alto quello del carnivoro, in basso quello dell'erbivoro. Ognuno regge un solo creeple vivo; i creeple in pericolo si disegnano sdraiati.\n\nIn basso l'esposizione: due file di cinque mutazioni (Metabolismo: rosse e gialle; Darwin: verdi e blu). Costano 0, 2, 4, 6; la quinta, in cima al mazzo, costa 8. A sinistra la carta evento e le decisioni, a destra le schede dei phylum."},
	{"t": "Preparazione", "ill": "cratoni", "x": "Ogni giocatore riceve un phylum, i suoi 35 creeple (7 per forma) e la carta archetipo. I cratoni di partenza (Laurentia per l'Arancio, Siberia per il Nero, Baltica per il Verde, Gondwana per il Bianco) si uniscono a caso in un unico supercontinente; ognuno mette un archetipo (la cupola) come erbivoro nell'esagono segnato con il suo colore.\n\nSi mescolano i due mazzi di mutazioni e si girano cinque carte per fila. Si mescolano i 15 eventi e se ne mettono 5 per l'era I.\n\nIl primo turno (l'Ordoviciano noioso) non ha eventi e si gioca dal numero scheletrico più alto: Bianco 4, Nero 3, Arancio 2, Verde 1."},
	{"t": "Sequenza del turno", "ill": "fasi", "x": "Ogni turno ha quattro fasi.\n\n1. Eventi: si gira la carta evento; in alto c'è l'ordine di gioco del turno (i colori assenti giocano dopo, gli altri nell'ordine indicato) e poi si applicano i suoi effetti.\n2. Azioni: ogni giocatore, nell'ordine, fa le sue 2 azioni; alla fine l'esposizione scorre a sinistra e si riempie.\n3. Dispersione: ogni giocatore mette in mappa i suoi nuovi nati.\n4. Sepolture: gli endotermi in pericolo si spostano, poi i creeple in pericolo tornano fra i non nati; alla fine dell'era si danno i fossili.\n\nLa partita dura due ere (5 eventi ciascuna, 11 turni in tutto) e finisce prima se una specie acquisisce il linguaggio."},
	{"t": "Gli eventi", "ill": "evento", "x": "Nel gioco Dente e Artiglio di ogni carta evento contano solo tre icone; le altre (clima, deriva dei continenti, crateri, serbatoi) appartengono al gioco completo Achterbahn.\n\nMutageno: si scartano le 8 mutazioni esposte che non sono in cima ai mazzi e si rimpiazzano. Si tira un dado più un dado per era: il risultato più alto è il limite di organi. Ogni specie con più organi (basali più extra) perde gli organi in eccesso; ogni organo bianco alza il limite di 2. Perdere un organo basale estingue la specie.\n\nRadiazione metabolica (rosso/giallo) o darwiniana (verde/blu): ogni specie con un organo extra di quei colori ne perde uno.\n\nEpidemia: la specie con più creeple in mappa (anche in pericolo) perde metà dei creeple, per difetto; con un pareggio la subiscono tutte."},
	{"t": "Azione: mutare", "ill": "mutazione", "x": "Scegli una carta dall'esposizione e mettila nel tableau di una tua specie: non c'è mano, si gioca subito. Metti sulla carta i cubetti degli organi extra indicati in alto a destra (uno o due).\n\nCosto: la somma dei costi delle carte che una specie prende in un turno non può superare i suoi non nati all'inizio della fase. I creeple non si spendono: al turno dopo il limite torna.\n\nEmozioni: se la specie aveva un'emozione di quel colore all'inizio della fase, il costo è dimezzato; con due o più emozioni dello stesso colore ogni carta costa al massimo 1.\n\nIl Verde (piante e funghi) può prendere carte rosse o gialle solo se hanno l'icona della pianta carnivora accanto al titolo."},
	{"t": "Azione: promuovere", "ill": "promozione", "x": "Giri una mutazione della specie sul lato promosso e scegli quale dei due orientamenti tenere dritto (l'anteprima è in cima alla carta non promossa). Gli organi extra della carta diventano organi basali sul genotipo; poi metti gli organi extra del nuovo orientamento.\n\nIl dado in alto è la taglia massima: nel gioco Dente e Artiglio la taglia è sempre 1, quindi va sempre bene.\n\nMutualismo: se l'orientamento ha l'icona del mutualismo, scegli una specie ospite che condivide un esagono con la tua e prendi uno dei suoi creeple non nati o appena nati: sulla tua carta vale 1 di popolazione per i fossili e 1 punto alla fine.\n\nDopo ogni promozione puoi ricomporre la personalità per formare emozioni (vedi più avanti)."},
	{"t": "Nuove specie", "ill": "speciazione", "x": "Se l'orientamento mostra la sagoma di una forma, la promozione è una speciazione. Non si può fare se hai già creeple vivi di quella forma.\n\nGli organi extra diventano basali della madre; la carta lascia il tableau della madre e diventa il genotipo della figlia, che riceve una copia di tutti gli organi basali della madre. Se c'è l'icona della recessione, la figlia scarta un organo basale di quel colore.\n\nUno dei creeple della madre in mappa (anche in pericolo) viene sostituito da un creeple della nuova forma: se lì la figlia non può vivere, è subito in pericolo. Se era l'ultimo creeple della madre, la madre si estingue.\n\nOgni forma vive in biomi diversi e può essere mangiata solo da carnivori della sua forma: ecco perché le nuove specie conquistano nicchie vuote."},
	{"t": "Popolare, neotenia, resuscitare", "ill": "popola", "x": "Popolare: sposta fra i nuovi nati 1 creeple non nato di una specie, più uno per ogni suo organo blu. Saranno messi in mappa nella fase di dispersione.\n\nNeotenia: ogni tua specie può scartare un organo basale. Serve a restare sotto il limite del mutageno senza estinguersi.\n\nResuscitare: se non hai più creeple vivi sei un Lazzaro. Con un'azione riporti in vita l'archetipo (senza organi né mutazioni) in un posto libero e abitabile della mappa.\n\nPuoi ripetere la stessa azione, anche sulla stessa specie. Conviene fare prima le mutazioni, perché il limite di costo dipende dai non nati all'inizio della fase."},
	{"t": "Dispersione", "ill": "movimento", "x": "Per ogni nuovo nato scegli una madre in mappa della stessa forma: va bene anche una madre in pericolo o un creeple appena piazzato (catena di margherite). Dalla madre il nuovo nato spende i suoi punti di dispersione: 1 più uno per ogni organo blu della specie. Può anche restare nell'esagono della madre.\n\nCosto per entrare in un esagono: Mare 2 per archetipi, scavatori e corazzati, 1 per nuotatori e volatori; Erbe 1, ma 2 per i nuotatori; Palude 1 per tutti.\n\nZattera: da una costa si può attraversare l'oceano verso ovest (nel gioco Dente e Artiglio il vento soffia sempre a ovest) fino alla prima costa della stessa fila, anche facendo il giro del mondo. Costa 3 punti (1 per nuotatori e volatori) più l'ingresso.\n\nSe non trova un posto abitabile torna fra i non nati."},
	{"t": "Dove si vive e chi si mangia", "ill": "abitabilita", "x": "Abitabilità: il Mare ospita solo nuotatori; le Erbe tutti tranne i nuotatori; la Palude ospita tutte le forme.\n\nArrivato, il creeple sceglie se essere erbivoro o carnivoro, qualunque cosa fosse la madre.\n\nUn carnivoro ha bisogno di una preda adatta nello stesso esagono: un erbivoro vivo della sua stessa forma, oppure un archetipo (mangiabile da tutte le forme). Niente cannibalismo: la stessa specie non può essere erbivoro e carnivoro nello stesso esagono. Un erbivoro in pericolo non è una preda.\n\nI carnivori non fanno male agli erbivori: ogni creeple rappresenta migliaia di individui e predatore e preda convivono. A temere sono gli erbivori fra loro. Se in qualunque momento un carnivoro resta senza preda adatta, va in pericolo."},
	{"t": "Contese fra erbivori", "ill": "contesa", "x": "Se in un esagono ci sono due erbivori vivi, una contesa decide chi va in pericolo. Si controlla nell'ordine, fermandosi al primo criterio che fa differenza:\n\n1. Commestibilità: se c'è un carnivoro vivo e solo uno dei due è mangiabile da lui, perde quello.\n2. Corridore: se c'è un carnivoro vivo, perde chi ha meno organi del colore corridore del bioma (giallo per Mare ed Erbe, rosso per la Palude).\n3. Umidità: perde chi ha meno organi verdi (nel gioco Dente e Artiglio il clima è sempre umido).\n4. Taglia: sempre uguale in questo gioco.\n5. Scheletro: perde chi ha il numero scheletrico più alto. Fra due specie dello stesso colore sceglie il proprietario.\n\nScambio trofico: il perdente, invece di restare in pericolo, può diventare carnivoro se il vincitore è una sua preda adatta (e allora può nascere una contesa fra carnivori)."},
	{"t": "Contese fra carnivori", "ill": "contesa_c", "x": "Se in un esagono ci sono due carnivori vivi, si controlla nell'ordine:\n\n1. Corridore: perde chi ha meno organi del colore corridore del bioma.\n2. Differenza di taglia dalla preda e taglia: sempre uguali in questo gioco.\n3. Scheletro: perde chi ha il numero scheletrico più basso (vince il più alto, al contrario degli erbivori). Fra due specie dello stesso colore sceglie il proprietario.\n\nI creeple in pericolo non partecipano alle contese: per le regole è come se non ci fossero.\n\nConsiglio: entra da erbivoro in un esagono vuoto o dove vinci la contesa; entra da carnivoro dove c'è una preda adatta e puoi battere l'altro carnivoro. Attenzione al «dilemma del predatore»: entrare da carnivoro può far perdere la contesa proprio alla tua preda preferita."},
	{"t": "Sepolture ed estinzioni", "ill": "sepoltura", "x": "Endotermi: una specie con almeno un organo bianco è endoterma. Prima delle sepolture i suoi creeple in pericolo possono spostarsi, con i loro punti di dispersione, in un posto libero e abitabile (da erbivoro o da carnivoro) e tornano in piedi.\n\nSepolture: un creeple in pericolo si rialza se nel suo posto non c'è più nessun rivale vivo e il posto è abitabile (fra più creeple in pericolo nello stesso posto si fa una contesa); un erbivoro in pericolo può anche passare a carnivoro se c'è una preda adatta e il posto del carnivoro è libero. Tutti gli altri in pericolo tornano fra i non nati.\n\nEstinzione: una specie si estingue se perde un organo basale o tutti i creeple in mappa. Le sue mutazioni si scartano; il genotipo con l'icona del fossile e gli strumenti vanno nel tuo archivio fossile (1 punto ciascuno). Senza più creeple diventi Lazzaro."},
	{"t": "Emozioni, linguaggio, strumenti", "ill": "emozioni", "x": "Molte carte promosse hanno mezze faccine colorate: la testa sul bordo destro, la coda sul bordo sinistro (le «menti» le hanno entrambe). Una testa accanto alla coda dello stesso colore forma un'emozione: rabbia (rosso), paura (giallo), felicità (verde), gelosia (blu), curiosità (viola).\n\nLa personalità è una sola fila di carte collegate, con al massimo una testa e una coda alle estremità. Le carte non escono più dalla personalità e non si scartano nemmeno se perdono gli organi (gatto del Cheshire). In questa versione la personalità si ricompone da sola nel modo che dà più emozioni.\n\nOgni emozione vale 1 punto e dimezza i costi del suo colore. Tre emozioni di almeno due colori in una specie danno il linguaggio: 3 punti in più e la partita finisce alla fine del turno.\n\nOgni curiosità (viola) fa prendere uno strumento: Pietra (corazzati), Campana subacquea (nuotatori), Rete (volatori), Bastone (scavatori). Il carnivoro con lo strumento caccia quella forma; l'erbivoro diventa immangiabile per i carnivori di quella forma. La campana permette al carnivoro di vivere in mare se ci sono nuotatori da mangiare."},
	{"t": "Fossili e punteggio", "ill": "punteggio", "x": "Fine dell'era: alla fine del turno in cui si è girato il quinto evento dell'era ogni giocatore conta la popolazione (creeple in mappa più ospiti sulle sue carte di mutualismo) e prende un fossile per ogni giocatore che ne ha meno di lui.\n\nAlla fine della seconda era (o quando arriva il linguaggio) si contano i punti:\n- 1 per ogni fossile e per ogni carta nell'archivio fossile;\n- 1 per ogni creeple in mappa;\n- 1 per ogni ospite sulle tue carte di mutualismo;\n- 1 per ogni emozione, più 3 se hai il linguaggio;\n- 1 per ogni carta del tableau con l'icona del fossile (l'archetipo, i genotipi delle specie nate da speciazione, gli strumenti).\n\nVince chi ha più punti; con un pareggio si divide la posizione."},
	{"t": "Achterbahn: il gioco completo", "ill": "serbatoio", "x": "Achterbahn aggiunge al gioco base il «motore climatico» della Terra. Si usano tutti e quattro i cratoni, in fila da ovest a est, anche se qualcuno è vuoto: ognuno parte alla latitudine 4 con il suo dado marrone.\n\nDischi: 18 verdi (foreste e plancton), 12 bianchi (ghiaccio e nuvole), 12 neri (carbonio e montagne). All'inizio l'ossigeno ha 14 dischi verdi (7%), le nuvole 6 bianchi (albedo 0,4), l'atmosfera 3 neri e 3 bianchi (clima Eden). Sugli scaffali al largo di ogni cratone ci sono un disco nero a nord e uno a sud con sopra un verde: è una fioritura di plancton, dove vivono i nuotatori. Al centro di Laurentia, Baltica e Gondwana c'è un disco bianco, al centro della Siberia uno nero.\n\nOgni specie ha un dado della taglia (si parte da 1). La carta di Medea, il supercattivo, va a chi ha il numero scheletrico più basso.\n\nTutte le regole del gioco base restano: in queste pagine trovi solo cosa cambia."},
	{"t": "Il serbatoio", "ill": "serbatoio", "x": "Il tabellone ha tre riserve. I dischi si caricano dal basso: conta il primo spazio libero sopra l'ultimo disco.\n\nOssigeno (dischi verdi): l'ingranaggio dice quante azioni ha ogni giocatore (da 1 a 4) e il cuore scuro il limite di organi ai mutageni. Più dischi verdi ci sono nella riserva, meno ossigeno c'è nell'aria: le foreste sulla mappa lo producono. Con più di 6 dischi ci sono i microbi; con 6 o meno si è nella zona degli incendi.\n\nNuvole (dischi bianchi): il cuore verde è il limite di organi del Verde. Con almeno 4 dischi ci sono precipitazioni, con almeno 8 il cielo è coperto.\n\nAtmosfera (dischi neri e bianchi, fino a 13): il nome accanto all'ultimo disco è il clima (Ghiacciaia, Era glaciale, Fresco, Eden, Caldo, Serra) e l'ingranaggio verde dà le azioni del Verde. Il clima decide il mazzo della biosfera: Troppo freddo, Riccioli d'oro o Troppo caldo. Con 13 dischi arriva la serra galoppante: la partita finisce alla fine del turno e il Verde ha 5 azioni."},
	{"t": "Latitudini e vento", "ill": "latitudini", "x": "A sinistra della mappa c'è la striscia delle latitudini, da 0 (polo nord) a 7 (polo sud), con l'equatore fra la 3 e la 4. Il dado di ogni cratone dice in che latitudine è la sua fila centrale: con il dado a 4 la fila nord è alla 3 e quella sud alla 5. Oltre la 0 o la 7 si conta come 0 o 7.\n\nOgni latitudine ha un colore: verde se è umida, bianco se è arida. Il colore cambia con il clima: in Serra è tutto verde, in Ghiacciaia tutto bianco. È la nicchia di umidità delle contese fra erbivori: vince chi ha più organi di quel colore (verdi o bianchi).\n\nVento: si va in zattera solo nelle latitudini 1 e 6 (verso est) e 3 e 4 (verso ovest), sempre dritti da una costa all'altra. Con l'evento «vento» per un turno si naviga in tutte le latitudini e in entrambe le direzioni. La zattera può arrivare anche a una fioritura al largo, se il creeple è un nuotatore."},
	{"t": "Eventi e carte biosfera", "ill": "biosfera", "x": "Si gira la carta evento extraterrestre. Se in alto a destra non c'è il simbolo della biosfera stabile, si pesca anche una carta biosfera dal mazzo del clima e la si mette accanto: le due icone in alto si collegano. A sinistra l'evento (cratere o deriva verso nord o sud), a destra il cratone colpito.\n\nSi applicano le icone della carta extraterrestre riga per riga, poi l'evento collegato, poi le icone della carta biosfera. Le icone fra parentesi avvengono solo se c'è la condizione indicata accanto: microbi, incendi, precipitazioni o cielo coperto.\n\nLe frecce spostano un disco del loro colore da una riserva o dalla mappa a un'altra: continenti (le montagne marroni), largo (le onde), ossigeno, nuvole, atmosfera. Freccia piena: disco nero; vuota: bianco; verde: verde. Con la doppia freccia (grilletto facile) Medea può spostarli tutti. L'icona dell'ombra pluviometrica obbliga il disco bianco a cadere al centro di un cratone o sottovento accanto a una montagna.\n\nClimax: le erbe libere delle latitudini indicate diventano foreste (se umide) o ghiaccio (se aride). Diluvio: con il caldo o Riccioli d'oro il mare sale e libera i dischi sui mari; col troppo freddo i mari diventano terra, foreste o ghiaccio."},
	{"t": "I dischi sulla mappa", "ill": "biomi", "x": "Un disco su un esagono ne cambia il bioma: verde è foresta, nero è montagna, bianco è ghiaccio. La foresta si comporta come le erbe, ma il suo corridore è rosso; montagna e ghiaccio non ospitano nessuno (i volatori li attraversano per 1, gli altri per 2).\n\nOgni esagono regge un solo disco. Un disco nero o bianco che arriva è un «disco di Damocle»: libera quello che c'era sotto e, alla fine della fase degli eventi, mette in pericolo chi non può più vivere lì. Il nero batte il bianco e tutti e due battono il verde: non si mette un bianco dove c'è già un bianco o un nero.\n\nScaffali al largo: a est di ogni cratone ci sono tre scaffali. Un disco nero è carbonio sul fondale; un verde sopra il nero è una fioritura di plancton, un bioma marino con il corridore giallo. Ci entrano solo i nuotatori (per 1), dalla costa accanto, da uno scaffale vicino o in zattera. Se la fioritura sparisce, i nuotatori che ci vivevano vanno in pericolo.\n\nDove va un disco lo decide Medea; un disco liberato torna nella sua riserva (i bianchi nelle nuvole o nell'atmosfera, a scelta di Medea)."},
	{"t": "Continenti alla deriva", "ill": "deriva", "x": "Deriva in latitudine: il cratone colpito, se ha il dado, si sposta a nord o a sud di una o due latitudini con tutto il suo continente, senza uscire dalle latitudini 1-6.\n\nCratere: si tira un dado e nell'esagono con quel numero del cratone colpito nasce una montagna (il centro non è mai colpito).\n\nCollisione o deriva laterale: il cratone indicato, se ha il dado, si muove a est o a ovest. Se nessuna sua fila è alla stessa latitudine di un'altra terra, la scavalca e ci scambia di posto. Altrimenti si scontra con la prima terra che incontra in quella direzione (anche scavalcandone altre o facendo il giro del mondo): i due diventano un continente, il colpito perde il dado, gli scaffali al largo schiacciati liberano i dischi e i loro nuotatori tornano fra i non nati, e sul colpito nasce una montagna in ogni esagono accanto a chi arriva.\n\nRottura della Pangea: un continente di tre o più cratoni si separa e ogni cratone riprende il suo dado."},
	{"t": "Taglia, veleno e mostri", "ill": "taglia", "x": "Taglia: con l'azione Taglia ogni tua specie cresce o cala di un passo (da 1 a 6). I punti di dispersione sono la taglia più gli organi blu. Una specie che supera la taglia massima di una carta promossa la perde (se fa parte della personalità perde solo gli organi). Se supera la taglia del suo genotipo si estingue, oppure diventa un «kiwi»: se l'archetipo è estinto, la specie torna archetipo con le sue mutazioni. Non si promuove una carta con taglia massima più piccola della specie. Una specie di taglia 6 è anche endoterma.\n\nContese: fra erbivori, dopo l'umidità perde il più piccolo. Fra carnivori, dopo il corridore perde chi ha più differenza di taglia con la preda, poi il più piccolo.\n\nVeleno: una specie con la vedova nera su una carta promossa è velenosa. Un erbivoro velenoso lo mangia solo un carnivoro velenoso o più grande.\n\nMostri: un organo extra con il mostro vale tanti organi quanto la taglia. Se un mostro perde un organo (radiazione o mutageno) la specie cala di taglia; solo alla taglia 1 si toglie il segnalino."},
	{"t": "Medea, il supercattivo", "ill": "medea", "x": "Medea rappresenta i microbi che sognano di riportare il pianeta all'era unicellulare. All'inizio la carta va al phylum con il numero scheletrico più basso. Chi la vuole può prenderla usando tutte le azioni del suo turno (anche da Lazzaro). A fine partita vale 1 punto.\n\nSuperpoteri di Medea:\n- Grilletto facile: con la doppia freccia può spostare tutti i dischi di quel colore invece di uno. Se nel gioco c'è il Verde, dopo aver sparato deve dare la carta a un altro giocatore.\n- Biosfera: sceglie l'esagono da cui si toglie o su cui cade un disco.\n- Seme delle nuvole: decide se un disco bianco liberato va nelle nuvole o nell'atmosfera.\n- Riserva vuota: se manca il disco richiesto, lo prende da un'altra riserva o dalla mappa.\n\nNel gioco digitale, quando Medea è un giocatore umano le scelte compaiono fra le decisioni (anche sul telefono) e gli esagoni possibili si illuminano sulla mappa."},
	{"t": "Azioni, mutageni e fine partita", "ill": "serbatoio", "x": "Azioni: ogni giocatore ha tante azioni quante ne dice l'ingranaggio dell'ossigeno; il Verde quante ne dice l'ingranaggio dell'atmosfera. Oltre a mutare, promuovere, popolare, neotenia e resuscitare ci sono l'azione Taglia e l'azione Medea (che usa tutte le azioni).\n\nIl Verde può prendere carte rosse o gialle solo con l'icona della pianta carnivora.\n\nMutageno: niente dadi. Il limite di organi è il cuore scuro dell'ossigeno per Nero, Bianco e Arancio, il cuore verde delle nuvole per il Verde, più 2 per ogni organo bianco. Una specie con lo scheletro 5 (austorio) usa il cuore scuro, con lo scheletro 0 quello verde.\n\nFine: dopo due ere come nel gioco base, oppure subito alla fine del turno se c'è il linguaggio o la serra galoppante (atmosfera piena alla fine degli eventi). Al punteggio si aggiunge 1 punto per chi ha Medea."},
	{"t": "Scelte di questa versione", "ill": "copertina", "x": "Dove il regolamento lascia una decisione al giocatore, il gioco digitale fa così:\n- la personalità si ricompone da sola, scegliendo la fila che dà più emozioni senza togliere carte già dentro;\n- lo scambio trofico si fa sempre quando è possibile, perché salva il creeple;\n- nelle contese fra due specie dello stesso colore resta la specie con più organi (a parità, chi c'era già);\n- i cubetti, i creeple e i dischi non hanno limiti di quantità (la «deriva genetica» del regolamento non serve);\n- nel gioco Dente e Artiglio veleno, mostri, Medea e taglia non si usano;\n- in Achterbahn, quando Medea è dell'IA sceglie gli esagoni che mettono in pericolo più creeple avversari; i continenti si risistemano da soli lasciando sempre il mare fra una terra e l'altra; al largo si entra solo dalla costa della stessa fila;\n- il solitario su Marte, la variante di Venere e Bios: Mesofauna (un gioco a sé) non sono ancora inclusi.\n\nBios: Megafauna è di Phil Eklund, Jon Manker e Andrew Doull (Sierra Madre Games, Ion Game Design). Versione digitale amatoriale, non ufficiale, con le carte tradotte in italiano sulla grafica originale. Font: Montserrat e Barlow (licenza OFL)."},
]

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	resized.connect(_disegna)
	_disegna()

func _disegna() -> void:
	UI.svuota(self)
	var W := size.x if size.x > 0 else get_viewport_rect().size.x
	var H := size.y if size.y > 0 else get_viewport_rect().size.y
	var velo := ColorRect.new()
	velo.color = Color(0.05, 0.05, 0.04, 0.92)
	velo.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(velo)
	var pw := minf(W - 30, 1600)
	var ph := minf(H - 30, 960)
	var px := (W - pw) / 2
	var py := (H - ph) / 2
	var p := UI.pannello(UI.CARTA, Color.TRANSPARENT, 0, 18, true)
	UI.metti(self, p, Rect2(px, py, pw, ph))
	var pg: Dictionary = PAGINE[pag]
	var band := UI.pannello(Color(0.18, 0.16, 0.13), Color.TRANSPARENT, 0, 14, false)
	UI.metti(self, band, Rect2(px, py, pw, 64))
	UI.metti(self, UI.titolo(pg.t.to_upper(), 30, UI.CARTA), Rect2(px + 26, py + 14, pw - 360, 40))
	var nr := UI.testo("Pagina %d di %d" % [pag + 1, PAGINE.size()], 22, UI.CARTA2, UI.font_cond, false)
	nr.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	UI.metti(self, nr, Rect2(px + pw - 300, py + 18, 270, 30))
	# illustrazione a sinistra, testo a destra
	var iw := pw * 0.40
	var ih := ph - 64 - 110
	var ill := Control.new()
	UI.metti(self, ill, Rect2(px + 20, py + 80, iw, ih))
	_illustra(ill, pg.ill, Vector2(iw, ih))
	var tx := px + iw + 44
	var tw := pw - iw - 70
	var th := ih
	var fs := 25
	while fs > 15 and UI.font_txt.get_multiline_string_size(pg.x, HORIZONTAL_ALIGNMENT_LEFT, tw, fs).y > th:
		fs -= 1
	var l := UI.testo(pg.x, fs, UI.INCHIOSTRO)
	UI.metti(self, l, Rect2(tx, py + 82, tw, th))
	var by := py + ph - 82
	var ind := UI.bottone("Indietro", func(): pag = maxi(0, pag - 1); _disegna(), 24)
	ind.disabled = pag == 0
	UI.metti(self, ind, Rect2(px + 20, by, 200, 60))
	var av := UI.bottone("Avanti", func(): pag = mini(PAGINE.size() - 1, pag + 1); _disegna(), 24, UI.OCRA)
	av.disabled = pag == PAGINE.size() - 1
	UI.metti(self, av, Rect2(px + 230, by, 200, 60))
	# indice compatto
	var ix := px + 450
	var spazio := pw - 450 - 230
	var quanti := clampi(int(spazio / 46.0), 1, PAGINE.size())
	var iw2 := spazio / quanti
	var da := clampi(pag - quanti / 2, 0, PAGINE.size() - quanti)
	for j in quanti:
		var i := da + j
		var ii: int = i
		var b := UI.bottone(str(i + 1), func(): pag = ii; _disegna(), 18, UI.OCRA if i == pag else UI.CARTA2)
		UI.metti(self, b, Rect2(ix + j * iw2, by + 6, iw2 - 4, 48))
	UI.metti(self, UI.bottone("Chiudi", func(): chiudi.emit(), 24, UI.LIME), Rect2(px + pw - 210, by, 190, 60))

func _illustra(c: Control, tipo: String, d: Vector2) -> void:
	match tipo:
		"copertina":
			UI.metti(c, UI.quadro(UI.img("copertina.webp"), d), Rect2(Vector2.ZERO, d))
		"tavolo", "abitabilita", "movimento":
			UI.metti(c, Disegno.new(_esagoni_ill.bind(tipo)), Rect2(Vector2.ZERO, d))
		"cratoni":
			var cr := ["Laurentia", "Siberia", "Baltica", "Gondwana"]
			var w := d.x / 2 - 10
			for i in 4:
				var o := Vector2((i % 2) * (w + 20), (i / 2) * (d.y / 2))
				UI.metti(c, Disegno.new(_cratone.bind(cr[i], w)), Rect2(o, Vector2(w, d.y / 2 - 10)))
		"fasi", "evento":
			var ids := [3, 5, 12] if tipo == "evento" else [8]
			var h := minf(d.y / ids.size() - 10, d.x * 524 / 800)
			for i in ids.size():
				UI.metti(c, UI.quadro(UI.img("carte/et%02d.webp" % ids[i]), Vector2(d.x, h)), Rect2(0, i * (h + 10), d.x, h))
		"mutazione":
			_due_carte(c, d, 1, false, 36, false)
		"promozione":
			_due_carte(c, d, 1, false, 1, true)
		"speciazione":
			_due_carte(c, d, 20, false, 20, true)
		"popola":
			_due_carte(c, d, 72, false, 17, true)
		"contesa", "contesa_c", "sepoltura":
			UI.metti(c, Disegno.new(_contesa_ill.bind(tipo)), Rect2(Vector2.ZERO, d))
		"emozioni":
			_due_carte(c, d, 42, true, 47, true)
		"serbatoio":
			var sw := minf(d.x * 0.5, d.y * 0.482)
			UI.metti(c, UI.quadro(UI.img("serbatoio.webp"), Vector2(sw, sw / 0.482)), Rect2(0, 0, sw, sw / 0.482))
			var mw := minf(d.x - sw - 20, (d.y * 0.5) / 1.527)
			UI.metti(c, UI.quadro(UI.img("medea.webp"), Vector2(mw, mw * 1.527)), Rect2(sw + 20, d.y - mw * 1.527, mw, mw * 1.527))
		"medea":
			var mw2 := minf(d.x, d.y / 1.527)
			UI.metti(c, UI.quadro(UI.img("medea.webp"), Vector2(mw2, mw2 * 1.527)), Rect2((d.x - mw2) / 2, 0, mw2, mw2 * 1.527))
		"biosfera":
			var h2 := minf(d.y / 2 - 10, d.x * 524 / 800)
			UI.metti(c, UI.quadro(UI.img("carte/et08.webp"), Vector2(h2 * 800 / 524, h2)), Rect2(0, 0, h2 * 800 / 524, h2))
			UI.metti(c, UI.quadro(UI.img("carte/bio16.webp"), Vector2(h2 * 800 / 524, h2)), Rect2(0, h2 + 16, h2 * 800 / 524, h2))
		"latitudini", "biomi", "deriva":
			UI.metti(c, Disegno.new(_ach_ill.bind(tipo)), Rect2(Vector2.ZERO, d))
		"taglia":
			_due_carte(c, d, 26, true, 27, true)
		"punteggio":
			UI.metti(c, UI.quadro(UI.img("str_Pietra.webp"), Vector2(d.x / 2 - 10, d.y * 0.6)), Rect2(0, 0, d.x / 2 - 10, d.y * 0.6))
			UI.metti(c, UI.quadro(UI.img("str_Rete.webp"), Vector2(d.x / 2 - 10, d.y * 0.6)), Rect2(d.x / 2 + 10, 0, d.x / 2 - 10, d.y * 0.6))
			UI.metti(c, UI.quadro(UI.img("arch_W.webp"), Vector2(d.x, d.y * 0.36)), Rect2(0, d.y * 0.64, d.x, d.y * 0.36))

func _ach_ill(cv: Control, tipo: String) -> void:
	var d := cv.size
	match tipo:
		"latitudini":
			var strisce: Dictionary = Motore.DATI.serbatoio.strisce
			var nomi := ["ghiacciaia", "glaciale", "fresco", "eden", "caldo", "serra"]
			var cw := d.x / 6.0
			var rh := (d.y - 40) / 8.0
			for k in 6:
				var st: String = strisce[nomi[k]]
				cv.draw_string(UI.font_cond_b, Vector2(k * cw, 22), Motore.NOME_CLIMA[nomi[k]], HORIZONTAL_ALIGNMENT_CENTER, cw, 17, UI.INCHIOSTRO)
				for lat in 8:
					var umida := st[lat] == "G"
					var r := Rect2(k * cw + 4, 34 + lat * rh, cw - 8, rh - 4)
					cv.draw_rect(r, Color(0.35, 0.6, 0.25) if umida else Color(0.82, 0.86, 0.9))
					var ld := minf(rh * 0.6, cw * 0.4)
					UI.disegna_dado(cv, Rect2(r.get_center() - Vector2(ld, ld) / 2, Vector2(ld, ld)), lat, Color(0.42, 0.68, 0.27) if umida else Color.WHITE)
			var ye := 34 + 4 * rh - 2
			cv.draw_line(Vector2(0, ye), Vector2(d.x, ye), UI.ROSSO, 3.0)
		"biomi":
			var righe := [["foresta", "Foresta"], ["montagna", "Montagna"], ["ghiaccio", "Ghiaccio"], ["fioritura", "Fioritura"]]
			var rh2 := d.y / 6.0
			var cw2 := (d.x - 150) / 5.0
			for k in 5:
				UI.disegna_creeple(cv, Vector2(150 + cw2 * (k + 0.5), rh2 * 0.5), minf(rh2 * 0.5, cw2 * 0.42), Motore.FORME[k], "O")
			for i in righe.size():
				var b: String = righe[i][0]
				var y := rh2 * (i + 1.2)
				var col: Color = {"foresta": Color(0.25, 0.72, 0.3), "montagna": Color(0.08, 0.08, 0.08), "ghiaccio": Color(0.96, 0.96, 0.95), "fioritura": Color(0.25, 0.72, 0.3)}[b]
				cv.draw_circle(Vector2(22, y + rh2 * 0.3), 16, col)
				cv.draw_arc(Vector2(22, y + rh2 * 0.3), 16, 0, TAU, 24, UI.INCHIOSTRO, 2.0)
				cv.draw_string(UI.font_cond_b, Vector2(46, y + rh2 * 0.4), righe[i][1], HORIZONTAL_ALIGNMENT_LEFT, 104, 18, UI.INCHIOSTRO)
				for k in 5:
					var f: String = Motore.FORME[k]
					var ab: bool = Motore.ABITA[b].has(f)
					var cc := int(Motore.COSTO[b][f])
					var tx := ("vive, %d" % cc) if ab else (("passa, %d" % cc) if cc < 99 else "no")
					cv.draw_string(UI.font_cond, Vector2(150 + cw2 * k, y + rh2 * 0.4), tx, HORIZONTAL_ALIGNMENT_CENTER, cw2, 17, UI.INCHIOSTRO if ab else UI.GRIGIO)
		"deriva":
			var nomi2 := ["Laurentia", "Baltica", "Siberia", "Gondwana"]
			var R := d.x / 22.0
			var pos: Array = Motore.DATI.posizioni
			var dadi := [3, 4, 4, 5]
			for i in 4:
				var c0 := Vector2(R * 2.6 + i * R * 5.4, d.y * 0.25 + (dadi[i] - 4) * R * 1.5)
				for k in 7:
					var q := float(pos[k][0])
					var r2 := float(pos[k][1])
					var cc2 := c0 + Vector2(R * sqrt(3.0) * (q + r2 / 2.0), R * 1.5 * r2)
					var t := UI.img("mappa/%s_%d.webp" % [nomi2[i], k])
					var tw := R * sqrt(3.0)
					var th := tw * float(t.get_height()) / float(t.get_width())
					cv.draw_texture_rect(t, Rect2(cc2 - Vector2(tw, th) / 2, Vector2(tw, th)), false)
				UI.disegna_dado(cv, Rect2(c0 - Vector2(R * 0.3, R * 0.3), Vector2(R * 0.6, R * 0.6)), dadi[i], Color(0.45, 0.3, 0.18), Color.WHITE)
				cv.draw_string(UI.font_cond_b, c0 + Vector2(-R * 1.6, R * 2.4), nomi2[i], HORIZONTAL_ALIGNMENT_CENTER, R * 3.2, 18, UI.INCHIOSTRO)
			cv.draw_string(UI.font_cond, Vector2(0, d.y * 0.62), "I cratoni in fila, ognuno con il dado della latitudine.", HORIZONTAL_ALIGNMENT_LEFT, d.x, 19, UI.INCHIOSTRO)
			cv.draw_string(UI.font_cond, Vector2(0, d.y * 0.62 + 28), "Una collisione li unisce in un continente con un solo dado.", HORIZONTAL_ALIGNMENT_LEFT, d.x, 19, UI.INCHIOSTRO)

func _due_carte(c: Control, d: Vector2, a: int, ra: bool, b: int, rb: bool) -> void:
	var w := minf(d.x / 2 - 10, d.y / 1.527)
	var h := w * 1.527
	UI.metti(c, UI.quadro(UI.carta(a, ra), Vector2(w, h)), Rect2(0, 0, w, h))
	UI.metti(c, UI.quadro(UI.carta(b, rb), Vector2(w, h)), Rect2(w + 20, 0, w, h))

func _cratone(cv: Control, nome: String, w: float) -> void:
	var R := w / 4.2
	var pos: Array = Motore.DATI.posizioni
	var c0 := Vector2(w / 2, cv.size.y / 2)
	for k in 7:
		var q := float(pos[k][0])
		var r := float(pos[k][1])
		var cc := c0 + Vector2(R * sqrt(3.0) * (q + r / 2.0), R * 1.5 * r)
		var t := UI.img("mappa/%s_%d.webp" % [nome, k])
		var tw := R * sqrt(3.0)
		var th := tw * float(t.get_height()) / float(t.get_width())
		cv.draw_texture_rect(t, Rect2(cc - Vector2(tw, th) / 2, Vector2(tw, th)), false)
	cv.draw_string(UI.font_cond_b, Vector2(4, 22), nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UI.INCHIOSTRO)

func _esagoni_ill(cv: Control, tipo: String) -> void:
	var d := cv.size
	var biomi := [["Baltica", 0, "Mare"], ["Baltica", 1, "Erbe"], ["Gondwana", 0, "Palude"]]
	var R := minf(d.x / 7.0, d.y / 6.0)
	for i in 3:
		var cc := Vector2(R * 1.2 + i * R * 2.1, R * 1.3)
		var t := UI.img("mappa/%s_%d.webp" % [biomi[i][0], biomi[i][1]])
		var tw := R * sqrt(3.0)
		cv.draw_texture_rect(t, Rect2(cc - Vector2(tw, tw * 1.155) / 2, Vector2(tw, tw * 1.155)), false)
		cv.draw_string(UI.font_cond_b, cc + Vector2(-R * 0.6, R * 1.3), biomi[i][2], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UI.INCHIOSTRO)
	# tabella forme
	var forme := Motore.FORME
	var y0 := R * 3.1
	var rh := (d.y - y0) / 6.0
	var cw := d.x / 4.0
	cv.draw_string(UI.font_cond_b, Vector2(cw, y0 + rh * 0.6), "Mare", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, UI.INCHIOSTRO)
	cv.draw_string(UI.font_cond_b, Vector2(cw * 2, y0 + rh * 0.6), "Erbe", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, UI.INCHIOSTRO)
	cv.draw_string(UI.font_cond_b, Vector2(cw * 3, y0 + rh * 0.6), "Palude", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, UI.INCHIOSTRO)
	for i in forme.size():
		var f: String = forme[i]
		var y := y0 + rh * (i + 1)
		UI.disegna_creeple(cv, Vector2(cw * 0.45, y + rh * 0.4), rh * 0.6, f, "O")
		var k := 1
		for b in ["mare", "erba", "palude"]:
			var ab: bool = Motore.ABITA[b].has(f)
			var tx := "%s, %d" % ["vive" if ab else "passa", int(Motore.COSTO[b][f])]
			cv.draw_string(UI.font_cond, Vector2(cw * k, y + rh * 0.6), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, UI.INCHIOSTRO if ab else UI.GRIGIO)
			k += 1

func _contesa_ill(cv: Control, tipo: String) -> void:
	var d := cv.size
	var R := minf(d.x / 2.4, d.y / 2.6)
	var cc := Vector2(d.x / 2, R * 1.15)
	var t := UI.img("mappa/Laurentia_3.webp")
	var tw := R * sqrt(3.0)
	cv.draw_texture_rect(t, Rect2(cc - Vector2(tw, tw * 1.155) / 2, Vector2(tw, tw * 1.155)), false)
	if tipo == "contesa":
		UI.disegna_creeple(cv, cc + Vector2(0, -R * 0.4), R * 0.38, "arch", "B")
		UI.disegna_creeple(cv, cc + Vector2(-R * 0.3, R * 0.38), R * 0.38, "arch", "W")
		UI.disegna_creeple(cv, cc + Vector2(R * 0.35, R * 0.4), R * 0.32, "arch", "O", true)
	elif tipo == "contesa_c":
		UI.disegna_creeple(cv, cc + Vector2(-R * 0.3, -R * 0.4), R * 0.38, "flyer", "W")
		UI.disegna_creeple(cv, cc + Vector2(R * 0.35, -R * 0.4), R * 0.32, "flyer", "G", true)
		UI.disegna_creeple(cv, cc + Vector2(0, R * 0.38), R * 0.38, "arch", "B")
	else:
		UI.disegna_creeple(cv, cc + Vector2(0, -R * 0.4), R * 0.34, "swimmer", "B", true)
		UI.disegna_creeple(cv, cc + Vector2(0, R * 0.38), R * 0.38, "armored", "W")
	var y := R * 2.45
	var x := 10.0
	for c in ["Y", "R", "G", "B", "W"]:
		UI.disegna_cubo(cv, Vector2(x + 14, y), 26, UI.ORGANO[c])
		x += 40
	cv.draw_string(UI.font_cond, Vector2(10, y + 44), "Giallo, rosso: corridore. Verde: umidità.", HORIZONTAL_ALIGNMENT_LEFT, d.x - 20, 20, UI.INCHIOSTRO)
	cv.draw_string(UI.font_cond, Vector2(10, y + 70), "Blu: figli e dispersione. Bianco: endotermia.", HORIZONTAL_ALIGNMENT_LEFT, d.x - 20, 20, UI.INCHIOSTRO)
