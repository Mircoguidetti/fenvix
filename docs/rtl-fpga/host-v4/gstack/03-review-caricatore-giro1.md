**Esito: 0 critici, 0 alti, 1 medio, 5 bassi.** PULITO

# Revisione del caricatore in C, giro 1 (25/12/2026)

Skill gstack `review`, revisione completa. Codice al commit 2dfef172, esportato in `/tmp/rev3-gstack`. `src/run.c`, `src/places.c` e `machines/` non sono stati rivisti. Nel repository ho scritto solo questo file.

**Risposta alla domanda.** Sui programmi normali il caricatore in C fa quello che deve: in tutte le mie prove l'immagine è uguale a quella di `carica4.py` e l'esito è lo stesso. Le sole differenze trovate sono casi che un compilatore non produce (B2). Il rilievo più serio non è nel caricatore ma nella sua prova: con alcuni guasti veri dentro il codice dice ancora RIGHT (M1).

## Cosa ha verificato / cosa NON ha verificato
- **Verificato con prove:** immagine, rifiuti e avvisi contro Python; memoria con AddressSanitizer e UBSan; apertura e caricamento con guasti della porta; guasti messi nel caricatore.
- **Verificato solo leggendo:** i numeri dei registri che si leggono (3, 18-20, 34) in `fnx4_macchina.sv:282, 297-299` e `fnx4_core.sv:336`; le correzioni del piano.
- **NON verificato:** il caricamento sul circuito simulato e sulla CL; un chip vero come PicoRV32 (non c'è un programma già compilato, e non l'ho compilato); `v4_drain`, `v4_errors` e la corsa, che stanno in `run.c`.

## Rilievi

### M1, MEDIO: la prova del caricatore non vede sette guasti veri nelle regole
**Dove:** `tests/loader.py`, `tests/programs.py`.
**Prova:** ho cambiato una riga per volta in una copia e ho lanciato la prova intera (`loader.py --processes 2`, cioè 60 e 6.000). Risultato ogni volta: `RIGHT`.

| Guasto messo | Riga | Che cosa passerebbe |
| --- | --- | --- |
| la coda degli XSEND contata su un periodo solo | `image.c:106` | un programma che riempie la coda oltre il limite |
| `DT` tolto dal margine della coda | `image.c:103` | come sopra |
| margine della coda 3 invece di 4 | `image.c:103` | come sopra |
| l'insieme dei posti della rete perde tutto quando cresce | `check.c:206` | due messaggi che si scontrano |
| `LLD`/`LST` non segnano che il core usa la memoria | `check.c:275` | un programma che usa una memoria che non c'è |
| `scadenza` = VCPL accettata | `check.c:399` | una scadenza fuori dal periodo |
| `seen \|=` diventa `seen =` | `check.c:435` | la fermata mandata due volte alla stessa FPGA |

Non sono guasti senza effetto. Con il primo, un programma mio (periodo 60, 4 core, CN 1, DT 1) ha 8 valori nel primo periodo e 10 a regime: con XF = 8 Python lo rifiuta e la copia guasta lo accetta (102 differenze in 20 secondi). Senza `DT`, o con il margine a 3, i miei programmi con molti XSEND danno 27 e 20 differenze.

**Il codice di oggi è giusto in questi punti:** nessuna differenza su 11.596 programmi fatti per la coda (470 con la coda più piena dopo il primo periodo), 100 programmi con circa 24.000 posti della rete (75 con uno scontro messo apposta), 8 casi di `LLD`/`LST`, 7 casi di fermata.
**Conseguenza:** una modifica futura può rompere queste regole senza che la prova lo dica.
**Correzione:** aggiungere ai casi `edges`: una coda che cresce dopo il primo periodo, con XF al limite e più valori di DT; più di 512 posti della rete e poi uno scontro; `LLD` e `LST` con `memorie` vuoto; scadenza = VCPL; fermata a [0, 1, 0, host] con 3 FPGA. Manca anche l'avviso con i cicli di consegna uguali al periodo (`image.c:310`, `>` cambiato in `>=`: RIGHT).

### B1, BASSO: dopo un `reset` l'errore di prima si perde
**Dove:** `src/backend.c`, `load()`. Il piano (§3) promette: «Dopo un `reset` gli errori letti prima finiscono nel testo, se poi va male».
**Prova:** primo tentativo con il registro degli errori a 0x40, poi due `reset` che non riescono. Il testo finale è `load: guasto reset 3`: di 0x40 non c'è traccia.
**Conseguenza:** chi legge vede il `reset` rotto e non la causa. L'errore c'è comunque.
**Correzione:** tenere il testo del primo errore e aggiungerlo a quello finale.

### B2, BASSO: differenze da Python che il README non elenca
**Dove:** README, «Where our loader is stricter than the Python one».
**Prova:** `/tmp/rev3-gstack/mie/ostili.py`.

| Ingresso | Python | C |
| --- | --- | --- |
| macchina con P = 8.192 e programma da 5.000 parole | non adatto (4.096 è fisso in `carica4.py`) | buono |
| un registro e una memoria con lo stesso nome | buono | sbagliato |
| registro con `w` = 0 e nessun posto | buono | sbagliato |
| X = 2^40 + 1, o P = 2^63 | buono | sbagliato |
| Q, L o VCPL = 2^40 + 1 | non adatto | sbagliato |
| numeri scritti 700.0, `true` o `false` | buono | sbagliato |

**Conseguenza:** nessuna su programmi veri. La prima riga è l'unica in cui il C è più largo: segue la misura letta dalla macchina, come vuole il piano, ma il requisito dice "stessi programmi anche con misure diverse" e la prova cambia P solo verso il basso.
**Correzione:** aggiungerle all'elenco, e decidere la prima.

### B3, BASSO: la prova dice WRONG anche quando il caricatore è giusto
**Dove:** `tests/loader.py`.
1. `--first 7000 --broken 3000`: `broken caso_partenza_piena 0 4 7900: TypeError 'int' object is not iterable`. Il primo cambio a caso mette un numero al posto di `registri` o `uscite`, il secondo fa `list()` su quel numero (`loader.py:250`).
2. `--first 12000 --broken 3000`: WRONG solo perché un controllo di Python (`modello_v4.py:146`) non è mai scattato.
3. Con i sanitizer il limite di 3 GB è spento. Con `--first 50000` il cambio 50205 porta un ingresso a 2^31 bit, e il processo è morto. Quasi certamente è la memoria presa dal modello Python: 869 MB per 2^26 bit, quindi circa 27 GB per 2^31 (STIMATO). La macchina ne ha 16.

**Conseguenza:** falsi allarmi con altri numeri, e memoria finita su una macchina condivisa.
**Correzione:** saltare il secondo cambio se il documento non ha più la forma giusta; chiedere "tutti scattati" solo con `--first 0`; saltare gli ingressi enormi prima di chiamare Python.

### B4, BASSO: apertura e caricamento non sono guardati dalla prova
**Dove:** `src/backend.c`, `program()` e `load()`; `tests/recorder.c`.
**Prova:** la prova intera dice RIGHT anche senza il `reset` nel caricamento, senza quello dell'apertura, con 1 tentativo invece di 3 e senza il confronto delle misure al caricamento. `recorder.c` conta i `reset`, ma nessuno guarda quel conto. Dice RIGHT anche con tre numeri sbagliati nella mappa (`V4_CTL_MEMORY` 35, `V4_R_SIZES` 22, `V4_R_ERRORS` 4), perché la macchina finta usa la stessa mappa.
**Il codice di oggi è giusto:** con un guasto della porta alla volta (letture, scritture una ogni 7, controlli) il caricamento riesce al secondo tentativo, con un `reset` in più e la stessa immagine.
**Correzione:** le prove 2, 3 e 6 del piano dovrebbero coprirlo: controllare allora che questi guasti siano visti. Intanto basta guardare `resets` nella parte `machine`. `fnx_v4_map.h` dice che `tests/map.py` prova ogni numero: quel file non c'è ancora.

### B5, BASSO: due righe del piano non tornano
**Dove:** `PIANO.md`.
1. La prova 1 elenca PicoRV32 fra i programmi del caricatore, ma in `tests/` non c'è.
2. In cima si legge ancora «NON ancora provato: tutto il codice di questo piano, che non c'è».

**Correzione:** aggiungere PicoRV32 alla prova 1, o spostarlo alla 5; aggiornare la sezione in cima.

## Che cosa ho provato e non ha dato problemi

| Prova | Esito |
| --- | --- |
| `make`; `make_isa_table.py --check` | puliti |
| prova ufficiale, 6 e 1.500 | RIGHT |
| gli 8.241 casi della prova ufficiale (60 e 6.000) confrontabili, solo il C, con AddressSanitizer e UBSan | 0 errori, 0 differenze |
| 600.000 parole di istruzione, 384.255 valide, contro il decodificatore Python | 0 differenze |
| ogni misura messa al bisogno esatto e uno sotto (NAG, NRAC, NCON, NLOT, NRIGHE, CP, P, W, XF), con CN, DT e ordine del documento a caso | 326 programmi: accettati al bisogno, rifiutati sotto (per XF, che va a potenze di 2, il "sotto" c'era in 15 casi) |
| programmi miei con molti XSEND, caselle in più lotti, consegne a più posti, 1-3 FPGA | 3.190 programmi, 0 differenze; altri 131 con i sanitizer |
| gli stessi con 1-4 cambi a caso | 6.991 casi, 0 differenze; altri 542 con i sanitizer |
| misure strane: tutte a 0, CP e NCON a 65.535, NX 255 e 256, W 32.768, F 8, DT 255, XF 32.768 | uguali |
| nomi da 100.000 caratteri e con `%s%n`; ingresso inutile da 2^20 bit | nessun problema nel C |
| memoria rifiutata, una richiesta alla volta (298) | sempre `EMEMORY`, tutto reso |
| A, B, A, B con lo stesso `fnx_v4` | immagini uguali a quelle di un caricatore nuovo |

**Guasti a caso.** Nel secondo giro, su 130 guasti contati, 104 visti e 26 scappati. Il primo giro si è fermato per tempo dopo 35 scappati, senza un totale. Ho letto gli scappati: la maggior parte non cambia il risultato, cambia solo un testo o ripete un controllo del nucleo. Quelli che contano sono in M1 e B4.

**Piano.** I rilievi del giro 2 (`gstack/02` e `02b`) sono tutti entrati nel testo: numero del DMA, conto delle riletture, `register_errors`, ordine fra j e stato, misure senza registro, regole dei gruppi, FPGA del programma. Non ho trovato errori nuovi nelle correzioni, a parte B1 e B5.

## Parti della skill usate
- `SKILL.md` (sicurezza, passi 1, 3, 4 e 5.8), `sections/review-army.md`, `sections/edge-case-audit.md` e `specialists/cross-cutting.md`. In questa versione della skill c'è un solo specialista, quello trasversale: l'ho fatto io.
- **Differenza dalla skill:** ho rivisto i file interi del commit, non un diff.
- **Pre-Landing Review: 6 issues (0 critical, 6 informational). Gate edits:** none: nessun controllo allentato, i file sono nuovi.
- **Non eseguiti:** telemetria, aggiornamento, `gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision` (serve solo con un critico). Codex non c'è: il revisore esterno è un lavoro a parte, e il suo rapporto non l'ho letto.

## Nota sulla macchina condivisa
Ho fermato un mio giro di guasti con `pkill -f guasti.py`, per nome invece che per numero di processo. Se in quel momento girava un programma di altri con quel nome (nel repository c'è `n5-clock/fnxir2/test_guasti.py`), si è fermato anche quello. Non ho modo di saperlo. I programmi di prova sono in `/tmp/rev3-gstack/mie`.
