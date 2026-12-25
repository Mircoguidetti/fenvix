**Corsa: 0 critici, 0 alti, 0 medi, 1 bassi. PULITO. Porta: 1 critici, 0 alti, 1 medi, 2 bassi. NON PULITO**

# Revisione della corsa e della porta, secondo giro, 25/12/2026

Skill gstack `review`, revisione completa in sola lettura. Codice al commit 484d4f48, provato in una copia fuori dal repository. Qui ho scritto solo questo file.

**Risposta breve**
- **I rilievi del giro 1** sono chiusi tutti e dieci. L'ho visto rimettendo i guasti. Di `05b` B3 resta fuori una metà che non fa danno (B1).
- **Corsa:** nessun valore sbagliato e nessun blocco. Resta una riga del piano rimasta indietro.
- **Porta:** il critico del giro 1 è chiuso per le **letture**, ma lo stesso caso c'è nelle **scritture**. Un deposito piccolo su una scheda che in quel momento non risponde si perde, e la libreria dice "tutto bene" (C1).
- **Prove:** la nuova prova delle schede cadute a volte accusa una libreria giusta (M1).

Parole: **OCL** è la strada dei registri, **DMA** quella dei blocchi lunghi, **banco** è la macchina finta delle prove, **guasto** è un errore messo apposta.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato con prove:**
  - gli 11 guasti nuovi o vicini ai rilievi del giro 1, con `faults.py`;
  - 10 guasti miei nella libreria, uno nel circuito e uno nel banco;
  - 1.500 sequenze sul modello dal seme 1300000, più 700 con molte pause;
  - la CL intera in Verilator: circa 300 sequenze corte sul circuito piccolo, 12 con la correzione di C1, 6 casi di `reset.py`;
  - le correzioni proposte per C1 e M1.
- **Verificato solo leggendo:** `fnxs_host.h`, `exchange_platform.c`, `state.c` e `run.c` del nucleo, `fnx4_cl.sv`, i contratti, la specifica della shell di AWS.
- **NON verificato:**
  - la F2 e la shell vere. Quindi non so se una scheda che smette di rispondere sull'OCL riprende davvero da sola;
  - 4-8 FPGA (le prove arrivano a 3);
  - le prove intere, che girano altrove: `cl.py` 200, `runs.py` 1.000, `map.py --change` completo, `faults.py` completo, `pico.py`;
  - i sanitizer su tutto: ho lanciato solo 6 sequenze della CL, con nessun errore di memoria e una differenza, quella di M1;
  - il caricatore, fuori incarico.

## I rilievi del giro 1

| Rilievo | Stato | Prova, con il guasto rimesso |
| --- | --- | --- |
| `05` C1 e `05b` C1, scheda caduta letta a macchina ferma | chiuso | senza il controllo: `r2 read from a dead card: 65535, it should have been 1`. Il limite di 17 bit è giusto: con 16 si rifiuta un valore buono (`0x13b3b`) |
| `05` A1, conto delle riletture nelle FPGA | chiuso | circuito rotto, registro 22 fermo a 0: `[(0, 0), (29788, 0)]`, DIFFERENT. Numero 22 cambiato in 21, 23, 24, 31: visti 4 su 4. Conto tolto in `cl.c`: visto |
| `05` M2, `map.py --change` verde a vuoto | chiuso | SDK che non esiste: `the test has not worked`, WRONG, uscita 1 |
| `05` M1, tempo massimo dopo una pausa | chiuso | sequenze 1300000-1301499: RIGHT, comprese 1300011 e 1300279. Con il codice di prima `pause` lo vede |
| `05` B1, quattro guasti non visti | chiuso | visti tutti: 0x08 non letto, solo le FPGA usate, versione, file del DMA |
| `05b` M1, il banco nascondeva C1 | chiuso | nel banco la lettura riesce con tutti 1, o dà `EIO` una volta su 4. Guasto "a DMA that fails while it reads": visto |
| `05b` B1, AFI ricaricata dopo una scheda caduta | chiuso | tolta la riga nuova del banco: `opening: 5 FPGAs that do not stop` alla sequenza 30001 |
| `05b` B2, riletture dell'host | chiuso | guasto visto: `[(340, 340), (0, 0)]` |
| `05b` B3, azzerare tutte le FPGA | chiuso per l'1 in 0x30 e per 0x08 | "only the FPGAs of the program": visto. Lo 0 in 0x30 non lo guarda nessuno: vedi B1 |
| `05b` B4, prima j e poi lo stato | chiuso, scritto nell'elenco di `faults.py` | scambiate le due letture: 400 sequenze e quasi 8.000 corse da un ciclo, nessuna differenza |

**Le correzioni hanno rotto qualcosa?** Nella libreria no: nessun valore buono rifiutato, e tutte le attese finiscono. Un blocco vero si dice dopo 4 s invece di 2. Nelle prove sì: M1.

## Rilievi nuovi della porta

### C1, CRITICO: un deposito piccolo su una scheda che non risponde si perde, senza errore
**Dove:** `src/cl.c:92`, `cl_write`. Meno di 4 parole vanno con l'OCL, e nessuno guarda se sono arrivate. Con 4 parole o più c'è il conto di 0x0C, e lì l'errore esce.

**Contratto:**
- `fnx_backend.h`: `write` dà 0 o un errore.
- `AWS_Shell_Interface_Specification.md`, r. 239-243, sulla porta del DMA: una scrittura scaduta è «accepted and thrown away», la shell fa scadere tutto per 4 ms, poi la porta «may no longer be functional». Forse, non sempre.
- Per l'OCL quel comportamento non è scritto. Esiste però il suo contatore delle scadenze (`How_To_Detect_Shell_Timeout.md`, r. 39 e 82), e vale anche per le scritture.

**Prova:** programma `counter` sulla CL in Verilator, guaio `DEAD` del banco:
```
run 3: (0, 3) q = 3
card dead; deposit q = 500 -> no error
card answers again; q = 3
run 2: (0, 2) error text: ''
q = 5  it should be 502; bench: ''
```
Lo stesso con 3 parole di una memoria: `no error`, poi si leggono zeri. Con 4 parole invece: `the DMA of 4 words to 0x4012c has failed`. Anche gli ingressi fermi (`src/backend.c`, `held_inputs`, 2 parole) si perdono così, ma l'ho provato solo chiamando il backend: dall'uso normale l'avvio parte subito dopo e si perderebbe anche lui, con un errore di tempo.

**Conseguenza:** la corsa va avanti con lo stato vecchio e il risultato è sbagliato, senza nessun avviso.

**Quanto è probabile:** poco. La scheda deve smettere di rispondere e poi riprendere. Se resta caduta, la prima lettura dà errore. È CRITICO perché la scala dice così: risultato sbagliato senza errore. È lo stesso caso della prova 2 di `05b` C1.

**Perché le prove non lo vedono:** `dead_state` legge soltanto, non deposita mai.

**Correzione, provata in una copia:** in `cl_write`, dopo le poche parole scritte in un core con l'OCL, rileggerle e confrontarle. Se sono diverse, `FNXRT_EMACHINE`. Con questa:
```
deposit: 7: writing to the machine: FPGA 0 (slot 0): 0x1f4 written at 0x258 of a core, 0xffffffffffffffff is there: it does not answer
```
e 12 sequenze di `cl.py` restano RIGHT. Costa qualche accesso in più solo per i depositi piccoli. Nelle prove: un deposito da 1-3 parole a scheda caduta, poi la scheda torna. In `faults.py`: il guasto "senza la rilettura".

### M1, MEDIO: la prova nuova `dead_state` accusa una libreria giusta
**Dove:** `tests/cl.py:264` e `:275`. L'ha portata la correzione del giro 1.
**Che cosa non va:** la prova fa cadere una FPGA qualunque del programma e pretende che la fotografia fallisca. Se quella FPGA non ha né registri né memorie, e il ciclo è 0, la fotografia non la legge: è giusta, e la prova dice DIFFERENT.
**Prova:** `cl.py --sequences 1 --first 70004 --often dead_state`:
```
DIFFERENT: sequence 70004, small a wide register for two FPGAs, step 1: AssertionError a snapshot of a dead card
dead card 1 | cycle 0 | FPGAs that hold registers [0] | memories [0] | FPGAs of the program 3
```
Con `--often`, sul circuito piccolo: **9 sequenze sbagliate su 94**. Senza `--often`: 0 su 103, ma il caso è lo stesso e con altri semi può uscire.
**Conseguenza:** la prova 3 può diventare rossa con la libreria giusta, e si cerca un errore che non c'è.
**Correzione, provata:** pretendere l'errore solo se la FPGA caduta ha qualcosa da leggere (registri, memorie, o uscite se il ciclo non è 0). Con questa: 0 sbagliate su 82.

### B1, BASSO: altri quattro guasti che nessuna prova vede e nessuno spiega
**Contratto:** `PIANO.md` §7, prova 7: ogni guasto visto, o scritto perché non cambia niente. Il codice di oggi è giusto in tutti e quattro i casi.

| Guasto | Dove | Prova | Che cosa succederebbe |
| --- | --- | --- | --- |
| lo 0 in 0x30 scritto solo alle FPGA del programma | `cl.c:196` | `reset.py`, 12 casi: RIGHT | niente: chi apre dopo le azzera |
| identità e versione guardate solo nella prima FPGA | `cl.c:220` | `cl.py`, 24 sequenze: RIGHT | una seconda scheda con una CL di un'altra versione verrebbe accettata. Il banco cambia l'identità a tutte insieme |
| BAR0 mai staccato | `aws.c:23` | `cl.py`, 24 sequenze: RIGHT | l'SDK ha 80 posti in tutto: chi apre e chiude tante volte li finisce |
| guardata solo la prima parola di ogni pezzo letto | `backend.c:98` | `cl.py`, 12 sequenze con `dead_state`: RIGHT | una lettura che scade a metà passerebbe. Nel banco la scheda cade sempre prima di tutta la chiamata |

**Correzione:** nel banco: identità sbagliata in una FPGA sola, conto dei BAR come quello dei file, una lettura con il DMA buona all'inizio e tutta a 1 in fondo. Per il primo basta scrivere perché non fa danno.

### B2, BASSO: `circuit.py` riusa una libreria vecchia se cambiano tre file che include
**Dove:** `tests/circuit.py`, `library`, elenchi `c_heads` e `heads`. In `05` era fra i dettagli; qui c'è la prova.
**Contratto:** `PIANO.md` §7: ogni prova guarda la libreria costruita.
**Prova:** ho messo `#error` in cima a ognuno e richiesto la libreria:
```
fase3/banco/piattaforma_cl.h broken -> the same library, not built again
fase3/host/piattaforma.h broken -> the same library, not built again
runtime-host/include/fnx_rt.h broken -> the same library, not built again
```
**Conseguenza:** se uno di quei file cambia, la prova gira ancora sulla copia di prima. Conta per la prova 8, che va rifatta sul ramo del giorno. In una macchina nuova non succede.
**Correzione:** aggiungere i tre file agli elenchi.

## Rilievo nuovo della corsa

### B3, BASSO: il piano dice ancora la regola di prima per il tempo massimo
**Dove:** `PIANO.md:74` (§4.6) contro `src/run.c:216-220`.
**Prova:** il piano: «Scaduto il tempo si fa ancora un giro intero prima dell'errore». Il codice: `r->late = 1; r->moved = r->polled;`, cioè aspetta di nuovo tutto il tempo. `fnx_v4.h` è già corretto.
**Conseguenza:** chi legge il piano si aspetta l'errore dopo 2 s, e arriva dopo 4.
**Correzione:** cambiare quella frase.

## Letto e giusto
- `read_words`: una lettura all'OCL scaduta a metà (solo la parte bassa o solo quella alta) si vede lo stesso, perché i bit dal 17 in su non sono 0.
- Fine della corsa con una scheda caduta: stato, j ed errori a tutti 1 non sembrano mai "ferma".
- Caricamento con una scheda caduta: il DMA conta le parole e alla fine si guardano gli errori della CL.
- `group_rereads` è stato cambiato (seme 2, ingressi fermi, posto finito in una FPGA qualunque invece che nella 0). Non è un controllo allentato: il registro 23 serve solo a dire che l'attesa c'è stata, e i guasti si vedono tutti.

## Dettagli che non conto
- **Due pause di fila.** Con pause dieci volte più frequenti del normale, 1 sequenza su circa 700 (3000089) dà ancora il tempo scaduto. Servono due pause più lunghe del tempo massimo in due giri vicini: `fnx_v4.h` lo dice già.
- **Il motivo scritto per `05b` B4.** `faults.py` dice che la macchina esegue l'avvio prima di rispondere a una lettura che viene dopo. È vero per il circuito; per la shell vera `PIANO.md` §9 lo dichiara non noto. L'ordine giusto nel codice serve proprio lì, e conviene scriverlo.
- **Il controllo della porta prima dell'errore in `read_words`:** toglierlo cambia solo il testo.
- **Tre guasti miei in `run.c` che 400 sequenze di `runs.py` non vedono**, tutti nel tempo massimo: `late` non rimesso a 0 dopo un lotto, `late` non rimesso a 0 quando si muovono i registri, tempo confrontato con l'orologio di inizio giro. Il primo e il terzo non cambiano quasi niente. Il secondo potrebbe dare un tempo scaduto falso alla seconda pausa di una corsa senza lotti per l'host: l'ho letto, non provato, quindi non lo conto.

## Parti della skill
- **Passo 1 (che cosa si rivede):** i cambi fra 6ca363c5 e 484d4f48, 9 file di cui 7 di codice e prove, più i file interi nominati nell'incarico.
- **Passo 3 (lettura e casi limite):** C1, B3.
- **Passo 4, `sections/review-army.md` e `specialists/cross-cutting.md`:** eseguiti da me, senza lanciare altri. Danno che non si annulla: C1, perché una fotografia presa dopo salva lo stato sbagliato. Guasti silenziosi: C1. Confini fra due sistemi: C1. Casi limite: M1, B1. File di prova letti per intero, non in forma breve.
- **`sections/edge-case-audit.md`:** letto, non eseguito. Codex non è installato, e il revisore esterno è un lavoro a parte.
- **`gate-integrity.md`:** nessuna prova tolta o spenta. M1 è una prova che sbaglia nel verso opposto: rossa invece che verde. B2 è PL-1: l'uscita "giusta" non dice che si è costruito.
- **Passo 5 (correzioni):** nessuna, revisione in sola lettura. C1 e M1 sono stati corretti solo nella mia copia.
- **Passo 5.8:** `Pre-Landing Review: 5 issues (1 critical, 4 informational)`.
  - `[CRITICAL] (9/10) src/cl.c:92` - scritture corte non verificate
  - `[INFORMATIONAL] (10/10) tests/cl.py:275` - falso allarme
  - `[INFORMATIONAL] (9/10) src/cl.c:196, src/cl.c:220, src/aws.c:23, src/backend.c:98` - guasti non visti
  - `[INFORMATIONAL] (10/10) tests/circuit.py, library` - impronta incompleta
  - `[INFORMATIONAL] (10/10) PIANO.md:74` - regola vecchia
- **Gate edits:** none: il solo controllo cambiato, in `group_rereads`, è giustificato.
- **Saltati perché gstack non è installato:** telemetria, aggiornamento, `gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`. La prova del critico è qui sopra.
- **Punti dove la skill chiede a una persona:** nessuno.
