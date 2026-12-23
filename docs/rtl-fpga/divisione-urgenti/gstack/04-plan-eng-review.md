# Revisione tecnica del piano e dei programmi, giro 4 (23/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 0 medi, 3 bassi. I rilievi del giro 3 sono corretti davvero. Il metodo nuovo (piano B) fa quello che dice il piano e i suoi conti sono giusti: li ho rifatti con un programma scritto a parte.

- **Skill:** gstack `plan-eng-review`: perimetro, architettura, qualità, prove, prestazioni. Non eseguiti: script di avvio, telemetria, domande, ricerca web, registro. La sezione lunga è stata letta tutta nella versione modello
  (`review-sections.md.tmpl`) e, nel testo completo, solo nelle parti su prove dei rilievi, righe di realtà e prove. Revisore esterno: lo lancia un altro.
- **Oggetto:** `PIANO.md` e `sposta.cpp`, `sposta_urgenti.py`, `scambio_x.py`, `catena.sh`, `metti_div.py` (impronte in fondo). Correzioni proposte, non applicate.

## Cosa ho verificato / cosa NON ho verificato
- **Verificato:** i cinque programmi letti riga per riga; sul Rocket vero, dal grafo `/tmp/u/grafo.pkl`, urgenti, operazioni, parole, arrivi e costo di oggi, c2, pe, pf, pg, ph rifatti in un secondo modo; `scambio_x.py` su oggi, cieca e nuova; `metti_div.py` sulla FPGA 1 di a0; `catena.sh` con un python finto.
- **NON verificato:** il periodo della nuova e della cieca (compilazioni ancora in corso alle 00:33); `rtl_quota.py`, `controlla.py`, `limite.py` su queste cartelle; se l'idea guadagna. Delle cieche c'è solo il seme 2: i semi 1 e 3 del §3.5 mancano ancora.

## Rilievi BASSI

### B1. La divisione nuova supera il 3 % di squilibrio, e il piano non lo dice (confidenza 9/10)
Il §3.5 vuole "stesso grafo, stessi vincoli" e il §9 dice "3 % controllato". `sposta_urgenti.py` non controlla il 3 %: ha un altro limite, `limite=221000` operazioni con le copie (r. 52), usato come costo in `sposta.cpp` r. 51.
**Prova** (peso della FPGA più carica diviso la media, coi pesi di KaHyPar): oggi 1,0300; c2 1,0300; **pe e ph 1,0366; pf 1,0352; pg 1,0350**.
**Perché solo BASSO:** con le copie, cioè il lavoro vero, la nuova sta a 221.000 al più contro 220.407 di oggi e 220.419 della cieca (+0,3 %). Non le dà un vantaggio, e il periodo si misura comunque.
**Correzione:** nel §3.2 scrivere il limite vero (221.000 operazioni con le copie, al posto del 3 % sui pesi) e far stampare lo squilibrio a `sposta_urgenti.py`.

### B2. Non è scritto con quali numeri sono nate le divisioni nuove, e il piano è rimasto indietro (confidenza 9/10)
I registri `p?.log` non dicono seme, K, T, C, mosse, temperature, né la partenza.
**Prova:** con i valori di difetto (K 4, r. 52) il costo rifatto torna per pe (2.097.691) e pf (2.052.633). Per pg (2.316.628) e ph (2.413.567) torna solo con **K 8**, che non è scritto da nessuna parte. Il seme non si può ricavare.
Tre frasi del piano non corrispondono a ciò che è stato fatto:
- §3.5 "3 semi per parte" per la nuova: sono 8 corse con impostazioni diverse;
- §3.2 "Partenze: oggi e la migliore cieca": pg parte da pf e ph parte da pe (le righe `partenza` coincidono);
- §7 "si spostano solo gruppi dalla FPGA 3": il programma sposta da tutte.

**Perché solo BASSO:** la scelta fra le 8 usa il conto svelto, non il periodo, quindi non sceglie il risultato dopo averlo visto. La divisione è salvata e si può ricompilare.
**Correzione:** stampare `vars(x)` all'inizio di `sposta_urgenti.py` e salvarlo nel `.pkl`; mettere nel piano la riga di comando della divisione scelta; allineare §3.2, §3.5 e §7.

### B3. `catena.sh`, rilanciata, salta la compilazione anche se era finita male (confidenza 9/10)
R. 6: `[ -s "$D/fpga7.pkl" ] || … prepara_corta.py`. Ma `prepara_corta.py` scrive `fpga7.pkl` prima dell'ultimo controllo (`assert … 'parole in arrivo diverse da quelle mandate'`, dopo `pool.map`).
**Prova:** cartella con un `fpga7.pkl` di 7 byte e un python finto che annota le chiamate: 0 chiamate a `prepara_corta.py`, si passa subito a `ridividi.py`.
**Perché solo BASSO:** la prima volta la catena si ferma e lo dice; il rischio è solo rilanciarla senza guardare.
**Correzione:** r. 6, `grep -qs '^istruzioni per FPGA' "$D/prepara.txt" ||`: quella riga esce solo dopo il controllo.

## Le sezioni della skill
- **Perimetro:** accettato. Cinque programmi piccoli; compilatore, KaHyPar, calendario, `otto.py` e RTL si riusano da fuori. **Fuori perimetro:** il passo dentro il compilatore, AWS, altri chip (§6).
- **Architettura:** `grafo.pkl` → `sposta_urgenti.py` → `catena.sh` (`prepara_corta.py` → `ridividi.py` × 3 → `metti_div.py`) → `insieme.py` con X di `scambio_x.py` → `controlla.py`, `limite.py`, `rtl_quota.py`. I pezzi si attaccano; gli ultimi quattro restano da provare qui.
- **Qualità:** B2. **Prove:** il conto a ogni mossa di `sposta.cpp` non ha una prova sua, ma le righe `dopo` lo rifanno in Python e qui torna anche il costo.
- **Prestazioni:** 140-168 s per corsa di `sposta_urgenti.py`, circa 6 s per seme e 711 MB per `metti_div.py`. **Guasti silenziosi:** solo B3, al secondo lancio. **Lavoro in parallelo:** no.
- **Decisioni in sospeso:** nessuna.

## Punti

**Confermati**
- `sposta.cpp`: a fine corsa il costo tenuto a mano è uguale a quello rifatto da zero, all'unità, in tutte e quattro le corse (pe, pf, pg, ph). La formula nel commento è quella del codice.
- Urgenti, operazioni, parole e arrivi di oggi, c2, pe, pf, pg, ph: uguali ai registri su tutte le FPGA. Più carica: 65.323 oggi, 48.002 cieca, **38.673 nuova (pg)**. ph non ha trovato niente meglio di pe (0 vertici spostati).
- Nessun vertice spezzato e nessuno dei 140 gruppi di contatori diviso, in tutte e sei le divisioni.
- La causa del §3.2: sulla FPGA 3 ci sono 2.048 contatori; il loro blocco ha 16.556 operazioni solo sue e la risposta PLIC/CLINT 18.837.
- `metti_div.py`: seme 1, FPGA 1 di a0 dà 3.601, come `quota-scambio/risultati/periodo-a0.txt`; il seme 3 dà 3.664 sia da solo sia dopo gli altri due, quindi un seme non sporca il seguente.
- `catena.sh`: ordine degli argomenti di `ridividi.py` giusto (FPGA, 0,03, seme); si ferma se un passo fallisce.

**Corretti** (giro 3)
- gstack M1 ed esterno MEDIO (matrice per `otto.py`): `prepara_corta.py` stampa 1. `scambio_x.py` dà per oggi X 2.666 / 1.700 e RTL 2.032 / 982, i numeri di `quota-scambio`; per la cieca 2.675 / 1.706; per la nuova 2.653 / 1.704.
- gstack B1 ed esterno BASSO 4 (quale cieca su a0): scritto nel §4, quella col periodo più corto.
- Esterno BASSO 2 ("vale solo in parte"): ora chiede i limiti del core v4 e la mediana dei semi.
- Esterno BASSO 3 (soglia del piano B): scritta, 65.323; ed è scattata davvero (`/tmp/u/n1.log`: 72.737 al primo giro).

**Aperti:** B1, B2, B3.

Impronte (md5):
`PIANO.md` 3825aa45…, `sposta.cpp` 9eb14522…, `sposta_urgenti.py` 4c0c6873…, `scambio_x.py` a13d4ef2…, `catena.sh` 59db0c07…, `metti_div.py` ff82f431…, `prepara_corta.py` 52db6993….
