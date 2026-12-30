class_name OriDati
extends RefCounted
## Dati di Bios: Origins (2a ed.): carte sfida delle quattro epoche, idee del mercato, tracce tecnologiche,
## filosofia, placca della specie. Testi tradotti in italiano dalla versione originale.

const COLORI := ["B", "W", "O", "G"]
const SPECIE := {"B": "Sapiens", "W": "Neanderthal", "O": "Denisova", "G": "Hobbit"}
const SPECIE_LAT := {"B": "Homo sapiens", "W": "Homo neanderthalensis", "O": "Homo denisova", "G": "Homo floresiensis"}
const PARTENZA_NOME := {"B": "Zimbabwe", "W": "Spagna", "O": "Cina", "G": "Indonesia"}
const DISC := ["C", "P", "I"]
const DISC_NOME := {"C": "Cultura", "P": "Politica", "I": "Industria"}
const DISC_MOTTO := {"C": "Lavora per gli dei", "P": "Lavora per la società", "I": "Lavora per te stesso"}
# corone: numero -> disciplina (la 4 dà un encefalizzare gratis)
const CORONA := {1: "C", 2: "P", 3: "I", 4: "I"}

# tracce tecnologiche: valori degli stadi
const TECH := ["F", "E", "M", "I", "A", "N"]
const TRACCIA := {"F": [1, 2, 3, 4, 6, 8], "E": [3, 4, 5, 6, 7, 8], "M": [1, 2, 3, 4, 5, 6], "I": [1, 2, 4, 6, 8, 10], "A": [0, 1, 2, 3, 5, 8], "N": [1, 2, 3, 4, 5, 6]}
const TECH_NOME := {"F": "Impronta", "E": "Energia", "M": "Metallurgia", "I": "Immunologia", "A": "Marittimo", "N": "Informazione"}
const TECH_SPIEGA := {"F": "segnalini massimi per esagono", "E": "spot massimi in una diffusione", "M": "forza in guerra", "I": "difesa dalle malattie", "A": "spot d'acqua attraversabili", "N": "anziani per specializzazione; costo della biblioteca"}
const STADIO_NOME := {
	"F": ["Cacciatori-raccoglitori", "Pastori nomadi", "Taglia e brucia", "Maggese breve", "Monocoltura industriale", "Rivoluzione verde"],
	"E": ["Fuoco", "Ceramica", "Mulini", "Carbone e vapore", "Petrolio ed elettricità", "Nucleare"],
	"M": ["Età della pietra", "Calcolitico", "Età del bronzo", "Età del ferro", "Polvere da sparo", "Alluminio e plastica"],
	"I": ["Fasciatura", "Sepoltura", "Conservazione del cibo", "Farmaci e anestesia", "Chirurgia asettica", "Vaccini"],
	"A": ["Nuoto", "Barche", "Galee", "Navi", "Aerei", "Spazio"],
	"N": ["Racconto", "Arte e simboli", "Alfabeto e numeri", "Stampa", "Telegrafo", "Radio e Internet"]}

# filosofia: "S" al centro, poi tre bracci di 3 caselle: I (in alto), P (sinistra), C (destra)
const FILO := {
	"S": {"n": "Inizio", "fav": "", "crisi": "civile", "no": "", "caos": ""},
	"I1": {"n": "Legge naturale", "fav": "I", "crisi": "civile", "no": "", "caos": ""},
	"I2": {"n": "Abolizionismo", "fav": "I", "crisi": "civile", "no": "P", "caos": "ens"},
	"I3": {"n": "Libertà", "fav": "I", "crisi": "civile", "no": "P", "caos": "ens"},
	"P1": {"n": "Legge umana", "fav": "P", "crisi": "economica", "no": "", "caos": ""},
	"P2": {"n": "Agnosticismo", "fav": "P", "crisi": "economica", "no": "C", "caos": "pred"},
	"P3": {"n": "Uguaglianza", "fav": "P", "crisi": "economica", "no": "C", "caos": "pred"},
	"C1": {"n": "Legge soprannaturale", "fav": "C", "crisi": "genocidio", "no": "", "caos": ""},
	"C2": {"n": "Pacifismo", "fav": "C", "crisi": "genocidio", "no": "I", "caos": "war"},
	"C3": {"n": "Unità", "fav": "C", "crisi": "genocidio", "no": "I", "caos": "war"}}

# azioni e avanzamenti
const AZ := {
	"sp": "Diffondere", "art": "Arte", "pre": "Preghiera", "enc": "Encefalizzare", "abs": "Astrazione",
	"spe": "Specializzare", "inv": "Inventare", "lib": "Biblioteca", "ele": "Eleggere", "dom": "Addomesticare",
	"cul": "Coltivare", "pro": "Prospezione", "lux": "Prospezione di lusso", "met": "Prospezione di metallo", "dem": "Demagogia", "pur": "Purga",
	"war": "Guerra", "pred": "Predicare", "ens": "Schiavizzare", "tra": "Commercio", "arti": "Artigiano",
	"con": "Costituzione", "cw": "Guerra fredda", "exo": "Esogamia", "rac": "Razzismo", "sci": "Scienza", "pse": "Pseudoscienza", "caos": "Caos"}
const AZ_SPIEGA := {
	"sp": "Muovi un migrante (o mettine uno nuovo sopra un tuo segnalino) lungo i lati degli esagoni, fino a tanti spot quanto la tua energia.",
	"art": "Sposta una pedina dal misticismo al Libero Arbitrio.",
	"pre": "Sposta una pedina della placca del cervello nel misticismo.",
	"enc": "Sposta una pedina dalle emozioni al vocabolario.",
	"abs": "Sposta una pedina dal vocabolario al Libero Arbitrio.",
	"spe": "Metti pedine del Libero Arbitrio sulle idee del mercato come anziani (fino alla tua informazione).",
	"inv": "Inventa un'idea del mercato con almeno un tuo anziano e tanti anziani quanto la sua riga: Eureka a te e a chi ha anziani lì.",
	"lib": "Spendi tanti anziani quanto la tua informazione: +1 informazione.",
	"ele": "Spendi tutti gli anziani: scegli la classe dirigente e sopprimi i dissidenti (una città persa per ciascuno).",
	"dom": "Trasforma un migrante in città su una risorsa marrone (animale) di un esagono che tocca.",
	"cul": "Trasforma un migrante in città su una risorsa bianca (orticoltura) di un esagono che tocca.",
	"pro": "Trasforma un migrante in città su una risorsa nera (minerale, lusso, petrolio, uranio), se hai la tecnologia richiesta.",
	"lux": "Prospezione solo su una risorsa di lusso.",
	"met": "Prospezione solo su una risorsa di metallo.",
	"dem": "Sposta la filosofia di 0 o 1 passo.",
	"pur": "Scarta tutte le altre fondazioni della colonna (i dissidenti su di esse vengono soppressi).",
	"war": "Diffondi su un migrante nemico o accanto a una sua città: vince la metallurgia più alta.",
	"pred": "Con più misticismo dell'avversario, converti un suo migrante o una sua città.",
	"ens": "Con più urbanizzazione dell'avversario, schiavizza un suo migrante o una sua città.",
	"tra": "Diffondi su un segnalino nemico e spendi il migrante: entrambi ricevete una negoziazione.",
	"arti": "Metti una pedina del Libero Arbitrio come anziano su un'idea del mercato.",
	"con": "Gira una fondazione e spostala nella colonna dell'altro orientamento.",
	"cw": "Spendi un anziano: un avversario con meno benessere subisce un caos.",
	"exo": "Gioco avanzato: metti una pedina del Libero Arbitrio come emissario su un'invenzione di un avversario.", "rac": "Gioco avanzato: caccia l'emissario di un avversario da una tua invenzione.",
	"sci": "Gioco avanzato: prendi dalla tradizione un'idea industriale di cui hai i requisiti come invenzione.", "pse": "Gioco avanzato: prendi dalla tradizione un'idea culturale di cui hai i requisiti come invenzione.",
	"caos": "Subisci un caos: un tuo migrante diventa dissidente."}
const NON_USATE := ["exo", "rac", "sci", "pse"]

# eventi
const EV_NOME := {"folla": "Malattia di folla", "zoo": "Zoonosi", "cat": "Catastrofe", "fred": "Raffreddamento", "cald": "Riscaldamento",
	"defo": "Deforestazione", "fore": "Forestazione", "inq": "Inquinamento", "fame": "Carestia", "crisi": "Crisi", "dsx": "Dittatore di sinistra", "ddx": "Dittatore di destra"}
const EV_SPIEGA := {
	"folla": "Chi ha urbanizzazione maggiore dell'immunologia perde metà delle città e metà degli anziani, poi +1 immunologia.",
	"zoo": "Chi ha impronta maggiore dell'immunologia perde metà delle città e metà degli anziani, poi +1 immunologia.",
	"cat": "Nell'esagono colpito si distruggono città e migranti; un chip clima lì si gira e si sposta.",
	"fred": "Un chip mare diventa ghiaccio e va su un esagono ad anello bianco (distrugge la città lì).",
	"cald": "Un chip ghiaccio diventa mare e va su un esagono ad anello blu (distrugge la città lì).",
	"defo": "Un chip giungla diventa deserto e va su un esagono ad anello arancio (distrugge la città lì).",
	"fore": "Un chip deserto diventa giungla e va su un esagono ad anello verde (distrugge la città lì).",
	"inq": "Chi ha urbanizzazione maggiore dell'energia subisce un caos e perde un anziano o una città.",
	"fame": "Chi ha urbanizzazione maggiore dell'impronta perde metà delle città e metà degli anziani.",
	"crisi": "Dipende dalla filosofia: genocidio (destra), guerra civile (centro e alto), crisi economica (sinistra).",
	"dsx": "Niente asta: la carta va a chi ha più dissidenti.", "ddx": "Niente asta: la carta va a chi ha più misticismo."}

# carte sfida: [nome, religiosa, sopra, sotto, ev1, ev2, nome evento, eureka, requisito, luogo catastrofe]
# banda = [disciplina, opzioni, ha il dissenso]; opzione "x>y" = azione x con conseguente y; "F2" = tecnologia fino a 2
const SFIDE := [
	[ # Epoca I
		["Nomi propri", false, ["I", ["arti"], true], ["P", ["exo"], false], "fred", "cat", "Impatto di Hiawatha", ["pre"], "N2", "Impatto di Hiawatha"],
		["Sogni", true, ["I", ["pre>caos"], false], ["P", ["pred>caos", "art>caos"], false], "cald", "fame", "Evento di Dansgaard-Oeschger", ["pre"], "", ""],
		["Potlatch", true, ["I", ["tra"], true], ["P", ["art"], true], "fred", "cat", "Supervulcano di Yellowstone", ["pre"], "", "Yellowstone"],
		["Discorso rituale", true, ["C", ["enc"], true], ["P", ["pre>caos"], false], "fred", "cat", "Impatto di Zhamanshin", ["enc"], "", "Impatto di Zhamanshin"],
		["Corredi funebri", true, ["I", ["enc"], true], ["P", ["art"], true], "defo", "zoo", "Anchilostoma", ["pre"], "", ""],
		["Umorismo", false, ["C", ["enc"], false], ["I", ["art"], false], "fore", "folla", "Dissenteria", ["abs"], "", ""],
		["Comandi", false, ["C", ["enc"], true], ["P", ["con", "enc"], true], "cald", "folla", "Raffreddore", ["enc"], "", ""],
		["Pirotecnologia", false, ["C", ["pred", "M2"], false], ["P", ["sp", "pro"], false], "cald", "cat", "Strewnfield australasiatico", ["E4"], "", "Strewnfield australasiatico"],
		["Toelettatura e pettegolezzo", false, ["C", ["I2"], true], ["P", ["art"], true], "fred", "fame", "Dryas recente", ["enc"], "", ""],
		["Musilinguaggio", true, ["C", ["exo"], false], ["P", ["art", "pred"], false], "cald", "cat", "Clatrato di Ascensione", ["pre"], "", "Clatrato di Ascensione"],
		["Grida d'allarme", false, ["C", ["sp"], true], ["P", ["enc"], true], "fred", "zoo", "Influenza", ["enc"], "", ""],
		["Canti", true, ["C", ["enc"], false], ["I", ["pred", "art"], false], "cald", "zoo", "Tricocefalo", ["pre"], "", ""],
		["Maternese", false, ["C", ["sp", "enc"], false], ["I", ["sp", "art"], false], "defo", "folla", "Malaria", ["N2"], "", ""],
		["Paternità", false, ["I", ["sp", "lib"], true], ["P", ["sp", "arti"], true], "fore", "zoo", "Distoma epatico", ["pre"], "", ""],
		["Tormentoni", false, ["C", ["enc"], false], ["I", ["art"], false], "cald", "cat", "Supereruzione del Toba", ["art"], "", "Toba"],
		["Senso del tempo", false, ["I", ["arti", "N2"], false], ["P", ["art>abs"], false], "fore", "fame", "Estinzioni del tardo Pleistocene", ["abs"], "", ""],
		["Lessico mentale", false, ["I", ["abs>caos"], false], ["P", ["N2"], false], "fred", "folla", "Tubercolosi", ["enc"], "", ""],
		["Memoria semantica", false, ["I", ["art", "N2"], false], ["P", ["abs>caos"], false], "fred", "zoo", "Ascaride", ["enc"], "", ""],
		["Monogamia", true, ["C", ["arti"], false], ["I", ["sp", "art"], false], "cald", "zoo", "Tularemia", ["enc"], "", ""],
	],
	[ # Epoca II
		["Monologo interiore", false, ["C", ["abs", "exo"], false], ["I", ["pre", "abs", "N3"], false], "crisi", "zoo", "Vaiolo", ["abs"], "N2", ""],
		["Sciamanesimo ctonio", true, ["C", ["pre", "enc", "pred"], true], ["P", ["abs", "pre>caos"], false], "cald", "folla", "Scarlattina", ["enc"], "", ""],
		["Sillabario", false, ["C", ["pre", "abs", "pred"], false], ["I", ["abs", "N4"], false], "fore", "folla", "Difterite", ["N3"], "N2", ""],
		["Stele", false, ["C", ["sp", "pre", "abs", "pred"], false], ["P", ["abs", "sp"], true], "defo", "cat", "Clatrato delle Curili-Kamchatka", ["N2"], "", "Clatrato delle Curili-Kamchatka"],
		["Baratto e reciprocità", false, ["I", ["N3", "A1", "tra"], false], ["P", ["sp", "exo", "pro>A2"], true], "defo", "zoo", "Influenza", ["abs"], "", ""],
		["Cleromanzia", true, ["C", ["pre"], false], ["I", ["pre", "abs"], false], "fore", "inq", "Inquinamento da fuochi di legna", ["enc"], "", ""],
		["Matrimonio", true, ["C", ["F2", "sp", "ens"], false], ["I", ["sp", "dom>F2"], true], "fore", "folla", "Sifilide", ["E4"], "", ""],
		["Tabù", true, ["C", ["ens", "pre"], false], ["P", ["abs", "pre>caos"], true], "defo", "fame", "Aridificazione di 8200 anni fa", ["enc"], "", ""],
		["Angeli e demoni", true, ["C", ["ens", "pred", "pre"], false], ["P", ["pre>caos"], false], "fred", "cat", "Eruzione di Kikai", ["abs"], "", "Kikai"],
		["Idoli", true, ["C", ["ens", "pred", "pre"], false], ["I", ["N2", "pre"], false], "defo", "fame", "Aridificazione di 4200 anni fa", ["abs"], "", ""],
		["Leggende eroiche", true, ["I", ["abs", "pre", "ens", "war"], true], ["P", ["sp", "war>A2"], true], "fred", "zoo", "Difterite", ["A1"], "", ""],
		["Oggetto di culto", true, ["C", ["pred", "pre", "enc"], true], ["I", ["rac", "pre", "abs"], true], "defo", "inq", "Evento di Bond", ["pre"], "", ""],
		["Oracoli", true, ["C", ["enc", "pred"], true], ["P", ["war>A2", "pre>caos"], true], "fred", "cat", "Eruzione di Thera", ["pre"], "", "Thera"],
		["Federalismo", false, ["I", ["enc", "sp", "pro"], true], ["P", ["sp", "ens", "abs"], true], "fore", "zoo", "Antrace", ["A1"], "", ""],
		["Città-stato", false, ["C", ["sp", "dom", "pro"], false], ["I", ["sp", "pro", "tra", "cul>F3"], false], "cald", "fame", "Subpluviale neolitico", ["E4"], "F2", ""],
		["Redistribuzione di palazzo", false, ["C", ["dom", "pro", "ens"], true], ["P", ["A1", "war", "pre>caos"], true], "crisi", "inq", "Inquinamento delle fogne", ["F2"], "", ""],
		["Satrapia", false, ["I", ["dom", "cul>F3"], true], ["P", ["sp", "ens", "abs"], true], "cald", "zoo", "Peste bovina", ["A1"], "F2", ""],
		["Codice di leggi", false, ["I", ["abs", "exo"], false], ["P", ["pre", "con"], false], "cald", "zoo", "Pertosse", ["N3"], "", ""],
		["Tombe megalitiche", true, ["C", ["F2", "pred", "pre>dom"], false], ["P", ["abs", "pred", "war>A1"], true], "fore", "cat", "Frana di Storegga", ["pre"], "", "Storegga"],
		["Teocrazia del dio-re", true, ["C", ["pre>dom"], true], ["P", ["F2", "pre", "ens", "war>A1"], true], "crisi", "ddx", "Faraone (destra)", ["M2", "pur"], "", ""],
		["Animismo", true, ["C", ["pse", "pre>F3"], false], ["I", ["rac", "pre"], false], "fred", "folla", "Tifo addominale", ["abs"], "", ""],
	],
	[ # Epoca III
		["Amore romantico", false, ["C", ["sp", "exo"], false], ["I", ["sp", "art"], false], "crisi", "folla", "Colera", ["pre"], "", ""],
		["Corporazioni", false, ["I", ["arti", "lib", "pro", "tra>A3"], true], ["P", ["sp", "tra>M4", "war>A3"], true], "fore", "folla", "Morbillo", ["A5"], "E5", ""],
		["Regina straniera", false, ["I", ["A2", "sp", "exo"], true], ["P", ["exo", "war>A3"], true], "defo", "folla", "Tifo esantematico", ["N4"], "", ""],
		["Tassa sul focolare", false, ["I", ["exo"], true], ["P", ["sp", "war>A3"], true], "crisi", "cat", "Terremoto dello Shaanxi", ["A2"], "", "Shaanxi"],
		["Feudalesimo confuciano", false, ["C", ["ens", "rac", "war"], true], ["P", ["ens", "cul", "war>A3"], true], "crisi", "dsx", "Mazdakiti (sinistra)", ["M3", "pur"], "", ""],
		["Logica", false, ["C", ["abs", "arti", "tra"], false], ["I", ["abs", "lib", "sci"], false], "defo", "inq", "Erosione da pascolo", ["N6"], "", ""],
		["Olismo buddhista", true, ["C", ["pre", "sp", "pred"], false], ["P", ["abs", "pred", "pre", "sp"], false], "crisi", "cat", "Clatrato di Sigsbee", ["pre"], "", "Clatrato di Sigsbee"],
		["Armonia taoista", true, ["C", ["sp", "pre>pse"], false], ["P", ["war", "pred", "pre>abs"], false], "fore", "folla", "Febbre gialla", ["pre"], "", ""],
		["Carta dei diritti", false, ["C", ["sp", "arti"], false], ["I", ["sp", "con"], false], "fore", "folla", "Peste bubbonica", ["dem"], "", ""],
		["Sistema delle caste", true, ["C", ["sp", "pre", "pred", "ens"], true], ["P", ["pre", "rac", "ens"], true], "crisi", "inq", "Salinizzazione del suolo", ["pre"], "", ""],
		["Moneta metallica", false, ["I", ["abs", "arti", "tra>M4"], false], ["P", ["sp", "pro", "tra>A4"], false], "defo", "zoo", "Vaiolo", ["A2"], "N3", ""],
		["Democrazia", false, ["I", ["abs", "sci", "ele"], true], ["P", ["sp", "pred"], true], "fore", "zoo", "Vaiolo bovino", ["N5"], "", ""],
		["Missionari cristiani", true, ["C", ["pre", "sp", "pred"], true], ["P", ["pred", "pre"], true], "cald", "zoo", "Tubercolosi bovina", ["pre"], "N3", ""],
		["Monasteri", true, ["C", ["pred", "pre>pse"], false], ["P", ["sp", "pred", "pre>abs"], false], "fred", "fame", "Polveri acide del 535", ["N4"], "", ""],
		["Astrologia", true, ["C", ["A2", "lib", "abs"], false], ["I", ["N3", "pre"], false], "defo", "fame", "Siccità", ["pre"], "N2", ""],
		["Servitù della gleba", false, ["C", ["exo", "ens", "cul>F3"], true], ["P", ["ens", "war>caos"], true], "crisi", "cat", "Eruzione dell'Aniakchak", ["F3"], "", "Aniakchak"],
		["Jihad", true, ["C", ["pre", "rac", "ens"], false], ["P", ["A1", "pre", "war"], false], "crisi", "ddx", "Califfato (destra)", ["M3", "pur"], "", ""],
		["Profeti zoroastriani", true, ["C", ["rac", "pred", "pre>pse"], false], ["P", ["war", "pre>caos"], false], "crisi", "zoo", "Encefalite", ["pre"], "", ""],
		["Martirio", true, ["C", ["rac", "pre", "war"], false], ["P", ["war", "pre>caos"], false], "crisi", "inq", "Migrazioni dei popoli", ["pre"], "", ""],
		["Università", false, ["I", ["arti", "sci", "lib>abs"], true], ["P", ["arti", "lib", "abs"], true], "fred", "fame", "Piccola era glaciale", ["N6"], "", ""],
		["Banche", false, ["I", ["sp", "tra>N6"], false], ["P", ["tra", "lib", "abs"], false], "cald", "folla", "Ebola", ["E6"], "N3", ""],
	],
	[ # Epoca IV
		["Re vudù", true, ["C", ["pre", "rac", "war"], true], ["P", ["ens", "pred>caos"], true], "fore", "ddx", "Bois Caïman (destra)", ["pre", "pur"], "", ""],
		["Nazioni Unite", false, ["C", ["abs", "exo>F8"], true], ["P", ["I4", "con", "exo"], false], "crisi", "zoo", "HIV", ["dem"], "", ""],
		["Conservatori sociali", true, ["C", ["war", "rac", "pre>pse"], true], ["P", ["pred", "rac", "cw"], true], "crisi", "ddx", "Porfiriato (destra)", ["M6", "pur"], "", ""],
		["Telepredicatori", true, ["C", ["sp", "war", "pre>pred"], true], ["P", ["pre", "rac"], true], "crisi", "ddx", "Hezbollah (destra)", ["pre", "pur"], "N4", ""],
		["Opere di carità", true, ["C", ["sp", "pre>I8"], false], ["I", ["pred", "exo"], false], "defo", "cat", "Eruzione del Krakatoa", ["dem"], "", "Krakatoa"],
		["Ambientalisti", false, ["C", ["cw", "pre>dem"], true], ["P", ["pred", "exo", "abs"], false], "fore", "folla", "Malaria falciparum", ["dem"], "", ""],
		["Sindacati", false, ["C", ["war", "exo"], false], ["P", ["exo", "rac", "war"], true], "crisi", "dsx", "Sindacalisti (sinistra)", ["A8", "pur"], "", ""],
		["La stampa", false, ["C", ["sp", "cw", "abs"], false], ["I", ["N6", "art", "tra"], false], "defo", "fame", "Erosione del suolo", ["N6"], "N4", ""],
		["Ceto medio", false, ["I", ["sp", "sci"], false], ["P", ["arti", "lib"], false], "crisi", "inq", "Eutrofizzazione", ["dem"], "F4", ""],
		["Populisti", false, ["C", ["sp", "exo", "ele"], true], ["P", ["sp", "war>A8"], true], "crisi", "dsx", "Maoisti (sinistra)", ["M6", "pur"], "", ""],
		["Ospedali", false, ["I", ["I8", "sp", "sci"], false], ["P", ["I8", "abs"], false], "cald", "inq", "Liquami", ["I8"], "", ""],
		["Mercantilisti", false, ["I", ["A4", "sp", "abs"], true], ["P", ["cw", "ens>A8"], false], "crisi", "zoo", "Influenza suina", ["A8"], "A2", ""],
		["Comunisti", false, ["C", ["cw", "ele", "pre>pse"], false], ["P", ["cw", "ens>A8"], true], "crisi", "dsx", "Socialisti (sinistra)", ["N6", "pur"], "", ""],
		["Esercito permanente", false, ["C", ["sp", "rac", "war>A5"], true], ["P", ["lib", "rac", "war>M6"], true], "crisi", "ddx", "Imperialisti (destra)", ["M6", "pur"], "", ""],
		["Lobby politiche", false, ["C", ["rac", "exo", "war>A8"], false], ["P", ["pre>exo", "ele>E6"], true], "crisi", "cat", "Eruzione del Tambora", ["dem"], "", "Tambora"],
		["Borsa valori", false, ["C", ["abs", "tra>E8"], false], ["I", ["tra", "N6"], false], "defo", "fame", "Dust Bowl", ["A8"], "N3", ""],
		["Corte suprema", false, ["I", ["abs", "con"], false], ["P", ["con"], false], "cald", "inq", "Riscaldamento globale", ["dem"], "", ""],
		["Pubblicitari", false, ["I", ["abs", "N6"], false], ["P", ["abs", "sp", "cw"], false], "fore", "fame", "Monsoni di El Niño", ["dem"], "N4", ""],
		["Liberazione della donna", false, ["C", ["sp", "arti", "ele"], true], ["I", ["arti", "con", "abs"], false], "fore", "inq", "Polveri sottili", ["dem"], "", ""],
		["Movimenti per i diritti civili", false, ["C", ["sp", "con", "ele"], true], ["I", ["sp", "exo", "abs"], true], "crisi", "zoo", "Influenza aviaria", ["dem"], "", ""],
		["Tabloid", true, ["C", ["war", "pre>pse"], false], ["I", ["rac", "war>F6"], false], "crisi", "cat", "Terremoto di Valdivia", ["dem"], "N4", "Valdivia"],
		["Immigrati", false, ["C", ["sp", "art", "pse"], false], ["I", ["sp", "arti", "sci"], false], "crisi", "fame", "Pogrom", ["dem"], "", ""],
	],
]
# immagini delle carte sfida (ritagli 520x340): ch{epoca}_{indice}
const COMETE := ["Cometa I", "Cometa II", "Cometa III", "Cometa IV"]
const COMETA_PUNTI := ["mist", "urb", "div"]
const COMETA_SPIEGA := ["Misticismo: un gettone per ogni avversario con meno misticismo (punteggio culturale).",
	"Urbanizzazione: un gettone per ogni avversario con meno città (punteggio politico).",
	"Diversità: un gettone per ogni avversario con meno diversità (punteggio industriale).",
	"La partita finisce subito: punteggio finale."]

# idee del mercato per epoca e disciplina: [nome, eureka, immagine]
const IDEE := [
	{"C": [["Rete da pesca", ["A1"], "idC1_00"], ["Veneri paleolitiche", ["pre"], "idC1_01"], ["Pittura corporale", ["pre"], "idC1_02"], ["Totem", ["pre"], "idC1_03"],
		["Gioielli", ["pre"], "idC1_04"], ["Cesteria", ["F2"], "idC1_05"], ["Spago", ["E4"], "idC1_06"], ["Intaglio del legno", ["enc"], "idC1_07"],
		["Abiti cuciti", ["enc"], "idC1_08"], ["Addomesticamento del cane", ["F2"], "idC1_09"], ["Pittura rupestre", ["pre"], "idC1_10"]],
	 "I": [["Macina", ["enc"], "idI1_00"], ["Agricoltura col fuoco", ["F2"], "idI1_01"], ["Piroga scavata", ["A1"], "idI1_02"], ["Battitori di tapa", ["N2"], "idI1_03"],
		["Coltello", ["enc"], "idI1_04"], ["Colla", ["F2"], "idI1_05"], ["Amigdala", ["enc"], "idI1_06"], ["Fuoco con la selce", ["E4"], "idI1_07"],
		["Zattera", ["A1"], "idI1_08"], ["Lampada", ["pre"], "idI1_09"], ["Percussore", ["enc"], "idI1_10"]],
	 "P": [["Yurta", ["enc"], "idP1_00"], ["Capanna d'ossa", ["enc"], "idP1_01"], ["Sbarramenti da pesca", ["E4"], "idP1_02"], ["Immanicatura", ["enc"], "idP1_03"],
		["Barca di pelle", ["A1"], "idP1_04"], ["Propulsore", ["enc"], "idP1_05"], ["Dispensa nel permafrost", ["E4"], "idP1_06"], ["Forno a fossa", ["M2"], "idP1_07"],
		["Intaglio dell'osso", ["N2"], "idP1_08"], ["Bastoncini di conta", ["N2"], "idP1_09"], ["Allucinogeni", ["pre"], "idP1_10"]]},
	{"C": [["Mummificazione", ["pre"], "idC2_00"], ["Tempio", ["pre"], "idC2_01"], ["Agricoltura itinerante", ["F3"], "idC2_02"], ["Pollame", ["F2"], "idC2_03"],
		["Fornaci per ceramica", ["M2"], "idC2_04"], ["Porcaro", ["F2"], "idC2_05"], ["Panificazione", ["abs"], "idC2_06"], ["Pastorizia caprina", ["F2"], "idC2_07"],
		["Tornio da vasaio", ["F2"], "idC2_08"], ["Fumo", ["pre"], "idC2_09"], ["Giochi da tavolo", ["inv"], "idC2_10"]],
	 "I": [["Fornace a drago", ["M3"], "idX2_00"], ["Telaio", ["abs"], "idX2_01"], ["Tiro con l'arco", ["M2"], "idX2_02"], ["Aratro", ["E5"], "idX2_03"],
		["Vela e timone", ["A3"], "idX2_04"], ["Veicoli a ruote", ["E5"], "idX2_05"], ["Forgia", ["M2"], "idX2_06"], ["Gettoni di conto", ["N3"], "idX2_07"],
		["Acrofonia", ["N3"], "idX2_08"], ["Nixtamalizzazione", ["F2"], "idX2_09"]],
	 "P": [["Bilanciere", ["A3"], "idP2_00"], ["Drakkar", ["A3"], "idP2_01"], ["Irrigazione", ["E4"], "idP2_02"], ["Granai intonacati", ["abs"], "idP2_03"],
		["Acquedotti", ["I4"], "idP2_04"], ["Mattoni crudi", ["abs"], "idP2_05"], ["Scrittura sillabica", ["N3"], "idP2_06"], ["Geroglifici", ["abs"], "idP2_07"],
		["Idromele", ["F2"], "idP2_08"]]},
	{"C": [["Cartografia", ["A3"], "idC3_00"], ["Chirurgia", ["I4"], "idC3_01"], ["Geometria", ["inv"], "idC3_02"], ["Concimazione", ["F4"], "idC3_03"],
		["Collare da tiro", ["E5"], "idC3_04"], ["Navigazione astronomica", ["A3"], "idC3_05"], ["Agricoltura a terrazze", ["F4"], "idC3_06"], ["Rotoli di pergamena", ["N3"], "idC3_07"],
		["Fieno", ["E5"], "idC3_08"]],
	 "I": [["Soffiatura del vetro", ["E5"], "idI3_00"], ["Saldatura", ["E5"], "idI3_01"], ["Energia eolica", ["E5"], "idI3_02"], ["Fognature", ["I8"], "idI3_03"],
		["Raffinerie d'acciaio", ["M4"], "idI3_04"], ["Bassofuoco", ["M4"], "idI3_05"], ["Altoforno", ["M4"], "idI3_06"], ["Vomere di ferro", ["M4"], "idI3_07"],
		["Leve e carrucole", ["inv"], "idI3_08"]],
	 "P": [["Strade a pedaggio", ["A2"], "idP3_00"], ["Mercenari", ["M3"], "idP3_01"], ["Falange oplitica", ["M3"], "idP3_02"], ["Trireme", ["A2"], "idP3_03"],
		["La Strada Reale", ["E5"], "idP3_04"], ["Sella e staffe", ["E5"], "idP3_05"], ["Dharma", ["pre"], "idP3_06"], ["Parlamento", ["dem"], "idP3_07"],
		["Armi da fuoco", ["M4"], "idP3_08"]]},
	{"C": [["Supermercati", ["F8"], "idC4_00"], ["Software", ["N6"], "idC4_01"], ["World Wide Web", ["N6"], "idC4_02"], ["Fertilizzanti azotati", ["F8"], "idC4_03"],
		["Colture bioingegnerizzate", ["F8"], "idC4_04"], ["Intrattenimento", ["dem"], "idC4_05"], ["Industria musicale", ["dem"], "idC4_06"], ["Cartello sportivo", ["dem"], "idC4_07"],
		["Moda", ["dem"], "idC4_08"]],
	 "I": [["Industria aerea", ["A8"], "idI2_00"], ["Parti intercambiabili", ["inv"], "idI2_01"], ["Automobile", ["E7"], "idI2_02"], ["Vulcanizzazione", ["inv"], "idI2_03"],
		["Macchina analitica", ["inv"], "idI2_04"], ["Circuiti integrati", ["N6"], "idI2_05"], ["Fusione dell'alluminio", ["M6"], "idI2_06"], ["Macchina a vapore", ["E6"], "idI2_07"],
		["Fast food", ["dem"], "idI2_08"], ["Keiretsu", ["dem"], "idI2_09"]],
	 "P": [["Radiotelevisione", ["dem"], "idP4_00"], ["Compagnie petrolifere", ["E7"], "idP4_01"], ["Industria aerospaziale", ["A8"], "idP4_02"], ["Compagnie elettriche", ["E7"], "idP4_03"],
		["Vaccinazioni", ["I6"], "idP4_04"], ["Polizia", ["dem"], "idP4_05"], ["Diritti naturali", ["abs"], "idP4_06"], ["Contraccettivi", ["dem"], "idP4_07"],
		["Brevetti", ["inv"], "idP4_08"], ["Giurie", ["abs"], "idP4_09"]]},
]
const EPOCA_NOME := ["I", "II", "III", "IV"]
# numero di carte sfida per epoca (gioco base)
const N_SFIDE := {2: [2, 2, 2, 2], 3: [3, 3, 3, 3], 4: [4, 3, 3, 3]}
# placca della specie (uguale per tutte le specie): due righe per disciplina
const PLACCA := {"C": [["sp", "art", "dom*5"], ["spe", "inv", "lib", "ele"]],
	"P": [["sp", "war", "cul*6"], ["spe", "inv", "lib", "ele"]],
	"I": [["sp", "lux", "pro"], ["spe", "inv", "lib", "ele"]]}
# classi di risorsa
const MARRONI := ["guerra", "lavoro"]
const BIANCHE := ["bianco"]
const NERE := ["lusso", "metallo", "petrolio", "uranio"]
# risorse bianche che sono biocarburanti (icona della lampada); le altre sono orticoltura
const BIOCARBURANTI := ["Jojoba", "Colza", "Cera d'api", "Foca", "Balena", "Cocco", "Arachide"]
