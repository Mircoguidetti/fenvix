# 17 - gstack `review` completa, risultati della rimisura (23/12/2026)
Oggetto: `RIMISURA.md`, `rimisura.py`, `rimisura.sh`, `risultati/rimisura/`, `git diff`. "Full review" con `--all-specialists`, fatta in fila da un solo revisore; saltati preambolo, telemetria, domande e voce esterna (Codex non c'è). **Non rilanciati:** sr1, br1, br6. Prove in `/tmp/rip-rim3-g`.
PR type: mixed. API, migrazioni, database, interfaccia, macchine a stati, sicurezza: niente da guardare nel diff. Test, affidabilità, manutenzione, semplificazione, prestazioni: nessun difetto provato nei programmi.

## Provato che va bene
- **§1:** VCPL, istruzioni, banchi, legami, letture e uscite tornano con i `.json` e i registri. Il registro del 6 core è uguale a quello pubblicato in ogni campo, tranne tempi e memoria. Conto in awk rifatto sui 9 `.tsv`: identico.
- **Il programma:** PicoRV32 k 16 rifatto: 200 / 200 / 160, "uguale", 0 spezzati su 16 (senza `--verilator`).
- **Posti del toro (`d['NX'] * d['NY']`): il controllo non perde forza.** Con 128 i posti ammessi erano 0-127 e i core 128-131, che nel toro 12 x 11 esistono, davano errore. Con 132 entrano solo quei quattro. Una memoria messa nella corsia, o nel core sbagliato, dà ancora errore `memorie` (guasti provati su PicoRV32 k 16).
  Il Rocket grande usa 128 core normali in tutti e 3 i calendari. Per Rocket piccolo e 6 core il numero non cambia (64 e 256).
- **La scelta di Lf 4 regge:** 694, 783 e 1.851 stanno sotto 721, 810 e 1.914, soglie già riportate nei rapporti 15 e 16, scritti prima delle corse. Il motivo è il margine di frequenza, che non cambia.
- **§3:** i numeri di riga sono giusti; le voci "con un numero nuovo" sono 12. Fuori da `corsia-calendario/` e `riporti-corsia/` nessun altro documento in `docs/` cita questi numeri della corsia, tranne O8, LR10 (già in elenco) e un vecchio rapporto di revisione.

## Rilievi
1. **MEDIO - §3 r. 61 (e 243-245): si cambiano i numeri, ma resta una conclusione che i numeri nuovi non reggono.** La riga dice "migliore sul Rocket piccolo ... e alla pari sul Rocket grande". Con 694 il Rocket piccolo ha circa +1,5% a 236,5 MHz e **-0,4%** a 240,8 MHz: cambia segno, come il Rocket grande (+0,9% / -1,0%), e sta dentro l'incertezza (2% frequenza, 4% calendario).
   Anche la tabella del §2 scrive "più veloce" senza dirlo. *Correzione:* in §3, "migliore solo sul 6 core; alla pari su Rocket piccolo e grande", anche per r. 243-245; in §2 aggiungere "alla pari" e i valori a 240,8 MHz (-0,4%, -1,0%, +6,7%).
2. **BASSO - +1,4% e +0,8% non sono quelli del programma citato.** `frequenza.py` (r. 62) in una copia con 694 e 783 dà **+1,5%** e **+0,9%** (1000/4,229 MHz, non 236,5 arrotondato); anche 2,817/2,776 e 3,159/3,132, i µs della stessa tabella, danno 1,5 e 0,9. *Correzione:* §2 e §3 r. 61, 238, 239.
3. **BASSO - mancano le righe che dicono da dove vengono i numeri.** `registri/RISULTATI.md` r. 232-234 cita le corse del 21/12 e la prova da capo; r. 62 e 216-217 citano `frequenza.py` e `frequenza.txt`, che hanno ancora 674 e 789. *Correzione:* aggiungerle, con "Rocket piccolo e grande da `riporti-corsia/risultati/rimisura/`".
4. **BASSO - `RISULTATI-LR10.md` r. 199:** la riga cita `registri/RISULTATI.md` r. 107, dove c'è 1.831. Con 1.851 il rimando deve diventare r. 240. *Correzione:* scriverlo nella tabella.
5. **BASSO - r. 164 (5.564 letture sbagliate) è Lf 4, forma scelta,** ma sta fra le "colonne di Lf 2 e dei due gruppi", e la nota manda a `RIMISURA.md`, dove quel numero non c'è. *Correzione:* dire che la prova con il guasto non è stata rifatta.
6. **BASSO - righe che mancano nell'elenco "con una nota sola":** `registri/RISULTATI.md` r. 84-85 (157 e 2.096, dalla riga 81 già in elenco) e r. 112 (0,5% = 1.840/1.831); `RISULTATO.md` r. 246 (2,44×, dalla riga 78 già in elenco). *Correzione:* aggiungerle.
7. **BASSO - `riporti-corsia/RISULTATI.md` è aggiornato solo nel titolo del §4.** In cima dice ancora NON verificato "quanto cambierebbe il VCPL con le catene intere", e il §2 "non lo so per il Rocket". *Correzione:* rimandare a `RIMISURA.md` anche lì.

Pre-Landing Review: 7 rilievi (0 critici). Gate edits: none, nessun controllo tolto o indebolito.
NON PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 6 BASSO
