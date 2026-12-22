# 21c: gstack `review` (full review, `--all-specialists`) sulle correzioni del giro 7 di RISULTATI-A2.md (22/12/2026)

Revisore indipendente (un'altra istanza di Claude). Diff: `git diff 9f3de2b3 2e95c389 --`
`docs/rtl-fpga/fase3a/a2/RISULTATI-A2.md` `lab/rtl-fpga/fase3a/a2/prova_controllo.sh` (4 righe cambiate; HEAD =
2e95c389, ramo `claude/agenti`). Ho letto i rilievi del giro prima (`20b`, `20c`). Non ho letto `gstack/20-*.md` né
`21b` (file non tracciato di un altro revisore).

**Esito: PULITO.** Rilievi: CRITICO 0, ALTO 0, MEDIO 0, BASSO 1.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti su questa macchina, temporanei solo in `/tmp/rev21c.WxXife/`):**
  - il commento di `toccaleggero` (`prova_controllo.sh` r. 88-90): caso rigenerato con il generatore estratto dallo
    script (r. 41-113), margini rifatti con un mio programma (`conto.py`, in float e in frazioni esatte) e letti
    dalle uscite di `controllo_verdetto.awk` e `verdetto.py` sul caso;
  - i rumori d'ordine per k di RISULTATI-A2.md r. 102-104 (massimo su minimo dei VCPL di a0, a1, a2, divisione (a))
    da `risultati/a2-ingresso-verdetto.txt`;
  - la frase "su s2 regge 4 su 4, su s3 1 su 4 (k 80 pesante: 1,03 contro 0,99)", in due modi indipendenti:
    (1) `conto.py` con VCPL e `TX_NS` da `risultati/a2-misura-extra/*.txt`/`*.otto` (oggi s2 e s3 a k 80 e oggi s3 a
    k 96 dall'ingresso del verdetto); (2) awk sui margini di `risultati/a2-misura-extra/confronto.txt` (regge se
    margine A2 / margine oggi > rumore A2 × rumore oggi);
  - `bash lab/rtl-fpga/fase3a/a2/prova_controllo.sh`: `PROVA CONTROLLO: OK`, rc 0, 31 s;
  - nel diff nessun segreto (grep di key/token/secret/password/chiavi private: niente); `gstack-banned-terms`: none;
  - strumenti della skill: `gstack-skill-start`, `gstack-review-log --start` (review ed edge-case-audit) e `--finish`,
    `gstack-review-precision select --all-specialists`, `gstack-gate-diff 9f3de2b3`, `gstack-codex-probe preflight`,
    `gstack-outside-voice runners`.
- **NON verificato:**
  - `mutanti_controllo.sh` non rilanciato (non nel diff; 11 min; il cambio in `prova_controllo.sh` è solo un
    commento dentro il blocco Python, quindi i mutanti non cambiano);
  - le compilazioni, la formula di t_x e i suoi ingressi (fuori dal diff);
  - specialisti come sotto-agenti: in questa sessione non c'è lo strumento Agent, li ho applicati io (sotto).

## Come è andata la skill

- **Skill:** gstack → `review`, completa (`review/SKILL.md`, `sections/edge-case-audit.md`, `review-army.md`,
  `plan-completion.md`, `checklist.md`). Il lancio della skill `review` in forma "forked" ha reso `[]` senza dire su
  quale diff: non lo conto come revisione e ho rifatto io tutti i passi sul diff chiesto.
  - Aggiornamento di gstack e telemetria (blocchi della partenza): saltati, sono impostazioni dell'account e io sono
    un sotto-agente senza utente (deciso da Claude, da rivedere).
  - Passo 1.5 (piano): l'intento è quello del commit 2e95c389 ("corretti i 2 bassi (commento 1,35, rumore per k)")
    e dei rilievi 20b (BASSO 1) e 20c (BASSO 1). Il diff dei 2 file fa solo quello: nessun cambio fuori campo.
- **Gate scan:** `gstack-gate-diff 9f3de2b3`: `listed=0 eligible=0`. Letto a mano: in `prova_controllo.sh` cambia
  solo una riga di commento (`#` dentro il blocco Python `<<'PY'`), nessun controllo tolto o allentato.
- **Specialisti:** `select --all-specialists` → `Dispatching 10 specialists: security, data-migration,
  api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting.`
  (Il conto delle righe dello strumento, 1.654, è sull'albero intero da 9f3de2b3; nel mio campo sono 4 righe.)
  Applicati da me:
  - testing / maintainability: il commento ora è vero (sotto); il rumore per k è vero tranne un arrotondamento
    (BASSO 1);
  - security: nessun segreto, nessuna rete, nessun codice eseguibile cambiato;
  - cross-cutting, data-migration, api-contract, design, performance, state-machines, simplification: niente su cui
    lavorare (un commento e una frase di testo).
- **Revisore esterno della skill:** `CODEX_MODE: not_installed`; `gstack-outside-voice runners`: tutti
  `UNAVAILABLE`. Il revisore esterno nuovo lo lancia chi mi ha lanciato (regola di CLAUDE.md).
- **Precision gate:** non richiesto (0 CRITICAL). **Fix-First:** non correggo, scrivo solo il rapporto.

## Confermati

1. **Commento di `toccaleggero`: "A2 pesante 1,35 contro oggi 1,30" è giusto**, e anche il resto del commento.
   Margine = 250 × (10⁶/27.810 − t_x/1000) / VCPL, tutte le righe con VCPL 5000:
   ```
   A2 pesante (t_x 9000)          1.3479144192736427   -> 1,35
   oggi pesante (t_x 10000)       1.2979144192736427   -> 1,30
   A2 leggero (t_x 8000)          1.3979144192736426   -> 1,40
   oggi leggero a0 (t_x 8000)     1.3979144192736426   -> 1,40  (uguale al bit al massimo di A2)
   oggi leggero altre (t_x 5000)  1.5479144192736427
   ```
   Awk e `verdetto.py` sul caso rigenerato: `oggi (a) pesante 1.2979-1.2979 leggero 1.3979-1.5479`,
   `A2 (a): pesante 1.3479-1.3479 meglio; leggero 1.3979-1.3979 uguale` (uguale per (b)), `CONTROLLO: A2 tiene` e
   `VERDETTO: A2 tiene`. Chiude 20c BASSO 1.
2. **I rumori d'ordine per k sono quelli dei dati**, tranne un decimale (BASSO 1 sotto). Da
   `a2-ingresso-verdetto.txt`, VCPL di a0, a1, a2 della divisione (a):
   ```
   A2   k 80 [5266, 4980, 5763]  max/min - 1 = 15.7229 %   documento +15,7 %  giusto
   A2   k 96 [4605, 5040, 4450]  max/min - 1 = 13.2584 %   documento +13,3 %  giusto
   oggi k 80 [6084, 6294, 6123]  max/min - 1 =  3.4517 %   documento  +3,4 %  arrotondato è 3,5
   oggi k 96 [5135, 5846, 5888]  max/min - 1 = 14.6641 %   documento +14,7 %  giusto
   ```
3. **La frase intorno resta vera**: con il rumore preso a ogni k, A2 al suo ordine peggiore (margine ÷ rumore di A2)
   contro oggi al suo migliore (margine × rumore di oggi). Modo 1 (`conto.py`, dalle uscite grezze):
   ```
   s2 k80 pesante 1.2506 > 1.0333 regge   leggero 1.4226 > 1.2410 regge
   s2 k96 pesante 1.3822 > 1.2757 regge   leggero 1.5723 > 1.5322 regge     -> s2: 4 su 4
   s3 k80 pesante 1.0291 > 0.9886 regge   leggero 1.1726 < 1.1949 no
   s3 k96 pesante 1.1895 < 1.2292 no      leggero 1.3554 < 1.4857 no        -> s3: 1 su 4
   ```
   Modo 2 (awk su `confronto.txt`, soglia = rumore A2 × rumore oggi = 1,1972 a k 80 e 1,2987 a k 96): s2 1,4489 /
   1,3724 / 1,4071 / 1,3327 tutti sopra; s3 1,2461 sopra, 1,1749, 1,2567, 1,1848 sotto. Stessi esiti. "1,03 contro
   0,99" = 1,0291 contro 0,9886. I margini rifatti sono uguali a `confronto.txt` (es. s3 k 80 0,9557 → 1,1909). Il
   resto del paragrafo (cali −8,30 % e −9,07 % su s3, "13-16 %", 4.980-5.763 e 4.450-5.040) è giusto. Chiude 20b
   BASSO 1: chi rifà il conto con i numeri scritti ora trova gli stessi esiti (anche con 3,4 % o 3,5 %: s3 k 80
   pesante oggi migliore 0,9882 o 0,9891, sempre sotto 1,0291).
4. `bash lab/rtl-fpga/fase3a/a2/prova_controllo.sh` → `PROVA CONTROLLO: OK`, rc 0.

## Corretti (con la prova)

**BASSO 1. RISULTATI-A2.md r. 104: "oggi +3,4 % a k 80" va scritto +3,5 %.**
6.294 / 6.084 = 1,034517, cioè +3,4517 %, che a un decimale è 3,5 (comando
`python3 -c "print(round(100*(6294/6084-1),1))"` → `3.5`). Gli altri tre numeri della stessa parentesi sono
arrotondati (13,2584 → 13,3, che troncato sarebbe 13,2), quindi questo è troncato mentre gli altri no. Non cambia
nessun esito (punto 3 sopra: la prova usa i rapporti esatti, e anche con 3,5 % s3 k 80 pesante regge, 1,0291 contro
0,9891). Correzione: "+3,5 %" (o "+3,45 %").

## Aperti

- Nessuno.

## Edge-case audit (inline)

EDGE-CASE AUDIT (inline):
- `prova_controllo.sh` r. 89: il cambio è dentro il blocco Python `<<'PY'` e la riga inizia con `#`, quindi è un
  commento Python; il generatore estratto gira e la prova dà OK (provato). Severity: Low. Blocks: no.
- RISULTATI-A2.md r. 104: arrotondamento di +3,45 % scritto 3,4 (BASSO 1), nessun esito dipende da quella cifra
  (provato con 3,4 % e 3,5 %). Severity: Low. Blocks: no.
Recommendation: Ship as-is because l'unico rilievo è un decimale troncato (3,4 invece di 3,5) che non cambia nessun
esito.

## Pre-Landing Review: 1 issue (0 critical, 1 informational)

- [INFORMATIONAL] (9/10) docs/rtl-fpga/fase3a/a2/RISULTATI-A2.md:104 - "oggi +3,4 % a k 80": 6294/6084 − 1 =
  3,4517 %, arrotondato 3,5 %. Nella scala del compito: BASSO.

Gate edits: none: `gstack-gate-diff` non elenca hunk; l'unico cambio di script è un commento, nessun controllo tolto
o allentato.

## Esito

**PULITO** (zero CRITICO e zero ALTO provati). Rilievi: CRITICO 0, ALTO 0, MEDIO 0, BASSO 1.

- Chiusi: 20c BASSO 1 (commento di `toccaleggero`, ora 1,35, vero); 20b BASSO 1 (rumore per k scritto, frase vera,
  4 su 4 e 1 su 4 rifatti in due modi).
- BASSO 1 da correggere o da motivare: RISULTATI-A2.md r. 104 "+3,4 %" → "+3,5 %".
- Il revisore esterno della skill non c'è (Codex non installato, nessun runner): va lanciato da chi mi ha lanciato.
