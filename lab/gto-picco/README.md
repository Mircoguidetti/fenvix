# Prova GTO: picco del gruppo contro somma dei picchi (dati aperti)

> **Aggiornamento 14/12 (verificato):** l'ACM ha tolto il fattore 1,21 dal codice finale [fonte: R5001, righe 588-593 e 2020-2021: "neemt de ACM de voorgestelde correctiefactor ... dan ook niet over"]. Le frasi sotto con "con 1,21" valgono solo come caso storico: il risparmio in bolletta senza coordinamento è 1 − 0,755 = 24,5% (KIT, 20 aziende). Il valore del coordinamento è in `README-coordinamento.md`.

Data: 14/12/2026. Lavoro di Claude. Domanda della scheda `docs/ricerca-idee/temi/U1-olix-scarsita.md` (idea A):
per un gruppo di 10-30 aziende vicine, quanto vale il picco del gruppo rispetto alla somma dei picchi delle
singole aziende? La scheda ipotizza 60% (dopo coordinamento) e dice che serve sotto il 70%
(sotto l'82,6% se c'è il fattore di correzione 1,21).

**Attenzione: qui misuro il rapporto SENZA coordinamento** (ogni azienda consuma come ha consumato davvero).
È il punto di partenza; quanto aggiunge il coordinamento (spostare carichi) non l'ho misurato.

## In breve

- Senza coordinamento, per gruppi da 10 a 30 il rapporto sul **picco annuo** sta tra **0,71 e 0,85** (mediane).
  Il 60% della scheda non c'è mai in modo naturale.
- Il caso più vicino alla scheda (piccole e medie aziende industriali, 15 minuti, stesso anno):
  **0,708 con 20 aziende** (10°-90° percentile 0,674-0,739); tutte le 29 aziende del 2017 insieme: **0,692**.
  Questo è **vicino alla soglia del 70%**, e la tocca.
- Sul **picco mensile** (la voce "kW max", che pesa di più in bolletta) il rapporto è più alto: 0,79-0,89.
- Pesando le due voci come la tariffa Liander usata nella scheda (2,29 e 3,57 €/kW/mese), il rapporto
  "in bolletta" migliore è **0,755** (KIT, 20 aziende): risparmio 24,5% senza correzione, **8,6% con 1,21**.
  Con gli edifici BDG2 (orari) il rapporto in bolletta è 0,86-0,88: con 1,21 il gruppo **pagherebbe di più**.
- Il fattore 1,21 serve, scrivono i gestori, a "compensare il vantaggio della non-contemporaneità casuale"
  [U1033, riga 157-160 del testo]. 1/1,21 = 0,826, e la non-contemporaneità casuale che misuro qui vale
  proprio 0,76-0,88 in bolletta [deduzione: il fattore toglie quasi tutto il vantaggio naturale]. Quindi,
  **se il fattore 1,21 è nel codice finale, il valore dell'idea viene quasi solo dal coordinamento**, non dal
  semplice mettersi in gruppo. Che 1,21 sia nel codice finale: **non verificato** (come nella scheda).

## Dataset

Riga "cosa vendiamo e a chi" (dalla scheda): software per il gruppo di aziende di un parco industriale olandese
con contratto di gruppo (GTO); qui serve solo a scegliere dati di **piccole e medie aziende non residenziali**.

| | KIT 50 aziende (principale) | Building Data Genome 2 (secondo) |
|---|---|---|
| Cosa | 50 piccole e medie aziende industriali in Germania | 1.578 contatori di edifici, 19 siti (soprattutto università) |
| Passo | **15 minuti** (kW medi sul quarto d'ora) | 1 ora (kWh nell'ora = kW medi) |
| Anni | 20 aziende nel 2016, 30 diverse nel 2017 | 2016-2017 (uso il 2017) |
| Fonte | Zenodo 3899018, licenza CC-BY-4.0 (letta dall'API Zenodo), autori KIT (Braeuer e altri) | GitHub buds-lab/building-data-genome-project-2, file in Git LFS |
| Scaricato | `dati/kit50/LoadProfile_20IPs_2016.csv`, `LoadProfile_30IPs_2017.csv` (md5 uguale a quello di Zenodo) | `dati/bdg2_electricity_cleaned.csv` (sha256 uguale al puntatore LFS), `dati/bdg2_metadata.csv` |
| Registrazione | no | no |

**Perché KIT come principale:** è l'unico trovato che sia insieme gratis, senza registrazione, a 15 minuti
(come la fattura del gestore olandese) e fatto di **piccole e medie imprese**, cioè il tipo di azienda di un
parco industriale. **Perché BDG2 come secondo:** tanti edifici nello **stesso sito** (stesso clima, stesso
posto, come un parco), quindi si possono fare gruppi fino a 30 nello stesso luogo.

Scartati: EMSx (70 siti industriali Schneider, 15 min) pesa 6,2 GB, oltre il limite di 2 GB; EWELD (386 aziende
cinesi, 15 min) non ho potuto aprire la pagina (sito bloccato dalla rete di questa sessione); dati dei gestori
olandesi: di solito aggregati per CAP, non per azienda (non verificato in questa sessione); NREL ComStock:
edifici simulati, non misurati.

**Limiti dei dati (importanti):**
- KIT: le aziende **non sono sullo stesso parco** (sparse in Germania, posizione non data). Le 2016 e le 2017
  sono anni diversi: un gruppo vero si può fare solo dentro lo stesso anno (max 20 e 29 aziende).
- KIT: taglie molto diverse. Nel 2016 picchi da 44 kW a 4,7 MW (mediana 457 kW, media 1,2 MW); nel 2017
  picchi da 8 a 168 kW (mediana 28 kW), cioè aziende **molto più piccole** di quelle della scheda (400 kW
  ipotizzati) e in parte probabilmente sotto la soglia "grootverbruik" olandese [deduzione, non verificato].
  Il risultato migliore (0,69-0,71) viene proprio dalle aziende piccole del 2017.
- KIT 2017: la colonna LG 28 è **identica** a LG 27 (controllato riga per riga) → tolta, restano 29 aziende.
  Ultime 100 righe (30-31/12/2017) vuote → tolte. Alcune aziende hanno molti quarti d'ora a zero
  (es. 2017 LG 12: 9.957; LG 17: 7.376): li ho tenuti, li considero chiusure vere (non verificato).
- BDG2: sono soprattutto **campus universitari e uffici** (non fabbriche), con dati **orari**. Tengo solo il 2017,
  edifici non residenziali, con almeno 99% di ore presenti e al massimo 1% di zeri, e solo i 9 siti con almeno 30
  edifici così (793 edifici: Bear 71, Eagle 64, Fox 105, Hog 124, Lamb 80, Panther 70, Rat 205, Robin 40, Wolf 34;
  6 negli USA, 3 in Regno Unito/Irlanda). Buchi (≤1% dell'anno) riempiti con una retta.
- Nessuno dei due è olandese.

## Metodo

Programma: `picco_gruppo.py` (Python, pandas/numpy, seme fisso 20261214). Per ogni N = 5, 10, 20, 30:
**2.000 gruppi casuali**. Ogni gruppo: scelgo a caso un "insieme" (anno KIT o sito BDG2) con **più** di N
utenze, poi N utenze a caso dentro quell'insieme (quindi stesso anno, e per BDG2 stesso sito/clima).
Per KIT N=20 c'è solo il 2017 (il 2016 ha esattamente 20 aziende: un solo gruppo possibile, riportato a parte);
N=30 non esiste in KIT (max 29) → riporto "tutte le 29".

Cosa si conta per ogni gruppo:
- `r_anno` = picco annuo della somma / somma dei picchi annui dei singoli;
- `r_mese` = somma sui 12 mesi del picco mensile della somma / somma sui 12 mesi dei picchi mensili dei singoli;
- `r_bolletta` = (2,29×12×picco annuo + 3,57×somma dei picchi mensili) del gruppo / lo stesso per i singoli,
  cioè il costo delle voci di potenza del gruppo diviso il costo individuale, **senza** fattore 1,21
  (tariffe Liander MS 2026 prese dalla scheda [U1022]; non le ho rilette).
  Risparmio = 1 − r_bolletta; con correzione 1,21: 1 − 1,21×r_bolletta.

Sensibilità (stesso programma): BDG2 senza i 13 edifici con un picco isolato sospetto (picco > 1,5 volte il
99,9° percentile; in KIT nessuna azienda supera questa soglia); KIT "misto 49" (2016 spostato di 2 giorni perché
3/1/2016 e 1/1/2017 sono domeniche: gruppi fino a 30, ma è un parco finto); "pari taglia" (ogni utenza divisa per
il suo picco: come se fossero tutte grandi uguali); KIT ricampionato a 1 ora (per misurare l'effetto della risoluzione).

## Risultati principali (mediana, tra parentesi 10°-90° percentile)

| Dati | N | picco annuo | picco mensile | in bolletta | quota gruppi con annuo < 0,70 | quota gruppi bolletta < 0,826 |
|---|---|---|---|---|---|---|
| KIT 15 min (2016+2017) | 5 | 0,848 (0,735-0,914) | 0,887 (0,808-0,938) | 0,872 (0,778-0,927) | 5% | 27% |
| KIT 15 min (2016+2017) | 10 | 0,807 (0,702-0,863) | 0,854 (0,783-0,898) | 0,836 (0,749-0,883) | 10% | 44% |
| KIT 15 min (solo 2017) | 20 | **0,708** (0,674-0,739) | 0,790 (0,763-0,812) | **0,755** (0,725-0,780) | 36% | 100% |
| KIT 2017, tutte | 29 | **0,692** | 0,782 | 0,744 | – | – |
| KIT 2016, tutte | 20 | 0,798 | 0,850 | 0,829 | – | – |
| BDG2 1 ora, stesso sito | 5 | 0,879 (0,770-0,948) | 0,926 (0,859-0,961) | 0,904 (0,822-0,953) | 3% | 11% |
| BDG2 1 ora, stesso sito | 10 | 0,846 (0,732-0,924) | 0,906 (0,831-0,946) | 0,878 (0,786-0,934) | 5% | 20% |
| BDG2 1 ora, stesso sito | 20 | 0,826 (0,713-0,903) | 0,891 (0,814-0,931) | 0,862 (0,768-0,917) | 7% | 29% |
| BDG2 1 ora, stesso sito | 30 | 0,819 (0,698-0,898) | 0,887 (0,799-0,926) | 0,858 (0,752-0,913) | 11% | 36% |

Medie e tutte le altre righe: `risultati.md` / `risultati.csv`; per anno KIT e per sito BDG2: `risultati_per_pool.csv`.
Dentro KIT i due anni sono molto diversi: N=10 → 2016 (aziende grandi) 0,844, 2017 (aziende piccole) 0,750.
Tra i siti BDG2, N=30: da 0,702 (Panther) a 0,904 (Bear).

Sensibilità (mediane picco annuo, N=10 / 20 / 30):
- BDG2 senza picchi isolati: 0,850 / 0,833 / 0,823 (quasi uguale: i picchi sospetti non cambiano il quadro).
- KIT misto 49 (parco finto): 0,880 / 0,841 / 0,818; tutte le 49: 0,788.
- Pari taglia: KIT 0,721 / 0,664 / –; BDG2 0,796 / 0,778 / 0,764. Quando una o due aziende grandi pesano molto,
  il rapporto sale: il risultato dipende da quanto sono diverse le taglie nel parco vero.
- **KIT a 1 ora invece che 15 minuti:** 0,839 / 0,758 contro 0,807 / 0,708 → con dati orari il rapporto viene
  **più alto di circa 0,03-0,05**.

## Confronto con le soglie della scheda

| Soglia | Cosa dicono i dati (senza coordinamento) |
|---|---|
| 60% (ipotesi della scheda) | Mai raggiunto in modo naturale: il gruppo migliore (KIT 2017, tutte le 29) è a 0,692 sul picco annuo, 0,744 in bolletta. Per arrivare al 60% il coordinamento dovrebbe togliere ancora circa 9-15 punti (dal 0,69-0,75 al 0,60). |
| 70% | **Vicino**: aziende piccole e medie a 15 minuti con 20-29 membri sono a 0,69-0,71 sul picco annuo (36% dei gruppi da 20 sotto 0,70). Ma sul picco mensile (0,79) e in bolletta (0,755) siamo sopra. Edifici BDG2: sopra (0,82-0,85). |
| 82,6% (pareggio con 1,21) | KIT, gruppi da 20: in bolletta 0,755 → **sotto** in tutti i 2.000 gruppi, risparmio 8,6%. KIT da 10: 0,836 → circa pari (−1%). BDG2 da 10-30: 0,86-0,88 → **sopra**, il gruppo pagherebbe il 4-6% in più. |

**Lettura** [deduzione]: il risultato è buono per la parte "aziende piccole e medie, 20-30 membri": il 70% sul picco
annuo si raggiunge già senza fare niente. Per arrivare all'obiettivo della scheda (60%, risparmio 27% con 1,21)
serve il coordinamento: bisogna che il software abbassi il picco del gruppo di circa il 15-20% rispetto a quello
naturale (da 0,755 a 0,60-0,65 in bolletta). Prossima prova possibile, a costo zero, con gli stessi dati KIT:
simulare un tetto di gruppo con spostamento di una quota di carico (es. 5-10% per poche ore, o una batteria
condivisa) e misurare di quanto scende il picco. Non l'ho fatta: serve il tuo "sì".

## Dati orari e quarto d'ora

BDG2 è **orario**. Il gestore olandese fattura sul **quarto d'ora** [U1034, dalla scheda]. Con il quarto d'ora i picchi
dei singoli sono più alti (un'ora "spiana" le punte brevi); anche il picco del gruppo sale, ma meno, perché le punte
brevi di aziende diverse raramente cadono nello stesso quarto d'ora [deduzione]. Su KIT l'ho misurato: passando
da 15 minuti a 1 ora il rapporto sale di 0,03-0,05. Quindi i numeri BDG2 a 15 minuti sarebbero probabilmente
**un po' più bassi** (migliori) di quelli in tabella, di circa la stessa misura [deduzione: misurato su KIT, non su BDG2].

## Secondo calcolo indipendente

1. `verifica.awk` (+ `verifica.sh`): rilegge i file di dati come testo, senza Python, e ricalcola i tre rapporti per
   440 gruppi (i primi 40 di ogni caso, stessi membri, da `campione_gruppi.csv`) più i gruppi "tutte le aziende".
   Differenza massima awk-Python: 5×10⁻⁷ (KIT, dai file originali) e 3×10⁻⁶ (BDG2, dal file pulito
   `dati/bdg2_2017_pulito.csv`). "Tutte le 29" 2017: awk 0,6921 / 0,7820 / 0,7436, uguale a Python. Uscita: `verifica.out`.
   Nota: per BDG2 awk parte dal file già pulito da Python, quindi la **pulizia** BDG2 non è rifatta in modo
   indipendente; per KIT sì (awk legge i CSV originali e toglie da solo LG 28 e le righe vuote).
   (Il primo giro di awk dava differenze fino a 0,07: i file KIT hanno fine riga Windows e l'ultima colonna non
   veniva trovata. Corretto; era un errore dello script awk, non di Python.)
2. `statistiche.sh`: rifà media, mediana, 10° e 90° percentile con `sort` + `awk` su tutti i 44.000 gruppi salvati
   (`dati/gruppi_tutti.csv`): valori uguali alla tabella (`statistiche.out`).
3. Secondo dataset diverso (BDG2) con lo stesso metodo: va nella stessa direzione (nessun 60%, 0,82-0,85 a N=10-30).

Per rifare tutto: `python3 -I picco_gruppo.py && ./verifica.sh && ./statistiche.sh` (circa 4 minuti, 4 CPU).
I file in `dati/` non sono in git (`.gitignore`); si riscaricano dagli indirizzi sopra.

## Cosa non ho verificato

- Che le aziende KIT assomiglino a quelle di un parco olandese (settori, taglie, orari): non lo so.
- Che il gestore olandese conti il picco come lo conto io (kW contratto = picco annuo individuale; kW max = picco
  del mese). Nella realtà il kW contratto individuale può essere **più alto** del picco vero (margine): in quel caso
  il risparmio del gruppo sarebbe più grande. Non verificato.
- Il fattore 1,21 nel codice finale (come nella scheda) e se si applica a entrambe le voci.
- Le tariffe Liander 2026: prese dalla scheda, non rilette.
- La licenza BDG2: non controllata in questa sessione.
- Quanto abbassa il picco il coordinamento: **non misurato** (è la domanda vera della scheda).
- Le aziende in un GTO devono stare sotto lo stesso trasformatore e in categorie di allaccio comparabili [U1033]:
  i miei gruppi casuali non rispettano questo vincolo.
- Gli zeri lunghi di alcune aziende KIT: li ho trattati come chiusure vere.

## File

- `picco_gruppo.py` – calcolo principale; uscita a schermo in `run.log`.
- `risultati.md`, `risultati.csv`, `risultati_per_pool.csv` – risultati.
- `campione_gruppi.csv` – primi 40 gruppi di ogni caso (membri e rapporti), usati da awk.
- `verifica.awk`, `verifica.sh`, `verifica.out` – secondo calcolo.
- `statistiche.sh`, `statistiche.out` – statistiche rifatte senza numpy.
- `dati/` (non in git) – dati scaricati e file rigenerati.
