# gstack `plan-eng-review` sul piano ridotto al nucleo, giro 2 (23/12/2026)

**0 critici / 0 alti / 2 medi / 7 bassi. PULITO.** Eseguita da un'altra istanza di Claude, sul commit 11882121. Rapporto accorciato da Claude: i rilievi ci sono tutti.
Ha provato il disegno con un nucleo di prova in Python dietro le firme di §4: sopra `modello_v4.Macchina` e sopra una macchina finta come quella di §6.

| | Rilievo | Prova | Esito |
| --- | --- | --- | --- |
| M1 | la terza domanda di §4 (uscite che non arrivano) non è provata da niente | un nucleo sbagliato passa 400 prove su 400; se la finta non manda un'uscita ne falliscono 335 | corretto, §4, §6, §7 |
| M2 | l'avviso "ingresso che nessun core usa" e i testi d'errore della strada non hanno una via | sta in `lotti`; 82 programmi su 298 hanno il caso | corretto, §4 e §7 |
| B1 | operazioni: larghezze dette, valori no | 4 errori messi apposta: 0 trovati in 300.000 casi uniformi, da 640 a 96.253 con valori di confine | corretto, §7 |
| B2 | un'eccezione Python in una funzione chiamata dal C diventa "tutto bene" | `assert` fallito, il C riceve 0 | corretto, §6 |
| B3 | pezzo modificabile "con un banco" ma provato "nei tre modi" | §3 contro §7 | corretto, §3 |
| B4 | uscite dei cicli fatti con il gruppo ripetuto | §3 | corretto, §3 |
| B5 | la seconda domanda non nomina il ciclo | risposta sempre dalla copia 0: 83 falliti su 400 | corretto, §4 |
| B6 | buco delle costanti più grande del vero | `ops.py` | corretto, §5 |
| B7 | interi oltre 64 bit nel JSON | costante da 100 bit in un indirizzo | corretto, §2 e §6 |

**Trovato giusto (MISURATO sui prototipi):** l'interfaccia basta per la v4 (298 programmi, 4.172 corse nei tre modi, 1.432 depositi, 495 ripristini, 0 differenze) e per una macchina semplice (400 circuiti,
8.000 azioni, 0 differenze); ripristino senza ricaricare; la macchina finta prende copie, posti di fuori, derivati e uscite dimenticati (da 26 a 144 falliti su 400); contenitore e stima. **Non controllato:** macchine
di GitHub (niente rete), tempi della libreria C, JSON di lr10, strada B in esecuzione.
