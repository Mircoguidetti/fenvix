# Istruzioni per chi fa ricerca su un tema (13-14/12/2026)

Obiettivo: trovare prodotti **software** da costruire (li scrive Claude, una persona sola come fondatore, niente esperti
pagati, niente hardware). Modello di vendita fisso: niente licenze; pilot a prezzo fisso, poi percentuale del risparmio
verificato (quindi il prodotto deve far risparmiare soldi misurabili, o almeno produrre un valore misurabile).

"Stile Olix": un mercato **già validato** (qualcuno spende già soldi veri per risolvere quel problema, ci sono
concorrenti), attaccato in un modo diverso e più furbo. Un concorrente forte NON è motivo di scarto: si scarta solo se
non c'è un vantaggio chiaro o un segmento diverso con soldi veri.

## Come si legge una pagina (obbligatorio)

1. Trova le pagine con WebSearch. NON usare WebFetch (riassume). Non usare altri strumenti che riassumono.
2. Scarica ogni pagina intera con:
   `python3 -I /home/user/fenvix/docs/ricerca-idee/strumenti/prendi.py <ID> "<URL>"`
   L'ID è `<prefisso del tuo tema><numero a 3 cifre>-<parola>` (es. `B014-runai-prezzi`). Il file va in
   `/home/user/fenvix/docs/ricerca-idee/fonti/<ID>.txt` con URL, data e stato HTTP in testa.
3. Leggi **tutto** il file, dall'inizio alla fine, con `sed -n '1,250p'`, poi `251,500p`, ecc. fino all'ultima riga.
   Niente `grep` al posto della lettura, niente `head`. Se trovi un fatto importante, torna a rileggere le parti della
   pagina che lo riguardano per controllare il contesto (data, condizioni, chi lo dice).
4. Se la pagina è bloccata (HTTP 403/401, testo vuoto, solo cookie/paywall), scrivilo nel tuo file come "bloccata" e
   cerca un'altra fonte per lo stesso fatto.
5. Distingui sempre: fatto letto sulla pagina [fonte: ID], numero del venditore (non verificabile), tua deduzione
   [deduzione]. Niente numeri inventati o a memoria.
6. Non mettere nelle ricerche il nome "Fenvix" né dati non pubblici. Non contattare nessuno, non registrarti, non spendere.
7. Non scrivere in `/mnt/project-files` (è pieno). Non fare commit: li fa la sessione principale.

## Cosa consegnare

Un file `/home/user/fenvix/docs/ricerca-idee/temi/<tema>.md` con:

- In cima: elenco degli ID letti per intero, numero totale, elenco delle pagine bloccate.
- Per ogni idea di prodotto trovata (anche quelle scartate), una scheda:
  - **Cosa vendiamo e a chi** (una riga).
  - **(1) Chi lo vende già e quanto bene**: nomi, cosa fanno davvero (dalle loro pagine lette), soldi raccolti,
    clienti dichiarati, prezzi se pubblici.
  - **(2) I clienti se lo fanno in casa?** prove (blog tecnici, progetti open source, post di ingegneria).
  - **(3) Chi paga e quanto**: chi firma, quanto spende oggi per quel problema (bollette, budget), quanto vale il risparmio.
  - **(4) Difendibile contro "lo rifaccio con Claude e open source"?** cosa servirebbe a un cliente per rifarselo; cosa
    non si copia (dati, integrazioni, rischio, fiducia, certificazioni, accesso).
  - **Il modo diverso** (stile Olix): in cosa saremmo diversi dai concorrenti, e perché funzionerebbe.
  - **Esito**: "candidato forte", "candidato debole" o "scartato", con il motivo e le fonti.
- Una sezione finale "Cosa non ho potuto verificare".

Lavora a lungo: almeno 15-25 pagine lette per intero. Più candidati veri contano più di tanti nomi.
