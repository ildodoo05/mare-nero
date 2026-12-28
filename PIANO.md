# MARE NERO — Piano arcipelago (Roblox)

Gioco cooperativo di pirati e contrabbando, stile cartone curato, ispirato
all'esplorazione di Assassin's Creed Black Flag. Due giocatori, stessa barca.
Logica importante sul server (`AuthorityMode = Server`, script server).
Modelli solo gratuiti del Creator Store, **tutti gli script dei modelli
controllati ed eliminati** se superflui/sospetti (restano solo i nostri).

## Mappa dell'arcipelago (16 isole)

| # | Isola | Dimensione / tema | Cosa contiene |
|---|---|---|---|
| 1 | **Isla Grande** (partenza) | ~2000×2000 studs, vulcanica/giungla | Porto-villaggio nella baia sud, montagna+vetta con rovine, giungla fitta, fiume con cascate, 2 caverne, spiagge nascoste, caccia al tesoro |
| 2 | Isola del Cratere | grande, vulcano spento | Cratere con laghetto, tesoro, pendii rocciosi |
| 3 | Isola della Caverna | media, scogliere | Grande caverna marina attraversabile in barca e a piedi |
| 4 | Isola dei Mercanti | media, pianeggiante | Porto commerciale, magazzini, mercato ( cases future) |
| 5 | Isola delle Rovine | media, antica | Tempio diroccato, tombe, tesoro custodito |
| 6 | Isola della Giungla | media, fitta | Foresta impenetrabile, villaggio indigeno, fiume interno |
| 7 | Isola del Relitto | media | Galeone incagliato esplorabile, bottino |
| 8 | Isola delle Tempeste | grande, rocciosa | Scogliere, grotte ventose, faro da riparare (quest futura) |
| 9 | Isola delle Palme | piccola | Cay sabbiosa con palme e 1 tesoro sotto la sabbia |
| 10 | Isola del Faro | piccola | Faro funzionante, scogliera, punto panoramico |
| 11 | Isola dei Pirati | media, ex covo | Fortezza diroccata, prigione, bottino dei pirati |
| 12 | Isola del Deserto | media, arida | Dune, oasi, tempio nel deserto |
| 13 | Isola dei Geyser | piccola, vulcanica viva | Sorgenti calde, pozze ribollenti |
| 14 | Isola delle Nebbie | grande, nebbiosa | Foresta bassa, grotte, segreti nella nebbia |
| 15 | Isola del Tesoro (finale) | media, fortificata | Fortezza finale, tesoro leggendario (endgame) |
| 16 | Isolotti di passaggio | 4-6 micro cay | Soste, acqua dolce, piccoli segreti |

Si costruisce **un'isola alla volta** (prima la #1), con verifica in Play
e screenshot a ogni tappa. Le altre si creano solo dopo l'OK del giocatore.

## Isla Grande — mappa delle zone (coordinate: centro 0,0; nord = −Z)

Superficie ~2000×2000 studs (raggio costa ≈ 950), un giro completo della
costa a piedi ≈ 6000 studs: a piedi/cavallo di Roblox sono 25-40 minuti.

- **Baia del Porto (sud, z≈+800)** — villaggio di capanne di legno dal
  Creator Store, molo, casse/barili, lanterne, spawn giocatori, pirata NPC,
  barca ormeggiata. È la base sicura e il punto di partenza.
- **Giungla fitta (ovest e centro-ovest)** — centinaia di palme/alberi da
  Creator Store, cespugli e rocce: da dentro non si vede l'altra sponda.
- **Montagna centrale-nord (vetta ≈ +230 studs)** — pendii rocciosi,
  sentiero a zigzag dalla giungla, **rovine** e punto panoramico in cima
  (si vede tutto l'arcipelago a est), tesoro della vetta.
- **Fiume (dal lago di montagna a ~+85, scende a sud-est)** — canale
  scavato nel terreno, 3 cascate con schiuma alla base, pozze balneabili,
  guadi; lungo il fiume un sentiero con 3 indizi per la caccia al tesoro.
- **Caverna principale (ingresso nella cala est a ≈(+760, −140))** —
  tunnel tortuoso di ~250 studs fino a una camera interna con tesoro;
  uscita nord in una spiaggia nascosta. Verificata percorribile a piedi.
- **Caverna marina (nord, ≈(+180, −880))** — grotta sul livello del mare
  con spiaggetta interna e piccolo tesoro.
- **Scogliere (est e nord-est)** — pareti rocciose a picco, cala nascosta.
- **Spiagge nascoste (ovest)** — caletta raggiungibile solo da mare o
  dal sentiero nella giungla, con relitto di barca e bottino.
- **Caccia al tesoro (collegata)** — 5 tappe con indizi fisici sul posto:
  1) pirata NPC al porto → 2) cascate del fiume → 3) rovine in vetta →
  4) caverna principale → 5) spiaggia nascosta ovest (tesoro finale).
  Ogni tappa: una cassa o un oggetto-indizio da trovare esplorando.

## Tecnica

- Terrain scolpito con Fill* (strati e palle) + carve per caverne/fiume;
  `StreamingEnabled` attivo, oceano fino ai bordi del Terrain (±1020).
- Vegetazione: modelli Creator Store verificati (palme/alberi), clonati
  in centinaia di esemplari; niente alberi a pallina di parti, niente
  nuvole a sfera (oggetto **Clouds** sotto Terrain).
- Verifica a piedi in Play a ogni tappa (spawn, giungla, caverna, vetta)
  con screenshot; salvataggio del posto a fine isola, poi STOP in attesa OK.
