# Revisione del piano E3, giro 1: skill gstack `plan-eng-review` (24/12/2026)

**Esito: pulito. 0 critici, 0 alti, 4 medi, 3 bassi.** I medi si correggono nel piano prima di scrivere il codice.

Oggetto: `docs/rtl-fpga/cl-v4-clock/PIANO.md`, contro `CONTROLLO-24-12-e2.md` §2 e testo 2, e contro il circuito di E2.

**Sezioni della skill fatte:** Scope Challenge (A, B, C e righe di realtà), 1 Architettura (con le due forme a confronto), 2 Qualità, 3 Prove, 4 Prestazioni, poi fuori ambito, cosa c'è già, schema, modi di guasto, lavoro in parallelo, elenco dei compiti, riassunto.
**Non fatte, per incarico:** voce esterna (la fa un altro revisore), telemetria, aggiornamenti, domande iniziali, registri nella cartella personale (Review Log, Learnings). Dove la skill chiede un sì: "deciso da Claude, da rivedere".

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO qui:** il ponte vero di E2 (`fnx4_cl.sv`) con la presa OCL vera (`exchange_ocl_tap.sv`) e una macchina finta, in Verilator. Due versioni: collegato diretto, come in E2, e con le code descritte nel §3 del piano (32 posti, Gray, 3 registri, uscita da registro, una richiesta PCIS alla volta). Le code le ho scritte io: i numeri di E3 potranno essere un po' diversi. Le fasi provate sono 8 per frequenza. I sorgenti sono in `/tmp/rev-e3`, fuori dal repository.
- **MISURATO, rifatti:** i tempi per otto FPGA del §1, con il banco già compilato dall'autore: 2.628, 2.780 e 2.816 ns; righe al secondo −6 % e −12 %. Tornano.
- **Verificato leggendo:** il circuito, `CL.md`, `SCAMBIO.md`, gli script e i vincoli del kit AWS.
- **NON rifatto:** il rapporto 0,84-1,07 di Yosys e il "circa +2 %" con otto FPGA. **NON verificabile qui:** Vivado, il MMCM vero, la shell vera.

## Rilievi

### M1. MEDIO: un `avvio` può passare davanti a una scrittura PCIS in attesa
Il §3 dice "una richiesta alla volta, **come fa oggi il ponte**", e vuole che il ponte veda la scrittura prima dell'OCL che la segue. Con due scritture di fila non succede.
- Oggi il ponte vede anche la scrittura che aspetta: `p_scrittura_in_corso = (ps == P_LIBERO && pcis_awvalid) || ...` (`fnx4_cl.sv:287`).
- Nel piano la seconda aspetta al lato 250 finché la risposta della prima non è tornata. In quel tempo il ponte crede che non ci sia niente.
- **Prova:** due scritture da 64 B mostrate insieme dalla shell, `avvio` dall'OCL da 0 a 59 cicli dopo, 8 fasi, 480 casi. Conta i casi in cui `avvio` arriva ai core prima delle 16 parole.

| Circuito | Casi sbagliati |
| --- | --- |
| E2 | 0 su 480 |
| con le code, 225 MHz | 74 su 480 |
| con le code, 200 MHz | 80 su 480 |
| con le code, 187,5 MHz | 80 su 480 |

**Perché non è alto:** l'host non deve farlo (`CL.md` regola 8), e le scritture arrivate tardi accendono l'errore 0 della macchina (`fnx4_macchina.sv:119`). Non è in silenzio, ma il rifiuto con il bit 2 di 0x08 si perde.
**Correzione:** al lato 250 si calcola "c'è una scrittura PCIS presa o in attesa" quando si prende il comando OCL, e quel bit viaggia nella coda insieme al comando; il ponte lo mette in OR con il suo. È una porta in più del ponte: il §3 ("solo due modifiche") va aggiornato. Nella prova servono **due** scritture in attesa, non una.

### M2. MEDIO: il limite di 8 µs non "conta come oggi", e manca una frequenza minima
Il ponte lavora a cicli dei core, la shell conta in microsecondi. **Prova:** una chiamata da 8 KB, il massimo di `CL.md` regola 6, cioè due richieste da 4 KB inviate insieme. Tempo peggiore su 8 fasi, senza attese della shell:

| Core | Scrittura | Lettura |
| --- | --- | --- |
| E2, 250 MHz | 4,12 µs | 4,42 µs |
| 200 MHz | 5,23 µs | 5,61 µs |
| 187,5 MHz | 5,58 µs | 5,98 µs |
| 140 MHz | 7,46 µs | **8,00 µs** |
| 125 MHz | **8,34 µs** | **8,95 µs** |

A 200 MHz va bene. Ma `make_clock.py` si ferma solo se la frequenza non è esatta: 125 MHz è esatta e verrebbe accettata. Le prove "a rapporti a caso" sotto i 140 MHz circa fallirebbero per questo motivo: la shell finta ha lo stesso limite (`piattaforma_cl.cpp:26`, 2.000 cicli).
**Correzione:** frequenza minima scritta e controllata da `make_clock.py`, con margine (proposta: 160 MHz, da confermare con la prova 7); rapporti a caso solo da lì in su per la CL intera; la prova 7 misura la chiamata da 8 KB in µs.

### M3. MEDIO: se il MMCM si ferma, il piano azzera lo scambio con il bus occupato
§3: "Reset della shell, o MMCM fermo: azzera **tutti e due** i lati. Entra subito". Due regole scritte lo vietano:
- `exchange_shell.sv:9`: "It must never act while the bus is busy";
- `SCAMBIO.md` regola 7.2: il modulo "non si azzera mai con letture o scritture in volo".

Il reset abbassa subito `m_valid` (`exchange_skid.sv:20`), anche se la shell non ha ancora preso il dato. Se l'indirizzo è già partito, il dato non arriva: dopo 8 µs il PCIM non funziona più e si ricarica l'AFI (specifica della shell, righe 299-304). Con il reset della shell il problema non c'è, perché si azzera anche lei; con il MMCM sì.
In più, con tutto in reset la presa OCL non risponde (`exchange_ocl_tap.sv:40`): che "l'host legge errore" (§7) non è dimostrato, e l'host non può sapere perché.
**Perché non è alto:** serve un MMCM che perde l'aggancio in corsa, e quella corsa è comunque persa.
**Correzione:** il MMCM fermo azzera solo il lato core e le code. Lo scambio va avanti e si spegne con la regola 7. Un bit "clock dei core fermo", che resta acceso, si legge dal lato 250. Una prova ferma il MMCM a metà di una raffica.

### M4. MEDIO: a 250 MHz il piano si contraddice, e la prova 1 dell'incarico non si può fare
§2: "250 vuol dire **passaggio spento**: niente MMCM e niente code". Prova 1: "i 271 programmi con **due clock veri**, core a **250**...". Se 250 spegne le code, a 250 si prova il circuito di E2 e non il passaggio. L'incarico li chiede separati: 250 con due clock e fasi a caso (prova 1), e "stessa frequenza **e** passaggio spento" (trappola).
**Correzione:** un parametro a parte per accendere il passaggio, diverso dalla frequenza.

### B1. BASSO: i numeri "MISURATO" che scelgono la forma A non sono nel repository
`lab/rtl-fpga/cl-v4-clock` non esiste ancora. I programmi e l'uscita del §1 sono solo in `/tmp/e3` (`t.py`, `dur.py`). `CLAUDE.md` chiede "un programma salvato con i dati".
**Correzione:** salvare i due programmi e la loro uscita nella cartella nuova, al passo 1.

### B2. BASSO: `cl_timing_user.xdc` non è letto dal piazzamento
Lo legge solo la sintesi (`synth_CL_TEMPLATE.tcl:91-94`). Il piazzamento apre `<shell>_cl_pnr_user.xdc` (`build_level_1_cl.tcl:56`) e riceve i vincoli dentro il file della sintesi. L'effetto voluto c'è, ma il controllo "dentro la sintesi" non dice se i vincoli valgono ancora dopo.
**Correzione:** correggere la frase, e far contare a `rapporti.tcl`, dopo il piazzamento, `clk_core` e i limiti dei passaggi.

### B3. BASSO: "un solo tipo di coda, 32 posti" e "crediti: NLOT × 8 posti"
Sono 512 posti con `NLOT` = 64. Il conto è giusto: al più 7 per lotto (`fnx4_passo.sv:66`), cioè 448. Ma la profondità è un parametro, e la prova 2 deve girare con tutte e due.
**Correzione:** scriverlo nel §3; prova 2 a 32 e a 512 posti.

## Controllato, e non è un problema
- **Il file AWS con `set_clock_groups`.** `cl_ddr_timing_aws.xdc:30` separa `clk_main_a0` dal clock della DDR, che da noi non c'è. Con un gruppo solo il comando varrebbe contro tutti i clock, e nasconderebbe i fili dimenticati. Ma con un gruppo vuoto Vivado lo rifiuta: "cannot set the clock group when only one non-empty group remains" ([Vivado 12-5201], RIPORTATO in un caso di Vivado 2020.1, https://billauer.se/blog/?p=6355). La frase del §4 regge. Conviene che il controllo nella sintesi guardi anche questo.
- **MMCM nostro da `clk_hbm_ref`:** lo prevede AWS (`Clock_Recipes_User_Guide.md:87`), e l'esempio `cl_dram_hbm_dma` fa lo stesso (`cl_hbm_wrapper.sv:196`).
- **Una sola scrittura PCIS, poi l'`avvio`:** il ponte la vede sempre prima.
- **Il bit "niente da mandare" (registro 3, bit 2):** con le code può accendersi con righe ancora in viaggio. Nessuna regola ci si appoggia, e l'host lo maschera (`fnxs_host.h:92`).
- **8 cicli di reset al lato core:** leggendo il circuito, bastano.

## Le sezioni della skill
**Ambito.** Accettato com'è. I file nuovi superano la soglia di 8, ma ognuno risponde a una prova dell'incarico. Struttura più piccola: nessuna che tenga tutte le prove (deciso da Claude, da rivedere). Tutte e 10 le prove dell'incarico sono nella tabella §5; la 1 è bloccata da M4.

**Righe di realtà.**
- premesse: controllate quelle su circuito, kit e tempi; 2 non rifatte (Yosys, +2 %) — `PIANO.md:13`
- già fatto: no, nessun file E3 sul ramo — `works.csv:9`
- comandi e file del kit: rilievo B2 — `synth_CL_TEMPLATE.tcl:91`
- decisioni già prese: rispettate — `CONTROLLO-24-12-e2.md` §2
- numeri: tempi rifatti e giusti; rilievo B1 — `PIANO.md:13`
- richieste lasciate fuori: nessuna; "i rapporti misurano tutti e due gli orologi" è solo un rimando al punto 9 — `PIANO.md`, prova 9
- pull request: nessuna

**1. Architettura.** Le due forme ci sono (A e B) e sono confrontate con numeri. A è giusta: il confine sta su porte che hanno già "pronto", e la parte PCIe provata non cambia. Rilievi M1, M3.
```
shell 250 ─ OCL ─► presa ─► coda ─► ponte ─► core      M1: il bit "scrittura in attesa" deve viaggiare qui
shell 250 ─ PCIS ─► 1 alla volta ─► coda ─► ponte      M2: tempo in µs, non in cicli
shell 250 ◄ PCIM ► scambio ◄─ 4 code ─► macchina       M3: mai reset con il bus occupato
```
**2. Qualità.** Una coda sola per tutto è la scelta giusta. Rilievi M4, B1, B3.
**3. Prove.** Buone: ogni prova ha il suo errore apposta. Mancano: due scritture in attesa (M1), 8 KB in µs (M2), MMCM fermo a metà raffica (M3), 250 con le code (M4), coda da 512 (B3).
**4. Prestazioni.** Una scrittura da 64 B passa da 11 a 24 cicli a 200 MHz; una chiamata da 8 KB costa circa il 27 % in più. Per il caricamento va bene. Nessun altro rilievo.

**Modi di guasto**
| Dove | Guasto | Provato? | Si vede? |
| --- | --- | --- | --- |
| code | filo senza limite di tempo | prove 3 e 5 | sì |
| reset 0x30 | righe vecchie | prova 4 | sì |
| OCL e PCIS | `avvio` troppo presto | **no (M1)** | sì, errore della macchina |
| frequenza bassa | tempo scaduto della shell | **no (M2)** | sì, ma si ricarica l'AFI |
| MMCM | si ferma in corsa | **no (M3)** | poco: l'OCL non risponde |

Buchi critici (non provati, non gestiti e in silenzio): 0.

**Fuori ambito:** sintesi, server, programma host, innesto prima di riporto e K1. **C'è già e si riusa:** banco, shell finta, `make_rtl.py`, `lint.sh`, 32 casi e `reset_bench.cpp` di E2. **In parallelo:** coda e vincoli dipendono uno dall'altro; il generatore può andare da solo. Conviene in fila. **TODO:** nessuno.

## Compiti
- [ ] **T1 (P1)** Bit "scrittura in attesa" insieme al comando OCL; prova con due scritture (M1)
- [ ] **T2 (P1)** Frequenza minima in `make_clock.py`; 8 KB misurati in µs (M2)
- [ ] **T3 (P1)** MMCM fermo: solo lato core, bit leggibile, prova a metà raffica (M3)
- [ ] **T4 (P1)** Parametro del passaggio separato dalla frequenza (M4)
- [ ] **T5 (P2)** Salvare programmi e uscita del §1; correggere le frasi di B2 e B3

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architettura e prove | 1 | CLEAR (non salvato nei registri gstack) | 7 rilievi: 0 critici, 0 alti, 4 medi, 3 bassi; 0 buchi critici |
| Outside Review | revisore separato | Seconda opinione | — | saltata qui, per incarico | — |

**VERDICT:** ENG CLEARED: **pulito**, zero critici e zero alti. Le correzioni dei medi vanno rilette da un revisore nuovo.

NO UNRESOLVED DECISIONS
