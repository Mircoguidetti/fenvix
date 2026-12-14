# Giro Q (14-12-2026): prodotti che anche con Claude richiedono 5-6 mesi

Richiesta di Mirko: "trova qualcosa che con Claude ci vuole 5/6 mesi", in **qualsiasi campo**.
Motivo: il prodotto "pool/swap delle VM" si costruisce in 2-3 giorni con Claude Code, quindi chiunque lo copia.

Vale tutto `istruzioni-ricercatori.md` (come si legge una pagina, cosa consegnare, schede), più queste regole.

## Criteri (tutti obbligatori per "candidato forte")

1. **Solo software**, lo scrive Claude. Niente hardware da vendere, niente esperti pagati, niente licenze.
   Vendita: pilot a prezzo fisso, poi percentuale del risparmio (o del valore) verificato e misurabile.
2. **Ci vogliono 5-6 mesi anche con Claude Code**, e il motivo deve essere scritto e concreto. Il motivo NON può
   essere "tanto codice": il codice lo scrive Claude in fretta. Motivi buoni, per esempio:
   - correttezza difficile da dimostrare (un errore costa caro e si vede raramente: compilatori, database, GC,
     traduzione di codice con semantica sottile), che richiede mesi di prove e confronti;
   - copertura di una coda lunga di casi reali (formati, dialetti, eccezioni) che si scopre solo provando;
   - modelli del dominio che vanno calibrati su dati pubblici veri;
   - verifica/certificazione o integrazione con sistemi chiusi che si fa una volta e poi protegge.
   Spiega anche perché **un cliente con Claude Code non se lo rifà in 2-3 settimane**.
3. **Soldi veri già spesi oggi** per quel problema (mercato validato, concorrenti che incassano). Prima di ogni
   numero di mercato: una riga "cosa vendiamo e a chi"; i numeri fuori da quella riga non si contano.
4. **Si può provare gratis** da noi: con software open source, dati pubblici, GitHub Actions. Scrivi come si farebbe
   la prima prova e quanto durerebbe.
5. **Non deve essere già nei nostri file**: prima di scrivere una scheda cerca l'idea in `docs/memos/` e in
   `docs/ricerca-idee/temi/` (grep di parole chiave). Se c'è già, scrivilo e passa oltre. In particolare sono già
   coperti: JVM con oggetti caldi/freddi (idea Java), pool/swap della memoria delle VM, MEXT, idee dei temi S-Y.

## Cosa NON fare
- Niente idee che dipendono da una legge di un solo paese o da una bolletta locale, salvo mercato grande e
  dimostrato con fonti.
- Niente "dipende da misure che non abbiamo fatto" come esito: l'esito è "candidato forte/debole/scartato" con il
  motivo. Quello che non si può verificare va nella sezione "Cosa non ho potuto verificare".
- Non contattare nessuno, non registrarti, non spendere, niente commit.

## Consegna
`docs/ricerca-idee/temi/<Q1|Q2|Q3>-....md` come da `istruzioni-ricercatori.md`, con in più per ogni scheda:
**(5) Perché 5-6 mesi con Claude** e **(6) Prima prova gratis**. Alla fine una classifica dei tuoi candidati
con 1 riga di motivo ciascuno. Almeno 15-25 pagine lette per intero. Prefisso degli ID delle fonti: il nome del tema
(es. `Q1001-...`).
