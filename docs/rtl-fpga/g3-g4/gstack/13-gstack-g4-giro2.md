# Revisione gstack `review` (full review, tutti gli specialisti) di G4, giro 2 (commit c124da5e)

**Verdetto: PULITO** (0 CRITICO, 0 ALTO, 4 MEDIO, 1 BASSO).
Il risultato di G4 è vero. L'ho provato anche con un banco più severo del loro, e i due gusci dei Rocket restano uguali al chip. L'ALTO del giro 1 è corretto. I 4 MEDI sono: una frase falsa sugli ingressi capovolti, un percorso del Rocket grande mai provato e non scritto, lo script che riusa un guscio vecchio senza dirlo, una frase superata nella consegna di G1-G2.

PR type: mixed (script, banco, Python, Scala, documenti). Ho applicato da solo checklist e specialisti, senza altri agenti.
- Eseguito `gstack-gate-diff b2bde0de`: listed=0, nessun controllo segnalato. Gate edits: nessuno; dalla lettura del diff i controlli sono solo più severi.
- Non eseguiti: Codex, log, telemetria, aggiornamento (vietati o fuori dal compito); `gstack-review-precision gate` (serve solo con CRITICAL >= 1).

## Cosa ha verificato / cosa NON ha verificato
**Verificato (comandi eseguiti, file in `/tmp/rev53/gstack`):**
- **Rocket piccolo rifatto con `prova_g4.sh`** su `gen/` e `src/` di s5 (`oldgen.out`): 21.532 cicli, 0 diversi; ritardo 21.347; bit rotto solo in 3000 e 3001; mute 21.287; exit 0. Sono i numeri del documento.
- **ALTO del giro 1:** cartella con i file della corsa buona e un guscio che non si costruisce, nella parte che P0 non legge. Ora dà `wrapper: DID NOT RUN` ed `exit 1` (`stale.out`).
- **Banco più severo** (`x/tb_hard.sv`, `x/tb_hardbig.sv`): variano anche i 14 ingressi che il loro banco tiene fissi, scritture a più parole dalla porta d'ingresso, risposte d'errore dalle periferiche; nel grande anche letture su tutti i 64 KB. Guscio uguale al chip: piccolo 21.525 cicli, grande 24.216 cicli (`cmp`, nessuna differenza).
- **Guscio piccolo con `+define+FNX_OTHER_SIMULATOR`**, cioè il testo che legge P0, eseguito in Verilator: uguale al chip (`x/other.cycles`).
- **Ingressi uno alla volta sul chip grande:** `mem_r_valid` 23.313 cicli, `mem_r_bits_id` 7, `mem_b_valid` 0, `mem_b_bits_id` 0. La frase del documento è vera.
- **P0** rifatto sui tre gusci: 0 / 0. PicoRV32: 7 errori senza il modulo in cima, 22 senza la macro. **P1** rifatto sul piccolo: ok, e la libreria cattiva è fermata.
- **File nel repo:** `piccolo.txt` e `grande.txt` sono identici a `g4.out` di s5 e b5; `pico.txt` è `prova_pico.txt` più P0 e P1. I bit fermi sono 95 su 288 e 167 su 488.
- **`misura_testo_convertitore.sh`** rifatto: 282 MB, 39 stampe, non finito in 100 s. È poco sotto l'intervallo scritto (300-650 MB, 2 corse); la conclusione non cambia.

**NON verificato:** `genera.py` sui Rocket e `prova_pico.sh` (vietati dal brief; letti i file); il passaggio Scala/FIRRTL; il Rocket grande con lo script intero (rifatto il chip, e il guscio con il mio banco); un simulatore diverso da Verilator; i 14 GB del limite 1 (il documento dice già "misura non salvata").

## Risposte alle 4 domande
1. **La prova è abbastanza forte?** Sì per il risultato: uscite tutte nel vettore, codici d'uscita controllati, file delle corse vecchie cancellati. Restano due buchi di copertura (M1, M2) e il guscio vecchio riusato (M3).
2. **P0 e P1 sono quelli del piano?** Sì. La macro e il modulo in cima ora sono scritti nei risultati (sezione "Come" e limite 4). Il testo letto da P0, eseguito, dà le stesse uscite.
3. **Numeri e frasi?** Veri quelli controllati, tranne "capovolge gli ingressi ... meno clock e reset" (M1) e i 3 minuti di PicoRV32 (B1). Manca un limite (M2).
4. **Correzioni del giro 1?** Tutte fatte, tranne quella sugli ingressi capovolti, fatta in parte (M1). Le consegne sono giuste, tranne una frase superata (M4).

## Rilievi

### M1. MEDIO: 14 ingressi dei Rocket non cambiano mai, e il documento dice che si capovolgono tutti
**Causa:** `lab/rtl-fpga/g4/tb_rocket.sv`, righe 119-123: `front_aw_bits_len/size/burst/lock/cache/prot/qos`, `front_ar_bits_size/burst/lock/cache/prot/qos`, `front_w_bits_last` sono costanti (43 bit), senza `turn`. Inoltre `mmio_*_bits_resp` e `mem_*_bits_resp` (riga 41) ai fronti valgono sempre 0.

Frasi false: `RISULTATI-g4.md`, "Come" ("a metà di ogni ciclo il banco capovolge gli ingressi ... e poi tutti insieme, meno clock e reset") e riga del giro 1 ("capovolge tutti gli ingressi"); `tb_rocket.sv`, riga 7. Il limite 6 parla solo delle uscite.

**Prova:** guscio piccolo sbagliato apposta (`x/unconnected.sv`): nella chiamata al motore quei 14 ingressi e le 2 risposte `mmio` sono sostituiti da costanti, cioè scollegati.
```
banco di G4:     21532 cycles, edge 2f490e2aeba422d4 turn 01a614ba40e541d4 -> file uguale al chip
banco più severo: 21416 righe diverse dal chip
```
Non è ALTO perché il guscio vero, con il banco più severo, è uguale al chip su tutti e due i Rocket.

**Correzione minima:** scrivere nel limite 6 i 14 ingressi fissi e le risposte sempre 0 ai fronti, e correggere le tre frasi. Meglio: farli variare nel banco, circa 15 righe (vedi `x/tb_hard.sv`; con quei cambi il programma finisce lo stesso).

### M2. MEDIO: il Rocket grande non scrive mai una riga di cache in memoria, e non c'è scritto
**Causa:** `tb_rocket.sv`, riga 198: le letture dalla porta d'ingresso toccano solo il primo KB, quindi nessuna riga modificata esce dalla cache. Nel limite 6, `mem_w_bits_last` è fra i 167 bit fermi, ma l'elenco nomina solo campi fissi, bit alti e 4 segnali sempre pronti.

**Prova** (`x/probe_big.log`, chip grande, stesse righe della loro corsa):
```
PROBE mem write beats 130, with last=0 0; mem aw accepted 130, with len!=0 0
```
Tutte le 130 scritture in memoria sono di una parola sola. Un guscio con `mem_w_bits_last` fisso a 1 passerebbe. Con letture su tutti i 64 KB (`x/hardbig_chip.log`) le scritture a più parole sono 77, con 89 parole non ultime, e il guscio vero è uguale al chip.

**Correzione minima:** in riga 198 `& 15` diventa `& 1023` per il grande (sola lettura: il programma dà ancora il valore giusto 2 volte). Oppure scrivere il limite.

### M3. MEDIO: `prova_g4.sh` riusa un guscio vecchio senza dirlo, anche se `genera.py` è cambiato
**Causa:** `lab/rtl-fpga/g4/prova_g4.sh`, riga 36: se `gen/guscio_FnxRocketPorte.txt` c'è, `genera.py` non parte. Lo stesso per `src/` alla riga 25. Niente lo scrive nell'uscita.

**Prova:** copia della cartella `lab/rtl-fpga` con `genera.py` sostituito da `raise SystemExit("genera.py: broken on purpose")`, lanciata su una cartella con un `gen/` già fatto (`oldgen.out`):
```
P0 FnxRocketPorte: errors 0, unknown system functions 0 -> ok
wrapper: 21532 cycles, 0 with another hash than the chip ...
exit 0
```
Chi cambia `genera.py` e rilancia nella stessa cartella legge "uguale" su un guscio del codice di prima. Le corse consegnate non ne sono toccate: i `gen/` sono stati fatti dalle 02:11 in poi, dopo l'ultimo commit su `genera.py` (02:10:11).

**Correzione minima:** scrivere nella cartella lo sha256 di `genera.py`, `cone.py`, `directives.py` e `chip_sync.sv` quando si fa il guscio, e fermarsi se è diverso. Almeno stampare `gen/ reused, made at ...`.

### M4. MEDIO: `CONSEGNA-chiusura.md` dice "Unico caso noto con un valore diverso senza messaggio", ma G3 ne ha scritti altri che valgono anche per G1-G2
**Causa:** `docs/rtl-fpga/g1-g2/CONSEGNA-chiusura.md`, prima riga di "Limiti da sapere", non aggiornata mentre le righe sotto sì. Neanche `g3-g4/CONSEGNA.md` li nomina.

**Prova** (`RISULTATI-g3.md`, "Limiti"):
- limite 1, ingresso cambiato con `=` proprio al fronte: "può dare altri **valori** ... C'era già in G1-G2, con le sole uscite a registro";
- limite 4, due uscite a registro in catena con `force` e `release`: "Resta senza messaggio una forma rara, che c'è anche senza uscite calcolate".

Chi legge la consegna crede che il caso sia uno solo.

**Correzione minima:** togliere "Unico" e aggiungere "vedi anche `g3-g4/RISULTATI-g3.md`, limiti 1 e 4"; la stessa riga in `g3-g4/CONSEGNA.md`.

### B1. BASSO: "3 minuti su PicoRV32" è il tempo senza il confronto a ingressi a caso
**Causa:** `RISULTATI-g4.md`, limite 5.
**Prova:** i 3m21,9s vengono dalla corsa in `/tmp/g3/g4/pico`, il cui resoconto dice "NON FATTO, --senza-confronto". Nella corsa consegnata (`/tmp/g3/pico2`), con il confronto, la versione a 2 FPGA va dalle 02:50:25 alle 02:56:41 (ore di `genera-F1.log` e `genera-F2.log`), cioè 6 min 16 s. Il carico della macchina in quel momento non lo so.
**Correzione:** "3 minuti su PicoRV32 senza il confronto a ingressi a caso, circa 6 con il confronto e 2 FPGA".

## I rilievi del giro 1, uno per uno
| Rilievo (`gstack/11` e `12`) | Stato |
|---|---|
| ALTO, file di una corsa vecchia | corretto e riprovato; resta il guscio vecchio (M3) |
| PicoRV32: confronto e P0 su gusci diversi | corretto: P0, P1 e confronto su `/tmp/g3/pico2/gen` |
| Ingressi dello stesso ciclo non provati | corretto per i 4 ingressi che contano; "tutti" non è vero (M1) |
| Letture dalle periferiche mai fatte | corretto: `mute` trovato, 21.287 e 23.879 cicli |
| Modulo in cima, confronto a caso, causa dei 22 errori, momenti di lettura di PicoRV32 | corretti nel testo |
| 14 GB senza misura, uscite non nel repo, `want` vuoto, uscita tagliata | corretti |

## Specialisti
- **Testing, reliability, cross-cutting:** M1, M2, M3.
- **Maintainability, documenti:** M4, B1.
- **Security:** nessuna chiave o token nel diff (ricerca fatta). **Performance, API, simplification:** nessun rilievo provato.
- **Data migration, state machines:** non applicabili.
