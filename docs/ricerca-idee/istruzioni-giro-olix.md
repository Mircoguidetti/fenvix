# Istruzioni: giro "architetture alternative stile OLIX" (14/12/2026)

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

## Cosa NON riproporre (già studiato)

Prima di cercare leggi l'elenco delle idee già guardate:
`git -C /home/user/fenvix show origin/claude/agenti:docs/ricerca-idee/registro.md` e i titoli dei memo
(`git -C /home/user/fenvix ls-tree --name-only origin/claude/agenti docs/memos/` e `ls docs/memos/`). Già studiati,
tra gli altri: memoria a livelli DRAM+NVMe per KVM; pool di memoria tra server (schede S1-S3 in `docs/ricerca-idee/temi/`);
JVM con oggetti caldi/freddi; liberare la RAM delle sandbox degli agenti (Fenvix); backport del kernel per il CRA;
GPU negli stessi kW; bolletta Datadog; CBAM; F-gas; recupero fatture. Se una tua idea è vicina a una di queste, dillo
e spiega cosa c'è di diverso.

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
