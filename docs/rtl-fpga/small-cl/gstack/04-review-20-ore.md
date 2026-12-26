# Revisione: patch del core con meno memoria, programma delle 20 ore, costi (25/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** il codice di `lab/rtl-fpga/small-cl/` da 6c6ae7ac in poi. Codex non è installato: i revisori esterni sono altre istanze di Claude, ognuna nuova, con solo i file e la domanda.
- **NON verificato:** niente su AWS vero o su una FPGA vera. Rocky 8.10 con il suo gcc: non provato.

| Giro | Chi, su che cosa | Critici / alti / medi / bassi | Che cosa si è fatto |
| --- | --- | --- | --- |
| 1 | revisore esterno, patch di `fewer-bram` | 0 / 0 / 2 / 1, **pulito** | la forma dei core contata nel circuito finito ora conta (caso `coda`); le prove dei comandi girano con la forma vera, 512 e `bram`. Il basso è nel foglio di `fewer-bram`, di un altro lavoro |
| 2 | revisore esterno, quelle correzioni | 0 / 0 / 0 / 2, **pulito** | una coda che non si può contare si scrive e non fa scartare una sintesi già pagata (caso `coda_ignota`) |
| 3 | gstack `review` completa, programma delle 20 ore | 3 rilievi senza voto nella scala nostra (li conto medi) | se la preparazione fallisce si salva lo stesso com'era la macchina (scheda, driver, messaggi del sistema); il segnaposto dei conti; i messaggi mai visti in una prova sono segnati |
| 3 | revisore esterno, programma delle 20 ore e costi | 0 / 0 / 1 / 5, **pulito** | uno scambio che non si spegne, o una scheda persa, dopo un giro disturbato dal computer è sempre un fallimento, con la sua prova; corretti anche i cinque bassi |
| 4 | revisore esterno nuovo, tutte le correzioni | 0 / 0 / 0 / 2, **pulito** | una coda corta poteva restare fuori dalla riga dei rapporti, che elenca al massimo quattro forme: adesso se i core elencati non sono tutti il file non passa (caso `coda_nascosta`); la colonna dei costi "contate" è stata rifatta contando anche le scritture |
| 5 | revisore esterno nuovo, la correzione del conto delle code | 0 / 0 / 1 / 1, **pulito** | il medio era nella prova: la coda corta non era davvero nascosta. Corretta (64 posti): con il codice di prima il circuito sbagliato passa, con quello di adesso no. Il basso resta scritto: nessuna prova controlla che la riga letta sia quella intera e non quella tagliata a 300 caratteri |
| 6 | revisore esterno nuovo, prova su Rocky 8.10 e programma `l-agenda` corretto | 0 / 0 / 1 / 3, **pulito** | il medio era una frase falsa in `PASSAGGIO.md` su quali programmi vedono gli 8 guasti: corretta. Corretti anche i tre bassi: il secondo motivo per cui il guasto si vede, i file che fanno ripartire la prova su Rocky, dove stanno le registrazioni. Sono frasi e un elenco di file: nessun codice che gira è cambiato |

Una scelta dichiarata: se Vivado dà un altro nome al puntatore di una coda, quella coda si scrive come non contata e il file passa lo stesso. In quel caso la protezione è la misura riletta nei sorgenti prima della sintesi.
