# MARE NERO — Piano (versione Roblox Studio)

Gioco cooperativo di pirati e contrabbando in Roblox Studio, ispirato
all'esplorazione nautica di Assassin's Creed Black Flag, stile cartone curato.
Un solo posto/cloud experience. Due giocatori: stessa barca, ruoli diversi.
Chi sviluppa: l'AI via tool MCP di Studio; gli umani provano in Play Solo / co-op.

## Stato

- Posto: "Esperienza senza titolo" (placeId 105336393807783), vuoto.
- `Workspace.AuthorityMode = Server` (Server Authority ON, confermato dall'utente).
- Logica di gioco sul server; niente gameplay nei LocalScript salvo input/effetti.

## Prima versione (solo questo)

1. **Mondo** — Terrain con oceano (Water), una grande isola: spiaggia,
   collina/plateau, giungla (palme e alberi), un piccolo porto (molo, casse,
   barili, lanterne). Cielo, nuvole soffici (modelli), Atmosphere + luci curate
   (Bloom/SunRays/ColorCorrection vivaci), ora diurna.
2. **Barca** — modello del Creator Store (controllato: script rimossi se
   sospetti/inutili), galleggia sull'acqua, VehicleSeat di guida + un Seat
   passeggero per il secondo giocatore. Guida server-authoritative:
   il server legge Steer/Throttle del VehicleSeat e muove l'assieme barca
   (velocità in avanti + virata proporzionale), y ancorata al livello del mare
   con piccolo beccheggio/rollio. Assieme di proprietà del server.
3. **Multiplayer** — struttura pronta per 2 giocatori sulla stessa barca;
   join/leave gestiti dal server. Commercio/contrabbando/missioni: fasi dopo.

## Regole di sicurezza per i modelli

- Solo modelli gratuiti del Creator Store.
- Ogni modello inserito viene ispezionato: vanno elencati i suoi Script.
- Script sospetti, con require esterni, http o non necessari: **eliminati**
  prima dell'uso. Restano solo gli script nostri, scritti e controllati qui.

## Verifica della prima versione

- Play Solo in Studio: spawn al porto, salire in barca, guidare (WASD),
  secondo posto presente, contorno isola senza errori in console.
- Screenshot del posto e della barca in navigazione; correzione difetti.
- Salvataggio del posto su cloud a fine lavoro.

## Aggiornamento arcipelago (v1.1, salvata nel posto)

- 7 isole nuove oltre a quella del porto: una grande con montagna e
  **caverna scavata** col tesoro all'ingresso, una col **cratere** e un
  secondo tesoro sulla baia, una media tropicale, 4 isolotti sabbiosi.
  Palmi/cespugli/rocce su tutte; oceano esteso a ±1020 studs.
- Pirata decorativo (modello Creator Store, script `ChatProximity`
  eliminato: dipendeva da un RemoteEvent esterno e bloccava il giocatore)
  ancorato al porto; casse del tesoro ripulite (0 script).
- Guida barca corretta: input WASD dal client via RemoteEvent
  `BarcaInput`, convalidato dal server (pilota seduto al VehicleSeat);
  autodiritto a segno corretto + stop morbido su fondale/molo.
  Test in Play Solo: seduto al timone, 26 studs in ~3 s, assetto dritto,
  console pulita. Posto salvato (cloud, versione successiva alla v7).

## Fasi successive (non ora)

Commercio al porto, carichi di contrabbando, pattuglie/nemici,
altre isole, ciclo giorno completo. Niente di tutto questo nella v1.
