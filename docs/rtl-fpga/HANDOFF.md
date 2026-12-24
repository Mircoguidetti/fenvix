# Passaggio di consegne: simulatore di chip "spaziale" su FPGA (14/12/2026)

> **Regola di Mirko sulle spese, sopra a tutto (14/12/2026):** tutto quello che si può fare gratis non si fa su AWS.
> AWS o qualsiasi spesa solo quando un passo è dimostrato impossibile gratis, e ogni richiesta dice perché (cosa è
> stato provato e cosa non ha funzionato). **Primo passo del progetto nuovo, prima di ogni spesa:** verificare i
> crediti gratuiti (per esempio AWS Activate per startup) e altre offerte gratuite di FPGA.

> **Quota AWS, risposta chiusa (24/12/2026): non chiederla più a Mirco.** AWS ha dato 32 vCPU F (una FPGA) il 19/12; per
> averne 192 (otto FPGA) prima bisogna usare le 32 (DICHIARATO da Mirco). Strada, costi e date: `tabella-di-marcia/QUOTA-AWS.md`.

Per chi riprende il lavoro in un progetto nuovo, da zero. Leggi tutto questo file, poi `CLAUDE.md` alla radice del
repo (regole del fondatore, valgono sempre), poi `docs/rtl-fpga/PIANO-v4.md`.

## Cosa ha verificato / cosa NON ha verificato (al 14/12; dopo vale `PIANO-v4.md`)

- **Verificato:** tutto quello che è nel memo `docs/memos/rtl-fpga-verifica-14-12.md` (5 giri di revisore esterno)
  e nel piano (3 giri, l'ultimo pulito): numeri degli articoli, prezzi AWS dal listino, conti rifatti in due modi.
- **NON verificato:** se un cliente paga e quanto; collegamento diretto tra le FPGA di f2.48xlarge; licenza Vivado
  sull'AMI AWS per la VU47P; se Parendi si compila senza l'SDK Graphcore; le durate del piano.

## 1. Dove lavorare

- Repository `Mircoguidetti/fenvix` (pubblico dal 15/12/2026), ramo **`claude/agenti`**. Questo lavoro sta in `docs/rtl-fpga/`,
  `docs/memos/rtl-fpga-*`, `lab/rtl-fpga/` e `studi/prezzi/`. I file dell'idea precedente (agenti AI) e di Java (in riserva)
  sono stati tolti dal ramo il 23/12/2026: si leggono al commit `1060073e`.
- Lo storage dei file del progetto Claude è pieno: niente file grossi lì. Nel repo solo file piccoli.

## 2. L'idea in breve

**Cosa vendiamo e a chi:** un servizio a ore che fa girare la simulazione RTL di un chip (Verilog/SystemVerilog)
molto più veloce di Verilator, dentro la CI. Cliente: startup di chip (RISC-V, AI) che usano Verilator e non comprano
emulatori (Synopsys ZeBu, Cadence Palladium, Siemens Veloce).

**Il metodo ("stile Olix", come dice Mirko):** invece di simulare il chip un pezzo dopo l'altro su una CPU, lo si
divide su centinaia o migliaia di piccoli processori che lavorano insieme, dentro FPGA affittate su AWS (istanze F2).
Ricerca di riferimento: Manticore (EPFL, 225 core su FPGA), Parendi (EPFL, 5.888 core su IPU Graphcore), WaferSim
(Toronto, Cerebras, solo simulato).

## 3. Cosa sappiamo (dal memo di verifica del 14/12; numeri di oggi in `PIANO-v4.md`)

- Sui SoC Rocket grandi, Parendi va 85× un core Verilator e 4,13× il miglior Verilator multithread (lr10), e in una
  regressione costa 0,52 volte la CPU. Limite: test solo in Verilog, senza DPI.
- Manticore su FPGA vera: 1,58× il miglior Verilator di media su benchmark piccoli; non contiene SoC grandi (massimo
  398 core per FPGA, 1 URAM di istruzioni per core).
- Su F2: un motore nuovo con 8 FPGA (f2.48xlarge, 15,84 $/h) ha un tetto stimato di 47 kHz su lr10 con l'efficienza
  media, contro 27,8 kHz che servono per il 3× (`lab/rtl-fpga/script/tetti_fase2.py`). Il punto aperto più grande è
  la comunicazione tra le 8 FPGA.
- Concorrenti: VeriFire (SilverLining EDA, emulazione su FPGA AWS come servizio), FireSim (gratis), GEM/Jacquard su
  GPU (gratis, 5-40× dichiarati), i tre grandi.

## 4. Il piano del 14/12 (superato, dettagli in `PIANO.md`: vale `PIANO-v4.md`)

| Fase | Cosa | Durata | Costo AWS |
|---|---|---|---|
| 1 | Banco di prova su questa macchina: chip RISC-V piccoli e medi, Verilator, base del compilatore (Parendi o CIRCT) | 2 settimane | 0 € |
| 2 | Compilatore + modello software del motore: **primo numero** | 4-6 settimane | 0 € |
| 3 | Core in RTL su 1 FPGA | 5-7 settimane | 264 $ |
| 4 | 8 FPGA, SoC grande: **numero vero** | 4-6 settimane | 604 $ |
| 5 | Testbench veri | 3-4 settimane | 158 $ |
| 6 | Prodotto da mostrare ai clienti | 3 settimane | 158 $ |

Totale circa 5-6 mesi e circa 1.185 $, solo nelle fasi 3-6, meno i crediti gratuiti. Soglie di stop in fase 1, 2, 3 e 4 (in `PIANO.md`).

## 5. Stato e prossimo passo al 14/12 (superati: vale `PIANO-v4.md`)

- **Fatto:** verifica (memo), piano, revisioni gstack (`docs/memos/rtl-fpga-verifica-14-12-revisione-ceo.md`,
  `docs/rtl-fpga/PIANO-revisione.md`).
- **Aperto:** le correzioni del giro 5 del memo non sono state rilette; il piano è pulito al giro 3 (restano non
  rilette tre correzioni di testo). Per la base A di fase 1 serve un container (SDK Poplar su Ubuntu 20.04): Docker è
  installato ma spento, avviarlo chiede il sì di Mirko; la base B (circt-verilog) non ne ha bisogno.
- **Prossimo passo:** (1) verificare i crediti gratuiti (AWS Activate e simili); (2) fase 1 a 0 € su questa macchina,
  con i chip RISC-V piccoli e medi, strumenti compilati da sorgente in una cartella del progetto. Un pacchetto di
  sistema o qualsiasi spesa chiede il sì di Mirko, con il motivo per cui non si può fare gratis.

## 6. Come lavorare con Mirko

Le regole sono in `CLAUDE.md` e valgono sempre. In breve:
- italiano semplice, risposte brevi; una domanda alla volta; alle domande sì/no prima "Sì" o "No";
- niente spese, account, cose irreversibili o lavori nuovi senza il suo sì esplicito al passo preciso;
- ogni numero con programma salvato e secondo modo; ogni passo con una skill gstack e il revisore esterno (un'altra
  istanza di Claude con solo i file e la domanda);
- mai ritirare un'idea senza dati verificati; un risultato vicino alla soglia è buono e si propone come arrivarci;
- comportarsi da CEO: dire quando non si è d'accordo, con i dati;
- Mirko parla con i clienti solo con il prodotto in mano: niente contatti esterni.

Copiato parola per parola il 23/12/2026 dalla sezione 6 di `docs/handoff.md`, tolto dal ramo (i file che cita si leggono
al commit `1060073e`). "Le regole nuove stanno qui" vuol dire: in questa sezione.

- Cose che Mirko ha chiesto il 12 dicembre:
  - spiegazioni semplici, con i nomi chiari delle cose (language server, sandbox, MEXT);
  - niente tono "positivo all'inizio e in ginocchio alla fine": la difficoltà fa parte del lavoro, non è un limite;
  - lavori lunghi (come questo passaggio di consegne) si fanno con gstack, non a mano.
- Cose che Mirko ha chiesto la sera del 12 dicembre (con molta forza: per lui sono regole, non preferenze):
  - **Mai ritirarsi.** Prima di mollare qualsiasi cosa, chiedersi: "ho davvero finito tutte le strade, o sto prendendo
    la via facile?". Si molla solo quando non c'è più niente da provare, e lo si mostra con i dati.
  - **Una prova non basta per chiudere niente.** Il 12 dicembre Claude stava per lasciare gli agenti dopo una sola
    prova della "pulizia" (garbage collector, solo su Node, memo `docs/memos/agenti-pulizia-runtime.md`). Mirko l'ha
    chiamata "la via più facile". Più strade, più ambienti, poi si decide.
  - **Non dargli ragione senza verificare.** Mirko si definisce incompetente: anche quando insiste o si arrabbia, quello
    che dice si controlla con codice, misure o fonti prima di accettarlo. "Hai ragione" solo con il dato in mano.
  - **Un risultato "wow" dopo poche misure va sospettato.** I risultati seri richiedono mesi. Ogni risultato grande va
    presentato con l'elenco concreto di cosa potrebbe essere sbagliato.
  - **I concorrenti sono un buon segno.** Vuole un mercato già validato e un modo diverso, più furbo, di fare la stessa
    cosa (il suo esempio: Olix rispetto a Nvidia). Un campo vuoto lo insospettisce.
  - **Non vuole idee legate a un solo linguaggio di programmazione.** Preferisce metodi che valgano per tutti i
    programmi e si possano allargare.
  - **Non girare in tondo e non fare troppe domande.** Portare una direzione decisa e spingerla fino in fondo. Quando dà
    un mandato preciso ("trova il modo diverso"), si lavora fino alla risposta con i numeri, dando aggiornamenti brevi.
    Il mandato vale per il lavoro che ha chiesto; un passo nuovo (come la prova 1) vuole comunque il suo "sì".
  - **Non proporre di scrivere regole in CLAUDE.md al posto di lavorare.** Le regole nuove stanno qui.
  - Spiegazioni con esempi semplici (la "cantina" per la memoria spostata su disco) e nomi chiari dei concorrenti.
