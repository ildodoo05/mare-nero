# MARE NERO — Piano arcipelago (Roblox)

Gioco cooperativo pirati/contrabbando, cartone curato, ispirazione
Assassin's Creed Black Flag. Logica sul server (`AuthorityMode = Server`).
Modelli solo gratuiti del Creator Store, script controllati ed eliminati
se superflui/sospetti. Si costruisce **un'isola alla volta**, verificando
a piedi con screenshot a ogni zona; dopo il villaggio: STOP per OK.

## Mappa dell'arcipelago (16 isole, una alla volta)

| # | Isola | Tema |
|---|---|---|
| 1 | **Isla Grande** (partenza, in costruzione) | ~2000×2000, montagna/giungla/fiume/caverne/villaggio |
| 2 | Isola del Cratere | vulcano spento, laghetto, tesoro |
| 3 | Isola della Caverna | caverna marina attraversabile in barca |
| 4 | Isola dei Mercanti | porto commerciale, mercato |
| 5 | Isola delle Rovine | tempio antico, tombe |
| 6 | Isola della Giungla | foresta fitta, fiume interno |
| 7 | Isola del Relitto | galeone incagliato esplorabile |
| 8 | Isola delle Tempeste | scogliere, faro da riparare |
| 9 | Isola delle Palme | piccola cay con tesoro |
| 10 | Isola del Faro | faro funzionante, belvedere |
| 11 | Isola dei Pirati | fortezza diroccata, prigione |
| 12 | Isola del Deserto | dune, oasi, tempio |
| 13 | Isola dei Geyser | sorgenti calde |
| 14 | Isola delle Nebbie | nebbia, grotte, segreti |
| 15 | Isola del Tesoro | fortezza finale, endgame |
| 16 | Isolotti di passaggio | 4-6 micro cay di sosta |

## Isla Grande — mappa delle zone (coordinate: centro 0,0; nord = −Z)

Unica forma di terreno naturale (funzione di altezza continua):
costa irregolare per settore (spiagge dolci a sud/ovest, **scogliere
solo a est/nord**), pendii graduali, cresta nord-ovest con vetta a
≈+300 studs, collina est, lago di montagna a (−150,−450) a quota ≈144.

- **Baia del Porto (sud, z≈+750..900)** — unica zona pianeggiante:
  villaggio (15+ case diverse, taverna, mercato, chiesa, strade di
  sabbia), molo in legno verso sud, spawn giocatori, barca ormeggiata
  a est del molo. Base sicura.
- **Spiaggia annulare** tutto attorno all'isola, più profonda a sud.
- **Giungla fitta (ovest + centro)** — centinaia di palme/alberi da
  Creator Store in nuclei fitti, cespugli e rocce: da dentro non si
  vede l'altra sponda. Due accampamenti.
- **Montagna nord-ovest** — vetta con rovine e bandiera (punto
  panoramico), sentiero a zigzag dal lago.
- **Fiume (lago → sud-est → mare)** — valle scavata nella funzione di
  altezza, 6 salti/cascate con schiuma, guadi e pozze; il sentiero
  del fiume è la prima tappa della caccia.
- **Caverna principale** — ingresso sulla spiaggia della cala est
  (≈(+800,−140)), tunnel in salita fino alla camera del tesoro
  (≈(300,−360)); uscita/calo verificati a piedi, niente vicoli ciechi.
- **Grotta marina nord** — ingresso dal mare a (180,−880), camera con
  piccolo tesoro, raggiungibile in barca o a nuoto.
- **Cala ovest nascosta** — spiaggetta con relitto/bottino, sentiero
  stretto nella giungla oppure sbarco dal mare.
- **Caccia al tesoro collegata** — indizi fisici sul posto:
  1) pirata NPC al porto → 2) cascate del fiume → 3) rovine in vetta →
  4) caverna principale → 5) cala ovest (tesoro finale).

## Sentieri (tutti raggiungibili a piedi dal porto)

1. Porto → cala est → ingresso caverna (lungo costa est)
2. Porto → giungla ovest → lago → vetta nord-ovest
3. Porto → cala ovest nascosta (giungla)
4. Porto ↔ fiume: risalita alle cascate fino al lago

## Tecnica

- Terrain: `WriteVoxels` a fette da **ùn'unica funzione di altezza**
  (niente cupole/dischi/gradoni), caverne scavate a tunnel nel voxel
  già scritto, `StreamingEnabled` ON, oceano fino a ±1020.
- Edifici: fondamenta interrate di 0,3 studs su terreno spianato per
  plot; verifica quote con lettura voxel (raycast) a ogni edificio.
- Vita: NPC con `PathfindingService` (Humanoid) e bubble chat,
  mercanti al mercato, animali che girano nel recinto, uccelli in
  orbita sulla baia, suoni (oceano), fumo dai camini, lanterne.
- Vegetazione: modelli Creator Store verificati (palme/alberi/cespugli),
  **niente abeti**, niente nuvole a sfera (**Clouds** sotto Terrain).
- Verifica: ogni zona percorsa col personaggio in Play + screenshot
  da vicino e dall'alto; salvataggio del posto a fine tappa.

## Stato costruzione (Isla Grande)

- [x] Terreno continuo unico (niente cupole/dischi/cuciture): costa
  irregolare per settore, pendii graduali, scogliere a est/nord,
  fiume scavato nella funzione di altezza con 6 cascate, lago di
  montagna, plateau del villaggio, cala ovest e cala est scavate,
  caverna principale (ingresso cala est → camera con tesoro) e
  grotta marina nord scavate nel voxel.
- [x] Villaggio nella baia sud: 13 case + taverna + chiesa (torre,
  croce, vetrata), mercato con 4 bancarelle, strade di sabbia,
  molo nuovo con casse/barili/lanterne, barca ormeggiata a est,
  fondamenta verificate sulle quote reali (case affondate corrette).
- [x] Vita al villaggio: 3 camminatori su PathfindingService lungo le
  strade, 2 mercanti e NPC che parlano (ProximityPrompt + bubble chat),
  2 maiali nel recinto che gironzolano, 4 uccelli in orbita sulla baia,
  suono oceano al molo, fumo dai camini, lanterne accese.
- [x] StreamingEnabled attivo; nuvole = oggetto Clouds sotto Terrain.
- [ ] Prossime tappe (dopo OK): giungla fitta completa, relitto nella
  cala ovest, dettagli caverne/fiume, poi le altre 15 isole.
