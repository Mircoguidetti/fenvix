# Giro 6 (corto): `plan-eng-review` sul piano "radice" (23/12/2026)

Oggetto: `../PIANO.md`, solo ciò che è cambiato dopo il giro 5. Istanza nuova, skill gstack applicata a mano per intero (niente
telemetria, Codex, domande, commit). **Verdetto: NON PULITO. 4 CRITICI, 2 ALTI, 1 MEDIO, 8 BASSI.** La strada regge (40 moduli veri su
40 passano), ma le due correzioni nuove (17ª e 18ª forma) danno valori sbagliati in silenzio in casi provati, e due regole di 5.4
rompono il criterio di chiusura, una per verso.

## Cosa ha verificato / cosa NON ha verificato
Verificato (eseguito qui, file in `/tmp/rev_g6_gstack/`):
- la sonda `radice` e il convertitore di oggi su circa 30 file miei di indici, memorie e `always @(*)`, contro Verilator (`prova.py`: 2 semi, 200 tick, v2 e v0);
- i 5 file di `casi/indice/`: oggi 5 diversi su 5, `radice` 0 differenze su 5, come dice il piano;
- **40 moduli veri di ChiBench presi a caso fra i 102 già aperti che oggi passano: con `radice` 40 su 40 passano**; più 7 di VlogHammer e 1 di Yosys con vettori che non finiscono a 0: 8 su 8;
- la regola `ALWNEVER` scritta in una copia della sonda (`sonda9/`) come dice il passo 1: `ax.v` torna uguale;
- il codice di Verilator 5.054 che taglia gli indici (`V3Width.cpp:1269-1282`, `1383-1402`) e che toglie i blocchi (`V3WidthCommit.cpp:259-274`);
- il run GitHub 51350990803 dai log; i doppioni in ChiBench (solo testo); i conti di 5.4 e della sezione 6.

NON verificato: nessun file di ChiBench fuori dai 300 già aperti è stato convertito (vietato); quanto sono frequenti nei chip veri le forme dei
rilievi 1-3 (nei 300 file aperti la 1 con numeri scritti non c'è mai; con i parametri non l'ho cercata); la cache di Actions (il run fatto non la usava ancora); le stime in
ore di lavoro; il rapporto 12 dell'altro revisore (non letto).

## Rilievi provati

**1. CRITICO (sicurezza 10/10). Modifica 3: il numero di bit dell'indice è sbagliato se il vettore non finisce a 0. È una regressione: oggi passa, con la correzione no.**
Piano, passo 2: "l'indice si taglia ai bit bassi che servono al vettore … come fa Verilator". Verilator non conta la larghezza: conta l'indice
**più alto dichiarato** (`frommsb = declRange().hiMaxSelect()…; selwidth = log2b(frommsb)+1`). Per `[8:1]` sono 4 bit, non 3; per `[35:4]` 6, non 5.
```
module b1(input clk, input [3:0] cnt, input [8:1] data, output reg txd);
  always @(posedge clk) txd <= data[cnt];
endmodule
oggi   b1.v | 0 differenze (4 corse)
radice b1.v | DIFFERENZA tick attivo 0: registro txd diverso: interprete 0x1, verilator 0x0
```
Lo stesso con `b2.v` (assegnazione continua), `a4.v`, `a4b.v` (`[35:4]`): oggi 0 differenze, `radice` diverso. È la scrittura tipica di una UART.
*Correzione provata:* con 6 bit al posto di 5, `a4`, `a4b` e `m6` (indice a 32 bit, sbagliato anche oggi) danno 0 differenze. Il formato `--ir-moore` non
contiene più i limiti dichiarati: il numero di bit va preso dall'albero di Verilator (larghezza di `lsbp` nel nodo `SEL`, stessa
posizione), e se la posizione non si abbina ci si ferma. I file entrano in `casi/indice/`.

**2. CRITICO (10/10). 18ª forma non tolta: indice con segno più stretto del necessario.** La Modifica 3 guarda solo gli indici troppo larghi. Con
`input signed [2:0] n; input [31:0] v; z <= v[n]` (o `r[n] <= d`) Verilator allunga l'indice con il segno (−2 → 30), circt-verilog con zeri
(`moore.zext l3 -> l5`, −2 → 6).
```
oggi e radice a2.v | DIFFERENZA tick attivo 2: registro r diverso: interprete 0x40, verilator 0x40000000     (nessun avviso)
oggi e radice a1.v | DIFFERENZA tick attivo 0: registro z diverso: interprete 0x1, verilator 0x0
```
*Correzione:* dallo stesso nodo `SEL` si legge se l'indice è con segno; se è più stretto, si allunga con il segno (`moore.sext`) prima del
taglio. Se il segno non si ricava, fermata. `a1` e `a2` fra i file che devono passare.

**3. CRITICO (10/10). 17ª forma: la regola "si tolgono i blocchi segnalati `ALWNEVER`, alla posizione dell'avviso" sbaglia in due casi.**
(a) *Stesso modulo con due parametri.* Il blocco può essere "mai" in una copia sola; il testo è uno, quindi si toglie a tutte e due:
```
module sub #(parameter W=1)(input en, output reg [3:0] y);  always @(*) y = {{(W-1){en}}, 1'b1};  endmodule
w.v: sub #(1) u1, sub #(4) u4    ->  radice + regola del piano: registro q4 diverso: interprete 0x0, verilator 0xf
```
Senza la regola u4 è giusto (`w4.v`: 0 differenze): qui la correzione aggiunge l'errore. (b) *Avviso spento nel sorgente.* `verilator -E -P` tiene
`/*verilator lint_off ALWNEVER*/` (e `lint_off LINT`), l'avviso non esce e il blocco resta: `l.v` → `last` 0x1 contro 0x0, in silenzio.
*Correzione:* non usare l'avviso ma l'albero (`--json-only`), dove Verilator ha già tolto quei blocchi, copia per copia. Blocco assente in tutte le
copie: si toglie; assente solo in alcune: fermata; presente in tutte: si lascia. Vale anche con l'avviso spento. `w.v` e `l.v` in 5.1.

**4. CRITICO (9/10). 5.4: un modulo *diverso* ma "poco provato" esce dal conto, e il lotto si chiude lo stesso.** Testo: "Un modulo è **confrontato** solo se
… almeno metà dei bit di registri e uscite, tolti i costanti, cambia almeno una volta; se no è 'poco provato' e **non entra nel conto**". Non
c'è eccezione per i diversi.
Prova: `casi/aperte/ax/ax.v`, cioè la 17ª forma. È DIVERSO (1 contro 0), ma in Verilator l'unico registro, `last`, non cambia mai (0 bit
mossi in 2 semi × 400 tick): tolti i costanti resta zero, quindi "poco provato", quindi fuori. L'esame direbbe "0 errori silenziosi".
*Correzione:* il filtro vale **solo per i moduli uguali**. Un *diverso* o un *guasto* conta sempre. Scrivere la formula: lotto pulito = 0
diversi e 0 guasti fra tutti i moduli tradotti, poco provati compresi.

**5. ALTO (9/10). 5.4, "riferimento instabile": tre corse con `MALLOC_PERTURB_` diverso non vedono la spazzatura che è sempre uguale. Così l'esame può non
chiudersi mai per colpa non nostra.** Una fetta che esce da un vettore largo legge la memoria accanto; se accanto c'è un altro registro
del modello, il valore è sbagliato ma identico a ogni corsa.
```
r1.v: reg [1023:0] h; reg [63:0] vicino; … y <= h[i*8 +: 48];
DIVERSO: interprete 0x7c, verilator 0xc2cd789af37c      MALLOC_PERTURB_ 0 / 85 / 170 -> 25fbe5833c5e 25fbe5833c5e 25fbe5833c5e
```
Anche `r2.v` (ingresso, fetta da 48) e `r3.v` (fetta da 128) danno tre corse uguali. Solo il modulo vero già trovato (`sub_parser`) ne dà tre diverse. Nella prova
piccola la forma è uscita 1 volta su 103: su 3.000 se ne aspettano circa 30 (STIMATO). Con la regola di oggi quelli stabili restano
"diversi", nessuno dei 3 lotti è pulito e si passa a B3 per un motivo falso.
*Correzione provata:* compilare il riferimento anche con `-fno-expand` (opzione di Verilator; cambia solo come sono scritte le fette). Se le due uscite
differiscono, il riferimento non è definito: 4 su 4 riconosciuti (`r1`, `r2`, `r3`, `sub_parser`), e 2 file sani su 2 restano stabili.

**6. ALTO (10/10). Memorie: "Restano le fermate di oggi per gli array (H6)" non è vero. H6 è un avviso, non una fermata, e il valore è sbagliato.**
`converti.py:2405-2426` riempie solo `rapporto["avvisi"]`. Una pila normale:
```
reg [7:0] stack [0:15]; reg [3:0] sp; … top <= stack[sp-1];
oggi e radice m1.v | DIFFERENZA: registro top diverso: interprete 0x41, verilator 0x1     avviso: "… può differire da Verilator (H6)"
```
Diversi anche `a14.v` (`m[b-3]`, 8 parole) e `m4.v` (`reg m [35:4]`, scrittura). Con `[15:0]` è giusto. `prova.py` non stampa l'avviso. Nei 300 file
di ChiBench già aperti, 10 hanno una memoria `[0:N]` con indice "qualcosa − k" (ricerca di testo). È la 18ª forma sulle memorie: per Verilator il taglio è lo stesso
(`V3Width.cpp:1383-1402`).
*Correzione:* estendere la Modifica 3 a `dyn_extract` e `dyn_extract_ref` su `uarray`, con i bit presi dal nodo `ARRAYSEL`; dove non riesce,
fermata vera al posto dell'avviso. `m1`, `a14`, `m4` in 5.1.

**7. MEDIO (9/10). ChiBench è pieno di doppioni: "mai aperti" e "basta per 3 lotti" non sono veri.** Su 47.088 file sotto 200 kB i testi diversi (senza commenti e
spazi) sono 32.053. Simulazione (5 semi) con un modulo per file, 34.000 utili su 47.112: 22.900-23.000 moduli diversi; in un esame da 8.800 circa **790
sono gemelli** dei 1.500 del lotto di lavoro, e i diversi mai visti sono circa 7.100, cioè circa 2.430 confrontati invece di 3.000. Il piano toglie i doppioni
"in due raccolte", non dentro ChiBench. Tolti quelli, i lotti possibili sono 2,4, non 3.
*Correzione:* impronta del modulo (senza nome) su **tutte** le raccolte, ChiBench compresa, prima di estrarre; dall'esame si toglie ogni impronta già in un lotto
aperto. Poi 2 lotti da 3.000, oppure 3 da circa 2.400 (limite 1,25 su 1.000).

**8-15. BASSI (tutti provati)**
- **8. Tre tentativi non danno più il 95%.** Con 1 errore su 1.000 un lotto esce pulito nel 5% dei casi, almeno uno su tre nel 14%. *Correzione:* scrivere il
  limite giusto: 1,0 su 1.000 se si chiude al primo lotto, 1,23 al secondo, 1,36 al terzo.
- **9. Il tetto di memoria è per processo, non per caso.** `lancia.py` usa `RLIMIT_AS`: con tetto 700 MB, tre figli da 500 MB insieme passano.
  E 4 casi × 4 GB fanno 16 GB su macchine che ne mostrano 15 (log). Nella tabella "dove gira" la memoria delle raccolte manca. *Correzione:*
  scrivere "per processo", tetto 3 GB, e aggiungere la memoria alle righe 5.3 B e 5.4.
- **10. Il filtro di sicurezza lascia passare `` `systemc_ctor ``.** Un file con quella direttiva dentro `` `ifdef VERILATOR `` ha eseguito il suo
  C++ (ha scritto un file): esito "clock passa". Nelle raccolte la direttiva c'è solo in 4 test di Verilator, innocui. *Correzione:* aggiungere
  `` `systemc_ `` a `VIET` in `pilota.py`.
- **11. I guasti sono 9 in 5.1, 8 nella sezione 6** (due righe). *Correzione:* 9; la riga da 2 h diventa circa 2,5 h.
- **12. Il motivo delle fermate non si stampa** (`elenco.py`: dettaglio solo se `DIVERSO`; log: `| comb fermato | 1.6s`), ma 5.4 vuole "quanti si fermano
  e per quale forma" e i risultati si leggono solo da lì. *Correzione:* stampare il codice della fermata.
- **13. sv-tests: "20 moduli utili" e "31 file, tutti"** non possono stare insieme: `pilota.py` prende solo file con almeno un modulo utile. *Correzione:* rifare il conto.
- **14. Le due macchine GitHub non sono uguali:** 9V45 e **9V74** (log). Gli esiti restano 180 su 180. *Correzione:* scriverle tutte e due.
- **15. Passo 2, "vettori … non è una potenza di 2, H6-bis":** si fermano anche vettori da 32 bit, con scrittura a pezzi (`a6.v`) o limite basso
  diverso da 0 (`a4c.v`). E in 5.4 manca cosa succede a un modulo *lento* (1 su 300 nella prova piccola). *Correzione:* una riga ciascuno; i lenti si elencano per nome.

## Controllato e trovato giusto
- **Raccolte:** i conti della tabella tornano (1.651, 433, 424, 8, 879). ChiGen: 59 rifiutati su 60 rifatti, giusto escluderla. Licenze viste: chimera e
  Verismith GPL-3, test di Verilator con SPDX per file. La scelta va bene; TransFuzz e Verismith oggi non misurano quasi niente, e il piano lo dice.
- **34% di confrontabili:** il filtro "poco provato" non lo abbassa: 20 moduli veri su 20 lo superano (il più basso muove l'81% dei bit).
- **Costi:** dai log, *passa* con clock 16,3 s, combinatorio 7,3 s, fermato 0,9 s, saltato 0,1 s. Traduzione `radice` 1,2-1,4 s, confronto 0,1-0,2 s: le "2 h" dei guasti
  tornano. Lotto di lavoro 15.246 moduli; confrontati circa 3.035 (il piano dice 2.900).
- **Dove gira:** scelta giusta: 3 h qui contro 15-18 minuti, installazione compresa (292 e 350 s, letti nei log). 5.1 e 5.2 qui: giusto.
- **Regola del 3:** 3 su 3.000 è giusto per un lotto solo.

## Le sezioni della skill, in breve
- **Passo 0, ambito:** accettato com'è. Righe di realtà: premesse 1 falsa (H6 "fermate"), 2 non vere (3 lotti, mai aperti); numeri: rilievi 11, 13, 14; il resto passa.
- **Architettura:** rilievi 1, 2, 3, 6. Hanno una radice sola: la correzione **imita** Verilator con una regola scritta da noi, invece di
  **leggere** da Verilator cosa ha fatto. L'albero ha già le risposte (guardato): `a4` indice `5:0`, `a2` `EXTENDS … signed`, `a14` `2:0`; in `w` il
  modulo `sub` ha 0 blocchi `ALWAYS`, `sub__W4` ne ha 1. Seconda forma confrontata: una tabella unica letta da `--json-only` sul testo unico (per posizione e copia
  del modulo: bit e segno di ogni indice, blocchi rimasti). Nasconde di più e copre 4 rilievi con un lettore che il passo 6 deve già avere. **Scelta: questa** (deciso da Claude, da rivedere).
```
testo unico ─┬─ verilator --json-only ─→ tabella (indici: bit, segno; blocchi tolti; nomi) ─┐
             └─ circt-verilog --ir-moore ─→ Modifica 3 guidata dalla tabella ─→ --ir-llhd ─→ Modifiche 1-2 ─→ .fnx
```
- **Codice:** rilievi 9, 10, 12. L'espressione regolare `TAGLIA` salta in silenzio le righe che non riconosce: nel codice finale una riga `dyn_extract` non riconosciuta deve fermare.
- **Prove:** rilievi 4, 5, 7, 8. In 5.1 mancano: `b1`, `a4`, `a1`, `a2`, `m1`, `a14`, `m4`, `w`, `l`; e un guasto "bit contati dalla larghezza".
- **Prestazioni:** nessun rilievo oltre a 9 e 11.
- **Modi di guasto:** 4 buchi critici (silenziosi, senza prova né fermata): rilievi 1-4.
- **NON in scopo:** forme fermate della sezione 4, innesto nel convertitore vero, chip interi. **Esiste già:** `raccolte/albero.py` legge l'albero di
  Verilator e segue le istanze: è la base della tabella; `sonda9/` ha la regola `ALWNEVER` provvisoria.
- **In parallelo:** due corsie: A `radice.py` con la tabella; B programmi delle raccolte (impronta, `-fno-expand`, conto dei diversi). Poi si uniscono.
- **Voce esterna:** la fa un'altra istanza lanciata da chi ha chiesto questo giro; non letta qui.
- **Compiti:** T1 (P1) tabella dall'albero per bit e segno degli indici, vettori e memorie (1, 2, 6). T2 (P1) blocchi `always @(*)` per copia del modulo (3).
  T3 (P1) regola del conto (4). T4 (P1) riferimento con `-fno-expand` (5). T5 (P2) impronta dentro ChiBench e lotti (7). T6 (P3) i bassi.
- **Decisioni aperte:** nessuna che blocchi; da rivedere: la tabella unica e 2 lotti da 3.000 o 3 da 2.400.

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 6 | NOT CLEAR (script gstack non eseguiti) | 4 critici, 2 alti, 1 medio, 8 bassi |
| Outside Review | altra istanza, lanciata dal chiamante | Independent 2nd opinion | - | non letta da qui | - |

- **VERDICT:** NON PULITO, eng review required dopo le correzioni.

NO UNRESOLVED DECISIONS
