# Revisore esterno, giro 7 (21/12/2026)

- **Commit rivisto:** `3d4521be` (diff `git diff d5f04c65 3d4521be -- lab/rtl-fpga/fase3a docs/rtl-fpga/fase3a/PIANO-3a.md`)
- **Conteggio:** 0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO (in una riga che il diff non tocca)
- **Giudizio: PULITO**

Revisore indipendente: ho letto solo i file del repository e la domanda. Non ho letto `docs/rtl-fpga/fase3a/gstack/`.
Tutte le prove sono state fatte in `/tmp/giro7-esterno/`. Ho copiato l'albero del commit con `git archive 3d4521be`. In
quella copia ho cambiato solo due percorsi: la cartella di uscita di `prova_otto.sh` (da `/tmp/fnx-3a-otto` a
`/tmp/giro7-esterno/fnx`) e `AWS=` in `costruisci.sh`, che ora punta a `/home/claude/ext/aws-fpga`, già al commit
`c0671419`. Così non ho scritto fuori da `/tmp/giro7-esterno/`. Non ho modificato file del repository, tranne questo
rapporto.

## Confermati

1. **PIANO-3a.md r. 171-172, "L_w ... e 0 se viene sotto zero".** Vero. In `otto.py` c'è `if l_w < 0: ... l_w = 0.0` e in
   `otto.awk` c'è `if (lw < 0) lw = 0`. Prova: con M2 = M1 = 250 e b(1) = 3, i due modi danno tutti e due
   `PCIM diretto: t_x(8) fra 6.87 e 16.28 µs`. È il valore con L_w = 0, fatto a mano:
   basso = 4000 + 1000 + 1000 + 871,6 = 6871,6 ns; alto = 1,5 × (4000 + 2000 + 1000 + 3584) + 404 = 16280 ns.
   Senza lo 0 verrebbe 6,86-16,26.
2. **r. 363, "`otto.py` lo scrive con un avviso, `otto.awk` stampa solo i t_x".** Vero. `otto.py` stampa
   `AVVISO: M2 - M1 - b(1) = -12 ns, sotto zero ...: L_w messo a 0`. `otto.awk` non ha nessun avviso: stampa solo le
   righe dei t_x, oppure `MANCA:` se manca una misura.
3. **r. 365, "`--cone` serve git 2.35 o più nuovo".** Vero.
   - Fonte: `builtin/sparse-checkout.c` alla versione v2.34.0. Le opzioni di `set` sono solo `OPT_BOOL(0, "stdin", ...)`
     (r. 666); `--cone` c'è solo in `init` (r. 403).
   - Fonte: `Documentation/git-sparse-checkout.txt` alla v2.35.0: "When `--cone` is passed ...". Le note di versione
     `RelNotes/2.35.0`, r. 78, dicono: "The "init" and "set" subcommands in "git sparse-checkout" have been unified".
   - Prova qui con git 2.43.0: `git init` vuoto, poi `git sparse-checkout set --cone sdk shared
     developer_resources/runtime_ami_builder`. Il codice di uscita è 0 e scrive `core.sparseCheckoutCone=true`, quindi
     funziona anche prima del fetch, su un ramo senza commit.
4. **r. 365, "Rocky 8.10 ha git 2.43".** Vero per la fonte a monte. RHSA-2024:4084 di Red Hat porta
   `git-2.43.5-1.el8_10.x86_64.rpm` per RHEL 8.10, che Rocky ricompila. Non ho potuto leggere il mirror di Rocky: il
   proxy rifiuta `dl.rockylinux.org` con un 403. La frase dice già "RIPORTATO", ed è corretto. Dice anche che la
   versione dentro l'immagine si vede solo accendendola: anche questo è corretto.
5. **r. 365, "se il clone fallisce la macchina lo dice con `FNX|ERRORE|aws-fpga non scaricato` e si spegne".** Vero
   leggendo `aws/sulla_macchina.sh` r. 40-43. Il blocco `git init ... set --cone ... fetch ... checkout` ha
   `|| { dice "ERRORE|aws-fpga non scaricato: ..."; fine rete; }`. `fine` scrive la riga `FINE` e fa
   `shutdown -h +$DOPO_FINE_MIN`; poi `exit 0`. Non l'ho eseguito, perché lo script chiama `shutdown`.
6. **`prova_otto.sh` r. 52, il `sed` tolto.** Il cambio non cambia niente. Ho fatto il file `prima.txt` con il `sed`
   vecchio e con quello nuovo: `cmp` dice che sono identici. La seconda espressione vecchia rimetteva al suo posto lo
   stesso testo (`&`), quindi non cambiava nulla.
7. **`prova_otto.sh` passa:** `PROVA OTTO: OK`, codice 0, sulla copia del commit.
8. **`prova_otto.sh` prova ancora (2c).** Ho rimesso l'`otto.awk` di `d5f04c65^`, quello che prendeva il minimo di tutte
   le chiamate. La prova fallisce con `ERRATO (awk): M4 non dell'ultima chiamata` e `PROVA OTTO: FALLITA`.
9. **Nuova sezione "Giro 6".** Quello che si può controllare nel repository torna:
   - le due frasi e il `sed` sono cambiati come dice;
   - nel repository manca davvero una prova della ricarica prima della chiamata sull'altro nodo NUMA: il caso 7b di
     `aws/test_macchina.sh` (r. 121-128) non conta i caricamenti dell'immagine;
   - nel repository manca davvero una prova della console "None": `test_aws_finto.sh` non ha nessun caso con la console
     `None`;
   - "un nodo solo (STIMATO)" è coerente con il piano, r. 110 e 338.

## Errori provati

1. **BASSO, `lab/rtl-fpga/fase3a/conto/prova_otto.sh` r. 56-60, caso (2d). Riga non toccata dal diff: è di prima.**
   Il commento dice "L_w a 0 nei due modi, con avviso". Però la prova controlla solo due cose: che l'avviso ci sia, e che
   python e awk diano lo stesso valore. Non controlla che il valore sia quello con L_w = 0.
   - Prova: in una copia ho tolto lo 0 dai due conti. In `otto.awk` ho tolto `; if (lw < 0) lw = 0`; in `otto.py` ho
     messo `pass` al posto di `l_w = 0.0`, lasciando l'avviso. Risultato: `PROVA OTTO: OK`. Se tolgo lo 0 solo in awk, la
     prova fallisce: `DIVERSI python e awk con L_w sotto zero`.
   - Peso: basso. Il codice di oggi è giusto (confermato 1), e il caso si presenta solo se M2 < M1 + 3 cicli.
   - Correzione: aggiungere in (2d) il controllo del valore atteso, fatto a mano:
     `grep -qF "PCIM diretto: t_x(8) fra 6.87 e 16.28" <<<"$AN" || { echo "ERRATO: L_w non messo a 0"; ok=0; }`.
     Senza lo 0 verrebbe 6.86 e 16.26.

## Aperti (non verificabili con le regole di questo giro)

- "Tutte e due hanno rimesso il codice vecchio in una copia e visto fallire le prove nuove" e "provate dai due revisori
  con varianti dei test (rapporti del giro 6)": stanno nei rapporti in `gstack/`, che non dovevo leggere.
- Il numero di nodi NUMA della f2.6xlarge e la versione di git dentro l'immagine `ami-00a9175da40155cbe`: si vedono solo
  accendendo la macchina. Il piano li segna già come STIMATO e RIPORTATO.
