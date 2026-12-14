# Prova GTO, parte 2: quanto vale il COORDINAMENTO (il nostro software)

Data: 14/12/2026. Lavoro di Claude, su richiesta. Seconda prova gratuita sugli stessi dati della prima (`README.md`).

**Domanda.** Il gruppo che firma il contratto di gruppo (GTO) ha già, senza software, un picco più basso della somma
dei picchi delle singole aziende (prima prova: **0,708** con 20 aziende KIT a 15 minuti). Secondo la revisione
(`docs/ricerca-idee/revisione-U1-U3-giro1.md`, righe 40, 115, 166-167) l'ACM ha tolto il fattore 1,21, quindi
quel vantaggio naturale va al gruppo **senza** di noi. Il nostro valore è solo la riduzione **in più**.
(Che il fattore sia stato tolto lo scrive la revisione, citando R5001; io non ho riletto R5001.)

**Riga "cosa vendiamo e a chi":** software che coordina i carichi (ed eventualmente una batteria) di un gruppo di
aziende di un parco olandese con GTO; si conta solo la riduzione del picco del gruppo sotto il picco naturale.
Ogni altro numero (vantaggio naturale, costo della batteria) non è valore nostro.

## In breve

- **Con il coordinamento il picco scende ancora.** Gruppi da 20: da 0,708 (naturale) a **0,65-0,68** con un
  coordinatore realistico e solo spostamento di carico (10-20%), e fino a **0,57-0,64** se conoscesse il futuro.
  Gruppi da 8: da 0,760 a **0,68-0,72** (realistico) e **0,61-0,68** (conosce il futuro).
- **Soglia 60%:** la raggiunge solo il coordinatore che **conosce il futuro** con il 20% di carico spostabile
  (gruppi da 20: 0,568-0,582, sotto 0,60 nell'85-97% dei gruppi) o con la batteria (0,556-0,601).
  Il coordinatore **realistico** arriva a **0,646** (20% spostabile, 4 ore) e a 0,632 con una batteria da 1 kWh/kW:
  vicino, ma non al 60%. Come arrivarci: sotto, "Confronto con la soglia 60%".
- **Valore** (solo spostamento, versione realistica, 70-123 €/kW/anno): hub da 8 aziende da 200 kW
  **4.500-14.700 €/anno** per il gruppo, **1.100-3.700 €/anno** a noi (25%); hub da 20 aziende da 200 kW
  **9.300-33.500 €/anno**, **2.300-8.400 €/anno** a noi. Con aziende da 400 kW si raddoppia.
  Con le **aziende vere KIT** (molto piccole) i valori sono 5 volte più bassi (tabella sotto).
- La **batteria** abbassa il picco, ma con i costi delle schede (312-500 €/kWh, non riletti) costa **2-8 volte**
  quello che fa risparmiare sulla tariffa (4-8 volte nella versione realistica). Sulla sola tariffa di potenza non si ripaga [deduzione dai numeri sotto].
- Tutti i numeri sono rifatti in un secondo modo indipendente (awk, algoritmi diversi): differenza massima 2×10⁻⁸.

## Dati e gruppi

- KIT 2017: 29 piccole e medie aziende tedesche, 15 minuti, 364 giorni (lettura identica alla prima prova:
  LG 28 tolta perché uguale a LG 27; righe vuote di fine anno tolte). Il 30/12 ha 92 quarti d'ora, il 29/10 100.
- **600 gruppi casuali da 8** e **600 da 20** (seme 20261215). 8 perché l'hub medio olandese ha 7,9 aziende
  (dato della scheda U1 e del compito; non l'ho riverificato). Con 20 su 29 i gruppi si sovrappongono molto:
  non sono indipendenti, quindi la forbice 10°-90° percentile è un po' stretta.
- KIT 2016 (20 altre aziende, più grandi): **solo** per scegliere il parametro q della versione realistica
  (200 gruppi da 8 e 200 da 16), così sul 2017 non tocco nulla dopo aver visto i risultati.

## Metodo (programma `coordinamento.py`)

Il carico del gruppo è la somma delle aziende. Il coordinatore deve abbassare il **picco del gruppo**.

**Leva (a) spostamento [ipotesi]:** in ogni quarto d'ora una quota f = 5%, 10%, 20% del carico di **ogni** azienda si può
spostare di al massimo W = 2 o 4 ore, restando nello stesso giorno (energia di ogni giorno uguale; controllato:
errore massimo 1×10⁻¹³).

**Leva (b) batteria condivisa [ipotesi]:** 0,5 o 1 kWh per kW di tetto (tetto = picco naturale annuo del gruppo),
potenza = energia in 1 ora, rendimento 90%, parte piena, nessuna usura.

**Versione "conosce il futuro" (limite alto, è l'ottimo vero):**
- spostamento: per ogni giorno cerco (bisezione, 32 passi) la soglia più bassa che si può rispettare; la prova di
  fattibilità assegna il carico flessibile in ordine di tempo, prima quello con la scadenza più vicina (ottimo quando
  le finestre sono tutte della stessa lunghezza). Spostamento avanti e indietro (±W); come confronto anche "solo ritardo".
  Il picco annuo è il massimo dei giorni, quello mensile il massimo dei giorni del mese.
- batteria: soglia annua più bassa possibile (bisezione + simulazione: scarica sopra la soglia, ricarica sotto).
  Per la bolletta: soglia minima mese per mese, in sequenza (dà lo stesso picco annuo, controllato).

**Versione "solo il passato" (realistica):** vede il quarto d'ora in corso (misura in tempo reale) ma non il futuro.
Soglia del momento = il più alto tra (picco già raggiunto nel mese dopo il controllo) e (q × picco naturale del
gruppo negli ultimi 28 giorni). Sopra la soglia: ritarda la quota flessibile (scadenza t+W; non ritarda nelle ultime
W ore del giorno, altrimenti a mezzanotte tutto il ritardato cadrebbe in un quarto d'ora) oppure scarica la batteria.
Sotto la soglia: recupera il ritardato (prima il più vecchio) o ricarica, senza superare la soglia.
q (0,60-1,00) è scelto sul 2016 (`coord_taratura_2016.csv`), poi usato sul 2017 senza ritocchi. Il risultato con
tutti i q è in `coord_risultati.csv` (sensibilità): il q migliore "a posteriori" sul 2017 darebbe al massimo
1,4 punti in più.

**Cosa si misura per ogni gruppo:** rapporto = picco del gruppo / somma dei picchi annui delle singole aziende;
punti in meno = rapporto naturale − rapporto coordinato; kW di tetto risparmiati in più = picco naturale − picco
coordinato; bolletta = 2,29×12×picco annuo + 3,57×somma dei picchi mensili (tariffe Liander MS della scheda U1).

## Risultati (mediane su 600 gruppi; tra parentesi 10°-90° percentile del rapporto)

Rapporto naturale (senza software): **0,760** con 8 aziende, **0,708** con 20 (uguale alla prima prova).

| Leva | 8 aziende, conosce il futuro | 8 aziende, solo il passato | 20 aziende, conosce il futuro | 20 aziende, solo il passato |
|---|---|---|---|---|
| spostamento 5%, 2h | 0,722 (−3,8 punti) | 0,724 (−3,6) | 0,674 (−3,5) | 0,684 (−2,8) |
| spostamento 5%, 4h | 0,722 (−3,8) | 0,722 (−3,8) | 0,674 (−3,5) | 0,675 (−3,5) |
| spostamento 10%, 2h | 0,684 (−7,6) (0,62-0,74) | 0,714 (−4,0) (0,64-0,79) | 0,639 (−7,1) (0,61-0,67) | 0,680 (−3,3) (0,64-0,71) |
| spostamento 10%, 4h | 0,684 (−7,6) | 0,691 (−7,0) | 0,639 (−7,1) | 0,665 (−4,6) |
| spostamento 20%, 2h | 0,614 (−14,5) | 0,695 (−6,6) | 0,582 (−13,0) | 0,673 (−3,9) |
| spostamento 20%, 4h | 0,608 (−15,2) (0,55-0,66) | 0,684 (−7,5) (0,62-0,74) | **0,568** (−14,2) (0,54-0,59) | **0,646** (−6,8) (0,61-0,67) |
| batteria 0,5 kWh/kW | 0,620 (−13,0) | 0,690 (−7,3) | 0,601 (−11,0) | 0,668 (−4,0) |
| batteria 1 kWh/kW | 0,571 (−18,0) | 0,654 (−11,0) | **0,556** (−15,5) | 0,632 (−8,0) |

Altre colonne (bolletta, quota di gruppi sotto 0,60, solo ritardo, ogni q): `coord_risultati.csv`, `coord_run.log`.

Cosa si vede:
- Conoscendo il futuro, spostare il 5-10% abbassa il picco **esattamente** del 5-10%: 2 ore bastano, il limite è la
  quota spostabile, non la finestra. Con il 20% la finestra di 2 ore comincia a non bastare (−13 invece di −14,2 punti).
- Il coordinatore realistico prende quasi tutto con il 5% (80-100% del limite), il 50-90% con il 10%, il 30-50%
  con il 20% e il 35-60% con la batteria. La differenza è il valore di una **previsione** migliore (non provata qui).
- In bolletta (voce kW): gruppi da 20, naturale 0,757 della somma individuale; con 20%/4h realistico 0,690.
- Lo stesso calcolo fatto in precedenza con un modello diverso ("batteria virtuale", metodo B di
  `docs/ricerca-idee/calcoli/U1_gto_fee_sim.py`, KIT 2017, 10%) dava 7,5% (8 aziende) e 6,9% (20) di kW liberati;
  qui, conoscendo il futuro con il 10%: 7,6% e 7,1%. Vanno d'accordo.

## Confronto con la soglia 60%

| | 8 aziende | 20 aziende |
|---|---|---|
| Naturale | 0,760 | 0,708 |
| Migliore realistico solo software (20%, 4h) | 0,684 (5,5% dei gruppi sotto 0,60) | 0,646 (4,2%) |
| Migliore realistico con batteria 1 kWh/kW | 0,654 (16%) | 0,632 (17%) |
| Conosce il futuro, 20% 4h | 0,608 (44%) | **0,568 (97%)** |
| Conosce il futuro, batteria 1 kWh/kW | **0,571 (70%)** | **0,556 (99%)** |

**Lettura.** Il risultato realistico con 20 aziende (0,646) è buono: il software toglie ancora 6,8 punti oltre il
vantaggio naturale e porta il gruppo a 4,6 punti dal 60%. Come arrivare a 0,60, con i numeri di questa prova:
(1) una previsione del giorno dopo che recuperi metà della distanza tra realistico (0,646) e futuro noto (0,568)
porterebbe a circa 0,607 [deduzione: interpolazione, non simulata]; (2) servono aziende con almeno il 20% di carico
spostabile per 4 ore: con il 10% anche il futuro noto si ferma a 0,639, quindi sotto il 60% con solo il 10% non si arriva;
(3) una batteria (0,632 realistico, 0,556 con il futuro noto) aiuta ma costa (sotto). Con 8 aziende il 60% è lontano
anche nel caso migliore realistico (0,654-0,684).

## Valore in €/anno (programma `valore_hub.py`, uscita `coord_valore_hub.csv`)

Prezzo del kW risparmiato: 70,32 / 87,72 / 122,76 €/kW/anno (Liander 2026, [V2028] nella scheda V2; non riletto).
Attenzione: 70,32 = 2,29×12 + 3,57×12, cioè vale se il kW si toglie sia dal contratto sia dal picco di **ogni** mese.
Per questo calcolo anche la "bolletta" vera (kW annui × 27,48 + kW tolti mese per mese × 3,57): è vicina al
calcolo semplice a 70 €/kW (da −19% a +14%). Taglie: aziende vere KIT (somma dei picchi mediana 314 kW per 8, 792 kW
per 20), e hub ipotetici con aziende da 200 kW (hub medio delle fonti nella scheda U1) o 400 kW (ipotesi U1).

**Solo software (spostamento), versione realistica — è il numero da usare:**

| Hub | kW in più risparmiati | Gruppo, €/anno (70 → 123 €/kW) | In bolletta | A noi 25% |
|---|---|---|---|---|
| 8 aziende KIT vere (314 kW) | 12-24 | 880-2.900 | 920-1.460 | 220-720 |
| 8 × 200 kW | 64-120 | 4.500-14.700 | 4.700-7.400 | **1.100-3.700** |
| 8 × 400 kW | 127-240 | 8.900-29.500 | 9.400-14.900 | 2.200-7.400 |
| 20 aziende KIT vere (792 kW) | 26-54 | 1.800-6.600 | 2.000-3.400 | 460-1.700 |
| 20 × 200 kW | 132-273 | 9.300-33.500 | 10.100-17.400 | **2.300-8.400** |
| 20 × 400 kW | 265-545 | 18.600-67.000 | 20.200-34.800 | 4.700-16.700 |

(Forbice = spostamento 10% 2h … 20% 4h. Con il 5%: 4.100-4.300 €/anno per 8 × 200 kW e 7.900-10.000 per
20 × 200 kW, a 70 €/kW. Valori arrotondati da
`coord_valore_hub.csv`; le righe "400 kW" sono il doppio delle "200 kW".)

**Limite alto (conosce il futuro), solo software:** 8 × 200 kW: 8.500-17.100 €/anno a 70 €/kW (fino a 29.800 a
123), a noi 2.100-7.500; 20 × 200 kW: 20.000-39.900 (fino a 69.700), a noi 4.900-17.400.

**Batteria (non è software), 20 × 200 kW:** risparmio realistico 11.300-24.500 €/anno (0,5-1 kWh/kW), con il
futuro noto 31.000-43.700; costo della batteria (1.400-2.800 kWh × 312-500 €/kWh × 12,5% l'anno, dati della scheda U1
non riletti) **55.000-178.000 €/anno**. Il conto non torna sulla sola tariffa di potenza.

## Secondo calcolo indipendente

1. `verifica_coord.awk` + `verifica_coord.sh` → `verifica_coord.out`: awk rilegge il CSV KIT originale (senza
   Python) per 8 gruppi (4 da 8, 4 da 20, da `coord_campione.csv`) e ricalcola:
   - spostamento con il futuro noto con un **algoritmo diverso**: condizione di Hall sugli intervalli (per ogni
     intervallo del giorno, il carico flessibile che deve finire lì dentro non supera lo spazio libero sotto la soglia);
   - batteria con il futuro noto con un **algoritmo diverso**: energia minima necessaria calcolata all'indietro;
   - versione realistica riscritta da zero (stesse regole).
   Differenza massima con Python su picco annuo e picchi mensili: **2,2×10⁻⁸** (relativa).
2. `verifica_valore.sh` → `verifica_valore.out`: rifà con awk + sort le mediane della frazione risparmiata e dei
   €/kW in bolletta per tutti i 44 casi; uguali a Python (piccole differenze alla quarta cifra perché
   `coord_valore_hub.csv` arrotonda i kW a 0,1).
3. Accordo con il metodo B precedente (modello diverso), vedi sopra.

Per rifare tutto: `python3 -I coordinamento.py > coord_run.log` (circa 8 minuti, 4 CPU),
`python3 -I valore_hub.py > valore_hub.out`, `./verifica_coord.sh > verifica_coord.out` (circa 4 minuti),
`./verifica_valore.sh > verifica_valore.out`. Servono i dati in `dati/kit50/` (vedi `README.md`).

## Limiti

- **Le aziende KIT non sono un parco olandese**: sono in Germania, sparse, e quelle del 2017 sono molto piccole
  (picco mediano 28 kW). Il passaggio a 200-400 kW per azienda è un'ipotesi: suppone che aziende più grandi abbiano
  lo stesso rapporto e la stessa quota spostabile. Nella prima prova le aziende grandi (2016) avevano un rapporto
  naturale più alto (0,80 contro 0,71): se fosse così anche dopo il coordinamento, il valore in € cambierebbe.
- **Quanto carico è davvero spostabile non è noto [ipotesi]**: 5-20% in ogni quarto d'ora, uguale per tutte le aziende.
  Nella realtà la parte spostabile è legata a macchine precise (frigo, compressori, ricariche) e non è sempre
  disponibile proprio nel momento del picco. La scheda U1 cita fonti indirette con 5,2-7,1% [U5020]; non riletto.
- Il coordinatore realistico suppone una **misura in tempo reale** e un comando automatico su ogni azienda.
  Nessun costo di produzione per lo spostamento, nessun vincolo di processo.
- **La batteria costa e non è software**: rendimento 90%, potenza 1 ora, nessuna usura; i costi sono delle schede.
- Un solo anno (2017). Il valore del limite alto non si raggiunge senza una previsione perfetta.
- I gruppi casuali non rispettano il vincolo "stesso trasformatore" del GTO.
- Nel GTO il contratto di gruppo lo fissa il gestore dai profili storici (revisione, R5001): la parte "contratto"
  del risparmio arriva solo se il contratto si abbassa davvero; la parte "picco del mese" arriva in bolletta da sola
  [deduzione]. La revisione segnala anche che l'ACM può intervenire su vantaggi "sproporzionati" (rischio regolatorio).

## Cosa non ho verificato

- Che l'ACM abbia tolto il fattore 1,21 (lo dice la revisione con R5001; non l'ho riletto).
- Le tariffe Liander (2,29 e 3,57 €/kW/mese; 70,32-122,76 €/kW/anno) e il costo delle batterie: prese dalle schede.
- Che l'hub medio olandese abbia 7,9 aziende da circa 200 kW (dalla scheda U1).
- Quanta parte del carico di una PMI olandese si può spostare di 2-4 ore: è l'ipotesi chiave, non misurata.
- Che un coordinatore con previsione del giorno dopo stia a metà tra realistico e futuro noto (solo una stima).
- Che un gruppo paghi il 25% del risparmio da coordinamento (nessun cliente sentito).
- Il q scelto sul 2016 (aziende grandi) potrebbe non essere il migliore per un parco vero; sul 2017 il q migliore
  a posteriori darebbe 0-1,4 punti in più.

## File

- `coordinamento.py` – simulazione (taratura su 2016, risultati 2017); uscita `coord_run.log`.
- `coord_risultati.csv` – riassunto per caso (anche ogni q); `coord_gruppi.csv` – ogni gruppo;
  `coord_taratura_2016.csv` – scelta di q; `coord_campione.csv` – gruppi del controllo awk.
- `valore_hub.py`, `valore_hub.out`, `coord_valore_hub.csv` – valori in €.
- `verifica_coord.awk`, `verifica_coord.sh`, `verifica_coord.out`; `verifica_valore.sh`, `verifica_valore.out` – controlli.
