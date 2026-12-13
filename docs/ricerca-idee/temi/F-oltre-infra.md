# Tema F: obblighi e scarsità del 2027 fuori dall'infrastruttura (ricerca del 13/12/2026)

## Pagine

**Lette per intero (29):** F001, F002, F003, F005, F006, F007, F008, F009, F010, F011, F012, F013, F016, F018, F019,
F020, F021, F022, F023, F024, F025, F028, F029, F032, F034, F035, F036, F038, F040; più due lette quasi per intero:
F037 (SonicWall: letto tutto il metodo, la parte finale "Results" è tagliata nell'output) e F041 (ENISA: letto tutto il
testo fino all'Annex A domanda 4.2.b; le tabelle finali dell'allegato no). Totale contato: **31 pagine con testo vero**
(le 29 complete + F037 + F041). Le altre righe di elenco sotto sono bloccate.

Nota onesta: per F012 (Finite State) ho letto prima le righe lunghe e poi, a parte, le righe corte (menu): letta tutta,
ma in due passaggi.

**Bloccate o vuote (10):** F004 (SecurityWeek, 403), F014 (forum OpenEmbedded chiuso, nessun contenuto),
F015 (VATupdate, 429), F017 (Brussels Times, testo vuoto), F026 (Panorama Consulting, 403), F027 (pagina SAP di
smartShift, 403), F030 (G2 prezzi Vigiles, 403), F031 (Phoronix, 403), F033 (PDF NXP, 404), F039 (sched OSSEL, 403).
Per i fatti cercati lì ho usato altre fonti (es. F032 al posto di F031 per il numero di CVE del kernel).

**Revisione gstack + revisore esterno: NON fatta** da questo ricercatore (non ho uno strumento per lanciare un'altra
istanza di Claude). Va fatta dalla sessione principale prima di usare questo file (regola CLAUDE.md, sezione gstack).

Calcolo salvato: `docs/ricerca-idee/strumenti/F_calcolo_triage_kernel.py` (rifatto in due modi).

---

## Idea F1: triage delle CVE del kernel/firmware Linux con Claude, con VEX pronto per il CRA

**Cosa vendiamo e a chi:** un servizio software che, per ogni CVE nuova, dice se tocca davvero il dispositivo (con la
prova scritta, in formato VEX), venduto ai produttori di dispositivi con Linux embedded (industria, IoT, reti) che
vendono in UE e dal 11/09/2026 devono gestire e segnalare le vulnerabilità per legge.

**L'obbligo (fatti letti):**
- Dal 11/09/2026 i produttori devono segnalare le vulnerabilità sfruttate entro 24 h, 72 h e 14 giorni, anche per i
  prodotti già in vendita; dal 11/12/2027 si applica tutto il CRA [F001]. Multe fino a 15 M€ o 2,5% del fatturato
  [F012, F013]. Senza conformità dal 12/2027 il prodotto non si può vendere in UE [F012].
- Obblighi continui per almeno 5 anni di supporto: gestione vulnerabilità, SBOM, aggiornamenti di sicurezza [F008].
- Il kernel Linux ha avuto 2.308 CVE nella prima metà del 2026, primo prodotto al mondo [F032]; circa 60 a settimana
  nel 2024-25 [F011]. Il kernel 4.19 a fine vita aveva circa 1.000 CVE non corrette [F011].
- Siemens (progetto CIP): "controllare è compito tuo, nessuno lo fa per te"; con un filtro automatico su Kconfig e file
  usati, il 90-95% delle CVE del 2024 risulta "non rilevante" [F011]. Quindi resta un 5-10% da valutare a mano.
- KU Leuven: gli scanner danno moltissimi falsi positivi (patch già applicate, codice non compilato, componenti solo di
  build); serve contesto del build system e giudizio [F009]. Lynx: anche dopo i filtri, "l'ingegneria deve ancora
  verificare" lignaggio del ramo, moduli, raggiungibilità, patch del fornitore [F010].
- Indagine ONEKEY su 300 aziende industriali tedesche (2025): solo il 14% aveva misure estese per il CRA; il 37% vede
  come sfida più grande la segnalazione in 24 h, il 29% la gestione continua delle vulnerabilità [F013].

**(1) Chi lo vende già e quanto bene:**
- *Finite State* (USA): ha raccolto una Series C da 27 M$ [F012]. Fa SBOM dai binari, priorità per raggiungibilità, VEX,
  bozze delle notifiche CRA, fascicolo tecnico; cliente dichiarato Quectel dal 2022 [F012]. Prezzi non pubblici.
- *ONEKEY* (Düsseldorf, nel portafoglio di PwC Germania): analisi del firmware binario con AI, SBOM, monitoraggio 24/7,
  "Compliance Wizard" per CRA [F013]. Prezzi non pubblici.
- *Lynx Vigiles* (ex Timesys): SBOM + CVE curate per Yocto/Buildroot, filtro per configurazione kernel, VEX; dichiara
  "85% CVE in meno", "95% falsi positivi in meno", "350+ CVE a settimana" (numeri del venditore) [F029, F010]. Prezzi
  non pubblici (la pagina G2 era bloccata, F030).
- *CRACI* (Helsinki): 1,4 M€ pre-seed a maggio 2026, piattaforma per CRA [F002]. *CRA-Ready*: 49-299 $/mese, per SaaS
  piccole, documenti e flusso di notifica, non triage tecnico [F003].
- Prodotti di AppSec generale (Pixee: "fino al 95% di falsi positivi in meno", numero del venditore) [F035].

**(2) I clienti se lo fanno in casa?** Sì, in parte, e ci sono strumenti aperti:
- Siemens/CIP ha scritto `kernel-cve-triage` (open source, su GitLab) [F011].
- Bootlin ha scritto `sbom-cve-check`, finanziato da Schneider Electric, diventato lo strumento ufficiale di Yocto 6.0
  (maggio 2026) [F038].
- SonicWall si è costruita da sola una pipeline con Claude Sonnet + Claude Code (con LSP) per analizzare il proprio codice
  C; dice che la fase con Claude Code è il collo di bottiglia per costo e tempo [F037].
- [deduzione] I grandi (Siemens, Schneider) lo fanno in casa; i produttori medi senza squadra di sicurezza no: l'ENISA
  dice che nelle piccole aziende la gestione delle vulnerabilità è "informale o reattiva" [F041].

**(3) Chi paga e quanto:**
- Firma: responsabile prodotto/ingegneria o PSIRT del produttore.
- Stima del lavoro manuale che resta sul solo kernel, per una configurazione di prodotto, in un anno (programma
  `F_calcolo_triage_kernel.py`, due modi): circa 156-462 CVE da guardare a mano, cioè 312-1.846 ore, cioè circa
  26.000-155.000 $ l'anno. **Non verificato**: le ore per CVE (2-4 h) e il costo orario (84 $/h) vengono da un
  venditore di AppSec (Pixee, F035), non da dati sul kernel.
- Controllo indipendente: i calcolatori del costo CRA danno 13.500 € l'anno di mantenimento per un prodotto base,
  37.000 € per un prodotto "critico", fino a 90.000 € l'anno per un sensore IoT semplice (stime di venditori di servizi
  CRA, citate da F040; non verificabili). Lo stesso ordine di grandezza del mio calcolo.
- [deduzione] Un produttore con più linee di prodotto e più rami del kernel moltiplica queste cifre.

**(4) Difendibile contro "lo rifaccio con Claude e open source"?**
- Contro: i pezzi base sono aperti (CIP, sbom-cve-check) e SonicWall dimostra che un'azienda capace se lo costruisce con
  Claude Code [F011, F038, F037]. Su questo non c'è da nascondersi.
- A favore: (a) la parte difficile è il 5-10% che resta, dove serve leggere il commit di correzione, il Kconfig, i moduli
  caricati e le patch del fornitore del BSP [F010, F011]: è lavoro di giudizio ripetuto ogni settimana, non un programma
  da scrivere una volta; (b) un archivio condiviso delle valutazioni (stessa CVE, stessa scheda, stesso BSP NXP/Rockchip
  ecc.) si accumula tra clienti e non lo ha il singolo cliente [deduzione]; (c) la responsabilità: il cliente vuole
  qualcuno che firmi la valutazione per l'audit [F010: "il rationale resta nella memoria di uno sviluppatore"].

**Il modo diverso (stile Olix):** i concorrenti vendono piattaforme a licenza con analisi del binario e consulenza
(Finite State, ONEKEY) o un database curato a mano (Vigiles). Noi: prendiamo l'uscita degli strumenti aperti che il
cliente usa già (sbom-cve-check di Yocto, filtro CIP) e facciamo con Claude solo il residuo che oggi fa un ingegnere,
con la spiegazione scritta per ogni CVE (VEX + motivazione per l'audit CRA). Prezzo: pilot fisso su un prodotto, poi
percentuale delle ore di triage risparmiate, misurate come CVE chiuse con motivazione accettata dall'ingegnere del
cliente. Il risparmio si misura bene: ore per CVE prima e dopo.

**Esito: candidato forte.** Obbligo di legge con date fisse (09/2026, 12/2027) [F001], volume che cresce [F032],
mercato già validato da soldi veri (Series C di Finite State, ONEKEY con PwC, CRACI) [F012, F013, F002], risparmio
misurabile in ore. Rischi da verificare: il costo vero di un'ora di triage in UE; quanto Claude sbaglia sul kernel (un
falso negativo è grave); se i clienti accettano di mandare il codice/la configurazione fuori.

---

## Idea F2: analisi del rinnovo VMware + uscita parziale, pagata a percentuale del risparmio

**Cosa vendiamo e a chi:** un software che legge l'inventario vCenter del cliente (RVTools), calcola il livello di
licenza giusto per ogni cluster, i core fatturati in più dalla soglia di 16 core e il costo di spostare i cluster facili
su Proxmox/Hyper-V; venduto alle aziende medie (50-200 VM) prima del rinnovo Broadcom.

**Fatti letti:**
- Rinnovi Broadcom: +100-250% al primo passaggio, poi +7-7,5% l'anno; indice 100 (2022) -> 244 (2026) [F006].
  Casi pubblici: AT&T +1.050%, CISPE 800-1.500%; per le medie aziende +300-600% [F007]. 90% dei CIO valuta alternative
  (indagine commissionata da Rimini Street, parte interessata) [F005].
- Supporto generale di vSphere 8 fino a ottobre 2027 [F006]: altra scadenza 2027.
- Esempio CIIT Software (79 VM): VMware ~10.548 €/anno contro Proxmox Basic 1.770 €/anno, -83% [F007].

**(1) Chi lo vende già:** *Redress Compliance* fa esattamente la trattativa VMware "a prezzo fisso o al 25% di quanto ti
facciamo risparmiare", 500+ trattative l'anno, dichiara risparmio medio del 15% [F006]. Il loro metodo: scomporre il
bundle per cluster e rivedere la soglia dei core taglia il primo preventivo del 25-45%; uno studio di migrazione vale un
altro 10-20% [F006]. Strumenti di migrazione: AWS Transform ha un agente di migrazione VMware **gratis** [F019]; Proxmox
ha un import wizard, Nutanix Move, Red Hat MTV [F007]. Terze parti di supporto (Rimini Street) [F005].

**(2) In casa?** L'inventario si fa con RVTools e con lo strumento di conteggio di Broadcom (KB 313548) [F006]: la
parte di raccolta dati è gratuita e fattibile in casa. La migrazione: CIIT l'ha fatta da sola in alcuni mesi [F007].

**(3) Chi paga e quanto:** firma il CIO/CFO. Esempio di Redress: base 400.000 $/anno, primo preventivo 1.000.000 $,
dopo il lavoro 675.000 $ [F006] (esempio ipotetico del venditore). Per una media azienda come CIIT il risparmio annuo è
circa 8.800 € [F007]: il 25% sarebbe circa 2.200 € l'anno [deduzione, calcolo semplice: (10.548-1.770)x0,25].

**(4) Difendibile?** Debole. Il vantaggio di Redress è l'archivio dei prezzi di 500+ trattative (non lo abbiamo); la
raccolta dati è gratis; la migrazione è gratis (AWS) o quasi (Proxmox).

**Il modo diverso:** il modello di prezzo è già validato da Redress (25% del risparmio) [F006]. Noi saremmo la versione
solo-software per le aziende piccole/medie che un negoziatore umano non segue; il risparmio è misurabile (preventivo
prima/dopo, fattura VMware prima/dopo).

**Esito: candidato debole.** Mercato vero e modello di prezzo identico al nostro, ma: il valore per cliente medio è
piccolo (~2.200 €/anno nell'esempio CIIT) e il pezzo che vale (dati sui prezzi delle trattative) non lo possiamo
costruire senza clienti. Non lo scarto: l'obiezione è sul segmento, non sull'idea.

---

## Idea F3: prova di equivalenza (test) nelle migrazioni COBOL

**Cosa vendiamo e a chi:** un software che confronta in automatico l'uscita del vecchio programma COBOL e del nuovo (Java)
sugli stessi dati, per banche/assicurazioni che migrano dal mainframe.

**Fatti letti:** la traduzione ormai è gratis (AWS Transform per mainframe gratis dal 17/03/2026) [F019, F020]; AWS dice
che il test prende più di metà di tempo e risorse (numero del venditore) [F020]; nessun caso pubblico ha una
ripartizione dei costi per fase [F020]. Unum: app testabile in 3 mesi contro preventivi di 7 anni e 25 M$ [F020].

**(1) Chi lo vende già:** Google Dual Run (nato da Banco Santander) confronta l'uscita in produzione in parallelo [F020];
agenti di test di AWS (solo batch all'inizio) [F020]; Rocket (dichiara -50% tempo di test) [F020]; IBM Bob per Z [F020];
startup: Hypercubic 5,3 M$ seed, con una grande banca latinoamericana [F021]; Kodesage 6,6 M$ seed, on-premise,
genera anche test [F022]; integratori (Accenture, TCS, Deloitte) [F020].

**(2) In casa?** Anthropic stessa pubblica la guida per farlo con Claude Code [F023]; AWS pubblica un modello con
Claude Code [F020]. Quindi chi ha squadra lo fa con gli strumenti.

**(3) Chi paga e quanto:** banche e assicurazioni; i progetti valgono milioni [F020]. Dati veri sul costo del solo test:
non trovati.

**(4) Difendibile?** Il dato di prova (dati di produzione ripuliti) è del cliente e serve il suo personale mainframe per
estrarlo [F020]: per una persona sola, senza accesso, è difficile.

**Esito: candidato debole.** Il bisogno è vero e grande, ma i clienti sono banche (cicli lunghi, fiducia, accesso al
mainframe) e i grandi (Google, AWS) coprono già il pezzo. Da riguardare solo se troviamo un segmento piccolo (es.
COBOL su AS/400 o Micro Focus in aziende medie): non verificato.

---

## Idea F4: documenti e notifiche CRA per piccole aziende software

**Cosa vendiamo e a chi:** modelli, fascicolo tecnico e flusso di notifica 24/72 h per PMI che vendono software in UE.

**Fatti letti:** già venduto a 49-299 $/mese (CRA-Ready) [F003]; CRACI [F002]; Finite State per i grandi [F012].
ENISA: le PMI chiedono soprattutto modelli (73%) e aiuto economico (142 risposte), e l'ENISA raccomanda guide gratuite
"senza dover ricorrere a strumenti, supporto esterno o consulenti" [F041]. Costo di conformità stimato da 20.000 € a
oltre 500.000 € per prodotto (stima di un venditore, CRA Evidence, citata in F040).

**Esito: candidato debole.** Mercato vero, ma prezzo basso (decine di $/mese), risparmio poco misurabile, e l'ENISA
lavora a modelli gratuiti [F041]. Utile come pezzo aggiuntivo di F1 (il VEX e le motivazioni alimentano il fascicolo).

---

## Idea F5: fatturazione elettronica obbligatoria (Francia 2026-27, Belgio 2026)

**Fatti letti:** Belgio: Peppol obbligatorio B2B dal 01/01/2026, multe 1.500-5.000 €, tolleranza gennaio-marzo 2026
[F018]. Francia: dal 09/2026 tutte le aziende devono ricevere, dal 09/2027 le piccole devono anche emettere; 7 milioni
di aziende; le piattaforme costano da 6 a oltre 30 €/mese [F016].

**Esito: candidato debole.** Obbligo vero e mercato enorme, ma il prezzo per cliente è di pochi euro al mese [F016] e ci
sono già molte piattaforme: con un modello a percentuale del risparmio, il risparmio da dividere è minimo. Non scartato:
un angolo diverso (es. la riconciliazione automatica delle fatture ricevute nelle aziende medie) non l'ho cercato.

---

## Idea F6: migrazione del codice personalizzato SAP ECC -> S/4HANA

**Fatti letti:** fine manutenzione principale ECC a fine 2027, estesa a +2% fino al 2030 [F024, F025]; il 39% dei 35.000
clienti ECC non aveva ancora migrato a fine 2024 (Gartner, citato in F025); quasi il 60% dei progetti è in ritardo e
fuori budget (ISG) [F025]; circa metà dei clienti di lingua tedesca andrà oltre il 2027 [F024]. SAP stessa ha agenti per
convertire il codice ABAP (obiettivo -40% di lavoro) a consumo [F028]; altri: smartShift (pagina bloccata, F027).

**Esito: candidato debole.** Spesa enorme e scadenza vera, ma SAP vende già gli agenti, i clienti sono grandi e serve
accesso ai sistemi SAP: difficile per una persona sola. Da riguardare solo con un segmento preciso (non verificato).

---

## Idea F7: EU AI Act (sistemi ad alto rischio)

**Fatti letti:** con il Digital Omnibus gli obblighi per i sistemi ad alto rischio dell'Allegato III slittano dal
02/08/2026 al **02/12/2027**; quelli dell'Allegato I al 02/08/2028 [F034].

**Esito: candidato debole (poco studiato).** Non ho letto pagine di concorrenti né prezzi: non posso dire altro.

---

## Cosa non ho potuto verificare

- Prezzi di Finite State, ONEKEY, Vigiles, Cybellum: non pubblici (G2 bloccata, F030).
- Quante ore costa davvero triare una CVE del kernel in un'azienda europea: il numero 2-4 h e 84 $/h è di un venditore
  di AppSec USA (F035). Il calcolo di F1 è quindi un ordine di grandezza, non un dato.
- Quanto bene Claude decide "non rilevante" sulle CVE del kernel senza falsi negativi: nessun test fatto. Si potrebbe
  provare sui dati pubblici del CIP (valutazioni già fatte) [proposta, non fatta].
- NIS2: non ho letto fonti dirette (solo il numero di Pixee, venditore, F035).
- Fine supporto 2027 di altri software diffusi (oltre a vSphere 8 a ottobre 2027 [F006] e SAP ECC [F025]): non cercato.
- Numeri dei sondaggi (Rimini Street, ONEKEY, ProjectDiscovery) sono di aziende che vendono la soluzione.
