# Revisione gstack `review` dei risultati, giro 2 (23/12/2026)

**Esito: NON PULITO.** 0 critici / 0 alti / **1 medio** / 5 bassi. I numeri del documento e l'esito della regola ("non vale") sono giusti. Il medio è in `tutto.sh`: se manca Verilator nel PATH non si ferma, e la tabella torna quella sbagliata del giro 1.

Modo: full review con `--all-specialists`, specialisti fatti uno dopo l'altro da un solo revisore, senza agenti, senza telemetria e senza i comandi `gstack-*` della skill. Nessuna correzione applicata. Il revisore esterno è a parte. Script in `/tmp/rg6`.
Sotto, R = `docs/rtl-fpga/divisione-urgenti/RISULTATI.md`.

## Rilievo MEDIO
**M1. `tutto.sh` nasconde una prova RTL fallita e scrive 4.360 al posto di 4.441.** (`tutto.sh` r. 27; aperto dalla correzione di M3 del giro 1)
- Codice: `prova_rtl(){ ... rtl_quota.py ... > "$1/$2-rtl.txt" || true; }`. Il `|| true` serve per l'uscita 1 di "NON TORNA", ma copre ogni errore. `confronto.py`, se nel file non c'è la riga `RTL:`, usa in silenzio il numero del calendario.
- Succede seguendo R §5: né R, né `LEGGIMI.md`, né `tutto.sh` dicono di caricare `ambiente.sh` (Verilator). `quota-scambio/tutto.sh` lo dice in testa.
- Prova (`/tmp/rg6/passo.sh`: la r. 27 su `rc-a0/s2-X2717`, senza `ambiente.sh` e con la cartella del banco vuota, come su una macchina nuova): `RuntimeError: verilator non c'è`, poi "tutto.sh prosegue, uscita 0". Il file ha solo la prima riga.
  Con quel file `confronto.py` dà a0 lento "4463 / **4360** / 4445, migliore **4360**, −6,2 %" e in media −4,0 %. In R: 4.441, −4,5 %, −3,5 %.
- Qui i risultati salvati sono giusti: le 24 prove della divisione nuova hanno tutte la riga `RTL:`.
- Correzione: in testa `source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"`; al posto di `|| true`, `|| grep -q '^RTL:' "$1/$2-rtl.txt"`. In `confronto.py`, fermarsi se un file `-rtl.txt` c'è ma non ha la riga `RTL:`.

## Rilievi BASSI
- **B1. La testa di `tutto.sh` non elenca tutto quello che non rifà** (R §5 e LEGGIMI dicono che lo fa). Mancano le 13 prove RTL delle divisioni di confronto (r. 27 e ciclo: solo `rc-*`) e `conto.awk`. In più, il comando scritto in testa a `conto.awk` prende solo `{oggi,rc,c2}` e dà 18 righe; `conto.txt` ne ha 22.
  La tabella non cambia, perché quelle 13 sono uguali al calendario. Correzione: aggiungerle all'elenco, e `c1,c3` nel comando.
- **B2. "La nuova è anche più stabile" (R §1) vale in 4 casi su 6.** Differenza fra i tre semi, oggi → nuova: lento 80 → 22, 321 → 158, **31 → 135**; veloce **114 → 244**, 546 → 118, 291 → 118. Correzione: "più stabile in 4 casi su 6".
- **B3. X non alzato, e non detto.** Il piano §3.6 dice: se il periodo dell'RTL è più lungo di P, "X era troppo corto e si alza". In a0, seme 2, lento, succede (4.441 contro 4.360, scambio 2.858 contro 2.717), ma X è rimasto 2.717 e R usa il numero dell'RTL. Il numero è vero; manca il cambio nel §4 di R. Correzione: una riga nel §4.
- **B4. "1,3 % in meno" (R §4) è 1,4 %:** 1 − 4.601/4.664 = 1,351 %. Correzione: 1,4 %.
- **B5. `prove.py` r. 5 dice che confronta anche le uscite del chip, ma non lo fa.** `prova34` conta solo `W.stato` e `W.memorie`; `grep uscit` trova la riga 5 e un commento. R non lo afferma (dice "registri e memorie"), e l'uscita era stata controllata nel giro 1. Correzione: togliere "e uscite", o aggiungere il controllo.

## Specialisti
| Specialista | Esito |
| --- | --- |
| prove (testing) | B5 |
| affidabilità, errori nascosti | M1 |
| manutenzione, semplicità | B1 |
| prestazioni | niente |
| sicurezza, contratto API, migrazione dati, stati | non si applicano: programmi di misura |
| trasversale (piano e testo contro risultati) | B2, B3, B4 |

## Punti
**Confermati (rifatti qui):**
- `confronto.txt` e `conto.txt` rifatti: uguali. Con un programma mio (`tab.py`): 88 controlli, 0 errori, 0 lotti in ritardo, 2 fuori limite (oggi a2 seme 2, 331 su 256); 37 prove RTL (24 + 13), un solo caso diverso dal calendario; fra le 13 ci sono tutti e 6 i migliori di oggi;
- medie dei 9, percentuali, migliori di 4, casi peggiori (235, 1.120, 250, 3.331) e "4 casi su 6": uguali a R;
- **regola del §4:** contro oggi −3,5 / −0,8 / −2,4 % (media −2,2) e −5,7 / +2,1 / −1,1 % (media −1,6); contro la cieca, lento, −3,2 / −6,9 / −1,6 %. I primi tre esiti cadono: **"non vale"**;
- `prove.py` rifatto: uguale a `prove.txt`. `controlla.py` rifatto su 2 calendari (uno fuori limite): uguale. `limite.py` rifatto su a2 seme 2: 4.209;
- X e trasporti RTL rifatti con `scambio_x.py`: 2.717 / 2.047 e 1.746 / 991. Parole in arrivo: al più 2.787. 15 corse di ricerca.

**Corretti dal giro 1:**
- gstack: M1 (esito scritto), M2 (limiti 4.257 / 4.280 / 4.209, solo per queste divisioni), B1, B2; M3 per l'ordine dei passi; B3 quasi tutto (resta B1 di qui);
- esterno: tutti e 7 (calendari fuori limite scartati, chi rende di più, esito della regola, limite, migliore di 4, 3,5 % a parità di tentativi, veloce).

**Aperti:** M1, B1, B2, B3, B4, B5. **Non rifatti qui, per il tempo:** divisioni, compilazioni, le prove RTL buone, gli altri 86 calendari, gli altri limiti, `tutto.sh` da capo.
