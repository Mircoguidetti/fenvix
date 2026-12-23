# Revisione gstack `plan-eng-review` del piano della corsia v4 (C1), 23/12/2026

**Cosa vendiamo e a chi** (`PIANO-v4.md` r. 40-42): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato.
**Oggetto:** `../PIANO.md`. Fuori discussione (scelte di Mirco): un gruppo da 8 posti, Lf 4, catene intere, solo C1.
**Come:** testo della skill seguito per intero; saltati, come chiesto, script, telemetria, log e PR. Saltata anche la "voce esterna" della skill (chiede un altro agente): il revisore esterno resta da fare. Ai punti di approvazione ha scelto Claude: "deciso da Claude, da rivedere".
**Nessun file del repository è cambiato**, tranne questo rapporto. Le prove mie stanno in `/tmp` e non sono salvate: per ognuna c'è scritto come si rifà.

## Esito: **NON PULITO**. Critici 0, alti 1, medi 4, bassi 5
Il piano è buono: tutte e 8 le scelte reggono; 4 vanno bene così come sono (1, 4, 7, 8), 4 hanno solo il testo o i numeri da correggere (2, 3, 5, 6). L'alto si chiude con una riga in più nelle scelte, non con un lavoro nuovo.

## Rilievi
| # | Voto (fiducia) | Dove | Rilievo |
| --- | --- | --- | --- |
| A1 | **ALTO** (9/10) | PIANO r. 8 e tabella delle scelte | Non è deciso come un core normale nomina un registro della corsia, e il core v4 oggi non sa farlo |
| M1 | MEDIO (9/10) | PIANO r. 8 | Manca l'accesso dell'host ai registri della corsia: lì ci sono parole di stato del chip |
| M2 | MEDIO (9/10) | PIANO r. 8, scelta 1, piano B del punto 1 | Parole da 72 bit e 8 posti: non è deciso come stanno nel file, né se `NOP #n` vale per posto |
| M3 | MEDIO (10/10) | PIANO r. 9 | "Stesso formato di `isa-v4.csv`": il lettore di oggi rifiuta la tabella della corsia |
| M4 | MEDIO (9/10) | PIANO, scelta 3 | 109 e 27 vengono da calendari superati, e il costo in cicli dell'ingresso con `XRCV` + `SEND` non è scritto |
| B1 | BASSO (9/10) | PIANO, scelta 2 | `#slot` di `XSEND` ha 16 bit nella v4, il campo `b` di `corsia.v` ne ha 12 |
| B2 | BASSO (9/10) | PIANO, scelta 5 | Formula giusta, ma con il "4" fisso, e hmax sta in quattro programmi |
| B3 | BASSO (9/10) | PIANO, scelta 6 | "Scritto dalla pipeline" comprende `XRCV`, che azzera il riporto |
| B4 | BASSO (10/10) | PIANO, Stima | 1 ora e mezza non torna con il ritmo citato: sono circa 4 ore e mezza, revisioni comprese |
| B5 | BASSO (9/10) | PIANO r. 11 e prova P2 | "Solo quelle righe" lascia fuori due note; il banco di prova di oggi non stampa il registro di arrivo |

### A1. Il `SEND` da un core normale alla corsia (ALTO)
È il cuore di C1 ("passaggio dei valori fra corsia e core normali") e non c'è una scelta. Oggi si rompe in tre punti:
- **il registro:** i banchi degli arrivi sono gli indirizzi 0-2.047 (`corsia.v` r. 5-7), quindi servono 11 bit: 3 di banco e 8 di posto. Il core v4 ne manda 8: `st_rd[2] <= s1_rd[7:0]` (`fnx4_core.sv`), e `inj_rd` è `[7:0]`. Il numero del banco si perde;
- **la regola:** la v4 vieta `#rd` sotto 1.792 (ISA v2 §4; `modello_v4.py`: `esige(v['rd'] >= self.rete, ... 'SEND fuori dalla parte della rete')`). Sette banchi su otto sono vietati;
- **il numero della corsia:** nei calendari è NX · NY. Su lr10 (toro 18 × 18) è 324, e 324 / 18 = 18: `serve_y` di `fnx_nodo.sv` è vero in ogni nodo, quindi il messaggio gira nel toro senza arrivare. Va deviato prima del nodo.

Non è un caso raro: 6.100 e 6.066 arrivi nella corsia nei due calendari salvati. Nessuna prova del piano lo vede, perché P2 prova `corsia.v` da sola.
**Correzione:** una scelta 9: core della corsia = NX · NY; `#rd` da 0 a 2.047 = banco · 256 + posto; eccezione scritta alla regola di v2 §4; nota per la C7: `inj_rd` da 8 a 11 bit, con uscita verso la corsia prima di `fnx_nodo`. In più una tabella "regole della v4 che la corsia cambia": quella vecchia c'è già (`corsia-calendario/registri/PIANO.md`, "Regole della ISA che la corsia cambia") e va ripresa. In P1 o P4: un `SEND` verso ognuno degli 8 banchi, e uno verso un banco da 8 a 15 rifiutato.

### M1. L'host e lo stato che vive nella corsia (MEDIO)
Nei calendari salvati la corsia scrive **160 e 223 parole di stato** (nodi `scrivi`). ISA-v4 §6 vuole che l'host legga e scriva ogni registro a motore fermo. `corsia.v` ha solo la scrittura (`host_we`, `host_a`, `host_d`), nessuna lettura; e la mappa dei nomi rifiuta registri oltre 2.047 (`modello_v4.py`: `0 <= r < self.R`, con R al più 2.048), mentre lo stato della corsia sta da 2.048 in su. Senza regola, C3 e C5a non sanno dove leggere lo stato da confrontare con Verilator.
**Correzione:** una voce nel contratto: indirizzi 0-4.095 della corsia nella mappa dei nomi, lettura e deposito a motore fermo; la porta di lettura si segna per la C7.

### M2. Parole da 72 bit e programmi degli 8 posti (MEDIO)
Il file v4 ha "8 byte ciascuna" (ISA v2 §8) e un `inizio` e una `lunghezza` per core; la corsia ha 8 posti e parole da 9 byte. Il caricatore fa una scrittura da 64 bit per parola (`carica4.py`, `scritture`; `h_wd` è `[63:0]`). Il piano rimanda il caricamento alla C7, ma il formato del file serve già a C2 e C3. Non è detto nemmeno se `NOP #n` ferma un posto o tutti e 8.
**Correzione (scelta di Claude):** 8 programmi, uno per posto, ognuno con il suo `inizio` e la sua `lunghezza`, `NOP #n` per posto; un file a parte per la corsia, 16 byte per parola (i 7 alti a 0), così `NOME.fnxp.bin` non cambia. Per l'host: due scritture per parola.

### M3. La tabella delle istruzioni (MEDIO)
Prova: tre righe finte date a `leggi_tabella` di `fase2/motore/isa.py`. Uscita: `bit fuori 0-63 o al rovescio: 71:67`; `ADD: registro rd non da 11 bit`; `ADD: latenza 'Lf', la v1 ha solo L`. Le stesse colonne vanno bene, il lettore no, e nemmeno `decodifica` (fissa a 64 bit). Chi parte da "stesso formato" in C2 e C3 si ferma lì.
**Correzione:** scrivere "stesse colonne, lettore nuovo"; il lettore nasce in `prova/` con larghezza e bit dei registri come parametri, e C2 e C3 usano quello. Uno solo, se no la codifica ha due fonti.

### M4. I valori da fuori nella corsia (MEDIO)
- 109 e 27 sono giusti: li ho ricontati (registri nei banchi meno quelli scritti da qualcuno: 14.537 − 14.428 e 14.145 − 14.118). Ma i due calendari hanno VCPL **2.027 e 2.541**, quelli della ricerca vecchia; quelli del risultato hanno **1.578 e 2.194**, e nella FPGA 6 la corsia ha 11.756 istruzioni, non 7.829. Le altre 6 FPGA non sono contate.
- Il costo: `XRCV` al ciclo 0, pronto a 14; `SEND` a 14, arriva a 14 + 14 + 4 = 32, si legge a **33**. Nei calendari di lr10 quel valore si legge dal ciclo 0 (`ricontrolla.py` salta il controllo per costanti e ingressi). Con una cassetta nella corsia sarebbero 4 cicli. La differenza è al più 29 cicli su 2.194, l'1,3 % (STIMATO, solo se quel valore sta sulla catena più lunga).

La scelta resta giusta: 1,3 % al massimo contro un arrivo in più nella consegna. **Correzione:** scrivere da quali calendari vengono i numeri e il costo di 33 cicli, che C5b deve mettere nel calendario prima di misurare il guadagno.

### Bassi
- **B1.** `isa-v4.csv`: `slot:36:21`, 16 bit. `corsia.v`: `pds[1] <= b1`, 12 bit. Il circuito della raccolta non usa il numero di casella ma l'ordine, quindi basta la codifica: `#slot` in `b` e `c` insieme. Per `XSEND` il campo `c` non è un registro (maschera `0001`).
- **B2.** Scrivere: pausa ≥ max(1, hmax, hmax + L − Lf − salto). Il piano B della corsia mette un registro in più sugli incroci: salto 5, quindi hmax + 5. Hmax sta in `fnx4_passo.sv` (`PAUSA`), `modello_v4.py`, `banco4.cpp` (`PAUSA_MIN`) e nell'ultima riga di `scambio_massimo` di `carica4.py`, che serve a scegliere X: elencarli nel contratto per C3 e C7.
- **B3.** `XRCV` scrive con la porta della pipeline (`fnx4_core.sv`: tipo 6 diventa 1) e mette C = 0. La regola va scritta "da un `ADD`, `ADDC`, `SUB` o `SUBB` dello stesso core". La parola sola vede i registri di arrivo, e basta per i legami fra corsia e core normali; il resto lo vede il controllo per nome di C4.
- **B4.** ISA-v4 §14: 2,5 giorni stimati, 5 ore e mezza vere, revisioni comprese. 5,5 / 2,5 = 2,2 ore per giorno stimato, quindi 2 g sono 4,4 ore. Il piano ricava 0,09 con giorni da 24 ore e poi lo usa con giorni da 8. Conta, perché decide quando scatta "finito molto prima, si rivede da capo".
- **B5.** `RIMISURA.md` §3 chiede anche una nota in testa a due documenti: scrivere "righe e note". Per P2 `tb_corsia.sv` stampa per un `SEND` solo `sdst` (il core); il registro di arrivo esce su `wa` nello stesso ciclo. Provato in Verilator: parola da 72 bit con core 37 e registro 1.800, uscita al ciclo t + 4 `core 37, wa 1800, wv 0`. Quindi `corsia.v` va bene com'è, ma serve un banco nuovo in `prova/`.

## Le scelte del piano
| Scelta | Esito | Prova |
| --- | --- | --- |
| 1. Parola da 72 bit | **confermata**; il file va deciso (M2) | 5 + 12 + 4 · 12 + 5 = 70 bit, più `u` = 71 su 72. Con `rd` da 8 e il codice corto di `LUT`: 4 + 8 + 48 + 5 = 65, quindi 64 non bastano con 32 funzioni |
| 2. Campi dove li vuole `corsia.v` | **confermata**, tranne `#slot` (B1) | parola da 72 bit data a `corsia.v`: valore, core, registro e ciclo giusti |
| 3. Niente cassetta | **confermata**, numeri **da correggere** (M4) | costo al più 1,3 % |
| 4. Solo V = 1 | **confermata** | il caricatore del core v4 rifiuta `voli` = 2 (`carica4.py`) |
| 5. Pausa più lunga | **confermata**, testo da completare (B2) | provate tutte le coppie di ritardi su 5 tori: il minimo vero è hmax + 6 in tutti (6, 7, 9, 24, 40). Con la pausa di oggi ci sono scontri in tutti e 5 |
| 6. Riporto dalla sola parola | **confermata** per corsia e core normali, testo da correggere (B3) | un `SEND` scrive solo registri da 1.792 in su (core) o sotto 2.048 (corsia): si riconoscono dal campo |
| 7. Un `XSEND` per ciclo | **confermata** | massimo 4 in 48 calendari (`corsia-lr10/risultati/*.json`). Arrivano dopo Lf + 4 = 8 cicli, prima dei 14 che la raccolta conta |
| 8. `isa` = 5 | **confermata** | `modello_v4.py`: `esige(self.isa == 4`; il 5 non è usato altrove (cercato in `docs` e `lab`) |
| Dove gira | **confermata** | qui: 4 CPU, 15 GB, Verilator 5.054. `prova_corsia.py` con Lf 4, 20 programmi da 200 cicli: 33 s. Il minuto di P2 torna. Niente da misurare in velocità, quindi GitHub Actions non aggiunge niente e rifà l'installazione a ogni corsa |
| Correzioni di `RIMISURA.md` | **confermate** | i quattro documenti non sono cambiati dal commit 22287801 (`git diff` vuoto): i numeri di riga valgono |
| **Aperte** | A1, M1, M2 | mancano nel piano: la proposta è sopra |

## Uscite chieste dalla skill
**Controlli di realtà:** premesse 8 su 8 controllate, 1 con dati superati (M4). Già fatto: no, nessuna regola della corsia per la v4 nel ramo. Interfacce: A1, M1, M3. Decisioni di Mirco: rispettate. Numeri: B4. Richieste di C1 (`PIANO-v4.md` r. 495): posti, ritardi, banchi, codifica, riporti coperti; il passaggio dei valori a metà (A1). PR: nessuna.
**Portata:** accettata com'è. Sono circa 11 file (STIMATO: 2 di contratto, 4-5 di prove, 4 documenti con sole righe corrette), sopra la soglia di 8 della skill; nessun servizio nuovo. Non taglio niente: ogni file risponde a una voce di C1 o alle correzioni chieste (deciso da Claude, da rivedere).
**Due forme:** (a) un contratto a parte che elenca le differenze dalla v4; (b) la corsia dentro `ISA-v4.md`. Meglio (a): `ISA-v4.md` e i suoi programmi restano fermi. Il rischio è di avere regole in due posti, e lo chiude la tabella delle differenze (A1).
**Architettura:** A1, M1, M2. **Qualità:** M3, B1, B3. **Velocità delle prove:** nessun rilievo.

```
core normale --SEND #324,#rd(11 bit)--> [uscita prima del toro: A1] --> porta j --> banco j --> posti 0-7 --> banco 8+s
     ^                                                                                           |        |
     +---------- SEND, arrivo a Lf+4: pausa hmax+6 (scelta 5) -----------------------------------+        +--> XSEND, 1 per ciclo --> raccolta
lotto --> cassetta --XRCV--> core normale (33 cicli prima che la corsia legga: M4)      host --> scrive; legge: M1
```

| Percorso | Prova nel piano | Manca |
| --- | --- | --- |
| Codifica, andata e ritorno | P1 | `XSEND` con casella oltre 4.095 (B1) |
| Parola → `corsia.v` | P2 | banco che stampa il registro di arrivo (B5); un guasto per ogni campo, non solo uno scambio |
| `SEND` da core normale a corsia | nessuna | gli 8 banchi, e un banco dei posti rifiutato (A1) |
| Pausa | P3 | salto 4 e 5 (B2) |
| Riporto spezzato | P4 | nei due versi: corsia → core e core → corsia |

**Cosa può andare storto dopo:** valori nel banco sbagliato, se la C7 riusa gli 8 bit di oggi (A1, nessuna prova nel piano: è il motivo dell'ALTO); guadagno di lr10 misurato senza i 33 cicli (M4); pausa corta dopo un registro in più (B2).
**Non in questo lavoro:** C2, C3, C7, V = 2, cassetta nella corsia, due gruppi da 4. **Lavoro in parallelo:** no, è in fila; solo le correzioni di `RIMISURA.md` sono indipendenti.
**Ordine consigliato:** A1, M1 e M2 nel piano prima di scrivere il contratto; M3 prima di P1; il resto insieme.
**Non verificato:** la frequenza con gli incroci e i core normali insieme (C7 e sintesi); il numero dei valori da fuori nei calendari finali, che non sono salvati.
