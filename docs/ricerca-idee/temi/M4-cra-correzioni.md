# M4 (giro 8, 13/12/2026 notte): candidato 2 del memo, correzioni del kernel (backport e rebase su BSP) fatte da agenti, per il CRA

**Cosa vendiamo e a chi (una riga):** ai produttori europei di dispositivi con Linux embedded costruito sul kernel del
fornitore del chip (NXP i.MX, ST STM32MP, Rockchip...), le correzioni delle CVE del kernel già portate nel loro albero
(backport e rebase fatti da agenti, compilati e provati nella loro CI, con la motivazione per il fascicolo CRA), riviste
e firmate da un loro ingegnere; pilot fisso, poi una quota del risparmio rispetto al preventivo che hanno già.

## Pagine

**Lette per intero, nuove (55):** M4002, M4004, M4009, M4010, M4011, M4012, M4013, M4015, M4016, M4017, M4018, M4019,
M4020, M4021, M4022, M4023, M4026, M4028, M4030, M4032, M4033, M4034, M4035, M4037, M4041, M4044, M4046, M4047, M4048,
M4049, M4052, M4053, M4054, M4055, M4056, M4057, M4059, M4061, M4062, M4063, M4064, M4065, M4066, M4068, M4069, M4070,
M4075, M4076, M4077, M4078, M4079, M4080, M4083, M4084, M4086. (M4085, LWN sull'uso degli LLM nella revisione del
kernel: articolo letto tutto, commenti solo in parte; non contata.)

**Fonti di partenza rilette per intero (2):** K5002 (Exein Analyzer), I5069 (scheda Exein del rivenditore francese).
**Totale contato: 57.**

Metodo di lettura: per le pagine HTML ho letto tutto il testo togliendo le righe corte dei menu ripetuti (filtro sulla
lunghezza), come in I5, K5 e F. I PDF sono letti uniti in un unico flusso di testo.

**Lette solo in parte (non contate):** M4005 (PortGPT su arXiv: letti introduzione, valutazione completa, limiti; non le
appendici), M4006 (MigGPT: letti introduzione, metodo, valutazione e analisi degli errori; non le appendici), M4007 (MIP,
FSE 2026: letti riassunto, introduzione e risultati RQ1), M4008 (BackportBench: solo introduzione e conclusioni; non è sul
kernel), M4003 (tesi del Politecnico di Torino: solo il sommario, non pertinente), M4038 (LWN: quasi solo commenti), M4067
(LWN settimanale: letto solo l'articolo su CIP), M4085 (vedi sopra), M4050 (Advantech: nessun prezzo nel testo).

**Doppie (scaricate, uguali a pagine già lette, non contate):** M4001 (= K5002), M4025 (= K5041), M4071 e M4073 (= K5051).

**Bloccate o vuote (18):** M4014, M4024, M4027, M4036, M4039, M4040, M4058, M4074 (403); M4029, M4031, M4042, M4045,
M4051, M4072, M4082 (404); M4043, M4060 (pagina vuota: era la documentazione Exein su Yocto), M4081 (forum Toradex, solo
JavaScript).

**Ricerche web usate:** 26 su 40.

**Calcolo:** `calcoli/M4_backport_numeri.py` (uscita `M4_backport_numeri.out`), rifatto da capo in awk
(`M4_backport_numeri.awk`, uscita `M4_backport_numeri_awk.out`): stessi numeri.

**Revisione gstack + revisore esterno: NON fatta** da questo ricercatore (non ho le skill gstack né un modo per lanciare
un'altra istanza di Claude). Va fatta dalla sessione principale prima di usare questo file.

---

## 0. In breve: cosa cambia rispetto al memo

1. **"AI-driven remediation" di Exein: nessuna prova pubblica che generi patch, né del kernel né dei pacchetti.** Tutte
   le pagine lette (Analyzer, piattaforma, scheda del rivenditore, lancio di Ray) parlano di "fix" dentro la pipeline ma
   lo descrivono come "automated remediation guidance" e "remediation steps" che "help developers ... implement fixes"
   [M4004, I5069]; Ray è una chat che dice "which vulnerabilities require immediate attention and how fixing a single
   issue might improve security across an entire product line" [M4002]. La pagina della documentazione su Yocto era vuota
   [M4060]. Il rischio del memo resta, ma non è più forte di prima.
2. **Nessuno dei venditori embedded letti genera patch del kernel con l'AI.** ONEKEY: l'AI scrive "suggested fixes" in
   prosa ("Recommend adding length checks") [M4018]; Finite State vende la *verifica* della correzione nel binario, non
   la correzione [M4030]; NetRise "AI-driven summaries ... to guide any actions" [M4057]; Wind River, Lynx, Canonical,
   Ezurio, Tria, Toradex fanno il backport con ingegneri [M4022, M4026, M4047, M4075, M4083, M4049].
3. **L'idea "agenti che fanno il backport e lo provano" è già un mercato pagato, ma fuori dal kernel embedded.** Root
   (agenti che fanno backport nei pacchetti Debian/Ubuntu/Alpine delle immagini container, 100+ patch al giorno validate
   da persone) è stata comprata da Aikido, si stima 70-100 M$ [M4009, M4010, M4012]; Seal Security fa backport su RHEL 6
   a fine vita, con un caso di locomotive [M4013]; Google mette patch di CodeMender nei rapporti OSS-Fuzz [M4086]. Prova
   la domanda e il metodo; nessuno di loro dichiara kernel di fornitori di chip.
4. **Il CIP si sta attrezzando con gli LLM:** gateway LLM proprio in funzione, accesso a Codex, revisione dei backport con
   LLM già usata da un manutentore ("it finds things that would have otherwise slipped through") [M4062, M4063]. Il CIP
   resta senza patch dei fornitori, ma il "rischio Lynx/Wind River" del memo va allargato: anche CIP e i produttori di
   moduli (Toradex, Tria, Ezurio) vendono già "build corrette + VEX" per le loro schede [M4049, M4083, M4075].
5. **Prezzi trovati (prima mancavano):** NXP/Timesys, webinar 2020: fare da sé costa 90.000 $/anno per 1 scheda,
   150.000 $ per 3, 215.000 $ per 5; il loro servizio 75.000 $/anno per 3 schede (25.000 $ a scheda, metà del fai-da-te),
   2 rilasci l'anno, 1 emergenza [M4044, numeri del venditore]. Tariffe pubbliche: SIGMA Chemnitz 112,5-395 €/ora per
   lavoro Yocto/kernel [M4069]; Canonical 2.400 $/giorno [M4047]; Ezurio fa i rilasci di sicurezza fuori calendario "under
   an NRE model" [M4075].
6. **Studi sui backport con LLM (2025-2026):** PortGPT 62% sui casi difficili, 9 su 18 accettati nel ramo 6.1, ma 2 su 18
   "directly cherry-pickable, exhibited regressions" [M4005]; MigGPT 74% sulla migrazione di patch fuori albero (RT, Raspberry
   Pi) in circa il 2% del tempo degli esperti [M4006]; Kroah-Hartman: delle 60 patch scritte da un LLM "two-thirds of the
   patches were right" [M4037]; Snyk: lo stesso modello fa 90,2% con un ciclo dedicato e 59,6% da solo [M4055]. Il 80%
   richiesto dal memo è nella fascia; "zero patch sbagliate che passano" non si ottiene dal modello, va ottenuto dal
   ciclo di prova e dalla revisione.

**Verdetto: regge con condizioni** (sezione 7), con due condizioni nuove: partire dalle schede NXP/ST più diffuse con la
libreria condivisa, e trovare il primo cliente tra chi ha già una CI con schede vere (o un produttore di moduli).

---

## Domande specifiche: cosa fa davvero la "remediation" di ognuno

| Chi | Cosa dice la pagina letta | Genera patch? Del kernel? |
|---|---|---|
| **Exein** | "AI-driven remediation runs directly inside Yocto and CI/CD pipelines, so you patch vulnerabilities without ever leaving the build" [K5002]; piattaforma: "finds and fixes vulnerabilities without leaving your build environment ... with automated remediation guidance" [M4004]; rivenditore: "prioritized and interactive remediation steps that ... Help developers discover issues and implement fixes" [I5069]; Ray: chat sui risultati [M4002]; "No source code required" [K5002] | **Non risulta.** Nessuna pagina dice che aggiorni ricette Yocto, scriva patch o tocchi il kernel. Documentazione Yocto vuota [M4060]. Cosa faccia in pratica: non verificabile senza prodotto (non lo so) |
| **ONEKEY** | L'LLM serve a riconoscere componenti, localizzare la funzione vulnerabile dalla descrizione della CVE e "providing a plain-language explanation for each issue with suggested fixes" [M4018]; AI Agent: domande in linguaggio naturale, "does not replace technical security analysis", roadmap in 4 fasi [M4017]; flusso: "Confirmed findings move into remediation with clear ownership and status" [M4020] | **No**: consiglio in prosa e tracciamento |
| **Finite State** | Servizio "remediation testing": confronta binario vulnerabile e corretto, "fix validation report" [M4030]; "agentic product security OS ... response remediation" (analista, M4032) | **No**: verifica la correzione fatta da altri |
| **NetRise** | ZeroLens: "AI-driven summaries of its findings to guide any actions needed to mitigate" [M4057] | **No** |
| **Cybellum** | Nessuna pagina nuova pertinente trovata (una ricerca); resta quanto in I5 (VM CoPilot) | non trovato |
| **RunSafe** | La ricerca non ha dato pagine RunSafe (solo TuxCare e altri) | non trovato |
| **Wind River** | "We backport, validate, and verify community-based patches"; correzioni per CVSS ≥ 7, patch d'emergenza e trimestrali, CI di Wind River notturna [M4022]; servizi gestiti "vulnerability scanning and remediation" [M4021]; Copy Fail: aggiornamento "in the next Hot Fix / RCPL" [M4023] | Sì, **a mano**, sul loro Linux e per i clienti del servizio; nessuna AI |
| **Lynx/Timesys** | Il backport è "a review and conflict-resolution discipline rather than a mechanical copy operation"; "The backport is treated as correct because it compiles" è un errore tipico; vende Embedded Board Farm per la prova [M4026, M4015]; servizio NXP 2020: "Rebase NXP patches (5000+)", 2 rilasci/anno [M4044] | Sì, **a mano**; nessuna AI |
| **Canonical** | Kernel su misura per la scheda, "When a security issue is fixed in Ubuntu, the fix will be tested on your board"; consulenza 2.400 $/giorno; SmartStart da 25.000 $ [M4047]; Livepatch su ARM64 da Ubuntu Core 26 [M4052] | Sì, sul **kernel Ubuntu** (non quello del fornitore); nessuna AI dichiarata. Un ricercatore Canonical è coautore di PortGPT, provato su kernel Ubuntu [M4005] |
| **Siemens/CIP** | 5 persone, 11 schede, 5 kernel SLTS; 1.000+ patch al mese riviste, ~2.000 CVE al mese sul 6.1 [M4067]; gateway LLM e Codex; revisione dei backport con LLM [M4062, M4063] | Sì, a mano, sul kernel CIP **senza** patch dei fornitori (K5065); AI per **rivedere**, non per scrivere |
| **Sonatype** | Agent P "upgrades components, validates changes, and resolves compatibility issues" [M4053] | Sì, ma **dipendenze applicative** (Maven, npm...), non kernel |
| **Snyk, Legit** | Agenti che aprono PR di aggiornamento delle dipendenze, con build, test e nuova scansione [M4055, M4056] | Dipendenze applicative |
| **Root (Aikido)** | 5 fasi: ricerca, piano (backport o aggiornamento), patch per la versione esatta, prova con test del pacchetto e test della CVE, firma con SBOM/VEX; SLA 30 giorni critici, 72 ore se KEV [M4010]; "All patches are human-validated", 100+ al giorno [M4009]; 15-40 minuti a patch, in oltre 4 casi su 5 "changes no code at all" [M4012] | **Sì, con agenti**, ma pacchetti delle distribuzioni nei container, non kernel |
| **Seal Security** | Seal OS: "automatically fix vulnerabilities" su RHEL, CentOS, Debian, Ubuntu, Alpine, anche bare metal; caso: backport su RHEL 6 per i controlli delle locomotive [M4013] | Sì, distribuzioni server; uso di AI non dichiarato nella pagina |
| **TuxCare** | KernelCare (patch del kernel senza riavvio), "Custom kernels built, patched, and maintained by TuxCare kernel engineers" [M4016, M4033] | Sì, kernel delle distribuzioni, a mano |
| **Google CodeMender** | 72 correzioni portate a monte in 6 mesi, ogni patch rivista da persone [M4059]; ora patch automatiche nei rapporti OSS-Fuzz per progetti C/C++ [M4086] | Sì, con agenti, sul **codice a monte**; non backport su kernel di fornitori |
| **Toradex (Torizon)** | Vulnerability Manager: "Torizon experts analyze the CVEs for you", VEX, "updated OS builds that address relevant CVEs" per Torizon OS [M4049] | Sì, a mano, solo sul loro OS e moduli |
| **Tria (Avnet)** | Tria CVE gratis ai clienti; SuperCare: monitoraggio settimanale, aggiornamenti LTS gestiti, test di regressione [M4083] | Sì, a mano, sui loro moduli |
| **Ezurio** | Rilasci di sicurezza fuori calendario "under an NRE model"; "Merge the code changes ... Ezurio can perform this as a paid service" [M4075] | Sì, a mano, a progetto |
| **Variscite** | Rilasci di riferimento come "starting point ... not as turnkey production images"; manutenzione su "selected branches" [M4076] | Lascia il lavoro al cliente |

**Chi vende patch generate da AI per firmware o kernel embedded:** dopo le ricerche (Exein, ONEKEY, Finite State,
NetRise, Cybellum, RunSafe, Wind River, Lynx, Canonical, CIP, Sonatype, ricerca generica "AI agent backport kernel BSP
embedded"), **nessuno trovato**. Il più vicino come metodo è Root/Aikido (container); il più vicino come mercato sono i
servizi a mano (Lynx, Wind River, Ezurio, Tria, Toradex).

---

## 1. Chi lo vende già (domanda 1)

Oltre a quanto in K5 (Lynx/Timesys, Wind River, ICS, Canonical, Collabora, CIP), nuovi:
- **Produttori di moduli che fanno il lavoro per le loro schede:** Toradex Torizon Vulnerability Manager (VEX + build
  corrette) [M4049]; Tria Embedded Kit + SuperCare (gestito, con test di regressione; un gateway industriale i.MX 9 ha
  la manutenzione "outsourced through SuperCare") [M4083]; Ezurio a NRE [M4075]; Kontron con KontronOS e "regular
  security updates" sui suoi box [M4077]; congatec con processo IEC 62443-4-1 e Ubuntu Pro [M4078]. Prezzi: non nel
  testo delle pagine (Torizon: tabella prezzi senza cifre nel testo scaricato, M4048).
- **Agenti di backport fuori dall'embedded:** Root/Aikido (acquisizione stimata 70-100 M$ da Calcalist, circa 25
  persone; 37,6 M$ raccolti) [M4012]; Seal Security [M4013]; Google CodeMender [M4059, M4086].
- **Prezzi pubblici del lavoro manuale:** vedi sezione 3.

**Perché i venditori embedded non usano ancora agenti per il backport (prove):** nessuna pagina lo dice. Indizi:
(a) la comunità del kernel è ancora a disagio con le patch scritte da LLM: a LSFMM 2026 "There was some quick mention of
soliciting patches from LLMs to fix all of these problems, but it seemed clear that there was a fair amount of discomfort
with that—at least for now" [M4085]; (b) sui driver serve il contesto dell'hardware: "it was dealing with hardware, so the
context is not just the code, but also the specifications" (Le Moal) [M4085]; (c) i servizi sono pagati a canone con
board farm (Lynx, Wind River) [M4022, M4026]. **Non è perché manchino i soldi:** i clienti pagano 25.000 $ a scheda
l'anno per due rilasci [M4044].

## 2. I clienti se lo fanno in casa? (domanda 2)

- **I grandi sì, e con LLM:** Microsoft (agenti di backport, 50% → 80% con ciclo compila-e-prova) e AWS (5-10% decisioni
  problematiche) [M4035, I5007]; Huawei come partner industriale di MIP (72,7% su Linux) [M4007]; Canonical coautore di
  PortGPT [M4005]; CIP con gateway LLM [M4063]; la Yocto/OE discute che "4 years is too long for patch backports in age
  of AI vulnerability search and CRA" [M4084].
- **I piccoli no, e sono indietro:** un utente ST scrive che lo stack Yocto di ST (Scarthgap) ha 632 CVE note contro 13
  del master Yocto, e chiede come vendere sotto il CRA [M4080, messaggio di un utente, non verificato]; FOSDEM 2026:
  "Vendors are years (literally) behind upstream ... Device vendors depend on BSP vendors ... Consequence: no security
  updates" [M4079]; i backport delle LTS Yocto sono "entirely ad hoc volunteer work ... simply lack of people" [M4084];
  Variscite lascia la manutenzione al cliente [M4076].
- **Rifarlo da sé con strumenti aperti:** MigGPT ha codice e dati pubblici su GitHub [M4006]; Sashiko si installa in
  "roughly five minutes" [M4085]. Quindi un'azienda con un esperto può provarci; quelle senza esperto no (K5047, K5014).

## 3. Chi paga e quanto (domanda 3; calcolo `calcoli/M4_backport_numeri.py` e `.awk`)

- **Chi firma:** invariato rispetto a K5 (responsabile tecnico di sicurezza; la dichiarazione CE la qualità) [K5019].
- **Quanto spendono (numeri del venditore NXP/Timesys, 2020) [M4044]:** fai-da-te 90.000 $ (1 scheda), 150.000 $
  (3 schede), 215.000 $ (5 schede) l'anno, cioè 90.000 / 50.000 / 43.000 $ a scheda; voci: monitoraggio 20-30 k$,
  "Finding & Applying Patches" 38-60 k$, test di 2 rilasci 32-120 k$. Servizio Timesys: 75.000 $ per 3 schede = 25.000 $
  a scheda, il 50% del fai-da-te. È lo stesso ordine del "meno di metà di un ingegnere junior" di K5051.
- **Tariffe orarie pubbliche:** SIGMA Chemnitz, lavoro Yocto/kernel: 395 €/ora a 4 ore, 112,5 €/ora a 512 ore [M4069];
  Canonical 2.400 $/giorno (300 $/ora con giornata da 8 ore, ipotesi) [M4047]. Creare un BSP (per RTOS) 20.000-100.000 $
  [M4068].
- **Costo del modello per noi [deduzione, ipotesi dichiarate]:** 460-1.750 CVE l'anno per configurazione (calcolo I5),
  10-50% che chiedono una patch (ipotesi), 0,19 $ a patch (PortGPT [M4005]) fino a 10 volte tanto (ipotesi per un ciclo
  più lungo): **9-1.662 $ l'anno per configurazione**, cioè 0,03-6,7% del prezzo Timesys per scheda. Non conta il costo
  delle build (non misurato).
- **Valore per un cliente tipo [deduzione]:** cliente con 3 schede NXP: oggi 150.000 $/anno fatti in casa o 75.000 $ con
  il servizio, per 2 rilasci l'anno. Il nostro riferimento di prezzo è il preventivo del servizio (75.000 $), non il
  fai-da-te; il "di più" che vendiamo è la cadenza (a ogni CVE invece di 2 volte l'anno).

## 4. Difendibile contro "lo rifaccio con Claude e open source"? (domanda 4)

**Più debole di quanto scritto nel memo.** Contro: i metodi sono pubblici e in parte con codice (PortGPT, MigGPT, MIP)
[M4005-M4007]; Sashiko è aperto [M4085]; il CIP ha già un gateway LLM [M4063]; Snyk mostra che un ciclo dedicato vale
+30 punti sullo stesso modello (90,2% contro 59,6%) [M4055], quindi il ciclo si costruisce, ma lo può costruire chiunque.
Cosa non si copia in fretta [deduzione]: (1) la libreria per BSP del fornitore (le 5.000+ patch NXP da riportare sono le
stesse per tutti i clienti i.MX [M4044]); (2) i numeri di qualità misurati in pubblico; (3) l'integrazione nella CI e nel
banco prova del cliente; (4) la fiducia: per ora la comunità diffida delle patch scritte da LLM [M4085], e chi firma è
l'ingegnere del cliente.

## 5. Domande da investitore (domanda 5)

- *Perché noi e non Exein/ONEKEY/Finite State?* Le loro pagine danno consigli, priorità e verifica, non la patch del
  kernel [M4004, M4018, M4030]. Siamo un'aggiunta a loro (prendiamo i loro risultati e consegniamo la patch).
- *Perché noi e non Lynx, Wind River, Toradex, Tria?* Fanno lo stesso a mano, 2-4 volte l'anno e per CVSS ≥ 7 [M4022,
  M4044]; noi a ogni CVE, a prezzo legato al preventivo. Toradex e Tria lo fanno solo sui loro moduli.
- *Perché noi e non Root/Aikido?* Root fa pacchetti delle distribuzioni nei container [M4010]; il kernel del fornitore di
  chip con i suoi driver e il banco prova del cliente sono un altro lavoro. **Rischio:** è il più vicino nel metodo e ha
  soldi (Aikido).
- *Metodo diverso (stile Olix):* stesso mercato e stessi soldi del servizio di manutenzione BSP, ma agenti con ciclo
  compila-prova-rivedi, cadenza a evento, libreria condivisa per famiglia di chip, e la prova nella CI del cliente.

## 6. Cosa va testato (domanda 6)

1. **Rifare un rebase pubblico NXP o ST** (ramo del fornitore su un LTS nuovo) e confrontarlo con quello fatto da NXP/ST:
   conflitti risolti, build, semantica, minuti di revisione. È il caso MigGPT ma sui driver del chip. Costo: chiamate API
   (serve il sì di Mirko).
2. **Backport di CVE già risolte a mano** (CIP, rami 6.1/6.6 dei fornitori), misurando apposta le patch "applicabili ma
   sbagliate": PortGPT ne ha 2 su 18 [M4005]; Kroah-Hartman un terzo sbagliate [M4037]. Obiettivo: ciò che passa il ciclo
   deve avere zero errori trovati dalla revisione umana sul campione.
3. **Prova senza hardware:** build + QEMU + kselftest; dichiarare cosa non si prova senza scheda (driver del chip).
4. **Domande a 3-5 clienti o produttori di moduli** (serve il sì di Mirko): pagano oggi Timesys/Ezurio/Tria? Hanno una CI
   con schede (LAVA, labgrid, Linaro LAA [M4064])?

**Primo cliente realistico e con che CI [deduzione dalle fonti, nessun nome verificato]:**
- *Profilo A:* produttore europeo medio (decine di ingegneri) su NXP i.MX8M/i.MX9 o ST STM32MP con il BSP del fornitore
  in Yocto, che ha già **una pipeline GitLab con schede vere** (LAVA o labgrid, o la Linaro LAA "Put your board directly
  into a GitLab pipeline" [M4064]) e che paga o ha un preventivo da Timesys/Ezurio/Tria. Con questi la prova su hardware
  la fa la sua CI (vincolo "niente hardware" rispettato).
- *Profilo B:* **un produttore di moduli** che deve mantenere molti BSP e li prova già in automatico ("validated on
  Variscite evaluation kits through automated and hands-on testing" [M4076]; Tria "weekly tests across supported hardware
  running through a CI pipeline" [M4083]). Ha la board farm; una correzione serve a tutti i suoi clienti. Contro: Toradex e
  Tria hanno già una squadra che lo fa [M4049, M4083].
- Non trovato: un nome di azienda italiana con CI su schede dichiarata in pubblico (la pagina SECO era bloccata, M4074).

## 7. Verdetto (domanda 7): **regge con condizioni**

Non cade: lavoro caro e pagato (25.000 $ a scheda l'anno per 2 rilasci [M4044]), fornitori anni indietro [M4079, M4080],
nessun venditore embedded che scriva patch del kernel con agenti (sezione "Domande specifiche"), metodo provato fuori
dall'embedded con soldi veri (Root/Aikido [M4012]) e dentro i grandi (Microsoft, AWS [M4035]).

Condizioni (rispetto al memo, aggiornate):
1. **Qualità:** fascia degli studi 50-80% di backport giusti (PortGPT 62%, MigGPT 74%, Microsoft 80%) [M4005, M4006,
   M4035]: l'obiettivo dell'80% del memo è al bordo alto ma raggiungibile con il ciclo di prova; "zero patch sbagliate che
   passano" deve venire dalla prova e dalla revisione, perché il modello da solo ne sbaglia un terzo [M4037].
2. **Primo cliente con CI e schede**, oppure un produttore di moduli (sezione 6).
3. **Prezzo contro il preventivo** Timesys/Ezurio/Tria (decisione di Mirko).
4. **Velocità contro chi si muove:** CIP (gateway LLM), Root/Aikido, Canonical (coautore PortGPT): se uno di loro porta
   gli agenti sui kernel dei fornitori, il vantaggio si riduce alla libreria per chip e al prezzo.
5. **Firma del cliente** (invariata).

## Cosa non ho potuto verificare

- Cosa fa in pratica la "AI-driven remediation" di Exein: cercato in 4 pagine Exein e nella documentazione (vuota,
  M4060); il dato pubblico non esiste. Si sa solo provando il prodotto (costa, serve il sì).
- Cybellum e RunSafe: nessuna pagina pertinente trovata con una ricerca ciascuno.
- Prezzi di Torizon, Tria SuperCare, Ezurio NRE, Wind River, Lynx oggi: non nel testo delle pagine. L'unico listino
  completo è NXP/Timesys del 2020 [M4044] (numeri del venditore, vecchi di 6 anni).
- I 632 CVE dello stack ST [M4080]: messaggio di un utente, non controllato.
- La cifra di acquisto di Root (70-100 M$) è una stima di Calcalist riportata da TNW [M4012].
- Il costo delle build per la nostra prova e il tempo di revisione di un ingegnere per patch: nessuna misura pubblica sul
  kernel embedded.
- Il nome di un primo cliente: non cercato oltre le pagine pubbliche (contattare aziende richiede il sì di Mirko).
