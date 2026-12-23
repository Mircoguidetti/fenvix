# Revisione gstack `review` dei risultati, giro 1 (23/12/2026)

**Esito: NON PULITO.** 0 critici / 0 alti / **3 medi** / 3 bassi. I periodi e i calendari sono giusti. Sono sbagliate tre cose attorno ai numeri: l'esito della regola, il limite "al più il 4 %", e `tutto.sh`, che non ridà la tabella.

Modo: full review con `--all-specialists`, specialisti fatti uno dopo l'altro da un solo revisore, senza agenti e senza telemetria. Nessuna correzione applicata. Il revisore esterno è a parte (`05b`, non letto). Script in `/tmp/rg5`.
Sotto, R = `docs/rtl-fpga/divisione-urgenti/RISULTATI.md`.

## Rilievi MEDI
**M1. La regola del piano dà "Non vale", e R non lo scrive.** (R §3 e decisione 2)
- Prova: con la misura della regola (seme scelto per FPGA) `tab.py` dà contro oggi −3,5 / −0,8 / −2,4 % (media −2,2) col lento e −5,7 / +2,1 / −1,1 % (media −1,6) col veloce. Cadono "vale" e "vale in parte". La nuova batte anche la cieca in media,
  quindi non è "basta cambiare seme". Resta il quarto esito del piano §4: "**Non vale** altrimenti. Ci si ferma e il rimedio si toglie dalla lista".
- R dice solo "né vale né vale in parte" e tiene la divisione "pronta, si mette solo se il trasporto è vicino a quello lento". `grep -i "non vale"` su R: zero righe. Così la regola scritta prima viene cambiata dopo, senza dirlo.
- Correzione: scrivere "esito della regola: **Non vale**, il rimedio esce dalla lista" in cima e nel §3. Se si vuole tenere la divisione in riserva, scriverlo come eccezione alla regola, col motivo (mediana −4,9 % col lento), da far decidere a Mirco.

**M2. "Resta al più il 4 %" non è provato, e il limite vale solo per il seme 1.** (R r. 7, §2 ultima riga, decisione 3)
- Prova: `limite.py` rifatto (`lim.py`, stesse funzioni, 2 processi, X = 2.717). I tre numeri di R tornano solo col **seme 1**, che R e `limite.txt` non nominano:

| Divisione | a0 | a1 | a2 |
| --- | --- | --- | --- |
| nuova, seme 1 (i numeri di R) | 4.255 | 4.280 | 4.249 |
| nuova, seme del periodo migliore | 4.257 (seme 2) | 4.280 (seme 1) | **4.209** (seme 2) |
| oggi, X = 2.666 | **4.173** (seme 1) | **4.174** (seme 1) | **4.153** (seme 2) |

- Quindi: in a2 si può scendere sotto 4.249 già con la divisione nuova, e restano 5,2 % (4.440 contro 4.209), non 4. In a0 i semi scelti per FPGA danno 4.243.
- Il limite di una divisione non dice niente delle altre: quella di oggi ha un limite più basso (4.153-4.174; anche con X = 2.717 fa 4.204-4.225). "Non cercare altre divisioni, resta al più il 4 %" e "per scendere sotto 4.250 servono altre due cose" non seguono dai dati.
- Correzione: scrivere 4.257 / 4.280 / 4.209, col seme; "con queste divisioni restano 4,1 / 3,5 / 5,2 %"; la decisione 3 diventa una scelta (15 corse fatte, guadagno sotto la soglia), non un limite dimostrato. Mettere il seme in `limite.txt`.

**M3. `tutto.sh` non ridà la tabella: la fa prima delle prove RTL.** (`tutto.sh` r. 25 `confronto.py`, r. 29 `rtl_quota.py`)
- Prova: `confronto.py` usa il numero dell'RTL solo se il file c'è. Rifatto nell'ordine di `tutto.sh`, cioè senza i file `-rtl.txt`: a0 lento "semi 4463 / **4360** / 4445, migliore **4360**, −6,2 %", media dei migliori −3,9 %.
  Nel documento: 4.441, −4,5 %, media −3,3 %. È proprio il caso in cui R dice "vale il numero dell'RTL".
- Correzione: spostare la riga 25 in fondo, dopo il ciclo dell'RTL.

## Rilievi BASSI
- **B1. Veloce: "cambia segno" non si vede nelle tabelle, e manca una riga chiesta dal piano.** Il segno cambia solo col seme scelto per FPGA (a1 +2,1 %), numero che R non riporta; nelle due tabelle di R la nuova è sempre sotto oggi (medie dei semi −2,8 / −7,4 / −0,7 %).
  Il piano §4 chiede di scrivere quando la differenza fra i semi supera il guadagno mediano. Succede in 4 casi su 6: lento a1 (321 contro 251), veloce a0 (244 contro 75), a1 (546 contro 261), a2 (291 contro 1). R non lo scrive.
  Correzione: aggiungere il +2,1 % e questa riga.
- **B2. Decisione 1: i guadagni non sono di "3 semi e si tiene il più corto".** Coi soli tre semi: lento 0 / 4,7 / 0,6 % (non 0,9 in a0), veloce 0 / **11,8** / 6,7 % (non 13,9 in a1). I numeri di R vogliono anche il quarto periodo, quello coi semi scelti per FPGA
  (4.650 e 3.999). Correzione: scrivere "3 semi più la scelta per FPGA: quattro periodi, si tiene il più corto".
- **B3. "`tutto.sh` rifà ogni cosa in fila" (LEGGIMI r. 17) non è vero.** `grep` su `tutto.sh`, `catena.sh` e `periodi.sh`: mancano `limite.py`, `prove.py`, `--uguale-a`, `conto.awk`; mancano anche `pg-a0` (4.792 e 3.951 del §2), le due divisioni di controllo dei pesi e l'RTL di oggi.
  Il 4.651 di `scegli_semi.py` (§4) non ha un file in `risultati/`. Correzione: aggiungere i passi, o elencare nel LEGGIMI cosa resta fuori e il comando.

## Specialisti
| Specialista | Esito |
| --- | --- |
| prove (testing) | M3, B3 |
| manutenzione, semplicità | B3; nient'altro di provato |
| prestazioni | niente; "circa 2 minuti in più per FPGA" torna con i secondi scritti da `ridividi.py` |
| affidabilità, stati | M3 (ordine dei passi) |
| sicurezza, contratto API, migrazione dati | non si applicano: programmi di misura, nessun ingresso da fuori |
| trasversale (piano contro risultati) | M1, M2, B1, B2 |

## Punti
**Confermati (rifatti qui):**
- tabella, medie e percentuali di R §1, dai soli file di testo con un programma mio: uguali; `conto.awk` uguale a `conto.txt`; 88 calendari e 15 corse di ricerca tornano;
- calendario a2, seme 2, lento, riletto con un programma mio (`cal.py`): P 4.440, X 2.717, 20.607 parole, 385 lotti, 0 errori, 0 in ritardo, margine minimo 0, tutto nei limiti. I nodi vengono da `rete.py`, il resto è rifatto;
- il caso che non torna, rifatto sull'RTL (a0, seme 2, lento): 4.441 invece di 4.360, uguale a R;
- stesso circuito in a0 **e a1**: 76.073 registri (nome, parole, valore iniziale), 945 memorie, 1 uscita, ognuno una volta; ogni parola letta è mandata;
- casi peggiori dei 24: 235, 1.120, 250, 3.331 parole, 49 lotti; X 2.717 e 1.746, trasporti RTL 2.047 e 991; core v4 `5ce5786d`, compilatore `924dc4a9`.

**Corretti:** nessuno, questo è solo un rapporto.

**Aperti:** M1, M2, M3, B1, B2, B3. **Non rifatti qui, per il tempo:** la ricerca della divisione e le compilazioni, gli altri 23 calendari e le altre 23 prove RTL, il circuito in a2, il limite della nuova con gli altri semi in a1.
