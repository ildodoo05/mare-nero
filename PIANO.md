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

## Aggiornamento densità e correzioni (v1.2, salvata nel posto)

- Isole densificate stile Black Flag: su ogni isola grande palme e alberi
  cartoon da Creator Store (controllati: 0 script), cespugli, ciuffi,
  rocce, accampamenti con focolare, rovine in vetta alla Grande,
  tesori in caverna, nel cratere e sull'isolotto sud-est.
- Skin pirata per i giocatori (script server `SkinPirata`): rimuove
  Shirt/Pants dell'avatar, giacca rossa/pantaloni scuri via BodyColors,
  cappello con fascia e sciarpa saldati alla testa. Verificata in Play.
- Barca v4: comandi ammorbiditi (niente beccheggio indotto dall'autodiritto,
  collisioni solo su scafo e sedili), stop morbido su fondale calcolato
  su **tutto l'arcipelago** e sul molo (prima solo isola principale:
  per questo andava a terra sulle isole nuove). Retest: seduto al timone
  via RemoteEvent, 27 studs dritti, assetto verticale, arresto dolce
  al bordo spiaggia, console pulita.

## Aggiornamento v1.3 (feedback giocatore, salvata nel posto)

- Barca sostituita con shoop/sailboat morbida da Creator Store
  ("Sailboat / Sloop", 195 parti, 0 script; scartate Black Star e
  Big Swallow: enormi, centinaia di parti/script). Sedile pilota
  **Seat normale** (niente barra velocita' del VehicleSeat) sul cassero
  di poppa, in asse col timone; passeggero accanto.
- Movimento via vincoli fisici (LinearVelocity/AngularVelocity) invece
  di velocita' impostate a ogni frame: niente tremolio, autodiritto
  dolce. Test: dritta a nord, assetto verticale, console pulita.
- Terreno riscritto in un'unica funzione continua su ±1020 studs:
  via gli scalini quadrati nell'acqua. Caverna e laghetto nel cratere
  mantenuti. Abeti cartoon rimossi; densita' tropicale molto alta
  (palme, alberi a chioma tonda, cespugli, mound, rocce, accampamenti,
  rovine, tesori in caverna/cratere/isolotto/giungla principale).
- Skin pirata v3: via Shirt/Pants dell'avatar, BodyColors rossi/scuri,
  cappello con fascia, sciarpa, seduto verificato in Play.

## Fasi successive (non ora)

Commercio al porto, carichi di contrabbando, pattuglie/nemici,
altre isole, ciclo giorno completo. Niente di tutto questo nella v1.
