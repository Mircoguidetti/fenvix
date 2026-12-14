# Istruzioni per il giro Z (14/12/2026): prodotti da copiare negli strumenti per agenti AI

## Il mandato di Mirco (14/12, 13:20 e 13:51)

"Copia un prodotto che fa milioni e trova un angolo che serve male, con mercato e con willingness to pay." Area di
questo giro: strumenti per chi costruisce e fa girare agenti AI e coding agent (valutazione, osservabilità, sicurezza,
sandbox, dati, integrazioni, review del codice, test, costi dei token). Già fatto, da non rifare: Blacksmith e runner
CI (giro W, memo `docs/memos/copia-prodotto-angolo-14-12.md`); risparmio RAM per agenti; esecuzione speculativa dei
tool; piattaforma costi Kubernetes "alla Bumble".

## Ordine obbligatorio (regola di Mirco, approvata il 14/12 alle 13:47)

1. **Primo filtro, prima di tutto il resto:** cosa servirebbe a un'altra azienda per copiarlo, e in quanto tempo? Se
   basta "codice e qualche settimana" (anche con Claude), si scarta. La difesa deve essere dati, rete, integrazioni
   mantenute, contratti, regole (licenze, certificazioni, qualifiche) o fisica, **provata con fonti**. Attenzione
   (lezione del giro W): una difesa che arriva solo dopo aver vinto il mercato (scala) non conta per noi; conta una
   difesa che l'angolo dà fin dall'inizio.
2. Ricavi del prodotto originale dimostrati da fonti (ARR, ricavi, clienti paganti, prezzo di acquisto), non solo
   soldi raccolti.
3. Angolo servito male: un cliente preciso, con prove dalle pagine del prodotto (piattaforme, lingue, paesi, requisiti,
   taglia minima, modo di vendita).
4. Disponibilità a pagare provata (prezzi pubblici di cose che quei clienti comprano già, budget, spese).
5. Il motivo per essere scelti non è il prezzo: è un modo diverso per quel cliente (Bumble rispetto a Tinder). Un
   concorrente non chiude un'idea.

## Registro di office-hours (gstack, modalità startup, lavoro autonomo)

Fatto da Claude il 14/12 alle 14:00 UTC; ogni scelta è "deciso da Claude, da rivedere".

- **Prova di realtà:** nessun cliente, nessun utente, nessun pagamento; contatti con clienti esclusi. Il risultato è un
  memo con fonti, non un prodotto.
- **Premesse:**
  1. "Fa milioni" = ricavi dimostrati da una fonte; i soldi raccolti da soli non bastano.
  2. Nel software per sviluppatori di agenti quasi tutto si copia con codice: la maggior parte dei candidati cadrà al
     filtro 1. Si cercano apposta i casi dove la difesa è dati, integrazioni con contratti di partner, regole
     (qualifiche, certificazioni, licenze) o rete, presenti fin dal primo giorno nell'angolo.
  3. L'angolo si prova con le pagine del prodotto da copiare, non con la nostra opinione.
  4. Lo costruisce solo Claude, un fondatore, niente esperti pagati; vendita: pilot a prezzo fisso, poi percentuale
     del risparmio o del valore verificato.
- **Alternative di metodo:** A) partire dai prodotti con ricavi provati nell'area e applicare subito il filtro 1
  (scelta: è l'ordine di Mirco); B) partire dalle difese non-codice (regole, dati, integrazioni) e cercare il prodotto
  da milioni che ci sta sopra; C) partire dai clienti che pagano già. Scelta A con B dentro: ogni ricercatore, per i
  prodotti che cadono al filtro 1, cerca se esiste un angolo dove la difesa non-codice c'è. Deciso da Claude, da
  rivedere.
- **Temi (4 ricercatori in parallelo):**
  - `Z1-integrazioni-agenti`: connettori, identità e accesso per agenti (es. Composio, Merge, Arcade, Pipedream,
    Nango, Paragon, Zapier MCP) e angoli dove servono contratti o licenze (gestionali e fatturazione europei e
    italiani, open banking PSD2, sanità).
  - `Z2-dati-agenti`: dati per agenti e per addestrarli (ricerca web e scraping: Exa, Tavily, Firecrawl, Browserbase,
    Bright Data, Parallel; ambienti RL e dati di valutazione: Mercor, Surge, Scale, Turing, Handshake; tracce).
  - `Z3-sicurezza-regole-agenti`: sicurezza, governance e conformità degli agenti (Lakera, Protect AI, Prompt
    Security, Noma, Zenity, Credo AI, Vanta per l'AI; AI Act, ISO 42001, qualifiche nazionali come ACN in Italia,
    BSI C5, SecNumCloud).
  - `Z4-strumenti-sviluppo-agenti`: valutazione e osservabilità (Braintrust, Arize, LangSmith, Langfuse, Galileo),
    review del codice (CodeRabbit, Greptile, Graphite, Qodo), gateway e costi dei token (OpenRouter, Portkey,
    LiteLLM, Helicone), sandbox (E2B, Daytona, Modal, Runloop), test (QA Wolf, Momentic).
  Gli elenchi di nomi sono punti di partenza, non limiti.

## Regole per i ricercatori

Leggi per intero `istruzioni-ricercatori.md` (come si scaricano e si leggono le pagine: vale tutto, tranne "Cosa
consegnare", sostituita sotto) e il memo `docs/memos/copia-prodotto-angolo-14-12.md` (il metodo e la lezione del giro
W). Prima di cercare guarda `registro.md` e le schede in `temi/` che riguardano il tuo tema (per esempio E, G2, G3,
H1, H3, I4): non rifare lavoro già fatto, riusa le fonti già salvate citando il loro ID (rileggile per intero se le
usi per un fatto chiave). Pagine nuove: ID con il tuo prefisso (es. `Z1001-composio-ricavi`).

Solo WebSearch per cercare, al massimo 40 ricerche; poi solo indirizzi noti e link dentro le pagine. Niente WebFetch.
Nelle ricerche non mettere il nome del progetto. Non contattare nessuno, non registrarti, non spendere. Niente commit,
niente scritture in `/mnt/project-files`.

## Cosa consegnare

`temi/<nome del tema>.md`, con in cima: ID letti per intero, totale, bloccate. Poi, per ogni prodotto, nell'ordine:

1. **Filtro 1:** cosa serve per copiarlo e in quanto tempo [stima, con il ragionamento]; difesa non-codice, con
   [fonte: ID r.<righe>]. Se cade, una riga e si passa oltre, ma prima si cerca un angolo dove una difesa non-codice
   c'è fin dall'inizio.
2. **Ricavi dimostrati:** numero, tipo, data, chi lo dice, [fonte: ID r.<righe>].
3. **Angolo servito male**, con la prova dalle pagine del prodotto.
4. **Disponibilità a pagare dell'angolo**, con prezzi e spese da fonti. Ogni calcolo in `calcoli/` con il tuo prefisso,
   in Python e rifatto in awk, con le uscite `.out`.
5. **Il motivo per essere scelti (non il prezzo)**, e perché il prodotto da milioni non lo fa (con prova).
6. **Cosa lo chiude**, con fonte.

Alla fine: "Cosa non ho potuto verificare", poi una classifica delle coppie che passano il filtro 1, dalla più forte,
con una riga di motivo ciascuna (anche "nessuna", con il motivo). Almeno 20 pagine lette per intero. Rispondi alla
fine con al massimo 300 parole: le coppie che passano il filtro 1, con le fonti chiave.
