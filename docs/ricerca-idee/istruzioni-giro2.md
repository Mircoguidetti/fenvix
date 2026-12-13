# Istruzioni per il giro 2 (13/12/2026 sera): Fenvix contro ScaleOps

Leggi prima, per intero, `/home/user/fenvix/docs/ricerca-idee/istruzioni-ricercatori.md` (come si scaricano e si
leggono le pagine: vale tutto, tranne la sezione "Cosa consegnare", sostituita da quella sotto).

## La domanda di Mirco (13/12, 20:07)

Fenvix va avanti. Prodotto oggi: `fenvixd`, programma su ogni server che libera la RAM delle sandbox degli agenti AI
mentre aspettano (il modello o l'utente). ScaleOps (Series C da 130 M$, valutata circa 800 M$) vende dal 17-26/11/2026
la stessa cosa su Kubernetes: impara quando un agente è fermo, manda in swap la sua memoria, abbassa la memoria
riservata del pod, la riporta in RAM al risveglio.

Mirco vuole: **cosa facciamo di diverso e di meglio nello STESSO mercato dove ci sono i soldi** (gli agenti, gli
stessi clienti che pagano ScaleOps), non in una nicchia più piccola. Regola: se diciamo "ScaleOps non fa X" o "non va
in Y", dobbiamo anche rispondere con prove al **perché non lo fa**. Se non lo fa perché lì non ci sono soldi, l'idea è
scartata. "Stile Olix": stesso mercato validato, metodo diverso e più furbo (Olix fa chip per l'inferenza senza HBM,
contro Nvidia).

Domande da investitore a cui il lavoro finale deve rispondere: perché un'azienda dovrebbe comprare noi invece del
concorrente; cosa facciamo in più; perché siamo più forti; cosa va ancora testato per dimostrare che funziona; perché
un'azienda non se lo rifà in casa con Claude e un po' di open source.

## Cosa c'è già nel repo (leggilo per non rifare il lavoro, ma NON fidarti delle citazioni)

`/home/user/fenvix/docs/memos/`: `scaleops-agenti.md`, `scaleops-cosa-fa-in-piu.md`, `concorrenti-microvm.md`,
`clienti-con-nomi.md`, `agenti-modo-diverso.md`, `rischio-ai-rifare-software.md`, `v1-difesa-tempi.md`,
`agenti-revisione-ceo-13-12.md`, `agenti-mercato.md`. **Attenzione:** quei memo hanno letto le pagine con uno strumento
che riassume. Ogni fatto che usi va riletto sulla pagina scaricata intera con `prendi.py`. Se la pagina intera dice
una cosa diversa dal memo, scrivilo in evidenza ("il memo X diceva Y, la pagina dice Z").

## Cosa consegnare

Un file `/home/user/fenvix/docs/ricerca-idee/temi/<nome che ti do>.md` con:
- In cima: ID delle pagine lette per intero, totale, pagine bloccate (e dove hai trovato lo stesso fatto).
- I fatti, ognuno con [fonte: ID] e la frase della pagina tra virgolette, in inglese com'è sulla pagina.
- Le deduzioni segnate [deduzione].
- Una sezione "Correzioni ai memo esistenti" (se ne trovi).
- Una sezione "Cosa non ho potuto verificare" con cosa hai cercato.
Niente commit. Niente scritture in `/mnt/project-files`. Alla fine rispondi con un riassunto di massimo 300 parole.
Lavora a lungo e a fondo: almeno 25 pagine lette per intero.
