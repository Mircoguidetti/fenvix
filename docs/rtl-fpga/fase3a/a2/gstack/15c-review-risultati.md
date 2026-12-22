# 15c: gstack `review` (full review, `--all-specialists`) sulle correzioni del giro 1 di RISULTATI-A2.md (22/12/2026)

Revisore indipendente (un'altra istanza di Claude). Diff: `git diff 7f7b7a07 b28c687c --` `RISULTATI-A2.md`,
`a2/controllo_verdetto.awk`, `a2/prova_controllo.sh`. Ho letto i rilievi del giro 1 (`14b`, `14c`) per dire se sono
chiusi. Non ho letto i file `15*.md`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti su questa macchina, temporanei in `/tmp/a2-ris2c/`):**
  - `righe.py` rifatto sulle 22 uscite: byte per byte uguale a `risultati/a2-ingresso-verdetto.txt`;
    `verdetto.py` rifatto: byte per byte uguale a `risultati/a2-verdetto.txt`; `controllo_verdetto.awk` (nuovo)
    sull'ingresso vero: uguale a `risultati/a2-verdetto-controllo.txt`; `prova_controllo.sh`: `PROVA CONTROLLO: OK`;
  - la tabella "Da dove viene il guadagno" rifatta con un mio programma (`/tmp/a2-ris2c/scomponi.py`), che prende i
    VCPL dalle uscite `a2-misura/*.txt` e i t_x (`TX_NS`) dalle uscite `a2-otto/*.txt`, non dall'ingresso del verdetto;
  - la tabella lr10 riletta nei 6 file di `a2-otto/` (righe `lr10 ... con lo spostamento`);
  - "il verdetto non dipende dal t_x": rifatto con il controllo awk (t_x tutti 1.000 ns, t_x di A2 = quelli di oggi,
    × 1,5, × 2): sempre `CONTROLLO: A2 tiene`;
  - sha256 del FNX-IR: `impacchetta()` rifatto in memoria su `/tmp/a2/c64/rocket.fnx` (sha `cc58e734…`) dà
    `a451a2f9bd10dbab…`, uguale a `/tmp/a2/pk/a2.fnx`; le divisioni salvate della serie (`/tmp/a2/div/*.pkl`, lette con
    `pickletools`, senza aprirle) hanno tutte `fnx_sha cc58e734…`, quindi la serie ha compilato proprio quel file;
  - `misura.py` r. 111-206 (`carica` controlla sha256 e impronta), `dividi_fpga.py` r. 217 (`c.setSeed(seme)`),
    `prova_misura.py` r. 52-64 (prova di `rimescola`), `PIANO-A2.md` r. 15-16, `corse.log` e date dei file;
  - 9 mutanti di `controllo_verdetto.awk` contro `prova_controllo.sh` (sotto, "Edge-case audit");
  - controllo segreti sul diff (chiavi, token, password): niente.
- **NON verificato:**
  - non ho lanciato `misura.py` né `corse.sh` (vietato): non ho rifatto la divisione KaHyPar del seme 2 per vedere se
    esce uguale a quella riusata (vedi "Aperti");
  - non ho rifatto la simulazione del numero "per caso";
  - gawk: non c'è sulla macchina, ho usato mawk 1.3.4.

## Come è andata la skill

- Skill: gstack → `review`, versione completa (`full-workflow.md`, `review-army.md`, `edge-case-audit.md`, liste degli
  specialisti). `gstack-review-log --start review` e `--start edge-case-audit` fatti.
- **Gate scan:** `gstack-gate-diff 7f7b7a07` → `listed=0`. Per la lezione salvata `gate-diff-misses-italian-test-names`
  (Prior learning applied, 8/10, 21/12) ho letto a mano: il diff aggiunge una prova nuova (`prova_controllo.sh`) e
  non indebolisce nessuna prova esistente. **Gate edits: none** (una prova aggiunta, nessuna tolta o allentata).
- **Banned terms:** nessuna lista nel repo.
- **Specialisti:** il selettore dice `Dispatching 10 specialists: security, data-migration, api-contract, design,
  performance, state-machines, testing, maintainability, simplification, cross-cutting.` In questa sessione non c'è
  lo strumento Agent, quindi non ho potuto lanciare un sotto-agente per ciascuno: ho applicato io le liste. Security,
  data-migration, api-contract, design, performance e state-machines non hanno niente su cui lavorare (niente rete,
  segreti, database, API, stati). Testing e cross-cutting danno BASSO 1; maintainability e simplification solo un
  consiglio (sotto).
- **Revisore esterno della skill:** `gstack-codex-probe preflight` → `CODEX_MODE: not_installed`;
  `gstack-outside-voice runners`: tutti `UNAVAILABLE`. Io non ho lanciato un'altra istanza di Claude: sono io
  l'istanza indipendente lanciata per questa revisione; il revisore esterno nuovo lo lancia chi mi ha lanciato
  (regola di CLAUDE.md).
- **Punti di approvazione della skill:** Fix-First (passo 5) → non correggo, solo rapporto (deciso da Claude, da
  rivedere). Aggiornamento di gstack e domanda sulla telemetria → saltati, sono impostazioni dell'account e io sono
  un sotto-agente (deciso da Claude, da rivedere).

## I rilievi del giro 1: sono chiusi?

| Rilievo | Stato | Prova |
| --- | --- | --- |
| 14c MEDIO 1 / 14b BASSO 1 (0,20-0,40) | **chiuso** | r. 171-172: 0,20-0,43 e 0,19-0,53, "nel caso pesante", regola scritta. Mio conto: 0,201-0,430 (k 80, oggi (a)), 0,187-0,526 (k 96, oggi (b)) |
| 14c MEDIO 2 / 14b MEDIO 1 (MISURATO sul verdetto) | **chiuso** | r. 3 e r. 46: "VCPL MISURATI, t_x STIMATI"; r. 72-75 dice che il verdetto regge cambiando il t_x e il margine assoluto no (0,91 con t_x × 2: mio conto 0,9083) |
| 14b MEDIO 2 (a k 96 il passa regge sul calo del VCPL) | **chiuso** | tabella r. 66-69, tutta rifatta da me (sotto) |
| 14c BASSO 1 ("il piano non si aspettava"; solo in (a)) | **chiuso in parte** | il piano r. 15-16 ora è citato (5.058 contro 5.376, giusto). Ma la frase nuova sul (b) è troppo larga: BASSO 2 sotto |
| 14c BASSO 2 / 14b BASSO 3 (3 casi strani) | **chiuso** | r. 142-143: 5.009/5.838, 5.741/5.781, 4.980/5.040 = ingresso; gli altri 3 (5.266/4.605, 5.763/4.450, 6.252/5.900) vanno al contrario: 3 su 6 |
| 14c BASSO 3 (s2 riusata) | **chiuso** | r. 42-44. `A2-k96-b-s2.txt` r. 5 `metodo fissa (divisione riusata da div-A2-s2.pkl)`; `div-A2-s2.pkl` ha `fnx_sha cc58e734…` e la stessa `impronta 5a78efe7…` di s1 e s3 (rifatte con KaHyPar) |
| 14c BASSO 4 (0,998 arrotondato a 1,00) | **chiuso** | r. 53, 68, 173: 0,998 (dato 0,9984) |
| 14c BASSO 5 (awk senza controlli né prova) | **chiuso in parte** | controlli aggiunti e prova salvata; i due casi del giro 1 (`oggi 80 b s1`, t_x in µs) ora escono con 2 (`sconosciuto`, `micro` della prova). Ciclo a mano: ora scritto come scelta nel commento (chiuso con il motivo). Resta BASSO 1 sotto |
| 14c BASSO 6 (percorso sbagliato) | **chiuso** | r. 33: `lab/rtl-fpga/fase3a/RISULTATI.md`; nessun altro `fase3a/RISULTATI.md` corto nel file |
| 14b BASSO 2 (capo basso di lr10) | **chiuso** | r. 158-162: le due letture, 0,56 / 0,67 e 0,65 / 0,74 (file `oggi-k*-a-a0.txt` e `lr10-capo-oggi-byte-k*-a0.txt`, riga 30); r. 178 "fra 0,56-0,74 e 1,17-1,34" = dal più basso al più alto dei capi bassi, e dei capi alti |
| 14b BASSO 4 (data) | **chiuso** | titolo r. 1 con la serie intera (r. 11 dice ancora "22/12", ma è la data dei controlli; il titolo basta) |
| 14c Aperto 1 (FNX-IR misurato = provato) | **chiuso** | sha rifatto da me, sopra |
| 14b Aperti 2-3 (per caso incerto; a1/a2 non riprovati) | **scritti** | r. 79-80 e r. 30-31 |

## Confermati (rifatti dai dati)

- **"Da dove viene il guadagno" (r. 66-69)**, dal mio programma (VCPL dalle uscite, t_x da `a2-otto/`; i t_x di (a)
  sono uguali nei 3 ordini, sia oggi sia A2):

  | k, pesante | Oggi (scelta) | Solo t_x di A2 | Solo VCPL di A2 | A2 (a) |
  | --- | --- | --- | --- | --- |
  | 80 | 0,9984-1,0329 (a) | 1,1300-1,1690 → meglio | 1,0904-1,2618 → meglio | 1,2341-1,4281 |
  | 96 | 1,0720-1,2237 (b) | 1,2079-1,3850 → uguale | 1,2468-1,4121 → meglio | 1,4111-1,5982 |

  Tutti i campi del documento giusti. Nota: a k 96 il "solo t_x" è sotto il massimo di oggi di 0,016 (1,2079 contro
  1,2237): è "uguale" di poco. Se si prende il VCPL di oggi (b) con i t_x di (b) seme per seme, viene 1,2191-1,3850,
  sempre "uguale"; solo mescolando VCPL di (b) e t_x di (a) verrebbe 1,2267 (meglio di 0,003). La frase "a k 96 il
  solo t_x non basta" tiene con le coppie coerenti.
- **t_x × 2:** caso peggiore di A2 (a) a k 80 0,9083 → "0,91" giusto. Verdetto con t_x cambiati (4 casi): sempre
  `A2 tiene`, come dice r. 72-74 citando 14c.
- **Per caso (r. 77-80):** "al più il più piccolo dei due (5,48 %)" è giusto per qualsiasi legame fra i due k
  (P(A e B) ≤ min); `a2-verdetto.txt` dice `rumore del seme sb = 0` a k 96: giusto.
- **lr10 (r. 158-159):** 0,56-0,94 / 0,65-1,08 / 1,17-1,42 (k 80) e 0,67-1,11 / 0,74-1,24 / 1,34-1,63 (k 96): uguali alla
  riga 30 dei file `a2-otto/`.
- **VCPL (r. 129-136):** (a) A2 4.980-5.763 e 4.450-5.040 contro oggi 6.084-6.294 e 5.135-5.888; (b) a k 96 A2
  5.781-5.900 contro oggi 5.135-5.798: giusti. Piano r. 15-16: 5.058 contro 5.376: giusto.
- **sha256 (r. 28-30):** giusto (sopra). **`rimescola` provato (r. 31):** `prova_misura.py` r. 52-64 lo prova sul caso
  a mano (stessi id, nomi cambiati solo ai contatori, testo uguale dopo aver rimesso nomi e ordine).
- **s2 riusata (r. 42-44):** `misura.py` r. 111-116 e 205-206 controllano sha256 del file e impronta del FNX-IR diviso;
  `dividi_fpga.py` r. 217 fissa il seme di KaHyPar.
- **Titolo (r. 1):** inizio 22:27 UTC (`corse.log` r. 1; file del primo risultato 22:44 UTC). La fine scritta è 06:15:
  l'ultimo file è delle 06:12:55 e `corse.log` delle 06:13:05 (UTC); 2 minuti, non lo conto come rilievo.
- **Sez. 4, r. 182-183 (`sbus` FPGA 6, `mbus` FPGA 3):** coerente con `fase2/risultati/a2-contatori-k96.txt` r. 5
  (padroni 3: 2.048, 6: 194). È una proposta, non un risultato.

## Rilievi

### BASSO 1: `controllo_verdetto.awk` non "si ferma": dopo `FERMO` stampa lo stesso il verdetto

In awk `exit` dentro una regola non ferma tutto: salta all'`END`, che gira lo stesso. Quando la riga sbagliata
arriva dopo le 22 righe buone (`nv` è già 22), l'`END` passa il suo controllo e stampa il verdetto intero. Il codice
d'uscita resta 2, quindi `prova_controllo.sh` (che guarda solo il codice) passa. Comandi (in
`lab/rtl-fpga/fase3a`):

```
{ cat risultati/a2-ingresso-verdetto.txt; tail -1 risultati/a2-ingresso-verdetto.txt; } > /tmp/a2-ris2c/doppia
awk -f a2/controllo_verdetto.awk /tmp/a2-ris2c/doppia; echo rc=$?
FERMO: riga sconosciuta o doppia: A2 96 b s3 5900 3684.894080063891 7684.103024857743
k 80: oggi (a) pesante 0.9984-1.0329 leggero 1.2008-1.2422
...
CONTROLLO: A2 tiene
rc=2
```

Stessa cosa con una riga vuota in fondo (`FERMO: riga senza 7 campi:` e poi `CONTROLLO: A2 tiene`, rc 2; qui
`verdetto.py` accetta il file con rc 0). Con l'ultima riga sbagliata (VCPL −5 o t_x in µs) stampa mezzo verdetto e poi
`MANCA: righe di A2 b a k 96`. Il documento r. 32 dice "si ferma con 2 su ingressi sbagliati": il codice 2 c'è,
"si ferma" no. Non tocca nessun numero (sull'ingresso vero il controllo è giusto) e chi confronta l'uscita con il file
salvato vede la differenza: per questo è BASSO. Correzione possibile: una variabile `fermo = 1` prima di ogni `exit 2`
nelle regole, e in testa all'`END` `if (fermo) exit 2`; nella prova, controllare anche che l'uscita non contenga
`CONTROLLO:`.

### BASSO 2: r. 130-131, "Con la divisione rifatta (b) no" vale solo a k 96

La frase dice che con la (b) A2 non abbassa il VCPL, e porta l'esempio di k 96. A k 80 è il contrario: A2 (b)
5.009-6.252 contro oggi (b) 6.084-6.504 (tabella r. 135 dello stesso documento; ingresso: `A2 80 b` 5.009 / 5.741 /
6.252, `oggi 80` a0 6.084, b s2 6.307, b s3 6.504), più basso sia nel minimo sia nel massimo. Correzione: "Con la
divisione rifatta (b), a k 96 no: …; a k 80 sì (5.009-6.252 contro 6.084-6.504)". Il verdetto non cambia.

## Consiglio (non è un errore)

- [ADVISORY] Nel controllo awk tre controlli si coprono fra loro (`vista`, `nv != 22`, `n[g] != 3`): togliendone
  uno alla volta la prova passa sempre, perché gli altri prendono lo stesso caso. Il controllo `$7 < $6` (t_x pesante
  sotto il leggero) invece non ha un caso nella prova: togliendolo, la prova passa. Non è un errore (la prova non
  dice di coprirlo), ma un caso "colonne scambiate" lo fisserebbe.

## Edge-case audit (inline)

Mutanti di `controllo_verdetto.awk` contro `prova_controllo.sh` (copia in `/tmp/a2-ris2c/m/`):

| Mutante | Prova |
| --- | --- |
| senza il controllo degli id attesi | FALLITA (preso) |
| senza il controllo t_x ≥ 1.000 ns | FALLITA (preso) |
| senza il controllo del VCPL | FALLITA (preso) |
| senza il controllo delle righe doppie | OK (lo copre `n[g] != 3`) |
| senza `nv != 22` | OK (lo copre `n[g] != 3`) |
| senza `MANCA` di A2 | OK (lo copre `nv != 22`) |
| senza `NF != 7` | OK |
| senza `$7 < $6` | OK (nessun caso) |
| pareggio `>=` → `>` nella scelta di oggi | OK (la prova non controlla la logica; il giro 1 l'ha provata con 650 ingressi contro `verdetto.py`) |

Altri ingressi strani provati: riga doppia in fondo, riga vuota in fondo, ultima riga con VCPL −5, ultima riga con t_x
in µs: tutti rc 2 (BASSO 1 per quello che stampano).

## Aperti (cosa li deciderebbe)

1. **"È la stessa che il seme 2 avrebbe rifatto" (r. 43-44):** il seme è fisso (`setSeed(seme)`), lo sha del file e
   l'impronta del FNX-IR diviso sono gli stessi, ma nessuna corsa ha rifatto la divisione del seme 2 per confrontarla
   (anche A2 k 80 s2 l'ha riusata). Lo deciderebbe una divisione KaHyPar del seme 2 rifatta e confrontata con
   `div-A2-s2.pkl` (è `misura.py`, che qui non potevo lanciare).
2. **"ma non lo sono" (r. 79, i due k non indipendenti):** è ragionevole (stesse divisioni a k 80 e k 96), ma non è
   misurato; non cambia niente, perché il documento ora usa solo il limite "al più 5,48 %", che vale sempre.

## Pre-Landing Review: 2 issues (0 critical, 2 informational)

Nel formato della skill sono INFORMATIONAL: BASSO 1 è un difetto vero del controllo awk, ma il codice d'uscita è
giusto e nessun numero cambia; BASSO 2 è una frase del documento.
- [INFORMATIONAL] (9/10) lab/rtl-fpga/fase3a/a2/controllo_verdetto.awk:9-13 — `exit 2` nelle regole porta all'`END`, che stampa il verdetto intero dopo `FERMO` (BASSO 1)
- [INFORMATIONAL] (9/10) docs/rtl-fpga/fase3a/a2/RISULTATI-A2.md:130-131 — "(b) no" vale solo a k 96; a k 80 A2 (b) 5.009-6.252 contro 6.084-6.504 (BASSO 2)

Gate edits: none (aggiunta una prova, `prova_controllo.sh`; nessuna prova tolta o allentata; `gstack-gate-diff` non
riconosce i nomi italiani, letto a mano).

## Esito

**PULITO** (0 CRITICO, 0 ALTO). Rilievi: CRITICO 0, ALTO 0, MEDIO 0, BASSO 2. Tutti i rilievi del giro 1 sono chiusi,
due in parte (14c BASSO 1 → BASSO 2 qui; 14c BASSO 5 → BASSO 1 qui). Tutti i numeri nuovi (tabella "Da dove viene il
guadagno", tabella lr10, 0,20-0,43 / 0,19-0,53, 0,91, sha256) tornano dai file. Revisore esterno della skill non
disponibile (Codex non installato, nessun runner): va lanciato da chi mi ha lanciato.
