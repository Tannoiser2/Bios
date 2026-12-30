class_name GenDati
extends RefCounted
## Dati delle carte di Bios: Genesis (seconda edizione), trascritti dalle carte originali.
## Colori: R rosso (metabolismo), Y giallo (specificità), G verde (entropia), B blu (ereditarietà).
## Abilità: rq Regina Rossa, hgt trasferimento genico orizzontale, o2 scudo all'ossigeno, cal scudo al calore,
## dna, nuc nucleo (camaleonte), fis fissione, sex sesso, spo spora, imm immunologia, inq inquinatore,
## uv scudo UV, can scudo al cancro, sic scudo alla siccità.

const COLORI := ["R", "Y", "G", "B"]
const NOME_COLORE := {"R": "Rosso", "Y": "Giallo", "G": "Verde", "B": "Blu"}
const PROPRIETA := {"R": "Metabolismo", "Y": "Specificità", "G": "Entropia", "B": "Ereditarietà"}
const BIONTE := {"R": "amminoacidi", "Y": "lipidi", "G": "pigmenti", "B": "acidi nucleici"}
const CATALIZZATORE := {"R": "peptidi", "Y": "micelle lipidiche", "G": "tioesteri", "B": "nucleotidi"}
const RIGHE := ["Cosmo", "Oceano", "Costa", "Continente"]
const ABIL_NOME := {"rq": "Regina Rossa", "hgt": "HGT", "o2": "scudo all'ossigeno", "cal": "scudo al calore", "dna": "DNA",
	"nuc": "nucleo", "fis": "fissione", "sex": "sesso", "spo": "spora", "imm": "immunologia", "inq": "inquinatore",
	"uv": "scudo UV", "can": "scudo al cancro", "sic": "scudo alla siccità"}

## Eventi 37-60: era, nome, terre attive [cosmo, oceano, costa, continente], ordine dei colori, icone, scossa (aftershock).
## Icone: cielo (+cielo), terra (+terra), flagello (smite), X (estremofili), O2, uvN, cancro, siccita, caldo, freddo,
## scudo_cometa (Theia), ozono (strato d'ozono), mondo_acqua (Tropical Waterworld), buco_ozono (cometa 51).
const EVENTI := {
	37: {"era": 0, "n": "Paleo-oceano di Marte", "t": [1, 1, 0, 0], "o": ["R", "Y", "B"], "i": ["cielo", "cielo", "freddo"]},
	38: {"era": 0, "n": "Accrezione meteoritica", "t": [1, 1, 0, 0], "o": ["G", "R", "Y"], "i": ["flagello", "cielo", "cielo", "caldo"]},
	39: {"era": 0, "n": "Acqua portata dai bolidi", "t": [0, 1, 0, 0], "o": ["Y", "R", "G"], "i": ["cielo", "cielo", "X", "freddo"]},
	40: {"era": 0, "n": "Acqua portata dai bolidi", "t": [0, 1, 0, 0], "o": ["B", "G", "R"], "i": ["cielo", "cielo", "X", "freddo"]},
	41: {"era": 0, "n": "Theia, il grande impatto", "scossa": true, "i": ["scudo_cometa", "flagello", "flagello", "flagello", "X", "X"]},
	42: {"era": 0, "n": "Giovane Sole T Tauri", "t": [0, 1, 0, 0], "o": ["R", "G", "Y"], "i": ["flagello", "cielo", "X", "uv0", "caldo"]},
	43: {"era": 1, "n": "Intenso bombardamento tardivo", "scossa": true, "i": ["X", "X", "uv1", "caldo"]},
	44: {"era": 1, "n": "Nebbia di idrocarburi", "t": [0, 1, 0, 1], "o": ["Y", "B", "R"], "i": ["cielo", "X", "uv2", "freddo"]},
	45: {"era": 1, "n": "Supercontinente Ur", "t": [0, 1, 1, 1], "o": ["G", "Y", "B"], "i": ["terra", "terra", "uv3"]},
	46: {"era": 1, "n": "Frammentazione di Vaalbara", "t": [1, 0, 1, 0], "o": ["G", "B", "R"], "i": ["terra", "cielo", "uv4", "freddo"]},
	47: {"era": 1, "n": "Terra a palla di neve uroniana", "t": [1, 0, 0, 1], "o": ["Y", "R", "G"], "i": ["terra", "terra", "O2", "freddo"]},
	48: {"era": 1, "n": "Mondo d'acqua tropicale", "t": [0, 1, 1, 0], "o": ["B", "G", "Y"], "i": ["mondo_acqua"]},
	49: {"era": 1, "n": "Il cannone dei clatrati", "t": [0, 1, 1, 1], "o": ["R", "B", "G"], "i": ["flagello", "terra", "O2", "caldo"]},
	50: {"era": 2, "n": "Terra a palla di neve criogeniana", "t": [0, 0, 0, 0], "o": ["G", "Y", "B"], "i": ["siccita", "O2", "O2", "freddo"]},
	51: {"era": 2, "n": "Cometa impattante", "scossa": true, "i": ["buco_ozono", "flagello", "cancro", "X", "X", "uv3", "caldo"]},
	52: {"era": 2, "n": "Frammentazione della Pangea", "t": [0, 1, 0, 1], "o": ["B", "R", "G"], "i": ["terra", "cielo", "uv4", "freddo"]},
	53: {"era": 2, "n": "Rovesciamento oceanico", "t": [0, 1, 1, 0], "o": ["R", "G", "B"], "i": ["flagello", "siccita", "uv1", "cancro", "terra"]},
	54: {"era": 2, "n": "Carestia di azoto", "t": [0, 1, 1, 0], "o": ["G", "B", "Y"], "i": ["flagello", "flagello", "flagello", "X", "O2"]},
	55: {"era": 2, "n": "Superbrillamento T Tauri", "t": [1, 1, 1, 0], "o": ["Y", "R", "G"], "i": ["flagello", "X", "X", "cancro", "uv2"]},
	56: {"era": 2, "n": "Basalti del Mackenzie", "t": [0, 1, 0, 1], "o": ["B", "Y", "R"], "i": ["flagello", "terra", "X", "uv3", "caldo", "caldo"]},
	57: {"era": 2, "n": "Oscillazione orbitale", "t": [1, 0, 0, 1], "o": ["R", "G", "Y"], "i": ["flagello", "X", "cancro", "uv3", "freddo"]},
	58: {"era": 2, "n": "Gli oceani arrugginiscono", "scossa": true, "i": ["siccita", "cielo", "O2", "O2"]},
	59: {"era": 2, "n": "Lo strato d'ozono di Gaia", "t": [1, 1, 1, 1], "o": ["Y", "B", "R"], "i": ["O2", "ozono"]},
	60: {"era": 2, "n": "La vendetta di Medea", "t": [0, 1, 1, 1], "o": ["B", "Y", "G"], "i": ["flagello", "siccita", "cancro", "O2", "caldo"]},
}
const ERA_NOME := ["Adeano", "Archeano", "Proterozoico"]

## Rifugi (lato placca) e batteri (retro). riga: 0 cosmo, 1 oceano, 2 costa, 3 continente. col: colore della placca
## (rilancio e colore dei catalizzatori del batterio). vita: facce di vita con clima caldo e freddo.
## slot: caselle degli enzimi da sinistra, ognuna [faccia, "M" morte della manna / "E" morte degli enzimi] o [] vuota.
## manna: cubetti disorganizzati all'arrivo. ger: gerarchia dei colori (pareggi). res: resistente al flagello.
const RIFUGI := [
	{"n": "Nubi temporalesche di tolina", "b": "Stampo di fullereni", "riga": 3, "col": "B", "caldo": [1, 2], "freddo": [1, 2], "slot": [[4, "M"], [], [6, "M"], [6, "E"]], "manna": ["Y", "Y", "G", "G"], "ger": ["Y", "G", "B", "R"]},
	{"n": "Oceano irradiato di UV", "b": "Stampo di TNA", "riga": 2, "col": "B", "caldo": [1, 2, 3, 4], "freddo": [1, 2], "slot": [[4, "M"], [], [5, "M"], [5, "E"], [6, "M"], [6, "E"]], "manna": ["G", "B", "B"], "ger": ["G", "B", "Y", "R"]},
	{"n": "Stagno caldo", "b": "Riduzione del ferro", "riga": 3, "col": "G", "caldo": [1, 2, 3, 4], "freddo": [1, 2], "slot": [[4, "M"], [], [5, "M"], [], [6, "M"], [6, "E"]], "manna": ["B", "G", "R"], "ger": ["B", "G", "R", "Y"]},
	{"n": "Spiaggia radioattiva", "b": "Glicolisi metallica", "riga": 2, "col": "Y", "caldo": [1, 2, 3], "freddo": [1], "slot": [[5, "M"], [5, "E"], [6, "M"], [6, "E"]], "manna": ["G", "G", "Y", "Y"], "ger": ["G", "Y", "B", "R"]},
	{"n": "Zinco geotermico", "b": "Stampo di PNA", "riga": 3, "col": "B", "caldo": [1, 2, 3], "freddo": [1, 2], "slot": [[3, "M"], [4, "M"], [], [5, "M"], [], [6, "M"], [6, "E"]], "manna": ["R", "B", "G", "B"], "ger": ["R", "B", "G", "Y"]},
	{"n": "Salamoia eutettica", "b": "Termosintesi", "riga": 3, "col": "Y", "caldo": [1, 2, 3], "freddo": [1, 2], "slot": [[4, "M"], [], [5, "M"], [], [6, "M"]], "manna": ["B", "R", "Y", "R"], "ger": ["B", "R", "Y", "G"]},
	{"n": "Paleo-oceano di Marte", "b": "Biosintesi degli zuccheri", "riga": 0, "col": "R", "caldo": [1, 2, 3, 4], "freddo": [1, 2], "slot": [[4, "M"], [5, "M"], [], [5, "E"], [6, "M"], [6, "E"]], "manna": ["B", "G", "Y", "R"], "ger": ["B", "G", "Y", "R"]},
	{"n": "Vulcano a idrogeno", "b": "Condensazione dei tioesteri", "riga": 3, "col": "R", "caldo": [1, 2, 3, 4], "freddo": [1, 2], "slot": [[2, "M"], [3, "M"], [4, "M"], [5, "M"], [5, "E"], [6, "M"], [6, "E"]], "manna": ["G", "R", "B", "R"], "ger": ["G", "R", "B", "Y"]},
	{"n": "Fumarola di ruggine verde", "b": "Idrolisi amiloide", "riga": 1, "col": "Y", "caldo": [1, 2, 3], "freddo": [1, 2], "slot": [[4, "M"], [5, "M"], [6, "M"], [], [], [6, "E"]], "manna": ["G", "B", "Y"], "ger": ["G", "B", "Y", "R"]},
	{"n": "Laguna di zeoliti", "b": "Condensazione coenzima-peptide", "riga": 2, "col": "R", "caldo": [1, 2, 3], "freddo": [1, 2], "slot": [[3, "M"], [4, "M"], [], [5, "M"], [], [6, "M"], [6, "E"]], "manna": ["Y", "Y", "R", "R"], "ger": ["Y", "R", "B", "G"]},
	{"n": "Sorgente alcalina", "b": "Riduzione della pirite", "riga": 2, "col": "G", "caldo": [1, 2], "freddo": [1, 2], "slot": [[4, "M"], [5, "M"], [], [6, "M"], [], [6, "E"]], "manna": ["B", "G", "R", "G"], "ger": ["B", "G", "R", "Y"]},
	{"n": "Cumulo di argilla", "b": "Mondo lipidico GNA", "riga": 1, "col": "B", "caldo": [1, 2, 3], "freddo": [1, 2], "slot": [[4, "M"], [], [5, "M"], [], [6, "M"], [6, "E"]], "manna": ["R", "Y", "B", "B"], "ger": ["R", "Y", "B", "G"]},
	{"n": "Sorgente idrotermale", "b": "Riduzione dell'acetil-CoA", "riga": 1, "col": "G", "caldo": [1], "freddo": [1], "slot": [[6, "M"], [6, "E"]], "manna": ["Y", "R", "B", "G", "G"], "ger": ["Y", "R", "B", "G"], "res": true},
	{"n": "Zattera di pomice", "b": "Fosforilazione chemiosmotica", "riga": 2, "col": "Y", "caldo": [1, 2], "freddo": [1], "slot": [[5, "M"], [6, "M"], [6, "E"]], "manna": ["R", "G", "Y", "Y"], "ger": ["R", "G", "Y", "B"]},
	{"n": "Polvere interplanetaria", "b": "Fotocarbossilazione", "riga": 0, "col": "G", "caldo": [1, 2, 3], "freddo": [1, 2, 3, 4], "slot": [[3, "M"], [4, "M"], [4, "E"], [5, "M"], [5, "E"], [6, "M"], [6, "E"]], "manna": ["Y", "Y", "G"], "ger": ["Y", "G", "B", "R"], "res": true},
	{"n": "Biosfera calda profonda", "b": "Condensazione estremofila", "riga": 0, "col": "R", "caldo": [1, 2], "freddo": [1, 2], "slot": [[5, "M"], [], [], [], [6, "M"], [6, "E"]], "manna": ["G", "B", "R", "R"], "ger": ["G", "B", "R", "Y"], "res": true, "profonda": true},
]

## Mutazioni: lato non promosso (a) e promosso (b). col: colore della carta, piu: colore del cubetto aggiunto dalla promozione.
const MUTAZIONI := [
	{"a": "Riboswitch", "col": "B", "piu": "R", "aa": ["rq", "hgt"], "b": "Geni Hox", "ab": ["dna", "rq", "nuc", "sex"]},
	{"a": "RNA ribosomiale", "col": "R", "piu": "Y", "aa": ["rq", "o2", "spo"], "b": "Citoscheletro di cellulosa", "ab": ["inq", "o2", "dna", "rq", "sex"]},
	{"a": "mRNA", "col": "B", "piu": "G", "aa": ["rq", "sex"], "b": "Fecondazione", "ab": ["inq", "dna", "nuc", "hgt", "sex", "spo"]},
	{"a": "Quorum sensing", "col": "Y", "piu": "G", "aa": ["rq", "fis", "hgt"], "b": "Canale alimentare", "ab": ["dna", "rq", "sex", "spo"]},
	{"a": "Mitocondri", "col": "Y", "piu": "B", "aa": ["o2", "rq", "fis"], "b": "ATP sintasi", "ab": ["inq", "imm", "dna", "rq", "nuc"]},
	{"a": "Ciclo inverso dell'acido citrico", "col": "Y", "piu": "G", "aa": ["cal", "fis"], "b": "Respirazione dell'ossigeno", "ab": ["o2", "o2", "dna", "rq", "spo"]},
	{"a": "Endospora", "col": "R", "piu": "Y", "aa": ["o2", "spo"], "b": "Feromoni cAMP", "ab": ["o2", "dna", "rq", "spo"]},
	{"a": "tRNA", "col": "B", "piu": "G", "aa": ["inq", "hgt"], "b": "DNA polimerasi", "ab": ["inq", "imm", "dna", "nuc", "sex"]},
	{"a": "tmRNA", "col": "B", "piu": "Y", "aa": ["inq", "cal", "rq", "hgt"], "b": "Elicasi", "ab": ["cal", "dna", "rq", "nuc", "hgt"]},
	{"a": "Enzimi digestivi", "col": "G", "piu": "R", "aa": ["rq", "hgt", "spo"], "b": "Lisosoma digestore", "ab": ["dna", "rq", "spo"]},
	{"a": "Nitrogenasi", "col": "Y", "piu": "G", "aa": ["o2", "rq", "hgt"], "b": "Citoscheletro", "ab": ["inq", "o2", "dna", "rq"]},
	{"a": "RNA polimerasi", "col": "R", "piu": "B", "aa": ["rq", "hgt"], "b": "Rete nervosa", "ab": ["dna", "rq", "nuc", "sex"]},
	{"a": "Citocromi", "col": "Y", "piu": "R", "aa": ["cal", "fis", "hgt"], "b": "Fagocitosi", "ab": ["cal", "dna", "rq", "spo"]},
	{"a": "Respirazione chemiosmotica", "col": "G", "piu": "Y", "aa": ["rq"], "b": "Ife", "ab": ["o2", "dna", "rq", "hgt", "spo"]},
	{"a": "Superossido dismutasi", "col": "R", "piu": "Y", "aa": ["o2", "o2", "rq"], "b": "Reticolo endoplasmatico", "ab": ["o2", "dna", "rq", "spo"]},
	{"a": "Batteriorodopsina", "col": "G", "piu": "R", "aa": ["inq", "hgt", "spo"], "b": "Macchia oculare di rodopsina", "ab": ["inq", "dna", "rq", "sex", "spo"]},
	{"a": "Proteine chaperone", "col": "R", "piu": "B", "aa": ["cal", "cal"], "b": "Mattoncini di actina e tubulina", "ab": ["cal", "dna", "rq", "nuc", "sex"]},
	{"a": "Simbionte cloroplasto", "col": "G", "piu": "Y", "aa": ["inq", "o2"], "b": "Corrente citoplasmatica", "ab": ["inq", "o2", "dna", "sex"]},
	{"a": "Ciclo di Calvin", "col": "G", "piu": "R", "aa": ["o2", "rq", "spo"], "b": "Stromatoliti", "ab": ["inq", "o2", "dna", "rq", "spo"]},
	{"a": "Ribozima a RNA", "col": "B", "piu": "R", "aa": ["cal", "hgt"], "b": "Homeobox", "ab": ["cal", "dna", "rq", "nuc", "hgt"]},
]

## Parassiti: per colore del giocatore, due lati con i due colori dei cubetti malati che possono rubare.
const PARASSITI := {
	"B": [{"n": "Virus", "c": ["R", "Y"]}, {"n": "Viroide", "c": ["R", "G"]}],
	"G": [{"n": "Cianobatteri", "c": ["B", "R"], "inq": true}, {"n": "Salmonella", "c": ["B", "Y"], "inq": true}],
	"Y": [{"n": "Proteobatteri", "c": ["G", "R"]}, {"n": "Malaria", "c": ["G", "B"]}],
	"R": [{"n": "Proteina X", "c": ["Y", "B"]}, {"n": "Prione", "c": ["Y", "G"]}],
}

## Macroorganismi: lato marino (m) e terrestre (t). sis: cromosomi di sistema stampati [R, Y, G, B].
## endo: cerchi degli endosimbionti per colore con le abilità. org: organi [colore, nome, abilità].
const MACRO := [
	{"m": {"n": "Chetognati", "k": "chetognati", "sis": [2, 1, 2, 1], "endo": {"R": ["uv"], "Y": ["can"], "G": [], "B": ["can"]},
		"org": [["R", "Cervello", ["o2"]], ["Y", "Cuore e sangue", ["o2"]], ["Y", "Polmoni a libro", []], ["G", "Chele", []]]},
	 "t": {"n": "Euripteridi", "k": "euripteridi", "sis": [3, 3, 3, 1], "endo": {"R": ["imm"], "Y": ["can"], "G": [], "B": ["rq", "can"]},
		"org": [["Y", "Emociti", ["imm"]], ["G", "Stomaco succhiatore", ["rq"]], ["B", "Sacche delle uova", ["sic"]], ["B", "Volo con la seta", []]]}},
	{"m": {"n": "Alghe", "k": "alghe", "sis": [0, 0, 3, 1], "endo": {"R": ["uv"], "Y": ["can"], "G": [], "B": ["rq", "imm"]},
		"org": [["G", "Foglie filloidi", ["rq", "cal"]], ["B", "Sporofito", ["cal", "uv"]], ["B", "Spora", ["uv"]]]},
	 "t": {"n": "Muschi", "k": "muschi", "sis": [0, 0, 4, 3], "endo": {"R": ["uv", "rq"], "Y": ["can"], "G": [], "B": ["rq", "imm"]},
		"org": [["Y", "Radici vascolari", ["rq"]], ["Y", "Stomi protetti", ["rq", "sic"]], ["B", "Polline", ["sic", "cal"]]]}},
	{"m": {"n": "Dickinsonia", "k": "dickinsonia", "sis": [0, 1, 2, 3], "endo": {"R": ["uv"], "Y": ["can"], "G": [], "B": ["can", "o2"]},
		"org": [["G", "Rizomorfo", ["uv"]], ["G", "Ife", ["uv", "cal"]], ["B", "Spora", ["cal"]]]},
	 "t": {"n": "Funghi", "k": "funghi", "sis": [0, 1, 4, 4], "endo": {"R": ["imm"], "Y": ["can"], "G": ["sic", "cal"], "B": ["imm", "can"]},
		"org": [["Y", "Pareti di chitina", ["rq", "cal"]], ["Y", "Pori protetti", ["cal", "sic"]], ["B", "Espulsione delle spore", ["sic"]]]}},
	{"m": {"n": "Brachiopodi", "k": "brachiopodi", "sis": [1, 2, 1, 1], "endo": {"R": ["uv"], "Y": ["can"], "G": [], "B": ["can"]},
		"org": [["R", "Cervello", []], ["Y", "Polmone pallido", []], ["Y", "Cuore e sangue", ["o2"]], ["G", "Conchiglia e radula", ["o2", "uv"]], ["G", "Pancreas", ["uv", "rq"]], ["B", "Dardi d'amore e perle", ["rq"]]]},
	 "t": {"n": "Lumache", "k": "lumache", "sis": [2, 4, 3, 2], "endo": {"R": ["uv"], "Y": ["can"], "G": ["hgt"], "B": ["imm"]},
		"org": [["Y", "Idroscheletro", ["cal", "sic"]], ["G", "Conchiglia a botola", ["sic", "uv"]], ["G", "Stomaco", ["uv", "rq"]], ["B", "Parto vivo", ["rq"]]]}},
	{"m": {"n": "Opabinia", "k": "opabinia", "sis": [2, 2, 2, 1], "endo": {"R": ["uv"], "Y": ["can"], "G": [], "B": ["o2", "can"]},
		"org": [["R", "Cervello", ["rq"]], ["G", "Nefridi", ["rq", "uv"]], ["B", "Uova con guscio", ["uv"]]]},
	 "t": {"n": "Onicofori", "k": "onicofori", "sis": [3, 2, 3, 2], "endo": {"R": ["uv"], "Y": ["can"], "G": [], "B": ["imm", "can"]},
		"org": [["Y", "Spiracoli protetti", ["sic"]], ["Y", "Idroscheletro", ["sic", "rq"]], ["B", "Parto vivo", ["rq"]]]}},
	{"m": {"n": "Stelle marine", "k": "stelle", "sis": [2, 2, 1, 2], "endo": {"R": ["uv"], "Y": ["can"], "G": [], "B": ["imm", "can"]},
		"org": [["R", "Cervello", []], ["R", "Occhi", ["o2"]], ["Y", "Cuore e sangue", ["o2", "rq"]], ["G", "Rene", ["rq"]], ["G", "Mascelle", []], ["G", "Ano", []]]},
	 "t": {"n": "Anfibi", "k": "anfibi", "sis": [4, 3, 4, 2], "endo": {"R": [], "Y": ["can"], "G": [], "B": ["rq", "imm", "can"]},
		"org": [["Y", "Cuore diviso", ["can"]], ["Y", "Midollo osseo", ["can", "rq"]], ["G", "Pancreas e cistifellea", ["rq", "sic"]], ["B", "Uova con guscio", ["sic", "uv"]], ["G", "Fegato", []]]}},
	{"m": {"n": "Platelminti", "k": "platelminti", "sis": [2, 1, 1, 1], "endo": {"R": ["uv"], "Y": ["can"], "G": [], "B": ["o2", "can"]},
		"org": [["Y", "Cuore", []], ["Y", "Pigmento del sangue", ["o2"]], ["G", "Ano", []], ["G", "Ventriglio", ["cal"]], ["B", "Bozzolo di incubazione", ["cal"]]]},
	 "t": {"n": "Lombrichi", "k": "lombrichi", "sis": [2, 3, 3, 2], "endo": {"R": ["uv"], "Y": ["can"], "G": [], "B": ["rq", "can", "imm"]},
		"org": [["R", "Cervello", ["sic"]], ["Y", "Spiracoli protetti", ["sic", "rq"]], ["Y", "Idroscheletro", ["rq", "cal"]]]}},
	{"m": {"n": "Trilobiti", "k": "trilobiti", "sis": [2, 3, 2, 1], "endo": {"R": ["imm"], "Y": ["can"], "G": [], "B": ["o2", "can"]},
		"org": [["G", "Cuticola di chitina", ["rq", "uv"]], ["B", "Uova con guscio", ["rq", "uv", "cal"]]]},
	 "t": {"n": "Insetti", "k": "insetti", "sis": [2, 3, 3, 2], "endo": {"R": ["imm"], "Y": ["can"], "G": [], "B": ["cal", "can"]},
		"org": [["Y", "Spiracoli protetti", ["sic"]], ["Y", "Emolinfa coagulante", ["sic", "imm"]], ["B", "Metamorfosi", ["imm", "rq"]], ["B", "Immagine alata", ["rq"]]]}},
]

## Nomi degli endosimbionti per colore (uguali su quasi tutte le carte).
const ENDO_NOME := {"R": "Chaperone", "Y": "Mitocondri", "G": "Batteri intestinali", "B": "Perossisoma"}
