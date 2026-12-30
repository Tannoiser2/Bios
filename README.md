# Bios: Megafauna — versione digitale in italiano

Versione digitale di **Bios: Megafauna (seconda edizione)** di Phil Eklund, realizzata in Godot 4.7 per la ludoteca di Tannoiser2.

## Cosa contiene

- **Due giochi**, da scegliere nella preparazione della partita: «Dente e Artiglio» e il gioco completo «Achterbahn».
- **Regole «Achterbahn»** (gioco completo): carte biosfera Troppo caldo / Riccioli d'oro / Troppo freddo abbinate agli eventi, serbatoio con ossigeno, nuvole e atmosfera (azioni e limite di organi dagli ingranaggi e dai cuori), striscia delle latitudini con umidità e venti, dischi di foreste, montagne e ghiaccio, scaffali al largo con le fioriture, deriva in latitudine, crateri, collisioni e scavalcamenti, rottura della Pangea, climax, diluvio, ombra pluviometrica, taglia delle specie (dispersione, contese, regola del kiwi), veleno, mostri, Medea con i suoi superpoteri (grilletto facile, biosfera, seme delle nuvole, riserva vuota) e fine per serra galoppante.
- **Regole «Dente e Artiglio»** (variante ufficiale A8 del regolamento): 2 ere, 11 turni, 2 azioni per turno, eventi extraterrestri (mutageni, radiazioni, epidemie). Mutare, promuovere, speciazione, popolare, neotenia, dispersione con zattera, contese erbivori/carnivori, emozioni e personalità, endotermia, strumenti, ospiti e mutualismo, fossili, archivio, Lazzaro, punteggio finale.
- **Tutte le 92 carte mutazione tradotte in italiano** sulla grafica originale (fronte e retro, 184 orientamenti), le 15 carte evento extraterrestre e le 36 carte biosfera, più il tabellone del serbatoio e la carta di Medea.
- **Mappa**: nel gioco Achterbahn i quattro cratoni in fila con la striscia delle latitudini, i dadi della latitudine, i dischi e gli scaffali al largo; il tabellone del serbatoio accanto alle carte (o compatto accanto alla mappa negli schermi stretti) si tocca per vederlo intero. I quattro cratoni (Laurentia, Siberia, Baltica, Gondwana) ripuliti dai segni di preparazione, con pan, zoom e rotazione anche al tocco su iPad.
- **IA** in tre livelli (facile, normale, esperta) e pulsante **Consiglio** che suggerisce la mossa con il motivo. Ai livelli normale ed esperto prova anche le coppie di azioni del turno (per esempio prendere una carta e promuoverla subito in una nuova specie). I pesi della valutazione si regolano con i tornei automatici di `tests/torneo.gd` contro la versione precedente (`tests/ia_vecchia.gd`).
- **Partita sulla TV con i telefoni**: la TV fa da tavolo 2D, ognuno entra dal telefono col QR code (pagina `telefono.html`), stato su Firebase.
- **Salvataggio**: in locale e online su Firebase con un codice di 6 lettere per riprendere da qualsiasi dispositivo.
- **Tutorial guidato** per l'intera partita: a ogni decisione un riquadro fisso spiega la fase, consiglia una mossa e dice perché con i numeri della situazione (organi, emozioni, nuove specie), con il pulsante «Gioca la mossa consigliata»; anche per Achterbahn («Tutorial Achterbahn» nel menu), e **regolamento illustrato** di 26 pagine (9 dedicate ad Achterbahn).
- A fine partita: tabella dei punti per categoria, grafico della popolazione, **replay continuo** e **LOG scaricabile** per addestrare l'IA.

## Non ancora incluso

- Solitario su Marte (parte K del regolamento) e varianti di Venere (parte L): il piano è in `docs/achterbahn.md`.
- Bios: Mesofauna (un gioco a sé, presente nel modulo TTS).

## Struttura

- `scripts/motore.gd` — regole, stato serializzabile in JSON
- `scripts/ia.gd` — intelligenza artificiale
- `scripts/tavolo.gd`, `mappa.gd`, `ui.gd` — interfaccia
- `scripts/main.gd` — menu, partite, rete, salvataggi, fine partita
- `scripts/guida.gd`, `regole.gd` — tutorial e regolamento
- `web/` — pagina del telefono, shell, script Firebase
- `tools/costruisci_web.sh` — esportazione web
- `tests/` — partite IA contro IA (`GIOCO=achterbahn` per il gioco completo), torneo, prove mirate (`prove_ach.gd`) e screenshot

La pubblicazione su GitHub Pages parte con un commit che contiene `[pubblica]` o a mano dalle Actions.

## Crediti

Bios: Megafauna © Sierra Madre Games / Ion Game Design (Phil Eklund, Jon Manker e altri). Versione digitale non ufficiale a uso personale. Font Montserrat e Barlow (SIL OFL).
