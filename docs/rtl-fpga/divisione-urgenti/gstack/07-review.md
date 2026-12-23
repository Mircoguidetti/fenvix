# Revisione gstack `review` dei risultati, giro 3 (23/12/2026)

**Esito: PULITO.** 0 critici / 0 alti / 0 medi / **1 basso**. I numeri del documento tornano, l'esito della regola è "non vale", i rilievi del giro 2 sono corretti.

Modo: full review con `--all-specialists`, specialisti fatti uno dopo l'altro da un solo revisore, senza agenti, senza telemetria e senza i comandi `gstack-*` della skill. Nessuna correzione applicata. Il revisore esterno è a parte. Script e uscite in `/tmp/rg7`.
Limite: per il tempo (7 minuti) le liste degli specialisti, dei casi limite e dei controlli generali della skill sono state lette solo in parte; `full-workflow.md` e `plan-completion.md` no.
Per la skill un controllo che lascia passare un errore sarebbe CRITICO; qui il voto segue la scala del compito: nessun numero cambia, quindi BASSO.

## Rilievo BASSO
**B1. `tutto.sh` r. 28: un calendario con errori nei tempi passa, se è anche fuori dai limiti.**
- Codice: `controlla.py ... || grep -q "NON STA" ...`. `controlla.py` esce con 1 sia per gli errori sia per i limiti; basta la scritta "NON STA" per proseguire.
- Prova: 50 letture di rete della FPGA 3 spostate apposta al ciclo 0, poi la r. 28 vera. Su `rc-a0/s2-X2717` (nei limiti): "6 ERRORI", si ferma, uscita 1: giusto. Su `oggi-a2/s2-X2666` (già fuori limite): errori nella FPGA 3, 23 lotti in ritardo,
  "26 ERRORI", ma **prosegue, uscita 0**. `confronto.py` gli mette l'asterisco e lo conta nella media come se fosse solo fuori limite.
- I risultati salvati non cambiano: negli 88 file ci sono 704 "errori 0" (8 FPGA ciascuno) e sempre "in ritardo 0".
- Correzione: `|| { grep -q "NON STA" F && ! grep -q "errori {" F && grep -q "in ritardo 0," F; }` (F = il file di controllo). Provata: ferma il guasto, lascia passare i due calendari veri fuori limite.

## Specialisti
| Specialista | Esito |
| --- | --- |
| prove (testing) | niente: `prove.py` rifatto, uguale a `prove.txt` |
| affidabilità, errori nascosti | B1 |
| manutenzione, semplicità | niente |
| prestazioni | niente |
| sicurezza, contratto API, migrazione dati, stati | non si applicano: programmi di misura |
| trasversale (piano e testo contro risultati) | niente |

## Punti
**Confermati (rifatti qui):**
- `confronto.txt` e `conto.txt` (22 righe) rifatti: uguali. Medie, percentuali, "contro ieri", "chi rende", differenze fra i semi, migliori di 4: ricontati da `confronto.txt`, uguali al testo;
- **regola del §4:** contro oggi −3,5 / −0,8 / −2,4 % e −5,7 / +2,1 / −1,1 %; contro la cieca −3,2 / −6,9 / −1,6 % e −1,7 / +1,1 / −7,5 %. I primi tre esiti cadono: "non vale";
- 88 controlli, 2 fuori limite; 24 + 13 prove RTL, una sola diversa dal calendario; casi peggiori 235 / 1.120 / 250 / 3.331 e 49 lotti; X 2.717 e 1.746; limiti 4.257 / 4.280 / 4.209; 15 corse di ricerca;
- **`tutto.sh`, la riga RTL vera** su `rc-a0/s2-X2717`: 4.441,0, "NON TORNA", prosegue: giusto;
- **`tutto.sh` intero** su una cartella di prova, coi passi lunghi (`controlla.py`, `rtl_quota.py`, `limite.py`, `metti_div.py`) sostituiti da finti che ridanno le uscite salvate: 88 controlli, 24 RTL, 6 limiti chiamati; tabella e prove uguali a quelle salvate.

**Corretti dal giro 2:**
- gstack M1: senza `ambiente.sh` si ferma subito; con una prova RTL senza la riga `RTL:` si ferma alla prima, uscita 1; `confronto.py` su un file così dice "la prova RTL non è finita";
- gstack B1 (elenco in testa e comando di `conto.awk`), B2 ("4 casi su 6"), B3 (X non alzato, §4), B4 (1,4 %), B5 ("e uscite" tolto);
- esterno 1 (regola intera e numeri del veloce, §3) e 2 (X = 2.800 dà 4.501, §4).

**Aperti:** B1.

**Non rifatti qui, per il tempo:** divisioni, compilazioni, `limite.py`, le altre 36 prove RTL, i controlli buoni degli 88 calendari, X = 2.800.
