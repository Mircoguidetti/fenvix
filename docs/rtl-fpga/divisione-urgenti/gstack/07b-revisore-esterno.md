# Revisore esterno, giro 3 sui risultati (23/12/2026)

**Esito: PULITO.** Critici 0, alti 0, medi 0, bassi 2. La risposta ("scende poco, circa il 4 % in media; con la regola scritta prima non vale; resta nei limiti del core v4") è sostenuta dai dati.

## Che cosa ho rifatto
| Controllo | Esito |
| --- | --- |
| `confronto.py` e `conto.awk` sui file salvati | uguali a `confronto.txt` e `conto.txt` |
| Percentuali di §1 e §3 e regola del piano (§4), rifatte a mano da `confronto.txt` | tornano; l'esito in ordine è "non vale" |
| Uscite salvate delle 37 prove RTL (24 nuove, 13 di confronto) | 36 uguali al calendario, una no: 4.441 contro 4.360, come scritto |
| RTL rifatta su quel caso (a0, seme 2, lento) | 4.441 cicli, scambio più lungo 2.858: uguale |
| `controlla.py` rifatto su un calendario (nuova, a2, seme 2, lento) | uguale al file salvato, OK |
| Gli 88 file di controllo, letti | 86 OK; i 2 fuori sono di oggi, a2, seme 2 (331 registri di rete su 256) |
| Caso peggiore dei 24 nuovi | 235 / 1.120 / 250 / 3.331 / 49: come scritto |
| `scambio_x.py` | 2.717 e 1.746, trasporto RTL 2.047 e 991 in tutte e tre |
| Urgenti della seconda strada (`pg-a0`), contati di nuovo | 42.475: uguale |
| `prove.py` | le quattro prove stampano gli stessi numeri |

**`tutto.sh`:** non rifatto da capo (6 ore). Provato il giro dei comandi in una cartella a parte, con compilazioni, divisioni e calendari già pronti, e con `controlla.py`, `rtl_quota.py`, `limite.py` e `metti_div.py` sostituiti da chi rilegge le uscite salvate: arriva in fondo e ridà la stessa tabella.
**Non rifatto:** le compilazioni, le ricerche della divisione, gli altri 87 controlli e le altre 36 prove RTL.

## Rilievi
1. **BASSO, §2, il limite.** "Nessun calendario può stare sotto 4.257 / 4.280 / 4.209" è detto valido solo per queste divisioni, ma vale anche solo per X = 2.717, che è STIMATO. Prova: in `limite-s2.txt` di a0 il limite passa da 4.257 a 3.286 quando X passa da 2.717 a 1.746: 971 cicli in tutti e due, cioè un ciclo per ciclo. Sull'RTL lo scambio più lungo misurato va da 2.455 a 2.866 cicli nei 12 casi lenti.
   Correzione: "con queste divisioni e con X = 2.717 (STIMATO); ogni ciclo di scambio in meno abbassa il limite di circa un ciclo".
2. **BASSO, §4, la prova con X = 2.800 (4.501).** Il numero non è in nessun file di `lab/rtl-fpga/divisione-urgenti/`: chi legge non lo può rifare dal documento. Prova: `grep` di "4501" e "4.501" fuori da `gstack/` trova solo `RISULTATI.md`. Non l'ho rifatto.
   Correzione: salvare l'uscita in `risultati/rc-a0/`, oppure scrivere il comando e "uscita non salvata".
