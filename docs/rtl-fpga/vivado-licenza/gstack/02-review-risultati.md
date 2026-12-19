# Revisione gstack dei risultati della prova licenza Vivado (19/12/2026)

File rivisti: `RISULTATI.md`, `lab/rtl-fpga/vivado-licenza/risultati/righe-fnx.txt`, `frequenza.py`, `frequenza.awk`,
`risultati/frequenza.txt`, contro le 3 schermate di CloudShell mandate da Mirco (non nel repo: una mostra un dato
personale). gstack 1.113.1.0 (commit `919b0d549`, non modificato), skill `review` in modalità "full review" con
`--all-specialists`: 12 specialisti più l'audit dei casi limite, un agente per ognuno. Revisore esterno: un'altra
istanza di Claude con solo i file, le schermate e la domanda (Codex non è installato).

Tutti i revisori hanno ricopiato da capo i numeri dalle schermate e rifatto i conti: **nessun numero ricopiato male,
nessun conto sbagliato** in nessun giro. I rilievi riguardano etichette e frasi che dicevano più dei dati.

| Giro | Commit | Specialisti + audit (rilievi provati) | Revisore esterno | Correzioni |
| --- | --- | --- | --- | --- |
| 1 | 0cfe638 | 0 CRITICO, 0 ALTO; MEDIO: limite "BRAM" del banco diviso dato come MISURATO (la sua riga `impulso` non è nelle schermate); rimando a `test_locale.sh` come prova del comportamento di Vivado (è un Vivado finto); "l'involucro non aggiunge LUT" senza misura; "codici di uscita" al plurale (si vede solo quello del banco diviso); termini d'uso della licenza non detti; 561 MHz da slack negativo. BASSO: orari delle schermate (10:25, non 10:26; la prima senza orologio); terminazione "entro" le 10:21, non "dopo"; 2d 5 min è un calcolo; AMI 1.19.5 non nelle schermate; barre verticali nella tabella; copie delle tabelle `util` omesse non dichiarate; disco a 300 GB come tetto; costo non rifatto in modo indipendente; intestazione di `n4-memoria/RISULTATI-A4-A2.md` superata | **PULITO** (1 MEDIO: limite BRAM del banco diviso dedotto; 4 BASSO: Vivado finto, 2d 5 min, AMI, orario) | tutte, commit 586aa43; `n4-memoria` non è un file di questa cartella: segnalato al coordinatore |
| 2 | 586aa43 | 0 CRITICO, 0 ALTO; MEDIO: 561 MHz STIMATO in tabella e CALCOLATO in testa; rimando a questo file che non esisteva; durata della 2d (minuti troncati, partenza non vista). BASSO: "arriva a 637 MHz" senza DEDOTTO; argomento "stessa fine della riga" debole (anche l'errore finisce così); fuso del telefono supposto; download fallito non nelle schermate; flip-flop dell'involucro non contati; prezzi copiati in due file | **PULITO** (1 BASSO: etichetta dei 561 MHz) | tutte tranne i prezzi copiati (motivo sotto), commit d740a65 |
| 3 (rilettura) | d740a65 | specialista targeted: nessun rilievo; audit dei casi limite: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO ("il banco diviso ne ha quindi 4" senza etichetta) | **PULITO** (1 BASSO: commit delle correzioni del giro 2 non scritto in tabella) | tutte e due, commit successivo; rilette dal giro 4 |
| 4 (rilettura) | 9a4e66a | — | **PULITO**, 0 rilievi (revisore esterno nuovo sul diff delle correzioni) | nessuna |

**Esito: 4 giri, ultimo PULITO senza rilievi.**

**Bassi lasciati, con il motivo:**
- Prezzi scritti a mano in `frequenza.py` e `frequenza.awk` come in `costo.py`: il file lo dichiara, e il controllo
  indipendente del costo è la fattura AWS, non un terzo programma.
