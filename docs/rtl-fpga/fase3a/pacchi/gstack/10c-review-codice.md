# Opzione pacchi: revisione delle correzioni del giro 3 sul codice (revisore indipendente, 22/12/2026)

Diff rivisto: `git diff 501830a8 50d7c35d -- lab/rtl-fpga/fase3a/pacchi lab/rtl-fpga/fase3a/risultati/pacchi
docs/rtl-fpga/fase3a/pacchi/RISULTATI-PACCHI.md`. Sono 5 file, +120 −37. Ho letto i rilievi del giro 3 in
`gstack/08b-*` e `gstack/08c-*`. Come chiesto, non ho letto `gstack/09-correzioni-codice-giro3.md`.

**Esito: PULITO.** Ci sono 0 CRITICO, 0 ALTO, 0 MEDIO e 2 BASSO provati. I rilievi del giro 3 sono chiusi, a parte
un resto del caso "N piccolo" (B1): ora capita con N da 50 a 59, invece che con N = 7.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato.** Tutto è stato eseguito su questa macchina, al commit 50d7c35d, con
  `/home/claude/strumenti/venv/bin/python -I -B`. I miei programmi sono in `/tmp/rev10c.B3IM/s/`, fuori dal repo.
  - `prova_pacchi.py 1000` dà `PROVA PACCHI: OK` ed esito 0, in 7 min 39 s (in parallelo con altre 3 corse).
    Le 4 righe sono identiche a `risultati/pacchi/prova-pacchi.txt` (`diff` vuoto).
  - `mutanti_pacchi.py 150` dà 20 su 20 ed esito 0, in 16 min 35 s. Le 23 righe sono identiche a
    `risultati/pacchi/mutanti-pacchi.txt` (`diff` vuoto).
  - `gen.py 1000` conta, seme per seme, i casi nuovi del generatore (senza compilare).
  - `perseme.py 1000` rifà il ciclo di `prova_contatori`, con gli stessi semi e la stessa chiamata a `una`, e salva
    il contributo di ogni seme. `analizza.py` dice poi, per ogni N fra 50 e 1000, se i controlli finali si fermano.
    Tutti i 1000 semi passano i controlli di `una`.
  - `prova_pacchi.py` eseguita davvero con N = 7, 50, 59 e 60.
  - `mut08b.py`: i mutanti di 08b scritti come cambi di testo nella sorgente di `compila_pacchi.py` (nel processo,
    nessun file cambia), ognuno con `mutanti_pacchi.tutta(150)`. Ne ho aggiunto uno mio, su `alfa` nel secondo passo.
  - Ho letto per intero `compila_pacchi.py`, le parti cambiate e chiamate di `prova_pacchi.py` e
    `mutanti_pacchi.py`, `a2/impacchetta.py` (`NOME`, `CONTATORE`), `a2/misura.py` (`fissa_per`) e `fnx.registro`.
- **NON verificato:**
  - `prova_c64.py`: non l'ho rifatto, come chiesto;
  - le prove di A2: non le ho rifatte, perché il diff non tocca `a2/`;
  - chip veri diversi dal 64 core.

## Skill gstack

- Ho usato `review` in modalità full review, con `--all-specialists`.
- `gstack-review-precision select --all-specialists` dà "Dispatching 10 specialists". Però conta 2.096 righe,
  perché guarda tutto il ramo da 501830a8 e non solo i 5 file del diff.
- In questo contesto non ho uno strumento per lanciare altri agenti. Ho quindi applicato io la checklist
  principale e le liste che toccano questo diff: testing, cross-cutting, casi limite e gate integrity. Security,
  data-migration, api-contract, design, performance e state-machines non hanno niente a cui applicarsi: sono prove
  e documento, senza rete, dati o interfaccia. Per gstack la revisione è registrata come `completed:false`, con
  `specialists: {}`.
- Codex non è installato (`CODEX_MODE: not_installed`), quindi la skill non ha un revisore esterno. Questo rapporto
  è la seconda opinione indipendente: ho ricevuto solo i file e la domanda.
- Etichette di gstack:
  - B1 è "CRITICAL" per gstack, perché è un errore di comportamento verificato: esce con 1 su codice giusto.
    `gstack-review-precision gate` lo tiene, con confidenza 9/10. Con la scala del progetto è BASSO, per lo stesso
    motivo di 08c B1: le corse documentate (1000 e 150) e quella di difetto (300) non lo toccano;
  - B2 è "INFORMATIONAL".
- Gate integrity: il diff mette sotto `n >= 50` anche il controllo per F. Il motivo è misurato (08c B1) e il
  controllo non cambia per N ≥ 50, quindi non è un rilievo.

## Risposte alle domande

1. **Il generatore produce davvero i casi nuovi: sì.** Uscita di `gen.py 1000`, sui semi di `prova_contatori`:

   ```
   totali su 1000 {'interni': 609, 'zeri': 76, 'doppi': 27, 'fuori': 135, 'countx': 65, 'count_a': 70}
   ```

   - **Contatori interni:** `fnx.registro(nome, w, init, interno=False)`. Il quarto argomento posizionale è
     `interno` e resta dopo `leggi_testo`: 609 contatori interni.
   - **Zeri davanti:** `count_0<n>`, cioè 76.
   - **Indice doppio:** `count_0` accanto a `count`, cioè 27. Il doppio nasce solo se il contatore 0 si chiama
     `count`; altrimenti il nome c'è già e si scarta.
   - **Nomi fuori regola:** `countx` (65) e `count_<n>_a` (70). Tutti e due non passano `IP.NOME.fullmatch`.
   - **Alfa diverso da 1:** 38 circuiti compilati con KaHyPar, F > 1 e alfa 0,25 o 3. `una` confronta d0 con
     `dividi_fpga(g0, F, alfa=alfa)`.
   - I conti coincidono con quelli della prova salvata.
2. **I 4 mutanti nuovi sono presi per il motivo giusto: sì.** Ognuno si ferma con l'errore che nomina proprio il
   caso tolto:
   - zeri davanti: `ErrorePacchi: ... b2/tl2axi4/count_020: indice con zeri davanti`;
   - fuori regola: `ErrorePacchi: ... b0/tl2axi4/count_33_a: contiene tl2axi4/count ma non segue la regola`;
   - interni: `ErrorePacchi: ... b0/tl2axi4/count_5: contatore interno`;
   - alfa: `Sbagliato: ... seme 84 (F 2, kahypar ...): d0 non è la divisione attesa`. 84 = 4·21, quindi è un seme
     con alfa ≠ 1 e KaHyPar.

   I mutanti di `mutanti_pacchi.py` sono riscritture delle funzioni. Le ho confrontate riga per riga con
   l'originale: tolgono solo il controllo nominato. Per sicurezza ho rifatto anche i mutanti esatti di 08b
   (`mut08b.py`), che 08b dava come SFUGGE. Ora sono presi tutti:

   ```
   zeri: PRESO (35 s) ErrorePacchi: impacchettamento: b2/tl2axi4/count_020: indice con zeri davanti
   fuori: PRESO (51 s) ErrorePacchi: impacchettamento: b0/tl2axi4/count_33_a: contiene tl2axi4/count ma non segue la regola dei nomi
   interno: PRESO (45 s) ErrorePacchi: impacchettamento: b0/tl2axi4/count_5: contatore interno
   alfa: PRESO (60 s) Sbagliato: contatori, seme 84 (F 2, kahypar, catene True, solo_tagliate False): d0 non è la divisione attesa (kahypar)
   alfa2: SFUGGE (108 s)
   ```

   `alfa2` è il mio mutante: nel secondo passo (`divisione_fissa`) toglie `alfa`. È equivalente. `fissa_per`
   (`a2/misura.py` r. 85-96) dà una FPGA a ogni pozzo (registri, memorie e uscite), oppure si ferma con
   `ErroreMisura`. Quindi la seconda divisione è tutta fissata e alfa non conta. Non è un rilievo.
3. **Con N piccolo la prova non si ferma più su codice giusto: quasi.**
   - Il caso di 08c (N = 7) è chiuso: `prova_pacchi.py 7` dà `PROVA PACCHI: OK`, esito 0.
   - Sotto N = 50 non si fa nessun controllo finale.
   - Da 50 a 1000 si ferma solo con N da 50 a 59 (B1, sotto).
4. **I numeri del documento sono quelli delle uscite salvate: sì.**
   - 3.780 registri nuovi, 836 bus divisi, 431 circuiti con catene, 283 casi e 20 su 20 coincidono con
     `prova-pacchi.txt` e `mutanti-pacchi.txt`.
   - Le mie due corse sono identiche a quei file.
   - La somma per F fa 256 + 239 + 262 + 243 = 1.000 circuiti e 665 + 993 + 487 + 1.635 = 3.780 registri.
   - Il conto dei rilievi del giro 3 ("1 MEDIO e 4 BASSI") torna con 08b (M1, B1) e 08c (B1, B2, B3).
   - Una frase sul giro 2 non torna (B2, sotto).

## Rilievi

### Confermati (errori provati)

**B1 — BASSO (gstack: CRITICAL, 9/10). Con N da 50 a 59 la prova si ferma su codice giusto: "nessun caso di
doppi".** `prova_pacchi.py` r. 409-411 chiede, quando `n >= 50`, almeno un caso di ognuno dei conti nuovi. Il
primo indice doppio però compare solo al seme 59:

```
$ python -I -B prova_pacchi.py 50   ->  SBAGLIATO: prova 3: nessun caso di doppi   esito 1 (19 s)
$ python -I -B prova_pacchi.py 59   ->  SBAGLIATO: prova 3: nessun caso di doppi   esito 1 (18 s)
$ python -I -B prova_pacchi.py 60   ->  PROVA PACCHI: OK                           esito 0
$ python -I -B /tmp/rev10c.B3IM/s/gen.py 1000 ...
doppi primo seme con un caso: N = 60 ; N>=50 con conto 0: (50, 59)
$ python -I -B /tmp/rev10c.B3IM/s/analizza.py perseme.json
nessun caso di doppi : N = 50 .. 59 (10 valori)
N da 50 a 1000 : valori che si fermano su codice giusto = 10
```

- È la stessa classe di 08c B1, spostata da N = 7 a N da 50 a 59.
- Tutti gli altri controlli (per F, bus divisi, catene, interni, zeri, fuori regola, alfa) passano per ogni N
  fra 50 e 1000.
- È BASSO perché le corse del documento (1000 e 150) e quella di difetto (300) non lo toccano. Però il docstring
  dice "Uso: ... [N]" senza un minimo, e né il docstring né il documento dicono che i controlli valgono solo da
  N = 50.
- **Correzione**, una di queste:
  - alzare la soglia a `n >= 60`, o a 100 per avere margine. I semi sono fissi, quindi il valore è esatto;
  - oppure fare in modo che il doppio compaia prima, per esempio più spesso o su un seme fisso;
  - in ogni caso, scrivere nel docstring e nel documento da quale N valgono i controlli di presenza.

**B2 — BASSO (gstack: INFORMATIONAL). Il conto dei rilievi del giro 2 non torna.** `RISULTATI-PACCHI.md` r. 85-86
dice: "3 MEDI e 1 BASSO, e nessun programma sbagliato: 2 sono sulle prove, 1 sulle memorie `anticipa/` nel codice
dell'opzione". Così sono 3 rilievi su 4. Nei rapporti del giro 2 i rilievi sono:

- 06b M1, una memoria `anticipa/<n>`: sul codice dell'opzione;
- 06b M2, la prova 3 che non trasforma catene: sulle prove;
- 06c M1, il controllo solo sui totali e una frase del documento: sulle prove e sul documento;
- 06c B1, il controllo fuori da `tutta`: sulle prove.

Quindi sono 3 sulle prove (o 2 sulle prove e 1 su prove e documento) e 1 sul codice. **Correzione:** "3 sono sulle
prove (uno anche sul documento), 1 sulle memorie `anticipa/` nel codice dell'opzione".

### Corretti (i rilievi del giro 3 sono chiusi)

1. **08b M1 (contatori interni, zeri davanti, nomi fuori regola mai generati; 3 mutanti sfuggiti): chiuso.**
   Domande 1 e 2. Il generatore li produce, la prova chiede che compaiano, e i 3 mutanti esatti di 08b ora sono
   presi, con l'errore giusto.
2. **08b B1 (alfa mai provato): chiuso.** Ci sono 38 casi con alfa ≠ 1. Sono presi sia il mutante di 08b sia
   `alfa ignorato`.
3. **08c B1 (N = 7 si ferma su codice giusto): chiuso per N = 7.** Resta B1 sopra, con N da 50 a 59.
4. **08c B2 (le parole "per ogni F" anche per bus e catene): chiuso.** Il documento ora separa il conto per F dai
   conti sul totale.
5. **08c B3 (giro 2 "tutti sulle prove"): corretto in parte.** Ora c'è il rilievo sul codice, ma il conteggio è
   sbagliato (B2).
6. **Le correzioni non rompono niente.**
   - Le due corse danno uscite identiche a quelle salvate.
   - I 1000 semi di `prova_contatori` passano tutti i controlli di `una`.
   - I 300 di `casi_apposta`, che ora hanno anche i nomi strani, compilano e sono giusti (283 con contatori non
     accettati o bus ignorati).
   - `compila_pacchi.py` non è cambiato.
   - In `una`, `alfa` va a `kw` solo se è diverso da 1, quindi le chiamate di prima restano uguali.

### Aperti

Nessun CRITICO, ALTO o MEDIO. Restano da correggere, o da scrivere con il motivo, i 2 BASSI B1 e B2. Poi la
correzione ripassa da un revisore nuovo.

## Comandi

```
cd lab/rtl-fpga/fase3a/pacchi
/home/claude/strumenti/venv/bin/python -I -B prova_pacchi.py 1000                    # OK, uguale al file salvato
/home/claude/strumenti/venv/bin/python -I -B mutanti_pacchi.py 150                   # 20 su 20, uguale al file salvato
/home/claude/strumenti/venv/bin/python -I -B prova_pacchi.py 7|50|59|60              # OK | SBAGLIATO | SBAGLIATO | OK
/home/claude/strumenti/venv/bin/python -I -B /tmp/rev10c.B3IM/s/gen.py 1000 /tmp/rev10c.B3IM/gen.json
/home/claude/strumenti/venv/bin/python -I -B /tmp/rev10c.B3IM/s/perseme.py 1000 /tmp/rev10c.B3IM/perseme.json
/home/claude/strumenti/venv/bin/python -I -B /tmp/rev10c.B3IM/s/analizza.py /tmp/rev10c.B3IM/perseme.json
/home/claude/strumenti/venv/bin/python -I -B /tmp/rev10c.B3IM/s/mut08b.py zeri|fuori|interno|alfa|alfa2 150
```

## Esito

Un giro: CRITICO 0, ALTO 0, MEDIO 0, BASSO 2 (B1, B2). **PULITO** (zero CRITICO e zero ALTO provati).
