# L'Ultimo Lume

Prototipo di gioco 3D in prima persona, piccolo e giocabile, costruito da zero con **Godot 4.8 stabile**, **GDScript** e renderer **Compatibility**.

È un "laboratorio" in una stanza chiusa: una bottega di lanterne dove prepari e vendi Lumi prima che finisca la giornata. Tutti i contenuti sono originali e generati in codice (mesh primitive, materiali, luci, HUD e testi): non servono asset esterni, plugin o librerie aggiuntive.

- Repository GitHub: https://github.com/romehouse/ultimo-lume
- Motore: Godot 4.8 stabile (standard, non .NET)
- Renderer: GL Compatibility
- Linguaggio: GDScript

## Schermate

Sono state prodotte quattro schermate reali del prototipo, incluse nella consegna locale nella cartella `screenshots/` (non caricate nel repository GitHub per non appesantirlo con immagini binarie):

| File | Contenuto |
| --- | --- |
| `01_titolo.png` | Schermata del titolo con le istruzioni |
| `02_bottega.png` | La bottega all'inizio della giornata, con la HUD |
| `03_vendita.png` | Un cliente al banco vendita, con il prompt di interazione |
| `04_riepilogo.png` | Riepilogo di fine giornata |

## Aprire e avviare il progetto

1. Avvia **Godot 4.8 stabile**.
2. Nel Project Manager scegli **Importa**, seleziona il file `project.godot` di questa cartella e conferma **Importa e modifica** (in alternativa, fai doppio clic su `project.godot`).
3. Attendi la fine della prima importazione, poi premi **F5** (oppure il pulsante ▶ in alto a destra).
4. La scena principale è `res://scenes/main.tscn`. All'avvio compare il titolo: premi **Invio** o fai clic su **Apri la bottega**.

Da terminale, se `godot` è nel PATH:

```bash
godot --path .
```

Il renderer Compatibility è già impostato in `project.godot`: non servono altri parametri.

## Comandi

| Azione | Comando |
| --- | --- |
| Muoversi | `W` `A` `S` `D` |
| Guardare | Mouse |
| Saltare | `Spazio` |
| Correre | `Shift` |
| Interagire con la stazione più vicina | `E` |
| Pausa / riprendi | `Esc` |
| Confermare / chiudere i pannelli | `Invio` o clic sul pulsante |

Durante il gioco il mouse è catturato. Nella pausa o nel titolo, fai clic sulla finestra per riprendere il controllo della visuale.

## Come si gioca

Ogni giornata dura **2 minuti (120 secondi)**. Il timer è in alto al centro, insieme al numero del giorno e a una barra del tempo.

1. **Armadio forniture** (parete di fondo, a destra): premi `E` per prendere un kit, cioè **1 Cristallo grezzo + 1 Essenza di lucciole**. Ci sono 8 kit al giorno.
2. **Banco da lavoro** (parete di fondo, a sinistra): premi `E` per unire 1 Cristallo grezzo + 1 Essenza di lucciole e ottenere **1 Lume grezzo**.
3. **Stazione d'imballaggio** (parete sinistra): premi `E` per trasformare 1 Lume grezzo in **1 Lume confezionato**.
4. **Banco vendita** (a destra, vicino alla porta): i clienti arrivano a intervalli di 4,5-7,5 secondi e aspettano circa 26 secondi. Con `E` consegni 1 Lume confezionato e incassi **24 €**. Se il cliente aspetta troppo, se ne va e conta tra i clienti persi.

Cosa si vede a schermo:

- **HUD in gioco**: cassa totale e incasso di oggi (in alto a sinistra), giorno e timer (in alto al centro), inventario con i contatori e scorte dell'armadio (in alto a destra), prompt della stazione più vicina (in basso al centro), messaggi di conferma e avvisi dei clienti.
- **Fine giornata**: allo scadere del timer il gioco si mette in pausa e mostra il riepilogo con incasso, lumi venduti, clienti serviti e persi, lumi assemblati, confezionati e invenduti, più la cassa totale. Premi `Invio` o clicca **Inizia il giorno N** per proseguire: la cassa resta, mentre inventario e scorte dell'armadio ripartono da zero.
- **Pausa**: `Esc` apre il menù con **Riprendi** e **Esci dal prototipo**.

Il prototipo non salva su disco: a ogni avvio si parte dal giorno 1.

## Struttura del progetto

```text
.
├── project.godot          # impostazioni del progetto: input, renderer Compatibility, finestra
├── icon.svg               # icona del progetto
├── README.md
├── scenes/
│   ├── main.tscn          # scena principale: mondo, giocatore, HUD
│   ├── player.tscn        # CharacterBody3D + testa + Camera3D
│   ├── hud.tscn           # CanvasLayer della HUD
│   └── customer.tscn      # nodo cliente (mesh costruite in codice)
├── scripts/
│   ├── game_state.gd      # regole e stato: denaro, inventario, timer, statistiche
│   ├── main.gd            # flusso di gioco: titolo, gioco, pausa, fine giornata
│   ├── player.gd          # movimento FPS, salto, corsa, sguardo col mouse
│   ├── station.gd         # base delle stazioni interattive
│   ├── ingredient_cabinet.gd   # armadio forniture
│   ├── workbench_station.gd    # banco da lavoro
│   ├── packaging_station.gd    # stazione d'imballaggio
│   ├── sales_counter.gd   # arrivo dei clienti, attesa, vendita
│   ├── customer.gd        # cliente stilizzato e fumetto
│   ├── world.gd           # stanza, luci, stazioni e arredi
│   ├── world_kit.gd       # materiali e helper per le mesh primitive
│   └── hud.gd             # HUD e overlay costruiti in codice
├── tests/
│   └── smoke_test.gd      # test automatico di fumo (72 controlli)
└── screenshots/           # schermate reali del prototipo
```

## Verifica eseguita

Il progetto è stato controllato con Godot 4.8 stabile:

```bash
# Importazione degli asset e controllo degli script
godot --headless --path . --import

# Test di fumo: stato, input, movimento, stazioni, crafting, vendita, pausa e fine giornata
godot --headless --path . --fixed-fps 60 --script res://tests/smoke_test.gd
```

Risultato: importazione senza errori, avvio della scena principale senza errori di script e **72 controlli su 72 superati** nel test di fumo. Le schermate in `screenshots/` sono state generate dalla scena reale con il renderer Compatibility e OpenGL software (Mesa llvmpipe).

## Scelte tecniche

- **Renderer Compatibility** (`gl_compatibility`) e finestra 1280×720 con stretch `canvas_items` / `expand`, per girare anche su PC modesti.
- Input mappati su tasti fisici (`W`, `S`, `A`, `D`, `Spazio`, `Shift`, `E`, `Esc`) in `project.godot`.
- UI interamente in codice in `scripts/hud.gd`, con i controlli di Godot e il font di fallback del motore: nessun font esterno.
- Nessun plugin e nessun asset binario: personaggi, stanze, lanterne e oggetti sono solo mesh primitive (box, cilindri, sfere, capsule, tori) e materiali creati in GDScript.
- Il mondo è diviso tra `world_kit.gd` (materiali e helper per costruire le mesh) e `world.gd` (layout della stanza, luci, stazioni, porta, orologio e decorazioni).
- Il prototipo è volutamente un piccolo "vertical slice": una stanza, una ricetta, un tipo di cliente, una giornata da 2 minuti.
