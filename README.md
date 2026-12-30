# Bios: Megafauna — versione digitale in italiano

Versione digitale di **Bios: Megafauna (seconda edizione)** di Phil Eklund, realizzata in Godot 4.7 per la ludoteca di Tannoiser2.

## Cosa contiene

Due giochi, da scegliere nella preparazione della partita: **«Dente e Artiglio»** (il gioco base) e **«Achterbahn»** (il gioco completo, con il clima).

- **Regole «Dente e Artiglio»** (variante ufficiale A8 del regolamento): 2 ere, 11 turni, 2 azioni per turno, eventi extraterrestri (mutageni, radiazioni, epidemie). Mutare, promuovere, speciazione, popolare, neotenia, dispersione con zattera, contese erbivori/carnivori, emozioni e personalità, endotermia, strumenti, ospiti e mutualismo, fossili, archivio, Lazzaro, punteggio finale.
- **Regole «Achterbahn»** (gioco completo): serbatoio di ossigeno, nuvole e atmosfera con le azioni e i limiti di organi letti dalle tracce; sei strisce delle latitudini con umidità e venti; i quattro cratoni sempre in gioco che derivano in latitudine, si scontrano (orogenesi, piattaforme sommerse, perdita del dado), si sorpassano e si spaccano (Pangea); dischi di foresta, montagna, ghiaccio e fioriture al largo con la gerarchia di Damocle; 36 carte biosfera (troppo caldo, riccioli d'oro, troppo freddo) con climax, diluvio, cratere, frecce del serbatoio, condizioni (microbi, incendi, precipitazioni, cielo coperto), ombra pluviometrica, grilletto facile e rimbalzo; taglia delle specie con kiwi, mostri e veleno; Medea con i suoi superpoteri e l'azione per prenderla; fine per effetto serra galoppante.
- **Tutte le 92 carte mutazione tradotte in italiano** sulla grafica originale (fronte e retro, 184 orientamenti), più le 15 carte evento extraterrestre, le 36 carte biosfera, la carta Medea, il tabellone del serbatoio e le sei strisce delle latitudini.
- **Mappa**: nel gioco Achterbahn il globo è un cilindro di 24 esagoni con le fasce delle latitudini, i venti e i dischi; la mappa lo taglia nel tratto di oceano più largo. I quattro cratoni (Laurentia, Siberia, Baltica, Gondwana) ripuliti dai segni di preparazione, con pan, zoom e rotazione anche al tocco su iPad.
- **IA** in tre livelli (facile, normale, esperta) e pulsante **Consiglio** che suggerisce la mossa con il motivo. Ai livelli normale ed esperto prova anche le coppie di azioni del turno (per esempio prendere una carta e promuoverla subito in una nuova specie). I pesi della valutazione si regolano con i tornei automatici di `tests/torneo.gd` contro la versione precedente (`tests/ia_vecchia.gd`).
- **Partita sulla TV con i telefoni**: la TV fa da tavolo 2D, ognuno entra dal telefono col QR code (pagina `telefono.html`), stato su Firebase.
- **Salvataggio**: in locale e online su Firebase con un codice di 6 lettere per riprendere da qualsiasi dispositivo.
- **Tutorial guidato** per l'intera partita (uno per ciascun gioco): a ogni decisione un riquadro fisso spiega la fase, consiglia una mossa e dice perché con i numeri della situazione (organi, emozioni, nuove specie), con il pulsante «Gioca la mossa consigliata»; e **regolamento illustrato** a due sezioni: 17 pagine per Dente e Artiglio e 12 per Achterbahn, con l'indice dei titoli sugli schermi stretti.
- **Telefono**: anche le azioni Taglia e Medea, le scelte di Medea e il riassunto del clima.
- A fine partita: tabella dei punti per categoria, grafico della popolazione, **replay continuo** (ricomincia da capo, con i continenti che si muovono) e **LOG scaricabile** per addestrare l'IA.

## Non ancora incluso

- Solitario su Marte (parte K del regolamento) e varianti di Venere (parte L): vedi `docs/achterbahn.md`.
- Bios: Mesofauna (gioco a sé, presente nel modulo TTS).

## Struttura

- `scripts/motore.gd` — regole, stato serializzabile in JSON
- `scripts/ia.gd` — intelligenza artificiale
- `scripts/tavolo.gd`, `mappa.gd`, `ui.gd` — interfaccia
- `scripts/main.gd` — menu, partite, rete, salvataggi, fine partita
- `scripts/guida.gd`, `regole.gd` — tutorial e regolamento
- `web/` — pagina del telefono, shell, script Firebase
- `tools/costruisci_web.sh` — esportazione web
- `tests/` — partite IA contro IA (`GIOCO=achterbahn` per il gioco completo), torneo, diario di una partita e screenshot (`foto.gd`, `foto_ach.gd`, `foto_tut.gd`)
- `tools/controlla_glifi.py` — controlla che i font contengano tutti i caratteri usati

La pubblicazione su GitHub Pages parte con un commit che contiene `[pubblica]` o a mano dalle Actions.

## Crediti

Bios: Megafauna © Sierra Madre Games / Ion Game Design (Phil Eklund, Jon Manker e altri). Versione digitale non ufficiale a uso personale. Font Montserrat e Barlow (SIL OFL).
