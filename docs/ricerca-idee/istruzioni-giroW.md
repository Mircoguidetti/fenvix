# Istruzioni per il giro W (14/12/2026): copiare un prodotto che fa milioni, in un angolo che serve male

## Il mandato di Mirco (14/12, 13:20)

"Copia un prodotto che fa milioni e trova un angolo che serve male, con mercato e con willingness to pay."
Esempi suoi: Bumble rispetto a Tinder, Olix rispetto a NVIDIA. Il motivo per essere scelti **non è il prezzo**: è un
modo diverso di fare la stessa cosa per quel cliente. Un concorrente non chiude un'idea; la chiude solo l'assenza di
quel motivo in un mercato con soldi.

## Registro di office-hours (gstack, modalità startup, lavoro autonomo)

Fatto da Claude il 14/12 alle 13:30 UTC; ogni scelta è "deciso da Claude, da rivedere".

- **Prova di realtà:** nessun cliente, nessun utente, nessun pagamento. Contatti con clienti esclusi da Mirko. Quindi
  la sessione è un memo, non un progetto di prodotto; le prove di domanda possono venire solo da fonti pubbliche
  (prezzi, spese, budget, clienti dichiarati, ricavi).
- **Q2 (come risolvono oggi):** è la domanda giusta per ogni angolo: cosa usa oggi quel cliente, quanto paga, e perché
  il prodotto da milioni non gli va bene. Se oggi non fa niente e non paga niente, l'angolo è debole.
- **Q3 (chi esattamente):** un angolo è un tipo preciso di cliente (requisiti, modo di comprare, piattaforma, geografia,
  dimensione), non una categoria. "Le PMI" non è un angolo.
- **Premesse (deciso da Claude, da rivedere):**
  1. "Fa milioni" vuol dire ricavi dimostrati da una fonte (bilancio, dichiarazione dell'azienda o di un giornale
     con numero, prezzo di acquisto pagato da un compratore). I soldi raccolti da investitori **non** bastano da soli.
  2. Un angolo vale solo se la pagina del prodotto stesso mostra che lo serve male (piattaforme supportate, taglia
     minima, prezzi, modo di vendita, requisiti), non perché lo pensiamo noi.
  3. La disponibilità a pagare dell'angolo si prova con soldi già spesi da quei clienti: prezzi pubblici di prodotti
     che comprano già, listini, budget. Niente stime a opinione.
  4. Il motivo per essere scelti è un modo diverso di fare la cosa, non lo sconto.
  5. Lo costruisce solo Claude, una persona come fondatore, niente esperti pagati; vendita: pilot a prezzo fisso poi
     percentuale del risparmio verificato.
- **Alternative (azioni):** A) partire dai prodotti con ricavi provati e cercare l'angolo per ciascuno (scelta);
  B) partire dalle tre idee dell'altro thread e cercare un prodotto da milioni che le copra; C) partire dai clienti
  che pagano già (listini dei fornitori di hosting) e risalire al prodotto. Scelta A, perché è il metodo di Mirco alla
  lettera; B e C entrano come candidate dentro A. Deciso da Claude, da rivedere.

## Regole per i ricercatori

Leggi per intero `istruzioni-ricercatori.md` (come si scaricano e si leggono le pagine: vale tutto, tranne "Cosa
consegnare", sostituita sotto). Prima di cercare guarda `registro.md` e le schede in `temi/` che ti indico: non
rifare lavoro già fatto, riusa le fonti già salvate citando il loro ID (rileggile per intero se le usi per un fatto
chiave). Pagine nuove: ID con il tuo prefisso (es. `W1001-scaleops-ricavi`).

Solo WebSearch per cercare, al massimo 40 ricerche; poi solo indirizzi noti e link dentro le pagine. Niente WebFetch.
Nelle ricerche non mettere il nome del progetto. Non contattare nessuno, non registrarti, non spendere. Niente commit,
niente scritture in `/mnt/project-files`.

## Cosa consegnare

`temi/<nome che ti do>.md`, con in cima: ID letti per intero, totale, bloccate. Poi, per ogni prodotto:

1. **Ricavi dimostrati:** numero, tipo (ricavi dichiarati, ARR, segmento di bilancio, prezzo di acquisto), data, chi
   lo dice, [fonte: ID r.<righe>]. Se ci sono solo soldi raccolti, scrivilo: il prodotto non passa la premessa 1.
2. **Cosa fa e a chi lo vende**, dalle sue pagine.
3. **Angolo servito male:** il tipo preciso di cliente, e la prova dalle pagine del prodotto (requisiti, piattaforme,
   taglia minima, prezzo minimo, solo vendita diretta, lingua o geografia...). Più angoli se ci sono.
4. **Disponibilità a pagare dell'angolo:** prodotti che quei clienti comprano già per lo stesso problema o vicino, con
   prezzi pubblici; spese o budget dichiarati. Ogni numero con fonte. Calcoli in `calcoli/` con il tuo prefisso, in
   Python e rifatti in awk, con le uscite `.out`.
5. **Il motivo per essere scelti (non il prezzo):** il modo diverso di fare la cosa per quell'angolo, e perché il
   prodotto da milioni non lo fa (con prova, non "non ci hanno pensato").
6. **Cosa lo chiude:** il fatto che, se vero, toglie il motivo (es. il prodotto da milioni lo annuncia), con fonte.

Alla fine: "Cosa non ho potuto verificare", poi una classifica delle coppie prodotto + angolo del tuo tema, dalla più
forte, con una riga di motivo ciascuna. Almeno 20 pagine lette per intero. Rispondi alla fine con al massimo 300
parole: le 3 coppie più forti, con le fonti chiave.
