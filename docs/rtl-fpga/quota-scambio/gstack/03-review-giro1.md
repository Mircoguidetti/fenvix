# Revisione gstack `review` dei risultati "quanto scambio si nasconde con V = 1", giro 1 (22/12/2026)

**Esito: NON PULITO.** 0 critici, 1 alto, 1 medio, 5 bassi, tutti con la prova. Nessun file corretto da me.

**I periodi dichiarati reggono** (4.689 / 4.935 / 4.676 e 4.097 / 4.624 / 4.268). È sbagliato il limite "sotto cui non si può scendere", e manca la risposta pulita a "quanto si nasconde".

- **Skill:** gstack `review`, "full review" con `--all-specialists`, commit `e0b0809c`. Tipo di modifica: misto (codice, dati, testo).
- **Specialisti fatti da me, uno dopo l'altro** (nessun altro agente): prove, manutenzione, prestazioni, semplificazione, stati, affidabilità, sicurezza, controllo incrociato, casi limite. Contratti API, dati e grafica: niente da guardare.
- **Diverso dalla skill:** gli script di gstack (`gstack-*`), registro e telemetria non sono stati eseguiti. Delle liste degli specialisti ho letto le voci principali, non tutto. Il revisore esterno è un lavoro a parte.

## Cosa ho verificato / cosa NON ho verificato
**Verificato (eseguito qui):**
| Controllo | Risultato |
| --- | --- |
| `controlla.py` su a0, X 2.666 | uscita identica a quella salvata |
| `prove.py` su a0 | `PROVE: OK` |
| `verifica.py`: 9 guasti nuovi, uno per ogni tipo di dipendenza trovato | presi 9 su 9, 0 falsi allarmi sul calendario buono (a1, FPGA 2) |
| RTL di a0 con trasporto 2.032 invece di 1.878 | 4.689 cicli, scambio più lungo 2.612: il periodo tiene |
| RTL di a0 con tutte le 20.165 parole, anche quelle che nessuno legge | 4.689 cicli, scambio più lungo 2.594: tiene |
| RTL di a0 con trasporto 2.300, troppo lento apposta | 4.763,5 cicli: la prova RTL sa dire di no |
| Tabella del §1 rifatta da `risultati/` con un programma mio | tutti i numeri uguali |
| "circa 3.000 istruzioni urgenti in pochi core" (a0, divisione di oggi) | giusto: il core più carico ne ha 2.791-2.975 in tutte le 8 FPGA |

**Non verificato:** compilazioni e divisioni rifatte da capo; `controlla.py` sugli altri 5 casi; RTL di a1 e a2 e del trasporto veloce (letti solo i file salvati). `conto.awk` non rieseguito: la richiesta di permesso per quel comando è rimasta senza risposta.

## ALTO
### A1. Il limite "nessun calendario può scendere sotto 4.480 / 4.397 / 4.416" è falso con più lotti per coppia
`limite.py` r. 21-34 e 37-49; `RISULTATI.md` §3, tabella della sensibilità e rimedio 3.

**Perché.** Il conto tiene, per ogni coppia di FPGA, solo il cammino più lungo e li mette in fila. Ma la parola che arriva tardi può non essere quella da cui parte il cammino lungo dopo. Con un lotto per coppia
il conto vale; il risultato però usa fino a 7 lotti, e lì no.

**Prova 1, controesempio con il codice del repo** (`/tmp/rev-gs/finto.py`: 2 FPGA, 2 parole per verso, cammini 1.000 e 14, X 2.666):
```
limite.py: nessun calendario sotto 3680
un lotto per coppia: P 3680
due lotti per coppia: P 3187 fasi [160, 0]   errori di verifica_lotti []
```
**Prova 2, Rocket vero.** Stesso conto rifatto parola per parola, che vale per qualunque numero di lotti (`limparola.py`, `media.py`):

| X = 2.666 | a0 | a1 | a2 |
| --- | --- | --- | --- |
| Limite scritto | 4.480 | 4.397 | 4.416 |
| **Limite che vale** | **4.174** | **4.174** | **4.173** |
| Periodo trovato | 4.689 | 4.935 | 4.676 |

Se ogni core che legge ha la sua `XRCV`, in a0 scende ancora: 4.146. Le altre righe della sensibilità (a0): X 2.200 → 3.708 (scritto 4.014); 3.150 → 4.658 (4.964); 4.000 → 5.508 (5.814). A X 1.250 resta 3.178 (decide il calcolo).

**Effetto.** Il margine che resta con V = 1 è al più **11-15 %** del periodo, non 4-11 %. E "V = 2 è l'unico modo di passare sotto il limite della tabella" non è vero. Non è provato che 4.174 si raggiunga: è solo un limite.
**Perché le prove non l'hanno visto:** `prove.py` punto 4 confronta `media_massima` con tutti i giri di FPGA, cioè con lo stesso modello sbagliato.
**Correzione:** fare i giri sulle parole, non sulle coppie; aggiungere a `prove.py` il controesempio qui sopra; rifare `limite-a*.txt`, la riga "Limite", il "4-11 %" e il rimedio 3. Scrivere che il limite vale con le `XRCV` nei core scelti da `entrate`, o usare il modo `tutti`.

## MEDIO
### M1. Manca il numero chiesto: quanto scambio si nasconde, senza il guadagno della divisione nuova
`RISULTATI.md`, risposta in cima e §1. Il recupero "88-106 %" confronta il calcolo **di oggi** con il periodo della divisione **nuova**, che da sola accorcia il calcolo. Il testo lo dice a parole ("per non gonfiare") ma non dà il numero.

**Prova** (`/tmp/rev-gs/conti.py`, dai file di `risultati/`), stessa divisione nuova prima e dopo:

| | Calcolo nuovo | Calcolo + trasporto | Periodo | **Trasporto nascosto** | Più veloce di "consegna gratis" |
| --- | --- | --- | --- | --- | --- |
| a0 lento | 3.826 | 5.704 | 4.689 | **54 %** (scritto 95,5) | 1,22× (scritto 1,38×) |
| a1 lento | 4.686 | 6.564 | 4.935 | **87 %** (105,6) | 1,33× (1,40×) |
| a2 lento | 4.095 | 5.973 | 4.676 | **69 %** (88,0) | 1,28× (1,35×) |
| a0 / a1 / a2 veloce | 3.826 / 4.686 / 4.095 | 4.716 / 5.576 / 4.985 | 4.097 / 4.624 / 4.268 | **70 / 107 / 81 %** | 1,15 / 1,21 / 1,17× |

**Effetto.** "Il 15 % si recupera" resta vero contro la soglia fissa del piano. Ma chi legge crede che lo scambio lento sia nascosto quasi tutto, e invece in a0 il 43 % del guadagno (779 cicli su 1.794) viene dal calcolo più corto.
Il piano §3 prometteva anche "scambio nascosto = 1 − (P − VCPL) / X" e il costo delle sole `XRCV` (periodo con X = 0): in `RISULTATI.md` non ci sono.
**Correzione:** aggiungere queste colonne e una riga in cima: "di questo, 54-87 % è scambio nascosto (lento), il resto è calcolo più corto". Aggiungere i due numeri del piano o scrivere che sono stati tolti.

## BASSI
- **B1. "La FPGA 3 sta sempre circa 1.200 cicli avanti" vale solo per 2 casi su 6.** `risultati/controllo-*.txt`: a0 e a2 lento 1.138-1.270; a1 lento 755-893; veloce 563-604, 292, 466. Correzione: "da circa 300 a 1.270 cicli".
- **B2. Trasporto e parole della prova RTL diversi dal piano, non detto.** Il piano §5 dice di usare il trasporto con più lotti (982-2.032); la prova usa 890 e 1.878. E porta solo le 17.216 parole lette, non le 20.165 che si mandano oggi: il rimedio 1 è già dentro i numeri.
  In a0 lento non cambia il risultato (le due corse RTL in tabella). Correzione: scriverlo, con quelle due corse.
- **B3. `tutto.sh` non si ferma se l'RTL non torna con il periodo.** `rtl_quota.py` stampa e basta: con trasporto 2.300 ha dato 4.763,5 contro 4.689 senza segnalare niente. Il confronto è solo in `conto.awk`, che `tutto.sh` non chiama (`grep conto tutto.sh`: nessuna riga),
  quindi `conto.txt` non si rifà, mentre `LEGGIMI.md` dice che `tutto.sh` riscrive `risultati/`. Correzione: chiamare `conto.awk` alla fine.
- **B4. Il limite alto del caricatore non è nei risultati.** È sopra X in tutti e 6 i casi: 3.861 / 3.289 / 3.563 contro 2.666 e 2.595 / 2.165 / 2.311 contro 1.700 (`risultati/rtl-*.txt`). Il piano dice che si è scelto lo scambio visto sull'RTL; `RISULTATI.md` no. Correzione: una riga nel "non verificato".
- **B5. Numeri del testo imprecisi o senza file.**
  - "434 su 256" e "5.058 parole su 4.096" (rimedio scartato): non sono in nessun file di `scartato/` o `risultati/`. Salvare l'uscita o toglierli.
  - "circa 1 su 6" parole non lette: 2.949 su 20.165, cioè 1 su 6,8. Scrivere "circa 1 su 7".
  - "ogni ciclo di scambio in più costa un ciclo": fra X 2.200 e 2.666 il periodo sale di 347 per 466 cicli (0,74); solo da 2.666 in su è circa 1.

## Punti confermati, corretti, aperti
| Stato | Punti |
| --- | --- |
| **Confermati (giusti)** | regola dei lotti e delle fasi (ISA-v4 §5.4 e §2.1); calendario uguale al compilatore; controllo senza falsi OK trovati; prova RTL: misura davvero i cicli per Vcycle a regime e sa fallire; tabella del §1; causa (lavoro urgente ammucchiato) |
| **Corretti dai giri prima** | giro 2 A1 (lotti controllati a parte), A2 (core di oggi: scadenza 0), M1 (cicli a regime), M2 (limiti che fermano) |
| **Aperti** | A1, M1, B1-B5 |

**Limite della prova RTL, già dichiarato nel testo:** le parole sono costanti, quindi prova i tempi degli scambi, non i valori calcolati.
