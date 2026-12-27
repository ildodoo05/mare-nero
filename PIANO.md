# MARE NERO — Piano di sviluppo

Gioco 3D open world sul mare: pirati, navigazione, contrabbando.
Multiplayer cooperativo in 2: **solo in futuro**, dopo un singleplayer giocabile.
In questo passo non si scrive ancora il gioco: solo piano, regole e .gitignore.

## Regole base

- **Motore:** Godot 4.8 (stessa versione su entrambi i PC), linguaggio GDScript.
- **Chi programma:** nessuno dei due umani. L'AI scrive e testa tutto il codice;
  gli umani decidono come deve giocare bene e fanno da playtester.
- **Git:** repo privato GitHub, lavori piccoli su branch separati, mai toccare
  la stessa scena `.tscn` nello stesso momento (causa conflitti).
- **Asset:** solo gratuiti con licenza verificata (preferibile CC0 o uso gratuito).
  Per ogni asset esterno: nome, fonte e licenza scritti vicino all'asset.
  Modelli semplici fatti con **Sculta (MCP)** ed esportati in `.glb`.
- **Scene piccole e separate:** una scena = un pezzo (nave, mare, porto, isola).
  La scena principale le mette insieme, non contiene tutto il gioco.

## Strumenti verificati il 27/12/2026

| Strumento | Stato |
|---|---|
| Godot | 4.8.stable via WinGet — **non è nel PATH**: il comando `godot` non funziona, usare l'exe completo (percorso in AGENTS.md) |
| Git | 2.56.1.windows.2 |
| GitHub CLI (`gh`) | 2.108.0, accesso `ildodoo05` con permessi `repo` |
| Node / npm / npx | v26.15.1 / 11.21.3 — servono per Sculta |
| Sculta (MCP) | configurato in `opencode.json` (pacchetto `sculta-3d` 0.5.1), test di lettura OK |
| Python | 3.12.10 (presente, non serve al gioco) |
| Blender | **non installato** — non serve: modelli semplici li fa Sculta |

Exe Godot di questo PC (per i test headless):
`Godot_v4.8-stable_win64_console.exe` nella cartella WinGet
`GodotEngine.GodotEngine_...` (percorso completo in AGENTS.md).
L'amico deve installare **la stessa versione 4.8** prima di aprire il progetto.

## Fasi (ognuna giocabile da sola)

0. **Setup (questa fase)** — piano, regole, `.gitignore`. Nessuna scena di gioco.
1. **Prototipo nave** — mare aperto piccolo, 1 isola, la nave va avanti/gira.
   Nessun combattimento, nessun commercio. Domanda: "si muove bene?"
2. **Porto e commercio** — attracco, compra/vendi merce (anche contrabbando),
   stiva e soldi. Domanda: "il giro compra→vendi diverte?"
3. **Pericolo** — 1 nave pattuglia e/o 1 nave pirata semplice, cannone di base,
   danni alla nave. Domanda: "si rischia qualcosa?"
4. **Missione contrabbando** — consegna un carico vietato entro un tempo,
   guadagno alto se non ti beccano. È il cuore del gioco.
5. **Cooperativo (fine, solo se 1–4 funzionano)** — 2 giocatori, ruoli sulla
   stessa nave (chi guida, chi spara, chi carica). Si decide allora come:
   prima il singleplayer deve reggere da solo.

Carte / mappe grandi, salvamenti, audio e storia: dopo, solo se servono
alla fase corrente. Niente multiplayer "tanto per prepararlo prima".

## Struttura prevista (si crea dalla fase 1)

```
project.godot
scenes/            # main.tscn + una scena per pezzo: nave, porto, isola...
scripts/           # un .gd per scena
assets/models/     # .glb da Sculta (sorgenti Sculta tenuti nel repo)
assets/external/   # asset gratuiti esterni, con fonte+licenza
```

## Prossimo passo

Approvare questo piano → poi (fase 1) creare `project.godot` e la prima
scena minuscola: mare + nave che si muove, collaudata in headless.
