# Istruzioni per il giro 3 (13/12/2026 sera): mappa dei mercati emergenti

Leggi prima, per intero, `/home/user/fenvix/docs/ricerca-idee/istruzioni-ricercatori.md` (come si scaricano e si
leggono le pagine: vale tutto, tranne "Cosa consegnare", sostituita sotto).

**Ricerca:** usa WebSearch. Se WebSearch dice che il limite è finito o non risponde, usa la ricerca di riserva:
`python3 -I /home/user/fenvix/docs/ricerca-idee/strumenti/cerca.py "parole"` (stampa URL | titolo | estratto; gli
estratti NON valgono come lettura: ogni fatto va letto sulla pagina scaricata intera con `prendi.py`).

## La domanda di Mirco (13/12, 20:16-20:18)

Prima di tutto mappare i **mercati emergenti** in generale, senza vincolo di settore: mercati nuovi che crescono in
fretta, dove c'è **carenza** (di qualcosa o di qualcuno), dove **molti nuovi attori stanno entrando** e c'è spazio per
più di uno (il suo esempio: Olix nei chip per l'inferenza, mercato nuovo con carenza dove molti si buttano). Gli agenti
AI sono solo un esempio. Solo dopo si scelgono i mercati da approfondire.

Filtro per noi (vincoli fissi): il prodotto è solo software, lo costruisce Claude con un fondatore senza squadra e senza
esperti pagati; si vende con un pilot a prezzo fisso e poi una percentuale del risparmio (o del valore) verificato.
Non scartare un mercato solo perché ha concorrenti: un concorrente prova la domanda.

## Cosa consegnare

Un file `/home/user/fenvix/docs/ricerca-idee/temi/<nome che ti do>.md` con:
- In cima: ID delle pagine lette per intero, totale, pagine bloccate.
- Una tabella dei mercati trovati: nome; prova che cresce (numeri, con [fonte: ID]); prova di carenza; quanti nuovi
  attori e soldi raccolti nel 2025-2026; chi paga e quanto; se un prodotto solo software costruito da Claude ci entra.
- Per i 3-5 mercati migliori per noi: una scheda con un'idea di prodotto concreta e i quattro controlli
  (chi lo vende già e quanto bene; i clienti se lo fanno in casa?; chi paga e quanto; difendibile contro "lo rifaccio
  con Claude e open source"?), più "cosa andrebbe testato per dimostrare che funziona".
- "Cosa non ho potuto verificare".
Fatti con [fonte: ID] e frase della pagina tra virgolette; deduzioni segnate [deduzione]. Niente commit, niente
scritture in `/mnt/project-files`. Almeno 25 pagine lette per intero. Alla fine rispondi con max 300 parole.
