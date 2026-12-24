# Revisore esterno: controllo dopo il banco UVM di riferimento (24/12/2026)

Ogni giro è un'altra istanza di Claude, nuova, che ha avuto solo file e domanda, in sola lettura.

## Giro 1: 0 critici, 1 alto, 6 medi, 4 bassi. NON PULITO
| # | Rilievo | Correzione |
| --- | --- | --- |
| A1 | dei 43 controlli di protocollo i 7 guasti ne provano uno: un banco che ne perde 42 sembrerebbe solo più leggero | prova 4: un campo guastato per ogni controllo spostato, stesso errore nei due banchi |
| M1 | il bisogno era calcolato solo con il motore al 3× | aggiunto il caso a 5,5×: al 20% quasi non servono, al 50% servono 2,6-2,9 volte |
| M2 | sembrava accorciare la data | scritto che non la sposta |
| M3 | mancavano chip, corsa di base, tempo di Verilator e viaggi per arrivare al 2,45× | prova 2 sul 5×5; prova 7 nuova con il conto |
| M4 | ritardi a caso non ripetibili nella logica | si registrano e si danno come tabella |
| M5 | mancavano le istruzioni per lr10 e GitHub Actions | aggiunte |
| M6 | ordine dei pacchetti fra agenti | trappola aggiunta |
| B1-B4 | riga di W, agenti provati sul 5×5, cartelle da leggere, controllo dei percorsi | corretti |

## Giro 2: 0 critici, 1 alto, 1 medio, 4 bassi. NON PULITO
| # | Rilievo | Correzione |
| --- | --- | --- |
| A1 | le prove 5 e 7 non separavano la logica nuova (nella FPGA) da UVM (sul computer): con motore 5,5× e banco al 50% il conto va da 2,33× a 3,59× | tre corse e due costi, L e U; formula nuova nella prova 7 |
| M1 | la lista delle operazioni chiede di rifare corse che l'incarico vietava | permesso scritto |
| B1 | un campo guastato può cambiare la risposta del banco | nella prova 4 si confrontano i due banchi fra loro |
| B2-B4 | file di GitHub Actions, `run_all.sh`, riga C6 | corretti |

## Giro 3: 0 critici, 1 alto, 2 medi, 1 basso. NON PULITO
| # | Rilievo | Correzione |
| --- | --- | --- |
| A1 | nel conto Verilator usava sempre i pacchetti: con una logica lenta il nostro risultato saliva (2,47× invece di 2,33×) | Verilator usa il più veloce dei due modi |
| M1 | il verdetto non diceva per quanti agenti vale, né che i tempi vengono da macchine diverse | una riga per numero di agenti; limite scritto |
| M2 | la prova 6 non dava la velocità che la prova 7 chiedeva | due casi stimati, dalle operazioni |
| B1 | i controlli di protocollo sono 44 | corretto |

**Metodo cambiato.** I giri 2 e 3 hanno trovato lo stesso tipo di errore, il conto finale. La formula è ora in `lab/rtl-fpga/lavori-lanciabili/uvm_verdict.py`: rifà sei valori di `uvm55.txt`, il controesempio del revisore, e un controllo sulla logica più lenta, che il giro 4 ha trovato insufficiente.

## Giro 4: 0 critici, 1 alto, 3 medi, 2 bassi. NON PULITO
| # | Rilievo | Correzione |
| --- | --- | --- |
| A1 | la logica misurata a un thread si sommava a un Verilator a 28 thread: 3 µs bastavano per un "sì" falso | il "sì" si dà con la logica a 0 per Verilator |
| M1 | la frase "una logica più lenta non alza mai il risultato" era falsa | tolta; 20.000 casi a caso controllano che niente stia fuori dalla fascia |
| M2 | mancava il passaggio da viaggi a µs | lo fa il programma: 10 µs per viaggio, più i byte |
| M3 | "in proporzione alle operazioni" non era il caso peggiore | un aumento in più (12%, poi 15%), dalla differenza vista fra le FPGA di lr10 |
| B1, B2 | numeri di agenti nelle prove; percorso del programma nell'incarico | aggiunti |

## Giro 5: 0 critici, 0 alti, 1 medio, 3 bassi. PULITO
| # | Rilievo | Correzione |
| --- | --- | --- |
| M1 | il "sì" non teneva conto del rumore fra le ripetizioni | il conto si fa due volte, anche con i valori peggiori |
| B1 | la differenza più grande vista fra le FPGA è 14,5%, non 12% | 15% |
| B2 | mancava il ramo del commit 2ea5d561 | aggiunto |
| B3 | documento e programma non ancora sul ramo | commit e push di questo giro |
