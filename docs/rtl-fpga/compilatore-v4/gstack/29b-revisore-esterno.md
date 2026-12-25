# Compilatore v4, prima parte: revisore esterno, giro 14 (commit f562dccb)

**Esito: NON PULITO. Critici 0, alti 1, medi 1, bassi 1.**

## Cosa ha verificato / cosa NON ha verificato
**Verificato (comandi eseguiti, script in `/tmp/x14-w/r14/`):**
- Nessun programma sbagliato. `fuzz.py`: 948 chip con forme che le prove non fanno: 870 eseguiti contro l'interprete, 0 diversi; 59 senza stato vivo; 19 rifiutati. Larghezze da 1 a 257 bit, memorie profonde 1-4.097 con 0-4 scritture, letture in catena e con indirizzo dagli ingressi, ingressi con lo stesso nome dei registri, uscite costanti o assenti, registri che si scambiano, catene di mux; F 1-8, tori come 1x5, 7x1, 5x3, 2x9, 8x6, N 1-7, L 1-30, Rn 32-1.024.
- I 19 rifiuti sono tutti dentro i limiti scritti (memoria oltre 32.768 parole, programma oltre 4.096 in un core solo, regola di una URAM con N 1, gruppo unico che non sta).
- 2.000 divisioni di memorie fra 2-8 FPGA con N 4, in quattro forme mie, quasi tutte piene fino al 90 %: posto sempre trovato.
- PicoRV32, 2 FPGA, 4 x 4: VCPL 616 come nei RISULTATI, uguale all'interprete per 300 cicli.
- `mano`, `coverage_check.py rules` (75 pezzi, 65 con guasti, 10 no) e 563 casi in `golden.txt`: come scritto. I numeri di P1 e P2 sono quelli dei log. L'esempio del LEGGIMI con tre memorie da 10.000 parole è vero.
- Guasti miei nella ricerca delle memorie, su copie del codice (rilievo 2).

**NON verificato:** P3 con Rocket e 3x3, P7, P8, tempi e memoria (non rifatti); le corse intere di `mutants`, `reasons` e `guasti` (come chiesto); altri 12 guasti che avevo preparato e non ho fatto finire per il tempo.

## 1. ALTO: con `--memorie-ogni 1` e più FPGA si rifiutano chip che ci stanno, con le memorie piene al 66-76 %
**Dove:** `fronte.py`, `SEARCHES` e `spread_memories`; LEGGIMI, voce "le memorie non stanno"; `prove.py`, `sure_split`.

**Che cosa succede.** Con N 1 una FPGA ha 32.768 parole per core solo se contiene una memoria oltre 16.384, se no 16.384. Un banco di memorie piccole che devono stare insieme può quindi entrare solo nella FPGA della memoria grande.
- La prima ricerca parte dalla memoria più grande, ma mette il banco per ultimo: le memorie sole restano dove sono, riempiono quella FPGA, e 1.000 scelte cambiate non bastano.
- La seconda e la terza partono dal banco, quando la memoria grande non è ancora in nessuna FPGA: il banco non entra da nessuna parte e si fermano subito.

**Prova** (`python /tmp/x14-w/r14/banco-n1.py`; chip fatti con `prove.tied_memories`, divisione di serie, semi 1 2 3):

| Chip (N 1) | Pieno | Compilatore | Stessa macchina, divisione data a mano |
| --- | --- | --- | --- |
| 3 FPGA 2x2: una da 24.000, banco di 55 da 1.500, 33 sole da 2.000 | 66 % (172.500 su 262.144) | rifiutato, "no partition found" | compila, uguale all'interprete |
| 3 FPGA 2x1: una da 24.000, banco di 35 da 1.000, 19 sole da 2.000 | 74 % | rifiutato | compila, uguale |
| 2 FPGA 2x2: una da 20.000, banco di 50 da 1.800, 20 sole da 2.000 | 76 % | rifiutato | compila, uguale |

- Il rifiuto esce anche dalla riga di comando: `compila4.py refused-F3k4-55-33-0.fnx --F 3 --toro 2x2 --memorie-ogni 1 --tieni-stato-morto` dà `NON COMPILATO: FPGA 1 ... le memorie (82500 parole) non stanno in 4 core da 16384 parole`.
- Non è un caso raro in questa forma: con `scan.py 400`, 42 gruppi su 287 che ci stanno di sicuro non trovano posto (5 fra il 60 e il 70 % di pieno, 17 fra il 70 e l'80 %, 20 fra l'80 e il 90 %).

**Perché è alto.** Il LEGGIMI dice "con memorie che ci stanno di sicuro ... anche con gruppi di memorie che devono restare insieme: fino al 92 % delle parole una divisione l'ha sempre trovata". La misura non può vedere questo caso: in `sure_split` con N 1 ogni core è tagliato a 16.384 parole, quindi nessuna memoria grande porta mai la seconda URAM. Chi legge un rifiuto al 66 % conclude che il chip non ci sta e che servono più core, e non è vero.

**Correzione proposta.** Aggiungere due ricerche che mettono prima i gruppi con una memoria oltre 16.384 parole e poi gli altri per parole in tutto: ordine `(max(x[0]) <= 16384, -sum(x[0]))`, con `fullest` falso e vero. Provata: sui primi 144 casi di `scan.py` i "non trovato" passano da 18 a 0 (`scan_b.py 200`). La ricerca è più lenta nei casi difficili. In più: una forma con N 1 e FPGA da 16.384 e da 32.768 parole insieme in `sure_split`, `memory_limits.py` rifatto, §3.2 e LEGGIMI aggiornati.

## 2. MEDIO: due pezzi di regole del §3 si possono rompere con tutte le prove verdi
**a) §3.2, "le operazioni si tengono in parti uguali", nella terza ricerca.** In una copia: `while ceiling < top:` diventa `while ceiling < top and not fullest:`, cioè la terza ricerca non mette più in parti uguali.
- **Prove:** `mano`, `golden`, `room --quanti 1600`, `disco --quanti 2400`, `comando`, `morti`, `divisione`, `caso --quanti 2400`, `uguale --quanti 1600`, `riparto --quanti 1600` escono tutte con 0.
- **Effetto** (`third.py`, gruppo `sure_split(1109, .9)`): la FPGA più carica passa da 48 a 64 operazioni, con media 42.
- Sfugge anche passare `False` al posto di `fullest` nella chiamata con il tetto (lì girate le prove sulle memorie, 40 casi di `room` e tutto `golden`).
- **Correzione:** in `sure_splits`, sui casi 1081 e 1109, controllare anche il carico delle FPGA; un guasto nuovo.

**b) §3.4, seconda prova quando un core è troppo pieno, con N > 1 e una memoria senza istruzioni.** In una copia: in `_memorie_n`, `if level:` diventa `if level and not sole:`.
- **Prove:** `mano`, `golden`, `room --quanti 1600`, `disco --quanti 2400`, `caso --quanti 2400`, `comando` escono tutte con 0.
- **Effetto** (`idle.py`): i due chip N 4 di `level_memories`, con in più una memoria di 100 parole che nessuno usa, oggi compilano e con il guasto si rifiutano (`programmi oltre 4096 parole: {0: 4167}` e `registri: nessun rimedio`).
- **Correzione:** aggiungere quella memoria a uno dei due chip in `level_memories`, e il guasto.

Medio e non alto: le due regole sono provate nel caso normale, sfugge solo un ramo, e non esce nessun programma sbagliato.

## 3. BASSO: "there may be one" esce ancora dove una sistemazione non può esistere
**Dove:** `dividi4._repack`; RISULTATI §4, "Dopo il giro 13", Bassi.

**Prova:** il terzo chip del rilievo 1 dà `le memorie (94000 parole) non stanno in 4 core da 16384 parole (none found in 100000 steps: there may be one)`. Quattro core da 16.384 fanno 65.536 parole: 94.000 non ci stanno mai. I RISULTATI elencano fra i bassi corretti proprio il messaggio "there may be one" anche dove non ce n'è; il LEGGIMI dice che esce con "core quasi pieni".

**Correzione:** in `_repack`, se la somma delle parole supera `len(places) * room`, dare il rifiuto semplice senza cercare.
