class_name Regole
extends Control
## Regolamento illustrato di Bios: Megafauna, a pagine (niente barre di scorrimento): il gioco
## «Dente e Artiglio» e, in una seconda sezione, le regole in più del gioco completo «Achterbahn».

signal chiudi

var pag := 0
var sez := "dente"
var _indice := false
var _c: Control

const PAGINE := [
	{"t": "Il gioco", "ill": "copertina", "x": "Bios: Megafauna racconta l'invasione delle terre emerse, da 450 milioni di anni fa alla fine del Mesozoico. Ogni giocatore guida un phylum: Verde (citoscheletrici: piante e funghi), Arancio (idroscheletrici: molluschi e vermi), Nero (esoscheletrici: artropodi) o Bianco (endoscheletrici: vertebrati).\n\nDa un archetipo iniziale nascono nuove specie con forme diverse: nuotatori, volatori, scavatori e corazzati. Le mutazioni danno organi che fanno vincere le contese per il cibo; le emozioni e il linguaggio danno punti.\n\nQuesta versione è il gioco «Dente e Artiglio» del regolamento (A8): il clima non si simula, i continenti non si muovono e tutti i creeple hanno taglia 1. È il gioco consigliato per cominciare e quello preferito da chi ama lo scontro diretto."},
	{"t": "Cosa c'è sul tavolo", "ill": "tavolo", "x": "Al centro il supercontinente: i cratoni dei giocatori uniti fra loro. Ogni esagono è un bioma: Mare (azzurro), Erbe (verde) o Palude (marrone). Il cubetto disegnato in cima all'esagono è il suo «corridore»: giallo (inseguimento) per Mare ed Erbe, rosso (agguato) per la Palude.\n\nOgni esagono ha due posti: in alto quello del carnivoro, in basso quello dell'erbivoro. Ognuno regge un solo creeple vivo; i creeple in pericolo si disegnano sdraiati.\n\nIn basso l'esposizione: due file di cinque mutazioni (Metabolismo: rosse e gialle; Darwin: verdi e blu). Costano 0, 2, 4, 6; la quinta, in cima al mazzo, costa 8. A sinistra la carta evento e le decisioni, a destra le schede dei phylum."},
	{"t": "Preparazione", "ill": "cratoni", "x": "Ogni giocatore riceve un phylum, i suoi 35 creeple (7 per forma) e la carta archetipo. I cratoni di partenza (Laurentia per l'Arancio, Siberia per il Nero, Baltica per il Verde, Gondwana per il Bianco) si uniscono a caso in un unico supercontinente; ognuno mette un archetipo (la cupola) come erbivoro nell'esagono segnato con il suo colore.\n\nSi mescolano i due mazzi di mutazioni e si girano cinque carte per fila. Si mescolano i 15 eventi e se ne mettono 5 per l'era I.\n\nIl primo turno (l'Ordoviciano noioso) non ha eventi e si gioca dal numero scheletrico più alto: Bianco 4, Nero 3, Arancio 2, Verde 1."},
	{"t": "Sequenza del turno", "ill": "fasi", "x": "Ogni turno ha quattro fasi.\n\n1. Eventi: si gira la carta evento; in alto c'è l'ordine di gioco del turno (i colori assenti giocano dopo, gli altri nell'ordine indicato) e poi si applicano i suoi effetti.\n2. Azioni: ogni giocatore, nell'ordine, fa le sue 2 azioni; alla fine l'esposizione scorre a sinistra e si riempie.\n3. Dispersione: ogni giocatore mette in mappa i suoi nuovi nati.\n4. Sepolture: gli endotermi in pericolo si spostano, poi i creeple in pericolo tornano fra i non nati; alla fine dell'era si danno i fossili.\n\nLa partita dura due ere (5 eventi ciascuna, 11 turni in tutto) e finisce prima se una specie acquisisce il linguaggio."},
	{"t": "Gli eventi", "ill": "evento", "x": "Nel gioco Dente e Artiglio di ogni carta evento contano solo tre icone; le altre (clima, deriva dei continenti, crateri, serbatoio) appartengono al gioco completo «Achterbahn» (montagne russe), spiegato nella seconda sezione del regolamento.\n\nMutageno: si scartano le 8 mutazioni esposte che non sono in cima ai mazzi e si rimpiazzano. Si tira un dado più un dado per era: il risultato più alto è il limite di organi. Ogni specie con più organi (basali più extra) perde gli organi in eccesso; ogni organo bianco alza il limite di 2. Perdere un organo basale estingue la specie.\n\nRadiazione metabolica (rosso/giallo) o darwiniana (verde/blu): ogni specie con un organo extra di quei colori ne perde uno.\n\nEpidemia: la specie con più creeple in mappa (anche in pericolo) perde metà dei creeple, per difetto; con un pareggio la subiscono tutte."},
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
	{"t": "Scelte di questa versione", "ill": "copertina", "x": "Dove il regolamento lascia una decisione al giocatore, il gioco digitale fa così:\n- la personalità si ricompone da sola, scegliendo la fila che dà più emozioni senza togliere carte già dentro;\n- lo scambio trofico si fa sempre quando è possibile, perché salva il creeple;\n- nelle contese fra due specie dello stesso colore resta la specie con più organi (a parità, chi c'era già);\n- i cubetti, i creeple e i dischi non hanno limiti di quantità (la «deriva genetica» del regolamento non serve);\n- veleno, mostri, Medea e taglia non si usano, come prevede il gioco Dente e Artiglio (ci sono nel gioco completo «Achterbahn», seconda sezione);\n- il solitario su Marte e le varianti di Venere sono nella terza sezione del regolamento; Bios: Mesofauna, che è un gioco a sé, non è incluso.\n\nBios: Megafauna è di Phil Eklund, Jon Manker e Andrew Doull (Sierra Madre Games, Ion Game Design). Versione digitale amatoriale, non ufficiale, con le carte tradotte in italiano sulla grafica originale. Font: Montserrat e Barlow (licenza OFL)."},
]

const PAGINE_ACH := [
	{"t": "Il gioco completo Achterbahn", "ill": "strisce", "x": "«Achterbahn» in tedesco vuol dire montagne russe: è il gioco completo, con tutte le regole. Oltre a tutto quello del gioco Dente e Artiglio ci sono:\n- il clima, con il serbatoio di ossigeno, nuvole e atmosfera e la striscia delle latitudini;\n- i quattro cratoni sempre in gioco, separati dall'oceano, che vanno alla deriva verso nord e sud, si scontrano, si uniscono in continenti e si spaccano;\n- i dischi sulla mappa: foreste, montagne, ghiacci e fioriture al largo;\n- le carte biosfera (troppo caldo, riccioli d'oro, troppo freddo) accanto all'evento extraterrestre;\n- la taglia delle specie, i mostri e il veleno;\n- Medea, il supercattivo, che decide come si muovono i dischi.\n\nSi gioca sempre in 2 ere e 11 turni; la partita finisce prima con il linguaggio o con l'effetto serra galoppante. Si sceglie il gioco nella preparazione della partita."},
	{"t": "Preparazione di Achterbahn", "ill": "serbatoio", "x": "Tutti e quattro i cratoni si mettono in fila, in ordine casuale, separati dall'oceano, ognuno con il suo dado della latitudine a 4 (all'equatore). Su ogni cratone: un disco nero nella piattaforma al largo nord e uno in quella sud, con sopra quest'ultima un disco verde (una fioritura di plancton); al centro un disco bianco, tranne la Siberia che ha un disco nero.\n\nNel serbatoio: 14 dischi verdi nell'ossigeno (7%), 6 bianchi nelle nuvole (albedo 0,4), 3 neri e 3 bianchi nell'atmosfera (clima Eden). Si mescolano i tre mazzi della biosfera.\n\nOgni specie parte con taglia 1. Il phylum con il numero scheletrico più basso prende la carta Medea. Il primo turno resta senza eventi."},
	{"t": "Il serbatoio", "ill": "serbatoio", "x": "I dischi si impilano dal basso; contano i valori del primo posto libero sopra l'ultimo disco.\n\nOssigeno (dischi verdi): più dischi, meno ossigeno. L'ingranaggio dà le azioni di Arancio, Nero e Bianco (da 1 a 4); il cuore scuro è il loro limite di organi al mutageno. Con 6 dischi o più ci sono i microbi, con 5 o meno gli incendi: alcune frecce degli eventi valgono solo con l'uno o con gli altri.\n\nNuvole (dischi bianchi): l'albedo. Il cuore verde è il limite di organi del Verde al mutageno: le piante soffrono sia con troppe nuvole sia con troppo poche. Da 3 dischi ci sono le precipitazioni, da 7 il cielo coperto.\n\nAtmosfera (neri e bianchi, in qualsiasi ordine): il clima. 0 dischi ghiacciaia, 1 era glaciale, 2-3 fresco, 4-6 Eden, 7-10 tiepido, 11-12 serra. L'ingranaggio dà le azioni del Verde. Con 13 dischi a fine eventi arriva l'effetto serra galoppante: è l'ultimo turno e il Verde ha 5 azioni."},
	{"t": "Latitudini, umidità e venti", "ill": "strisce", "x": "La striscia delle latitudini va da 0 (polo nord) a 7 (polo sud) e cambia con il clima dell'atmosfera: ce ne sono sei, dalla ghiacciaia alla serra. Il dado della latitudine di un cratone dice dov'è la sua fila centrale (da 1 a 6): la fila nord è una latitudine sopra, la fila sud una sotto.\n\nColore del dado: verde vuol dire umida, bianco arida. Decide il climax (foreste o ghiacci) e la nicchia di umidità nelle contese fra erbivori: perde chi ha meno organi di quel colore (verdi nelle latitudini umide, bianchi in quelle aride).\n\nVenti: soffiano solo nelle latitudini 1 e 6 (verso est) e 3 e 4 (verso ovest). Le zattere partono solo da una costa in quelle latitudini e nel verso del vento, fino alla prima costa della stessa latitudine, anche facendo il giro del globo. L'evento «vento forte» fa soffiare il vento in tutte le latitudini e in entrambe le direzioni per un turno."},
	{"t": "Dischi e biomi", "ill": "biomi", "x": "Un disco sull'esagono prende il posto del suo colore: verde = foresta, nero = montagna, bianco = ghiaccio (o deserto).\n\nForesta: ci vivono tutti tranne i nuotatori, corridore rosso; costa 1 (2 per i nuotatori). Montagna e ghiaccio: nessuno ci può vivere; costano 2 (1 per i volatori). Un mare con un disco verde è terraferma coperta di foresta.\n\nFioritura: una piattaforma al largo con un disco verde sopra il nero. È come un mare per i nuotatori (erbivori e carnivori, corridore giallo); ci si entra solo nuotando dall'esagono vicino, da una piattaforma vicina dello stesso cratone o con la zattera.\n\nDischi di Damocle: un disco nero o bianco che scende su un cratone libera il disco che c'era e mette in pericolo chi non può viverci. Gerarchia: il nero batte il bianco, entrambi battono il verde; non si mette un disco su uno dello stesso colore o più forte."},
	{"t": "Eventi e carte biosfera", "ill": "biosfera", "x": "Si gira l'evento extraterrestre. Se in alto a destra non c'è il simbolo della biosfera stabile, si pesca una carta biosfera dal mazzo del clima attuale (troppo freddo con ghiacciaia ed era glaciale, riccioli d'oro con fresco ed Eden, troppo caldo con tiepido e serra) e si mette accanto. L'icona in alto a destra dell'evento (deriva o cratere) colpisce il cratone indicato in alto a sinistra della carta biosfera.\n\nSi risolvono le icone riga per riga, prima l'evento e poi la biosfera:\n- Deriva in latitudine: il continente con il dado si sposta di 1 o 2 latitudini (fra 1 e 6).\n- Cratere: si tira un dado e nasce una montagna nell'esagono con quel numero.\n- Collisione o sorpasso: il cratone indicato va verso est o ovest; se incontra un continente nelle stesse latitudini lo urta, se no lo sorpassa.\n- Spaccatura della Pangea: un continente di 3 o più cratoni si divide e ogni cratone riprende il suo dado.\n- Climax: nelle latitudini indicate le erbe senza disco diventano foreste (dado verde) o ghiacci (dado bianco).\n- Diluvio: col caldo e i riccioli d'oro il mare sale e libera i dischi dai mari; col freddo i mari diventano foreste o ghiacci.\n- Mutageno, radiazione, epidemia come nel gioco base (il mutageno usa i cuori del serbatoio)."},
	{"t": "Collisioni e continenti", "ill": "collisione", "x": "Nella collisione il continente che si muove avanza finché uno dei suoi esagoni tocca una costa dell'altro nella stessa latitudine (può sorpassare i continenti che stanno in altre latitudini, anche facendo il giro del mondo).\n\nOrogenesi: nascono montagne (dischi neri presi dall'atmosfera) in tutti gli esagoni del continente urtato che toccano quello in movimento.\n\nLe piattaforme al largo schiacciate fra i due continenti scompaiono: i loro dischi tornano nel serbatoio e i nuotatori che ci vivevano vanno in pericolo.\n\nI due diventano un unico continente: il dado della latitudine resta solo a quello che si muoveva, l'urtato lo perde (e da allora non può più derivare né urtare da solo).\n\nNel sorpasso i due continenti si scambiano di posto verso est o verso ovest, senza toccarsi."},
	{"t": "Le frecce del serbatoio", "ill": "frecce", "x": "Una freccia sposta un disco del suo colore (nero, bianco o verde) dal posto a sinistra a quello a destra: ossigeno, nuvole, atmosfera, terraferma (esagoni dei cratoni) o piattaforme al largo. Le parentesi con un simbolo accanto valgono solo con microbi, incendi, precipitazioni o cielo coperto.\n\nVerso la terraferma: Medea sceglie l'esagono (rispettando la gerarchia di Damocle). Con l'ombra pluviometrica il bianco va solo al centro di un cratone o sottovento a una montagna; se non c'è posto, niente.\n\nVerso le piattaforme: un nero su una piattaforma vuota, un verde solo sopra un nero.\n\nGrilletto facile (freccia tripla): Medea può spostare tutti i dischi di quel colore, invece di uno solo; se il Verde è in gioco, chi spara deve poi cedere la carta Medea a un altro giocatore.\n\nRiserva vuota: se manca il disco da prendere, Medea lo prende da un'altra riserva e poi da un esagono (non con il grilletto facile)."},
	{"t": "Medea, il supercattivo", "ill": "medea", "x": "Chi ha la carta Medea fa tutte le scelte del clima:\n- Biosfera: quale esagono riceve o perde un disco.\n- Semina delle nuvole: un disco bianco liberato va nelle nuvole o nell'atmosfera (in questa versione Medea lo decide una volta per evento).\n- Grilletto facile e riserva vuota, come nella pagina precedente.\n\nAzione Medea: usando tutte le azioni del turno (deve essere la prima e unica scelta) prendi la carta da chi la ha. Si può fare anche da Lazzaro. La carta Medea non sta nel tableau di una specie e non si perde con le estinzioni; a fine partita vale 1 punto a chi la tiene.\n\nMedea rappresenta i microbi anaerobi che vorrebbero un pianeta senza ossigeno: il metano che libera può provocare le grandi estinzioni."},
	{"t": "Taglia, kiwi e dispersione", "ill": "taglia", "x": "Ogni specie ha un dado della taglia, da 1 a 6, che la figlia eredita dalla madre.\n\nAzione Taglia: ogni tua specie può crescere o rimpicciolire di un punto. Se supera la taglia massima di una carta promossa, la carta si scarta con i suoi organi (se è nella personalità perde solo gli organi). Se supera la taglia massima del genotipo diventa un kiwi: torna archetipo con tutti i suoi organi e mutazioni, ma solo se l'archetipo è estinto; altrimenti si estingue.\n\nNon si può promuovere un orientamento con una taglia massima più bassa della taglia della specie; una speciazione verso una forma troppo piccola dà un kiwi (se l'archetipo è libero).\n\nPunti di dispersione: taglia più organi blu. Una specie di taglia 6 è endoterma anche senza organi bianchi.\n\nContese: fra erbivori, dopo il corridore e l'umidità, perde il più piccolo. Fra carnivori, dopo il corridore perde chi è più lontano di taglia dalla preda, poi il più piccolo."},
	{"t": "Mostri e veleno", "ill": "mostri", "x": "Mostro: alcune carte promosse hanno un organo extra con il segnalino del mostro. Vale tanti organi di quel colore quanta è la taglia della specie, in tutto (contese, limiti, radiazioni). Se il mostro deve perdere un organo, la specie rimpicciolisce di 1; solo a taglia 1 si toglie il segnalino.\n\nVeleno: una specie con la vedova nera su una carta promossa è velenosa. Un erbivoro velenoso può essere mangiato solo da un carnivoro velenoso o più grande.\n\nMutageno: il limite di organi non si tira con i dadi ma si legge nel serbatoio: il cuore scuro dell'ossigeno per Arancio, Nero e Bianco, il cuore verde delle nuvole per il Verde, più 2 per ogni organo bianco. Una specie con l'austorio di numero 5 usa il cuore scuro, con lo 0 quello verde.\n\nAzioni: Arancio, Nero e Bianco ne hanno quante l'ingranaggio dell'ossigeno; il Verde quante quello dell'atmosfera. Il Verde può prendere carte rosse o gialle solo con l'icona della pianta carnivora."},
	{"t": "Scelte di questa versione (Achterbahn)", "ill": "strisce", "x": "Dove il regolamento lascia margine, il gioco digitale fa così:\n- la deriva o il cratere dell'icona in alto si risolve dopo le icone dell'evento extraterrestre e prima di quelle della carta biosfera;\n- Medea sceglie una volta per evento dove vanno (o da dove vengono) i dischi bianchi;\n- l'ombra pluviometrica considera i tre esagoni sottovento a una montagna, nelle latitudini con il vento;\n- dopo una spaccatura della Pangea i cratoni si separano di uno spazio d'oceano, mantenendo l'ordine;\n- le collisioni e le derive non fanno mai sovrapporre due cratoni: chi si muove si ferma accanto;\n- il globo ha una circonferenza di 24 esagoni; la mappa lo taglia nel tratto d'oceano più largo;\n- l'azione Medea si può scegliere solo come prima azione del turno."},
]

const PAGINE_PIANETI := [
	{"t": "Marte e Venere", "ill": "pianeti", "x": "Due varianti del gioco completo Achterbahn su pianeti che perdono i loro oceani (parti K e L del regolamento).\n\nSolitario su Marte: tu giochi un animale (Arancio, Nero o Bianco) e accanto a lui c'è il Verde, una pianta aliena semiautomatica. Vinci se a fine partita sei vivo e i mari non sono evaporati; con almeno 15 punti è una vittoria decisiva. Si perde se i mari spariscono o se la pianta si estingue.\n\nVenere, pianta contro animale: due giocatori, uno è il Verde.\nVenere fra animali: due o tre animali, la pianta è automatica e la guida chi ha la carta Medea.\n\nSi gioca la partita lunga: tre ere, fino a 16 turni; nell'era III la cometa di Chicxulub chiude la partita. Su Venere vince chi ha più punti, ma solo se i mari ci sono ancora e nessuno si è estinto."},
	{"t": "Preparazione sui pianeti", "ill": "pianeti", "x": "Marte usa i cratoni Tharsis e Arabia, Venere Aphrodite e Ishtar, separati all'equatore. Ogni esagono è un altopiano o un bacino: nei bacini c'è un disco bianco, il mare (4 su Marte, 6 su Venere). Sulle tre piattaforme al largo della costa ovest di ogni cratone c'è un disco nero; quella più a nord di Tharsis è l'Olympus Mons, che non si toglie mai (salvo una collisione) e dove non vive nessuno.\n\nMarte ha 6 dischi neri e 6 bianchi, Venere 12 e 12; niente dischi verdi. I bianchi avanzati si dividono fra nuvole e atmosfera, i neri vanno in atmosfera.\n\nGli animali partono come Lazzaro e al primo turno resuscitano. La pianta ha 5 creeple per forma (niente volatori) e mette due archetipi accanto al mare. I creeple verdi non nati stanno sulla traccia dell'ossigeno: fanno da dischi verdi, quindi più piante in mappa vogliono dire più ossigeno e più azioni per gli animali."},
	{"t": "Piante, erbivori e carnivori", "ill": "pianeti", "x": "Sui pianeti ci sono tre livelli: in basso le piante (solo il Verde), al centro gli erbivori, in alto i carnivori. Il Verde può essere pianta o erbivoro, mai carnivoro; gli animali sono erbivori o carnivori.\n\nHabitat delle piante aliene: la pianta di palude (archetipo) e il tubero (scavatore) a un esagono dal mare; l'alga (nuotatore) nel mare o su una piattaforma al largo con il carbonio; il cactus (corazzato) a uno o due esagoni dal mare. Una pianta fuori dal suo habitat appassisce e muore alle sepolture.\n\nUn erbivoro può vivere solo dove c'è una pianta da mangiare: della sua forma o un archetipo; chi ha almeno due organi verdi mangia anche i cactus. La contesa fra erbivori segue le regole dei carnivori, con la pianta come preda. Il corridore dell'esagono è quello della pianta: rosso per la pianta di palude e il tubero, giallo per l'alga e il cactus.\n\nEntrare in terraferma costa 1 (2 ai nuotatori), nel mare 2 (1 a nuotatori e volatori). L'umidità è sempre verde."},
	{"t": "Eventi su Marte e Venere", "ill": "pianeti", "x": "Prima degli eventi si pesca sempre una carta biosfera, secondo l'atmosfera. Cambiano:\n- niente climax; il diluvio conta solo dal clima tiepido in su e fa evaporare un disco bianco;\n- l'ombra pluviometrica fa sublimare un disco bianco;\n- si ignorano gli eventi sui dischi verdi, ma un grilletto facile che libera dischi verdi permette a Medea di far estinguere una specie della pianta (non l'archetipo);\n- gli eventi sui cratoni terrestri valgono solo per quello con lo stesso simbolo (su Marte Gondwana è Tharsis e Laurentia è Arabia, su Venere Baltica è Aphrodite e Siberia è Ishtar);\n- su Marte i vulcani (eruzione VEI 8, trappi di basalti, anello di fuoco) fanno nascere la montagna accanto all'Olympus Mons;\n- tettonica a lumaca: i continenti si muovono solo quando arriva un evento con la biosfera stabile, e con i movimenti della carta precedente;\n- la spaccatura della Pangea divide sempre i due cratoni;\n- la radiazione toglie un organo di entrambi i colori;\n- l'epidemia ignora le piante;\n- su Marte non c'è serra galoppante, su Venere solo con tutti i 24 dischi in cielo."},
	{"t": "Medea, danza della pioggia e venti", "ill": "medea", "x": "Su Marte la carta Medea è sempre tua; su Venere pianta contro animale la tiene la pianta, ma la semina delle nuvole la decide l'animale; fra animali parte da chi ha lo scheletro più basso e si può prendere con l'azione Medea, e chi la tiene guida anche la pianta.\n\nDanza della pioggia: se la popolazione di Medea supera il suo limite di organi (cuore scuro o verde, senza contare gli organi bianchi), alla fine degli eventi può far piovere un disco bianco dalle nuvole su un bacino, che torna mare; può anche spostare una montagna al largo (erosione). In quel turno la pianta ha un'azione in meno.\n\nVenti: su Marte soffiano verso est in tutte le latitudini, su Venere verso ovest; con il vento forte in entrambe le direzioni.\n\nPianta semiautomatica: prende per prima la carta della pianta carnivora più economica, promuove per prime le carte con veleno o mutualismo, cresce soltanto e non resuscita; dove c'è già una pianta deve fare l'erbivoro, se può. Nel solitario su Marte, se metti il Verde su «Umano», la giochi tu senza questi vincoli."},
	{"t": "Scelte di questa versione (pianeti)", "ill": "pianeti", "x": "- Bacini e altopiani dei quattro cratoni sono letti dalla grafica originale: Tharsis e Arabia hanno due bacini ciascuno, Aphrodite e Ishtar tre;\n- i due archetipi iniziali della pianta si mettono a caso accanto al mare;\n- nel solitario la pianta semiautomatica la gioca l'IA con i vincoli del regolamento (puoi giocarla tu mettendo il Verde su Umano);\n- il corridore delle piante aliene è rosso per la pianta di palude e il tubero, giallo per l'alga e il cactus;\n- nella contesa fra due piante resta quella con più organi verdi, poi la più grande; a parità quella che c'era già;\n- il globo dei pianeti è largo 16 esagoni;\n- su Venere fra animali la pianta non è in classifica e non riceve fossili;\n- nei premi fossili di Venere ogni creeple animale vale 2."},
]

const PAGINE_CAMPAGNA := [
	{"t": "La campagna della trilogia Bios", "ill": "copertina", "x": "Bios: Megafauna è il secondo gioco della trilogia: si può continuare la partita di Bios: Genesis (che si gioca a parte, su un tavolo vero o in un'altra app) e poi proseguire in Bios: Origins.\n\nNella preparazione della partita tocca «Campagna da Genesis»: sotto ogni posto compare il pulsante «Genesis», dove scrivi come hai finito Genesis: il macroorganismo, i suoi organi, i bionti, gli endosimbionti e i punti.\n\nConviene giocare la partita lunga (pulsante «Partita lunga»): tre ere, fino a 16 turni, con la cometa di Chicxulub nell'era III, che chiude la partita (A6a).\n\nA fine partita «Scarica il risultato» salva, insieme al LOG, il riassunto per continuare: punti e specie sopravvissute di ogni phylum, con organi, mutazioni, emozioni e strumenti."},
	{"t": "Da Genesis a Megafauna (C2)", "ill": "copertina", "x": "Il macroorganismo decide il phylum:\n- muschi e funghi: Verde terrestre; Dickinsonia e alghe: Verde marino;\n- lumache e lombrichi: Arancio terrestre; brachiopodi e platelminti: Arancio marino;\n- euripteridi e insetti: Nero terrestre; trilobiti e chetognati: Nero marino;\n- anfibi: Bianco terrestre; stelle marine: Bianco marino;\n- onicofori: Arancio o Nero, a scelta (Opabinia è marino).\n\nTerrestre: l'archetipo parte con tanti organi basali quanti erano gli organi del macroorganismo, degli stessi colori, e con una mutazione non promossa (con un organo extra) per ogni bionte, del suo colore. Ogni due organi dello stesso colore se ne può fare uno bianco, una volta per colore.\n\nMarino: un solo organo iniziale, e al posto della cupola un nuotatore in un mare del suo cratone; al primo cambio di taglia la carta si gira sul lato di terra e diventa un archetipo (kiwi).\n\nLa carta del macroorganismo va nell'archivio fossile (1 punto) e i punti di Genesis si sommano alla fine (colonna «Genesis»). Chi non ha un macroorganismo al primo turno prende solo carte a costo zero."},
	{"t": "Endosimbionti e campagna in solitario", "ill": "copertina", "x": "Endosimbionti (C2k): se il tuo macroorganismo ospitava bionti endosimbionti di un altro giocatore di questa partita, uno dei tuoi creeple iniziali va sul genotipo del suo archetipo come ospite: per lui vale 1 di popolazione e 1 punto, come il mutualismo.\n\nCampagna in solitario (C3), con il solitario su Marte:\n- Genesis vinta da marino: l'animale parte come archetipo di terra, come nel solitario normale;\n- vinta da terrestre: l'archetipo risorge con una mutazione per ogni bionte, ma senza organi basali;\n- vinta da pianta: giochi anche la pianta, senza le regole della pianta semiautomatica;\n- persa: si parte normalmente, ma l'Ordoviciano non è noioso e al primo turno si gira un evento.\n\nScelte di questa versione: se due posti scelgono macroorganismi dello stesso colore, il secondo prende il colore e l'altro passa al colore libero (conservando il suo risultato di Genesis); l'organo dell'archetipo marino è quello del colore con più organi."},
]

func _pagine() -> Array:
	match sez:
		"dente":
			return PAGINE
		"ach":
			return PAGINE_ACH
		"pianeti":
			return PAGINE_PIANETI
	return PAGINE_CAMPAGNA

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
	var P := _pagine()
	pag = clampi(pag, 0, P.size() - 1)
	var pg: Dictionary = P[pag]
	var band := UI.pannello(Color(0.18, 0.16, 0.13), Color.TRANSPARENT, 0, 14, false)
	UI.metti(self, band, Rect2(px, py, pw, 64))
	# due sezioni: gioco Dente e Artiglio e gioco completo Achterbahn
	var sw := clampf(pw * 0.115, 124, 200)
	var sezioni := [["dente", "Dente e Artiglio"], ["ach", "Achterbahn"], ["pianeti", "Marte e Venere"], ["campagna", "Campagna"]]
	for si in 4:
		var sid: String = sezioni[si][0]
		UI.metti(self, UI.bottone(sezioni[si][1], func(): sez = sid; pag = 0; _indice = false; _disegna(), 17, UI.OCRA if sez == sid else UI.CARTA2), Rect2(px + pw - (4 - si) * (sw + 6) - 8, py + 10, sw, 44))
	var tsz := 26 if pw > 1300 else 20
	var tlw := pw - 4 * (sw + 6) - 50
	var ft: Font = UI.font_tit
	while tsz > 13 and ft and ft.get_string_size(pg.t.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, tsz).x > tlw:
		tsz -= 1
	UI.metti(self, UI.titolo(pg.t.to_upper(), tsz, UI.CARTA), Rect2(px + 26, py + 14, tlw, 40))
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
	UI.metti(self, ind, Rect2(px + 20, by, 180, 60))
	var av := UI.bottone("Avanti", func(): pag = mini(P.size() - 1, pag + 1); _disegna(), 24, UI.OCRA)
	av.disabled = pag == P.size() - 1
	UI.metti(self, av, Rect2(px + 210, by, 180, 60))
	# indice: numeri di pagina se c'è spazio, altrimenti un pulsante che apre l'elenco dei titoli
	var ix := px + 410
	var iw2 := (pw - 410 - 220) / P.size()
	if iw2 >= 40:
		for i in P.size():
			var ii: int = i
			var b := UI.bottone(str(i + 1), func(): pag = ii; _disegna(), 18, UI.OCRA if i == pag else UI.CARTA2)
			UI.metti(self, b, Rect2(ix + i * iw2, by + 6, iw2 - 4, 48))
	else:
		var nr := UI.testo("Pagina %d di %d" % [pag + 1, P.size()], 22, UI.GRIGIO, UI.font_cond_b, false)
		nr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UI.metti(self, nr, Rect2(ix, by + 14, 150, 34))
		UI.metti(self, UI.bottone("Indice", func(): _indice = true; _disegna(), 22, UI.CARTA2), Rect2(ix + 160, by, 160, 60))
	UI.metti(self, UI.bottone("Chiudi", func(): chiudi.emit(), 24, UI.LIME), Rect2(px + pw - 200, by, 180, 60))
	if _indice:
		_mostra_indice(Rect2(px, py, pw, ph))

## Elenco dei titoli delle pagine della sezione: si tocca il titolo per andarci.
func _mostra_indice(r: Rect2) -> void:
	var P := _pagine()
	var p := UI.pannello(UI.CARTA, UI.INCHIOSTRO, 2, 16, true)
	UI.metti(self, p, r.grow(-20))
	var col := 2
	var righe := ceili(float(P.size()) / col)
	var bw := (r.size.x - 80 - 12) / col
	var bh := minf(56, (r.size.y - 120) / righe - 6)
	for i in P.size():
		var ii: int = i
		var b := UI.bottone("%d. %s" % [i + 1, P[i].t], func(): pag = ii; _indice = false; _disegna(), 19 if bh >= 44 else 16, UI.OCRA if i == pag else UI.CARTA)
		UI.metti(self, b, Rect2(r.position.x + 40 + (i / righe) * (bw + 12), r.position.y + 40 + (i % righe) * (bh + 6), bw, bh))
	UI.metti(self, UI.bottone("Torna alla pagina", func(): _indice = false; _disegna(), 22, UI.LIME), Rect2(r.end.x - 300, r.end.y - 90, 260, 56))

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
		"strisce":
			var sw := minf(d.x / 6.0 - 6, d.y * 128.0 / 1167.0)
			var sh := sw * 1167.0 / 128.0
			for i in 6:
				UI.metti(c, UI.quadro(UI.img("striscia%d.webp" % i), Vector2(sw, sh)), Rect2(i * (sw + 6), 0, sw, sh))
		"serbatoio":
			var bh := minf(d.y, d.x * 1945.0 / 938.0)
			var bw := bh * 938.0 / 1945.0
			UI.metti(c, UI.quadro(UI.img("serbatoio.webp"), Vector2(bw, bh)), Rect2((d.x - bw) / 2, 0, bw, bh))
		"medea":
			var mh := minf(d.y, d.x * 1028.0 / 673.0)
			var mw := mh * 673.0 / 1028.0
			UI.metti(c, UI.quadro(UI.img("medea.webp"), Vector2(mw, mh)), Rect2((d.x - mw) / 2, 0, mw, mh))
		"biosfera", "frecce", "collisione":
			var ids2 := ["carte/et10.webp", "carte/bio46.webp"] if tipo == "biosfera" else (["carte/bio17.webp", "carte/bio30.webp"] if tipo == "frecce" else ["carte/et03.webp", "carte/et14.webp"])
			var h2 := minf(d.y / 2 - 10, d.x * 524 / 800)
			for i in 2:
				UI.metti(c, UI.quadro(UI.img(ids2[i]), Vector2(h2 * 800 / 524, h2)), Rect2(0, i * (h2 + 10), h2 * 800 / 524, h2))
		"taglia":
			_due_carte(c, d, 13, true, 60, false)
		"pianeti":
			UI.metti(c, Disegno.new(_pianeti_ill), Rect2(Vector2.ZERO, d))
		"mostri":
			_due_carte(c, d, 26, false, 44, false)
		"biomi":
			UI.metti(c, Disegno.new(_biomi_ill), Rect2(Vector2.ZERO, d))
		"punteggio":
			UI.metti(c, UI.quadro(UI.img("str_Pietra.webp"), Vector2(d.x / 2 - 10, d.y * 0.6)), Rect2(0, 0, d.x / 2 - 10, d.y * 0.6))
			UI.metti(c, UI.quadro(UI.img("str_Rete.webp"), Vector2(d.x / 2 - 10, d.y * 0.6)), Rect2(d.x / 2 + 10, 0, d.x / 2 - 10, d.y * 0.6))
			UI.metti(c, UI.quadro(UI.img("arch_W.webp"), Vector2(d.x, d.y * 0.36)), Rect2(0, d.y * 0.64, d.x, d.y * 0.36))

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

## I quattro cratoni di Marte e Venere.
func _pianeti_ill(cv: Control) -> void:
	var d := cv.size
	var nomi := ["Tharsis", "Arabia", "Aphrodite", "Ishtar"]
	var w := d.x / 2 - 10
	var R := minf(w / 5.6, (d.y / 2 - 40) / 4.8)
	var pos: Array = Motore.DATI.posizioni
	for i in 4:
		var o := Vector2((i % 2) * (w + 20) + w / 2, (i / 2) * (d.y / 2) + d.y / 4 + 10)
		for k in 7:
			var q := float(pos[k][0])
			var r := float(pos[k][1])
			var cc := o + Vector2(R * sqrt(3.0) * (q + r / 2.0), R * 1.5 * r)
			var tx := UI.img("mappa/%s_%d.webp" % [nomi[i], k])
			var tw := R * sqrt(3.0)
			cv.draw_texture_rect(tx, Rect2(cc - Vector2(tw, tw * 1.15) / 2, Vector2(tw, tw * 1.15)), false)
			if Motore.DATI.cratoni[nomi[i]].biomi[k] == "bacino":
				cv.draw_circle(cc + Vector2(-R * 0.45, 0), R * 0.22, Color(0.96, 0.96, 0.96))
				cv.draw_arc(cc + Vector2(-R * 0.45, 0), R * 0.22, 0, TAU, 20, Color(0, 0, 0, 0.7), 2.0)
		cv.draw_string(UI.font_cond_b, Vector2((i % 2) * (w + 20) + 4, (i / 2) * (d.y / 2) + 22), ("Marte: " if i < 2 else "Venere: ") + nomi[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UI.INCHIOSTRO)

## Biomi del gioco Achterbahn: esagoni con i dischi e la tabella dei costi.
func _biomi_ill(cv: Control) -> void:
	var d := cv.size
	var R := minf(d.x / 9.0, d.y / 7.0)
	var voci := [["Baltica", 1, "V", "Foresta"], ["Baltica", 2, "N", "Montagna"], ["Baltica", 5, "B", "Ghiaccio"]]
	for i in 3:
		var cc := Vector2(R * 1.3 + i * R * 2.6, R * 1.3)
		var t := UI.img("mappa/%s_%d.webp" % [voci[i][0], voci[i][1]])
		var tw := R * sqrt(3.0)
		cv.draw_texture_rect(t, Rect2(cc - Vector2(tw, tw * 1.155) / 2, Vector2(tw, tw * 1.155)), false)
		var col: Color = {"V": Color(0.30, 0.72, 0.30), "N": Color(0.1, 0.1, 0.1), "B": Color(0.96, 0.96, 0.96)}[voci[i][2]]
		cv.draw_circle(cc, R * 0.36, col)
		cv.draw_arc(cc, R * 0.36, 0, TAU, 28, Color(0, 0, 0, 0.7), 3.0)
		cv.draw_string(UI.font_cond_b, cc + Vector2(-R * 0.7, R * 1.35), voci[i][3], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UI.INCHIOSTRO)
	var y0 := R * 3.1
	var forme := Motore.FORME
	var biomi := ["foresta", "monte", "ghiaccio", "fioritura"]
	var nomi := ["Foresta", "Montagna", "Ghiaccio", "Fioritura"]
	var rh := (d.y - y0) / 6.0
	var cw := d.x / 5.0
	for k in 4:
		cv.draw_string(UI.font_cond_b, Vector2(cw * (k + 1), y0 + rh * 0.6), nomi[k], HORIZONTAL_ALIGNMENT_LEFT, cw - 4, 19, UI.INCHIOSTRO)
	for i in forme.size():
		var f: String = forme[i]
		var y := y0 + rh * (i + 1)
		UI.disegna_creeple(cv, Vector2(cw * 0.45, y + rh * 0.4), rh * 0.6, f, "O")
		for k in 4:
			var b: String = biomi[k]
			var ab: bool = Motore.ABITA[b].has(f)
			var c: int = int(Motore.COSTO[b][f])
			var tx := ("vive, %d" % c) if ab else ("passa, %d" % c if c < 50 else "no")
			cv.draw_string(UI.font_cond, Vector2(cw * (k + 1), y + rh * 0.6), tx, HORIZONTAL_ALIGNMENT_LEFT, cw - 4, 19, UI.INCHIOSTRO if ab else UI.GRIGIO)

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
