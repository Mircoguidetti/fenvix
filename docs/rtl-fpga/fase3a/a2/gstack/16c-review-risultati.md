# 16c: gstack `review` (full review, `--all-specialists`) sulle correzioni del giro 2 di RISULTATI-A2.md (22/12/2026)

Revisore indipendente (un'altra istanza di Claude). Diff: `git diff b28c687c f73762cc --`
`docs/rtl-fpga/fase3a/a2/RISULTATI-A2.md`, `lab/rtl-fpga/fase3a/a2/`, `lab/rtl-fpga/fase3a/risultati/a2-misura-extra/`.
Tra `f73762cc` e `HEAD` questi file non cambiano. Ho letto i rilievi del giro 2 (`15b`, `15c`) per dire se sono chiusi.
Non ho letto i file `16*.md`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti su questa macchina, file temporanei in `/tmp/a2-ris3c/`):**
  - `divisione_da_b.py` rifatto su `/tmp/a2/div/div-oggi.pkl` + `div-oggi-s2.pkl` / `div-oggi-s3.pkl`:
    - esce con 0 e scrive "78173 registri, 1457 letture anticipate";
    - i due file sono **byte per byte uguali** (sha256 `ca8a00ce…` e `b964fb88…`) a quelli usati per le corse,
      `/tmp/a2/divx/div-oggi-s{2,3}-come-a.pkl`.
  - Codice di `dividi_fpga.py` r. 221-240: `fpga_reg[i]` e `blocco_pozzo[('r', nome)]` sono tutti e due
    `blocco[vert[k]]`. Quindi la costruzione di `fpga_nome` da `blocco_pozzo` è giusta per come è scritto il codice,
    non solo nel caso provato.
  - Codice di `misura.py` (`divisione_oggi`, `carica`, `padroni_pacchi`, `fissa_per`, ramo `a`): con
    `--divisione-oggi FILE` già presente, (a) carica quel file e non ricalcola niente.
  - Le 5 uscite in `a2-misura-extra/` confrontate con le uscite (b) di `a2-misura/` (sotto, punto 1);
    `confronto_extra.py` rifatto: uscita uguale a `confronto.txt`.
  - `otto.py --matrice` rifatto sulle 5 uscite nuove: uguale ai 5 file `.otto`.
  - La tabella nuova rifatta per 3 righe con un conto mio in awk, che non usa `confronto_extra.py`.
  - I cali del VCPL rifatti a mano.
  - `verdetto.py` e `righe.py` rifatti: uguali ai file salvati. `prova_controllo.sh`: `PROVA CONTROLLO: OK`.
  - 20 mutanti miei di `controllo_verdetto.awk`, provati con `prova_controllo.sh` in una copia
    (`/tmp/a2-ris3c/mut/`).
  - I 3 ingressi guasti del rilievo 15b MEDIO 2, più altri 4.
  - Controllo segreti sul diff: niente.
- **NON verificato:**
  - non ho lanciato `misura.py` né `corse.sh` (vietato). Che `misura.py` si fermi se riceve la divisione costruita
    da `div-A2-s2.pkl` (BASSO 2) l'ho visto solo leggendo il codice;
  - i "9 mutanti dell'awk presi su 9" del documento: non so quali siano (sono nei file `16*.md`, che non dovevo
    leggere). Ho fatto mutanti miei;
  - i comandi esatti delle 5 corse in più non sono salvati nel repo (`corse.log` ha solo nomi e ore). Quale
    divisione hanno usato l'ho ricavato dalle uscite (punto 1 sotto);
  - gawk non c'è sulla macchina: ho usato mawk 1.3.4.

## Come è andata la skill

- **Skill:** gstack → `review`, versione completa (`full-workflow.md`, `review-army.md`, `edge-case-audit.md`, liste
  degli specialisti). Ho aperto `gstack-review-log --start review` e `--start edge-case-audit`; i record sono chiusi
  con `--finish`.
- **Gate scan:** `gstack-gate-diff b28c687c` prende tutto il diff fino a `HEAD`, quindi anche file di altri lavori.
  - Nel mio campo c'è un solo hunk: `[0656ca2d835f] RH-13 a2/divisione_da_b.py`. È il `# noqa: E402` sull'import
    dopo `sys.path.insert`, lo stesso schema di `misura.py`.
  - Raccomandazione: B) tenere, giustificato (verificato). Disposizione: `open`, perché la scelta è automatica
    (deciso da Claude, da rivedere).
  - `prova_controllo.sh` lo gate scan non lo riconosce come prova (Prior learning applied:
    `gate-diff-misses-italian-test-names`, 8/10, 21/12). L'ho letto a mano: aggiunge 6 ingressi guasti e 2 casi
    della regola, e non toglie né allenta niente.
  - **Gate edits:** 1 elencato, 1 letto, 0 rilievi (1 `open`, raccomandato "tenere").
- **Banned terms:** il repo non ha una lista.
- **Specialisti:** `select --all-specialists` dice `Dispatching 10 specialists: security, data-migration,
  api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting.`
  - In questa sessione non c'è lo strumento Agent, quindi ho applicato io le liste.
  - Testing → BASSO 1. Cross-cutting / edge-case → BASSO 2. Maintainability e simplification → solo note.
  - Gli altri sei non trovano niente su cui lavorare: niente rete, database, API o stati. I pickle letti sono file
    del progetto.
- **Revisore esterno della skill:** `gstack-codex-probe preflight` → `CODEX_MODE: not_installed`;
  `gstack-outside-voice runners`: tutti `UNAVAILABLE`.
  - Non ho lanciato un'altra istanza di Claude: l'istanza indipendente di questa revisione sono io.
  - Il revisore esterno nuovo lo lancia chi mi ha lanciato (regola di CLAUDE.md).
- **Punti di approvazione della skill:**
  - Fix-First (passo 5): non correggo, scrivo solo il rapporto (deciso da Claude, da rivedere).
  - Aggiornamento di gstack e domanda sulla telemetria: saltati, perché sono impostazioni dell'account e io sono un
    sotto-agente (deciso da Claude, da rivedere).

## I rilievi del giro 2: sono chiusi?

| Rilievo | Stato | Prova |
| --- | --- | --- |
| 15b MEDIO 1 (il "passa" di A2 (a) poggia su una sola divisione) | **chiuso** | r. 80-98: 5 compilazioni in più. A2 su s2 e s3 alza il margine e abbassa il VCPL in tutte e 6 le coppie, ognuna con un solo ordine (lo scrive il documento). Tutti i numeri sono rifatti (sotto) |
| 15b MEDIO 2 (l'awk non si ferma su `inf`, `nan`, testo) | **chiuso** | i 3 ingressi del 15b ora escono con 2 e senza riga `CONTROLLO`. Anche `-inf`, `0x1000` e VCPL `05266` escono con 2 |
| 15b BASSO 1 / 15c BASSO 2 ("(b) no" vale solo a k 96) | **chiuso** | r. 154-155. A k 80, seme per seme, A2 (b) sta sotto oggi (b): 5.009 < 6.084, 5.741 < 6.307, 6.252 < 6.504. Quindi "sì" è giusto |
| 15b BASSO 2 / 15c BASSO 1 (dopo FERMO stampa il verdetto) | **chiuso** | c'è `if (fermo) exit 2` in testa all'`END`; la prova ora guarda anche `CONTROLLO`. Il mio mutante M5 (senza questa riga) lo prende la prova |
| 15b BASSO 3 (la prova non copre le righe doppie né la regola) | **chiuso** | `dop22` prende M1 (senza `vista`); i casi `uguale` e `leggero` prendono M7 e M8 e il controllo di parità. Resta un buco diverso: BASSO 1 qui |
| 15c consiglio (nessun caso per `$7 < $6`) | **chiuso** | caso `rovescio`; il mio mutante M3 è preso |

## Confermati (rifatti dai dati)

1. **`divisione_da_b.py` costruisce davvero la divisione (b) nella forma (a).**
   - `blocco_pozzo` è copiato com'è.
   - `fpga_nome` e `anticipa` vengono da `blocco_pozzo`: su `div-oggi.pkl` la costruzione dà gli stessi campi salvati
     da `divisione_oggi`, con 0 differenze su 78.173 registri (lo controlla lo script stesso, r. 31-37, e io l'ho
     rifatto).
   - Per come è scritto il codice deve essere così: `dividi_fpga.py` r. 224-226 e 240 danno a tutti e due lo stesso
     `blocco[vert[k]]`.
   - **Prova da capo a fondo:** `oggi-k96-su-oggi-s2.txt` è uguale a `a2-misura/oggi-k96-b-s2.txt` riga per riga.
     Sono uguali km1 113.786, VCPL 5.662, `vcpl_fpga`, parole, istruzioni e la matrice 8 × 8. Cambiano solo
     `divisione`/`id`/`metodo`, i secondi e la memoria.
   - **Le corse di A2 hanno usato proprio s2 e s3.** In `A2-k*-su-oggi-s2` la matrice è uguale a quella di oggi s2
     tranne le righe 1 e 6; in `A2-k*-su-oggi-s3` tranne la riga 3. Sono le righe degli scrittori dei contatori,
     come in a0, dove cambiano le righe 3 e 6.
   - Il km1 sale di 980 in tutti e tre i casi: 113.786 → 114.766 (s2), 113.299 → 114.279 (s3) e 113.539 → 114.519
     (a0). È lo stesso km1 a k 80 e a k 96.
   - Non è la divisione A2 (b): quella ha km1 114.816, 116.080 e 116.643.
2. **Tabella "Non vale per una sola divisione" (r. 87-94):**
   - `confronto_extra.py` rifatto dà un'uscita uguale a `confronto.txt`, e i file `.otto` rifatti sono uguali.
   - Il mio conto awk (VCPL dalle uscite, `TX_NS` dai `.otto`/`a2-otto`) ridà 1,0329→1,3506 / 1,2422→1,5381 (a0 80),
     1,0720→1,3472 / 1,2957→1,5351 (s3 96) e 0,9988→1,4472 / 1,1996→1,6463 (s2 80).
   - Tutte le 36 cifre della tabella arrotondano giusto; "0,999" vale 0,9988.
   - I cali del VCPL sono −13,4 %, −10,3 %, −21,9 %, −19,6 %, −8,3 % e −9,1 %: "da −8 % a −22 %" è giusto.
   - "Ridà esattamente il VCPL di prima (5.662)" è giusto, e anzi ridà tutta l'uscita.
3. **"Tutte con uscita 0":** `misura.py` scrive l'uscita solo alla fine di `main()`, e dopo non c'è nessun
   `sys.exit`. Le 5 uscite sono intere (24 righe, nessuna `ATTENZIONE`, `parole_conto_mio` = `parole_scambiate`), e
   il `.txt.log` di ognuna è uguale al suo `.txt`.
4. **`prova_controllo.sh`** fa quello che dice il documento (r. 34-36).
   - Ci sono 11 ingressi guasti, contati nel `for` della r. 13. Ognuno cambia l'ingresso (`cmp`), esce con 2 e non
     stampa `CONTROLLO`.
   - I due casi fatti apposta danno "piano B" sia con l'awk sia con `verdetto.py`. Li ho rifatti a mano:
     - `uguale`: tutti i confronti escono "uguale";
     - `leggero`: in tutte e 4 le righe A2 è "meglio" nel pesante e "peggio" nel leggero.
   - I casi `nan` (in `$7`), `testo`, `rovescio` e `dop22` li prende un solo controllo ciascuno (rispettivamente
     regex, regex, `$7 < $6` e `vista`): sono prove vere di quel controllo.
5. **Mutanti miei** (20; M14, `passa++`, è uguale all'originale e non conta):

   | Presi dalla prova (12) | Non presi (7) |
   | --- | --- |
   | M1 senza `vista`, M2 senza regex t_x, M3 senza `$7<$6`, M5 senza `fermo` nell'`END`, M7 senza `cl != "peggio"`, M8 "tiene" sempre, M9 oggi sempre (a), M11 senza `≥ 1000`, M13 senza il controllo del VCPL, M16 oggi sempre (b), M18 "passa" sempre, M20 oggi (b) senza a0 | M4 senza `> 35000`, M6 `>=` in "meglio", M15 `<=` in "peggio", M12 senza `NF != 7` (la riga vuota la prende l'id sconosciuto), M10 (a0 tolto solo dal minimo: sui dati veri non cambia niente), **M17 conta solo k 80** (BASSO 1) |

6. **Testi nuovi:**
   - r. 17-18 "sez. 1": la tabella sta in sez. 1 (r. 50-106);
   - r. 154-155: giusto;
   - r. 206 "c'è su tutte e 3 le divisioni": giusto per le 6 coppie misurate (con il limite del punto "Aperti" 1);
   - `verdetto.py` e `righe.py` non sono cambiati e ridanno i file salvati.

## Rilievi

### BASSO 1: `prova_controllo.sh` non prova che servono tutti e due i k

- **Mutante M17:** in `controllo_verdetto.awk` la riga `if (!passa) tiene = 0` diventa
  `if (!passa && k == 80) tiene = 0`. Così basta k 80 per dire "A2 tiene".
- `prova_controllo.sh` su M17 dà `PROVA CONTROLLO: OK` (rc 0).
- **Perché passa:** l'ingresso vero passa a tutti e due i k. I due casi fatti apposta (`uguale`, `leggero`) non
  passano a nessuno dei due: lo mostra l'uscita rifatta (`A2 a k 80: non passa`, `A2 a k 96: non passa`).
- La regola "i due k" è una delle 4 parti del verdetto (piano sez. 3), e l'awk è il secondo conto del verdetto.
- Il documento non scrive che la prova la copre, e sui dati veri l'esito è giusto: per questo il voto è BASSO.
- **Correzione possibile:** un terzo caso, con A2 = oggi solo a k 96 e l'ingresso vero a k 80. Deve dare
  "piano B", con l'awk e con `verdetto.py`.

### BASSO 2: `divisione_da_b.py` accetta come (b) anche una divisione di A2

- **Riga:** il solo controllo su B è `divisione_da_b.py:27`, `if a['fnx_sha'] != b['fnx_sha']`. Ma `fnx_sha` è lo
  sha del file FNX-IR di oggi anche nelle divisioni di A2, perché A2 si fa in memoria dallo stesso file.
- **Comando:**
  `python3 -I a2/divisione_da_b.py /tmp/a2/div/div-oggi.pkl /tmp/a2/div/div-A2-s2.pkl /tmp/a2-ris3c/sbagliata-A2-s2.pkl`
  stampa `scritta …: 76073 registri, 1457 letture anticipate; costruzione provata su div-oggi.pkl` ed esce con 0.
  - `div-oggi-s2.pkl` e `div-A2-s2.pkl` hanno lo stesso `fnx_sha` `cc58e734`, ma `impronta` diversa (`a7d0667d` e
    `5a78efe7`) e chiavi diverse: 80.576 e 78.476 pozzi.
- **Effetto sui risultati: nessuno.**
  - Le corse hanno usato s2 e s3 di oggi (Confermati 1). Il file rifatto da me è uguale byte per byte a quello usato.
  - `misura.py` si fermerebbe in `padroni_pacchi`, perché i contatori di oggi non sono nella divisione di A2. Questo
    l'ho visto solo nel codice, non lanciato.
- **Correzione possibile:** controllare che B abbia le stesse chiavi di `div-oggi.pkl`:
  `set(b['blocco_pozzo']) == set(a['blocco_pozzo'])`.

## Note (non sono errori)

- **[ADVISORY] Commento della prova:** `prova_controllo.sh` r. 2-3 elenca ancora solo i 5 ingressi vecchi.
- **[ADVISORY] Numero nel commento:** la r. 25 dice "pesante 0,66-0,78" per oggi nel caso `leggero`. Il conto dà
  0,6339-0,6557 (k 80) e 0,6881-0,7769 (k 96), cioè 0,63-0,78. Il caso funziona lo stesso.
- **[ADVISORY] Riga che non scatta mai:** in `controllo_verdetto.awk` la regola `fermo { exit 2 }` (r. 10) non
  scatta mai, perché ogni `fermo = 1` è seguito da `exit 2`. Si può togliere.
- **Riproducibilità:** le due divisioni costruite stanno in `/tmp/a2/divx/`, non nel repo, e i 5 comandi non sono
  scritti in un file. Si rifanno con `divisione_da_b.py` (uguale byte per byte, sopra) e con la riga d'uso scritta
  in `confronto_extra.py`. Basta una riga con i 5 comandi in `corse.log` o nel documento.

## Edge-case audit (inline)

EDGE-CASE AUDIT (inline):
- `divisione_da_b.py`: con B di A2 esce con 0 (BASSO 2). Con argomenti mancanti dà `IndexError` e rc 1: non dà un
  risultato sbagliato. L'uscita è scritta in modo atomico (`MS.salva`, `os.replace`).
- `controllo_verdetto.awk`: tutti gli ingressi guasti provati (11 della prova e 7 miei) escono con 2 e senza
  verdetto. `1e3 7.5e3` è accettato, come in `verdetto.py`: è un numero valido. Il VCPL `05266` è rifiutato
  dall'awk e accettato da `verdetto.py`: l'awk è più stretto, e un esito sbagliato non esce.
- `confronto_extra.py`: legge la prima riga `vcpl ` e la prima `TX_NS`; i file hanno una riga sola di ciascuna.
  Non ci sono casi che diano numeri sbagliati in silenzio.
- Severità più alta: Low. Blocks: no. Recommendation: tenere com'è e aggiungere il caso "un solo k" (BASSO 1),
  perché è l'unica parte della regola che la prova non copre.

## Aperti (cosa li deciderebbe)

1. **Calo del VCPL su s3:** −8,3 % (k 80) e −9,1 % (k 96), con un solo ordine. Su a0 il calo cambia molto con
   l'ordine: da −5,9 % (k 80, a2: 6.123 → 5.763) a −24,4 % (k 96, a2). Il calo c'è in tutte le coppie misurate, ma
   su s3 è dentro quella forbice. Lo deciderebbero A2 e oggi su s3 con gli ordini a1 e a2: 4 compilazioni. Il
   verdetto non cambia, e il margine pesante su s3 sale di +0,24 / +0,28, più del rumore d'ordine visto in (a).
2. **Perché scende il VCPL:** resta aperto, come scrive il documento (r. 206).

## Pre-Landing Review: 2 issues (0 critical, 2 informational)

- [INFORMATIONAL] (9/10) lab/rtl-fpga/fase3a/a2/prova_controllo.sh:20-31 — nessun caso con un solo k che non passa; il mutante M17 (conta solo k 80) passa la prova (BASSO 1)
- [INFORMATIONAL] (9/10) lab/rtl-fpga/fase3a/a2/divisione_da_b.py:27 — `fnx_sha` non distingue una divisione di oggi da una di A2; con `div-A2-s2.pkl` esce con 0 (BASSO 2)

Gate edits: 1 listed, 1 read, 0 findings — 0 kept, 0 restored, 1 open (RH-13 `# noqa: E402` in
`a2/divisione_da_b.py`, raccomandato "tenere": è lo stesso schema di `misura.py`).

## Esito

**PULITO.** Rilievi: CRITICO 0, ALTO 0, MEDIO 0, BASSO 2.

- Tutti i rilievi del giro 2 sono chiusi (15b MEDIO 1-2 e BASSO 1-3; 15c BASSO 1-2 e il consiglio).
- `divisione_da_b.py` costruisce davvero la divisione (a) uguale alla (b): lo dicono il codice, il file rifatto
  uguale byte per byte e l'uscita di oggi su s2 uguale in tutto.
- La tabella nuova torna con i file.
- `prova_controllo.sh` prova quello che dice.
- Il revisore esterno della skill non è disponibile (Codex non installato, nessun runner): va lanciato da chi mi ha
  lanciato.
