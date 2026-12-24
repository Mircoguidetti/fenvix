# Revisore esterno, giro 2: `PIANO.md` di E2 (24/12/2026)

**Critici 0, alti 0, medi 1, bassi 1. Esito: PULITO.**

Revisore: un'altra istanza di Claude, con solo i file e la domanda. Non ha aperto le altre revisioni. Prove fatte in una copia in `/tmp`.

## Cosa ha verificato / cosa NON ha verificato
**Verificato eseguendo:**
- **Yosys senza `-uram`:** due memorie da 4.096 × 64, una scritta a quarti, con `ram_style = "ultra"` diventano 2 URAM; senza l'attributo 16 Block RAM; con `-uram` e senza attributo 2 URAM. Quello che dice il piano (prova 6) è giusto.
- **Il core con le memorie del §3**, scritto per prova: 2 URAM e 5 Block RAM (4 intere e 2 mezze). Il limite "al più 5" si raggiunge, ma senza margine.
- **Il top `fnx_cl_f2` con il `cl_ports.vh` di AWS** (2 × 2, con l'anello di oggi) si costruisce in Verilator in 6 secondi, con lo stub della DDR: la prova 1 è fattibile.
- **Le prove "senza `rst`" che ci sono già** (`real_cores.py`, gruppo `crashes`): rilievo 1.

**Verificato leggendo:**
- **`rst` dei soli core:** a scambio spento `tx_pronto`, `cr_pronto`, `rx_v` e `cred_v` sono 0; raccolta, consegna, crediti e passo si azzerano; i puntatori senza reset li riscrive il caricamento. Il ponte non si blocca, perché aspetta un numero fisso di cicli e non `h_ack`.
- **Richieste a cavallo del bit:** quella del ciclo prima si perde e quella del ciclo in cui torna a 0 passa, come dice il piano.
- **35 cicli** a 8 × 8: 3 + 14 + 14 + 4, giusto.
- **`LLD` a L − 2 dalla `LST`:** è il ciclo in cui lettura e scrittura cadono insieme, giusto. Sulla stessa parola il modello la rifiuta.
- **Anello pieno:** ci si arriva. Per esempio un lotto da 150 righe con Q = 4 sono 600 righe più le testate, sotto le 1.024 di `NRIGHE`.
- **0x30** è libero, e `prova_registri_ocl` non lo guarda.

**NON verificato:**
- che cosa fa Vivado con queste memorie, il clock, la shell vera (gratis non si può);
- UG901: non riaperto, il comportamento delle due porte è quello citato dal piano;
- "1.528 casi, nessuna volta" e "al più 48 righe su 512": conti del piano, non rifatti;
- quanto durano le prove lunghe su GitHub.

## Rilievi

### 1. MEDIO: "senza `rst` deve fallire" può fallire per un motivo che non c'entra
Prova 4 del piano (prova di chiusura 4). Con lo scambio pieno e una corsa lunga i core restano **in corsa**, fermi ad aspettare i crediti. Senza `rst` la macchina rifiuta il caricamento nuovo (`fnx4_macchina.sv`, `scrive = … && !attivo`), quindi la corsa dopo fallisce sempre. La prova risulta "fallita come deve" anche se il banco non sa vedere un lotto vecchio.

**Prova:** copia di `real_cores.cpp`, senza `rst`, con una scrittura di `VCPL` = 0x1234 subito dopo la riaccensione. Le due FPGA di ogni caso danno lo stesso tipo di risultato:

| Caso | Stato | `VCPL` riletto | Errori macchina | Come finisce |
| --- | --- | --- | --- | --- |
| 0 | 2 (in corsa) | 0xa1: scrittura rifiutata | 0x1 | "machine stuck" |
| 1 | 2 (in corsa) | 0xd3: scrittura rifiutata | 0x1 | "one credit too many" |
| 2, 3 | 0 (fermo) | 0x1234: presa | 0x0 | "one credit too many" |

Su 8 casi, 5 finiscono con "machine stuck" o "the transport does not empty", che non dicono niente sui lotti vecchi.

**Rimedio:**
- aggiungere un caso in cui la macchina è già **ferma** (stato 0) con righe vecchie ancora da mandare: si può, perché la raccolta è "vuota" quando ha riempito la sua memoria, non quando ha mandato (`fnx4_raccolta.sv`, `vuota`). Una strada è una corsa con N ≤ Q (non provata con lo scambio pieno). Lì il caricamento è accettato e l'errore può venire solo dai lotti vecchi;
- contare come "visto" solo un caso in cui l'host **riceve** un lotto o un credito vecchio;
- nel caso con `rst`, dopo la riaccensione e prima dell'avvio, aspettare e controllare che non arrivi niente. Usare ingressi diversi da prima: con gli stessi, un lotto vecchio ha gli stessi valori di quello nuovo.

### 2. BASSO: manca una rilettura dopo lo 0, e il registro 0x08 non è fra quelli che la prova 1 legge
- Il piano (§2) dice "scrive 1, rilegge, scrive 0". Subito dopo si carica con XDMA, che passa da un'altra porta. `CL.md` mette l'ordine fra OCL e PCIS fra le cose **non verificate**: il caricamento può arrivare prima dello 0 e perdersi.
- Il bit 4 lo segnala, ma `fnxh_scrivi_blocco` (`fnx_host.c`) non legge 0x08 e torna "a posto". La prova 1 elenca solo i registri 2, 6 e 3 della macchina: un bit 4 acceso per sbaglio nei 271 programmi non si vedrebbe.

**Rimedio:** "scrive 1, rilegge, scrive 0, **rilegge**, poi carica"; alla fine di ogni programma della prova 1, 0x08 deve essere 0.
