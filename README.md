# Bios: Megafauna — versione digitale in italiano

Versione digitale di **Bios: Megafauna (seconda edizione)** di Phil Eklund, realizzata in Godot 4.7 per la ludoteca di Tannoiser2.

## Cosa contiene

Quattro giochi, da scegliere nella preparazione della partita: **«Dente e Artiglio»** (il gioco base), **«Achterbahn»** (il gioco completo, con il clima), il **solitario su Marte** e le **varianti di Venere**.

- **Regole «Dente e Artiglio»** (variante ufficiale A8 del regolamento): 2 ere, 11 turni, 2 azioni per turno, eventi extraterrestri (mutageni, radiazioni, epidemie). Mutare, promuovere, speciazione, popolare, neotenia, dispersione con zattera, contese erbivori/carnivori, emozioni e personalità, endotermia, strumenti, ospiti e mutualismo, fossili, archivio, Lazzaro, punteggio finale.
- **Regole «Achterbahn»** (gioco completo): serbatoio di ossigeno, nuvole e atmosfera con le azioni e i limiti di organi letti dalle tracce; sei strisce delle latitudini con umidità e venti; i quattro cratoni sempre in gioco che derivano in latitudine, si scontrano (orogenesi, piattaforme sommerse, perdita del dado), si sorpassano e si spaccano (Pangea); dischi di foresta, montagna, ghiaccio e fioriture al largo con la gerarchia di Damocle; 36 carte biosfera (troppo caldo, riccioli d'oro, troppo freddo) con climax, diluvio, cratere, frecce del serbatoio, condizioni (microbi, incendi, precipitazioni, cielo coperto), ombra pluviometrica, grilletto facile e rimbalzo; taglia delle specie con kiwi, mostri e veleno; Medea con i suoi superpoteri e l'azione per prenderla; fine per effetto serra galoppante.
- **Marte e Venere** (parti K e L): cratoni Tharsis, Arabia, Aphrodite e Ishtar con bacini e altopiani, mari da non far evaporare, piante aliene del Verde con i loro habitat (tre livelli: piante, erbivori, carnivori), ossigeno fatto dalle piante non nate, Olympus Mons, tettonica a lumaca, danza della pioggia, venti del pianeta, partita lunga di tre ere con la cometa di Chicxulub. Solitario su Marte con la pianta semiautomatica (regole K8); Venere pianta contro animale o fra animali con la pianta guidata da Medea.
- **Campagna della trilogia Bios** (C2, C3): nella preparazione «Campagna da Genesis» e, per ogni posto, il risultato di Bios: Genesis (macroorganismo che decide il phylum, organi basali con la conversione in bianco, una mutazione per bionte, archetipo marino che diventa di terra al primo cambio di taglia, endosimbionti, punti di Genesis sommati alla fine); campagna in solitario su Marte (vittoria marina, terrestre o da pianta, sconfitta con l'evento al primo turno). Partita lunga di tre ere con la cometa di Chicxulub anche per Dente e Artiglio e Achterbahn; a fine partita si scarica il risultato per proseguire in Bios: Origins.
- **Tutte le 92 carte mutazione tradotte in italiano** sulla grafica originale (fronte e retro, 184 orientamenti), più le 15 carte evento extraterrestre, le 36 carte biosfera, la carta Medea, il tabellone del serbatoio e le sei strisce delle latitudini.
- **Mappa**: nel gioco Achterbahn il globo è un cilindro di 24 esagoni con le fasce delle latitudini, i venti e i dischi; la mappa lo taglia nel tratto di oceano più largo. I quattro cratoni (Laurentia, Siberia, Baltica, Gondwana) ripuliti dai segni di preparazione, con pan, zoom e rotazione anche al tocco su iPad.
- **IA** in tre livelli (facile, normale, esperta) e pulsante **Consiglio** che suggerisce la mossa con il motivo. Ai livelli normale ed esperto prova anche le coppie di azioni del turno (per esempio prendere una carta e promuoverla subito in una nuova specie). I pesi della valutazione si regolano con i tornei automatici di `tests/torneo.gd` contro la versione precedente (`tests/ia_vecchia.gd`).
- **Partita sulla TV con i telefoni**: la TV fa da tavolo 2D, ognuno entra dal telefono col QR code (pagina `telefono.html`), stato su Firebase.
- **Salvataggio**: in locale e online su Firebase con un codice di 6 lettere per riprendere da qualsiasi dispositivo.
- **Tutorial guidato** per l'intera partita (uno per ciascun gioco): a ogni decisione un riquadro fisso spiega la fase, consiglia una mossa e dice perché con i numeri della situazione (organi, emozioni, nuove specie), con il pulsante «Gioca la mossa consigliata»; e **regolamento illustrato** a quattro sezioni: 17 pagine per Dente e Artiglio, 12 per Achterbahn, 6 per Marte e Venere e 3 per la campagna, con l'indice dei titoli sugli schermi stretti.
- **Telefono**: anche le azioni Taglia e Medea, le scelte di Medea e il riassunto del clima.
- A fine partita: tabella dei punti per categoria, grafico della popolazione, **replay continuo** (ricomincia da capo, con i continenti che si muovono) e **LOG scaricabile** per addestrare l'IA.

## Non ancora incluso

- Bios: Mesofauna (gioco a sé, presente nel modulo TTS).
- Apomorfie sperimentali (J8).

## Struttura

- `scripts/motore.gd` — regole, stato serializzabile in JSON
- `scripts/ia.gd` — intelligenza artificiale
- `scripts/tavolo.gd`, `mappa.gd`, `ui.gd` — interfaccia
- `scripts/main.gd` — menu, partite, rete, salvataggi, fine partita
- `scripts/guida.gd`, `regole.gd` — tutorial e regolamento
- `web/` — pagina del telefono, shell, script Firebase
- `tools/costruisci_web.sh` — esportazione web
- `tests/` — partite IA contro IA (`GIOCO=achterbahn` per il gioco completo, `pianeti.gd` per Marte e Venere, `campagna.gd` per la campagna), torneo, diario di una partita e screenshot (`foto.gd`, `foto_ach.gd`, `foto_pianeti.gd`, `foto_campagna.gd`, `foto_tut.gd`)
- `tools/controlla_glifi.py` — controlla che i font contengano tutti i caratteri usati

La pubblicazione su GitHub Pages parte con un commit che contiene `[pubblica]` o a mano dalle Actions.

## Crediti

Bios: Megafauna © Sierra Madre Games / Ion Game Design (Phil Eklund, Jon Manker e altri). Versione digitale non ufficiale a uso personale. Font Montserrat e Barlow (SIL OFL).
