# gstack review (completa, --all-specialists): codice S8k e S8l

- Skill: gstack `review`, "full review" con `--all-specialists`, 15/12/2026. Bersaglio: `git diff ac4a960 c5d9e69`
  (commit "S8k e S8l ... (prima della review)"): 15 file, 434 righe aggiunte, 6 tolte (MISURATO con
  `git diff --stat`). Decisioni dietro il codice: `17-plan-eng-review-S8-rocket.md` (S8k, S8l).
- Revisore esterno della skill (Codex): non installato; seconda opinione = altra istanza di Claude (registro).

Dispatching 11 specialists: testing, maintainability, security, performance, data-migration, api-contract, design,
simplification, state-machines, audit dei casi limite, cross-cutting (dopo gli altri).

| specialista | esito | rilievi |
|---|---|---|
| security (test letti in sola sintesi), performance, data-migration, api-contract, design, simplification, state-machines (`STATE_MATRIX_CHECK: ok`) | NO FINDINGS | 0 |
| maintainability | 2 INFO | commento S8i-bis rimasto sopra il caso nuovo `F_DUE_ISTANZE` in `test_memorie.py`; `misura_core.sh` riusava log vecchi (`elabora4.log`, `gc-4g.log`) di una prova precedente con la stessa N |
| audit casi limite | 2 INFO | la somma dell'RSS conta più volte le pagine condivise, quindi non è "un minimo del vero picco" come diceva il commento (prova: 200 MB condivisi fra 4 processi → 0,87 GB); stessi log vecchi in `misura_core.sh` (prova: OOM e heap di 3.900 MB letti da file vecchi invece di 100 MB) |
| testing | 2 INFO | nessun test di `misura_albero.py`; nessun test per un `hw.hierpath` ancora usato dopo la pulizia |
| cross-cutting | 1 INFO | se `misura_albero.py` viene fermato (SIGTERM, timeout), il comando misurato resta acceso senza tetto (prova: `sleep` rimasto vivo con padre 1) |

Giudizio del capo: nessun rilievo critico. Tutti gli INFO sono veri (con prova) e corretti; nessuno scartato.

## Correzioni
1. `test_memorie.py`: commento S8i-bis di nuovo sopra `F_TRE_SCRITTORI`.
2. `misura_core.sh`: all'inizio toglie i log vecchi di quella N; l'heap vivo si legge solo dal log GC
   dell'elaborazione riuscita (8g o 4g). Scritto con file nuovo e `mv`, perché lo script girava.
3. `misura_albero.py`: commento corretto (la somma può essere più alta del vero per le pagine condivise: direzione
   prudente; il tetto si controlla sulla memoria di tutta la macchina, che non ha questo limite); `--tetto` senza
   valore dà l'errore d'uso; gestori di SIGTERM, SIGINT e SIGHUP e `finally` che chiudono il gruppo misurato;
   `PR_SET_PDEATHSIG` sul figlio diretto (anche con SIGKILL a misura_albero il figlio muore; i nipoti no: limite
   scritto nel codice).
4. Test nuovo `test/test_misura.py` (5 casi: tetto che ferma con uscita 99, uscita del comando passata, somma di due
   figli da 0,3 GB ≥ 0,6 GB, uso senza valore, SIGTERM che chiude il comando misurato): 5 su 5 (MISURATO).
5. `test_errori.py`: nel caso S8l anche un `hw.hierpath` ancora usato (`circt.nonlocal = @nla`) deve fermare con il
   nome del percorso: 66 su 66 (MISURATO).

## Prove (MISURATO, 15/12)
test_errori 66/66; test_memorie 42 righe "cicli uguali" (21 casi × 2 modi) e 4 fermate H5 attese, `FINE 0`;
test_divisore 23 casi × k 2, 4, 8 uguali, casi rossi fermati; test_misura 5/5; Rocket grande a 1 core: FNX-IR
identico byte per byte a prima di S8l.

## Revisore esterno (giro 21)
**PULITO**: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO. Ha rifatto test_misura (5/5), test_errori (66/66), `F_DUE_ISTANZE`
(3000 cicli uguali), e due controesempi suoi: `dontTouch` su una porta e un registro di una sola istanza (il simbolo
della porta ha un'altra forma, non toccata; conversione giusta) e un filo con `$` nel nome (firtool chiama i simboli
`sym`, `sym_0`: tolti). BASSO: la riga del rapporto di `converti.py` chiamava "pulizia S2" anche i conteggi S8l;
corretta in "rapporto di pulizia e annotazioni (S2, S8d, S8l)". La correzione ripassa dal revisore della chiusura
della fase 1.
