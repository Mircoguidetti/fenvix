# N5: review del codice e dei risultati, giro 3 (skill gstack `review`, full review, `--all-specialists`)

Data: 18/12/2026. Revisore: istanza di Claude separata. Solo rapporto: nessun file del repo cambiato tranne questo,
niente pull, commit o push.

## Skill usata e file letti

- Skill: gstack `review` (commit c2a5f2a, in `/tmp/gstack/review/`, non installata in `~/.claude`), eseguita a mano.
  Letti: `SKILL.md`, `sections/preamble.md`, `sections/plan-completion.md`, `sections/full-workflow.md`,
  `sections/review-army.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`, `checklist.md`,
  `references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`, tutti gli
  specialisti in `specialists/` (api-contract, cross-cutting, data-migration, maintainability, performance,
  reliability, security, simplification, state-machines, targeted, testing, testing-reliability).
- Passi fatti a mano, e perché: i programmi `~/.claude/skills/gstack/bin/*` non ci sono (`gstack-skill-start`,
  `gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`, `gstack-codex-probe`, `gstack-outside-voice`).
  Scansione dei "gate", controllo delle righe citate e deduplica li ho fatti a mano. Non ho lo strumento per lanciare
  sotto-agenti: **gli specialisti li ho fatti io, uno per uno** (tabella in fondo). Codex non è installato: outside
  voice del passo 4.8 = `CODEX_MODE: not_installed` (il revisore esterno lo lancia chi mi ha chiamato).
- Approvazioni della skill (piano al passo 1.5, Fix-First al passo 5, domande sui gate): non chieste. Ho scelto la
  raccomandazione ("deciso da Claude, da rivedere"). Modalità solo rapporto: nessuna correzione applicata.
- Contesto letto: `CLAUDE.md`, `docs/rtl-fpga/n5-clock/PROGETTO-n5.md`, `docs/rtl-fpga/contratti/FNX-IR-v2.md`,
  `docs/rtl-fpga/n5-clock/RISULTATI-n5.md`, i rapporti del giro 2 `gstack/27-review-codice-giro2.md` e
  `gstack/28-revisore-esterno-codice-giro2.md` (nessun altro file di `gstack/`), codice della fase 1
  `fase1/fnxir/converti.py` (Q5, Q2e-quater, `_conta_riferimenti`). `n4-memoria` ignorato.

## Bersaglio

`git diff db4cba6b HEAD -- lab/rtl-fpga/n5-clock lab/rtl-fpga/fase1 docs/rtl-fpga/n5-clock/PROGETTO-n5.md
docs/rtl-fpga/n5-clock/RISULTATI-n5.md docs/rtl-fpga/contratti/FNX-IR-v2.md` (HEAD 02f40286, ramo `claude/agenti`):
47 file, +4.512 / -25 righe. Attenzione all'ultimo commit `02f40286` (correzioni del giro 2), letto per intero:
`converti.py` (Q5: insieme `nonbloccanti`), `converti2.py` (messaggi), `test_converti2.py` (2 casi nuovi),
`guscio.py` (contatore `fnx_n`, lettura del registro, passo 5), `misura_t10.py` (forme n1, n4, g3, g4, chip `g1`),
`fo.v`, `misura_q5.sh`, `casi_q5.py`, testi. PR type: application.

## Cosa ho rifatto (cartella `/tmp/g11r3`, `source /home/claude/strumenti/ambiente.sh`)

| Programma | Mia corsa | Uguale al file salvato? |
|---|---|---|
| `guscio/misura_t10.py` (19 forme SV + 5 C++) | come il file | identico (`diff` vuoto) |
| `fnxir2/test_converti2.py` | 26 su 26; 7 righe "accettato:" (quindi 19 fermate) | identico |
| `fnxir2/test_guasti.py` | 36 su 36 | identico |
| `fnxir2/test_fnx2.py` | 0 falliti | identico |
| `fnxir2/test_forme.py` | 224 corse, 0 fermate | identico |
| `prova-divisore/controesempi/misura_q5.sh` | 14 su 14 fermati (Q5), uscita 0 | identico a `risultato_q5_dopo_D7.txt` (tolte le posizioni `(e,…)`) |
| `q5/casi_q5.py 300 1` oggi | uguali 40, fermati Q5 260 | identico |
| idem con `converti.py` di b2494300 | DIVERSI 4, uguali 52, fermati 244 | identico (stessi casi) |
| idem con `converti.py` di 2f2a04f4 | DIVERSI 7, uguali 62, fermati 231 | identico |
| idem con `converti.py` di 88e5282e | DIVERSI 16, uguali 137, fermati 147 | identico |
| `fo.v` con `converti.py` di b2494300 | accettato, 5061/5092/5006 differenze | uguale a `risultato_fo_giro2.txt` |
| PicoRV32 con `converti.py` di oggi | sha256 `72a19ad2…cbeb` | uguale a T8 |
| test della fase 1 `test_lettore`, `test_errori`, `test_istanze`, `test_banco` | 24/24, 77/77, passato, 16/16 | uguali a T8, ultima sezione |

Prove mie in più (programmi in `/tmp/g11r3/q5m` e `/tmp/g11r3/gus`, non nel repo):
- Q5, forme nuove: `A.v` (funzione void con `output` su una variabile del modulo usata solo nel suo blocco):
  accettato, 0/0/0 differenze (nessuna fermata falsa). `F.v` (`setv(r2[0], r1)`, pezzo di vettore) e `M.v`
  (`setv(m[r1], …)`, elemento di memoria) letti da un altro blocco: fermati (Q5). `L.v` (funzione non void con
  `output` dentro l'indice di un `<=`): fermato da Q2e-quater. `K.v`, `K3.v`, `K4.v`: rilievi 1 e 2 sotto.
- Guscio, 8 forme mie con `misura_t10.misura_sv` del repo (senza cambiarlo), 3 semi ciascuna: (q1) chip `g1`, clka e
  clkb fatti tutti e due con `<=` da un clock del banco (stessa regione NBA): **accettata, 0 differenze** (il
  contatore non dà una fermata falsa); (q2) `due.v`, clka con `=` e clkb con `<=` allo stesso istante: fermata dal
  contatore, senza fermata il modello sbaglia; (q3) vedi rilievo 3; (r1) `rst_n` dichiarato 0, sale a T/2 e scende a
  3T/4: fermata, senza fermata il modello sbaglia; (r2) `rst` attivo alto dichiarato 1 che scende a T/2: accettata,
  0 differenze; (r3) `rst_n` dichiarato 1, scende a T/2 e risale a 3T/4: fermata, senza fermata il modello sbaglia;
  (r4) `rst_n` dichiarato 1 e rimesso a 1 al tempo 0: accettata, 0 differenze; (r5) `rst_n` tolto dopo il tick 0:
  accettata, 0 differenze.

## Esito

**Non pulito.** Rilievi provati: **0 CRITICI, 2 ALTI, 0 MEDI, 1 BASSO.**
(Uno dei due alti, il rilievo 2, c'era già prima di N5: lo conto perché dà un risultato sbagliato in silenzio nel
convertitore che N5 usa; chi decide può tenerlo fuori da N5, ma la correzione è la stessa del rilievo 1.)

Risposte brevi:
1. Il codice fa quello che dicono progetto, contratto e risultati? Sì per guscio, convertitore v2, abbassa,
   Interprete2, calendario e banco (tutte le misure rifatte sono identiche). No in un punto di Q5: il testo dice che
   `++` conta come scrittura con `=`, ma un `++` dentro il lato sinistro di un `<=` non conta più (rilievo 1).
2. Risultati sbagliati in silenzio: rilievo 1 (nuovo, portato dall'ultimo commit) e rilievo 2 (vecchio, fase 1).
   Nel guscio non ne ho trovati.
3. I numeri di RISULTATI-n5.md si rifanno dai programmi salvati: sì, tutti quelli che ho rifatto sono identici
   (tabella sopra; conteggi 26/19/7, 14/14, 19 SV = 10 provate + 9 fermate, 300 casi per 4 convertitori).
4. Le prove vedono davvero un errore? Sì per `fo.v` (accettato e sbagliato con il convertitore di b2494300) e per i
   300 casi (4 DIVERSI con b2494300). Ma nessuna prova ha la forma del rilievo 1, quindi la regressione è passata.
5. Le correzioni del giro 2: giuste per quello che dovevano coprire; il contatore del guscio non dà fermate false
   (q1, e, g2, g4 accettate con 0 differenze); la regola Q5 nuova non ferma chip giusti che ho provato (PicoRV32
   identico, test della fase 1 uguali, `A.v` accettato). Però la nuova regola ha **rotto** un caso che prima si
   fermava (rilievo 1).

## Rilievi del giro 2: sono corretti?

| Rilievo | Stato | Prova (rifatta da me) |
|---|---|---|
| 27-1 / 28-3 ALTO guscio, reset attivo basso dichiarato 1 che scende prima del tick 0 | **corretto** | n1, n4 fermate in 3 semi (file identico); mie r1, r3 fermate; r2, r4, r5 accettate con 0 differenze (nessuna fermata falsa) |
| 27-2 BASSO memoria scritta da due blocchi con lo stesso clock, messaggio | **corretto** | messaggio "più di un blocco always", caso nuovo nel test, 26/26; contratto §4 e RISULTATI §1 aggiornati |
| 27-3 BASSO "18 fermate e 6 accettate" | **corretto** | ora 26 casi: 7 "accettato:" e 19 fermate, come il testo |
| 28-1 ALTO Q5, scrittura attraverso l'argomento `output` di una funzione void | **corretto**, ma la correzione ha aperto il rilievo 1 | `fo.v` fermato (14/14); con b2494300 accettato 5061/5092/5006; `F.v`, `M.v` fermati; 300 casi: 0 DIVERSI |
| 28-2 ALTO guscio, clock fatto con `<=` se le uscite non cambiano | **corretto** | g3 fermata (contatore), senza fermata il modello sbaglia; g4 accettata 0 differenze; mia q1 accettata 0 differenze, q2 fermata |
| 28-4 BASSO messaggio "clock usato in logica" con una variabile temporanea | **corretto** | messaggio nuovo, caso nel test (26/26) |
| Note del giro 2 (H oltre 4.194.304; scostamento da D6) | scritte | contratto §4; PROGETTO "Scelte prese", T5 |

## Rilievi nuovi

### 1. ALTO — Q5: un `++` (o un'altra scrittura) dentro il lato sinistro di un `<=` non conta più. Regressione dell'ultimo commit

- File: `lab/rtl-fpga/fase1/fnxir/converti.py:369-374`:
  ```
  nonbloccanti = {id(y) for x in _nodi(parte) if x.get("type") == "ASSIGNDLY"
                  for y in _nodi(x.get("lhsp", []))}
  for y in _nodi(parte):
      if y.get("type") in ("VARREF", "VARXREF") and y.get("access") in ("WR", "RW") \
              and id(y) not in nonbloccanti and y.get("varp") not in locali:
  ```
  `nonbloccanti` prende **tutti** i nodi sotto il lato sinistro di un `<=`, anche quelli di una scrittura con `=`
  annidata. Per `mm[k++] <= v` Verilator scrive `ASSIGNDLY/SEL/EXPRSTMT/ASSIGN/VARREF k (WR)` (MISURATO con
  `verilator --json-only`): la scrittura di `k` è un `=`, ma finisce in `nonbloccanti` e Q5 non la vede.
- Cosa dice il testo: `RISULTATI-n5.md:103-104` "«Scritta con `=`» vuol dire ogni riferimento in scrittura che non
  sta a sinistra di un `<=`: anche gli argomenti `output`/`inout` di una funzione o task, `++`, `+=`".
- Prova (`/tmp/g11r3/q5m/corri.sh`: stesso banco `banco_q.cpp` e `prova_q.py` di `misura_q5.sh`, semi 7/11/23,
  10.000 cicli):
  ```
  module q(input clk, input a, output y_o, output r_o);
    reg r1 = 1'b0, r3 = 1'b0;
    reg [1:0] mm = 2'b0;
    reg k = 1'b0;
    always @(posedge clk) r1 <= a;
    always @(posedge clk) mm[k++] <= a ^ r1;
    always @(posedge clk) r3 <= k;
    assign y_o = r3 ^ mm[0];
    assign r_o = r1;
  endmodule
  ```
  - `converti.py` di oggi (02f40286): **ACCETTATO, differenze 2483/2469/2528**. Stesso risultato con l'ordine dei
    blocchi cambiato (`K4.v`).
  - `converti.py` di b2494300, di 88e5282e e di db4cba6b (prima di N5): **FERMATO (Q5)** ("variabile k scritta con
    '=' … nominata anche fuori da quel blocco" / "nominata in un altro"): prima la scrittura annidata si vedeva
    perché il codice guardava i lati sinistri di ogni `ASSIGN`, anche quello dentro l'`EXPRSTMT`.
  - Strada a più clock: `converti2.py` accetta la stessa forma (`fk.v`, `fk2.v`, 2 clock; in quelle due varianti
    `prova2.py` ha dato 0 differenze, quindi la differenza misurata è sulla strada v0 a un clock).
- Perché le prove non l'hanno visto: `casi_q5.py` non genera scritture dentro un lato sinistro; nessun controesempio
  ha questa forma. La forma `mem[ptr++] <= dato` è un modo di scrivere usato.
- Correzione proposta: in `nonbloccanti` mettere solo i riferimenti scritti dal `<=` stesso: scendere nel lato
  sinistro senza entrare in `EXPRSTMT`, `ASSIGN`, `FUNCREF`, `TASKREF` annidati (oppure togliere da `nonbloccanti`
  ogni nodo che sta sotto uno di questi). Aggiungere `K.v` ai controesempi di `misura_q5.sh` e una forma
  `m[k++] <= …` a `casi_q5.py`; correggere la frase di RISULTATI §5 ("che non sta a sinistra di un `<=`" → "che non
  è il bersaglio di un `<=`"). Vedi anche il rilievo 2: una sola fermata ("scrittura dentro il lato sinistro di un
  assegnamento") chiude tutti e due.

### 2. ALTO (preesistente, fase 1) — Un `++` dentro l'indice del lato sinistro di un `<=` dà un modello sbagliato anche se la variabile è usata solo nel suo blocco

- File: `lab/rtl-fpga/fase1/fnxir/converti.py` (nessun controllo per le scritture annidate in un lato sinistro; Q5,
  r. 335-390, non lo copre perché la variabile non è nominata fuori dal blocco).
- Prova (`/tmp/g11r3/q5m/K3.v`, stesso banco e stessi semi):
  ```
  module q(input clk, input a, output y_o, output r_o);
    reg r1 = 1'b0;
    reg [1:0] mm = 2'b0;
    reg k = 1'b0;
    always @(posedge clk) r1 <= a;
    always @(posedge clk) mm[k++] <= a ^ r1;
    assign y_o = mm[0];
    assign r_o = mm[1];
  endmodule
  ```
  ACCETTATO, **differenze 6320/6389/6291** su 10.000 cicli, con il convertitore di oggi e con quelli di b2494300,
  88e5282e e db4cba6b (c'era già prima di N5). Nessun valore X (registri tutti con valore iniziale, indice dentro
  il vettore). Chi ha ragione: banco SV di controllo (`/tmp/g11r3/k3/tb.sv`, Verilator `--binary`): dopo 3 fronti
  con a = 1, 0, 1: `k=1 mm=01`, `k=0 mm=01`, `k=1 mm=01`, cioè `mm[k vecchio] <= a` e poi `k = k + 1`, come dice lo
  standard per un `k++` in un'espressione. Il modello del convertitore fa un'altra cosa.
- Danno: un chip a un clock (o a più clock, stessa strada) con `mem[ptr++] <= dato` viene convertito senza errori e
  il modello sbaglia in silenzio.
- Correzione proposta: fermarsi su ogni scrittura (`VARREF` WR/RW, `EXPRSTMT` con `ASSIGN`) dentro il lato sinistro
  di un `ASSIGN`/`ASSIGNDLY`, con un messaggio tipo "scrittura dentro il lato sinistro di un assegnamento (`a[i++]
  <= …`): non supportata, spostare l'incremento in un'istruzione a parte". Aggiungere `K3.v` ai controesempi.

### 3. BASSO (preesistente) — Guscio: ingressi cambiati con `<=` nella stessa regione dei clock fatti con `<=` si fermano con un messaggio che parla di `=`

- File: `lab/rtl-fpga/n5-clock/guscio/guscio.py:233-236` (passo 4, non cambiato dall'ultimo commit).
- Prova (forma mia q3, `misura_t10.misura_sv`, chip `due.v`, `--clock clka=2 --clock clkb=4@0`): banco con
  `always @(clk_tb) clka <= clk_tb; always @(posedge clk_tb) clkb <= ~clkb; always @(posedge clk_tb) x <= $urandom;`
  → 3 semi su 3: "guscio FERMATO (tempo 10: x cambia nello stesso istante dei fronti e il guscio campiona già il
  valore nuovo (cambiato con `=` sul fronte: corsa con i blocchi del chip); senza la fermata: 0 differenze".
  Qui non c'è corsa: ingressi e clock cambiano nella stessa regione NBA, i blocchi del chip e il guscio vedono gli
  stessi valori nuovi.
- Danno: nessun risultato sbagliato (è una fermata in più); il messaggio dà una causa falsa e il contratto §5 descrive
  la fermata più stretta di quella vera ("un ingresso cambiato con `=`").
- Correzione proposta: scrivere il caso nel messaggio e nel contratto ("cambiato con `=` sul fronte, o insieme ai
  clock nella stessa regione"), oppure lasciarlo come limite scritto.

## Note (non rilievi: nessun danno provato)

- Q2e-quater ferma gli argomenti `output` delle funzioni non void, ma non quelli delle funzioni void (Verilator le
  tiene come `TASK`). Con un `output logic` non scritto su ogni strada (`/tmp/g11r3/q5m/V.v`) il modello differisce
  da Verilator (7583/7552/7614), ma solo su un valore che lo standard lascia X: con `output bit` (`Vb.v`) 0
  differenze, e scrivendo l'argomento su ogni strada (`V3.v`) 0 differenze. C'era già prima di N5. Da guardare se
  un domani le X si confrontano.
- `misura_t10.py` è una misura, non un test: se una fermata del guscio sparisse lo si vede solo confrontando il file
  del risultato. Lo stesso vale per `misura_q5.sh`, che esce con 0 anche se un controesempio è accettato (nota già
  scritta al giro 2); la prova automatica resta `casi_q5.py`.
- Gate integrity (a mano): nessun test tolto o ammorbidito nell'ultimo commit (casi aggiunti a `test_converti2.py`,
  `misura_q5.sh` e `casi_q5.py`); il cambio dell'atteso "clock diversi" → "più di un blocco" segue un messaggio
  cambiato apposta e il caso vecchio resta. `--maschera-p1` come nei giri prima, giustificata e rifatta.
  Disposizione: "tenuto, giustificato (verificato)", deciso da Claude, da rivedere.

## Specialisti (fatti uno per uno da me, `--all-specialists`)

| Specialista | Esito |
|---|---|
| testing | nessuna prova con una scrittura dentro un lato sinistro (causa del passaggio dei rilievi 1 e 2); guscio senza test automatico (nota) |
| maintainability (consultivo) | frase di RISULTATI §5 "che non sta a sinistra di un `<=`" descrive la regola sbagliata (rilievo 1) |
| security | NO FINDINGS (nessun segreto; `subprocess` con liste; download a commit e sha256 fissati) |
| performance | NO FINDINGS |
| data-migration | NO FINDINGS (non pertinente) |
| api-contract | contratto §5: la fermata del passo 4 è più larga di quella scritta (rilievo 3) |
| design | non pertinente (nessuna interfaccia grafica) |
| simplification (consultivo) | NO FINDINGS |
| state-machines | NO FINDINGS (nessuna macchina a stati di proposte o approvazioni) |
| reliability / cross-cutting | rilievi 1 e 2 (scrittura annidata nel lato sinistro); contatore e passo 5 del guscio provati senza difetti |
| targeted | NO FINDINGS (nessuna spesa, segreto o accesso) |

Edge-case audit (a mano, come "defensive-security and chaos engineer"): ha trovato i rilievi 1, 2 e 3. Provati e
scartati: contatore del guscio con clock fatti tutti con `<=`, con `#0`, con `=`, con fronti in discesa nello stesso
istante (nessuna fermata falsa, nessun passaggio sbagliato); passo 5 con `1 - riga[3]` su un valore X (non
raggiungibile: il passo 4, r. 200-203, si ferma prima su X o Z); reset attivo alto dichiarato 1 che scende prima del
tick 0 (0 differenze, giusto accettarlo); Q5 con `output` su pezzi di vettore e su elementi di memoria (fermati).
Outside voice (Codex): non installato, copertura esterna assente in questo giro.

Pre-Landing Review: 3 issues (2 alti, 1 basso; 1 alto e il basso preesistenti). Gate edits: 0 nuovi; 1 tenuto dai
giri prima (giustificato, verificato).
