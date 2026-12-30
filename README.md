# Bios: Megafauna — versione digitale in italiano

Versione digitale di **Bios: Megafauna (seconda edizione)** di Phil Eklund, realizzata in Godot 4.7 per la ludoteca di Tannoiser2.

## Cosa contiene

- **Regole «Dente e Artiglio»** (variante ufficiale A8 del regolamento): 2 ere, 11 turni, 2 azioni per turno, eventi extraterrestri (mutageni, radiazioni, epidemie). Mutare, promuovere, speciazione, popolare, neotenia, dispersione con zattera, contese erbivori/carnivori, emozioni e personalità, endotermia, strumenti, ospiti e mutualismo, fossili, archivio, Lazzaro, punteggio finale.
- **Tutte le 92 carte mutazione tradotte in italiano** sulla grafica originale (fronte e retro, 184 orientamenti), più le 15 carte evento extraterrestre.
- **Mappa**: i quattro cratoni (Laurentia, Siberia, Baltica, Gondwana) ripuliti dai segni di preparazione, con pan, zoom e rotazione anche al tocco su iPad.
- **IA** in tre livelli (facile, normale, esperta) e pulsante **Consiglio** che suggerisce la mossa con il motivo. Ai livelli normale ed esperto prova anche le coppie di azioni del turno (per esempio prendere una carta e promuoverla subito in una nuova specie). I pesi della valutazione si regolano con i tornei automatici di `tests/torneo.gd` contro la versione precedente (`tests/ia_vecchia.gd`).
- **Partita sulla TV con i telefoni**: la TV fa da tavolo 2D, ognuno entra dal telefono col QR code (pagina `telefono.html`), stato su Firebase.
- **Salvataggio**: in locale e online su Firebase con un codice di 6 lettere per riprendere da qualsiasi dispositivo.
- **Tutorial guidato** per l'intera partita: a ogni decisione un riquadro fisso spiega la fase, consiglia una mossa e dice perché con i numeri della situazione (organi, emozioni, nuove specie), con il pulsante «Gioca la mossa consigliata»; e **regolamento illustrato** di 17 pagine.
- A fine partita: tabella dei punti per categoria, grafico della popolazione, **replay continuo** e **LOG scaricabile** per addestrare l'IA.

## Non ancora incluso

- Regole complete «Achterbahn» (clima, deriva dei continenti, mostri, veleno, Medea), solitario su Marte, Venere: il piano è in `docs/achterbahn.md`.
- Bios: Mesofauna (presente nel modulo TTS).

## Struttura

- `scripts/motore.gd` — regole, stato serializzabile in JSON
- `scripts/ia.gd` — intelligenza artificiale
- `scripts/tavolo.gd`, `mappa.gd`, `ui.gd` — interfaccia
- `scripts/main.gd` — menu, partite, rete, salvataggi, fine partita
- `scripts/guida.gd`, `regole.gd` — tutorial e regolamento
- `web/` — pagina del telefono, shell, script Firebase
- `tools/costruisci_web.sh` — esportazione web
- `tests/` — partite IA contro IA e screenshot

La pubblicazione su GitHub Pages parte con un commit che contiene `[pubblica]` o a mano dalle Actions.

## Crediti

Bios: Megafauna © Sierra Madre Games / Ion Game Design (Phil Eklund, Jon Manker e altri). Versione digitale non ufficiale a uso personale. Font Montserrat e Barlow (SIL OFL).
