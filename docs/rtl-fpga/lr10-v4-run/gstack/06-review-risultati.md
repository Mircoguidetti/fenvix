# gstack `review` sui risultati di `lr10-v4-run`, secondo giro (27/12/2026, commit `1a99ee83`)

**Esito: NON pulito. 0 critici, 1 alto, 0 medi, 5 bassi.** Il risultato principale è confermato: lr10 intero ha 491.400 cicli su 491.400 uguali a Verilator, con e senza corsia. L'alto è una frase non più vera sul programma host. Gli script cambiati non fanno passare una corsa sbagliata, nelle prove fatte.

**Come:** gstack `review` completa (`SKILL.md`, sezioni, `cross-cutting.md`), a mano, su `RISULTATI.md`, tutti i log e `git diff 03813625..HEAD`. Saltati: avvio, telemetria, domande, altri agenti, seconda voce, registri, rete. Non ho letto il rapporto dell'altro revisore di questo giro. Prove fatte in una copia (`/tmp/rev06`); lr10 non è stato rifatto girare.

## ALTO
**A1. §"NON verificato" (riga 25) e §6 (riga 107): "il programma host accetta solo il formato 4", "con la corsia rifiuta ancora il formato 5". Non è più vero.**
- Codice in questo commit, `lab/rtl-fpga/host-v4/src/check.c:87`: `MUST(isa == 4 || isa == 5, "isa %lld: 4 is needed, or 5", ...)`. In `fc6e3277` era `MUST(isa == 4, ...)`. È arrivato con il merge `3c50c800`, un commit prima di questo foglio.
- `../host-lane/RISULTATI.md` §1, prova 6: lr10 con la corsia, 8 FPGA simulate, caricato dal programma host in C: "10.000 cicli dal reset", uscite uguali a ogni ciclo, 172.243 registri e 9.773 memorie uguali alla fine.
- È lo stesso tipo di errore dell'alto del giro 1: un altro lavoro ha chiuso il punto e qui risulta mancante.
- **Correzione:** "Qui il programma con la corsia non è passato dal programma host. Dal 26/12 sera il programma host lo accetta: un altro programma di lr10 con la corsia (2.064 cicli) ci ha fatto 10.000 cicli giusti (`../host-lane/RISULTATI.md`)". In §6: fatto anche con la corsia, da quel lavoro.

## BASSO
- **B1. §4, "Con la versione di oggi ho rifatto il pezzo corto, 12.000 cicli: ancora tutto uguale": manca il log.** In `results/` non c'è nessuna corsa del 6 core da 12.000 cicli. E dopo quella frase il merge `3c50c800` ha cambiato ancora programma host e modello (`host-v4` e `runtime-host`: 30 file, 790 righe aggiunte). L'ho rifatto io con il codice di `1a99ee83`: `EQUAL: outputs at every one of 12000 cycles, then 13847 registers and 780 memories by name`. Il fatto è vero: basta salvare un log e scrivere il commit.
- **B2. §2, il caso sbagliato dei primi 300 chip: il log citato non mostra che è stato rifatto.** È il circuito 1233 (`first-300-random.txt`: `300 circuits, 1 wrong`). `run2-random.txt` prova i circuiti da 2000 a 2999 (`job.sh`: `--count 1000 --from 2000`). Rifatti io oggi, da 1000 a 1299: `300 circuits, 0 wrong`. Il fatto è vero: va salvato un log.
- **B3. §"NON verificato": "un ciclo di lr10 in 2-3 minuti".** I log dicono da 2,4 a 3,75 minuti; senza corsia 5 prove su 6 stanno sopra 3 (`run4-*-60000-over`: 6.752 s per 30 cicli). Correzione: "2-4 minuti". "Anni" resta giusto.
- **B4. §6, riga del periodo: "0 pause finché lo scambio sta nel limite, nei modelli e sul circuito".** Sul circuito è 0 **dopo il primo ciclo** di ogni corsa. `lane-circuit/results/lr10-chip.txt`: `Vcycles 2-11: ... pauses 1, longest exchange 2240`, con 2.600 tollerati. Correzione: aggiungere "dopo il primo ciclo della corsa".
- **B5. "Verificato (MISURATO il 26/12…)":** le 6 finestre senza corsia sono finite il 27/12 (`run4-*`, dalle 01:18 alle 02:11 UTC). Correzione: "26 e 27/12".

## I rilievi del giro 1
| Rilievo | Oggi |
| --- | --- |
| `05` M1-M5 | corretti, e le correzioni sono vere |
| `05` B1-B5, B7, B8 | corretti. I log `run4` hanno ancora la frase vecchia di B8, ma il §3 conta i 6 casi uno per uno |
| `05` B6 | corretto; resta il pezzo del circuito 1233 (B2 qui) |
| `05b` A1 (circuito con 5-8 FPGA) | corretto e vero: 1, 2, 3, 4, 6 e 8 sono i numeri scritti nelle prove (`compiled5.py:39`, `multi-fpga/tests.py:627`) |
| `05b` M1 (scambio di 2.240) | corretto e vero, anche i 2.142 cicli per 2.700 |
| `05b` B1-B4 | corretti; B4 come sopra |

## Controllato e giusto
- **Corse intere:** 6.417 e 5.269 secondi, 77 e 93 cicli al secondo; 638 voci su 8.192; 108.786 registri e 8.675 memorie; 51 righe di impronte uguali; 108.786 − 89.383 = 19.403.
- **Riga nuova di lr10 senza corsia (§3):** 6 casi su 6 `values EQUAL`; 0 pause con 1.965; con 1.966 pause da 1 a 14 per FPGA; 68.395 − 68.360 = 35. Il programma è quello della corsa intera (`aeac6b71…`) in tutti e 6 i log, e `compare_logs.py --first` è uguale su tutti.
- **Interprete:** 15.005 e 19.741 registri, 546 e 670 memorie, in tutti i log.
- **Guasti (§5), chip a 6 core (§2), 176 programmi rifiutati, memoria (7,6 e 15,3 GB), 753 casi:** come nei log.
- **§7:** i conti dei giri sono quelli scritti in testa ai rapporti, da `01` a `05b`.

## Gli script cambiati possono far passare una corsa sbagliata?
Non ho trovato un modo. Provato:
- `test_run_lr10.sh` con lo script di oggi: `run_lr10.sh: ALL RIGHT`, 5 guasti su 5 rifiutati.
- `compare_logs.py`: rifiuta un'impronta cambiata, una riga tolta, una corsa non finita, una corsa intera seguita da una prova corta, lo stesso log due volte.
- `windows.sh` con `CASES=over` gira; con un caso che non esiste esce con 123 e non dice "right".

**Gate edits:** 1 controllo allentato, giustificato: `compare_logs.py` ora guarda solo l'ultimo lancio di un log, perché una corsa ripresa ne ha più di uno; ogni lancio rifà tutti i confronti. L'ho giudicato leggendo il diff: `gstack-gate-diff` non segnala file di questa cartella, ma dice che ne ha letti solo una parte. In `run_lr10.sh` il limite sulle prove corte è diventato più stretto.
