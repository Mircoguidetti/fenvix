# Istruzioni per il giro Z, secondo passaggio (14/12/2026, 14:20 UTC): nuovo filtro di Mirko

## Perché un secondo passaggio

Mirco ha corretto il filtro (messaggi del 14/12, 14:06-14:16 UTC). Il vecchio filtro "se la versione base si copia
in poche settimane, si scarta" è sbagliato: Mirco vuole un prodotto che richiede mesi o anni per essere quello vero,
e la versione base non conta. Il primo passaggio (memo `docs/memos/strumenti-agenti-copia-14-12.md`, schede
`temi/Z1-*` ... `Z4-*`) ha scartato quasi tutto con il vecchio filtro: va rifatto.

## Il nuovo filtro (approvato da Mirko, 14/12)

Un candidato passa se:
1. **Il mercato paga:** ricavi dimostrati (ARR o ricavi dichiarati dall'azienda o da un bilancio, clienti paganti,
   prezzo di acquisto pagato). Le stime di terzi si dicono come tali.
2. **Il prodotto vero richiede mesi o anni.** La versione base non conta. Prove: quanto ci hanno messo i leader ad
   arrivare al prodotto che i clienti pagano (date di lancio, versioni, numero di ingegneri, incidenti, integrazioni,
   certificazioni), e cosa manca ai cloni open source rispetto al prodotto pagato.
3. **Il cliente non se lo fa in casa**, anche perché mantenerlo è pesante: la manutenzione stessa è una difesa. Prove:
   aziende che l'avevano fatto in casa e sono passate a un prodotto (o il contrario), costi dichiarati di
   manutenzione, ore di persone, incidenti.
4. **C'è un angolo servito male**, con un modo diverso che non sia il prezzo (Bumble rispetto a Tinder). **Verificare
   sempre chi c'è davvero dentro l'angolo, con numeri**: nomi dei concorrenti nell'angolo, clienti, ricavi o raccolte,
   da quando ci sono, cosa fanno e cosa non fanno, dalle loro pagine.

In più: un concorrente non chiude un'idea; la chiude solo l'assenza di un motivo per essere scelti in un mercato con
soldi. Ogni proposta va accompagnata da "le domande che mi sono fatto da solo" (Mirco: "ti fai 100 domande da solo e
poi mi rispondi"): chi c'è già, chi paga e quanto, cosa costa mantenerlo, perché il leader non serve l'angolo, cosa
lo chiuderebbe.

## Registro gstack office-hours (aggiornamento, lavoro autonomo)

Fatto da Claude il 14/12 alle 14:20 UTC; ogni scelta è "deciso da Claude, da rivedere".
- Premessa cambiata: la difesa non deve esistere dal primo giorno; basta che il prodotto vero richieda mesi o anni e
  che mantenerlo sia pesante per il cliente.
- Temi (4 ricercatori in parallelo), scelti tra le famiglie che il primo passaggio aveva fatto cadere solo per il
  vecchio filtro e che hanno ricavi provati:
  - `Z6-sandbox-agenti`: sandbox ed esecuzione per agenti (E2B, Daytona, Modal, Runloop, Blaxel, Northflank...).
    Già nelle fonti: G2022 (Daytona circa 100 M$ di run rate secondo la fonte). Escluso: risparmio RAM.
  - `Z7-gateway-agenti`: gateway dei modelli e costi dei token (OpenRouter, LiteLLM con ARR oltre 25 M$ [E046],
    Portkey, Helicone, Kong AI, Cloudflare AI Gateway...).
  - `Z8-review-codice-ai`: review del codice con AI e test per il codice scritto dagli agenti (CodeRabbit, Greptile,
    Graphite, Qodo, Sourcery...), con attenzione a chi usa GitLab self-managed, Bitbucket, Azure DevOps, Gerrit e a
    chi non può mandare il codice fuori (banche, difesa, PA): chi c'è davvero dentro questi angoli, con numeri.
  - `Z9-osservabilita-sicurezza-agenti`: valutazione, osservabilità e sicurezza degli agenti (Braintrust, Arize,
    LangSmith, Langfuse, Galileo; Lakera, Protect AI, Prompt Security, Zenity, Noma), più le coppie lasciate aperte dal
    revisore del primo passaggio: SecNumCloud (Z3026, Z3027, Z3050, Z3051), spesa AgID per progetti IA (Z3052), ACN.

## Regole per i ricercatori

Leggi per intero `istruzioni-ricercatori.md` (come si scaricano e si leggono le pagine: vale tutto, tranne "Cosa
consegnare", sostituita sotto) e questo file. Prima di cercare leggi la scheda del primo passaggio che riguarda il tuo
tema (`temi/Z1-*` ... `Z4-*`) e riusa le fonti già salvate citando il loro ID (rileggile per intero se le usi per un
fatto chiave). Guarda anche `registro.md` e le schede G2, G3, E, H1. Pagine nuove: ID con il tuo prefisso (es.
`Z6001-e2b-ricavi`).

Solo WebSearch per cercare, al massimo 40 ricerche; poi solo indirizzi noti e link dentro le pagine. Niente WebFetch.
Nelle ricerche non mettere il nome del progetto. Non contattare nessuno, non registrarti, non spendere. Niente commit,
niente scritture in `/mnt/project-files`.

## Cosa consegnare

`temi/<nome del tema>.md`, con in cima: ID letti per intero, totale, bloccate. Poi, per ogni prodotto da copiare e
ogni angolo, i punti 1-4 del nuovo filtro, ognuno con [fonte: ID r.<righe>] o [deduzione] o [stima]; poi "le domande
che mi sono fatto da solo", con le risposte. Ogni calcolo in `calcoli/` con il tuo prefisso, in Python e rifatto in
awk, con le uscite `.out`.

Alla fine: "Cosa non ho potuto verificare", poi una classifica delle coppie "prodotto + angolo" che passano il nuovo
filtro, dalla più forte, con una riga di motivo ciascuna (anche "nessuna", con il motivo). Almeno 20 pagine lette per
intero. Rispondi alla fine con al massimo 300 parole: le coppie che passano, con le fonti chiave e chi c'è già
nell'angolo.
