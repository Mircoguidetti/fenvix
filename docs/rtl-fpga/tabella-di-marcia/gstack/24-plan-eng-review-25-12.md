# 24. plan-eng-review: aggiornamento della tabella di marcia del 25/12/2026

**Esito: PULITO.** 0 critici, 0 alti, 1 medio, 4 bassi. Le dipendenze rispettano le fonti, i motivi dati per le date nuove sono veri, e nessuna data vecchia è rimasta come se valesse ancora.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato con una prova:** `calendar.py` sui due elenchi (uguale ai due file salvati) e `calendar.awk` (stessi inizi e fini); vecchio e nuovo elenco a confronto, cambiando un lavoro alla volta; margini di LF e BM a passi di mezza giornata; Q2 dopo H1; le ultime 20 sintesi dopo X1; ricerca di tutte le date vecchie nei documenti.
- **Verificato leggendo:** `git diff`, le cinque fonti, i quattro documenti della cartella (di `QUOTA-AWS.md` e `PROVA-300-CHIP.md` le parti con date e costi), la riga cambiata di `opentitan/PIANO.md`.
- **NON verificato:** le durate vere. I 3 giorni in più "con intoppi" di LF non stanno nella fonte, che dice solo "2-3 giorni, non verificata". Che BM e LF siano davvero partiti: nei rami scaricati qui non c'è ancora nessuna delle loro cartelle (è normale se hanno appena cominciato). Nessun `git fetch` fatto.
- **Skill:** `plan-eng-review`, tutte le sezioni di revisione. Saltati: avvio, telemetria, domande e registro (gstack non è installato in `~/.claude`), e la voce esterna, perché l'incarico vietava altri agenti. **Il revisore esterno va lanciato a parte.**
- **Fuori da questa revisione, come chiesto:** quale sintesi si fa per prima.

## Perimetro (Step 0)
Nove file cambiati, nessun programma nuovo: due elenchi, due calendari rifatti, cinque documenti. La soglia degli 8 file è superata. **Raccomandazione:** tenere la struttura com'è. I documenti ripetono le stesse date per lettori diversi, e unirli non fa parte di questo lavoro.

## 1. Dipendenze (architettura)
| Lavoro | Aspetta in `works.csv` | Fonte | Esito |
| --- | --- | --- | --- |
| GA | A2 | memorie, cancello A: lotti chiusi, K1 c'è già | giusto |
| A3 | A2 S2 GA | memorie: "l'innesto A va prima di A3", al massimo un giorno | giusto |
| GB | GA U2 H1 EG | memorie, cancello B: UVM G4, programma host, orologio | giusto |
| GC | GA GB R2 | memorie, cancello C: traduttore chiuso, innesti A e B. R1 arriva da R2 | giusto |
| BM | MF | memorie, §2: la copia non usa niente di A3 | giusto |
| BJ | BM A3 GC | lr10, tabella finale: A3 e l'innesto delle memorie da file | giusto |
| LF | M1 | lr10, §1 | giusto |
| L1 | A3 M1 LF | lr10: "Va chiuso prima di L1" | giusto |
| C2 | CP R2 A3 GC BJ | memorie, tabella finale: innesto C, R2, memorie grandi nei file veri, A3 | giusto |

I lavori segnati finiti (EB, K1, M1, MF) sono chiusi anche nelle fonti.
L'orologio (E3, EG) e l'innesto A cambiano lo stesso elenco di impronte. Il calendario li mette uno dopo l'altro solo per caso (GA finisce al giorno 3, EG comincia al giorno 3). La regola su chi passa per primo è nella fonte: non serve una dipendenza in più.

## 2. Date e motivi
| Prova | Numero | Lancio | Con intoppi: numero, lancio |
| --- | --- | --- | --- |
| elenco vecchio | 10/02 | 06/03 | 18/03, 21/04 |
| elenco nuovo | 11/02 | 07/03 | 12/03, 15/04 |
| nuovo, con GA a 0 giorni | 10/02 | 06/03 | 12/03, 15/04 |
| vecchio, con solo M1 finito | 10/02 | 06/03 | 12/03, 15/04 |
| vecchio, con solo EB, K1 e MF finiti | 10/02 | 06/03 | 18/03, 21/04 |

- **Il giorno in più viene solo da GA: vero.** Senza, tornano 6 marzo e 10 febbraio, come scritto.
- **I 6 giorni guadagnati con intoppi vengono da M1: vero.** Basta quello da solo. La strada più lunga di prima cominciava con M1, V1, Q2.
- **LF fino a 8 giorni: vero.** Il lancio si sposta oltre 8,0.
- **BM fino a 14 e a 43: vero.** L'innesto si sposta oltre 14,5 giorni, il lancio oltre 43.
- **Q2 dopo il programma host: vero.** 08/01, 9,5 giorni di margine invece di 12.
- **Aspettare lo scambio su 8 FPGA costa circa 7 giorni: vero.** Numero al 18/02 invece che all'11/02.
- **Uso tardi delle 32 vCPU: vero.** 15/02 e 11/03; con intoppi 26/03 e 30/04, cioè 14 giorni oltre il 16/04.
- **Date vecchie:** 6 marzo, 21 aprile, 10 febbraio e 18 marzo restano solo dove si dice che sono di prima, o nel registro delle revisioni.

## Rilievi
### 1. MEDIO (9/10): `TABELLA-DI-MARCIA.md` r. 26 e r. 96, la misura di Verilator è ancora da approvare e su un'altra macchina
**Prova.** `verilator-lr10/COME-SI-LANCIA.md`: "Il sì di Mirco: 24/12/2026, 14:47 UTC, una misura sola su AMD (c8a.16xlarge), circa 12 €, massimo 22,39 €". La r. 26 dice "**Mirco dice sì alla spesa e lancia**"; la r. 96 dice "**Proposta:** misurarlo prima delle 30 sintesi. Una c7i.16xlarge costa 2,856 $ l'ora: 6 ore sono circa 19 €". La tabella di §4 e `SINTESI.md` r. 22 invece sono aggiornate: lo stesso documento dice due cose. Anche `SINTESI.md` r. 44 la tiene fra le "proposte da rivedere".
**Raccomandazione, r. 26:** `**Mirco lancia** (il sì alla misura di Verilator c'è dal 24/12), Claude fa il conto`
**Raccomandazione, r. 96:** `**Approvato da Mirco il 24/12:** una misura sola su c8a.16xlarge, circa 12 €, tetto 22,39 € (STIMATI, `../verilator-lr10/COME-SI-LANCIA.md`). Mai con una sintesi accesa.`
**Raccomandazione, `SINTESI.md` r. 44:** togliere la riga, e "Tre proposte" nel titolo.

### 2. BASSO (9/10): `TABELLA-DI-MARCIA.md` r. 41, prima della sintesi di lr10 non manca solo l'orologio
**Prova.** `works.csv`, L2: aspetta `L1 EB K1 EG V1`. EB e K1 sono chiusi, restano in tre: L1 (03/01), EG (29/12) e V1 (29/12). `CONTROLLO-25-12-lr10-97-core.md`, tabella finale, dice lo stesso: "L1, V1 e l'orologio più lento nei file veri (EG)". La riga nomina solo l'orologio, e l'ultimo ad arrivare è L1.
**Raccomandazione:** `**Prima della sintesi di lr10** mancano ancora lr10 nella forma finale (03/01), la misura di Verilator e l'orologio più lento nei file veri (29/12 tutti e due). STIMATO.`

### 3. BASSO (8/10): `QUOTA-AWS.md` r. 33, "ne sono pagate al massimo 5"
**Prova.** Le 30 sintesi durano 14 giorni e cominciano al giorno 10,5. Q2 finisce all'11: circa 1 pagata. Con intoppi 13,5 e 16: circa 5. Se Q2 aspetta il programma host (caso scritto nella stessa pagina, r. 47) finisce a 13,5: circa 6. Quindi 5 non è un massimo.
**Raccomandazione:** `quando delle 30 sintesi ne sono pagate circa 1, o circa 5-6 se Q2 ritarda, non tutte`

### 4. BASSO (9/10): `works.csv` r. 19 (e `works-late-use.csv`), V1 conta ancora l'attesa del sì
**Prova.** "2 days of wait for the yes and 2 of work"; il sì è del 24/12 (rilievo 1). Quello che si aspetta adesso è il lancio. La durata può restare: V1 finisce al giorno 4 e L2 comincia al 9.
**Raccomandazione:** `2 days of wait for the launch (yes given 24/12) and 2 of work`

### 5. BASSO (9/10): `TABELLA-DI-MARCIA.md` r. 179, fra le durate stimate ci sono due lavori finiti
**Prova.** La riga elenca "memoria di lr10 nel motore" e "coda degli invii nelle LUT"; in `works.csv` M1 e K1 sono a 0 giorni, "DONE 25/12". Mancano invece le stime nuove: LF con intoppi e i tre innesti.
**Raccomandazione:** togliere quei due e mettere `guasti di lr10 che nessuna prova vede, innesti delle memorie`.

## 3. Qualità
I due elenchi cambiano nello stesso modo: fra loro restano diverse solo le righe Q1, QK, Q2, QR e TQ, come deve essere. Nessun altro rilievo.

## 4. Prove
```
works.csv ───────────┬─ calendar.py  ─ [★★ PROVATO] uguale a calendar.txt
                     └─ calendar.awk ─ [★★ PROVATO] stessi inizi e fini
works-late-use.csv ──┬─ calendar.py  ─ [★★ PROVATO] uguale a calendar-late-use.txt
                     └─ calendar.awk ─ [★★ PROVATO] stessi inizi e fini
date nei documenti ──── [A MANO] confrontate qui, nessun programma le controlla
```
Nessuna prova nuova da costruire per questo cambio.

## 5. Prestazioni
Non si applica: i due calcoli finiscono subito.

## Righe di realtà
REALITY: premise-table pass motivi delle date rifatti cambiando un lavoro alla volta, unverified=2 (durate; BM e LF partiti) lab/rtl-fpga/tabella-di-marcia/works.csv:6
REALITY: already-done pass EB K1 M1 MF chiusi anche nelle fonti docs/rtl-fpga/cl-v4-merge/RISULTATI.md:3
REALITY: surface-check pass calendar.py e calendar.awk lanciati come scritto lab/rtl-fpga/tabella-di-marcia/README.md:6
REALITY: binding-decisions finding il sì di Mirco alla misura di Verilator manca in due righe docs/rtl-fpga/tabella-di-marcia/TABELLA-DI-MARCIA.md:96
REALITY: numbers finding le sintesi pagate prima di Q2 docs/rtl-fpga/tabella-di-marcia/QUOTA-AWS.md:33
REALITY: deferred-asks pass nessuna richiesta collegata lasciata fuori docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-memorie.md:1
REALITY: pr-count pass nessuna pull request, un commit solo sul ramo docs/rtl-fpga/tabella-di-marcia/TABELLA-DI-MARCIA.md:1

## Decisioni
Nessuna domanda fatta. Le cinque raccomandazioni sono da applicare o da scartare con il motivo, e poi da far rileggere a un revisore nuovo.
