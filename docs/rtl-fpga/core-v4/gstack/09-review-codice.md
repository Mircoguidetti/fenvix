# Revisione del codice del core v4, giro 1 (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 5 MEDI, 3 BASSI, tutti con la prova. Nessuna correzione applicata.
Nessun programma accettato dal caricatore ha dato un risultato sbagliato sul core costruito come dicono le prove. I medi sono: un costo
di sintesi evitabile, due controlli che mancano al caricamento, due buchi delle prove.

- **Skill:** gstack 1.113.1.0, `review` in modalità "full review" con `--all-specialists`, letta da `/home/claude/garrytan/gstack/review/`.
- **Oggetto:** tutto `lab/rtl-fpga/core-v4/`, repo a `8efcf69f`, base `5b909354` (20 file, 4.534 righe).

## Cosa ha verificato / cosa NON ha verificato

- **Letto riga per riga:** i 6 file `.sv`, `fnx4.vlt`, `carica4.py`, `motore4.cpp/.py`, `banco4.cpp`, `rtl4.py`, `denso4.py`, `prove4.py`,
  `prove_modello.py`, `guasti4.py`, `chip4.py`. Letti anche contratto, tabella, progetto, `fnx_nodo.sv`, il banco N4 e i controlli
  statici di `modello_v4.py`.
- **Provato (MISURATO), script e copie in `/tmp/rev-cod-g1/`, non nel repo:**
  - le 129 prove di `guasti4.py` sull'RTL com'è: passano. Passano anche 128 (tutte meno `caso_rifiuti`) con registri e memorie accesi a
    valori a caso. `caso_rifiuti` lì fallisce per il conto del banco, che legge i puntatori prima dell'avvio: non è un errore del core;
  - ai limiti: 64 lotti in uscita con Q = 4, un lotto da 255 righe, corse da 400 Vcycle, 150 fermate di fila: giusto;
  - 12 guasti miei, oltre a quelli della lista. Tre presi. Cinque non presi sono in M4, M5 e B1. Gli altri quattro non presi non li conto:
    due non cambiano il risultato (margine dello scolo ridotto a DP + L; la consegna che non guarda il cambio di stato), uno rallenta e
    basta (credito perso se arriva insieme a una prenotazione), uno (due crediti insieme per lo stesso lotto) in 18 corse mie non è mai
    capitato e non so dire se può capitare;
  - `verilator --lint-only -Wall` su 3 misure (fino a 12 × 8, L = 14): solo bit non usati; nessun latch, nessuna larghezza sbagliata;
  - Yosys 0.72 (lo stesso di `fase3/aws/stima_yosys.sh`) su core, passo, raccolta e consegna: le memorie grandi diventano BRAM.
- **NON verificato:**
  - Vivado: non c'è. I numeri di sintesi sono di Yosys;
  - la frequenza. Una strada da guardare nella prima sintesi, che non conto come rilievo: BRAM dei passi → confronto con `ta` → `x_togli` →
    somma → indirizzo della coda in **ogni** core, tutto in un ciclo (`fnx4_raccolta.sv:65,86-91`, `fnx4_core.sv:298,301`). Il ritorno
    `x_testa` → scelta fra N core è un altro ciclo solo. I DP registri coprono `av` e `fine`, non questa strada;
  - `chip4.py`: letto, non eseguito. `guasti4.py` intero: stava già girando, non ho visto il suo esito;
  - `RISULTATI-core-v4.md` ha ancora i segnaposto `@PROVE@`, `@GUASTI@`, `@CHIP@`, `@REV@`: non è finito, non l'ho rivisto.
- **Cosa non ho fatto della skill:** gli specialisti li ho eseguiti io, uno dopo l'altro, senza lanciare agenti (richiesto). Il revisore
  esterno gira a parte: non ho letto il suo rapporto. Non ho scritto nei registri di gstack. Il controllo `gstack-review-precision gate`
  serve solo con almeno un critico.
- **Un comando bloccato:** volevo convertire l'RTL con `sv2v`, un programma scaricato da GitHub. Il controllo dei permessi ha negato
  l'esecuzione e non l'ho usato. Ho letto i sorgenti originali direttamente con Yosys, installato in `/tmp` con versione fissata.

## Specialisti

| Specialista | Esito |
| --- | --- |
| Passata critica (checklist) | nessun critico |
| testing, testing-reliability | M4, M5 |
| performance (area e tempi) | M1 |
| reliability | M2, M3 |
| state-machines (tipo di lotto × corsa × stato della FPGA × apertura) | nessun errore; B1 |
| api-contract (porta dell'host, tabelle) | M2, M3, B2 |
| security | nessun rilievo: comandi esterni a lista, nessun segreto |
| data-migration, design | non si applicano: niente dati da migrare, niente interfaccia |
| maintainability, simplification | B1, B3 |
| targeted (money, gate, auth, secret) | gate: M4, M5; il resto non si applica |
| cross-cutting, edge-case | nessun rilievo nuovo |

`Pre-Landing Review: 8 issues (0 critical, 8 informational)`. Gate edits: none (è tutto codice nuovo, nessun controllo allentato).

## Rilievi MEDI

### M1. La tabella delle funzioni diventa 512 registri per core invece di una memoria piccola
`rtl/fnx4_core.sv:201-204`, `rtl/fnx4_alu.sv:12`. `tab` passa intera da una porta (`input logic [15:0] tab [0:31]`): servono le 32 parole
insieme, quindi non può essere LUTRAM. Nella fase 3 la tabella e l'ALU stanno nello stesso modulo e il problema non c'è.

**Prova.** `synth_xilinx -flatten -family xcup` sul core, com'è e con la tabella spostata dentro `fnx4_alu`:

| | LUT di logica | LUT di memoria | FF | BRAM36 |
| --- | --- | --- | --- | --- |
| com'è | 1.841 | 476 | 872 | 21 |
| tabella nel modulo dell'ALU | 1.245 | 492 | 360 | 21 |

Sono 596 LUT e 512 FF in più per core; con 96 core circa 57.000 LUT e 49.000 FF. In Verilator non si vede.

**Correzione:** `tab` dentro `fnx4_alu`, con una porta di scrittura e una di lettura per l'host. Il blocco copiato dalla fase 3 non cambia.

### M2. Un core senza memoria accetta programmi con LLD e LST, e sbaglia in silenzio
`rtl/fnx4_core.sv:21` dice "il caricatore rifiuta LLD e LST su un core così". Non è vero: in `carica4.py` non c'è nessun controllo e
`MEM_MASK` non compare. Il banco della fase 3 invece lo controlla (`fase3/banco/banco.cpp:157-161`).

**Prova.** RTL con `MEM_MASK = 0`, programma denso con 4 LLD e 7 LST: caricatore "accettato", `controlla_misure` passato, nessun bit di
errore, poi `stato diverso, FPGA 0 core 1 memoria 30`. Nessuna prova costruisce un core senza memoria.

**Correzione:** dare la maschera al caricatore, rifiutare LLD, LST e memorie con un nome su quei core, e aggiungere una prova. Oppure
togliere il parametro finché non serve.

### M3. Il registro delle misure non dice le misure delle tabelle: un core più piccolo si carica e sbaglia
`rtl/fnx4_macchina.sv:217`, `modello/carica4.py:240-246`. Il registro porta solo L, NX, NY, W, CP. Il caricatore confronta CN, XF, NLOT,
NAG, NRAC, NCON e NRIGHE con le costanti `LIMITI` di Python, non con il core costruito. Progetto §2.7 vuole rifiutare quello che va
"oltre quelli costruiti", e §2.1 propone proprio tabelle da 1.024 voci invece di 4.096.

**Prova.** Caricatore con i suoi limiti normali; in tutti e due i casi `controlla_misure` passa:
- core costruito con `NRAC = 16`, 169 passi: `lotto 1 del Vcycle 0, parola 0: RTL 0, modello 23`;
- core costruito con `CN = 2`, 48 passi: `lotto 0 del Vcycle 0, parola 6: RTL 0, modello 1`.

**Correzione:** un secondo registro di sola lettura con queste misure (basta il logaritmo per le profondità), confrontato in
`controlla_misure`.

### M4. Le prove partono sempre da registri a zero: un reset che manca non si vede
`banco/rtl4.py:69` usa `--x-initial unique`, ma `banco/banco4.cpp:65` non chiama mai `randReset(2)`. Senza, Verilator mette tutto a zero e
l'opzione non serve a niente. Inoltre il reset si dà solo alla costruzione, mai dopo una corsa.

**Prova.** Tolto `riga <= '0` dal reset (`fnx4_raccolta.sv:170`):
- banco di oggi: 28 prove su 28 passano;
- con `ctx.randReset(2)` e un seme: preso alla prima prova, `riga fuori ordine in uscita`.

L'RTL di oggi passa anche con l'avvio a caso, quindi l'errore è solo nelle prove.

**Correzione:** `ctx.randReset(2); ctx.randSeed(seme)` nel costruttore di `Banco`, `pieno_max` contato solo a motore acceso, un guasto sul
reset nella lista, una prova con reset dopo una corsa e ricarica.

### M5. Tre core rotti passano le prove dei guasti
**a) Un guasto dichiarato "equivalente" non lo è.** `guasti4.py:171-172`: "lo scolo che non aspetta la raccolta ... Il controllo resta come
difesa". Il ragionamento vale per un'altra corsa, non per un **caricamento**. ISA §5.6 fa leggere all'host i conti del credito: a zero
vuol dire trasporto vuoto, e si riscrivono le tabelle.

**Prova.** 4 core, 192 parole in uscita, conti letti appena la FPGA è ferma:

| RTL | appena ferma | 400 cicli dopo |
| --- | --- | --- |
| com'è | 1, 1, 1 | 1, 1, 1 |
| senza `racc_vuota` (`fnx4_passo.sv:180`) | **0, 0, 0** | 1, 1, 1 |

Senza il controllo l'host vede "vuoto" con tre lotti che devono ancora partire. Le 129 prove passano lo stesso.

**b) Le prove non arrivano ai limiti dichiarati** (64 lotti, Q = 4, 255 righe):
- `FB = LB + 2` → `FB = LB` (`fnx4_raccolta.sv:39`, coda da 64 lotti invece di 256): passa le 129 prove dei guasti e i 1.620 casi interi
  di circuiti, densi, partenze, ingressi a flusso, uscite lunghe e senza pause di `prove4.py`. Un programma valido con 64 lotti in uscita e Q = 4 la blocca;
- `p_riga` ridotto a 3 bit (`fnx4_raccolta.sv:58`): passa le 129 prove. Un lotto da 255 righe dà parole sbagliate.

**Correzione:** correggere il commento, aggiungere i tre guasti e tre prove: conti letti appena ferma con la raccolta indietro, 64 lotti con
Q = 4 e porta lenta, un lotto da 255 righe.

## Rilievi BASSI

### B1. `avvio_q` nella consegna è inutile
`rtl/fnx4_consegna.sv:15,99-101`. Un avvio a motore fermo cambia sempre anche `stato`, allo stesso fronte (`fnx4_macchina.sv:80-82`,
`fnx4_passo.sv:159`): `stato != stato_q` e `avvio_q` si accendono insieme. **Prova:** tolto `avvio_q`, le 129 prove passano.
**Correzione:** togliere la porta `avvio` e il registro.

### B2. `NLOT` sopra 64 si costruisce e si blocca
`rtl/fnx4_passo.sv:56-58`, `modello/carica4.py:228,266`. Il numero di lotto ha 6 bit nelle tabelle: con `NLOT = 128` il campo `lv` prende
anche il bit 22, che è il tipo della voce. Il progetto dice "al più 64", ma né l'RTL né il caricatore lo controllano. **Prova:** programmi densi
con `NLOT = 128`: `macchina bloccata, in corsa`. **Correzione:** un controllo accanto a quello di `L` e `DP`, e lo stesso in `carica4.py`.

### B3. Pezzi morti e un rimando sbagliato
- `banco4.cpp:84` `c_buttabili`: mai usato;
- `motore4.cpp:53` `presente`: scritto e mai letto;
- `prove4.py:9` `import copy`: mai usato;
- `carica4.py:248` `memoria=True`: nessuno passa un altro valore;
- `motore4.cpp:6`: dice che si prova con `prove4.py`, invece è `prove_modello.py`.

**Prova:** ricerca dei nomi in tutta la cartella. **Correzione:** toglierli e correggere il rimando.

## Guasti dichiarati equivalenti

| Commento in `guasti4.py` | Giudizio |
| --- | --- |
| `rd` di LST e XSEND, `b` di XSEND che girano | equivalente: quei bit non li usa nessuno (lettura del codice) |
| XRCV con `par` invece di `s1_par` | equivalente con V = 1: serve una XRCV all'ultimo ciclo, vietata da t + L ≤ VCPL |
| `f_v` non azzerato all'avvio | equivalente con V = 1: la parola di ogni Vcycle chiuso è già tolta |
| lo scolo che non aspetta la raccolta | **non equivalente**: M5a |
