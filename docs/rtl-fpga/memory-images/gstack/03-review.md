# Revisione del codice (24 e 25/12/2026)

## Cosa ha verificato / cosa NON ha verificato
**Verificato:** le sette modifiche di `lab/rtl-fpga/memory-images/patches/`, i circuiti, le prove, i contratti e `RISULTATI.md`, con esperimenti dei revisori (non solo lettura). Le correzioni di ogni giro sono state rilette nel giro dopo.
**NON verificato:** il core RTL e una FPGA vera (fuori dall'incarico); i file di altri thread cambiati dopo il commit c63cefc3.

Skill gstack: `review` completa (1.114.1.0, con `--all-specialists`). In quella versione gli specialisti sono un solo lettore trasversale (`specialists/cross-cutting.md`). Codex non è installato: il revisore esterno è ogni volta un'istanza nuova di Claude che riceve solo i file e la domanda.

| Giro | Chi | Critici | Alti | Medi | Bassi | Esito |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | lettore trasversale + esterno | 0 | 1 | 2 | 2 | corretti |
| 2 | esterno | 0 | 2 | 0 | 1 | corretti |
| 3 | lettore trasversale + esterno | 0 | 1 | 2 | 2 | corretti |
| 4 | esterno | 0 | 0 | 1 | 1 | **pulito**; corretti lo stesso |
| 5 | esterno, sulle correzioni del giro 4 | 0 | 0 | 0 | 1 | **pulito** |
| 6 | esterno, su `RISULTATI.md` | 0 | 1 | 0 | 2 | corretti |
| 7 | lettore trasversale + esterno, sulle aggiunte | 0 | 1 | 1 | 3 | corretti |
| 8 | esterno, sulle correzioni del giro 7 | 0 | 0 | 0 | 2 | **pulito**; corretti lo stesso |

## Che cosa è stato trovato
**Giro 1**
- ALTO: il banco RTL della fase 3 non partiva più (`veloce.py` leggeva `self.memorie`).
- MEDIO: una prova della corsia passava `None` al posto del chip.
- MEDIO: un'immagine nuova lasciava il contenuto di prima in una seconda memoria con lo stesso file, diventata registri, senza dirlo.
- BASSO: gli avvisi andavano persi se nessuno li chiedeva; `sources.txt` della corsia va rifatto dopo l'innesto (scritto nel README).

**Giro 2**
- ALTO: lo stesso file in due memorie, e una non si può cambiare: l'altra restava `loadable` e l'avviso poteva perdersi. Adesso sono `fixed` tutte e due.
- ALTO: con le sole modifiche 1-3 o 1-4 la corsia non leggeva più i suoi programmi. Corretto, e **metodo cambiato**: `prefixes.py` prova ogni tappa dell'innesto.
- BASSO: `same.py` contava i rifiuti della corsia come programmi uguali. Nello stesso giro: i motivi attesi di `faults.py` sono diventati precisi.

**Giro 3**
- ALTO: lo stesso file con due nomi (un collegamento) contava come due file.
- MEDIO: `opentitan/survey.py` si fermava dopo la modifica 7.
- MEDIO: la libreria dell'host non avvisava quando due memorie partono dallo stesso file.
- BASSO: alcune prove uscivano con 0 anche con errori; `same.py` accettava qualunque risultato per un circuito con `$readmem`.

**Giro 4**
- MEDIO: `load_image` si fermava con un errore grezzo se l'indirizzo di una lettura anticipata è un pezzo (`pacchi`) di un'altra. Una fermata, non un valore sbagliato; oggi nessun compilatore scrive quel caso.
- BASSO: la nota su un file corto letto da un collegamento nominava due file.

**Giro 5**
- BASSO, **non corretto e scritto qui**: `derived.values` scorre tutti i pezzi per ogni lettura anticipata: 2.000 letture con 20.000 pezzi costano 1,7 secondi. I valori sono giusti e oggi nessun compilatore scrive `pacchi`. Chi li userà può raggruppare i pezzi per registro una volta sola.

**Giro 6** (rilettura di `RISULTATI.md`)
- ALTO: la tabella diceva che erano stati lanciati i programmi di guasti di ogni cartella, e non era vero.
- BASSO: "69 programmi di prova" sono 60 programmi, alcuni lanciati in più modi; i guasti dell'host non si potevano rifare dal repository. Adesso c'è `host_faults.py`.

Per il primo rilievo i programmi di guasti dei padroni sono stati lanciati davvero sulle righe cambiate. Nessun valore sbagliato, ma in quattro cartelle c'erano righe nuove che le prove di quella cartella non guardavano:
- `runtime-host`: un'immagine data da dentro una corsa; prova aggiunta;
- `corsia-v4`: la versione 105 letta da chi non conosce le immagini; prova aggiunta;
- `lane-compiler`: contenuto delle memorie e corsa veloce; due prove aggiunte;
- `compilatore-v4`: contenuto delle memorie in memoria, su disco e nei pezzi; prova `first_contents` aggiunta. Tolte tre righe che non cambiavano niente. L'elenco `mutants.txt` ha i testi nuovi, se no il suo controllo si fermava dopo l'innesto.


**Giro 7** (sulle prove aggiunte). Nei programmi nessun errore: 184 circuiti a caso con contenuto uguali all'interprete, 150 senza contenuto uguali a prima, 25 rotture su 25 viste dalle prove nuove.
- ALTO: la prova d'apertura falliva. Tre file di prove adesso usano le immagini, ma `paths.txt` diceva ancora che non le usano. Era già il controllo a dirlo; ora le tre prove fanno parte di quella d'apertura.
- MEDIO: nelle tabelle di revisione mancava il giro 6.
- BASSO: tre numeri di `RISULTATI.md` detti male (49 test e non 47; i circuiti che arrivano al programma compilato sono 218 su 273; dei 104 guasti dell'host 75 sono sulle righe cambiate).

**Giro 8** (sulle correzioni). Le tre prove aggiunte a quella d'apertura falliscono quando si rompe quello che guardano: 8 rotture su 8.
- BASSO: `RISULTATI.md` non diceva su quale ramo la modifica 7 non entra, e mancava `check.py`.
- BASSO: due commenti rimasti di prima in `paths.txt` e `opening.py`.

Dopo il giro 8 sono cambiati solo quei testi.
