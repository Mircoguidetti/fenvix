Esito: NON PULITO. 0 / 1 / 5 / 5

# gstack plan-eng-review, giro 1, su `../PIANO.md` (23/12/2026)

Voti: critici / alti / medi / bassi. Modo ridotto: gli script di gstack non sono installati, quindi niente telemetria e niente registro delle revisioni. Dove la skill farebbe una domanda, qui c'è la correzione proposta.
Percorsi brevi: `CC` = `lab/rtl-fpga/corsia-calendario/calendario_corsia.py`, `R4` = `lab/rtl-fpga/compilatore-v4/registri4.py`, `ISA5` = `docs/rtl-fpga/corsia-v4/prova/corsia_isa.py`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato leggendo il codice:** contratto CORSIA-v4 e ISA-v4, compilatore v4, calendario con la corsia (Python e C++), `con_catene`, controlli K1-K12, interprete `isa` = 5, confronto della fase 1.
- **Verificato con programmi miei** (`/tmp/rev-eng/`: `f1.py`, `f2.py`, `f3_f8.py`; ognuno sotto il minuto): rilievi 2, 3, 7, 8, 9. Gli altri sono provati con file e riga. Il PicoRV32 in FNX-IR l'ho copiato da un file già presente in `/tmp/rev01b/`, non rifatto dal Verilog.
- **NON verificato:** Rocket piccolo non l'ho compilato (gli strumenti non sono installati qui): per lui uso i numeri già pubblicati. Non ho provato la stima di 5 ore né la memoria sotto 4 GB.
- **Controllato e a posto:** lettura dal ciclo 33 per un ingresso che va nella corsia; `XSEND` della corsia che finisce a t + L; K12; `Rd` = `Rnd` = 0; costanti in `init` anche se 0; numeri citati (597, 1.517, 694, 783, 1.851, 621.533, circa 3 s per Vcycle); posto dove gira (§5), 0 €.

## Scelta di fondo
Il piano è della misura giusta: una FPGA, file separati, niente di altri cambia. Non propongo di tagliare. I problemi sono nelle prove e in quattro pezzi "com'è" che così non funzionano.

## Rilievi

### 1. ALTO. P7 passa anche se il programma sbaglia i bit che dipendono da X
- **Prova:** `fase1/banco/confronto.py` confronta solo `(vi ^ s0[n]) & mm`, dove `mm` toglie i bit diversi fra i due Verilator. Sul Rocket piccolo i bit-ciclo confrontati sono 204.700.702, quelli liberi 4.844.803.298: **il 4,05%** (`fase1/risultati/copertura-stretta.txt` r. 3). 156 nomi non sono mai confrontati (`rocket-piccolo-programma.txt`). Sul PicoRV32 il 93,70%.
- **Controesempio:** un programma che scrive sempre un valore sbagliato in `ldut/clint_domain/clint/timecmp_0` (uno dei 156) passa P7. Nella fase 1 quei bit erano dell'interprete; qui il nostro programma prende il suo posto e nessuno li guarda.
- **Che cosa lo limita:** il controllo dei nomi del §3.9 (b) dovrebbe prenderlo, ma è codice nuovo e P7 serve proprio a non fidarsi. P6 sui chip non aiuta (rilievo 4).
- **Correzione:** nello stesso ciclo di P7 far girare anche l'interprete del FNX-IR e confrontare **tutti** i bit di stato e uscite con il nostro programma; Verilator resta com'è. Passare anche le liste `mai-stretti` della fase 1: un nome nuovo ferma la prova.

### 2. MEDIO. `registri4.scegli` "com'è" conta la corsia come un core normale e scarta il seme
- **Prova:** `R4` r. 55-56 e 93-94 mette ogni `invio` in `vn[z.dest]`, poi `if up > Rp or un > Rn ...: fuori.append(c)` per tutti i core, corsia compresa. Ma la corsia ha 8 banchi di arrivi da 256, non `Rn` = 256 in tutto.
- **Programma** (`f1.py`, calendario con banchi e `con_catene`): PicoRV32: 175 arrivi, sta. Quattro PicoRV32 insieme: 441 arrivi, `fuori = [64]` (64 è la corsia), mentre il banco vero più pieno è 56 su 256. Sette: 585, fuori, banco più pieno 74.
- **Rocket piccolo:** i banchi 0-7 usano 73-74 registri l'uno, 587 in tutto (`riporti-corsia/risultati/rimisura/sr1_k64_Lf4_s4.json`). Oltre 256: mi aspetto che ogni seme venga scartato e che C5a si fermi (STIMATO, non compilato).
- **Correzione:** dare a `scegli` una copia del piano senza i nodi, le copie, i padroni e le costanti della corsia, tenendo gli `invio` dalla corsia ai core. Prova: un caso con più di 256 arrivi vivi nella corsia.

### 3. MEDIO. `affina` "col nostro calendario al posto del suo" perde `XRCV` e `XSEND`
- **Prova:** `CC` r. 411: a ogni passo il grafo si rifà con `piano_senza_calendario`, cioè `calendario.pianifica`. `f2.py` sul PicoRV32: i tipi di nodo sono solo `op`, `invio`, `scrivi`, `copia`; i 20 posti di parole di ingresso valgono come già pronti e le 28 parole di uscita non hanno un `XSEND`.
- Quindi cambiare solo il calendario non basta: dal primo passo la ricerca ottimizza un altro programma, e il VCPL può sembrare più corto. È quello che il §3.2 vuole evitare.
- **Correzione:** scrivere nel §2 le funzioni da sostituire: `piano_senza_calendario`, `calendario_lista`, `divisione_con_corsia` (con `con_catene`), `Regole.durata`. Prova: nel piano finale un `XRCV` per ogni parola e core che la legge e un `XSEND` per ogni parola di uscita.

### 4. MEDIO. P6 sul Rocket confronta solo cicli di reset
- **Prova:** P6 usa "i primi 20 cicli dei due chip". Il reset del Rocket dura 20 cicli: `prova_rocket.py` r. 96 (`--reset`, 20) e `rocket_piccolo.py` r. 27 (`c < 20`). Il PicoRV32 ha `RESET = 8`: restano 12 cicli.
- Lo stesso vale per i 20 Vcycle di P8 se partono dall'inizio: il piano non dice da dove partono.
- **Correzione:** 20 cicli presi a metà corsa (esempio: stato dell'interprete al ciclo 5.000 caricato in tutti e due) più 20 con stato a caso. Lo stesso per P8.

### 5. MEDIO. P7 sul Rocket con 12.000 cicli non può dare il valore finale della fase 1
- **Prova:** `prova_rocket.py` r. 141 fa un secondo reset a `cicli // 2`. Con 12.000 cicli è al 6.000: ognuna delle due corse ha al più 5.980 cicli, e il programma scrive la fine quando `mcycle` è 10.692. La fase 1 ne ha usati 24.000. I 12.000 del compilatore v4 hanno un reset solo (`rocket_piccolo.py` r. 27).
- **Correzione:** 24.000 cicli con il banco della fase 1 (772 s MISURATI là per il confronto, più il nostro programma), oppure 12.000 con un reset solo, scritto nel piano. Consiglio il primo: prova anche il reset a metà corsa.

### 6. MEDIO. Il calendario in C++ esiste già e il piano non lo dice
- **Prova:** `lab/rtl-fpga/corsia-lr10/corsia.cpp` ha già grafo, calendario, banchi, porte, `migliora`, passi della ricerca e catene intere; 413.523 nodi uguali al Python (`docs/rtl-fpga/corsia-lr10/gstack/07-review-giro4.md` r. 8). `../PIANO-v4.md` r. 496 lo cita: "in due programmi uguali (Python e C++)". Il §2 nomina solo il Python e il §3.4 dice "riscritte in C++".
- **Correzione:** partire da `corsia.cpp` (copia in `schedule.cpp`) e aggiungere `XRCV`, `XSEND`, K12, la fine a t + L e L come opzione (oggi `const int L = 14`, r. 30; P2 vuole L a caso). Se si riscrive, scrivere perché.

### 7. BASSO. `--no-lane` viene rifiutato dal controllo (a) del §3.9
- **Prova:** `f3_f8.py`: un programma `isa` = 4 dato a `modello_v5.Programma` dà "K1: isa 5, V = 1, zone doppie"; senza `Lf` dà "K1: parametro Lf mancante".
- **Correzione:** per `isa` = 4 usare `modello_v4.Programma` e `carica4.Caricatore`, più il controllo dei riporti sulle parole, che la v4 non ha come K10.

### 8. BASSO. "Eseguire in ordine di ciclo dà lo stesso risultato" non basta (P6)
- **Prova:** K9 (`ISA5` r. 222) guarda solo le scritture con ciclo minore: leggere nello stesso ciclo in cui un altro posto riscrive è ammesso, e si deve leggere il valore vecchio (CORSIA §3, r. 58). `f3_f8.py`: posto 0 riscrive il registro al ciclo 40, posto 1 lo legge al ciclo 40. Il programma passa i controlli, il modello legge 111; un esecutore che scrive subito legge 222.
- P6 di solito lo prende, ma il piano dà la regola sbagliata a chi scrive il codice.
- **Correzione:** scrivere "in ogni ciclo prima tutte le letture, di tutti i core e i posti, poi le scritture", e un caso fatto a mano in P6.

### 9. BASSO. `migliora` e `insieme_veloce` non conoscono i nodi nuovi
- **Prova:** `CC` r. 227-231: `Regole.durata` dà a un `XSEND` della corsia Lf = 4, non L = 14. `f2.py`: `XSEND` a 100 (fine vera 114) e istruzione normale a 95 (fine 109): `catena_critica` segue la seconda. `luce-giro4/corsia/corsia.py` r. 42 e 231: `CALCOLO_NO` non ha `xrcv`, quindi la scelta può mettere nella corsia un `XRCV`, che poi si toglie.
- Il programma resta giusto; la ricerca spinge i nodi sbagliati.
- **Correzione:** `durata` a L per l'`XSEND` della corsia; `xrcv` e `xsend` fuori dai candidati.

### 10. BASSO. P7 non chiede riporti a 1 nella corsia
- **Prova:** `../PIANO-v4.md` r. 510-511: "nelle corse contro Verilator si usano anche valori che fanno nascere il riporto: se il riporto vale 0, l'errore non si vede". P7 dice solo "si scrive quanti": con 0 passa.
- **Correzione:** P7 non passa se il conto è 0 su un chip che ha catene nella corsia.

### 11. BASSO. P4 in 10 minuti è una stima troppo corta
- **Prova:** nel compilatore v4 la prova uguale (`mutants`: ogni condizione, costante, segno) chiede "circa un'ora" (`compilatore-v4/LEGGIMI.md` r. 74). Qui si aggiunge un file C++ da ricompilare a ogni cambio.
- **Correzione:** stimare un'ora, dividerla in pezzi con il risultato salvato dopo ogni pezzo.

## Guasti possibili e chi li prende
| Guasto | Chi lo prende oggi | Dopo le correzioni |
| --- | --- | --- |
| Bit sbagliato in un registro sempre X | solo §3.9 (b) | anche P7 (ril. 1) |
| Corsia contata come core normale | si ferma, con un motivo falso | una prova apposta (ril. 2) |
| Ricerca su un grafo senza ingressi e uscite | nessuna prova del piano lo chiede | conto dei nodi (ril. 3) |
| Lettura e scrittura nello stesso ciclo | P6, se capita | caso a mano (ril. 8) |

## Ordine di lavoro
Va bene, con un cambio: prima `corsia.cpp` (ril. 6) e `scegli` senza corsia (ril. 2), poi il resto. Ingressi e uscite nel grafo prima della ricerca, non dopo.
**Fuori dal lavoro, giusto così:** più FPGA, rimedi dei registri, nuova misura del VCPL, lr10.

## GSTACK REVIEW REPORT
| Revisione | Giri | Stato | Rilievi |
| --- | --- | --- | --- |
| Eng Review | 1 | NON PULITO | 0 critici, 1 alto, 5 medi, 5 bassi |

**VERDICT:** correggere il rilievo 1 e i cinque medi nel piano, poi un altro giro. Registro non salvato (gstack non installato).

NO UNRESOLVED DECISIONS
