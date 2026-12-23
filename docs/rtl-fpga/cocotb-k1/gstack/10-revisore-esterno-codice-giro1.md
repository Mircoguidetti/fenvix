# K1, codice e risultati, giro 1: revisore esterno (23/12/2026)

**Esito: PULITO.** 0 CRITICO, 0 ALTO, 0 MEDIO, 5 BASSO. I bassi sono su testi e commenti: nessuna prova e nessun giudizio sbagliato.

## Risposte alle domande

- **Un guscio sbagliato può uscire come giusto?** Non ho trovato un caso. Ho dato a `k1.py judge` gli esiti veri della corsa
  a 6db27969, cambiati apposta: chip al posto del guscio, guscio da 1 FPGA al posto di quello da 2, un Vcycle in meno,
  `reg_pc` senza errore, il guscio rotto di Q8 con le impronte del chip, `mem_la_*` a 0 con `OMIT` vuota o con una sola
  uscita. Sempre uscita 1, con la prova giusta nominata. Se manca una corsa: `KeyError`, uscita 1.
- **`rerun.sh` può uscire con 0 senza aver provato tutto?** Non ho trovato un caso. La corsa a 6db27969 (17:00-17:13) ha 23
  corse su 23 e 1201 controprove su 1201.
- **Può fallire con un guscio sano?** Oggi no. Per dopo G3 ho provato solo il giudizio, con esiti scritti da me: `mem_la_*`
  come il chip e `OMIT=` danno uscita 0 (1188 controprove su 1188); lo stesso con `OMIT=mem_la_read` e quella sola a 0
  (1190 su 1190). Se G3 cambia la riga `always @(posedge clk) begin` la costruzione si ferma e lo dice: è già nel piano.
- **La spiegazione senza reset è giusta?** Sì. `chip_last_case` (una sola riga diversa, `picorv32.v:1880`) dà
  `001111111111111111111111` come il guscio; il chip normale dà 24 zeri. Due dettagli del testo sono da correggere (sotto).

## Rilievi

1. **BASSO. "i 26 `full_case`" è falso: sono 10** (`RISULTATI.md:59`). `grep -o full_case picorv32.v | wc -l` dà 10, con
   `parallel_case` dà 16: 26 è la somma dei due nomi. `genera.py` infatti scrive "26 `full_case`/`parallel_case`".
   Correzione: "i 10 `full_case`".
2. **BASSO. La soluzione proposta al thread UVM c'è già** (`RISULTATI.md:58`, "scriverlo fra i limiti di G1-G2 con questo
   esempio"). `g1-g2/RISULTATI.md` a 6db27969, r. 260-263, dice già che `cpu_state` a 0 non è nessun caso del suo `case`, che
   Verilator non fa niente e il FNX-IR prende l'ultimo, e che "un banco che non fa il reset all'inizio può vedere il guscio
   diverso dal chip". Correzione: citare quel limite e dire che K1 lo conferma da cocotb, con la sequenza di `mem_valid`.
3. **BASSO. I file C++ da aggiungere sono tre, non due** (`RISULTATI.md:64`). `k1.py shell-args /g /g12 /w` stampa
   `guscio_picorv32.cpp`, `guscio_comune.cpp` e `nomi.cpp` (`k1.py:38-39`).
4. **BASSO. Non è scritto che 5 delle 13 uscite non si muovono mai** (`RISULTATI.md:8-10`). `pcpi_insn`, `eoi` e `trace_data`
   sono costanti (resoconto di `genera.py`). `pcpi_valid` va a 1 solo con `WITH_PCPI` (`picorv32.v:1592, 1769`) e
   `trace_valid` solo con `ENABLE_TRACE` (r. 1517-1519, 1866, 1894), e tutti e due i parametri sono 0. Il confronto è vero,
   ma su quelle 5 dimostra solo che restano a 0. Correzione: una frase nella risposta in breve.
5. **BASSO. Il comando a mano scritto nel `Makefile` fa fallire dei test anche con un guscio sano** (`Makefile:1-3`). Non
   dice di dare `COCOTB_TEST_FILTER`, quindi partono tutti i test di `test_k1.py`, anche `write_output`, che vuole `on_top`.
   Provato sul guscio già costruito, con i soli `write_output` e `no_reset`: "picorv32 contains no child object named u",
   PASS=1 FAIL=1. Anche `internal` lì fallisce, come previsto da Q10. `rerun.sh` dà il filtro e non è toccato.
   Correzione: aggiungere al commento `COCOTB_TEST_FILTER='\.ports$'`.

## Da chiudere prima del commit (non contati)

- `RISULTATI.md:18-19` dice già MISURATO da zero anche a c1ad3fd4: alle 17:14 quella corsa non aveva ancora esiti. Ho
  visto solo la prima prova (`try/`), che torna. La frase vale quando `new/work/results.txt` dice "ALL 23 RUNS".
- La cartella `risultati/`, citata alle righe 25 e 79, non c'è ancora.

## Che cosa ho controllato e che cosa no

- **Controllato:** tutto il codice di K1, `banco.py` e `test_pico.py` di K0, il guscio generato, le differenze fra i due
  commit; i numeri di `RISULTATI.md` con `base/work/results.txt`, `versions.txt` e i resoconti di `genera.py` (91 scambi, versioni,
  Vcycle, 307.385, `reg_pc` 144, circa 36 µs in K0); che c1ad3fd4 è l'ultimo commit che tocca `g1-g2/`; `EXTRA_ARGS` in
  `Makefile.verilator`.
- **Non controllato:** la corsa finale a c1ad3fd4; un guscio vero con le `mem_la_*`, che non esiste ancora; che gli strumenti di
  sintesi prendano sempre l'ultima voce di un `full_case` (l'ho visto solo per il nostro convertitore).
- Prove mie in `/tmp/rev-k1-codice-esterno/` (`t.py`, `r.py`). Nessun file del repository cambiato, tranne questo.
