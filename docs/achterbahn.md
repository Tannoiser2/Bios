# Gioco completo «Achterbahn»: stato

**Fatto (dicembre 2026).** Achterbahn si sceglie nella preparazione della partita (pulsanti «Dente e Artiglio» / «Achterbahn») e ha un suo tutorial nel menu. Dente e Artiglio continua a funzionare come prima: tutte le regole nuove si attivano solo con `s.gioco == "achterbahn"`.

## Componenti

- 36 carte biosfera tradotte sulla grafica originale (`assets/img/carte/bio16.webp`-`bio51.webp`), dati in `assets/dati/carte.json` (`biosfera`: mazzo, cratone colpito, eventi). Le 15 carte ET sono state rifatte (prima si perdevano i puntini dei dadi del climax) e hanno i loro eventi Achterbahn (`eventi[].alto` e `eventi[].passi`).
- Tabellone del serbatoio (`assets/img/serbatoio.webp`) e carta di Medea (`assets/img/medea.webp`) in italiano; valori delle tracce in `carte.json` (`serbatoio`).
- Striscia delle latitudini disegnata accanto alla mappa (colori di umidità per clima, venti in latitudine 1, 3, 4, 6), dadi della latitudine sui cratoni, dischi verdi/neri/bianchi, scaffali al largo con le fioriture, dadi di taglia, veleno e mostri sulle schede.
- Strumenti: `tools/controlla_glifi.py` controlla i glifi nei font del gioco.

## Regole nel motore (`scripts/motore.gd`)

- Fase eventi: carta biosfera abbinata (A1b-A1e), deriva (D1), cratere (D2), collisione o scavalcamento con orogenesi, scaffali schiacciati e perdita del dado (D3), rottura della Pangea (D4), climax (D5), diluvio (D6), spostamenti di dischi con condizioni di microbi, incendi, precipitazioni e cielo coperto (D10), grilletto facile e rimbalzo (D10a/b), vento (D11), ombra pluviometrica e gerarchia dei dischi di Damocle (D12), seme delle nuvole (D13), riserva vuota (D14), serra galoppante (D10h).
- Mutageno con i cuori di ossigeno e nuvole (D7b-D7f), atrofia dei mostri (D7e).
- Azioni dagli ingranaggi (A2a/A2b), Verde e pianta carnivora (E1d), taglia (E6) con kiwi (E6b, E3e), promozione limitata dalla taglia (E2b), mostri (E2d), Medea (E8).
- Dispersione con taglia + organi blu (F2a), biomi dai dischi (F3), fioriture (F3b), zattera col vento della striscia (F5b) anche verso le fioriture.
- Contese: umidità dalla latitudine (G5), taglia (G6, H4, H5), veleno (F4b); endotermi di taglia 6.
- Medea umana sceglie grilletto, esagoni e nuvole/atmosfera; Medea IA sceglie gli esagoni che mettono in pericolo più creeple avversari.

## Verifiche

- Partite IA contro IA fino alla fine in entrambi i giochi (2, 3 e 4 giocatori): `GIOCO=achterbahn PARTITE=10 godot --headless --path . -s tests/partite.gd`.
- Prove mirate di collisioni, rottura, taglia e serra galoppante: `tests/prove_ach.gd`.
- Torneo della nuova IA contro quella precedente in Achterbahn: 16,5 vittorie su 20 (pesi `taglia`, `azioni`, `medea`).
- Screenshot a 1920x1080, 1180x820 e 1024x768 (`GIOCO=achterbahn` con `tests/foto.gd` e `tests/foto_tut.gd`).

## Scelte di questa versione

- I continenti si risistemano da soli da ovest a est lasciando sempre il mare fra una terra e l'altra; al largo si entra dalla costa della stessa fila.
- Le scelte di Medea IA sono euristiche (pericolo per gli avversari contro pericolo per sé).

## Dopo

- Solitario su Marte (K): Medea è sempre l'animale, il Verde semi-automatico, cratoni Tharsis e Arabia.
- Varianti di Venere (L): pianta contro animale e animali contro pianta.
- Bios: Mesofauna: gioco separato.
