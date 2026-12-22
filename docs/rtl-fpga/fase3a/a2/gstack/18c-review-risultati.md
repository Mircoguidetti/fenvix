# 18c: gstack `review` (full review, `--all-specialists`) sulle correzioni del giro 4 di RISULTATI-A2.md (22/12/2026)

Revisore indipendente (un'altra istanza di Claude). Diff: `git diff 17058264 e57e88ce --`
`docs/rtl-fpga/fase3a/a2/RISULTATI-A2.md` `lab/rtl-fpga/fase3a/a2/prova_controllo.sh`. Ho letto i rilievi del giro 4
(`17b`, `17c`) e, di `18-correzioni-risultati-giro4.md`, solo la tabella per i motivi dei punti non corretti.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti su questa macchina, temporanei solo in `/tmp/a2-ris5c/`):**
  - in `lab/rtl-fpga/fase3a/` e `docs/rtl-fpga/fase3a/` HEAD (70cc9f55) è uguale a e57e88ce (`git diff --stat` vuoto);
  - `bash a2/prova_controllo.sh` del repo: `PROVA CONTROLLO: OK`, rc 0;
  - il generatore dei casi sintetici estratto dallo script (`/tmp/a2-ris5c/gen.py`) e rilanciato: i 3 casi vecchi
    (`solo80`, `leggugu`, `minmax`) sono **byte per byte uguali** a quelli del generatore di 17058264 (`cmp`), quindi
    il cambio di `base()` (t_x leggero riga per riga) non tocca i casi già provati;
  - i margini dei 3 casi nuovi rifatti con un mio programma scritto da capo (`/tmp/a2-ris5c/mio.py`, ciclo
    1e6/27810 µs, non 35,958), più l'awk e `verdetto.py` su ognuno (sotto, "Confermati" 2);
  - 20 mutanti miei di `controllo_verdetto.awk` (`/tmp/a2-ris5c/mut.py`), ognuno provato con `prova_controllo.sh` in
    una copia (`/tmp/a2-ris5c/m/<nome>/`); l'awk del repo non è stato toccato;
  - un ingresso mio, valido, per un mutante non preso (`/tmp/a2-ris5c/sint/bleg_a0`, da `ap.py`);
  - le frasi nuove del documento contro `risultati/a2-verdetto.txt`, `a2-verdetto-controllo.txt`,
    `a2-ingresso-verdetto.txt`, `a2-misura/A2-k96-a-a0.txt`, `a2-misura/oggi-k96-a-a0.txt`;
  - il motivo di 17b B3 contro `a2/prova_verdetto.sh` (casi `val`, `tocca`, `pari`) e
    `risultati/a2-mutanti-verdetto.txt`, e contro i margini veri (parità nei dati);
  - strumenti della skill: `gstack-review-log --start` (review, edge-case-audit), `gstack-gate-diff`,
    `gstack-banned-terms`, `gstack-review-precision select --all-specialists`, `gstack-codex-probe preflight`,
    `gstack-outside-voice runners`.
- **NON verificato:**
  - non ho lanciato `misura.py`, `corse.sh` né `corse_extra.sh` (vietato dal compito);
  - i "14 mutanti dell'awk presi su 14" del documento (r. 38): nel repo non c'è un programma che li elenchi; ho fatto
    i miei 20;
  - `prova_verdetto.sh` e `mutanti_verdetto.py` non rilanciati: ho letto i casi e l'uscita salvata
    `a2-mutanti-verdetto.txt` (MISURATO dal suo autore il 22/12);
  - gawk non c'è sulla macchina: tutto con mawk 1.3.4.

## Come è andata la skill

- **Skill:** gstack → `review`, versione completa. La prima chiamata dello strumento Skill (`review`, eseguita a
  parte) ha rivisto un altro diff (fase 3, `fnx_host.c` e `test_guasti_cl.py`): fuori dal mio campo, non usata. Ho
  quindi seguito io `SKILL.md`, `full-workflow.md`, `review-army.md`, `edge-case-audit.md` e la checklist sul diff
  giusto.
  - Aggiornamento di gstack e telemetria: saltati, sono impostazioni dell'account e io sono un sotto-agente (deciso
    da Claude, da rivedere).
- **Gate scan:** `gstack-gate-diff 17058264` arriva fino a HEAD e vede altri lavori: 5 hunk, tutti in `fase3/banco`
  (fuori campo). Nel mio campo 0. `prova_controllo.sh` è una prova, quindi l'ho letta a mano: aggiunge 3 casi e un
  parametro a `base()`; non toglie né allenta nessun controllo (i 3 casi vecchi sono identici, vedi sopra).
- **Banned terms:** `none`.
- **Specialisti:** `select --all-specialists` → `Dispatching 10 specialists: security, data-migration, api-contract,
  design, performance, state-machines, testing, maintainability, simplification, cross-cutting.` In questa sessione
  non c'è lo strumento Agent: ho applicato io le liste. Il diff nel mio campo è di 37 righe (sotto 50: la skill
  salterebbe gli specialisti, `--all-specialists` li forza). Testing e cross-cutting: sotto. Gli altri 8: niente su
  cui lavorare (nessuna rete, database, API, interfaccia, stato, segreto).
- **Revisore esterno della skill:** `CODEX_MODE: not_installed`; `gstack-outside-voice runners`: tutti
  `UNAVAILABLE`. Non posso lanciare un'altra istanza (niente strumento Agent): l'istanza indipendente di questa
  revisione sono io; il revisore esterno nuovo lo lancia chi mi ha lanciato (regola di CLAUDE.md).
- **Punti di approvazione:** Fix-First (passo 5): non correggo, scrivo solo il rapporto (deciso da Claude, da
  rivedere).

## I rilievi del giro 4: sono chiusi?

| Rilievo | Stato | Prova |
| --- | --- | --- |
| 17b MEDIO 1 (mutanti M5, M6, M8 non presi) e 17c aperti 1-2 | **chiuso** | Rifatti da me: M5 (scelta col leggero) → `ERRATO: sceltaleggero non dà 'A2 tiene' (awk)`; M6 (solo (a)) → `ERRATO: solob ...`; M8 (`!passa && k == 96`) → `ERRATO: solo96 non dà 'piano B'`; anche il gemello `k == 80` → `ERRATO: solo80`. Tutti rc 1 |
| 17b BASSO 1 (VCPL di (b) "a k 80 sì") | **chiuso** | Nuova frase giusta: k 96 A2 (b) 5.781-5.900 contro 5.135-5.798 (5.781 < 5.798: si sovrappongono); k 80 5.009-6.252 contro 6.084-6.504 (6.252 > 6.084). "Due semi su tre sotto tutti quelli di oggi": 5.009 e 5.741 < 6.084, 6.252 no. Numeri da `a2-ingresso-verdetto.txt` |
| 17b BASSO 2 (numero "per caso" lontano dal "passa") | **chiuso** | r. 5 "al più 5,48 %, STIMATO, sez. 1" e r. 65 "12,57 % a k 80, 5,48 % a k 96" = `a2-verdetto.txt` (12.57 %, 5.48 %); la sez. 1 r. 103-106 spiega il "al più" |
| 17b BASSO 3 (parità non provate nell'awk) | **motivo regge** | (1) le parità sono provate su `verdetto.py`, che dà il verdetto: `prova_verdetto.sh` casi 8 `val` (tocca e parità piena → (a)), 9 `tocca` (leggero che tocca → uguale), 12 `pari` (minimo pari → decide il massimo); `a2-mutanti-verdetto.txt`: M1 `>=`, M2 `<=`, M3, M4 tutti PRESO. (2) Nei dati veri nessuna parità decide: minimi pesanti di oggi (a) e (b) 0,99840 contro 0,95566 a k 80, 1,06725 contro 1,07203 a k 96; nessun campo che tocca. Vedi BASSO 2 per la frase |
| 17b aperto (FPGA 3 senza spostamento) | **scritto, giusto** | r. 213: "a k 96 con a0, la FPGA 3 resta la più lenta: 5.058 contro 5.376". `A2-k96-a-a0.txt`: `vcpl_senza_sposta 5058`, `spostate 3:5058->tenuto`; `oggi-k96-a-a0.txt`: `vcpl_senza_sposta 5376`, `spostate 3:5376->tenuto`. La FPGA 3 è la più lenta prima dello spostamento in tutti e due |

## Confermati

1. **Le frasi nuove del documento** (r. 5, 65-66, 158-160, 212-213): numeri e regole tornano con i file di dati
   (tabella sopra). La regola dei campi applicata al VCPL ("uguale" se si sovrappongono) è simmetrica, quindi va bene
   anche se lì più basso è meglio.
2. **I 3 casi sintetici nuovi provano quello che dicono i commenti.** Margine = 250 × (35,95829 − t_x/1000) / VCPL;
   con t_x 10.000 ns il numeratore è 6.489,57.
   - **`solo96`:** k 80: oggi (a) VCPL 5.643 / 5.900 / 5.408 = 1,1500 / 1,0999 / 1,2000; oggi (b) = a0 + 5.794 /
     5.500 = 1,1201-1,1799; si sceglie (b) (1,1201 > 1,0999). A2 (a) 1,0999-1,2000 e A2 (b) 1,1201-1,1799: "uguale"
     tutti e due, non passa. k 96: A2 VCPL 4.635 / 4.326 / 4.476 = 1,4001 / 1,5001 / 1,4499, minimo 1,4001 > 1,1799:
     "meglio" nel pesante e nel leggero (t_x uguali), passa. Esito **piano B** (mio programma, awk, `verdetto.py`).
     Il caso è lo specchio di `solo80`; distanza minima da un confine 0,02.
   - **`solob`:** a tutti e due i k oggi (b) 1,1201-1,1799; A2 (a) 1,0999-1,2000 "uguale"; A2 (b) 1,4001-1,5001
     "meglio" nei due casi. Passa solo con (b): **A2 tiene**; `verdetto.py` dice "passa, con la divisione (b)".
   - **`sceltaleggero`:** oggi (a) VCPL 5.643 / 6.490 / 4.326 → pesante 1,1500 / 0,9999 / 1,5001; con t_x leggero
     1.000 ns il leggero è 1,5487 / 1,3466 / 2,0202. Oggi (b) = a0 + 5.900 / 5.408 (leggero 10.000 ns): pesante
     1,0999-1,2000, leggero 1,0999-1,5487. Come dice il commento: leggero di (a) 1,35-2,02, di (b) 1,10-1,55. Il
     pesante sceglie (b) (1,0999 > 0,9999); il leggero sceglierebbe (a) (1,3466 > 1,0999). Con (b): A2 (a)
     1,3000-1,4001, pesante "meglio" (1,3000 > 1,2000), leggero "uguale" (1,3000 < 1,5487 e 1,4001 > 1,0999): passa,
     **A2 tiene**. Col leggero: contro oggi (a) A2 (a) è "uguale" nel pesante (1,3000 < 1,5001) e A2 (b)
     1,0999-1,2000 "uguale": piano B. Distanza minima da un confine 0,10. Il t_x leggero 1.000 ns è proprio la
     soglia d'ingresso (`TX_MIN_NS = 1000`, awk `$6 + 0 < 1000`): valido, e se la soglia salisse la prova fallirebbe
     a voce alta, non in silenzio.
   - L'approssimazione 35,958 del generatore non cambia nessun esito: il mio programma usa 1e6/27810 e dà gli stessi
     giudizi.
3. **Mutanti (20):** presi 17, fra cui tutti quelli dei rilievi del giro 4, più: solo (b), leggero `== "meglio"`,
   pesante `!= "peggio"`, leggero ignorato, scelta col massimo, sempre (a), sempre (b), (b) senza a0 nel massimo
   pesante e nel massimo leggero, leggero di oggi preso dal pesante ((a) e (b)), "meglio" col massimo di A2, "peggio"
   col minimo di A2. Non presi 3:
   - `passa++` al posto di `passa = 1`: **equivalente** (stesso vero/falso), errore mio nel mutante;
   - (b) senza a0 nel **minimo pesante**: conta solo a parità esatta. a0 sta in (a) e in (b), quindi il minimo di
     (a) è ≤ a0; se a0 è il minimo di (b), il vero e il mutante scelgono tutti e due (b) o differiscono solo se i
     minimi sono pari. Il minimo pesante di oggi entra poi solo nel giudizio "peggio" del pesante, che non decide
     (serve "meglio"). Rientra nelle parità di 17b B3;
   - (b) senza a0 nel **minimo leggero**: cambia l'esito su un ingresso valido, vedi "Aperti" 1.

## Rilievi

- **BASSO 1 (documento non aggiornato), `RISULTATI-A2.md` r. 34-38:** dice ancora "su 5 casi fatti apposta dà
  l'esito atteso ... (`a2/prova_controllo.sh`: OK; 14 mutanti dell'awk presi su 14)" ed elenca 5 casi. Lo stesso
  commit cambia la prova a 8 casi (`prova_controllo.sh` r. 3: "su 8 casi fatti apposta"; r. 79 il `for` ha 6 casi
  sintetici, più `uguale` e `leggero`). Mancano `solo96`, `solob`, `sceltaleggero`; i "14 su 14" non si possono
  rifare (nessun programma nel repo). CLAUDE.md chiede che un numero superato si aggiorni nello stesso commit. Il
  verdetto non cambia; il documento descrive una prova più debole di quella che c'è.
- **BASSO 2 (frase letteralmente falsa in un commento), `prova_controllo.sh` r. 4-5:** "Le parità esatte (margini
  uguali al bit) ... sui dati veri non ci sono". Nei dati veri ci sono margini uguali al bit: il massimo pesante di
  oggi (a) e di oggi (b) è lo stesso a0, a tutti e due i k (`mio.py` sull'ingresso vero: 1,0328632759109053 a k 80
  e 1,2237468686741866 a k 96, uguali in (a) e (b); anche il leggero). Quello che è vero è che nessuna parità
  **decide**: i minimi pesanti differiscono (0,99840 contro 0,95566; 1,06725 contro 1,07203), quindi lo spareggio
  sul massimo non scatta, e nessun campo tocca un altro. Basta scrivere "nessuna parità che decida".

## Aperti (cosa li deciderebbe)

1. **(b) di oggi senza a0 nel minimo leggero** (`blmin = lmin[gb]`): la prova dà `PROVA CONTROLLO: OK`. Ingresso
   valido `/tmp/a2-ris5c/sint/bleg_a0` (margini pesanti come `leggugu` con A2 (a) 1,30-1,32, t_x leggero 5.000 ns
   solo in s2 e s3): oggi (b) leggero vero 1,1500-1,4072 (1,1500 è a0), del mutante 1,3357-1,4072; A2 (a) leggero
   1,3000-1,3201. Vero (mio programma, awk, `verdetto.py`): "uguale" → **A2 tiene**; mutante: 1,3201 < 1,3357 →
   "peggio" → **piano B**. Non è un rilievo: la prova non dice di coprire "a0 è il leggero più basso di (b)" (nei dati
   veri a0 è il leggero più alto di (b) a tutti e due i k). Lo deciderebbe aggiungere un caso così.
2. **"14 mutanti su 14"** (già aperto in 17c): lo deciderebbe un programma dei mutanti dell'awk salvato nel repo,
   come `mutanti_verdetto.py` per `verdetto.py`.

## Edge-case audit (inline)

EDGE-CASE AUDIT (inline):
- `prova_controllo.sh`, `base()` con `lo_o` tupla: con meno di 5 valori `zip` taglierebbe righe in silenzio, ma poi
  awk e `verdetto.py` si fermerebbero con 2 (righe mancanti) e la prova fallirebbe. Oggi le tuple hanno 5 valori.
  Severity: Low. Blocks: no.
- `sceltaleggero` usa t_x leggero = 1.000 ns, la soglia: valido oggi; se la soglia cambia la prova fallisce, non
  passa per sbaglio. Severity: Low. Blocks: no.
- `grep -q "VERDETTO: $atteso"` senza `-x` per `verdetto.py`: "A2 tiene" e "piano B" non sono uno dentro l'altro,
  quindi non c'è falso OK. Severity: Low. Blocks: no.

## Note (non sono errori)

- **[ADVISORY] `prova_controllo.sh` r. 35-39:** il commento numera solo "(3)-(5)" e cita `sintetici()`, che non
  esiste (il generatore è un heredoc). I 3 casi nuovi hanno il loro commento dentro il generatore.
- **[ADVISORY] `RISULTATI-A2.md` r. 65:** il "per caso" (12,57 %, 5,48 %) è per il "passa" della regola (una
  qualsiasi delle due divisioni), non per la sola divisione (a) a cui la frase è attaccata. Il numero è giusto.

## Pre-Landing Review: 2 issues (0 critical, 2 informational)

- [INFORMATIONAL] (8/10) docs/rtl-fpga/fase3a/a2/RISULTATI-A2.md:34-38 - "5 casi" e "14 mutanti su 14": la prova ne
  ha 8, numero non aggiornato.
- [INFORMATIONAL] (7/10) lab/rtl-fpga/fase3a/a2/prova_controllo.sh:4-5 - "sui dati veri non ci sono [parità]": ci
  sono massimi uguali al bit (a0), ma nessuna parità decide.

Gate edits: none: nel mio campo `gstack-gate-diff` non elenca hunk; a mano 1 letto (`prova_controllo.sh`: aggiunge
3 casi, i 3 vecchi identici byte per byte), 0 rilievi.

## Esito

**PULITO.** Rilievi: CRITICO 0, ALTO 0, MEDIO 0, BASSO 2.

- Tutti i rilievi del giro 4 sono chiusi (17b M1, B1, B2; 17c aperti 1-2); il motivo di 17b B3 regge.
- BASSO 1: `RISULTATI-A2.md` r. 34-38 dice ancora 5 casi (e "14 mutanti su 14"), la prova ne ha 8.
- BASSO 2: `prova_controllo.sh` r. 4-5 "sui dati veri [parità] non ci sono": ci sono massimi uguali (a0), nessuna
  che decida.
- Aperto: mutante "(b) senza a0 nel minimo leggero" non preso, su un caso che la prova non dice di coprire.
- Il revisore esterno della skill non c'è (Codex non installato, nessun runner): va lanciato da chi mi ha lanciato.
