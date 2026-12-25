**Corsa: 0 critici, 0 alti, 0 medi, 1 basso. PULITO. Porta: 1 critico, 0 alti, 1 medio, 3 bassi. NON PULITO**

# Revisore esterno: corsa e porta di `lab/rtl-fpga/host-v4/` (25/12/2026)

**In breve.** La corsa regge: non ho trovato risultati sbagliati, blocchi, lotti o crediti persi. Il difetto grave è nella **lettura dello stato a macchina ferma**: se una scheda smette di rispondere dopo una corsa buona, registri, memorie e fotografie escono pieni di 1 e nessuno dà errore. Si corregge con un controllo di poche righe, che ho provato.

Parole: **OCL** è la strada dei registri, **DMA** quella dei blocchi lunghi; **banco** è la macchina finta delle prove; **guasto** è un errore messo apposta per vedere se le prove lo trovano.

## Cosa ha verificato / cosa NON ha verificato
- **Letti:** `cl.c`, `aws.c`, `run.c`, `backend.c`, `places.c`, `common.c`, gli include, `machines/cl.cpp`, `tests/cl.py`, `reset.py`, `faults.py`, `chip.py`, `runs.py`; quasi tutto `machines/model.cpp`; di `tests/map.py` solo il gruppo delle riletture; `fnxs_host.h`, `exchange_platform.c`, `state.c` e `run.c` del nucleo, il ponte `fnx4_cl.sv`, la shell finta della fase 3 e `memory.h`; `SCAMBIO.md`, `RISULTATI.md` §3, `CL.md` §4, ISA v4 §1-6; le funzioni BAR, DMA e memoria dell'SDK di AWS e la specifica della shell.
- **Provato in una copia:** esperimenti miei con una scheda che cade a macchina ferma (sulla CL intera in Verilator); 18 guasti miei, diversi da quelli di `faults.py`, più altri 3; 250 sequenze nuove sul modello (150 dai semi 700000 e, con la correzione proposta, 100 da 800000) e 20 sulla CL intera, sempre con la correzione: tutte giuste. Senza guasti le loro prove `cl`, `reset`, `runs` e `map` (gruppi `cl` e `rereads`) passano.
- **Nessun errore trovato** in: i 5 passi dell'azzeramento, i trasferimenti corti e `EINTR`, i codici di errore dell'SDK, l'apertura e la chiusura, più programmi di fila, la fermata, i crediti e il tempo massimo.
- **NON verificato:** la shell e la scheda vere; il driver `xdma` (i sorgenti non sono sulla macchina, quindi non so che cosa fa un segnale a metà di un trasferimento); 4-8 FPGA (le prove arrivano a 3); gli altri gruppi di `map.py`, `pico.py`, i sanitizer; il caricatore, fuori incarico. L'elenco intero di `faults.py` non l'ho rilanciato.

## Porta

### C1. CRITICO: a macchina ferma una scheda che non risponde dà valori sbagliati senza errore
**Dove:** `src/cl.c:96-104` (`cl_read`) e `src/backend.c:89-98` (`read_words`). Lo conto una volta sola, nella porta; la correzione più semplice sta in `backend.c`.

**Contratto:** `fnx_backend.h`: `read` dà 0 o un errore. La specifica della shell di AWS (`AWS_Shell_Interface_Specification.md`) dice che una lettura scaduta torna `0xFFFFFFFF` (r. 219 e 239) e che gli errori AXI non arrivano al PCIe: «All PCIe cycles are terminated with non-error responses» (r. 318). Quindi anche una lettura con il DMA può finire "bene" con tutti 1.

**Che cosa succede:** durante la corsa e il caricamento i tutti 1 sono riconosciuti. Nelle letture dello stato no: `cl_read` li passa così come sono, e `read_words` taglia la parola da 64 a 32 bit, cioè butta proprio i bit che lo direbbero. Il controllo della larghezza del nucleo salva solo i nomi che non riempiono le loro parole da 16 bit.

**Prova 1, registri con l'OCL, banco com'è.** Programma `two counters`, 2 FPGA, 5 cicli giusti, poi cade la scheda 1:
```
two counters FPGAs 2 true: {'q': 5, 'p': 65531} cycle 5
card 1 has fallen off; read: {'q': 5, 'p': 65535} -> no error
snapshot taken and saved -> no error
another program, AFI loaded again, restore from the file -> no error: {'q': 123, 'p': 65535} cycle 5
3 more cycles: (0, 3, 0, -1) {'q': 126, 'p': 65532}
```
(`q` = 123 è un deposito mio.) La fotografia sbagliata finisce in un file valido, e un altro programma riparte da lì.
In questa prova la scheda torna viva prima della chiusura. Se resta morta, `fnx_cl_close` alla fine dice che non si ferma, ma i valori sono già stati dati.

**Prova 2, memorie con il DMA.** Nel banco ho fatto rispondere alla scheda caduta quello che dice AWS (chiamata riuscita, dati a 1):
```
m0_0 true ['0x0', '0x0', '0x0', '0x0'] got ['0xffff', '0xffff', '0xffff', '0xffff']
m0_1 true ['0x0', '0x0', '0x0', '0x0'] got ['0xffff', '0xffff', '0xffff', '0xffff']
snapshot of 2 registers and {'m0_0': 16, 'm0_1': 32} saved, no error
restored: {'r0': '0xffff', 'r1': '0xffff'} ['0xffff', '0xffff', '0xffff']
```
Poi la scheda torna a rispondere, il lavoro continua e la chiusura riesce: nessuno se ne accorge mai.

**Conseguenza:** un risultato finale o una fotografia sbagliati, dati per buoni.

**Correzione proposta, provata in una copia:** in `read_words`, se `w[q] >> 17` non è 0 si torna `FNXRT_EMACHINE` con FPGA e indirizzo. Una parola di stato di un core ha al più 17 bit (`fnx4_core.sv` r. 353-356 in `cl-v4-exchange/rtl`), quindi nessun valore buono viene rifiutato, e non costa accessi in più. Con questa riga la prova 1 dà `FPGA 1: 0xffffffffffffffff read at 0x10025a: it does not answer`, anche la prova 2 si ferma con un errore, e 20 sequenze sulla CL e 100 sul modello restano giuste. Guardare solo gli errori della porta dopo la lettura **non basta**: se scade una sola lettura del DMA, la scheda all'OCL risponde ancora.

### M1. MEDIO: il banco nasconde C1 e le prove non guardano le letture fallite
**Dove:** `machines/cl.cpp:246`, `tests/cl.py` (`dead_load` r. 228 e i casi `DEAD`).
**Che cosa non va:** per una scheda caduta il banco fa fallire il DMA con `EIO`; per AWS la lettura può riuscire con tutti 1. E le prove fanno cadere la scheda solo durante una corsa o un caricamento, mai prima di una lettura dello stato.
**Prova:** guasto mio in `cl.c:101-102`: se il DMA in lettura fallisce, riempie tutto di 1 e va avanti senza errore. Esito di `cl.py`, 16 sequenze: `MISSED cl mine2 reads never checked: RIGHT`.
**Conseguenza:** la correzione di C1 potrebbe rompersi senza che nessuno lo veda.
**Correzione:** nel banco, scheda caduta = DMA riuscito con tutti 1, oltre al caso `EIO`; un'azione nuova che fa cadere la scheda a macchina ferma e poi legge un registro, una memoria e una fotografia: tutti devono dare errore. In `faults.py`, il guasto "senza il controllo".

### B1. BASSO: ricaricare l'AFI dopo una scheda che non si ferma non è mai provato, e il banco non ci riesce
**Dove:** `machines/cl.cpp:84` (`load_afi`). È la via d'uscita che i messaggi della libreria consigliano («load the AFI again»).
**Prova:** scheda caduta, chiusura, AFI ricaricata, apertura: `open: 5 FPGAs that do not stop, load their AFI again: slot 1`. Se `load_afi` butta le risposte rimaste nella memoria finta (`q = Memory::Port()`), l'apertura dà 0. **La libreria è giusta, il banco no.** Le prove ricaricano l'AFI solo dopo una chiusura pulita.
**Correzione:** quella riga in `load_afi`, e il caso fra le prove.

### B2. BASSO: nessuna prova vede se le riletture dell'host non si contano
**Dove:** `src/cl.c:161`. `PIANO.md` §4.7 vuole la somma del registro 22 e del conto dell'host.
**Prova:** con `*n = 0;` al posto di `*n = c->xs.host.rereads;` passano sia `map.py` (`cl`, `rereads`) sia `cl.py`: `MISSED` tutte e due.
**Correzione:** nel gruppo `rereads`, un caso in cui rilegge solo l'host, confrontato con il suo contatore.

### B3. BASSO: la prova 4 non vede se si azzerano solo le FPGA usate
**Dove:** `src/cl.c:194-201`, `tests/reset.py`. `RISULTATI.md` §3 dice «su ogni FPGA», e il codice lo fa.
**Prova:** con i passi 2 e 3 solo sulle FPGA del programma, o il solo `rst`, `reset.py` (6 casi) dice `RIGHT`. Oggi non fa danno: chi apre dopo rifà l'azzeramento.
**Correzione:** guardare nel banco che ogni FPGA con lo scambio abbia avuto il suo 1 e il suo 0 in 0x30; oppure scriverlo fra i guasti che non si vedono.

## Corsa

### B4. BASSO: l'ordine "prima j, poi lo stato" non è coperto da nessuna prova e non è scritto fra i guasti che non si vedono
**Dove:** `src/run.c:194-195`. `PIANO.md` §4.4 lo chiede in grassetto, e il commento nel codice dice perché.
**Prova:** scambiate le due letture, `runs.py` dice `RIGHT` con 160 e con 700 sequenze. Il codice è giusto.
**Correzione:** un caso apposta nel modello (N = 1, una FPGA che non dice niente all'host e parte in ritardo), o una riga nell'elenco di `faults.py`.

## I guasti miei
Primo elenco, 18 guasti: **12 visti, 6 no.**
- **Visti:** errori guardati solo nella FPGA 0 (della CL e della macchina), `EINTR` in lettura, coda di lettura dello slot 0, chiamate da 16 KB, apertura fallita senza chiusura, registri rifiutati contati dall'inizio, maschera ignorata, ciclo scritto solo nella FPGA 0, crediti non azzerati al caricamento, tempo scaduto mai dimenticato, cicli vecchi nei posti dopo una corsa andata male.
- **Non visti, spiegati sopra:** riletture dell'host (B2), azzeramento delle sole FPGA usate (B3), ordine fra j e stato (B4).
- **Non visti, ma non cambiano niente:** il tempo del banco dopo un gruppo (lo riscrive già la fine del giro, `run.c`, `if (r->busy)`) e il riporto tolto dalle letture (ISA §2.5: non si conserva).
- **Non deciso:** il numero di ciclo dei lotti tagliato a 16 bit, non visto in 16 sequenze di `cl.py`. Per vederlo serve un ciclo oltre 65.535, che capita di rado; la prova più lunga (80 sequenze) ha superato il tempo massimo. Non lo conto come rilievo.

Altri 3 guasti, lanciati dopo: le letture fallite (M1), il solo `rst` (B3) e di nuovo le riletture dell'host, questa volta con `cl.py` (B2). Nessuno visto.
