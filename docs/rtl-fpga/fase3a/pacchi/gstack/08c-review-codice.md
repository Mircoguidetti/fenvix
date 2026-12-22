# Opzione pacchi: revisione delle correzioni del giro 2 sul codice (revisore indipendente, 22/12/2026)

Diff rivisto: `git diff 86703d33 501830a8 -- lab/rtl-fpga/fase3a/pacchi lab/rtl-fpga/fase3a/risultati/pacchi
docs/rtl-fpga/fase3a/pacchi/RISULTATI-PACCHI.md`. Sono 6 file, +104 −31. Ho letto i rilievi del giro 2 in
`gstack/06b-*` e `gstack/06c-*`. Non ho letto `gstack/07-correzioni-codice-giro2.md`, come chiesto, e nemmeno
`gstack/08b-*`, che è comparso durante la revisione: così resto indipendente.

**Esito: PULITO.** Ci sono 0 CRITICO, 0 ALTO, 0 MEDIO e 3 BASSO provati. I rilievi del giro 2 sono chiusi e le
correzioni non rompono niente.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato.** Tutto eseguito su questa macchina. I programmi miei sono in `/tmp/rev08c.y4uD/s/`, fuori dal repo,
  con `python -I -B`, così non si scrivono `__pycache__`.
  - `prova_pacchi.py 1000` dà `PROVA PACCHI: OK` ed esito 0, in 401 s (in parallelo con altre prove). Le 4 righe
    sono identiche a `risultati/pacchi/prova-pacchi.txt` (`diff`: vuoto).
  - `mutanti_pacchi.py 150` dà 16 su 16 ed esito 0, in 686 s. Le 18 righe sono identiche a
    `risultati/pacchi/mutanti-pacchi.txt` (`diff`: vuoto).
  - `strumenta.py 1000` conta, sui 1.000 circuiti della prova 3, le catene, i contatori nelle catene e i nomi
    `anticipa/<n>` di d0 contro quelli del FNX-IR impacchettato. Mette una spia su `fissa_per` e non cambia niente.
    Vedi la domanda 1.
  - `mut_check.py A` rimette il controllo di prima (solo `f.regs`, r. 106) e lancia `casi_apposta`.
    `mut_check.py B 150` usa il mutante `m_anticipa_per_nome`: per i semi che lo prendono, stampa i nomi
    `anticipa/<n>` e le FPGA che si avrebbero per ordine e per nome.
  - `prefissi.py 60` dice per quali N `prova_contatori(N)` si ferma senza mutanti. Poi ho eseguito davvero
    `prova_pacchi.py 7` e `prova_pacchi.py 8`.
  - Ho letto `compila_pacchi.py`, `prova_pacchi.py` e `mutanti_pacchi.py` per intero. Ho letto anche le parti usate
    di `compila_fpga.py` (F = 1, r. 199-200: senza `anticipa`), `catene_mux.py` (`trova`, `N_MIN = 8`),
    `anticipa.py` (r. 88-90) e `a2/misura.py` (`padroni_pacchi`, `fissa_per`).
- **NON verificato:**
  - `prova_c64.py`: non l'ho rifatto, come chiesto;
  - `a2/prova_impacchetta.py`, `a2/prova_misura.py` e `a2/prova_controllo.sh`: non li ho rifatti, perché il diff
    non tocca `a2/`;
  - chip veri diversi dal 64 core.

## Skill gstack

- Ho usato `review` in modalità full review, con `--all-specialists`, sul diff limitato ai 6 file.
- `gstack-review-precision select` dà "Dispatching 10 specialists". In questo contesto non ho uno strumento per
  lanciare altri agenti. Per questo ho applicato io le liste degli specialisti che toccano questo diff (testing,
  cross-cutting e casi limite) e la checklist principale. Security, data-migration, api-contract, design e
  performance non hanno niente a cui applicarsi in questo diff. Per gstack quindi la revisione è registrata
  come `completed:false`, con `specialists: {}`.
- Codex non è installato (`CODEX_MODE: not_installed`): non c'è un revisore esterno della skill.
- Questo rapporto è la seconda opinione indipendente chiesta dal chiamante: ho ricevuto solo i file e la domanda.
- Scansione dei test (`gstack-gate-diff`): non riconosce i nomi italiani delle prove (lezione già salvata
  `gate-diff-misses-italian-test-names`). Per questo ho letto a mano i pezzi di diff delle prove (sotto, domanda 2).
- Etichette di gstack: il rilievo B1 è "CRITICAL" per gstack, perché è un errore di comportamento verificato
  (esce con 1 su codice giusto). `gstack-review-precision gate` lo tiene (confidenza 9/10). Con la scala del
  progetto è BASSO, perché le corse documentate (1000, 150 e il difetto 300) non lo toccano. Gli altri due rilievi
  sono "INFORMATIONAL".

## Risposte alle domande

1. **I circuiti della prova 3 trasformano davvero catene che usano contatori: sì.** Prima erano 0 su 1.000 (06b
   M2). Uscita di `strumenta.py 1000`:

   ```
   {'compilati': 1000, 'catene_f': 541, 'catene_con_cont': 535, 'catene_con_cont_impacc': 352,
    'con_info_catene': 401, 'fissa_chiamata': 746, 'con_ant': 734, 'nomi_diversi': 353, 'fpga_diverse': 353,
    'nomi_diversi_e_catene': 353}
   per F (fissa chiamata, nomi diversi): {4: [260, 123], 2: [244, 117], 8: [242, 113]}
   ```

   - In 541 circuiti con `catene` accese, `catene_mux.trova` trova catene da almeno 8 mux.
   - In 535 di questi le catene leggono contatori, e in 352 almeno uno di quei contatori è impacchettato.
   - Il punto di 06b M2 è che i nomi `anticipa/<n>` cambiano fra d0 e il FNX-IR impacchettato. Ora succede in 353
     dei 746 circuiti con F > 1, con ogni F (2, 4 e 8). Lì `fissa_per` deve abbinarli per ordine, e lo fa: la prova
     passa.
2. **Il controllo per F funziona.** Il codice è a `prova_pacchi.py` r. 388-392. Per ogni F chiede almeno un registro
   nuovo ogni 2 circuiti compilati. Su tutti i circuiti insieme, con N ≥ 50, chiede almeno un bus diviso e almeno un
   circuito con catene. Ora sta dentro `prova_contatori`, quindi lo usa anche `mutanti_pacchi.tutta` (06c B1
   chiuso). Lo prende il mutante A di 06c (`niente pacchi con F 4 o 8`): `prova 3, F 4: 0 registri nuovi su 36
   circuiti compilati`. Lo prende anche il mutante B (`solo il contatore del caso R1`).
   - Pezzo di test allentato: il vecchio `pacchi >= compilati` sul totale ora è `2*q >= c` per F, cioè più debole sul
     totale e più forte per F. Sui numeri salvati (503/254, 679/244, 1.200/260, 1.682/242) passano tutti e due. Il
     mutante A passava il vecchio controllo (06c) e non passa il nuovo. Quindi non è un allentamento che lascia
     passare un difetto noto.
   - Va corretto un caso limite: con N piccolo il controllo si ferma su codice giusto (B1, sotto).
3. **Le memorie `anticipa/...` danno `ErrorePacchi`: sì.** `compila_pacchi.py` r. 106 ora guarda
   `f.regs` + `f.mems`. `casi_apposta` prova la memoria `anticipa/22` con F 2: dà `ErrorePacchi`, e con
   `pacchi=False` compila.
   - Se si rimette il controllo di prima (solo registri, `mut_check.py A`), la prova lo vede:
     `preso: Sbagliato: nome riservato anticipa/22: non si ferma con ErrorePacchi`.
   - Con F = 1 non c'è fermata, ed è giusto: `compila_fpga` con F = 1 non chiama `anticipa`
     (`compila_fpga.py` r. 199-200). Il documento dice "con F > 1".
4. **I 3 mutanti nuovi sono presi per il motivo giusto: sì.**
   - `niente pacchi con F 4 o 8`: lo prende il controllo per F, alla F colpita (F 4: 0 su 36).
   - `solo il contatore del caso R1`: lo prende il controllo per F a F 1 (0 su 33). È il controllo nuovo, non il
     caso R1, che con questo mutante passa.
   - `anticipa/<n> abbinati per nome`: preso con `ErroreDividiFpga: pozzi dello stesso vertice in due FPGA`.
     `mut_check.py B 150` mostra che la causa è proprio quella di 06b M2. Lo prendono 39 semi su 150. Primo seme:

     ```
     seme 2 F 2 catene True: ErroreDividiFpga: pozzi dello stesso vertice in due FPGA: ('r', 'anticipa/49')
        anticipa in g  : ['anticipa/47', 'anticipa/49', 'anticipa/52', 'anticipa/57', 'anticipa/62', ...]
        anticipa in d0 : ['anticipa/42', 'anticipa/44', 'anticipa/47', 'anticipa/52', 'anticipa/57', ...]
        FPGA per ordine: [1, 1, 1, 1, 1, 1, 1, 1, 1, 1]  per nome: [1, 'manca->0', 1, 1, 'manca->0', ...]
     ```

     Sono gli stessi nomi, ma spostati: per nome mancano, e il mutante li mette nella FPGA 0. Per ordine sono tutti
     nella FPGA 1.
5. **I numeri del documento corrispondono alle uscite salvate: sì.** Ci sono 4.064 registri nuovi, 896 bus divisi,
   401 circuiti con catene, 258 casi e 16 su 16. La somma per F fa 254 + 244 + 260 + 242 = 1.000 circuiti e
   503 + 679 + 1.200 + 1.682 = 4.064 registri. Le mie due corse sono identiche ai file salvati.

## Rilievi

### Confermati (errori provati)

**B1 — BASSO (gstack: CRITICAL, 9/10). Il controllo per F si ferma su codice giusto quando N è piccolo.**
`prova_pacchi.py` r. 388-390 (`if 2 * q < c: raise Sbagliato(...)`) vale con qualsiasi N. Il controllo dei bus e
delle catene a r. 391, invece, ha la guardia `n >= 50`. Un solo circuito con F 8 e tutti i contatori esclusi basta
a fermare la prova:

```
$ python -I -B prova_pacchi.py 7
prova 1 e 4 (spenta; senza contatori pacchi=True): 7 circuiti con lo stesso sha256
SBAGLIATO: prova 3, F 8: 0 registri nuovi su 1 circuiti compilati
esito 1
$ python -I -B prova_pacchi.py 8   ->   PROVA PACCHI: OK, esito 0
```

`prefissi.py 60` dice che, fra 1 e 60, il caso succede solo per N = 7: il seme 6 è l'unico con F 8 e ha 0 registri
nuovi. È BASSO perché le corse del documento (1000 e 150) e il difetto (300) non lo toccano. Però il docstring
dice "Uso: ... [N]" senza un minimo. **Correzione:** mettere anche il controllo per F sotto `n >= 50`, oppure
saltare le F con meno di circa 10 circuiti compilati.

**B2 — BASSO (gstack: INFORMATIONAL). Il documento dice "per ogni F" anche per i bus divisi e le catene, ma la
prova li conta solo sul totale.** `RISULTATI-PACCHI.md` r. 23-25 dice: "per ogni F (1, 2, 4, 8) almeno un registro
nuovo ogni 2 circuiti compilati, almeno un bus diviso fra FPGA e almeno un circuito con catene di mux trasformate".
Il codice controlla per F solo i registri nuovi (r. 388-390). I bus divisi e le catene sono sul totale, e solo con
N ≥ 50 (r. 391). Con F = 1 i due conti non possono nemmeno essere diversi da 0:

- un bus non si divide con una FPGA sola;
- `con_catene` legge `info['catene']`, che con F = 1 manca (commento a r. 379). Infatti `con_info_catene` = 401
  viene tutto dai 746 circuiti con F > 1, perché ci sono 541 circuiti con catene trovate in tutto.

Non lascia passare difetti noti. **Correzione:** nel documento, "per ogni F almeno un registro nuovo ogni 2
circuiti; in tutto (con N ≥ 50) almeno un bus diviso e almeno un circuito con catene".

**B3 — BASSO (gstack: INFORMATIONAL). "3 MEDI e 1 BASSO, tutti sulle prove" non è esatto.**
`RISULTATI-PACCHI.md` r. 78 dice che i rilievi del giro 2 sono tutti sulle prove. Però 06b M1 ("una memoria che
si chiama `anticipa/<n>` ferma `pacchi=True` con `fnx.ErroreFnx`") era sul comportamento di `compila_fpga_pacchi`. Si
è corretto nel codice dell'opzione, a `compila_pacchi.py` r. 106, e nel docstring. "Nessun programma sbagliato"
invece è giusto. **Correzione:** "3 MEDI e 1 BASSO: uno sul codice (una memoria `anticipa/...` si fermava con un
altro errore), gli altri sulle prove; nessun programma sbagliato".

### Corretti (i rilievi del giro 2 sono chiusi)

1. **06b M1 (memoria `anticipa/<n>` con `ErroreFnx`): chiuso.** Domanda 3. Il controllo vale anche per le memorie,
   il documento e il docstring lo dicono, e la prova se ne accorge se il controllo manca.
2. **06b M2 (la prova 3 non trasformava catene): chiuso.** Domanda 1. Il mutante di 06b ora è in `MUTANTI` ed è
   preso per il motivo giusto (domanda 4).
3. **06c M1 (controllo solo sui totali): chiuso nel codice.** Il controllo ora è per F e prende il mutante A.
   Restano le parole del documento sui bus e sulle catene (B2).
4. **06c B1 (controllo fuori da `mutanti_pacchi.tutta`): chiuso.** Il controllo è dentro `prova_contatori`, e il
   mutante B è in `MUTANTI` ed è preso.
5. **06c N1 e N2: chiusi.** Il docstring non dice più "solo su nomi riservati". "2 MEDI e 3 BASSI" del giro 1 ora
   torna con il mio conto di 06c.
6. **Le correzioni non rompono niente.** Le due corse danno uscite identiche a quelle salvate. `pacchi=False`
   resta `return CF.compila_fpga(f, F, **kw)`. La generazione delle catene cambia i circuiti della prova 3 e dei
   casi apposta (265 → 258), ma tutti restano giusti.

### Aperti

Nessun CRITICO, ALTO o MEDIO. Restano da correggere, o da scrivere con il motivo, i 3 BASSI B1, B2 e B3. Poi la
correzione ripassa da un revisore nuovo.

## Esito

Un giro: CRITICO 0, ALTO 0, MEDIO 0, BASSO 3 (B1, B2, B3). **PULITO** (zero CRITICO e zero ALTO provati).
