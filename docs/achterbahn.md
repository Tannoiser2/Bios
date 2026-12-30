# Il gioco completo «Achterbahn»

Stato: **implementato** (dicembre 2026). Si sceglie nella preparazione della partita («Dente e Artiglio» o «Achterbahn»); il gioco Dente e Artiglio resta com'era.

## Componenti (tradotti sulla grafica originale)

- 36 carte biosfera in `assets/img/carte/bio16.webp` ... `bio51.webp` (12 troppo caldo 16-27, 12 riccioli d'oro 28-39, 12 troppo freddo 40-51); i dati con le icone trascritte sono in `assets/dati/carte.json`, chiave `biosfera`.
- Le icone «Achterbahn» delle 15 carte evento: chiavi `angolo` (cratere, deriva nord/sud di 1 o 2, biosfera stabile) e `ev` (elenco ordinato degli eventi) in `eventi`.
- Tabellone del serbatoio `assets/img/serbatoio.webp`, strisce delle latitudini `striscia0..5.webp`, carta Medea `medea.webp`.
- Valori delle tracce (ingranaggi, cuori, percentuali, albedo), livelli dell'atmosfera, umidità e venti delle strisce: chiave `riserve`.

## Regole nel motore (`scripts/motore.gd`)

- Fase eventi: carta biosfera abbinata (A1b-A1e), deriva in latitudine (D1), cratere (D2), collisione e sorpasso (D3, con orogenesi, piattaforme sommerse e perdita del dado), spaccatura della Pangea (D4), climax (D5), diluvio (D6), frecce del serbatoio con condizioni, grilletto facile e rimbalzo (D10), vento forte (D11), ombra pluviometrica e gerarchia di Damocle (D12), semina delle nuvole (D13), riserva vuota (D14); cambio della striscia (A1g) e controllo dell'abitabilità (A1h).
- Mutageno con i cuori delle tracce (D7b-D7d), austorio (D7f), atrofia dei mostri (D7e) anche con la radiazione (D8b).
- Azioni dagli ingranaggi (A2a, A2b), taglia (E6, kiwi E6b), promozione limitata dalla taglia (E2b, E2e/E3e), mostri (E2d, J4), Medea (E8), effetto serra galoppante con 5 azioni al Verde (D10h).
- Dispersione con taglia più organi blu (F2a), biomi dai dischi (F3), fioriture al largo (F3b), venti solo nelle latitudini 1, 3, 4, 6 nel verso della striscia o ovunque con il vento forte (F5).
- Contese: umidità dal colore della latitudine (G5), taglia (G6, H4, H5), veleno (F4b, J3); endotermi anche a taglia 6 (I1); Medea vale 1 punto (A7c).

Scelte di questa versione: la deriva o il cratere dell'angolo si risolve dopo le icone dell'evento extraterrestre e prima di quelle della biosfera; Medea decide una volta per evento dove vanno (o da dove vengono) i dischi bianchi; l'ombra pluviometrica usa i tre esagoni sottovento; i continenti non si sovrappongono mai; il globo è largo 24 esagoni.

## Interfaccia

- Pannello del clima accanto alla mappa (sopra la mappa sugli schermi stretti) con le tre riserve, il livello, le condizioni, Medea e le latitudini; toccandolo si apre il serbatoio grande con i dischi, la striscia e la carta Medea.
- Fasce delle latitudini, venti, dischi e piattaforme al largo disegnati sulla mappa; carta biosfera accanto all'evento; dado della taglia, veleno e mostri nelle schede.
- Regolamento illustrato con la sezione Achterbahn (12 pagine), tutorial Achterbahn con i nuovi argomenti nella guida, azioni Taglia e Medea e scelte di Medea anche sul telefono.
- IA: valuta la taglia, usa i cuori del serbatoio per il rischio di mutageno e dà alla carta Medea il suo punto solo verso la fine (torneo contro la versione precedente nel gioco Achterbahn: 7,5 vittorie su 12).

## Verifiche

- `GIOCO=achterbahn PARTITE=6 godot --headless --path . -s tests/partite.gd`: partite da 2, 3 e 4 phylum fino alla fine senza errori (anche Dente e Artiglio).
- `tests/foto_ach.gd` a 1920x1080, 1180x820 e 1024x768; `tools/controlla_glifi.py` senza caratteri mancanti.

## Dopo

- Solitario su Marte (parte K: il Verde semi-automatico, Olympus Mons, la danza della pioggia) e varianti di Venere (parte L).
- Bios: Mesofauna, gioco a sé nel modulo TTS.
