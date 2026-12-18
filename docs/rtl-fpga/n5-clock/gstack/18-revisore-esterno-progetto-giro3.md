# N5, revisore esterno del progetto, giro 3 (18/12/2026)

File letto: `docs/rtl-fpga/n5-clock/PROGETTO-n5.md` (ramo `claude/agenti`). Contesto: `PROVA-DIVISORE.md`,
`contratti/FNX-IR.md`, `fase1/banco/` (verilator.py, vlib.cpp, confronto.py), `fase1/fnxir/converti.py`.
Non ho letto gli altri file di `gstack/`. Nessun file del repo cambiato tranne questo. Programmi in `/tmp/rev18/`
(Verilator 5.054, `source /home/claude/strumenti/ambiente.sh`).

**Esito: NON PULITO** (0 critici, 1 alto, 1 medio).

## Cosa ho provato e cosa no

- **Provato (programma):** lo schema D3 + D6 + D11 scritto a mano (contatore `fnx_tick`, abilitazioni da tabella,
  `Rp`/`e` per il reset attivo basso, lettura `mux(e_ora, V, q)`, `next = mux(e_ora, V, mux(en, mux(R, V, d), q))`)
  contro Verilator copia 0 guidato come dice D9 (primo `eval` tutto a 0, ingressi e `eval` prima dei fronti, poi i
  livelli dei clock e `eval`, anche ai tick non attivi). Chip `/tmp/rev18/a/n5a.v`: due clock, salita e discesa,
  reset attivo basso su tre domini, reset attivo alto, memoria scritta in un dominio e letta in un altro.
  8 coppie di clock (2@0/2@0 cioè L = 2, 2@0/4@1, 4@1/6@2, 6@0/4@1, 4@0/8@3, 6@2/10@4, 2@0/6@2, 8@3/12@5) × 3 semi,
  reset che cambiano a caso ai tick attivi e partono a 0: **0 differenze** su uscite, registri e memoria. A ogni tick
  le abilitazioni da `fnx_tick` sono uguali al calendario (controllo `assert` nel programma). Guasto "reset subito
  al tick 0" (`e_ora = R`): 8 differenze, il confronto lo vede. Comando: `python3 /tmp/rev18/py/prova_a.py`.
- **Provato:** la copia 1 (`--x-initial unique`, `randReset(1)`) parte con le porte a 1 (`ca, cb, rst_n, d` =
  `1, 1, 1, 255`) e al primo `eval` con tutto a 0 fa un reset falso (`rb` = 0x21 nella copia 1, 0x0 nella copia 0).
  Comando: `python3 /tmp/rev18/py/prova_b.py`. Questo conferma quello che il piano scrive.
- **NON provato:** il convertitore nuovo (non esiste); `dpretet/async_fifo`; i bit X da `x-assign` al tick 0.

## Rilievi

### 1. ALTO — D9: con il tick 0 tutto stretto, il conteggio "mai stretti" non scatta più e un registro mai controllato dopo il tick 0 passa per controllato

Il piano (r. 108-111) dice: tick 0 stretto solo con la copia 0, maschera P1 dal tick 1; i registri toccati da un
fronte falso della copia 1 restano mascherati finché un fronte vero li riallinea; "il banco conta e stampa i bit-ciclo
stretti per nome, **come oggi**, e un nome mai stretto va dichiarato". Oggi (`confronto.py` r. 143, 152, 183, 195,
205) il conteggio somma tutti i cicli, tick 0 compreso, e `mai_stretti` = nomi con conteggio 0. Al tick 0 ogni bit
è stretto, quindi **ogni nome ha almeno la sua larghezza in bit stretti e `mai_stretti` è sempre vuoto**. La rete di
sicurezza che il piano mette per il suo limite non funziona.

Il caso non è solo X. Controesempio `/tmp/rev18/c/n5c.v`: `reg [7:0] q = 8'h12;` con reset asincrono attivo basso a
8'hED su `cb`, `ld = 0` (tiene il valore), `rst_n = 1` dal primo tick attivo (nessun reset vero). Verilator copia 0
dà `q = 0x12` per sempre (anche per lo standard X→1 non è un `negedge`: fonte IEEE 1800 §9.4.2, non riletta oggi).
La copia 1, per il reset falso all'avvio, dà `q = 0xED` per sempre: tutti gli 8 bit mascherati dal tick 1 alla fine,
e il primo fronte vero non li riallinea mai. Il convertitore v0 tiene il valore iniziale anche con il reset asincrono
(MISURATO: `p1.v` → `reg %3 q 8 18`), quindi la forma arriva al banco. Ho messo un guasto nel modello (`q = 0` dal
ciclo 3). Risultato (`python3 /tmp/rev18/py/prova_c.py`, 600 cicli attivi):

| Guasto nel modello | Regola | Differenze viste | bit stretti di `q` | `mai_stretti` |
|---|---|---|---|---|
| no | D9 (tick 0 tutto stretto) | 0 | 8 | `[]` |
| sì (q sbagliato per 597 cicli) | D9 | **0** | 8 | **`[]`** |
| sì | fase 1 (maschera anche al tick 0) | 0 | 0 | `['q', 'uscita o1']` |

Con la regola D9 il banco non vede l'errore **e** dice che tutti i nomi sono stati confrontati. Con la regola di oggi
non lo vede neanche, ma lo dichiara. Stessa cosa con un registro senza reset (`prova_b.py`, `acc <= acc ^ d`:
D9 `mai_stretti = []`, fase 1 `['acc', 'uscita o1']`).
Correzione proposta: contare i bit stretti per nome solo dal tick 1 (o a parte), e mettere tra i nomi da dichiarare
anche quelli stretti solo al tick 0. Aggiungere `n5c.v` ai guasti di T4.

### 2. MEDIO — D10: "con i valori di prima del fronte" non dice cosa fare quando ingressi e clock cambiano nella stessa `eval`, né come si vede un impulso fra due `eval` di clock

Il piano (r. 117-120) dice che il guscio passa gli ingressi "con i valori di prima del fronte" e si ferma se un reset
cambia fuori da un tick attivo. Verilator (`python3 /tmp/rev18/py/prova_g.py`, chip `n5c.v`, `ra <= ra + d`, reset
attivo basso a 0):
- **G1, stessa `eval`** (stile comune di un `main` C++: `rst_n = 1; d = 5; ca = 1; eval()`): Verilator dà `ra = 0x5`,
  cioè usa i valori **nuovi**. Se "prima del fronte" vuol dire i valori dell'`eval` di prima (`rst_n = 0`), il motore
  dà `0x0`. Il reset cambia a un tick attivo, quindi il controllo di D10 non si ferma: risultato diverso senza errore.
- **G2, impulso fra due `eval` di clock** (`rst_n = 0; eval(); rst_n = 1; eval();` senza cambiare clock): Verilator
  resetta, `ra = 0x7`. Un guscio che legge il reset solo ai fronti vede 1 e 1, nessun cambio: il motore dà `0xc`.
  Però il banco D9 cambia proprio gli ingressi in un'`eval` senza cambio di clock prima del fronte, e
  `tick_da_fronti()` è "provata nel banco D9": quindi il guscio deve accettare un cambio lì, ma solo uno e solo
  prima di un tick attivo. Il piano non lo scrive.
Il banco D9 cambia sempre gli ingressi in un'`eval` separata, quindi non può trovare nessuno dei due casi.
Medio e non alto perché il guscio non esiste: N5 scrive solo la regola e la funzione. Correzione proposta: scrivere
nella regola che gli ingressi validi a un fronte sono quelli dell'`eval` in cui il clock cambia (come Verilator),
che il guscio guarda ogni `eval` e si ferma se un reset cambia più di una volta fra due tick attivi o cambia in
un'`eval` che non è seguita da un tick attivo, e provare G1 e G2 nel banco D9 come guasti.

## Cose controllate e trovate giuste

- D2/D11: con 0 ≤ FASE < PERIODO/2 la formula dà 0 al tick -1. Quindi la regola "0 prima del tick 0" e la
  periodicità vanno d'accordo, e la tabella di `abbassa` su H dà gli stessi fronti del calendario per tutti i tick
  provati (assert in `prova_a.py`).
- D3: abilitazioni, memoria fra domini, L = 2 con salita e discesa dello stesso clock, primo tick attivo diverso da 0
  (fasi > 0): 0 differenze.
- D6: reset attivo basso partito a 0 senza fronte, poi impulsi ai tick attivi, su domini diversi (salita, discesa,
  altro clock), più un reset attivo alto: 0 differenze. Il guasto del tick 0 si vede.
- D9 copia 1: i fronti falsi riducono solo i bit stretti, non fanno accettare un valore sbagliato su un bit stretto
  (la copia 0 resta il riferimento). Il problema è solo il conteggio del rilievo 1.
