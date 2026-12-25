# H1, piano: `plan-eng-review`, giro 1 (24/12/2026)

**Critici 0 / alti 2 / medi 3 / bassi 7. NON PULITO.**
L'impianto regge: il credito reso a ciclo completo non blocca, e il `reset` è nell'ordine giusto. Da correggere prima del codice sono due regole della corsa (§4): quando è finita, e quando si consegna un ciclo.

Rivisto: `docs/rtl-fpga/host-v4/PIANO.md` (qui "P", con la riga). Skill `plan-eng-review` con `review-sections.md`. Scelte "decise da Claude, da rivedere".
Parole: **credito** è il permesso di mandare un'altra copia di un lotto (gruppo di parole); **gruppo** sono gli ingressi di un ciclo; **Q** è il numero di copie ammesse; **slot** è il posto di una FPGA nella macchina AWS; **VCPL** è la durata di un ciclo del chip, in cicli di clock.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO in Verilator**, in una copia in `/tmp/rev-h1-plan-gstack`: core v4 veri con lo scambio vero e `fnxs_host.h`, banco `real_cores.cpp` cambiato per rendere i crediti a ciclo completo, come nel piano. 566 programmi (1-4 FPGA, Q da 1 a 4, host svelto e lento), 3.030 corse. È il core con lo scambio, **non** la CL intera.
- **Provato eseguendo:** il nucleo (`runtime-host`) su 53 programmi generati e su finte macchine; il caricatore Python.
- **Verificato leggendo:** incarico §3, disegno, `SCAMBIO.md`, ISA §2.6, §5, §6, §8, E2 §3, e il codice citato qui.
- **NON verificato:** la shell vera e la F2; la CL intera (non rilanciata: valgono i risultati di E2); la velocità delle prove; il codice di H1, che non c'è.
- **Della skill, non fatti per incarico:** script, telemetria, registri di gstack, ricerche sul web, domande, revisore esterno (lo lancia chi ha chiesto questa revisione).

## Rilievi
### A1. ALTO (certezza 10/10). La fine della corsa non aspetta le uscite in viaggio (P:64)
P:64: "La corsa è finita quando tutte le FPGA sono ferme **e** il loro j è quello". Manca "e tutti i cicli sono completi". P:65 dice poi che a corsa finita "tutto quello che andava all'host è arrivato": con quella regola è falso.
- **Contratto:** ISA §5.6 (r. 325) vuole ferme tutte "**e** ha ricevuto tutte le uscite e le parole della fermata"; il disegno (`DOPO-parte-v4.md` r. 23) lo diceva: "tutti i cicli completi".
- **Circuito:** `fnx4_passo.sv` r. 195 si ferma con `racc_vuota && cons_ferma && attesi == 0`; `vuota` (`fnx4_raccolta.sv` r. 170) non guarda la fila dei lotti da mandare.
- **Prova:** in **1.615 corse su 3.030** c'è un momento con tutte le FPGA ferme, il j giusto e lotti per l'host non ancora arrivati (in un gruppo 240 su 240).
- **Danno:** corse giuste date per sbagliate: mancano cicli, oppure i lotti in ritardo arrivano nella corsa dopo e P:65 li chiama errore.
- **Correzione:** finita = ferme, j giusto, **ogni ciclo completo e consegnato**, crediti messi in partenza. Con questo P:65 è vero: 0 lotti di una corsa vecchia e 0 cicli fuori dai Q aperti in 3.030 corse.

### A2. ALTO (certezza 9/10). Un ciclo può essere completo prima che l'host abbia chiesto i suoi ingressi (P:62-63)
P:62 consegna i cicli completi (b) prima di chiedere i gruppi (c), e P:63 chiama completo un ciclo appena arrivano i suoi lotti. Il nucleo invece vuole prima il gruppo: `fnx_backend.h` r. 28 ("before doing it") e `run.c` r. 96, che dà `EBACKEND` "the backend gives the outputs of a cycle without its inputs" e poi vuole un caricamento.
- **Perché succede:** la FPGA aspetta l'ingresso solo alla sua scadenza (`fnx4_passo.sv` r. 110). Un'uscita mandata prima parte lo stesso.
- **Prova:** 1 FPGA, uscita mandata al ciclo 4, ingresso letto al ciclo 600, VCPL 700, host lento: **11 cicli completi su 240** prima del gruppo (Q = 1: 5; Q = 2: 3; Q = 4: 3). Con host svelto 0 su 240. La regola del nucleo è provata da `run_tests.py broken_backend`, che passa.
- **Le prove del piano non lo vedono:** nei generatori elencati 0 casi su 7.645 cicli. Il modello C++ fa un ciclo solo quando ha già gli ingressi (`m4_vcycle(ingressi)`).
- **Correzione:** un ciclo si consegna solo se è completo **e** il suo gruppo è stato chiesto. Un programma con ingressi letti tardi nelle prove 2 e 3; il modello deve poter mandare le uscite prima degli ingressi. Nello stesso punto: senza lotti di ingresso "ogni lotto ha meno di Q copie" è sempre vero, e l'host chiederebbe subito tutti i gruppi (65.536 per volta, `run.c`). Limite: al più Q gruppi oltre l'ultimo ciclo consegnato.

### M1. MEDIO (certezza 9/10). Due librerie, due modi di contare le FPGA (P:49, P:70)
`exchange_platform.c` numera solo le FPGA **con lo scambio** (r. 122: "an AFI without the exchange", `continue`) e scrive lo slot in `slot[]`. Le funzioni `pf_*`, che il piano usa per orologio e attesa, contano gli slot di fila (`piattaforma_vera.c` r. 28: `SLOT0 + cur`).
- **Controesempio:** slot 0 con un'immagine della fase 3, slot 1 con la v4. La FPGA 0 dello scambio è lo slot 1, quella di `pf_*` è lo slot 0. Il controllo dell'identità non lo vede: "FNX3" versione 1 in tutte e due (`fase3/rtl/fnx_cl.sv` r. 87, `fnx4_cl.sv` r. 102). Si caricherebbe la scheda sbagliata.
- **Le prove non lo vedono:** le funzioni finte (`cores_sdk.h`) danno sempre slot 0, 1, 2 con lo scambio.
- **Correzione:** `cl.c` apre OCL e DMA da `slot[]`, per tutte le FPGA con lo scambio. Una prova con uno slot senza scambio davanti.

### M2. MEDIO (certezza 10/10). Nessun programma con registri derivati passa dalle prove (P:54, P:90-91)
I registri derivati si ricalcolano dopo un deposito. Il nucleo li legge come vuole ISA §8 (r. 387), il modello Python in un'altra forma (r. 388).
- **Prova:** 53 programmi con derivati fatti da `genera_v4.anticipa`: **53 rifiutati dal nucleo** ("[operation, width, arguments, integers] is needed"). Nell'altro verso, un documento nella forma del contratto: il nucleo lo apre, `Caricatore` dice "documento malformato". I generatori del piano non ne fanno: 0 su 53 programmi aperti.
- **Danno:** deposito e ricalcolo con posti alternati e cassette della v4 restano senza prova, e nessuno lo scrive. Se `check.c` copiasse quel controllo rifiuterebbe i programmi veri.
- **Correzione:** nelle prove un traduttore fra le due forme e programmi `anticipa` nella 1 e nella 2; la differenza nell'elenco di quelle volute.

### M3. MEDIO (certezza 9/10). Manca il contatore delle riletture
`SCAMBIO.md` §7 (r. 141): "l'host scrive **sempre** il contatore delle riletture (registro 22) accanto al risultato", perché una riga vecchia può passare il controllo 1 volta su 2^32. Nel piano la parola non c'è, e `fnxs_turn_on` lo azzera a ogni `reset`.
- **Correzione:** `fnx_v4.h` dà la somma (registro 22 di ogni FPGA più `rereads` dell'host), letta prima di ogni `reset`; la prova 3 la controlla.

### Bassi
- **B1 (9/10).** P:51 dice che le sole misure scritte a mano sono R e Rn. Il massimo di Q (4) non sta in nessun registro (18-20 non lo hanno; `carica4.py` r. 25 e 71). Va scritto come eccezione e provato sul circuito, come P:95.
- **B2 (9/10).** Prova 4: con gli anelli di serie (A = 11, 2.048 righe) `full_program` non li riempie: al più 1.028-1.029 righe. Serve A = 9 (512), come in E2. `fnx_v4.h` deve lasciarlo scegliere.
- **B3 (10/10).** Il credito a ciclo completo costa tempo, e il piano non lo dice (sotto, Prestazioni).
- **B4 (10/10).** La prova 8 dell'incarico (r. 113) chiede il banco a due orologi se E3 è già sul ramo. P:97 non lo scrive.
- **B5 (9/10).** Gli avvisi di `carica4.py` (r. 83: ingresso che nessuno usa, pause) non sono nel piano. ISA §8 vuole che si dicano, e `fnx_backend.h` r. 51 ha la funzione `warnings`.
- **B6 (10/10).** Nessuna quantità per le prove 2 e 3: l'incarico non ne dà. Senza un minimo non si sa quando sono finite. Proposta: 1.000 sequenze sul modello, 200 sulla CL, conti nel file dei risultati.
- **B7 (9/10).** Prova 4, "senza pulire 0x08": a scambio pieno 0x08 è già 0 (E2 lo controlla, `cl_patches.py` r. 144, 32 casi), quindi quel guasto passa. Prima del `reset` va acceso apposta un errore.

## Le quattro domande
| Domanda | Risposta |
| --- | --- |
| Credito a ciclo completo: blocca? | **No.** 0 blocchi e 0 errori in 566 programmi, 208 con Q = 1. Il ragionamento è giusto: chi è avanti si ferma, ma continua a ricevere |
| Fine della corsa | **Da correggere** (A1). Guardare anche j è giusto: con lo stato solo, un avvio non arrivato sembra una corsa finita |
| "Il vecchio è un errore" | **Giusta, ma solo dopo A1** |
| Sequenza di `reset` | **Giusta**, uguale a E2 §3 e a `SCAMBIO.md` regola 7, su tutte le FPGA con lo scambio |

## 0. Ambito
- **Accettato com'è.** 6 file C, 4 intestazioni (una generata), 2 macchine di prova: supera la soglia della skill, ma i pezzi sono quelli dell'incarico. Meno file mescolerebbero caricatore e corsa. *Deciso da Claude, da rivedere.*
- **C'è già, e si riusa:** nucleo, `fnxs_host.h`, `exchange_platform.c`, banchi di E2. **Fuori, giusto:** memorie da file, stampe, fine del test, AWS.
- **Controlli di realtà:** file uguali a b1b6b9a1 (dopo sono cambiati solo quelli della tabella di marcia, sotto `lab/`); premesse false: P:65 (A1), P:51 (B1); richieste dell'incarico rimaste fuori: B4.

## 1. Architettura: 2 rilievi (A1, M1)
Forma scelta: porta stretta sopra `fnxs_host.h`. Seconda forma: un modello che scrive negli anelli, con `cl.c` sempre vero. Prova più codice ma è lenta. **Si tiene la prima:** la corsa resta in un posto solo, e la prova 3 copre `cl.c`.
```
banco ─ gruppo(k) ─► run.c ─ send ─► FPGA (si apre a k-1, scade al primo XRCV)
          ▲ prima (A2)  ▲                │ lotti di k
banco ◄ uscite(k) ◄ ciclo completo ◄─────┘   poi i crediti di k ─► flush
fine = ferme + j + tutti i cicli consegnati (A1)
```
## 2. Qualità del codice: 4 rilievi (A2, M3, B1, B5)
Nessun doppione da togliere. La tabella delle istruzioni scritta da un programma evita una lista a mano.

## 3. Prove: 5 rilievi (M2, B2, B4, B6, B7), più la parte di A2
| Chiusura | Coperta? |
| --- | --- |
| 1 caricatore | sì, tranne i derivati (M2) e gli avvisi (B5) |
| 2 sequenze sul modello | sì, tranne derivati (M2) e uscite prima degli ingressi (A2) |
| 3 CL intera | sì; aggiungere ingressi tardi (A2) e uno slot senza scambio (M1) |
| 4 azzeramento | sì, con A = 9 (B2) e un errore acceso in 0x08 (B7) |
| 5 PicoRV32, 6 mappa, 7 sanitizer e guasti, 9 revisioni | sì |
| 8 circuito del giorno | in parte: manca il banco a due orologi (B4) |
```
load ─┬ prima volta / errore ─► reset ─► misure ─► scritture ─► errori?   [3, 4]
      ├ svuota ─► tempo scaduto ─► reset                                  [3]
      └ 3 volte male ─► errore                                            [MANCA: caso apposta]
run ──┬ fermi / flusso / reattivo, fermata, N                             [2, 3]
      ├ completo prima del gruppo                                         [MANCA: A2]
      ├ ferme con lotti in viaggio                                        [2, 3 dopo A1]
      └ tempo massimo, col testo per ogni FPGA                            [MANCA: caso apposta]
deposito ─┬ registri, pezzi, memorie, cassette                            [2, 3]
          └ derivati                                                      [MANCA: M2]
```
I due "caso apposta" si aggiungono alla prova 3 (deciso da Claude, da rivedere).

## 4. Prestazioni: 1 rilievo (B3)
Cicli di clock per ciclo del chip, MISURATI: un'uscita a inizio e una a fine periodo, memoria a 890-1.878 cicli.

| VCPL e Q | Credito all'arrivo | Credito a ciclo completo |
| --- | --- | --- |
| 1.000, Q = 2 | 1.443 | 1.855 (+29 %) |
| 1.000, Q = 4 | 1.008 | 1.072 (+6 %) |
| 4.450, Q = 1 | 4.458 | 7.108 (+59 %) |
| 4.450, Q = 2 | 4.458 | 4.456 (niente) |

Alla taglia del Rocket con Q = 2 non costa niente, quindi la scelta va bene. Si scrive nel piano e si misura; il piano B di P:115 serve anche se rallenta, non solo se blocca.

## Che cosa può andare storto
| Guasto | Prova? | Si vede? |
| --- | --- | --- |
| Uscite in ritardo a FPGA ferme (A1) | dopo la correzione | sì, ma come errore falso |
| Uscite prima degli ingressi (A2) | **no** | sì, errore falso, solo con host lento |
| Scheda sbagliata (M1) | **no** | dipende dall'immagine nello slot |
| Riga vecchia presa per buona (M3) | non si può provare | **no**: per questo serve il contatore |
| `fermo` che non arriva | sì | sì, errore chiaro |

## Da fare
1. P §4: correggere fine (A1), ordine gruppo-uscite e limite dei gruppi (A2). 2. P §2 e §5: slot (M1), riletture (M3), massimo di Q (B1), A (B2), avvisi (B5). 3. P §7: derivati (M2), casi mancanti, B4, B6, B7. 4. P §9: costo del credito (B3). Poi un giro nuovo.
Un lavoro alla volta: tutto passa dalla stessa porta. Decisioni aperte per Mirco: nessuna.
