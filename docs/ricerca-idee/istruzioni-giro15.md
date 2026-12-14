# Istruzioni per il giro 15 (14/12/2026): prodotti americani da milioni che servono male l'Europa o l'Italia

Richiesta di Mirco (14/12, 13:20): "copia un prodotto che fa milioni e trova un angolo che serve male con mercato e
con willingness to pay". Area di questo giro: software B2B americani con ricavi provati (2024-2026, YC e simili) che
servono male l'Europa o l'Italia, dove una regola europea o nazionale (GDPR, AI Act, NIS2, CRA, DORA, fatturazione
elettronica SdI/Peppol, lingua, integrazioni locali come PagoPA, SPID/CIE, gestionali italiani, CCNL, INPS, ecc.) è
insieme l'angolo e la difesa. Qualsiasi settore. Il fondatore è italiano, solo, con budget minimo, e costruisce con
Claude. Niente esperti pagati.

Leggi prima, per intero, `istruzioni-ricercatori.md` (come si scaricano e si leggono le pagine: vale tutto, tranne
"Cosa consegnare", sostituita sotto). Controlla in `registro.md` cosa è già stato guardato (non rifarlo).

**Ricerca:** solo WebSearch, al massimo 40 ricerche. Pagine scaricate intere con `strumenti/prendi.py`, ID con il tuo
prefisso (UE1001, UE2001, UE3001...). Se finisce il tetto, NON usare altri motori: continua con indirizzi noti e link
dentro le pagine. Nelle ricerche non mettere il nome del progetto né dati non pubblici. Niente contatti, niente
registrazioni, niente spese, niente commit, niente scritture in `/mnt/project-files`.

## Ordine obbligatorio per ogni coppia "prodotto americano + angolo" (metodo di Mirko)

1. **PRIMO FILTRO, la difesa.** Cosa servirebbe a un'altra azienda (o a un cliente con Claude) per copiare il nostro
   angolo, e in quanto tempo? Se basta "codice e qualche settimana", la coppia è **scartata** e non si va avanti.
   La difesa deve essere una di: dati, rete, integrazioni con accesso controllato, contratti, regole/certificazioni,
   fisica. Va provata con fonti (es. testo della norma che chiede un accreditamento, elenco ufficiale dei soggetti
   accreditati e quanti sono, tempi e costi dell'accreditamento). Attenzione al rovescio: una difesa che costa troppo
   anche a noi (certificazione da 100 k€, dispositivo medico di classe IIa, licenza bancaria) **blocca anche noi**.
   Scrivi costo e tempo per noi.
2. **Ricavi del prodotto americano**, provati da fonti (ARR, clienti, round con cifre dichiarate). Distingui numero
   dichiarato dall'azienda, stima di terzi, deduzione.
3. **Angolo servito male**, con prove: il prodotto americano non c'è in Italia/UE o non copre la regola (pagine di
   supporto, elenchi di paesi, recensioni, forum); e i concorrenti locali (TeamSystem, Zucchetti, InfoCert, Aruba,
   startup europee) lo coprono o no, e come.
4. **Disponibilità a pagare provata**: prezzi pubblici di chi già vende qualcosa di simile in Italia/UE, budget
   dichiarati, multe o costi evitati con fonte.
5. **Perché sceglierci non è il prezzo**: un modo diverso per quel cliente. Un concorrente esistente non chiude
   un'idea: prova la domanda.
6. **Modello di prezzo**: il vincolo del progetto è "niente licenze, pilot a prezzo fisso poi percentuale del
   risparmio o del valore verificato". Scrivi se la coppia lo regge e come (cosa si misura per la percentuale).

## Cosa consegnare

`temi/<nome che ti do>.md`, con in cima: ID letti per intero, totale, bloccate. Poi una tabella di TUTTE le coppie
guardate con l'esito del primo filtro (anche le scartate, con il motivo in una riga e la fonte). Poi una scheda
completa (punti 1-6) solo per le coppie che passano il primo filtro, ognuna con [fonte: ID] e citazione breve, o
[deduzione]. Ogni numero calcolato con un programma in `calcoli/` (prefisso del tuo ID) rifatto in un secondo modo
(Python e awk), con le uscite `.out`. Sezione finale "Cosa non ho potuto verificare". Almeno 25 pagine lette per
intero. Alla fine rispondi con max 300 parole: le 1-2 coppie migliori, e il verdetto.
