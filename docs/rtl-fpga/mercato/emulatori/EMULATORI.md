# Gli emulatori sono sempre occupati, quindi molti test vanno in simulazione nel cloud? (19/12/2026)

Domanda di Mirco (thread "Verificare se gli emulatori sono sempre occupati", 19/12): le aziende di chip comprano
emulatori da milioni, ma gli emulatori sono lenti da avere e sempre occupati, quindi molti test devono girare in
simulazione nel cloud, anche nelle startup con 300-700 M$ raccolti. Se è così, il prodotto è molto vendibile? Mirco
chiede un'opinione da CEO, non una conferma.

**Cosa vendiamo e a chi (da `../MERCATO.md`):** un servizio a ore che fa girare la simulazione RTL di un chip più
veloce di Verilator su FPGA AWS F2, dentro la CI; con il Piano B UVM anche alle aziende che oggi usano un simulatore a
pagamento (VCS, Xcelium, Questa). Qui conta solo il lavoro di verifica che gira in simulazione su CPU: i numeri sugli
emulatori servono a capire quanto di quel lavoro esiste e perché.

**Partito da quello che c'era (non rifatto):** `../MERCATO.md` (§6 prezzo massimo, §7 punto 3 e 4, gruppi A, B, C1),
`../ricontrollo/RICONTROLLO.md`, `../../aziende-ai/ANALISI.md` (emulatore 21,6-50,4 volte il nostro traguardo; Etched
16 ZeBu), `../../aziende-ai-revisione/REVISIONE.md` §3.2 (ZeBu Cloud e Palladium Cloud usati da startup; C8 "un emulatore
costa milioni" lasciato non verificato), `../../testbench-clienti/STIMA.md` (UVM metodo principale per 15 aziende su 19;
nostra velocità con UVM 1,4-2,1× Verilator), `../../../../studi/prezzi/PREZZI.md` §2.2-2.3 (nessun prezzo pubblico di
licenze ed emulatori; costo per porta; Metrics 2,40 $/h), `../../vendita/COME-VENDERE.md` §4. Nuovo qui: le fonti del §3
sulla condivisione degli emulatori, il costo per ora, l'accelerazione UVM misurata e le correzioni al primo giro del
coordinatore.

Etichette: MISURATO = conto fatto da me con un programma salvato; RIPORTATO = scritto in una fonte terza; DICHIARATO =
detto da un venditore (o da chi lavora per lui) su sé stesso; STIMATO = mio ragionamento sui numeri delle fonti. Le
pagine sono state lette con uno strumento che riassume: le frasi fra virgolette sono quelle che lo strumento dà come
testo esatto; due siti (cadence.com, dvcon-proceedings.org) non si scaricano da questa macchina, quindi quelle frasi
non sono state confrontate con il file originale.

Conti: `lab/rtl-fpga/mercato/emulatori/conti.py`, rifatti in `conti.awk`; uscite `uscita.txt` e `uscita_awk.txt`
uguali (MISURATO, `diff` vuoto).

## 1. Risposta breve

**In parte sì.** La tesi ha quattro pezzi; due reggono, uno regge solo a metà, uno è sbagliato. E la conclusione
"quindi il prodotto è molto vendibile" non segue da sola.

| Pezzo della tesi | Esito | Prova principale |
|---|---|---|
| Gli emulatori costano milioni | **Vero** | 50 M$ di Palladium installati da un cliente e 2-5 M$ all'anno di software per sistema (RIPORTATO, SemiAnalysis 2026); 2,5-50 M$ per 1 miliardo di porte dal costo per porta (STIMATO, §2) |
| Sono condivisi e non sempre liberi | **Vero, ma "sempre occupati" non è misurato** | Cadence lo scrive per vendere il suo cloud (DICHIARATO, 2019); un articolo dell'Università della Florida (RIPORTATO, 2026); nessuna fonte pubblica dà un tempo di attesa |
| Per questo molti test vanno in simulazione nel cloud | **Solo a metà** | La maggior parte dei test gira in simulazione **per scelta**, perché un'ora di emulatore costa 14-36 volte un'ora di f2.48xlarge già solo di software (STIMATO) e perché sono test di blocco. Quando l'emulatore è pieno, i venditori vendono **emulatore in affitto**, non simulazione (§3) |
| Le startup da 300-700 M$ hanno un solo emulatore | **Sbagliato per l'esempio che abbiamo** | Etched (800 M$ raccolti, già nel repo) ha 16 ZeBu per 40 sviluppatori (DICHIARATO da Synopsys); altre startup affittano emulazione nel cloud (NeuReality, SiMa.ai, Akeana) |

**Da CEO, quello che penso:**

1. **Mirco ha ragione sulla cosa che conta:** dentro le aziende che hanno un emulatore esiste comunque un mucchio grande
   di lavoro che gira in simulazione su CPU, con licenze, spesso nel cloud (decine di migliaia di nodi per le
   regressioni, Cadence; migliaia di lavori in parallelo, Metrics). Avere l'emulatore non toglie quel lavoro. Questo
   allarga il nostro cliente oltre "chi non compra emulatori" (gruppi B e C1 di `../MERCATO.md`): lo diceva già il
   Piano B UVM, e ora c'è una fonte in più.
2. **Non sono d'accordo che questo renda il prodotto "molto vendibile".** Il motivo, con i numeri del repo:
   - quel mucchio è fatto soprattutto di **regressioni**, tanti test corti dove nessuno aspetta il singolo test: conta
     il costo per test, non la velocità. Lì contro Verilator **perdiamo** anche a prezzo 0 sotto S = 5,55
     (`../MERCATO.md` §6); contro il simulatore a pagamento dipende da S_c, che va da 1,3 a 11,5 secondo le ipotesi e
     **non è misurato** (stesso §6);
   - i test dove la velocità del singolo test conta (test lunghi di un sottosistema o del chip, qualcuno aspetta) sono
     proprio quelli che le aziende mandano sull'emulatore, o affittano emulatore nel cloud quando il loro è pieno.
     Lì l'emulatore va 21,6-50,4 volte il nostro traguardo (`../../aziende-ai/ANALISI.md`).
3. **Dove la tesi di Mirco apre davvero una porta:** i test di sottosistema "troppo lunghi per il simulatore e troppo
   piccoli o troppo frequenti per meritare un'ora di emulatore". Un'ora di emulatore costa almeno 228-571 $ di solo
   software (STIMATO, §2), contro 15,84 $/h di una f2.48xlarge: se il test entra nelle nostre 8 FPGA e il banco gira
   con noi, la differenza di costo è grande. È il "posto in mezzo" già scritto come ipotesi in `../MERCATO.md` §7 punto 4.
4. **Soluzione concreta (niente lavoro nuovo):** la domanda "è vendibile?" si chiude con **una sola misura che è già
   nel piano**: S_c, la nostra velocità contro un simulatore a pagamento sullo stesso banco (`../MERCATO.md` §7 punto 3,
   P3 in `../../PIANO-v4.md` §9 voce 10, licenza con il sì di Mirco). Con S_c sopra 2,2 circa (soglia del prezzo medio
   con chi aspetta il test, `../MERCATO.md` §6) il posto in mezzo vale; sotto, resta solo chi aspetta il singolo test.
   Prima della licenza non c'è un modo gratuito di avere S_c: DSim gratis è finito il 1/9/2026 (RIPORTATO in
   `../MERCATO.md` §7).

## 2. Quanto costano (pezzo 1)

| Cosa | Numero | Etichetta e fonte |
|---|---|---|
| Un cliente con Palladium installati | 50 M$ | RIPORTATO, [SemiAnalysis, EDA Market Primer, 21/05/2026](https://newsletter.semianalysis.com/p/eda-market-primer) |
| Software e manutenzione per sistema all'anno | 2-3 M$ in un punto, 3-5 M$ in un altro (la fonte si contraddice) | RIPORTATO, stessa fonte |
| Mercato degli emulatori | "$1.5B+"; Palladium 55-60%, ZeBu 35-40% | RIPORTATO, stessa fonte (Lotus dice circa 2 miliardi, `PREZZI.md` §2.3) |
| Costo per porta | ZeBu 0,0025-0,01 $, Veloce 0,005-0,02 $, Palladium 0,02-0,05 $ | RIPORTATO, fonte debole (ACL Digital 2025, già in `PREZZI.md`) |
| Costo per porta, 2013 | "1-5 cents-per-gate" | RIPORTATO, [Jim Hogan, deepchip ESNUG 522, 18/04/2013](https://www.deepchip.com/items/0522-03.html) |
| Capacità per 1 miliardo di porte (sopra 1 miliardo l'emulazione cresce di più, Wilson 2024) | ZeBu 2,5-10 M$; Veloce 5-20 M$; Palladium 20-50 M$; Hogan 10-50 M$ | STIMATO, `conti.py` punto 1 |
| Un'ora di emulatore, solo software e manutenzione, acceso 24 ore su 24 | 228-571 $/h, cioè 14,4-36 volte una f2.48xlarge (15,84 $/h) | STIMATO, `conti.py` punto 2: senza hardware, persone e corrente, quindi è un minimo |

"Un emulatore costa milioni" (C8 di `REVISIONE.md`, prima non verificato) ora ha una fonte: **vero**.

## 3. Sono sempre occupati? (pezzi 2 e 3)

### 3.1 Cosa dicono le fonti

| Fonte | Cosa dice | Etichetta |
|---|---|---|
| Cadence, white paper sul cloud per la verifica (stampato "08/19", 2019) | Palladium Cloud: "Existing customers with on-premise emulation hardware use it when peak project needs exceed available emulation capacity, thereby avoiding project schedule delays." | DICHIARATO (venditore che vende il cloud) |
| Rahman e altri, Università della Florida, [arXiv 2604.15073, 16/04/2026](https://arxiv.org/html/2604.15073v1), §6.1 | "emulator slots are often shared across multiple projects and teams", "so emulation must be scheduled and prioritized carefully", "emulator capacity is often reserved for tape-out–critical functional regressions" | RIPORTATO (articolo accademico, non dà numeri) |
| Lauro Rizzatti, [GSA, circa 2019](https://www.gsaglobal.org/forums/budgeting-for-hardware-emulation-platforms/) | "multiple emulation jobs submitted simultaneously through a queuing process that prioritizes jobs for maximum utilization" | RIPORTATO (consulente che ha lavorato per i venditori) |
| Mentor, [Semiconductor Engineering, 10/11/2016](https://semiengineering.com/need-emulation-now-youve-got-it/) | prima l'emulatore era legato a un progetto e **stava spesso fermo**; la cura venduta è code, priorità e sospendi-riprendi (+20% di capacità "typically") | DICHIARATO (parafrasi dello strumento) |
| Synopsys, [26/08/2024](https://synopsys.com/blogs/chip-design/ai-chip-design-hot-chips-2024) | ZeBu Cloud "To meet increasing demand", 3 volte più capacità nel data center USA | DICHIARATO |
| Etched, [Synopsys](https://www.synopsys.com/blogs/chip-design/bumblebee-moment-ai-silicon.html) (già in `ANALISI.md`) | 16 ZeBu, 40 sviluppatori, più di 30 corse all'ora; 32 server solo per costruire il modello | DICHIARATO; 2,5 sviluppatori per emulatore (`conti.py` punto 5) |

**Cosa ne esce:** gli emulatori sono condivisi, messi in coda e dati prima ai lavori critici per il tape-out. Questo
è vero (più fonti, di tipo diverso). **"Sempre occupati" no:** nessuna fonte pubblica trovata dà un tempo di attesa o
una percentuale di uso. Ho cercato con 15 ricerche (code, "oversubscribed", "emulator availability", "waiting for
emulation", deepchip, SemiEngineering, SemiAnalysis, Wilson 2024): niente. Una fonte (Mentor 2016) dice anzi il
contrario per il passato: emulatori fermi per colpa delle prenotazioni rigide.

### 3.2 Perché i test girano in simulazione

Le fonti danno tre motivi; l'emulatore pieno è solo uno, e non il più grande:

1. **Costo per test.** Un'ora di emulatore costa almeno 228-571 $ (§2); un lavoro di simulazione nel cloud costava
   2,40 $/h nel 2018 (Metrics, DICHIARATO da un cliente, [deepchip ESNUG 580](https://www.deepchip.com/items/0580-02.html)).
   Un test di blocco corto non ha senso sull'emulatore anche quando è libero (STIMATO).
2. **Il tipo di lavoro.** Cadence (DICHIARATO, stesso white paper): a metà progetto le regressioni chiedono "decine di
   migliaia" di nodi piccoli o medi; vicino al tape-out le simulazioni del SoC intero chiedono meno nodi ma più grandi.
   "Approximately 59% of all ASICs designed today are verified using constrained-random simulation" (dato 2016).
   Wilson 2024 (RIPORTATO, [rapporto Siemens](https://resources.sw.siemens.com/en-US/white-paper-2024-wilson-research-group-ic-asic-functional-verification-trend-report/)):
   UVM è "the predominant standard" per i banchi; l'emulazione cresce soprattutto sopra 1 miliardo di porte.
3. **I picchi di simulazione.** Il problema dei picchi c'è, ma è sulle **licenze dei simulatori**, non sull'emulatore:
   "you must have these 100's of licenses ready to go to support your 'peak' usage needs" (cliente di Metrics, 2018,
   RIPORTATO). Per questo esistono la simulazione nel cloud a consumo (Metrics, poi Altair, §4) e il "cloud bursting"
   di Cadence.

**Quando l'emulatore è pieno**, la risposta che i venditori vendono è più emulatore: Palladium Cloud ("when peak project
needs exceed available emulation capacity"), ZeBu Cloud ("cloud-scale emulation for startups", consumo a ore). Non ho
trovato nessuna fonte che dica "quando l'emulatore è pieno spostiamo i test lunghi in simulazione". Non vuol dire che
non succeda: vuol dire che non è scritto da nessuna parte che ho letto.

## 4. Correzioni al primo giro del coordinatore

| Punto del primo giro | Esito | Prova |
|---|---|---|
| Ci sono code sugli emulatori | **Confermato in parte**: code e priorità sì, tempo di attesa non noto | §3.1 |
| Synopsys vende ZeBu Cloud alle startup | **Confermato** | [webinar "Cloud-Scale Emulation for Startups"](https://www.synopsys.com/webinars/cloud-scale-emulation-for-startups.html) ("enables startups to access emulation on demand", DICHIARATO); NeuReality e SiMa.ai in `REVISIONE.md` §3.2; capacità ×3 nel 2024 |
| L'UVM gira in simulazione perché l'accelerazione si ferma a circa 10-50× (Amdahl) | **Corretto: non è un tetto fisso.** | Mentor ha misurato 60-491× su 9 design con banco UVM riscritto per l'acceleratore (DICHIARATO, [articolo DVCon](https://dvcon-proceedings.org/wp-content/uploads/uvm-and-emulation-how-to-get-your-ultimate-testbench-acceleration-speed-up.pdf), anno non stampato, riferimenti fino al 2015). Il tetto sotto 10× vale solo se il banco **non** è riscritto: "Unless reduced, this overhead prevents overall testbench acceleration speed-up from reaching even a factor of 10." Per avere 60-491× il banco deve pesare al più lo 0,2-1,7% del tempo di simulazione di partenza (`conti.py` punto 4). Quindi il freno vero è **il lavoro per riscrivere il banco e il costo dell'ora di emulatore**, non Amdahl in sé. Nota: una riga della tabella non torna (Face Recognition: ½ h / 6,58 s = 274×, la tabella dice 128×, `conti.py` punto 3); le altre 8 tornano entro il 2% |
| Il concorrente vero sono flotte VCS/Xcelium/Verilator in cloud | **Confermato come direzione** | Cadence (decine di migliaia di nodi), Metrics (migliaia di lavori); quanto pesa ciascuno non è pubblico |
| Metrics acquisita da Altair nel 2023 | **Corretto: accordo firmato il 1/7/2024** | [comunicato Altair](https://news.siemens.com/en-us/altair-signs-agreement-to-acquire-metrics-design-automation-inc/) (oggi sul sito Siemens: Siemens ha comprato Altair per circa 10 miliardi $, [NAFEMS](https://www.nafems.org/about-us/media/news/industrynews1003/siemens-completes-10-billion-acquisition-of-altair-engineering/), data di chiusura non letta). Metrics vendeva simulazione SystemVerilog come servizio nel cloud, a consumo |
| Precedenti FireSim e Parendi | **Confermati** (già nel repo) | `../../HANDOFF.md` §2-3, `../../CONCORRENTI-16-12.md`, `docs/memos/rtl-fpga-verifica-14-12.md` |

## 5. Punti aperti e come si chiudono

| Punto | Come si chiude |
|---|---|
| Quanto aspettano davvero le startup per l'emulatore | Nessuna fonte pubblica. Senza parlare con i clienti (regola del progetto) **resta non noto**; non serve per la decisione, perché S_c decide da solo (§1 punto 4) |
| S_c: nostra velocità contro un simulatore a pagamento sullo stesso banco | misura già nel piano: `../MERCATO.md` §7 punto 3, P3 in `../../PIANO-v4.md` §9 voce 10 (licenza: sì di Mirco) |
| Il "posto in mezzo" (sottosistemi) esiste? | le tre misure di `../../aziende-ai/ANALISI.md` punto 3 (nostra compilazione al crescere della taglia, velocità con il banco del cliente, compilazione dell'emulatore sui blocchi) |
| Le frasi di cadence.com e dvcon-proceedings.org | lette con lo strumento che riassume; da confrontare con il PDF prima di metterle in un documento per soldi (i due siti non sono raggiungibili da questa macchina) |

## 6. File

- Questo documento; conti in `lab/rtl-fpga/mercato/emulatori/` (`conti.py`, `conti.awk`, `uscita.txt`,
  `uscita_awk.txt`). Per rifarli: `cd lab/rtl-fpga/mercato/emulatori && python3 conti.py > /tmp/a && awk -f conti.awk > /tmp/b && diff /tmp/a /tmp/b`.
- Revisioni: `gstack/` (skill gstack e revisore esterno).
- Nessun file del motore, del compilatore, dell'interprete o della fase in corso è stato toccato.
