# W2 - Esperti scarsi che bloccano un settore (giro "OLIX da zero", 14/12/2026)

Ricercatore: Claude (sotto-agente). Metodo: `istruzioni-giro-olix-da-zero.md` + `istruzioni-ricercatori.md`.
Non ho letto memo, registro o altre schede. Non ho fatto commit, non ho contattato nessuno, non ho speso.

## Fonti

**Lette per intero (28):** W2001, W2002, W2003, W2005, W2006, W2007, W2008, W2009, W2011, W2012, W2013, W2015,
W2016, W2017, W2018, W2019, W2020, W2021, W2022, W2023, W2025, W2026, W2028, W2029, W2031, W2032, W2033, W2034.

**Lette ma in parte dietro abbonamento (1):** W2014 (Qualenergia: si legge solo il primo paragrafo).

**Bloccate (6):** W2004 (VentureBeat, HTTP 429), W2010 e W2010b (Johner "AI TD review", HTTP 404),
W2024 (memoria alla Camera sui tecnici comunali, HTTP 403), W2027 (Simmons & Simmons, pagina vuota),
W2030 (listino Kiwa, HTTP 404). Per i fatti che cercavo lì ho usato altre fonti (W2015, W2031/W2032, W2033/W2034, W2021).

Nota onesta sul metodo di lettura: per le pagine HTML ho letto tutte le righe di testo togliendo le righe molto corte
(menu, pulsanti: filtro `awk 'length>25..60'`). Per W2016 (Johner) il filtro era a 60 caratteri, e il prezzo l'ho
ritrovato con `grep` (riga 473: "4.900 EUR"). I PDF (W2005, W2009, W2018, W2029, W2031) li ho letti tutti, riga per riga.

Totale ID scaricati: 35 (W2001-W2034 più W2010b). Calcoli: `docs/ricerca-idee/calcoli/W2_mdr.*`, `W2_edilizia.*`,
`W2_rete.*`, `W2_fv.*` (ognuno in Python e rifatto in awk, uscite `.out` e `_awk.out`).

## Il quadro in breve

In tutti e quattro i settori studiati la parte lenta è la stessa: **una persona esperta legge documenti e li
confronta con regole scritte**, e gran parte del ritardo viene da **pratiche incomplete o mal ordinate** che tornano
indietro più volte. Le prove arrivano da fonti diverse:
- dispositivi medici: "le cause più comuni di ritardo sono pratiche incomplete e fascicoli mal strutturati"
  [fonte: W2009]; il 92% degli organismi notificati vede i fabbricanti rinviare la consegna del fascicolo [fonte: W2005];
- permessi edilizi USA: a Denver solo il 37% delle domande passa al primo giro [fonte: W2006];
- connessioni elettriche UE: "dati di scarsa qualità caricano il personale di verifiche" e molte DSO hanno
  "carenza di personale tecnico qualificato" [fonte: W2018].

In nessun caso la legge permette di togliere la firma dell'esperto. Il modello che funziona già sul mercato è sempre
lo stesso: **l'agente prepara e controlla, l'esperto abilitato firma e risponde** (GreenLite: "il livello di
responsabilità è sempre umano" [fonte: W2028]; AWS: "gli agenti propongono, i vostri ingegneri confermano"
[fonte: W2002]).

---

## Idea A - Pre-verifica del fascicolo tecnico MDR/IVDR prima dell'organismo notificato

**Cosa vendiamo e a chi:** un agente che controlla il fascicolo tecnico di un dispositivo medico (classe IIa e
superiori) come lo controllerebbe l'organismo notificato (NB), voce per voce, prima della consegna. Lo vendiamo ai
fabbricanti PMI europei. Il fabbricante firma il fascicolo, l'NB decide.

### Chi deve firmare (dalla norma)
- Le decisioni le prende l'NB con personale autorizzato, diverso da chi ha fatto la valutazione. Le sezioni 4.3,
  4.4, 4.7 e 4.8 dell'allegato VII (esame della domanda, risorse, decisione) "non possono essere subappaltate"
  [fonte: W2025]. **L'NB non si può sostituire.**
- L'NB non può pubblicizzare che la sua valutazione è "più rapida o più facile" di quella di altri [fonte: W2025].
  Quindi anche l'NB non può vendere la velocità: la velocità la può comprare solo il fabbricante.
- Dal lato del fabbricante, la checklist dei requisiti di sicurezza (GSPR) "deve essere approvata dalla persona
  responsabile (data, firma)" e servono i CV di chi firma la valutazione clinica [fonte: W2009].
- Modello in cui aiutiamo: l'agente prepara la matrice requisito → prova → pagina del documento; il responsabile
  regolatorio del fabbricante la controlla e la firma.

### Le 5 caratteristiche OLIX
1. **Collo di bottiglia - in parte.** Fine 2025: 31.101 domande presentate, ma solo 6.060 certificati QMS e 3.199
   certificati di prodotto rilasciati per la prima volta; il personale NB che valuta è fermo a 4.897 FTE (+0,2% in
   6 mesi) [fonte: W2005]. Però il 92% degli NB dice che sono i fabbricanti a chiedere di rinviare la consegna
   [fonte: W2005]: il collo di bottiglia è a metà tra esperti NB scarsi ed esperti regolatori scarsi presso i
   fabbricanti (90% PMI su 13.619 clienti [fonte: W2005]).
2. **Architettura alternativa - in parte.** Oggi: il fabbricante (o un consulente) scrive, l'NB fa fino a 2 giri di
   controllo di completezza e fino a 3 giri di domande [fonte: W2009]. Alternativa: il fascicolo arriva già "verificato
   come lo verificherebbe l'NB", con ogni requisito collegato alla prova esatta (BSI chiede proprio riferimenti
   "precisi", non "tutta la sezione test" [fonte: W2009]). Non è un'idea nuova: Johner la vende già (sotto).
3. **Vantaggio strutturale - in parte.** Toglie la dipendenza da consulenti regolatori senior (scarsi e cari), non
   toglie quella dall'NB.
4. **Mercato grande - sì.** 13.619 clienti MDR [fonte: W2005]; listini NB per la sola valutazione del fascicolo:
   7.140-39.900 € più i rinvii (Eurofins Italia) [fonte: W2031] e 7.200-45.600 € a 406,25 €/ora (TÜV Nord 2026/27)
   [fonte: W2032]. Concorrenti con soldi veri: Flinn ha raccolto 20 milioni di dollari (Series A, febbraio 2026) per
   automatizzare processi regolatori nel medtech [fonte: W2017].
5. **Nuova economia - in parte.** I giri extra dell'NB si pagano a ore (Eurofins: "+ resubmissions" a 255-285 €/ora
   [fonte: W2031]). Quindi il valore di un giro evitato si legge sulla fattura dell'NB: si può farsi pagare a
   risultato. Questo è il punto più forte dell'idea.

### Regola severa
Non è una configurazione di Linux/Kubernetes. Il rischio vero è un altro: il cliente può già fare molto con un modello
generico più dei buoni prompt. Lo dice Johner stesso: offre di passare i documenti nei suoi prompt e di consegnare
risultati e prompt al cliente, per 4.900 € [fonte: W2016]. Quindi la parte "prompt" non è difendibile; serve qualcosa
che i prompt non danno (vedi punto 4).

### (1) Chi lo vende già
- Johner Institut: esperimento "manda il tuo fascicolo, lo controllo con i miei prompt AI", 4.900 € (prezzo del
  venditore) [fonte: W2016]. Johner scrive che gli NB "inizieranno a fare i controlli con AI entro 1-2 anni"
  [fonte: W2016]. La pagina del prodotto "AI TD review" (pacchetti da 9.000, 20.000 e 40.000 € secondo il motore di
  ricerca) è **bloccata** (W2010): prezzi non verificati.
- Flinn (Vienna): 20 milioni di dollari, investitori HV Capital, BHI, Cherry, Speedinvest [fonte: W2017]. Clienti e
  prezzi non letti.
- Gli NB stessi: BSI pubblica una guida di 50 pagine con la checklist di completezza [fonte: W2009].

### (2) I clienti se lo fanno in casa?
In parte sì: la checklist BSI è pubblica [fonte: W2009] e Johner consegna i prompt al cliente [fonte: W2016].
Una PMI con un responsabile regolatorio bravo può farsi uno strumento simile. [deduzione]

### (3) Chi paga e quanto (calcolo `W2_mdr.py` / `W2_mdr.awk`)
Cosa si conta: domande nuove all'anno × prezzo; poi, in modo indipendente, il tempo totale del personale NB.
- Domande nuove: 8.462 (2024) e 3.271 (2025; il 2025 è abbassato da un cambio di conteggio di un NB [fonte: W2005]).
- Spesa dei fabbricanti per la sola valutazione del fascicolo nuovo: **23-386 milioni €/anno**.
- Allo stesso prezzo di Johner (4.900 €) il mercato della pre-verifica sulle sole domande nuove vale
  **16-42 milioni €/anno**.
- Un giro di domande NB evitato vale **2.550-16.250 € per fascicolo** (10-40 ore: ipotesi mia, non verificata).
- Metodo 2 (dall'alto): 4.897 FTE × 1.600 h × 40% sul fascicolo (ipotesi) × 255-406 €/h = 0,8-1,3 miliardi €/anno.
  I due metodi **non coincidono**: il metodo 1 conta solo le domande nuove, il metodo 2 conta tutto il lavoro di
  revisione (modifiche, sorveglianza, rinnovi). Il divario dice che la maggior parte del lavoro NB non è sulle domande
  nuove, oppure che il 40% è troppo alto. Non ho dati per decidere.

### (4) Difendibile contro "lo rifaccio con Claude e open source"?
Debole sulla parte tecnica. Diventa difendibile solo con: (a) un archivio di domande reali degli NB per tipo di
dispositivo (come la "libreria di commenti" che GreenLite indica come suo vantaggio [fonte: W2001]); (b) il pagamento
a risultato, che un prompt non offre. [deduzione]

### Rischio regolatorio
La proposta di riforma MDR del 16/12/2025 riduce il ruolo NB per le classi IIa/IIb, toglie la scadenza a 5 anni dei
certificati, introduce tempi massimi per gli NB e un "dialogo strutturato" NB-fabbricante [fonte: W2033, W2034].
Meno lavoro NB per i dispositivi a rischio medio = meno mercato per la pre-verifica. Non so se è già approvata.

### Prova che decide
Prendere 3-5 fascicoli già valutati da un fabbricante disposto (con la lista delle domande che l'NB ha fatto
davvero). Far girare l'agente sul fascicolo **prima** delle risposte e misurare quante domande dell'NB l'agente
avrebbe trovato da solo. Soglia utile [deduzione]: almeno metà delle domande trovate. Costo: solo token del modello
(non stimato). Si fa sulla macchina Linux 4 CPU/16 GB (niente GPU, niente KVM). Senza un fabbricante non si fa: i
fascicoli non sono pubblici.

### Avvocato del diavolo / difensore
- Contro: concorrenti già in campo, prompt copiabili, riforma che riduce il mercato, NB che dicono di avere capacità
  (il 92% accetta nuovi clienti [fonte: W2005]).
- Per: la fattura NB a ore rende il valore misurabile; 13.619 clienti quasi tutti PMI; nessun concorrente letto vende
  "a risultato".

### Esito: **candidato debole** - mercato vero e valore misurabile, ma vantaggio poco difendibile e rischio riforma.

---

## Idea B - Pre-istruttoria delle pratiche edilizie (Italia), con il caso dei condoni

**Cosa vendiamo e a chi:** un agente che controlla una pratica edilizia contro le regole scritte (testo unico,
regolamento edilizio comunale, vincoli) e produce per ogni requisito la prova e la norma. Due clienti: (a) progettisti e
sviluppatori, per presentare domande complete; (b) uffici tecnici comunali, per smaltire arretrati (condoni).
Firmano il progettista (asseverazione) e il dirigente comunale.

### Chi deve firmare (dalla norma)
- Art. 20 c.1 DPR 380/2001: la domanda di permesso è accompagnata dalla dichiarazione del **progettista abilitato**
  che assevera la conformità; la falsa asseverazione è reato (1-3 anni, c.13) [fonte: W2026].
- c.3: entro 60 giorni il **responsabile del procedimento** fa l'istruttoria; c.6: il **dirigente** adotta il
  provvedimento [fonte: W2026].
- c.8: se il Comune non risponde in tempo, si forma il **silenzio-assenso**; con i vincoli paesaggistici solo se gli
  atti di assenso sono già acquisiti [fonte: W2026]. Il silenzio non si forma se la domanda è "inconfigurabile", cioè
  manca un elemento essenziale del c.1 (es. l'asseverazione sull'efficienza energetica) [fonte: W2026].
- Modello in cui aiutiamo: la norma italiana mette già la responsabilità sul progettista privato. L'agente aiuta il
  progettista a presentare una domanda **strutturalmente completa**, cioè una domanda su cui il silenzio-assenso si
  forma anche se l'ufficio comunale non ha personale. Dal lato Comune, l'agente prepara la pre-istruttoria e il
  funzionario firma.

### Le 5 caratteristiche OLIX
1. **Collo di bottiglia - sì.** Condoni: 4,2 milioni di domande senza risposta nel 2019 (Sogeea), circa 3 milioni
   oggi secondo una stima più recente; "gli uffici tecnici dei comuni non hanno abbastanza personale"; Torre del Greco
   ha circa 10.000 pratiche inevase [fonte: W2021]. Soprintendenze: il DDL sul paesaggio parla di "notevole
   rallentamento nei processi decisionali" [fonte: W2013]. USA, stessa situazione: "carenza di personale e arretrati
   crescenti" [fonte: W2001].
2. **Architettura alternativa - sì, in parte.** Oggi: il funzionario legge, chiede integrazioni, la pratica torna
   indietro. Alternativa: la domanda arriva con la prova di ogni requisito, e il silenzio-assenso (c.8) rende il
   tempo del Comune non più bloccante. Negli USA il modello analogo è il "Private Plan Review": esperti privati
   abilitati, aiutati dal software, fanno la revisione ufficiale al posto della città; quasi un quarto degli stati ha
   fatto leggi in questo senso in 3 anni [fonte: W2001].
3. **Vantaggio strutturale - in parte.** Toglie la dipendenza dall'istruttore comunale per le pratiche senza vincoli;
   **non** la toglie per quelle vincolate (serve la Soprintendenza) [fonte: W2026, W2021].
4. **Mercato grande - sì negli USA, da verificare in Italia.** USA: GreenLite 49,5 milioni di dollari, quasi 100
   clienti Fortune 500 [fonte: W2001]; PermitFlow 54 milioni di dollari (Accel) [fonte: W2007]; Archistar in oltre 30
   amministrazioni [fonte: W2020]; Denver paga circa 4,6 milioni di dollari in 5 anni [fonte: W2006]. Italia:
   TeamSystem vende Normo.AI ai progettisti, con oltre 5.000 regolamenti comunali [fonte: W2023]; il Comune di Udine
   ha un progetto AI con l'università, ma solo su planimetrie [fonte: W2022]. Budget dei comuni italiani: non trovato.
5. **Nuova economia - sì.** GreenLite si fa pagare per progetto e misura "ricavi recuperati" = giorni guadagnati ×
   ricavo al giorno del punto vendita [fonte: W2028]. È esattamente un pagamento a risultato misurabile.

### Regola severa
Non è una configurazione. Il software che gli uffici usano già (piattaforme SUE) gestisce il flusso della pratica,
non legge il contenuto contro le regole: a Udine l'AI serve proprio a fare a macchina operazioni oggi "svolte
manualmente" [fonte: W2022]. Normo.AI risponde a domande sulle norme ma "la valutazione finale resta al tecnico" e non
dichiara di controllare una pratica intera [fonte: W2023]. Non l'ho visto usare: non verificato se lo faccia.

### (1) Chi lo vende già
- USA: GreenLite (architetti e ingegneri abilitati + agenti; 45 giorni medi contro 90+; 0,5 rinvii contro 3,2;
  998 giurisdizioni; numeri del venditore) [fonte: W2028]; PermitFlow [fonte: W2007]; CivCheck, comprato da Clariti,
  in più di 20 città [fonte: W2006]; Govstream.ai 3,6 milioni (dal motore di ricerca, pagina non letta); Archistar
  [fonte: W2020].
- Risultati misurati da un ente pubblico, non dal venditore: Honolulu, cicli di revisione da 3,4 a 1,4; tempo medio
  da 73 a 32,5 giorni; Seattle, pilota con 87% di accuratezza sulla completezza e 92% sulla conformità, ma la città
  non l'ha ancora adottato [fonte: W2006].
- Italia: Normo.AI (TeamSystem) per i progettisti [fonte: W2023]. Non ho trovato un prodotto che faccia la
  pre-istruttoria per i comuni italiani.

### (2) I clienti se lo fanno in casa?
I comuni grandi possono (Udine con l'università [fonte: W2022]); i piccoli no: "gli stessi funzionari... devono
occuparsi di edilizia privata, urbanistica, vigilanza, paesaggio, lavori pubblici..." (Unitel) [fonte: W2021].

### (3) Chi paga e quanto (calcolo `W2_edilizia.py` / `W2_edilizia.awk`)
Cosa si conta: effetto misurato del pre-controllo (Honolulu) e persone necessarie per i condoni.
- Honolulu: -59% cicli, -55% giorni, -67% correzioni [fonte: W2006].
- Denver: circa 920 mila dollari l'anno per una città [fonte: W2006].
- Condoni (se la legge di bilancio passa come scritta in W2021: riattivazione entro 30/4/2027, decisione entro
  31/10/2027 per le pratiche senza vincoli): con 2-8 ore per pratica (**ipotesi**, nessuna fonte) servono
  **7.500-42.000 persone a tempo pieno per 6 mesi**; Torre del Greco da sola 25-100 persone. Python e awk danno gli
  stessi numeri.
- Chi paga: per i condoni il Comune (gara pubblica, tempi lunghi); per le pratiche nuove il progettista o lo
  sviluppatore. Il prezzo che un comune italiano paga oggi: **non trovato**.

### (4) Difendibile?
In parte: le regole comunali sono migliaia e cambiano (Normo.AI dichiara 5.000 regolamenti aggiornati ogni notte
[fonte: W2023]); l'archivio di "cosa chiede davvero ogni ufficio" si costruisce solo facendo pratiche (è il vantaggio
dichiarato da GreenLite [fonte: W2028]). Ma TeamSystem ha già la base clienti dei progettisti. [deduzione]

### Prova che decide
Da un progettista o un comune disposto: 20 pratiche già chiuse con le richieste di integrazione del Comune. L'agente le
legge come erano alla prima consegna e si conta quante integrazioni avrebbe previsto. Costo: tempo e token. Si fa sulla
macchina Linux 4 CPU/16 GB. Le regole (DPR 380, regolamenti edilizi) sono pubbliche; le pratiche no.

### Avvocato del diavolo / difensore
- Contro: vendere a comuni italiani è lento; il condono è una proposta politica non ancora legge (W2021, 9/12/2026);
  un titolo per silenzio-assenso può essere annullato in autotutela [fonte: W2026]; per le aree vincolate decide
  comunque la Soprintendenza.
- Per: il collo di bottiglia è documentato e enorme; il pagamento a giorni guadagnati è già praticato (GreenLite);
  in Italia il diritto (asseverazione + silenzio-assenso) premia già la domanda completa.

### Esito: **candidato forte (da verificare sul cliente italiano)** - è il caso più vicino a "togliere una
dipendenza strutturale": con la domanda completa il tempo dell'istruttore smette di bloccare. Manca la prova che
qualcuno in Italia paghi.

---

## Idea C - Studi di connessione alla rete elettrica

**Cosa vendiamo e a chi:** un agente che prepara i dati, lancia e rilancia gli studi di connessione (load flow,
contingenze) col software del gestore, per sviluppatori e gestori di rete. Firma l'ingegnere del gestore.

### Chi firma
Negli USA gli studi li fa il gestore della trasmissione, con scadenze fisse (150 giorni per lo studio di cluster) e
penali (1.000 $/giorno lavorativo per lo studio di cluster, 2.000 per i ristudi, 2.500 per gli studi delle opere)
[fonte: W2008]. In UE l'ordine delle connessioni lo fissano i regolatori, le DSO lo applicano; i calcoli di rinforzo
sono "lasciati manuali di proposito" per sicurezza [fonte: W2018].

### Le 5 caratteristiche OLIX
1. **Collo di bottiglia - sì.** "Molte DSO hanno carenza di personale tecnico qualificato" [fonte: W2018]; in 8 paesi
   830 GW in coda nelle reti di distribuzione, oltre 11.000 richieste l'anno per DSO in media [fonte: W2019]; Italia
   341 GW di rinnovabili in coda, 6.097 pratiche [fonte: W2014]; AWS: "la domanda di studi supera gli ingegneri
   disponibili" (dal motore di ricerca; la pagina letta dice che "la capacità di ingegneria non ha tenuto il passo")
   [fonte: W2002].
2. **Architettura alternativa - sì, ma la fanno già altri** (sotto).
3. **Vantaggio strutturale - in parte.** Toglie lavoro procedurale, non la fisica: "l'AI non è la soluzione magica",
   la rete va comunque rinforzata [fonte: W2015].
4. **Mercato grande - sì.** Ma con giganti.
5. **Nuova economia - in parte.** Le penali FERC danno un valore per giorno, ma piccolo: 60 giorni di ritardo =
   60.000-150.000 $ (calcolo `W2_rete.py`).

### Regola severa
Qui la regola **colpisce**: AWS dice esplicitamente che i suoi agenti lavorano "nell'ambiente che già usate: software
di simulazione, modelli, script, standard" [fonte: W2002]; Piq "sta sopra il software esistente" [fonte: W2003].
Il vantaggio si ottiene aggiungendo agenti al software che il cliente usa già.

### (1) Chi lo vende già
AWS con Duke Energy (agenti fino a 4 volte più veloci, -92% tempo attivo dell'ingegnere: numeri del venditore)
[fonte: W2002]; Google/Tapestry con PJM (un passaggio 60 volte più veloce) [fonte: W2015]; Piq Energy 5 milioni $,
oltre 10.000 flussi di lavoro eseguiti (numero del venditore) [fonte: W2003]; ThinkLabs 28 milioni $ (pagina
**bloccata**, W2004; dato solo dal motore di ricerca).

### (2) In casa?
Sì, in UE: e-distribuzione valida con AI il 56% dei documenti e fa il preventivo automatico per il 65% delle richieste
sotto 50 kW; E.ON è passata da 8 ore a meno di 30 minuti per richiesta in media tensione; Energienetze Steiermark
gestisce in automatico circa il 50% delle richieste [fonte: W2018].

### (3) Chi paga e quanto
Il gestore (che lo fa in casa o lo prende da AWS) o lo sviluppatore. In Italia il blocco principale è la "saturazione
virtuale" da richieste speculative (dal motore di ricerca; W2014 è dietro abbonamento): non è un problema di ingegneri.
Calcolo in `W2_rete.py`: 56 MW medi per pratica Terna; il dato BFF implica 120 mila € di progetto per MW in coda
(non ho verificato come lo calcolano).

### (4) Difendibile?
No contro AWS/Google, che regalano o integrano il servizio presso le utility grandi. [deduzione]

### Prova che decide
Con pandapower (open source) su reti di prova pubbliche si può mostrare che l'agente prepara e rilancia uno studio:
fattibile sulla macchina Linux (non l'ho provato). Ma non decide il mercato: le utility usano software a licenza.

### Esito: **candidato debole (quasi scartato)** - bisogno vero, ma lo coprono già gestori in casa e grandi cloud, e
la regola severa non è soddisfatta.

---

## Idea D - Farmacovigilanza: lavorazione dei casi di reazione avversa

**Cosa vendiamo e a chi:** agente che lavora i casi (ICSR) dall'arrivo all'invio, per aziende farmaceutiche medie.
Firma la persona qualificata per la farmacovigilanza / il medico della sicurezza.

- Collo di bottiglia: oltre 2,5 milioni di casi l'anno solo in FAERS; 4-8 ore a caso a mano; scadenza 15 giorni per i
  casi gravi [fonte: W2029].
- Già fatto: Graph AI, 13,3 milioni $ (Insight Partners), da oltre 3 ore a meno di 10 minuti per caso, -66% costi
  (numeri del venditore) [fonte: W2011]; Capgemini lo vende come servizio (8 ore → 30 minuti, numeri del venditore)
  [fonte: W2029].
- Calcolo (`W2_fv.py`/`.awk`): con 30-60 €/ora (ipotesi) il lavoro manuale sui soli casi FAERS vale 300-1.200
  milioni €/anno; con l'AI 38-75 milioni.
- Regola severa: in parte colpita: Graph AI e Capgemini inseriscono l'AI nel processo esistente.
- Chi firma: non ho letto la norma (non verificato).
- Prova: i casi reali non sono pubblici; non si fa gratis.

### Esito: **candidato debole** - mercato vero e pagato, ma affollato (grandi consulenze + startup finanziate) e vendita
a farmaceutiche con validazione GxP, difficile per un fondatore solo [deduzione].

---

## Altri settori della lista, guardati poco
- **Manutenzione aeronautica:** la carenza è di meccanici certificati (USA -19% al 2028), cioè lavoro fisico
  [fonte: W2012]. La parte documentale non l'ho studiata. Non adatto a "solo software" [deduzione].
- **Verificatori impianti, auditor ISO, periti, traduttori giurati, controllo qualità:** non studiati in questo giro.

## Classifica finale
1. **B - pratiche edilizie (Italia + modello USA): candidato forte**, da verificare chi paga in Italia.
2. **A - fascicolo MDR: candidato debole**, ma con il valore più facile da misurare (fattura NB a ore).
3. **D - farmacovigilanza: debole.**
4. **C - studi di rete: debole, quasi scartato** (regola severa non soddisfatta).

## Cosa non ho potuto verificare
- Prezzi dei pacchetti Johner "AI TD review" (9.000/20.000/40.000 €): pagina bloccata (W2010).
- Round e prezzi di ThinkLabs (W2004 bloccata), Govstream.ai, Pearl Street.
- La carenza di 6.000 persone al Ministero della Cultura: solo dal motore di ricerca, la memoria alla Camera non l'ho
  letta (W2024 bloccata).
- Se la sanatoria dei condoni (W2021) sarà approvata e in che forma; quanto costerebbe e chi pagherebbe la
  pre-istruttoria per un comune.
- Quanto spendono i comuni italiani per software di istruttoria; se un comune può comprare in affidamento diretto.
- Ore reali per un giro di domande NB e per una pratica di condono: nei calcoli sono **ipotesi**.
- Se la riforma MDR del 16/12/2025 è stata approvata e cosa resta dei passaggi NB per le classi IIa/IIb.
- Numeri dei venditori (GreenLite, AWS, Piq, Graph AI, Capgemini, Johner): non verificabili.
- Chi deve firmare in farmacovigilanza: norma non letta.
- Se Normo.AI (TeamSystem) controlla una pratica intera: non l'ho provato.
- Se una banca finanzia un intervento con titolo da silenzio-assenso: non cercato.
