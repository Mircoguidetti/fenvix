# Istruzioni: giro "OLIX da zero" (14/12/2026, senza memo)

Leggi prima, per intero, `docs/ricerca-idee/istruzioni-ricercatori.md` (metodo obbligatorio: WebSearch per trovare,
`prendi.py` per scaricare la pagina intera, lettura completa a blocchi con `sed -n`, niente WebFetch, fatti con
[fonte: ID], numeri dei venditori segnati come tali, [deduzione], "non verificato"). La rete ora è aperta: puoi
scaricare anche siti di aziende. Se un sito risponde 403/vuoto, segnalo "bloccata" e cerca la stessa informazione
altrove.

## Cosa cerchiamo

Un prodotto **software** (lo scrive Claude, un solo fondatore, niente hardware, niente esperti pagati; vendita:
pilot a prezzo fisso, poi percentuale del risparmio verificato) "stile OLIX". OLIX (Londra) fa chip per l'inferenza
AI che evitano la memoria HBM e il packaging avanzato, due risorse scarse: non risparmia il 10% su una GPU, toglie una
dipendenza strutturale dell'industria. Le cinque caratteristiche richieste:

1. **Grande collo di bottiglia**: una risorsa che limita un intero settore (scarsa o cara, con prove).
2. **Architettura alternativa**: non un altro strato di ottimizzazione sopra quella esistente.
3. **Vantaggio strutturale**: elimina una dipendenza costosa o scarsa.
4. **Mercato grande**: problema condiviso da migliaia di aziende che pagano già (mercato validato, concorrenti
   esistenti).
5. **Nuova economia**: rende possibile un'economia impossibile con l'architettura precedente.

**Regola severa:** se il vantaggio si ottiene aggiungendo una configurazione a Linux, Kubernetes, Proxmox o al
software che il cliente usa già, non è OLIX. Per ogni idea spiega perché la configurazione esistente non basta, con
prove.

Regole di sempre: un concorrente prova la domanda e non è motivo di scarto; un'idea "cade" solo con prove.

## Niente memo

Non leggere `docs/memos/`, il registro delle idee, né altre schede in `docs/ricerca-idee/temi/`: la ricerca deve
partire da zero, senza farsi guidare da quello che è già stato studiato. Usa solo il file di metodo e il web.

## Consegna

File `docs/ricerca-idee/temi/<TEMA>.md`. In cima: ID letti per intero, totale, pagine bloccate. Poi 2-5 idee, ognuna
con:
- **Cosa vendiamo e a chi** (una riga).
- **Le 5 caratteristiche OLIX**: per ognuna "sì / in parte / no" con prove [fonte: ID].
- **Regola severa**: perché la configurazione esistente non basta, con prove.
- **(1) Chi lo vende già** (nomi, soldi raccolti, clienti, prezzi). **(2) I clienti se lo fanno in casa?**
  **(3) Chi paga e quanto** (con un calcolo: programma Python in `docs/ricerca-idee/calcoli/<TEMA>_*.py` rifatto in un
  secondo modo indipendente, awk o metodo diverso; scrivi cosa si conta). **(4) Difendibile contro "lo rifaccio con
  Claude e open source"?**
- **Prova che decide** (cosa misurare per sapere se regge; costo; se si può fare gratis su una macchina Linux senza
  KVM, 4 CPU, 16 GB).
- **Esito**: "candidato forte / debole / scartato", con motivo.

Sezione finale "Cosa non ho potuto verificare". Almeno 20 pagine lette per intero. Ruolo: prima avvocato del diavolo,
poi difensore. Non fare commit, non contattare nessuno, non spendere, non mettere "Fenvix" nelle ricerche.
