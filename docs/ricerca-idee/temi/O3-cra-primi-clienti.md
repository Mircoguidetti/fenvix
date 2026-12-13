# O3 (giro 10, 13-14/12/2026 notte): candidato 2, correzioni del kernel per il CRA: primi clienti, età dei BSP, CVE da portare, testo del CRA, strumenti aperti

**Cosa vendiamo e a chi (una riga):** ai produttori europei (e italiani) di dispositivi con Linux embedded sul kernel del
fornitore del chip (NXP i.MX, ST STM32MP, TI Sitara, Rockchip), le correzioni di sicurezza del kernel portate nel loro
albero (merge delle stable e backport fatti da agenti, compilati e provati nella loro CI), firmate da un loro ingegnere;
pilot fisso, poi quota del risparmio rispetto al preventivo che hanno già. Ogni numero fuori da questa riga non conta.

## Pagine

**Lette per intero, nuove (28):** O3001 (PortGPT, repo: README e LICENSE), O3002 (MigGPT, repo), O3003 (BackportBench,
repo), O3004 (FixMorph, repo), O3005 (kernel.org, rami longterm), O3006 (documentazione CVE del kernel), O3007 (CRA,
pagina della Commissione sulla segnalazione), O3008 (CRA, pagina della Commissione), O3009 (notizia guida C(2026) 6013),
O3010 (pagina FAQ CRA), O3014 (DAVE, case histories), O3015 (DAVE, CRA assessment), O3016 (DAVE, manutenzione BSP),
O3017 (DAVE, servizi cyber), O3019 (EXOR, gestione vulnerabilità), O3020 (EXOR, cybersecurity), O3021 (PHYTEC,
referenze clienti), O3022 (PHYTEC, workshop CRA), O3023 (Linutronix, aggiornamenti), O3024 (Amarula, sicurezza),
O3025 (Amarula, offerte di lavoro), O3026 (Pengutronix, lavoro), O3028 (labgrid, documentazione), O3029 (LAVA),
O3031 (bacheca lavoro Yocto), O3032 (consulenti registrati Yocto), O3033 (PHYTEC, cybersecurity e pacchetti),
O3037 (DAVE, chi siamo).
**Fonti di partenza rilette per intero (1):** M4080 (comunità ST). **Totale contato: 29.**

**Lette solo in parte (non contate):** O3013 (FAQ CRA della Commissione v1.4 del 4/9/2026, 24.700 parole: lette per
intero le sezioni 4.1.6, 4.2.2, 4.2.3, 4.3 tutta, 4.4.1, 4.5 tutta, 5 tutta, 7.1, 7.2); O3011 (guida C(2026) 6013,
41.000 parole: cercati "linux", "kernel", "backport", "chip"; nessun passaggio sul kernel); O3012 (versione PDF più
vecchia delle stesse FAQ, solo intestazione); I5001 (testo del CRA, già salvato: riletti art. 64(2) e art. 71(2));
M4079 (FOSDEM 2026, rilette le prime 10 slide).

**Bloccate, vuote o fuori tema (6):** O3018 (membri CIP: elenco caricato via JavaScript, vuoto), O3027 (membri Yocto:
loghi senza testo), O3030 (clienti Amarula: loghi senza testo), O3034 (Airtame: l'annuncio non c'è più), O3035
(grossenbacher.ch è un'altra azienda), O3036 (LinkedIn, 404). Le pagine web GitHub dei repo davano 403: README e
LICENSE letti con `git clone` e salvati in O3001-O3004 (nella testa del file c'è scritto).

**Dati primari (non pagine):** O3039 = registro dei comandi git sui kernel dei fornitori (versioni e date dei tag);
repository della CNA del kernel `vulns.git` (commit 0aa7ab52 del 10/12/2026), usato dal calcolo.

**Ricerche web usate: 0 su 40.** La prima ricerca è stata rifiutata: il tetto condiviso della sessione (200) era già
finito. Come dicono le istruzioni, ho continuato solo con indirizzi noti, link dentro le pagine e `git`.

**Calcolo:** `calcoli/O3_cve_rami.py` (uscita `O3_cve_rami.out`, dai JSON CVE) rifatto in
`calcoli/O3_cve_rami.awk` (uscita `O3_cve_rami_awk.out`, dai file `.dyad`); date in `O3_cve_date.txt`, metodo e
controllo in `O3_cve_date.meta`. I due modi differiscono di circa l'1% (motivo spiegato nel `.meta`).

**Revisione gstack + revisore esterno: NON fatta** da questo ricercatore (non ho la skill né il modo di lanciare un
revisore); va fatta dalla sessione principale prima di usare il file.

---

## 0. In breve: cosa cambia rispetto al memo

1. **Il ritardo dei BSP si misura, e il problema è diverso da quello scritto nel memo.** I fornitori non restano
   "anni indietro" come versione principale: NXP è già su 6.18, TI su 6.18.63 [O3039]. Il problema è che **ogni ramo
   del fornitore si ferma dopo circa un anno**, mentre il prodotto resta in vendita. NXP 6.6: primo tag a febbraio
   2024, base stable ferma a 6.6.52 da novembre 2024, ultimo tag a novembre 2025; NXP 6.12: quattro tag da marzo a
   novembre 2025, poi più niente [O3039]. Oggi chi è rimasto su NXP 6.12 ha **72 rilasci stable in arretrato**, chi è su
   NXP 6.6 ne ha **112**, chi è su NXP 6.1.55 (base del kit i.MX9 di DAVE, O3016) ne ha **139** [calcolo O3].
2. **Quante CVE del kernel restano da portare in un anno (1/12/2025-30/11/2026, dati della CNA del kernel, due modi):**
   11.097 CVE pubblicate; un BSP NXP fermo a 6.12.49 ne ha **8.097** che lo toccano (7.881 corrette nella stable
   6.12 dopo il .49, 216 senza nessuna correzione stable nel ramo). Dopo il filtro della configurazione (resta il
   10-30% [I5051, I5007]): **circa 810-2.430 l'anno**, di cui **22-65 senza correzione stable** (backport a mano o
   giudizio documentato). Un BSP fresco (TI 12.02.00.07, 6.18.63) ne ha 1.064 prima del filtro [calcolo O3].
3. **I rami LTS finiscono proprio quando parte il CRA:** 6.1 e 6.6 hanno fine prevista a "Dec, 2027" [O3005], cioè il
   mese in cui il CRA si applica (11/12/2027 [I5001 art. 71(2)]); 6.12 e 6.18 a dicembre 2028 [O3005]. Il CRA chiede
   almeno 5 anni di supporto [O3013, art. 13(8)]. Dopo la fine del ramo la CNA del kernel non assegna più CVE e le
   stable non portano più correzioni [O3006]: il lavoro resta tutto al produttore.
4. **La Commissione scrive nero su bianco che il produttore deve fare la patch da sé quando il componente non è più
   supportato** ("developing a patch autonomously" [O3013, FAQ 4.3.7]; "developing by itself a patch (for example,
   where the component is open source component)" [O3013, FAQ 4.3.6]). Ma scrive anche che **non serve correggere
   tutte le vulnerabilità**: si decide in base al rischio [O3013, FAQ 4.3.1]. Il lavoro vero è "correggere quelle che
   contano, documentare le altre".
5. **Nomi pubblici di produttori su questi chip (Europa e Italia):** EXOR International (Verona, HMI su i.MX8, ente
   "importante" NIS2, certificata IEC 62443-4-1 a luglio 2025) [O3020, O3019]; i clienti di PHYTEC (Bender, IVU,
   Nextsense, ABL, beh.digital, Dialunox, Thermoplan, iNOEX, Belimo, myStromer, GESAS) [O3021]; Engicam e Axelera
   (progetti Amarula su i.MX8M Mini e RK3588) [O3024]; offerte "BSP & Yocto" di Grossenbacher Systeme AG (Svizzera),
   Elistair (Francia), Airtame (Danimarca), PHIOS (Liechtenstein), Luxonis (Repubblica Ceca) [O3031]. Quanti sono in
   tutto: il dato non esiste (vedi domanda 3).
6. **Concorrenti nuovi, a monte dei clienti: i produttori di moduli vendono già "manutenzione del BSP" per il CRA.**
   DAVE (Italia): "long-term BSP maintenance", "Automated tests on real hardware (Hardware-In-the-Loop)", board farm
   ToloMEO [O3015]; PHYTEC: pacchetto "Full CVE Service analysis and resolution", "LTS Maintenance", "Nighty Builds
   fully tested with your device", a ore [O3033]. Nessuno dei due dice di usare agenti.
7. **Strumenti aperti per il backport:** PortGPT (MIT, IEEE S&P 2026, usa OpenAI o Azure) [O3001]; FixMorph (MIT,
   ISSTA 2021, kernel Linux, "alpha-quality") [O3004]; BackportBench (MIT, ma su PyPI/Maven/npm, non kernel) [O3003];
   **MigGPT senza licenza** nel repository (nessun file LICENSE) [O3002]: senza licenza non si può riusare il codice.

**Verdetto: regge con condizioni** (sezione 7). Cambia la forma del prodotto: prima "merge delle stable sul ramo del
fornitore, continuo", poi i backport delle poche senza correzione stable; e il primo canale probabile sono i produttori
di moduli (DAVE, PHYTEC), che sono anche il concorrente più vicino.

---

## Domande specifiche

### A. Chi sono i produttori (Europa e Italia) e quanti sono

**Nomi trovati in pagine pubbliche** (nessuno contattato):

| Chi | Paese | Chip | Cosa dice la pagina | Fonte |
|---|---|---|---|---|
| EXOR International S.p.A. | Italia (Verona) | NXP i.MX8 | "Hardware, BSP, and system settings designed to reduce exposure"; certificazione IEC 62443-4-2 avviata "for selected i.MX8-based platforms"; registrata ad ACN "as an important entity" NIS2; pagina "Security notifications for users (EU Cyber Resilience Act)" aggiornata il 17/9/2026 | O3020, O3019 |
| DAVE Embedded Systems (Dave S.r.l.) | Italia (Porcia, PN), dal 1998 | NXP i.MX6/8/9/95, ST MP1, TI AM335x/AM62x, AMD Zynq | fa SOM e servizi; "Each DESK release is based on the official BSP provided by the SoC vendor (e.g., NXP)"; "DESK-MX9-L using rel_imx_6.1.55_2.2.0 as its base"; vende "long-term BSP maintenance" e test su hardware vero | O3016, O3015, O3037 |
| Clienti di DAVE (senza nome) | Italia e altri | i.MX, Zynq | case history anonime: stampanti industriali, materiale rotabile, PLC IEC 61131, ECG, laser terapia, forni professionali, distributori automatici, macchine per segnaletica stradale, gru portuali | O3014 |
| Bender, IVU, Nextsense, ABL, beh.digital, Dialunox, Thermoplan, iNOEX, Belimo, myStromer, GESAS | Germania, Svizzera, altri | phyCORE i.MX6, i.MX6UL, i.MX8 | referenze di PHYTEC; es. "migration from the i.MX 6 to the i.MX 8" (Bender), "phyCORE-i.MX 6UL" (myStromer), "phyCORE i.MX 6" (Thermoplan) | O3021 |
| Engicam (CTouch 2.0), Axelera (Voyager BSP) | Italia, Paesi Bassi | i.MX8M Mini, RK3588 | lavori di secure boot fatti da Amarula Solutions (Carpi, MO) | O3024 |
| Grossenbacher Systeme AG, Elistair, Airtame, PHIOS AG, Luxonis | CH, FR, DK, LI, CZ | non scritto | offerte di lavoro "Embedded Linux Engineer – BSP & Yocto", "Linux embarqué (Yocto)", "Yocto/Linux Platform Engineer" (la bacheca dà giorno e mese, non l'anno) | O3031 |

**Chi fa CI su schede vere:** labgrid (Pengutronix) e LAVA (Linaro) sono gli strumenti aperti; LAVA è usato da
KernelCI e LKFT [O3029]; labgrid ha rilasci fino al 26.0.1 del 14/10/2026 [O3028]. DAVE e PHYTEC dichiarano test
automatici su hardware dei loro moduli [O3015, O3033]. **Nessun produttore finale** dichiara in pubblico, nelle pagine
lette, di usare LAVA o labgrid: non trovato (le ricerche erano finite).

**Quanti e quanto grandi:** il numero di produttori europei con BSP del fornitore non esiste in nessuna fonte letta
(cercato qui nei membri CIP e Yocto, pagine vuote [O3018, O3027]; prima in I5037, K5011, K5014, K5013, K5019 da K5).
Resta la stima K5: 1.600-9.700 BSP nell'UE, 200-1.200 in Italia [K5, ipotesi dichiarate]. Dimensione: le pagine lette
danno solo il capitale sociale (EXOR 3.895.400 € [O3019]; DAVE 10.400 € [O3037]); addetti e fatturato **non trovati**.
I 67 consulenti registrati Yocto (contati nella pagina) sono per lo più piccoli studi o liberi professionisti, molti europei, quasi tutti con il servizio "Board Support Package" [O3032]
[deduzione: il mercato del lavoro BSP è frammentato, servito da piccoli].

### B. Quanto è vecchio il kernel dei BSP oggi (dati git, O3039; calcolo O3)

| BSP | Base stable | Ultimo rilascio del fornitore | Rilasci stable in arretrato al 6/12/2026 |
|---|---|---|---|
| NXP lf-6.18.54-2.2.0 | 6.18.54 | 26/11/2026 | 13 |
| NXP lf-6.12.49-2.2.0 (ultimo del ramo 6.12) | 6.12.49 | 21/11/2025 | 72 |
| NXP lf-6.6.52-2.2.2 (ultimo del ramo 6.6) | 6.6.52 (ferma da 11/2024) | 26/11/2025 | 112 |
| NXP lf-6.1.y = rel_imx_6.1.55 (base del kit i.MX9 di DAVE) | 6.1.55 | non letto | 139 |
| ST v6.18-stm32mp-r1 | 6.18.37 | 23/10/2026 | 30 |
| ST v6.6-stm32mp-r3.1 | 6.6.129 | 1/6/2026 | 35 |
| TI 12.02.00.07 | 6.18.63 | 19/11/2026 | 4 |
| Rockchip develop-6.12 | 6.12.69 | 29/6/2026 | 52 |
| Rockchip develop-6.6 | 6.6.89 | 1/9/2025 | 75 |

[deduzione dalle date dei tag] NXP rilascia un BSP ogni circa 3 mesi e tiene un ramo del kernel per circa 9-12 mesi
(6.12: da marzo a novembre 2025; 6.6: da febbraio 2024 a novembre 2025, con la base stable ferma a 6.6.52 nell'ultimo
anno). Non ho verificato se NXP offra a pagamento un supporto più lungo per i rami vecchi (non c'è nelle pagine lette).

### C. Quante CVE del kernel restano da portare in un anno (calcolo in due modi)

Fonte dei dati: repository della CNA del kernel (file JSON CVE 5 e file `.dyad` di ogni CVE). Data di pubblicazione =
primo commit che aggiunge il file; controllo: il 15/8/2026 risultano 848 CVE, lo stesso numero di I5007.

| Ramo | Toccate e corrette nel ramo (JSON / dyad) | Toccate e senza correzione nel ramo (JSON / dyad) |
|---|---|---|
| 5.10 (fine 12/2026) | 3.810 / 3.837 | 1.293 / 1.300 |
| 5.15 (fine 12/2026) | 4.606 / 4.651 | 1.355 / 1.361 |
| 6.1 | 6.396 / 6.479 | 384 / 390 |
| 6.6 | 6.750 / 6.824 | 265 / 271 |
| 6.12 | 7.883 / 7.980 | 216 / 216 |
| 6.18 | 9.088 / 9.184 | 113 / 110 |

Totale nella finestra: 11.097 CVE in entrambi i modi. Il modo dyad vede in più 16-98 CVE per ramo entrate con un
backport stable e mai corrette [O3_cve_rami_awk.out].

**Per un BSP fermo** (calcolo, modo JSON; il modo awk dà valori entro l'1,5%): NXP 6.12.49 → 8.097 da portare
(810-2.429 dopo il filtro, 22-65 senza correzione stable); NXP 6.6.52 → 7.014 (701-2.104; 26-80); NXP 6.1.55 →
6.261 (626-1.878; 38-115); ST 6.6.129 → 6.319 (632-1.896; 26-80); TI 6.18.63 → 1.064 (106-319; 11-34).

Come si leggono [deduzione]: (a) le CVE "corrette nel ramo" arrivano unendo le stable sul ramo del fornitore: è un
merge, non un backport, ma con 72-139 rilasci di arretrato e migliaia di patch del fornitore sopra (6.659 su NXP
4.14.98 [K5047]) i conflitti sono il lavoro; la CNA stessa consiglia "take all released kernel changes ... and not as
individual cherry-picked changes" [O3006]. (b) Le "senza correzione nel ramo" sono il backport vero: 22-115 l'anno per
configurazione dopo il filtro. (c) Le vulnerabilità nei driver del fornitore che non sono in mainline **non ricevono
CVE dalla CNA del kernel** ("must be asked for from that Linux distribution itself" [O3006]): nessuno le conta.
(d) Il filtro 10-30% viene da CIP e AWS [I5051, I5007], non è misurato su questi BSP.

### D. Cosa chiede il CRA sulle correzioni (testo)

- **Date:** "This Regulation shall apply from 11 December 2027. However, Article 14 shall apply from 11 September
  2026" [I5001, art. 71(2)]; "As of 11 September 2026, manufacturers are required to report actively exploited
  vulnerabilities and severe incidents" [O3007]; preavviso entro 24 ore, notifica entro 72 ore, rapporto finale "no
  later than 14 days after a corrective measure is available" [O3007]; la piattaforma unica ENISA è "operational as of
  11 September 2026" [O3007]. La segnalazione vale anche per i prodotti già venduti prima del 2027 [O3013, FAQ 5.3].
- **Obbligo di correggere:** "address and remediate vulnerabilities without delay, including by providing security
  updates; where technically feasible, new security updates shall be provided separately from functionality updates"
  [Allegato I, parte II, punto 2, citato in O3013 FAQ 4.3.5]; aggiornamenti "disseminated without delay and ... free of
  charge" [Allegato I, parte II, punto 8, in O3013 FAQ 4.3.3].
- **Ma non tutte:** "The CRA does not require manufacturers to provide a patch for all vulnerabilities that are
  discovered during a product's support period" [O3013, FAQ 4.3.1]; alla vendita, niente vulnerabilità "known
  exploitable", non "tutte" [O3013, FAQ 4.2.2]. Il messaggio di un utente ST che crede vietate tutte le CVE note
  (632 nello stack ST [M4080]) è sbagliato su questo punto.
- **Componenti senza supporto:** il produttore deve rimediare "by switching out the integrated component or developing
  a patch autonomously" [O3013, FAQ 4.3.7]; "developing by itself a patch (for example, where the component is open
  source component)" e condividerla con chi mantiene il componente (art. 13(6)) [O3013, FAQ 4.3.6].
- **Durata:** "the support period shall be at least five years" [art. 13(8), O3013 FAQ 4.5.2]; più lunga per prodotti
  industriali, che "are often in use for significantly longer periods" [considerando 60, O3013 FAQ 4.5.2]; tra i criteri
  "the support periods of integrated components" [art. 13(8), O3013 FAQ 4.5.1].
- **Prodotti in produzione:** un tipo progettato prima del 2027 non si può più immettere sul mercato dopo l'11/12/2027
  se non è conforme [O3013, FAQ 7.2].
- **Multe:** fino a 15 M€ o 2,5% del fatturato mondiale per gli art. 13 e 14 e l'Allegato I [I5001, art. 64(2)].
- La guida della Commissione C(2026) 6013 del 27/7/2026 non ha passaggi sul kernel o sui BSP (cercato) [O3011, O3008].

### E. Strumenti aperti per il backport automatico

| Strumento | Cosa fa | Licenza | Stato | Fonte |
|---|---|---|---|---|
| PortGPT | backport con LLM; tag `sp26-submission` per IEEE S&P 2026; chiavi OpenAI o Azure; esempi su libtiff; "results are analyzed for correctness manually" | MIT | ultimo commit 27/2/2026 | O3001 |
| MigGPT | migrazione di patch fuori albero del kernel (NeurIPS 2025), 74,07%; chiave OpenAI in `utils.py`; 135 casi di prova | **nessuna licenza** nel repo | ultimo commit 30/11/2025 | O3002 |
| FixMorph | backport di patch C da mainline a versioni vecchie, "can backport bug-fixing patches in large/complex source bases such as the Linux Kernel"; LLVM/Clang 17; "alpha-quality software"; limite sugli `#ifdef` | MIT | ultimo commit 9/4/2025 | O3004 |
| BackportBench | banco di prova, 202 casi PyPI/Maven/npm (non kernel) | MIT | ultimo commit 24/4/2026 | O3003 |
| Sashiko | revisione delle patch con LLM, non backport | non verificata qui | — | M4085 (da M4) |

TSBPORT, PPatHF, Mystique e SkyPort compaiono negli articoli già salvati (M4005, M4006) ma non ho trovato e letto i
loro repository (ricerche finite): licenza **non verificata**.

---

## Le domande 1-7 di `istruzioni-giro4.md`

### Avvocato del diavolo (prove che lo fanno cadere)

1. **I fornitori di moduli lo vendono già, con la board farm che noi non abbiamo.** DAVE: "long-term BSP maintenance,
   including: Kernel, bootloader, and distribution updates", "Automated tests on real hardware" [O3015]; PHYTEC:
   "Full CVE Service analysis and resolution", "LTS Maintenance", build notturne "Fully tested with your device"
   [O3033]. Il cliente di un modulo DAVE o PHYTEC ha già un fornitore che sa fare il lavoro sul suo hardware.
2. **La correzione giusta è quasi sempre "prendi tutta la stable", non il backport fine.** La CNA lo scrive [O3006] e
   7.881 delle 8.097 CVE di un BSP NXP 6.12 fermo sono già corrette nella stable [calcolo O3]: il grosso del lavoro è
   un merge ripetuto, dove il vantaggio di un agente è minore che nel backport.
3. **Il CRA non obbliga a correggere tutto** [O3013, FAQ 4.3.1]: chi fa bene il giudizio (triage + VEX, già venduto da
   Finite State, Exein [K5]) può ridurre molto il numero di patch, e quindi il valore della correzione.
4. **I BSP nuovi sono abbastanza freschi:** TI a 4 rilasci dalla stable, NXP 6.18 a 13 [O3039]. Chi aggiorna il BSP
   ogni anno ha poco arretrato; il dolore c'è solo per chi resta fermo.
5. **Strumenti aperti e gratuiti** (PortGPT, FixMorph con licenza MIT [O3001, O3004]): un'azienda con un esperto può
   costruirsi il ciclo.
6. **Nessun numero sul mercato:** quanti produttori e quanto grandi non si sa (sezione A).

### Difensore (prove che lo tengono in piedi)

1. **Il CRA impone 5 anni o più e i rami finiscono prima:** 6.1 e 6.6 finiscono a dicembre 2027 [O3005], NXP abbandona
   un ramo dopo circa un anno [O3039]; dopo la fine non arrivano più CVE né stable [O3006], e la Commissione scrive che
   allora la patch la fa il produttore [O3013, FAQ 4.3.7]. Un prodotto venduto nel 2028 su i.MX con BSP 6.6 ha bisogno
   di correzioni fino al 2033 senza stable a monte.
2. **I fornitori di moduli vendono il servizio a ore e con ingegneri** (PHYTEC "Cost per hour" [O3033]), non a ogni CVE
   e non con agenti: lo spazio "più veloce e più economico" resta; e i fornitori di moduli possono essere un canale
   (un merge risolto per un BSP DAVE serve a tutti i clienti DAVE) [deduzione].
3. **Chi non ha un fornitore di moduli** (produttori che fanno la scheda da sé sul BSP del fornitore del chip, come le
   offerte "BSP & Yocto" [O3031]) deve farlo in casa con persone rare; i consulenti sono piccoli studi [O3032].
4. **Il residuo senza correzione stable esiste e non è piccolo:** 22-115 CVE l'anno per configurazione dopo il filtro,
   e sale con i rami vecchi (5.10: 1.293 prima del filtro) [calcolo O3]. È il backport vero, dove gli agenti servono.
5. **Il volume è salito:** 11.097 CVE in 12 mesi, con mesi da 1.650-2.118 nel 2026 [O3_cve_date.txt]; il lavoro a mano
   da 1-4 rilasci l'anno [K5051, K5054] non tiene questo ritmo [deduzione].

### Risposte 1-7

**1. Chi lo vende già.** Oltre a quelli di K5 e M4 (Lynx/Timesys, Wind River, ICS, Canonical, Toradex, Tria, Ezurio,
CIP, Root/Aikido): **DAVE Embedded Systems** (Italia) con manutenzione BSP, monitoraggio vulnerabilità, test su
hardware vero, board farm ToloMEO; prezzo non pubblico ("Get a quote") [O3015, O3016, O3017]; **PHYTEC** con pacchetti
Basic (gratis), Maintained, Full Service: "Full CVE Service analysis and resolution", "LTS Maintenance", prezzo "Cost
per hour" senza cifra; workshop CRA a 279 € a persona [O3033, O3022]; **Linutronix** (aggiornamenti OTA, piattaforma
IGLOS, "maintaining kernel versions, drivers, and userspace components" per 10-15 anni) [O3023]; **Amarula Solutions**
(Carpi, MO): scansione vulnerabilità, SBOM e "CRA readiness" in Yocto e Jenkins [O3024]. Nessuno di loro, nelle pagine
lette, usa agenti per le patch.

**2. I clienti se lo fanno in casa?** Le offerte di lavoro "BSP & Yocto" di produttori europei [O3031] e i 67
consulenti BSP registrati [O3032] dicono che il lavoro si fa in casa o con piccoli consulenti. EXOR ha un processo
certificato IEC 62443-4-1 e una pagina CRA propria [O3020, O3019]: [deduzione] un produttore di quella taglia lo fa in
casa. Strumenti aperti per farlo: PortGPT e FixMorph con licenza MIT [O3001, O3004].

**3. Chi paga, quanto, quanto vale.** Chi firma: invariato (responsabile tecnico di sicurezza; dichiarazione CE della
qualità [K5019]). Quanto spendono: i soli prezzi con cifre restano quelli di M4 e K5 (NXP/Timesys 2020: 25.000 $ a
scheda l'anno nel servizio, 90.000 $ fatto in casa per una scheda [M4044]); PHYTEC e DAVE non pubblicano cifre
[O3033, O3015]. **Numero nuovo di questo giro (calcolo O3, due modi):** il volume di lavoro per un BSP fermo è
626-2.430 CVE l'anno da valutare dopo il filtro, di cui 22-115 da portare a mano. **Non ho fatto un calcolo nuovo in
euro**: servirebbero le ore per CVE e per merge, che nessuna fonte pubblica misura (cercato in K5 e M4); un numero in
euro qui sarebbe tutto ipotesi.

**4. Difendibile contro "lo rifaccio con Claude e open source"?** Debole-medio, come in M4. Cose nuove: PortGPT e
FixMorph sono MIT e riusabili (anche da noi) [O3001, O3004]; MigGPT no (senza licenza) [O3002]. Non si copia in
fretta [deduzione]: i merge già risolti per ogni ramo dei fornitori (ogni cliente sullo stesso lf-6.12.49 ha gli stessi
72 rilasci da unire [O3039]), e i numeri di qualità misurati.

**5. Domande da investitore.**
- *Perché noi e non DAVE o PHYTEC?* Loro vendono ore di ingegneri sui loro moduli [O3033, O3015]; noi lavoro a
  evento, con agenti, su qualsiasi BSP del fornitore del chip, anche per chi non compra moduli. Meglio ancora: vendere
  **a loro** (fanno lo stesso lavoro per tutti i loro clienti).
- *Cosa facciamo in più?* Seguire le stable a ogni rilascio (settimanale [O3005]) invece che 1-4 volte l'anno, e i
  backport delle CVE senza correzione stable dopo la fine del ramo.
- *Metodo diverso (stile Olix):* stesso mercato e stessi soldi della manutenzione BSP, ma il prodotto è "il tuo ramo
  del fornitore che resta allineato alla stable, con le patch spiegate per il fascicolo CRA", fatto da agenti e
  provato nella CI del cliente o del produttore di moduli.

**6. Cosa va testato (gratis dove possibile; nessuna prova fatta: il giro 10 vieta le prove pratiche).**
1. **Merge di prova** (gratis, solo git e una macchina): unire v6.12.121 su lf-6.12.49-2.2.0 e v6.6.164 su
   lf-6.6.52-2.2.2, contare i file in conflitto e quanti si risolvono da soli. Dice quanto vale il lavoro (a). Serve il
   sì di Mirko (è un lavoro nuovo).
2. **Backport delle CVE senza correzione stable** sul ramo 6.1 o 6.6 (lista prodotta dal calcolo O3), con agenti e
   ciclo compila-prova; confronto con i backport del CIP dove esistono. Costo: chiamate API (serve il sì).
3. **Build e avvio in QEMU** delle configurazioni pubbliche dei fornitori; dichiarare cosa non si prova senza scheda.
4. **Domande a DAVE o PHYTEC** (canale) e a 3-5 produttori: serve il sì di Mirko (scrivere a terzi).

**7. Verdetto: regge con condizioni.** Non cade: il CRA chiede correzioni per 5 anni o più [O3013], i rami finiscono
prima [O3005, O3039], la Commissione dice che la patch tocca al produttore [O3013], il volume è misurato (sezione C) e
il lavoro si paga già [M4044, O3033]. Condizioni:
1. **Forma del prodotto**: prima il merge continuo delle stable sul ramo del fornitore, poi i backport dopo la fine del
   ramo (6.1 e 6.6 da gennaio 2028). Il merge va misurato (prova 1): se si risolve quasi da solo, il valore sta solo nei
   backport.
2. **Canale**: i produttori di moduli (DAVE, PHYTEC) sono insieme il concorrente più vicino e il cliente più
   probabile; decidere con Mirko se proporsi a loro.
3. **Qualità**: invariata da M4 (circa 80% e zero patch sbagliate che passano).
4. **Clienti fermi**: il dolore è di chi resta sui rami vecchi; chi aggiorna il BSP ogni anno (TI, NXP 6.18) ha poco
   arretrato.

## Cosa non ho potuto verificare

- Quanti produttori europei e italiani usano il BSP del fornitore e quanto sono grandi: il dato non esiste nelle fonti
  lette; membri CIP e Yocto non leggibili (JavaScript) [O3018, O3027]; addetti e fatturato di EXOR e DAVE non trovati.
- Chi usa LAVA o labgrid tra i produttori finali: nessuna pagina letta lo dice; ricerche finite.
- Se NXP vende supporto più lungo per i rami vecchi (6.1, 6.6) a pagamento: non nelle pagine lette.
- Le date dei rilasci stable (es. quando è uscita la 6.12.49): non lette; uso solo i sottolivelli.
- Il filtro di configurazione 10-30% su questi BSP: preso da CIP e AWS, non misurato.
- Quante CVE stanno nei driver del fornitore fuori mainline: la CNA non le assegna [O3006]; nessuno le conta.
- Licenze di TSBPORT, PPatHF, Mystique, SkyPort: repository non letti.
- Le ore per merge e per backport: nessuna misura pubblica; per questo nessun calcolo nuovo in euro.
- Le offerte di lavoro [O3031] sono titoli della bacheca Yocto; le pagine dei singoli annunci non sono state lette
  (Airtame e LinkedIn non leggibili [O3034, O3036]).
