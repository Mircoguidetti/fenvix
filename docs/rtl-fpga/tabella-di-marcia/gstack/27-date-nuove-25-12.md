# 27. gstack: date nuove della tabella di marcia (25/12/2026, sera)

**Esito: NON PULITO.** 0 critici, **1 alto**, 6 medi, 6 bassi. I conti tornano: i tre calendari si rifanno uguali in due modi e le date principali copiate nei testi sono giuste. L'alto è nella rete: la corsia nel compilatore parte prima di A3, ma il repository dice che viene dopo. Se è così, il lancio va dal 18 al 23 marzo, e con intoppi dal 3 all'8 maggio.

## Cosa ha verificato / cosa NON ha verificato
- **Rifatto:** `calendar.py` e `calendar.awk` sulle tre liste (`works.csv`, `works-late-use.csv`, `works-early-lane.csv`): uguali fra loro e ai file salvati. `slack.py works.csv`: uguale a `slack.txt`. I margini di 22 e 13 giorni con la corsia prima. Altri casi con un programma mio, fuori dal ramo.
- **Letto:** tutto il `git diff`, i file nuovi, i quattro documenti, `RISULTATO-MENO-STADI-25-12.md`, e per i lavori chiamati finiti i documenti di `host-v4`, `memory-images`, `big-memories`, `fewer-bram`, `uvm-attach`, `uvm-bench-wrapper`. Per questi "DONE" è vero nei limiti scritti (in copia, o nel modello). `small-cl` dice "non è finito", e la lista gli lascia 1-3 giorni.
- **NON verificato:** le durate; che i ritardi permessi e la corsia nel compilatore siano già partiti con il sì di Mirco (sul ramo non c'è ancora niente); lo stato del traduttore. Le prove dei lavori finiti non sono state rifatte.
- **Skill:** `plan-ceo-review`, `plan-eng-review` e `review` (full, con il passaggio trasversale fatto da me: è l'unico specialista nella cartella). Letti SKILL.md e sezioni di revisione; delle parti su domande, registri e telemetria ho letto solo estratti. **Non fatti:** avvio, telemetria, registri, file ausiliari, rete, domande, `gstack-review-precision`, voce esterna (vietati dall'incarico). **Il revisore esterno va lanciato a parte.**

## Rilievi

### 1. ALTO (9/10): `works.csv` r. 8 e 14, la corsia nel compilatore viene prima di A3, ma i documenti dicono dopo
[CRITICAL per gstack: numeri pubblicati] `LA,4,2,DL` e `A3,5,0,LA`. TABELLA r. 72: "Il lavoro A3 [...] aspetta la corsia nel compilatore [...] può arrivare 7 giorni tardi".

**Prova.** Quattro posti dicono il contrario:
- `lane-compiler/PIANO.md` r. 16: con più FPGA la corsia "è un lavoro a parte, **dopo** la seconda parte del compilatore v4 (lotti, scadenze, `XRCV`)"; lo stesso in `lane-compiler/RISULTATI.md` r. 9 e 76;
- `lavori-lanciabili/LAVORI-24-12.md` r. 96: aspetta "la seconda parte del compilatore v4 (**A2 e A3**)";
- `compilatore-v4/PASSAGGIO.md` r. 9: "Nessun programma di questo compilatore è mai girato in formato v4 con più FPGA: **è proprio A3**". LA invece deve dare il "programma finito" (`RISULTATO-MENO-STADI` §4).

Girando l'ordine (`A3` dopo `DL`, `LA` dopo `DL A3`):

| | Adesso | Con A3 prima |
| --- | --- | --- |
| Controllo sulla carta | 16/01, 29/01 | 21/01, 03/02 |
| Numero | 23/02, 29/03 | 28/02, 03/04 |
| Prodotto | 18/03, 03/05 | **23/03, 08/05** |

A3 passa da 7 giorni di margine a zero. Il 5 è il massimo: `DL` fa già una parte di A3 (le scadenze). Il numero resta dentro il 16 aprile.

**Correzione:** girare la dipendenza e rifare le date. Oppure scrivere in `works.csv` e in §2 perché l'ordine vecchio non vale più, che cosa di A3 (`XRCV`, formato v4) è già dentro `DL` e `LA`, e che nel caso contrario sono fino a 5 giorni in più.

### 2. MEDIO (10/10): TABELLA r. 12, "valgono solo con **tre sì**"; ne servono altri, e uno dei tre non è un sì
**Prova.** Il clock è un risultato, non un sì. Mancano, e sono nella rete:
- stampa, fine del test e prove RISC-V: `D1` parte il giorno 0, ma r. 173 dice che serve il sì di Mirco. `C6` aspetta `D2`: senza quel sì non c'è nessuna data. Margine 47 giorni, quindi serve verso il 10 febbraio;
- il simulatore di Vivado (`XS`, anche lui prima di `C6`);
- i sì ai soldi delle tappe 5, 6, 7, 7b e 8. `works.csv` li conta a 0 giorni nel caso liscio e a mezzo giorno con intoppi ("trouble = wait for a yes");
- A3: `compilatore-v4/PASSAGGIO.md` r. 3 e 22, "aspetta il via di Mirco". Se il sì c'è già stato, va aggiornato quel file.

**Correzione:** "Dipendono da due sì e da un risultato", più una riga: "Contano anche che gli altri sì del §4 arrivino il giorno stesso: soldi delle tappe 5-8, stampa e prove RISC-V entro il 10/02, simulatore di Vivado". Lo stesso in SINTESI.

### 3. MEDIO (10/10): i primi 25 chip, "non dipendono da scelte aperte" e "serve il sì"
**Prova.** TABELLA r. 20: "aspettano solo il traduttore". Ma TABELLA r. 182: "**Adesso** | sì a preparare i primi 25 chip"; tappa 7b: "sì al primo passo [...] da Mirco"; SINTESI r. 42: "sì ai primi 25". La preparazione è finita (`C0 [...] DONE 25/12`).
**Correzione:** togliere la richiesta nei tre posti, oppure, se per C1 serve un sì, toglierli dalla lista di r. 20.

### 4. MEDIO (9/10): la corsia può non passare la regola del 5%, e in cima non c'è scritto
**Prova.** `RISULTATO-MENO-STADI` §3: con 5 stadi il vantaggio è "circa al 4-5% [...] a cavallo della soglia". `PIANO-v4.md` r. 528-531: la domanda va a Mirco "se" il guadagno è almeno del 5%. TABELLA lo dice solo in §6 (r. 214); la tabella delle dipendenze parla solo del sì; SINTESI non lo dice, e non dice neanche che il sì anticipato rischia di far rifare una parte del circuito.
**Correzione:** nella riga della corsia, e in SINTESI: "La prova può non passare la regola del 5% (stimato 4-5%): allora decide Mirco con il conto davanti". In SINTESI anche: "il rischio è rifare una parte del circuito".

### 5. MEDIO (9/10): TABELLA r. 175, la sintesi con la corsia è diventata "già approvata"
**Prova.** Prima: "se i 75 € finiscono, **o con la corsia**, chiede un altro sì". Adesso: "se i 75 € finiscono, o serve una sesta sintesi". `PIANO-v4.md` r. 528: "**con un altro sì di Mirco:** il circuito [...] **e la sintesi con la corsia** [...] (9-20 €)". Tolta la frase, la spesa sembra decisa, e la domanda sulla corsia è scritta a 0 €. La lancia comunque Mirco, quindi non parte da sola.
**Correzione:** rimettere "o con la corsia", oppure scrivere nella domanda sulla corsia che il sì vale anche per la sintesi da 9-20 €.

### 6. MEDIO (9/10): TABELLA r. 127, il freno dopo 10 sintesi non va d'accordo con "sì entro il 10/01"
**Prova.** Con il sì il 10/01: Q2 finisce il 14/01, risposta di AWS il 21/01, scambio su 8 FPGA il **25/01** (giorno 31). Le 30 sintesi vanno dal giorno 22 al 36: le prime 10 finiscono al giorno 26,7, e al giorno 31 ne sono pagate 9/14, il 64%. Quindi non si misura "prima di pagarne la maggior parte". Se il freno aspetta "queste due misure", ci si ferma circa 4 giorni, e `T1` è sulla strada più lunga: il lancio si sposta. SINTESI fa dipendere il freno solo dalla prova su una FPGA.
**Correzione:** il freno guarda solo Q2, come in SINTESI. Oppure: "per avere anche la misura su 8 FPGA senza aspettare, il sì serve entro il 5 gennaio".

### 7. MEDIO (10/10): `lab/rtl-fpga/tabella-di-marcia/README.md` r. 5 dice ancora che le date sono sospese
**Prova.** "The dates are suspended since 25/12/2026 [...] `works.csv` is the list of before [...] the new road to 5.5x is not in it". Adesso c'è. Mancano anche `slack.py`, `works-early-lane.csv` e i loro comandi.
**Correzione:** riscrivere quel paragrafo e aggiungere i file nuovi.

### 8. BASSO (10/10): giorno del lancio della sintesi di lr10
**Prova.** TABELLA r. 175 "verso il 14/01, con intoppi 23/01", SINTESI r. 37 "verso il 14/01". In `calendar.txt` `L2` parte quando chiude `JN`: **15/01** e **24/01**. Il 14 e il 23 sono la fine del clock (`KL`).
**Correzione:** 15/01 e 24/01.

### 9. BASSO (9/10): tappa 3 chiusa il 13/01 (20/01) senza uno dei suoi pezzi
**Prova.** TABELLA r. 46: "Mancano ritardi permessi, corsia e **5 stadi**". I 5 stadi entrano nei file veri con `JN`, il 15/01 (24/01). Il 13/01 è solo `L1`.
**Correzione:** 15/01 e 24/01, oppure togliere i 5 stadi da quella riga e metterli nella tappa 4. Anche in SINTESI r. 36.

### 10. BASSO (10/10): frasi vecchie in `PROVA-300-CHIP.md`
**Prova.** R. 8 "Niente è partito", r. 155 "Solo **C0**", r. 163 "Un sì per far partire C0". Nella tabella dei passi C0 è "**fatto il 25/12**". R. 72: "c'è posto per circa 21" giorni per i banchi UVM; nel calendario nuovo `CV` ne ha 35 (37 con intoppi).
**Correzione:** aggiornare le tre frasi, e 21 in 35.

### 11. BASSO (8/10): TABELLA r. 111, "3,0-3,1 volte" a 229,9 MHz viene dal conto vecchio
**Prova.** R. 34 dice che il conto da cui viene era "più grezzo". Con quello nuovo: (3.546 − 1.919 + 1.919 × 229,9/250) × 1,024 = 3.473 cicli, 66,2 kHz, **3,3 volte**. Lo stesso conto a 250 MHz dà 3,45, il 3,5 dei documenti.
**Correzione:** "circa 3,3 volte".

### 12. BASSO (10/10): `slack.py` si blocca su un nome sbagliato, e "100.0" non è un margine
**Prova.** Con `D3` scritto `DX` nella riga di `P2`, `timeout 5 python3 -I slack.py` esce con 124: gira per sempre. E `BM can slip 100.0 days` è solo il tetto del ciclo: quel lavoro non porta a `P2`. I margini hanno un programma solo; le regole ne vogliono due.
**Correzione:** fermarsi con un errore se un giro non aggiunge niente; stampare "100 o più, o non collegato"; un secondo conto (fine più tarda meno fine più presto).

### 13. BASSO (9/10): fine del traduttore, due date
**Prova.** SINTESI r. 34, prova "revisione pulita": 02/01 (09/01), che è `R2`, l'innesto. `PROVA-300-CHIP.md`, riga C1: "traduttore pulito (30/12, 04/01)", che è `R1`.
**Correzione:** in SINTESI "pulito 30/12 (04/01), innestato 02/01 (09/01)".

## Controllato e giusto
- 18/03, 03/05, 23/02, 29/03, 16/01, 29/01; 11/03 e 22/04; 27/02, 16/04, 22/03, 21/05; i 29, 17, 35, 11 e 18 giorni; le date delle tappe 5-8, dei passi UVM e delle memorie, dei passi della prova sui chip; la quota entro il 04/02.
- Durate di corsia, clock e scadenze: uguali a `RISULTATO-MENO-STADI` §4. Gli intoppi aggiunti sono dichiarati "miei".
- Memorie oltre 64 KiB dopo il solo innesto B: giusto (`big-memories/RISULTATI.md` r. 75-78).
- "Nessuna data" senza corsia o a 229,9 MHz: onesto, le istruzioni ricche non hanno una stima completa.
- L'avviso di `PIANO-v4.md` va d'accordo con la tabella.

## Uscite delle skill
- **Modo CEO:** HOLD SCOPE (deciso da Claude, da rivedere): è una correzione di date. Il problema giusto è affrontato: che cosa è una data e che cosa è una scelta. I rilievi 2, 4 e 5 sono i buchi.
- **Rete, strada più lunga:**
```
DL -> LA -> LR -> [sì] LC -> KL -> JN -> L2 -> [sì] T1 -> T2 -> T3 -> [sì] F1 -> F2 -> F3 -> C6 -> [sì] D3 -> C5 -> P2
 \     \-> A3 -> L1 ----------------/                              QR -> X1 --/              /
  \-(?)-> A3 prima di LA: +5 giorni (rilievo 1)                      [sì] D1 -> D2, XS -----/
```
- **Errori e casi limite:** `slack.py` (rilievo 12). `calendar.py` con un nome sbagliato si ferma con un errore.
- **Sicurezza, prestazioni, rilascio, interfaccia:** nessun rilievo; nessun segreto nel diff, niente si pubblica da solo.
- **Prove:** due modi per i calendari, uno solo per i margini.
- **Danno che non si annulla:** nessuno. Gate edits: none, il diff non allenta nessun controllo nel codice.
- **Pre-Landing Review: 13 issues (1 critical, 12 informational).**
