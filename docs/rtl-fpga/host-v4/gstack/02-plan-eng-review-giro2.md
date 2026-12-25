**Critici 0, alti 0, medi 1, bassi 5: PULITO**

# Revisione tecnica del piano `host-v4/PIANO.md`, giro 2 (24/12/2026)

Skill gstack `plan-eng-review`. Piano letto: 125 righe, sha256 `27f46cea…b0d3`. Prove e copie in `/tmp/rev2-gstack` (il repo non è stato toccato, a parte questo file).

**Risposta alla domanda.** Sì per la corsa (§4): scritta alla lettera e messa sul circuito v4 vero in simulazione, dà gli stessi risultati del modello e non si blocca. Per la CL vera c'è un punto da sistemare prima di scrivere `aws.c`: il nome del DMA (M1). Gli altri cinque sono precisazioni.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato con prove:** §4 (crediti, consegna, limite dei gruppi, fine corsa) su core v4 e scambio veri in Verilator; il numero del DMA con il codice dell'SDK di AWS; l'apertura di `full_program` dal nucleo.
- **Verificato solo leggendo il codice:** §5 (ordine del `reset`), §2, §3, fattibilità delle prove 1-8.
- **NON verificato:** la shell vera di F2 e il driver XDMA vero (non c'è una scheda qui); `cl.c` e `aws.c`, che non esistono ancora; i tempi scritti come STIMATI nel piano.

## Rilievi

### M1 — MEDIO (fiducia 9/10) — `PIANO.md:33` e `:77` — il numero di `/dev/xdma*` non è lo slot
Il piano dice che la FPGA i è lo slot `slot[i]` "per i registri, **per il DMA** e per lo scambio", e che `aws.c` fa quello che fa `piattaforma_vera.c`, che apre `"/dev/xdma%d_h2c_0", SLOT` (`fase3/host/piattaforma_vera.c:62-63`). La correzione del primo giro sugli slot è giusta per i registri, ma non basta per il DMA.

**Prova 1**, documento AWS (`aws-fpga-f3/hdk/docs/XDMA_Install.md:89`): «`<N>` is the driver's device number, which is **not always the FPGA slot number**. Use `fpga_pci_get_dma_device_num()`».

**Prova 2**, eseguita: la funzione vera dell'SDK (`fpga_dma_utils.c:179`) con un `/sys/class/xdma` finto, in cui il driver ha preso solo le schede degli slot 1 e 2 (nello slot 0 c'è una scheda che il driver non conosce):
```
$ /tmp/rev2-gstack/dma/t
slot 1: AWS SDK says /dev/xdma0_h2c_0 (rc 0); the plan's name by slot: /dev/xdma1_h2c_0
slot 2: AWS SDK says /dev/xdma1_h2c_0 (rc 0); the plan's name by slot: /dev/xdma2_h2c_0
```
Con i nomi per slot, il programma della FPGA 1 finisce nella FPGA 2, e per la 2 il file non esiste. È proprio il caso "uno slot senza scambio davanti" che il piano vuole coprire.

**Perché non è ALTO:** non dà risultati sbagliati in silenzio. Il contatore 0x0C (§3) non sale sulla scheda giusta e il caricamento va in errore. Però in quel caso non funziona mai, e la prova 3 non se ne accorge se i nomi finti seguono lo slot.

**Correzione:** in `aws.c` aprire con `fpga_dma_open_queue(FPGA_DMA_XDMA, slot[i], 0, …)`, o chiedere il numero a `fpga_pci_get_dma_device_num`. Nel banco (§6) dare al DMA un numero **diverso** dallo slot. Scriverlo al §5.

### B1 — BASSO (9/10) — `PIANO.md:71` — la prima lettura delle riletture conta quelle del programma di prima
«si legge prima di ogni `reset` e alla chiusura». Anche l'apertura fa un `reset` (`:75`), e lì il registro 22 contiene ancora il conto lasciato dal programma precedente: i contatori si azzerano solo all'accensione (`fnxs_exchange.sv`: `if (turn_on) begin errors <= '0; counters <= '0; end`) o con `rst`.
**Controesempio:** il programma A muore con 5 riletture; B apre, legge 5, poi ne fa 0, e alla chiusura dice 5.
**Correzione:** «prima di ogni `reset` **tranne quello dell'apertura**».

### B2 — BASSO (8/10) — `PIANO.md:49`, `:59` — `register_errors` non torna mai a 0
`check` guarda `register_errors`, e dopo un errore il caricamento riparte da `reset`, al più 3 volte. Ma `register_errors` cresce soltanto (`exchange_platform.c:39` e `:45`) e lo azzera solo `xs_open` (`:250`, `memset`; `exchange_platform.h:47`: «since xs_open»). La prova già esistente `host_test.c:251-257` mostra che resta 1 anche dopo una lettura riuscita.
**Effetto:** dopo un solo accesso rifiutato, i 3 tentativi falliscono tutti, e così ogni caricamento dopo, fino alla chiusura. È rumoroso, non silenzioso.
**Correzione:** il `reset` del §5 segna il valore e `check` guarda solo se è cresciuto da lì.

### B3 — BASSO (6/10) — `PIANO.md:68` — manca l'ordine: prima j, poi lo stato
La fine vuole "ferme **e** j giusto", ma non dice in che ordine si leggono. Il piano stesso ammette che una lettura OCL può superare una scrittura (`:125`) e dice che la corsa non se ne fida.
**Controesempio:** corsa corta senza lotti per l'host. Si legge stato = 0 (l'avvio non è ancora arrivato), l'avvio arriva, si legge j = già l'ultimo: la corsa sembra finita, ma la macchina sta ancora svuotando. Quel tratto c'è davvero: sul circuito, fra "j giusto" e "stato 0" passano fino a 2.484 cicli con partenze quasi insieme, e fino a 86.371 con partenze sfasate di 90.000 (MISURATO). Il comando dopo viene rifiutato con un errore.
**Limite della prova:** che la shell vera scambi davvero l'ordine non è verificabile qui.
**Correzione:** «si legge **prima j e poi lo stato**»: j giusto vuol dire che l'avvio è arrivato, quindi lo stato letto dopo è quello vero. Non costa niente.

### B4 — BASSO (9/10) — `PIANO.md:53` — l'elenco delle misure che nessun registro dice è incompleto
Mancano `CICLI_LOTTO` = 4 (`carica4.py:29`, usato alle righe 110, 114 e 256; entra negli avvisi, che la prova 1 confronta), 255 righe per lotto (`:102`), 64 lotti al massimo (`:73`) e VCPL fino a 65.535 (`:70`).
**Effetto:** se restano sparsi nel codice, la prova 6 non li guarda. **Correzione:** aggiungerli all'elenco.

### B5 — BASSO (9/10) — `PIANO.md:65-66` — la regola "gruppo già chiesto" va limitata alle corse che hanno gruppi
Con ingressi fermi il gruppo non si chiede mai: `fnx_backend.h:30` «In a run with held inputs never». Preso alla lettera, in quelle corse nessun ciclo si consegna mai e scatta il tempo massimo. Al punto 2c, poi, mancano due regole della stessa intestazione (`:28-29`): gruppo solo con k < j0 + N, e nelle corse reattive solo dopo `outputs(k-1)`.
Se ne accorge la prima prova, perciò è solo un testo da precisare.
**Correzione:** al punto 3 «nelle corse a flusso e reattive»; al punto 2c citare le due regole.

## Controllato, e regge

### Le correzioni del primo giro
Ho scritto un host che segue il §4 alla lettera, dentro il banco `real_cores.cpp`: core v4 e scambio veri, 1-4 FPGA, confronto con il modello. In più, controlli su finestra 16 + Q, doppioni, numero di corsa e crediti rimasti.

| Prova (comando in `/tmp/rev2-gstack`) | Esito |
| --- | --- |
| `go.py 6 4`: 6 famiglie di programmi | 28 programmi, 0 errori (2 saltati) |
| `STAG=0,3000,90000 go.py 150 40`: FPGA che partono sfasate fino a 90.000 cicli | 0 errori in 2.219 corse, 57,8 milioni di cicli (73 programmi della famiglia `circuits` saltati dal banco, non provati) |
| `indep.py`: 2 FPGA, 64 casi (chi manda all'host, Q 1-4, host svelto e lento, VCPL 100 e 700), sfasate fino a 60.000 cicli | 0 errori, 0 blocchi |

Ho provato a rompere queste correzioni e **non ci sono riuscito**:
- **Fine corsa che aspetta la consegna (A1):** serve ed è giusta. In 1.339 corse su 2.219 tutte le FPGA erano ferme, con j giusto, e i lotti non erano ancora arrivati: la regola vecchia avrebbe perso uscite.
- **Consegna solo dopo aver chiesto il gruppo (A2):** serve ed è giusta. Fino a 292 cicli per programma erano completi prima del loro gruppo.
- **Credito all'arrivo entro 16 cicli:** non si blocca, nemmeno con 255 crediti trattenuti. I cicli aperti sono stati al più 16, 17, 18, 19 con Q = 1, 2, 3, 4: sempre dentro 16 + Q.
- **Limite di 64 gruppi:** senza lotti di ingresso si arriva a 63 e ci si ferma. Con il massimo di 16 + Q non si toccano mai.
- **Lotti vecchi come errore (§4.5):** in nessuna corsa è arrivato qualcosa di vecchio o doppio.
- **Slot, parte registri e scambio (M1 del primo giro):** giusta. La parte DMA è il rilievo M1 qui sopra.

Le altre correzioni (M2, M3, B1-B7 del primo giro; M1-M3, B1-B4 dell'esterno) sono tutte nel piano. Le ho controllate leggendo i file che citano: nessun errore, a parte le aggiunte B1, B2 e B4 di sopra.

### Il resto del piano (letto contro il codice)
- L'ordine del `reset` (§5) è quello di E2 e della regola 7 di `SCAMBIO.md`. 0x0C conta le parole PCIS e 0x30 non lo azzera.
- Un avvio con una scrittura DMA ancora in viaggio viene rifiutato (bit 2 di 0x08): non parte un'immagine a metà.
- `xs_open` per primo è giusto: la funzione dell'SDK che prende la memoria la blocca tutta (`mlockall`).
- Il confronto dei registri fisici (prova 2) è coerente: il modello Python e il nucleo ripristinano entrambi solo i nomi.
- Prova 4 fattibile: il nucleo apre `full_program` in tutti e 10 i casi provati (2 misure, 1-3 FPGA, con e senza collegamenti; `nuc_full.py`).

## Sezioni della skill eseguite
Alle domande della skill ho scelto la raccomandazione: **deciso da Claude, da rivedere**.

- **Step 0, ambito:** accettato com'è. Riusa nucleo, scambio, banco E2 e modello; niente di doppio.
- **Architettura:** 2 rilievi (M1, B3).
- **Qualità del codice:** 3 rilievi (B2, B4, B5).
- **Prove:** 1 rilievo (B1), più il buco del banco scritto in M1 (numero del DMA uguale allo slot).
- **Prestazioni:** 0 rilievi. Il credito all'arrivo toglie il +29 % misurato nel primo giro; quel numero non l'ho rimisurato.

```
fnx_run → avvio di ogni FPGA → giro: (a) ricevi, crediti → (b) consegna in ordine → (c) gruppi → (d) flush
                                 ▲                                                          │
                                 └── niente si muove: leggi j, POI stato (B3) ◄─────────────┘
          tutti consegnati + ferme + j giusto → errori = 0 → fine     |     scade wait_ns → errore con testo
```

| Percorso | Guasto realistico | Prova nel piano | Si vede? |
| --- | --- | --- | --- |
| caricamento con DMA | numero xdma diverso dallo slot (M1) | manca | sì, 0x0C |
| fine corsa | stato letto prima dell'avvio (B3) | manca (orologio unico, ordine tenuto) | sì, comando rifiutato |
| `reset` | sessione vecchia, anelli sporchi | 4 | sì |
| crediti | FPGA molto indietro, Q = 1 | 3 | sì, tempo massimo |
| riletture | conto del programma prima (B1) | 3, se guarda il numero esatto | **no**, ma è solo una statistica |

Buchi critici (senza prova, senza controllo e silenziosi): 0.

- **Esiste già:** `run.c` e `program.c` del nucleo, `fnxs_host.h`, `exchange_platform.c`, `carica4.py`, `motore4.cpp`, `real_cores.cpp`.
- **Fuori ambito:** ricaricare l'AFI da programma, V > 1, cambi al nucleo (il piano lo dice già).
- **TODO:** nessuno. **Lavoro in parallelo:** no, i pezzi del §8 dipendono uno dall'altro.

**Lavori da fare**
- [ ] **T1 (P2)** `aws.c`, §5, §6: numero del DMA chiesto all'SDK, e diverso dallo slot nel banco (M1). Verifica: prova 3 con uno slot vuoto davanti.
- [ ] **T2 (P2)** §4: prima j e poi stato (B3); gruppi solo dove ci sono (B5); riletture senza il `reset` dell'apertura (B1).
- [ ] **T3 (P3)** §2-§3: `register_errors` contato dal `reset` (B2); elenco delle misure completo (B4).

**Non eseguito, per incarico:** script di installazione, telemetria, aggiornamento e registro di gstack, e la voce esterna della skill (non potevo lanciare altre istanze: la seconda opinione la lancia chi mi ha chiamato).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Ambito e strategia | non letto | non letto | — |
| Outside Review | a cura di chi ha chiamato | Seconda opinione | 0 qui | skipped | — |
| Eng Review | `/plan-eng-review` | Architettura e prove | giro 2 | ISSUES OPEN (non registrato) | 6 rilievi, 0 critici, 0 alti, 0 buchi critici |
| Design Review | `/plan-design-review` | Interfaccia | 0 | non serve | — |
| DX Review | `/plan-devex-review` | Uso per chi sviluppa | 0 | non serve | — |

- **OUTSIDE COVERAGE:** saltata qui per incarico; nessuna copertura esterna da questo file.
- **VERDICT:** PULITO secondo la regola del progetto (0 critici, 0 alti provati). M1 va corretto prima di scrivere `aws.c`.

NO UNRESOLVED DECISIONS
