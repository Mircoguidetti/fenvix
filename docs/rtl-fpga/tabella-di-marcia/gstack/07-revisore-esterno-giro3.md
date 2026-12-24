# Revisore esterno, giro 3: tabella di marcia (24/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 4 medi, 1 basso. TM = `TABELLA-DI-MARCIA.md`, P4 = `PIANO-v4.md`.

## Controllato
- Rilanciati i tre programmi Python e i tre awk: stessi numeri dei file salvati.
- Costi delle fasi uguali a P4 §7 (somma 1.752 €, tetto 3.912 €); orari della sintesi uguali a `tetto.sh`; divisione delle decisioni confrontata con `CLAUDE.md` r. 26-42.
- **Non controllato:** prezzi AWS di oggi e stato della quota (niente rete). Le durate restano stime.

## Rilievi

**1. MEDIO. Manca la data della quota che evita di pagare le 30 sintesi alla cieca.**
- TM r. 14 dà solo il 23 gennaio. TM r. 67: "Se la quota arriva in tempo si fa così", senza dire quando.
- `calendar.txt` r. 15 e 18: le 30 sintesi partono al giorno 9,5 e la misura dello scambio dura 4 giorni. 9,5 - 4 = 5,5: **30/12**.
- Correzione: in r. 14 e r. 67 scrivere "entro il 30/12 per misurare lo scambio prima di pagare i 299 €; entro il 23/01 per non spostare il 10/02".

**2. MEDIO. Il 5,5× non dice che il banco non deve intervenire a ogni ciclo.**
- P4 r. 58 lo mette fra le condizioni: "Se lo fa, si scambia due volte per ciclo e si va più piano". P4 r. 543-545: un 3× scende a 1,25-2,3× (cocotb) o 1,4-2,1× (UVM).
- TM r. 11 elenca le condizioni e non c'è. TM r. 71 chiede il confronto delle uscite a ogni ciclo, senza dire se avviene durante la corsa cronometrata.
- Correzione: aggiungere la condizione in r. 11 e in §3; dire come si raccolgono le uscite senza fermare il motore.

**3. MEDIO. I 178 € della tappa 7 non bastano per la prova scritta nella tappa 7.**
- `costi_v4.py`, fase 5: 40 h di f2.6xlarge e solo **5 h** di f2.48xlarge.
- TM r. 27 usa il test di riferimento da 8 ore, che in P4 r. 91-92 ha 3 corse per compilazione. A 2,45× una corsa dura 3,27 h, tre 9,8 h: circa 174 € invece di 89 €. In più Verilator: almeno 8 h di c7i.16xlarge, circa 26 €, che in §4 non c'è.
- TM r. 118 dice solo che le ore dei pacchetti sono in più, "da stimare".
- Correzione: scrivere la stima (almeno +110 € circa) e chiedere il sì su quella.

**4. MEDIO. "Quelle 83 si raggiungono con il Piano B" (TM r. 46) è detto come un fatto.**
- P4 r. 735: le licenze del cliente nel cloud "restano NON VERIFICATE"; la prova P3 con VCS, Xcelium o Questa non è fatta (TM r. 44).
- P4 r. 683-684: il numero è "fuori dalla riga cosa vendiamo e a chi". `CLAUDE.md` r. 47: quei numeri si buttano. TM r. 4 parla solo di chi usa Verilator, e TM r. 46 non lo ricorda.
- Correzione: "il Piano B serve a provare ad arrivarci; non è verificato e non è il mercato di oggi".

**5. BASSO. Due numeri per lo stesso caso.** TM r. 12: "circa 2,7" con il banco al 50%; TM r. 82: 2,8-2,9×; `uvm55.txt` r. 4: 2,75-2,89. Correzione: "circa 2,8".
