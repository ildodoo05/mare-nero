# AGENTS.md — Regole del progetto MARE NERO

Da leggere per primo. Vale per umani e AI che lavorano in questa cartella.

## Chi siamo

- Due persone, **nessuna sa programmare**. L'AI (OpenCode) scrive e testa
  tutto il codice GDScript; gli umani approvano gameplay/arte e giocano
  per provare se è divertente. Non assegnare mai codice da scrivere a mano.
- Rispondere in italiano, semplice: cosa è cambiato, come è stato testato,
  qual è il prossimo passo. Niente gergo senza spiegazione.

## Stack (non cambiare senza dirlo)

- Godot **4.8.stable**, GDScript (non C#). Stessa versione esatta sui due PC.
- Su questo PC Godot non è nel PATH: exe in
  `C:\Users\ildod\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.8-stable_win64_console.exe`
  (console = adatto ai test automatici; `_win64.exe` = editor/gioco).
- Modelli semplici: **Sculta MCP** (`opencode.json`), esportare `.glb`.
  Blender non è installato e non serve per ora.

## Come si costruisce

- **Scene piccole e separate**: un file `.tscn` + il suo `.gd` per pezzo
  (nave, mare, porto, isola...). `scenes/main.tscn` le assembla soltanto.
- Nomi file in `snake_case` (es. `scenes/nave.tscn`, `scripts/nave.gd`).
- Niente sistemi enormi "per il futuro": ogni fase deve funzionare da sola
  (vedi PIANO.md). Multiplayer cooperativo solo alla fine (fase 5).
- Asset solo gratuiti, licenza verificata. Per ogni asset esterno scrivere
  fonte + licenza in `assets/external/` (file README vicino all'asset).

## Git (due persone, niente conflitti)

- Repo privato GitHub: `ildodoo05/mare-nero`. Branch `main` sempre avviabile.
- Lavoro nuovo: branch `feature/<nome-corto>`, commit piccoli con messaggio
  chiaro in italiano. `git pull` prima di iniziare.
- **Mai due persone sulla stessa scena `.tscn`** (le scene Godot si
  sovrascrivono a vicenda). Se serve, uno fa una scena, l'altro un'altra.
- `.godot/`, build ed export non si committano (vedi `.gitignore`).
- Prima di dire "funziona": test automatico headless di Godot + prova
  manuale minima, poi commit e push. Mai force-push su `main`.
- Nessun segreto nel repo: niente chiavi API, token o `.env` committati.

## Test (segue il modello "l'AI testa, gli umani giocano")

1. L'AI lancia Godot in headless sulla scena toccata e riporta l'esito vero.
2. Un umano apre il gioco e prova i gesti reali (navigare, attraccare...).
3. Se una cosa non è stata provata, dirlo esplicitamente: "non verificato".
