# gstack review (completa, --all-specialists): codice S8h, S8i-bis, S8j e divisore v0

- Skill: gstack `review`, "full review" con `--all-specialists`, 15/12/2026. Bersaglio: `git diff 25f5bb7 HEAD`
  dopo i commit `36660f6` (codice, "prima della review") e quello del contratto: 19 file, 1.054 righe aggiunte,
  47 tolte (MISURATO con `git diff --stat`). Decisioni dietro il codice: `17-plan-eng-review-S8-rocket.md` (S8h,
  S8i-bis, S8j) e `19-plan-eng-review-divisore.md`.
- Revisore esterno della skill (Codex): non installato; seconda opinione = altra istanza di Claude (registro).

Dispatching 11 specialists: testing, maintainability, security, performance, data-migration, api-contract, design,
simplification, state-machines, audit dei casi limite, cross-cutting (dopo gli altri).

| specialista | esito | rilievi |
|---|---|---|
| security (test letti in sola sintesi), performance, data-migration, design, simplification, state-machines (`STATE_MATRIX_CHECK: ok`) | NO FINDINGS | 0 |
| audit casi limite | 1 CRITICAL (9/10) | `converti.py` `_scrivi_porte`: una memoria con una `read_write_port` e altre porte che scrivono veniva accettata, ma nel modulo `_ext` di firtool ogni porta RW ha i suoi blocchi `always`: l'ordine non è definito. Prova del revisore: due `readwriter` con lo stesso clock, differenza con Verilator al ciclo 29 (`interprete 0xf3, verilator 0xc7`), nessun errore di conversione |
| testing | 2 INFO | nessun test per il controllo `wuw` diverso da `port_order`; nessun caso rosso per le fermate di `fronte()` in `a_pezzi.py` |
| maintainability | 1 INFO | commenti di `main.c` e `link.ld` ancora "solo DTIM" dopo S8j |
| api-contract | 1 INFO | `prova_divisore.py rocket` senza `--fir` finiva con un TypeError invece di un errore d'uso (uscita comunque diversa da 0) |
| cross-cutting | 1 INFO | il controllo `--controllo` di `prova_rocket.py` legge marcatore e valore in MMIO alla fine; la memoria MMIO non si azzera con il reset e il programma non la azzerava: dopo il secondo reset (a metà prova) marcatore e valore potevano essere quelli della prima esecuzione |

Giudizio del capo: il CRITICAL è un risultato sbagliato in silenzio, contro la regola del contratto (§5): si
corregge fermando la conversione. Tutti gli INFO sono veri e corretti. Nessun rilievo scartato.

## Correzioni

1. `converti.py` `_scrivi_porte`: con una `read_write_port` e almeno un'altra porta che scrive la conversione si
   ferma ("porta lettura-scrittura insieme ad altre porte che scrivono: ordine non definito", S8i-bis). Restano
   accettate solo più `write_port` con `port_order` (un solo blocco `always`). Rocket piccolo, Rocket piccolo con
   programma, Rocket grande e Rocket grande con programma si convertono ancora (MISURATO: nessuna loro memoria ha una
   porta RW insieme ad altre che scrivono; il FNX-IR di Rocket grande con programma è identico byte per byte a
   prima). Contratto FNX-IR §4 e §5 aggiornati.
2. `test_memorie.py`: il caso `F_RW_E_W` (rw più w) passa in `test_errori.py` come `firrtl_rw_e_w`, con un caso
   nuovo `firrtl_rw_e_rw` (due `readwriter`); nuovo `firrtl_mlir_scrittori_senza_port_order` (MLIR di firtool con
   `wuw = 0`, deve fermarsi). Esito: test_errori 64 su 64 (MISURATO).
3. `test_divisore.py`: nuovo `caso_rosso_fronte` (toglie dalla coda del fronte un valore che il pezzo padrone non
   riceve in altro modo): fermato su `F_LAT1M` ("scrittura non arrivata al suo pezzo", MISURATO).
4. `prova_divisore.py`: `rocket` senza `--fir` dà un errore d'uso.
5. `rocket/prova/start.S`: prima di `main` scrive 0 nelle parole 0 e 1 della MMIO, così marcatore e valore letti alla
   fine sono dell'ultima esecuzione. Le ROM sono cambiate: Rocket piccolo e grande con programma rielaborati
   (`gen-tiny-prova2`, `gen-default-prova2`) e prove lunghe rifatte (risultati in doc 17, S8j). Commenti di
   `main.c` e `link.ld` corretti (le ROM senza la modifica di `start.S` erano identiche byte per byte: MISURATO).

## Prove dopo le correzioni (MISURATO, 15/12)
- test_errori 64/64; test_divisore 22 casi × k 2, 4, 8 uguali all'interprete più i due casi rossi fermati;
  test_memorie (vedi registro); test_lettore 24/24, test_operazioni, test_banco 8/8 (file non toccati dalle
  correzioni, verdi dopo S8i-bis).

## Revisore esterno (giro 14)
**PULITO**: 0 CRITICO, 0 ALTO, 1 MEDIO provato. Ha rifatto test_errori (64/64) e test_divisore (22 casi × 3 k, due
casi rossi fermati), ha letto il sorgente di CIRCT per l'ordine delle porte (con `port_order` e un solo clock tutte le
`write_port` in un solo blocco `always`), ha provato 2 casi CHIRRTL nuovi (W0 = ultima porta del testo), ha contato
le porte che scrivono in Rocket (34 su 34 nel grande, 26 su 26 nel piccolo trovate dalla regex; unica memoria con più
scrittori `FPU/regfile`, 2 `write_port`) e ha ricalcolato il valore di controllo con gcc (0x2d13de8).
MEDIO: sulla strada `mlir` (MLIR già appiattito) il controllo dei clock diversi non c'è, perché legge il testo di
firtool prima dell'appiattimento: memoria con porte su clock diversi accettata, differenza con Verilator al ciclo 4.
Correzione: fuori dalla strada `firrtl` più porte che scrivono fermano la conversione; test
`mlir_scrittori_fuori_da_firrtl` (test_errori 65 su 65, MISURATO); Rocket piccolo e grande con programma si
convertono ancora, FNX-IR di Rocket grande identico byte per byte (MISURATO); contratto §5 aggiornato.

## Revisore esterno (giro 15, sulle correzioni del giro 14 e della review)
**PULITO**, 0 rilievi. Ha rifatto test_errori (65/65) e test_divisore (22 casi × 3 k, due casi rossi fermati), ha
convertito Rocket piccolo e grande con programma con il codice corretto, ha ricompilato le ROM e trovato tutte le
loro parole nel FIRRTL rielaborato (35/35 e 38/38), ha controllato che senza fine della seconda esecuzione
`prova_rocket.py` esca con 1. Osservazione senza danno provato: `converti_testo(testo, "firrtl")` chiamata a mano
con un MLIR non uscito da `mlir_da_firrtl` salterebbe il controllo dei clock; da riga di comando e dagli script
non succede.

Esito: 2 giri di revisore esterno (14: PULITO con 1 MEDIO corretto; 15: PULITO, 0 rilievi). test_memorie dopo tutte
le correzioni: 40 righe "cicli uguali" (20 casi × 2 modi) e 4 fermate H5 attese, `FINE 0` (MISURATO).
