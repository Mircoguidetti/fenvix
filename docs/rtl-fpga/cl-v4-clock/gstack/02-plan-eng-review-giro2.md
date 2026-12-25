# Revisione del piano E3, giro 2: skill gstack `plan-eng-review` (24/12/2026)

**Esito: pulito. 0 critici, 0 alti, 1 medio, 5 bassi.** Sono tutti nati dalle correzioni o da frasi rimaste, e si correggono con una riga ciascuno.
**I rilievi del giro 1 sono risolti tutti.** L'alto l'ho rifatto in simulazione con la correzione nuova: da 72-336 partenze sbagliate a 0.

Oggetto: `docs/rtl-fpga/cl-v4-clock/PIANO.md`, contro `CONTROLLO-24-12-e2.md` §2 e testo 2, i due rapporti del giro 1 e il circuito di E2.

**Sezioni della skill fatte:** Scope Challenge (A, B, C, righe di realtà), 1 Architettura (con le due forme), 2 Qualità, 3 Prove, 4 Prestazioni, poi fuori ambito, cosa c'è già, schema, modi di guasto, lavoro in parallelo, compiti, riassunto, rapporto finale.
**Non fatte, per incarico:** voce esterna (la fa un altro revisore), telemetria, aggiornamenti, domande iniziali, registri nella cartella personale (Review Log, Learnings, Test Plan). Dove la skill chiede un sì: "deciso da Claude, da rivedere".

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO qui (Verilator):** il ponte vero di E2 e la presa OCL vera, con le code del §3 scritte da un revisore del giro 1; ho aggiunto il bit nuovo e lo svuotamento di 0x30. In `/tmp/rev-e3-g2`, fuori dal repository. Il codice di E3 non esiste ancora: i suoi numeri potranno essere un po' diversi.
- **PROVATO qui:** il programma host vero della fase 3 (`fnx_host.c`) con un clock che si ferma (rilievo M1).
- **Verificato leggendo:** circuito, `CL.md`, `SCAMBIO.md`, script e vincoli del kit AWS, specifica della shell, dati AMD del MMCM (DS923).
- **NON rifatto:** le misure del §1 (i tempi li ha rifatti il giro 1; il rapporto 0,84-1,07 di Yosys e il "+2 %" nessuno).
- **NON verificabile qui:** Vivado, MMCM e shell veri.

## I rilievi del giro 1
| Rilievo | Risolto? | Come l'ho controllato |
| --- | --- | --- |
| **Alto** (M1 / 1): `avvio` passa davanti a una scrittura in attesa | **sì** | simulato, tabella sotto |
| M2 / 6: limite di 8 µs, frequenza minima | sì | a 170 MHz una chiamata da 8 KB dura 6,15 µs in scrittura e 6,60 in lettura, senza attese della shell. Il conto del piano (7,7) è più prudente |
| M3 / 2: MMCM fermo e bus in uso | sì | lo scambio non si azzera più; prova a metà raffica nella riga 4. Restano M1, B1 e B2 qui sotto |
| M4 / 3: a 250 MHz il passaggio era spento | sì | acceso o spento è una scelta a parte (§2), e la prova 1 lo dice |
| B1: misure non salvate | sì, come impegno | entrano al primo passo del codice |
| B2 / 4: chi legge `cl_timing_user.xdc` | sì | `synth_CL_TEMPLATE.tcl:92`; il controllo si fa in quattro momenti |
| B3 / 5: coda dei crediti | sì | 7 × 64 = 448, ci stanno in 512; il caso da 32 è un guasto apposta |

**L'alto, rifatto.** Da 1 a 5 scritture in fila, `avvio` da 0 a 119 cicli dopo, 8 fasi: 960 casi per riga. Conta gli `avvio` partiti prima della fine delle scritture già mostrate.

| Scritture in fila | Senza il bit: 250 / 200 / 170 MHz | Con il bit del piano |
| --- | --- | --- |
| 1 | 0 / 0 / 0 | 0 |
| 2 | 72 / 80 / 83 | **0** |
| 3 | 144 / 160 / 169 | **0** |
| 4 | 216 / 240 / 252 | **0** |
| 5 | 288 / 320 / 336 | **0** |

**Lo svuotamento di 0x30** finisce 24-32 ns prima che arrivi la risposta della rilettura (250, 200 e 170 MHz, 16 fasi, anche con la rilettura attaccata alla scrittura). La frase del piano "finisce prima che l'host abbia riletto" regge.

## Rilievi nuovi

### M1. MEDIO: "un valore fisso che non è l'ID" non basta, con 0 l'host prende per buona una scrittura persa
**Dove:** §3, "Se il clock dei core non c'è": letture con "un valore fisso che non è l'ID della CL, così l'host [...] non può scambiare niente per buono".
Il valore 0 rispetta la frase, ed è quello che la CL dà già per i registri che non esistono (`CL.md` §2, "altro: legge 0"). Ma 0 vuol dire anche "nessun errore" (0x08) e "macchina ferma" (stato).

**Prova:** `fnxh_scrivi_bar4` vera (`fase3/host/fnx_host.c:89`), 8 parole; il clock si ferma dopo la prima lettura di 0x0C (che dava 100) e le parole si perdono tutte:

| Valore fisso | Risposta della funzione |
| --- | --- |
| 0x00000000 | **0, cioè "OK"** |
| 0xBAADDEC0 | 4, errore |
| 0xFFFFFFFF | 4, errore |

Con 0 il conto 0 − 100, senza segno, è più grande di 8, e i due registri degli errori leggono 0.
**Perché non è alto:** serve un MMCM che si ferma in corsa, e il registro 0x34 lo dice a chi lo legge.
**Correzione:** scrivere il valore nel piano: diverso da 0 e con i bit di 0x08 accesi, per esempio `0xBAADDEC0`, simile a quello che AWS usa per gli indirizzi vuoti (`AWS_CLK_GEN_spec.md:96`). Nella prova 4, questa funzione deve dare errore.

### B1. BASSO: "Passo dell'host prima di usarlo: nessuno" non è vero
**Dove:** §2, tabella, colonna MMCM nostro; e §7, "Le richieste PCIS scadono dopo 8 µs, come dice la shell".
**Prova:** il MMCM può metterci fino a 100 µs (AMD DS923, `MMCM_TLOCKMAX`), e in quel tempo il lato 250 non risponde al PCIS. La shell dice che cosa succede dopo: il PCIS "may no longer be functional", e si ricarica l'AFI (`AWS_Shell_Interface_Specification.md:241-243`). Il piano non scrive questa conseguenza.
**Perché è basso:** fra il caricamento dell'AFI e il primo accesso passa di solito molto di più (non misurato).
**Correzione:** nella tabella e in `CL.md`: prima del primo accesso PCIS l'host aspetta il bit 0 di 0x34. È un passo per H1. Nel §7, aggiungere "e poi si ricarica l'AFI".

### B2. BASSO: il §7 dice che senza clock anche i registri dello scambio danno il valore fisso
**Dove:** §7, "0x34 lo dice e **ogni altra** lettura OCL dà il valore fisso"; §3, "a ogni richiesta OCL".
**Prova:** i registri dello scambio (0x200-0x3FF) stanno al lato 250 e funzionano ancora. Servono: per spegnere, l'host legge il registro 3 finché vale 2 (`SCAMBIO.md` regola 7.1), e solo dopo libera la memoria (regola 8). Con il valore fisso `fermo` non arriverebbe mai.
**Correzione:** scrivere "ogni richiesta che andrebbe al ponte; 0x34 e 0x200-0x3FF rispondono come sempre". Nella prova 4, l'host spegne lo scambio con il clock fermo e legge `fermo`.

### B3. BASSO: un reset di 1 ciclo è troppo corto per il MMCM
**Dove:** §5, prova 4, "di ogni durata da 1 ciclo in su"; §3, il reset della shell "fa ripartire anche il MMCM".
**Prova:** 1 ciclo a 250 MHz = 4 ns. Il minimo per il reset del MMCM è 5,00 ns (AMD DS923, `MMCM_RSTMINPULSE`). Il modello scritto da noi lo accetterebbe, e la prova passerebbe su una cosa che il chip non garantisce.
**Correzione:** allungare il reset verso il MMCM ad almeno 4 cicli, e far fermare il modello se l'impulso è sotto i 5 ns.

### B4. BASSO: un filo dimenticato non esce sempre come errore di tempo
**Dove:** §4, "così invece Vivado lo segna come errore di tempo"; §7, "i passaggi senza limite escono come errori di tempo, non in silenzio".
**Prova (conto):** la distanza più corta fra un fronte e l'altro dei due clock è 1,0 ns a 200 MHz e 0,444 a 225, ma **4,0 ns con i core a 250 e il passaggio acceso**, caso che il §2 ammette. È lo stesso tempo di un filo normale: può passare senza nessun errore.
**Perché è basso:** la lista della prova 3 e i quattro controlli del §4 lo trovano lo stesso.
**Correzione:** scrivere che a proteggere sono la lista e il controllo; l'errore di tempo è solo un aiuto in più.

### B5. BASSO: 0x34 in decimi di MHz non sa dire tutte le frequenze che `make_clock.py` accetta
**Dove:** §3, registro 0x34; §2, "si ferma se la frequenza non viene esatta".
**Prova (conto):** 171,25 MHz il MMCM la fa esatta, ma sono 1.712,5 decimi. Ce ne sono altre, come 170,25 e 172,75. Quelle a passi di 2,5 MHz fra 170 e 250 vengono tutte esatte e ci stanno.
**Correzione:** `make_clock.py` accetta solo multipli di 0,1 MHz.

## Controllato, e non è un problema
- **Il bit letto al lato 250 può rifiutare un `avvio` buono?** Il rifiuto dura circa 11 cicli in più per una scrittura (200 MHz), fino a quando la shell prende la risposta. Un host che segue le regole 8 e 9 di `CL.md` arriva dopo.
- **0x30 con due sole porte in più nel ponte:** basta. Il reset della macchina resta uguale al bit, quindi il bit 4 di 0x08 vale ancora.
- **Con lo scambio spento la coda di uscita prende fino a 32 righe,** mentre in E2 se ne fermava una. Non cambia le regole: se il trasporto era vuoto non ce ne sono, se non lo era serve il `rst`, che le svuota.
- **Frequenze del MMCM e oscillatore 800-1.600 MHz:** giusti (DS923).
- **Da guardare nel codice, non è un rilievo:** quando il MMCM si ferma, il lato 250 deve chiudere la porta verso lo scambio **prima** che gli indici delle code tornino a zero, se no può leggere una riga vecchia. Conviene che la prova 4 controlli che allo scambio non arrivi nessuna riga che la macchina non ha mandato.

## Le sezioni della skill
**Ambito.** Accettato com'è: ogni file nuovo serve a una prova dell'incarico. Struttura più piccola: nessuna che le tenga tutte (deciso da Claude, da rivedere). Le 10 prove dell'incarico sono nella tabella §5.

**Righe di realtà**
- REALITY: premise-table finding 1 non vera ("nessun passo dell'host"), 2 non rifatte (Yosys, +2 %) `docs/rtl-fpga/cl-v4-clock/PIANO.md:37`
- REALITY: already-done pass nessun codice E3 su nessun ramo locale `lab/rtl-fpga/tabella-di-marcia/works.csv:9`
- REALITY: surface-check pass file e script del kit come scritti (`synth_CL_TEMPLATE.tcl` riga 92) `docs/rtl-fpga/cl-v4-clock/PIANO.md:66`
- REALITY: binding-decisions pass scelte dell'incarico rispettate `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-24-12-e2.md:88`
- REALITY: numbers pass 7,0 e 7,7 µs, 448 crediti e passi di 2,5 MHz rifatti; per i decimi vedi B5 `docs/rtl-fpga/cl-v4-clock/PIANO.md:43`
- REALITY: deferred-asks pass solo l'innesto, che l'incarico mette per ultimo `docs/rtl-fpga/cl-v4-clock/PIANO.md:94`
- REALITY: pr-count pass nessuna pull request `docs/rtl-fpga/cl-v4-clock/PIANO.md:89`

**1. Architettura.** Due forme, A e B, confrontate con numeri. A resta giusta: il confine passa su porte che hanno già "pronto" e la parte PCIe non cambia. Rilievi M1, B1, B2.
```
shell OCL  ─► presa ─┬─► registri dello scambio (sempre vivi)            B2
                     └─► 0x34, valore fisso ─► coda + bit ─► ponte       M1
shell PCIS ─► 1 alla volta ─► coda ─► ponte                              B1
shell PCIM ◄► scambio ◄─ 4 code (svuotate da 0x30) ─► macchina
clk_hbm_ref ─► MMCM ─► clk_core                                          B3, B4, B5
```
**2. Qualità.** Una coda sola per tutto, e un posto solo per la frequenza: bene. Rilievo B5.
**3. Prove.** Ogni riga ha il suo errore apposta. Mancano: valore fisso provato con l'host (M1), attesa del bit 0 di 0x34 (B1), scambio spento con il clock fermo (B2), impulso corto (B3).
**4. Prestazioni.** Sotto gli 8 µs a tutte le frequenze ammesse. Nessun rilievo.

**Modi di guasto**
| Dove | Guasto | Provato? | Si vede? |
| --- | --- | --- | --- |
| OCL e PCIS | `avvio` troppo presto | sì, §3 | sì |
| reset 0x30 | righe vecchie | sì, prova 4 | sì |
| MMCM fermo | scrittura persa creduta buona | **no (M1)** | con il valore 0 solo da 0x34 |
| MMCM non ancora partito | PCIS scaduto | **no (B1)** | sì, ma si ricarica l'AFI |
| fili dimenticati | nessun limite | sì, prove 3 e 5 | sì |

Buchi critici (non provati, non gestiti e in silenzio): 0. M1 è gestito in parte, da 0x34.

**Fuori ambito:** sintesi, server, programma host, innesto prima di riporto e K1 (`docs/rtl-fpga/cl-v4-merge/` non c'è ancora). **C'è già e si riusa:** banco, shell finta, `make_rtl.py`, `lint.sh`, 32 casi e `reset_bench.cpp` di E2. **In parallelo:** no, conviene in fila. **TODO:** nessuno.

## Compiti
- [ ] **T1 (P1)** Scrivere il valore fisso (non 0) e provarlo con `fnxh_scrivi_bar4` (M1)
- [ ] **T2 (P2)** Bit 0 di 0x34 prima del PCIS, in tabella e in `CL.md`; conseguenza nel §7 (B1)
- [ ] **T3 (P2)** Eccezione per 0x34 e 0x200-0x3FF, con la sua prova (B2)
- [ ] **T4 (P2)** Reset del MMCM allungato, modello che controlla i 5 ns (B3)
- [ ] **T5 (P2)** Correggere le frasi del §4 e del §7; solo multipli di 0,1 MHz (B4, B5)

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architettura e prove | 2 | nessun critico né alto (non salvato nei registri gstack) | 6 rilievi: 0 critici, 0 alti, 1 medio, 5 bassi; 0 buchi critici |
| Outside Review | revisore separato | Seconda opinione | — | saltata qui, per incarico | — |

**VERDICT:** ENG CLEARED: **pulito**, zero critici e zero alti. Le correzioni vanno rilette da un revisore nuovo.

NO UNRESOLVED DECISIONS
