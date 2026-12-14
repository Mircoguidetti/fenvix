# Istruzioni per il giro X (14/12/2026): prodotti da copiare nei mercati emergenti e nelle scarsità del 2027

## Il mandato

Mirco (14/12, 13:20): "copia un prodotto che fa milioni e trova un angolo che serve male con mercato e con willingness
to pay". Il coordinatore ha assegnato a questo giro l'area: mercati emergenti e scarsità del 2027 **fuori** dalla RAM e
dagli strumenti per sviluppatori: energia e potenza per data center, GPU e calcolo, acqua, materiali, manodopera
qualificata, sicurezza informatica, compliance per l'AI, logistica, salute, finanza.

Già chiusi (non rifarli): RAM in tutte le varianti; aiuti energetici alle micro imprese; rimborsi dei dazi USA; agenti
vocali. Già guardati nei giri precedenti (vedi `registro.md`, riusa e non rifare): CRA e kernel, F-gas, CBAM acciaio,
batterie in Italia, freddo industriale, recupero fatture SdI, kW interrompibili dei colocation, "più GPU negli stessi
kW" (Hammerhead), CPU, SSD/NAND, dischi, acqua, tecnici, IPv4 (giro 13, scheda `temi/R3-candidati-sfuggiti-4.md`).

## Registro di office-hours (gstack, modalità startup, lavoro autonomo)

Fatto da Claude il 14/12 alle 14:05 UTC; ogni scelta è "deciso da Claude, da rivedere".

- **Prova di realtà:** nessun cliente, nessun utente, nessun pagamento. Contatti con clienti esclusi. È un memo di
  ricerca, le prove vengono solo da fonti pubbliche, scaricate intere e salvate.
- **Q2 (come risolvono oggi):** per ogni angolo: cosa usa oggi quel cliente, quanto paga, perché il prodotto da
  milioni non gli va bene.
- **Q3 (chi esattamente):** un angolo è un tipo preciso di cliente, non una categoria.
- **Premesse (deciso da Claude, da rivedere):**
  1. **Primo filtro, prima di tutto il resto:** "cosa servirebbe a un'altra azienda per copiarlo, e in quanto tempo?".
     Se basta codice e qualche settimana (anche con Claude), il candidato si scarta. La difesa deve essere dati, rete
     di clienti o fornitori, integrazioni con accesso controllato, contratti, regole (licenze, certificazioni,
     accreditamenti) o fisica, **provata con fonti**. Il giro W ha insegnato che la difesa di Blacksmith (scala e
     hardware) arriva dopo aver vinto: va cercato un angolo dove la difesa c'è **dal primo giorno** o si accumula
     subito (es. dati che solo chi serve quel cliente raccoglie, un accreditamento che richiede mesi, un'integrazione
     con un sistema chiuso che dà accesso solo a partner).
  2. **Il filtro vale anche contro di noi:** se la difesa richiede capitale, hardware, licenze bancarie o mediche che un
     fondatore solo con budget minimo non può avere, va scritto: passa il filtro ma non è fattibile per noi.
  3. "Fa milioni" = ricavi dimostrati (bilancio, dichiarazione dell'azienda o di un giornale con numero, prezzo di
     acquisto). I soldi raccolti da soli non bastano.
  4. L'angolo servito male si prova dalle pagine del prodotto stesso (paesi, lingue, settori, taglie, requisiti).
  5. La disponibilità a pagare si prova con soldi già spesi da quei clienti (listini, budget, multe evitate).
  6. Il motivo per essere scelti è un modo diverso per quel cliente, non lo sconto. Un concorrente non chiude l'idea.
- **Alternative (azioni):**
  - A) partire dalle scarsità e cercare i prodotti nati 2023-2026 con ricavi provati, poi il filtro (scelta: è il
    mandato alla lettera);
  - B) partire dai prodotti con difesa regolatoria nota (accreditamenti, liste di fornitori approvati) e risalire alle
    scarsità;
  - C) partire dall'Italia/UE (regole nuove 2026-2027 che creano obblighi) e cercare chi fa già milioni con la stessa
    regola negli USA.
  Scelta A con B e C come lenti dentro A: ogni ricercatore cerca anche le difese regolatorie e la versione UE/italiana.
  Deciso da Claude, da rivedere.

## Temi e prefissi

| Prefisso | Tema |
|---|---|
| X1 | energia e potenza per data center e rete (interconnessione, permessi, energia in sito, raffreddamento, acqua dei DC) |
| X2 | GPU e calcolo (mercati della capacità, finanziamento e assicurazione delle GPU, utilizzo, rivendita), materiali critici |
| X3 | sicurezza informatica e compliance per l'AI (AI Act, governance AI, NIS2/DORA solo se nati 2023-2026, identità degli agenti) |
| X4 | manodopera qualificata, logistica, salute, finanza (prodotti AI-nativi 2023-2026 con ricavi, dove la scarsità è di persone) |

## Regole per i ricercatori

Leggi per intero `istruzioni-ricercatori.md` (come si scaricano e si leggono le pagine: vale tutto tranne "Cosa
consegnare", sostituita sotto). Prima di cercare guarda `registro.md`: non rifare lavoro già fatto, riusa le fonti già
salvate citando il loro ID. Pagine nuove: ID con il tuo prefisso (es. `X1001-...`).

Solo WebSearch per cercare, al massimo 40 ricerche; poi solo indirizzi noti e link dentro le pagine. Niente WebFetch.
Nelle ricerche non mettere il nome del progetto né dati personali. Non contattare nessuno, non registrarti, non spendere.
Niente commit, niente scritture in `/mnt/project-files`.

## Cosa consegnare

`temi/<prefisso>-<nome>.md`, in cima: ID letti per intero, totale, bloccate. Poi, per ogni prodotto (almeno 5 prodotti
guardati, anche quelli scartati), **in quest'ordine, fermandosi al primo passo che fallisce**:

1. **Filtro 1 (difesa):** cosa servirebbe a un'altra azienda per copiarlo e in quanto tempo [stima, dichiarata come tale];
   quale difesa non-codice ha (dati, rete, integrazioni, contratti, regole, fisica), con fonte e righe. Se è solo
   codice: "scartato al filtro 1" e passa al prossimo. Scrivi anche se la difesa è raggiungibile da un fondatore solo
   con budget minimo, e in quanto tempo.
2. **Ricavi dimostrati:** numero, tipo, data, chi lo dice [fonte: ID r.<righe>].
3. **Angolo servito male:** tipo preciso di cliente, prova dalle pagine del prodotto.
4. **Disponibilità a pagare dell'angolo:** con fonti; calcoli in `calcoli/` col tuo prefisso, Python e rifatti in awk,
   con le uscite `.out`.
5. **Motivo per essere scelti (non il prezzo)** e **cosa lo chiude**, con fonte.

Alla fine: "Cosa non ho potuto verificare" e la classifica delle coppie che passano il filtro 1, dalla più forte.
Almeno 20 pagine lette per intero. Rispondi con al massimo 300 parole: le coppie che passano il filtro 1 (o nessuna),
con le fonti chiave.
