# Giro 3: `review` completa dopo le correzioni del giro 2 (test RISC-V del PicoRV32)

Bersaglio: `lab/rtl-fpga/fase5/riscv-tests-pico/` e `docs/rtl-fpga/fase5/riscv-tests-pico/` al commit `7ded5f76` (HEAD `1060073e`: queste
cartelle, `fase1/`, `fase2/` e `isa.csv` non cambiano), contro `83607f9c`. Skill gstack `review` 1.111.7.0, "full review" con
`--all-specialists`, 23/12/2026. Sessione senza persona: ogni scelta è "deciso da Claude, da rivedere". Sola lettura, nessuna correzione fatta.

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO. Le correzioni del giro 2 ci sono tutte, sono giuste e non hanno rotto niente.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO, corse mie in `/tmp/rev5-giro3`):** `prova.py` rifatta da capo: uscita 0, uguale a `risultati/prova.txt` riga per
  riga tranne i secondi dell'ultima riga. `guasti.py` rifatta due volte: uscita 0, uguale a `risultati/guasti.txt` byte per byte.
- **Verificato:** istruzioni dei 46 programmi compilati; due errori veri su `sltu` e `sltiu` messi in una copia di `picorv32.v`; una corsa fermata
  a metà; ogni numero di `RISULTATI.md` contro i file.
- **NON verificato:** `fase1/` e `fase2/` (fuori dalla revisione, solo letti); `installa.sh` non rilanciato; le "prove sue in più" di
  `04-esterno-codice.md` non rifatte; il revisore esterno di questo giro (lo lancia un altro).

## Rilievi

### R1. BASSO: "Da 3 a 5 minuti in tutto (MISURATO)" non ha una fonte e nelle mie corse è di più
`[INFORMATIONAL] (confidence: 8/10) RISULTATI.md:44` "Da 3 a 5 minuti in tutto, su 4 core (MISURATO)."
- **Prova:** `time` sulle due prove, una dopo l'altra, su questa macchina a 4 core: 2 min 37 s + 2 min 57 s = 5 min 34 s; rifatte: 2 min 30 s +
  3 min 4 s = 5 min 34 s. Nei risultati c'è solo il tempo di `prova.py` (17 + 48 s); `guasti.txt` non ha tempi.
- **Attenzione:** il carico della macchina era già 13,8 prima della seconda misura, quindi c'erano altri lavori. Con gli orari dei file del commit
  il totale è sotto i 3 minuti (codice 16:33:57, `guasti.txt` 16:36:50). Il numero cambia con il carico, non è sbagliato il codice.
- **Correzione:** "circa 3 minuti (orari dei file), 5 e mezzo con altri lavori sulla stessa macchina (MISURATO)".

## Le correzioni del giro 2
| Rilievo | C'è? | È giusta? Prova |
| --- | --- | --- |
| 03-R1 (medio): `sltu` mai provata | Sì: `nostri/sltu.S`, contato a parte, e i limiti di `RISULTATI.md` | Sì, sotto |
| 03-R2 e 04 (bassi): 22 = 19 + 3 | Sì: `guasti.py:101-113`, `RISULTATI.md` | Sì: 19 / 3 / 18 rifatti; 23 + 3 = 26 contro 22, "4 in più" torna |
| 03-R3 (basso): file vecchio con "TUTTO PASSATO" | Sì: `segna_non_finita`, chiamata da tutti e due | Sì: fermata nel controllo dei sorgenti e in `prepara_chip`, il file dice `CORSA NON FINITA` |
| 03-R4 (basso): seconda corsa "indipendente" | Sì: `PIANO.md` S5 | Sì, dice che non è una prova indipendente |
| 03-R5 e 04 (bassi): "seconda conversione" | Sì: "seconda forma del PicoRV32" | Sì: cercato nel repo, le altre prove (`g1-g2`, fasi 1 e 2) usano i parametri di partenza |

**`sltu.S` serve davvero (MISURATO).** Ho spostato `instr_sltu` (poi `instr_sltiu`) fra i confronti con segno in una copia di `picorv32.v`, chip `base`:

| Errore messo | `slt`, `slti`, `bltu` in tutti e due i simulatori | `sltu.S` in tutti e due | `sltu.S`, errore solo nel modello |
| --- | --- | --- | --- |
| `sltu` con segno | passano tutti e tre | `sltu..ERROR` | `Differenza` al ciclo 297, `is_slti_blt_slt` |
| `sltiu` con segno | passano tutti e tre | `sltu..ERROR` | `Differenza` al ciclo 824, `is_slti_blt_slt` |

I 26 controlli del sorgente sono 26 nel compilato (26 etichette `test_N`, 26 salti a `fail`). I valori attesi li ho rifatti a mano: giusti,
e nelle prove 6-9 il confronto con segno darebbe davvero il contrario.

## Numeri e frasi di `RISULTATI.md` controllati
| Frase | Esito |
| --- | --- |
| 37 su 37 e 55.398 cicli; 45 su 45 e 67.717 | Torna: somme rifatte su 38 e 46 righe, `sltu` compreso (1.018 cicli per chip) |
| 1.987 / 142 / 635 e 2.360 / 168 / 792 | Torna, `prova.txt` |
| 23 / 3 / 14 su 40; 19 e 3 senza Verilator | Torna, `guasti.txt` |
| Nei 45 `sltu` mai, `sltiu` una volta; niente `fence`, `ecall`, CSR | Torna. Il disassemblato mostra 14 `csrr*`: sono le lettere del nome del programma (`.test_name`), non istruzioni |
| RV32I e M | Torna: tolte `sltu`, `fence` ed `ecall`, tutte le altre istruzioni RV32I e le 8 M compaiono almeno una volta |
| `picorv32.v` r. 2264-2265, H6-bis; `picorv32_pcpi_mul` da solo è il caso piccolo | Torna: convertito da solo si ferma su H6-bis (4 bit, vettore di 64) |
| Falso allarme, `j` non esce dal vettore | Torna: `j` va da 0 a 60, 4 bit alla volta su 64 |
| Voti dei giri 1 e 2 | Tornano con `gstack/01`-`04` |
| Da 3 a 5 minuti | R1 |

`PIANO.md`: da 236 (`simple`) a 1.748 byte (`srl`), istruzioni M solo in 8 programmi, clang 18.1.3, 621.533 cicli, 872 cicli/s, nomi mai
stretti, soglia: tornano. S1-S6 e §2 corrispondono al codice.

## Specialisti (fatti da me uno per uno, per consegna)
Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing, maintainability,
simplification, cross-cutting.

| Specialista | Esito |
| --- | --- |
| testing | NO FINDINGS: ogni controllo del verdetto ha il suo caso negativo; `sltu.S` prende errori che i 45 non vedono |
| maintainability | R1 |
| security | NO FINDINGS: comandi come liste, niente `shell=True`, nessun segreto (ricerca di chiavi e token: 0 righe) |
| performance | NO FINDINGS |
| simplification | NO FINDINGS: lean already, nothing to cut |
| cross-cutting | NO FINDINGS: corsa fermata, programma mancante, commit diverso, nome in più: tutti visti |
| state-machines, data-migration, api-contract, design | NO FINDINGS: niente di tutto questo nelle due cartelle |

EDGE-CASE AUDIT (inline): se nessuna corsa di un chip finisce, l'insieme dei nomi mai stretti è vuoto e il verdetto dà errore (giusto). Un file che
manca in `nostri/` ferma la compilazione. Nessun rilievo. `CODEX_MODE: not_installed`: copertura esterna mancante qui.

PR type: mixed. Pre-Landing Review: 1 issue (0 critical, 1 informational).
Gate edits: 2 nel bersaglio, 2 letti, 0 rilievi (RH-13: i `noqa: E402` servono, gli import vengono dopo il cambio di `sys.path`). La soglia 16 non è
cambiata dal giro 2; piano e risultati nello stesso commit (`prereg-with-results`): già visto e dichiarato nel giro 2, resta così.
Scope Check: CLEAN. Piano: tutti i punti fatti. Diff read: full, nelle due cartelle.

## Passi saltati, con il motivo
- `git fetch`, correzioni, domande, commit, agenti separati: vietati dalla consegna. Base: `83607f9c`, la stessa del giro 2.
- Exploratory QA: sonde fatte a mano, senza il registratore di gstack. Registro delle revisioni di gstack: non scritto.
- Commenti dei bot, coda delle versioni, classi di approvazione, slop scan, ricerca web: non controllati, non servono a queste due cartelle.
