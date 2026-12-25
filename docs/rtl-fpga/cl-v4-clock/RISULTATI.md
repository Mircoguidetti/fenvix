# E3, i core a un clock scelto: risultati (25/12/2026)

**Circuito e prove: scritti e provati nella cartella a parte; la corsa completa su GitHub è IN CORSO. Innesto nei file veri: NON FATTO, aspetta K1.**
E3 non è finito prima dell'innesto. `docs/rtl-fpga/cl-v4-merge/RISULTATI.md` oggi dice: riporto chiuso, K1 in corso.

**In breve:** i core possono girare a una frequenza scelta quando si costruisce il circuito (da 170 a 250 MHz, oggi scritto 200) e le porte di AWS restano a 250. Costa circa 20-27 ns per ogni passaggio e lo 0,23 % delle LUT della FPGA (STIMATO). Nessun server acceso, nessuna sintesi, 0 €.

Piano: `PIANO.md`. Modifiche pronte per i file comuni: `INNESTO.md`. Codice: `lab/rtl-fpga/cl-v4-clock/`. Le scelte sono "decise da Claude, da rivedere".

Parole: **passaggio** = il pezzo dove un segnale va da un clock all'altro; **ponte** = il pezzo che porta le richieste dell'host ai core; **guasto** = errore messo apposta per vedere se una prova lo trova; **riporto** e **K1** = i due lavori del thread "Portare lo scambio nel circuito vero".

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO in simulazione (Verilator 5.054):** i programmi con due clock veri, il passaggio da solo, reset e clock perso, i tempi in più.
- **MISURATO con Yosys 0.72, STIMATO per Vivado:** spazio, percorsi più lunghi, lista dei fili fra i due clock.
- **Provato con comandi finti:** i vincoli e il loro controllo. Il Tcl è vero, i nomi dei registri vengono dal circuito letto da Yosys, Vivado è finto.
- **Il circuito provato è quello dei file veri di oggi** (dopo il riporto): `make_rtl.py --check` si ferma se uno cambia. K1 li cambierà, quindi le prove si rifanno nell'innesto.
- **NON verificabile gratis:** il clock vero; se lo scambio tiene 250 MHz; se Vivado accetta i vincoli e dà ai registri i nomi attesi; se piazza il nostro generatore di clock dietro quello della shell; il comportamento elettrico vero dei passaggi. Generatore e passaggi nelle prove sono modelli scritti da noi dalle guide di AMD.
- **NON coperto:** un clock che si ferma mentre il suo segnale di aggancio resta alto. L'host lo vede solo perché le letture non rispondono.

## 1. Le prove dell'incarico
| # | Prova | Esito |
| --- | --- | --- |
| 1 | i 271 programmi dalla CL intera con due clock, a 250, 225, 200, 187,5 MHz e a caso | **IN CORSO** su GitHub (corsa 51717119246) |
| 1b | passaggio spento: uguale a E2, ogni uscita a ogni ciclo | **IN CORSO** su GitHub (corsa 51717119246) |
| 2 | il passaggio da solo, ≥ 100 milioni di cicli | **IN CORSO** su GitHub (corsa 51717119246) |
| 3 | lista dei fili fra i due clock | 2.672 bit, 36 gruppi, 25 catene di arrivo, **0 fuori dai moduli del passaggio**; 21 errori messi apposta, 21 visti |
| 3b | ogni porta attorno al passaggio va dove deve | 205 collegamenti, 7.071 bit, tutti giusti |
| 4 | spegnimento, `rst` dei core, sessione nuova con lo scambio pieno; reset della shell a metà trasferimento; clock perso | **IN CORSO** su GitHub (corsa 51717119246) |
| 4b | clock perso in ogni ciclo attorno a un reset della shell | 15.816 casi, tutti quelli possibili fra 12 cicli prima e 200 dopo, con sei durate del reset, tre modi di fermarsi e quattro frequenze: **0 sbagliati**. In 158 casi il clock si perde nei 4 cicli (16 ns) prima che le code si aprano: lì 0x34 dice "perso" e serve ricaricare l'immagine, come per un clock perso durante la corsa |
| 5 | vincoli per Vivado e controllo che si ferma | 49 casi su 49 con Vivado finto: senza clock dei core, senza un limite, con una frequenza diversa o con un filo escluso si ferma |
| 6 | `lint.sh` con le porte AWS vere | passa con il passaggio acceso e spento, 0 avvisi nei nostri file |
| 7 | tempo in più | tabella al punto 2 |
| 8 | guasti nei file nuovi | **IN CORSO** su GitHub (corsa 51717119246) |
| 9 | dopo l'innesto | **non fatta: aspetta K1** |
| 10 | revisioni | punto 4 |

## 2. Quanto costa
**Spazio** (Yosys, STIMATO per Vivado): 2.950 LUT e 2.914 registri per FPGA, cioè lo 0,23 % delle LUT della VU47P, come 1,7 core. Nessuna Block RAM e nessuna URAM. In più un generatore di clock. Il percorso più lungo del passaggio è più corto di quello del core. Con il passaggio spento non resta niente.

**Tempo in più per uno scambio** (MISURATO, 22 programmi; serve al compilatore):
| Core a | dalla macchina allo scambio, media / peggiore | dallo scambio alla macchina, media / peggiore | un giro completo, peggiore, in cicli dei core |
| --- | --- | --- | --- |
| 250 MHz | 20 / 24 ns | 20,0 / 24,1 ns | 12,0 |
| 225 MHz | 20 / 24 ns | 22,2 / 26,8 ns | 11,4 |
| 200 MHz | 20 / 24 ns | 25,0 / 30,1 ns | 10,8 |
| 187,5 MHz | 20 / 24 ns | 26,7 / 32,1 ns | 10,5 |

I crediti fanno gli stessi tempi.

**Caricare dall'host** (MISURATO, cicli da 4 ns):
| Core a | scrive 4 KB | legge 4 KB | scrive 8 KB | legge 8 KB | la richiesta più lunga |
| --- | --- | --- | --- | --- | --- |
| E2, tutto a 250 | 524 | 560 | 1.045 | 1.122 | 4,5 µs |
| 250 MHz | 533 | 570 | 1.066 | 1.145 | 4,6 µs |
| 225 MHz | 591 | 633 | 1.180 | 1.266 | 5,1 µs |
| 200 MHz | 661 | 710 | 1.325 | 1.421 | 5,7 µs |
| 187,5 MHz | 707 | 754 | 1.411 | 1.515 | 6,1 µs |

La shell di AWS chiude una richiesta dopo 8 µs. A 170 MHz si arriva a circa 6,7 µs (STIMATO): per questo il programma non accetta frequenze più basse.

**Perché lo scambio resta a 250:** se andasse piano anche lui, ogni giro durerebbe il 5,8 % in più a 200 MHz e il 7,2 % a 187,5 (MISURATO con i ritardi di una FPGA; circa +2 % con quelli STIMATI per otto).

## 3. Che cosa cambia per l'host
- **Registro nuovo 0x34**, sola lettura: core attivi, clock perso, frequenza costruita in decimi di MHz (2000 = 200 MHz).
- **Prima di usare i dati di un DMA l'host legge 0x34.** Se il clock è perso le letture danno tutti 1, e la shell non passa l'errore all'host.
- **Clock perso:** butta la corsa, spegne lo scambio, aspetta che si fermi, ricarica l'immagine. Su F2 l'host non ha un comando per il reset della shell.
- **0x30:** scrive 1 e rilegge, scrive 0 e rilegge, come oggi. Quando la rilettura risponde le code sono vuote e pronte.

## 4. Revisioni
| Giro | gstack: critici / alti / medi / bassi | Revisore esterno | Esito |
| --- | --- | --- | --- |
| piano, 1 e 2 | 0 critici, 1 alto, 6 medi e 5 bassi nel primo giro, in tutto | insieme a gstack | pulito al secondo: 4 medi e 7 bassi |
| circuito, 1 | 0 / 1 / 4 / 2 | 0 / 1 / 0 / 3 | non pulito, corretto |
| circuito, 2 | 0 / 0 / 2 / 5 | 0 / 0 / 3 / 4 | **pulito**; medi e bassi corretti |
| correzioni e documenti, 3 | 0 / 1 / 1 / 5 | 0 / 1 / 2 / 2 | non pulito, corretto |
| correzioni, 4 | 0 / 0 / 2 / 1 | 0 / 0 / 1 / 2 | **pulito**; medi e bassi corretti |

Rapporti in `gstack/`. Skill: `plan-eng-review` per il piano, `review` completa per il circuito. Codex non è installato: il revisore esterno è un'altra istanza di Claude, che riceve solo i file e la domanda.
**I due rilievi alti sul circuito:** se il clock si perdeva vicino al reset della shell il generatore non ripartiva più (ora ci riprova); la prova 1b falliva sempre per una variabile rimasta accesa (corretta). **L'alto del terzo giro:** lo stesso tipo di difetto, durante tutta la partenza dopo un reset della shell (circa 0,45 µs). Se il clock si perdeva lì, il circuito lo dava per perso e non ripartiva più: 0x34 lo diceva, ma serviva ricaricare l'immagine. Ora "perso" vale solo a code aperte (restano gli ultimi 16 ns, prova 4b); prima si ricomincia da capo. Era il secondo dello stesso tipo, quindi **ho cambiato metodo**: una prova nuova fa tutti i casi uno per uno (4b), e il banco a caso adesso rifiuta quel "perso". Quattro casi rossi su GitHub erano invece un errore del banco di prova. **Un difetto vero trovato dalle prove su GitHub:** 0x30 rispondeva prima che le code fossero riaperte (17 casi); ora la risposta aspetta.
**Rilievo non corretto, con il motivo:** i nomi nei vincoli potrebbero prendere anche una LUT; a quel punto della sintesi non ci sono ancora LUT, e il controllo dopo guarda solo i registri.

## 5. Che cosa manca
1. K1 chiuso, poi l'innesto (`INNESTO.md`) e la prova 9, in questo stesso thread.
2. La prossima sintesi, che si paga e la decide Mirco, dirà i due clock veri.
