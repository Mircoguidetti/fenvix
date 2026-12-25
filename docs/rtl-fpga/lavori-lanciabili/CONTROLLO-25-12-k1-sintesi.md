# K1 è chiuso: che cosa parte e quando fare la prossima sintesi (25/12/2026, 06:29 in Italia)

**La sintesi: non adesso. Una sola, dopo due lavori gratis, con 324 core.** I due lavori sono l'innesto dell'orologio, già in corso, e uno nuovo che libera Block RAM. Costo tipico 8,43 €, massimo 17,40 € (STIMATI, con IVA). Decide e lancia Mirco.

**Che cosa si sblocca a 0 €:**
1. **L'innesto dell'orologio (E3):** è già partito nel suo thread. Non c'è niente da mandare.
2. **Un lavoro nuovo, può partire adesso: meno Block RAM per core.** A 324 core si scende dal 95 % all'85 %, con le LUT dall'81 % all'86-88 % (Yosys, STIMATO per Vivado).

Parole usate: **sintesi** è la costruzione del circuito per la FPGA vera, su un server AWS a pagamento; **Block RAM**, **URAM** e **LUT** sono le memorie piccole, le memorie grandi e la logica della FPGA; **cassetta** è la memoria dove un core riceve i dati dalle altre FPGA; **coda** è quella dei dati che un core manda alle altre FPGA; **clock** è la velocità del circuito.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO con Yosys, STIMATO per Vivado:** lo spazio con la cassetta nelle LUT e la coda più corta, in due modi che concordano (`lab/rtl-fpga/lavori-lanciabili/less_bram.py`, esito in `less_bram.txt`).
- **MISURATO qui:** la cartella che Vivado leggerebbe con 18 × 18 core, 32.768 parole e memoria in 1 core su 4 contiene la taglia giusta e lo scambio vero (`prova_design.py --taglia`, sul circuito di K1).
- **Rifatto:** il costo, con `costo.py`; i clock che servono, con `speed_synthesis.py`.
- **NON verificabile gratis:** il clock a 324 core; se Vivado riesce a piazzarli; se bastano 16 ore e i 64 GB di memoria del server. La sintesi del 24/12, con 64 core, è finita in 61 minuti.
- **NON verificato:** quando chiude l'innesto dell'orologio. La tabella di marcia dice 29/12.

## 1. La prossima sintesi
### Perché non adesso
- **Non la aspetta nessuno.** Nessun lavoro in corso userebbe il risultato oggi. La sintesi di lr10 aspetta ancora il compilatore. Aspettare non fa perdere tempo.
- **Il circuito cambia fra pochi giorni.** Con il circuito di oggi tutto deve andare a 250 MHz, e il 24/12 con 64 core è arrivato a 229,9. Con l'orologio i core vanno per conto loro, e cambiano i percorsi più lenti. Pagata oggi, andrebbe rifatta.
- **A 324 core le Block RAM sono al 92-95 %.** È il rischio più grande, e si può abbassare gratis prima di pagare.

### Perché 324 core e non 64 o 266
| Core | Che cosa direbbe | Perché sì o no |
| --- | --- | --- |
| 64 | se le URAM e lo scambio tengono 250 MHz. Circa 1 € se dura come il 24/12 | **no:** la corsa a 324 dice la stessa cosa, pezzo per pezzo. E non risponde alla domanda vera, cioè se il clock resta alto con la FPGA piena |
| 266 | se ci stanno, e a che clock | **no, è il piano B:** per il 5,5× servono 230-240 MHz, più dei 229,9 fatti con 64 core. Anche andando bene, probabilmente non basta |
| **324** | se ci stanno, e a che clock | **sì:** per il 5,5× bastano 190-198 MHz. È la risposta che manca di più a tutto il piano |

Clock STIMATI, per programmi che mandano i dati presto e con lo scambio stimato per otto FPGA (`synthesis_speed.txt`).

### Come si lancia, quando sarà il momento
- **Condizioni:** innesto dell'orologio chiuso e lavoro 2 innestato, tutti e due su `claude/agenti`, prove pulite. Nessun'altra macchina grande accesa: mai insieme alla misura di Verilator.
- **Taglia:** 18 × 18 core, **32.768 parole**, memoria in 1 core su 4. Con la memoria in 1 su 4 il compilatore usa sempre 32.768 parole, e lr10 ne ha bisogno. Le URAM arrivano al 61 %.
- **Clock chiesto per i core: 210 MHz** (il programma dell'orologio lo sa fare esatto). 200 basterebbe per il 5,5×, ma non se Verilator con tutti i core al lavoro fosse davvero il 6 % più veloce: lì ne servono 201-210, giusti senza margine. *Deciso da Claude, da rivedere.*
- **Costo:** 5,15 € se finisce in 5 ore e mezza, 8,43 € in 9, 17,40 € al massimo. È dentro le 5 sintesi e i 75 € già approvati: sarebbe la terza. Le altre due sono già assegnate, una a lr10 e una al circuito piccolo per 1 FPGA (Q2), più una di riserva che diventa questa se lr10 va rifatta (`docs/rtl-fpga/tabella-di-marcia/QUOTA-AWS.md`).
- **Comandi: oggi non ci sono apposta.** Il commit giusto non esiste ancora. Li prepara il lavoro 2 come ultimo passo, controllati.
- **Se dopo questa sintesi non cambiano taglia e circuito, vale anche come sintesi di lr10**, e se ne paga una in meno. Se Mirco sceglie la corsia, o se il compilatore finito chiede altre misure, va rifatta, e la riserva è finita: una sesta chiederebbe un altro sì.
- **Cambia l'ordine del piano.** `PIANO-v4.md` compila prima lr10, poi misura Verilator, decide la corsia e solo dopo fa la sintesi alla sua taglia. Qui la sintesi va prima, perché dice se 324 core reggono: serve proprio al compilatore e alla scelta della corsia. Il rischio è pagare una sintesi in più, 8,43 € tipici. *Deciso da Claude, da rivedere.* Se Mirco preferisce l'ordine di prima, si aspetta: il lavoro 2 serve lo stesso.

### Come si legge, deciso prima di pagare
La tabella di `regola.py` vale solo per 64 core. Per questa si usa il clock vero dei core: il più basso fra tutti i pezzi che girano con loro, cioè solo v4, pezzi di oggi, raccolta e consegna, memorie e porta dell'host. **Vale con i programmi che mandano i dati presto**; se li mandano alla fine servono 244-251 MHz.
| Clock dei core | Che cosa vuol dire | Che cosa si fa |
| --- | --- | --- |
| 210 MHz | il 5,5× sulla carta c'è, quasi giusto anche con il programma più lungo del 7 % e Verilator più veloce del 6 % | si va avanti |
| da 198 a 210 | c'è anche con il programma più lungo del 7 % | si va avanti; la misura di Verilator dice se basta |
| da 190 a 198 | c'è con il programma previsto. Buono, con poco margine | si accorcia il filo più lento, 0 € |
| da 170 a 190 | buono, ma non basta: la velocità è al più il 10,5 % sotto | filo più lento, più tentativi del compilatore; poi si porta a Mirco la corsia, che vale 1,10-1,13 volte (STIMATO) |
| sotto 170 | manca di più | si guarda il pezzo lento e si decide con gstack |
| un percorso fra i due clock in ritardo, o lo scambio sotto 250 MHz | il circuito così non si può usare, ma il clock dei core si legge lo stesso | si correggono lì i registri, 0 €. La prova è la sintesi dopo, con un sì di Mirco: questa non vale come sintesi di lr10 |
| Vivado rifiuta il generatore di clock | niente clock | si accende la riga già pronta dal lavoro sull'orologio; si rilancia solo con un sì di Mirco |
| tempo o memoria del server finiti, o numeri mancanti | non dice niente sul circuito | si guarda perché; si rilancia solo con un sì di Mirco |
| non ci sta o non si collega | la FPGA è troppo piena | si guarda che cosa è finito (Block RAM, LUT o fili): l'altra forma del lavoro 2, o 266 core. Con gstack |

- **Nessuna riga chiude l'idea.** Il conto usa uno scambio stimato: con i tempi misurati su una FPGA basterebbero 150-157 MHz.

**Verilator:** nessuna sintesi blocca la sua misura, e il sì di Mirco c'è già. Conviene però aspettare i comandi nuovi, con le corse a 97 core (`CONTROLLO-25-12-lr10-97-core.md`): misurano proprio quel 6 % che decide fra 198 e 210 MHz. Si lancia **una sola** delle due versioni, se no si paga due volte.

## 2. PUÒ PARTIRE: meno Block RAM per core
**Perché adesso.** K1 ha spostato la coda nelle LUT e ha lasciato 4,5 Block RAM per core: 4 per i registri e mezza per la cassetta. Anche la cassetta può andare nelle LUT, e la coda può essere più corta: oggi ha 512 posti. Il core è chiuso e nessun lavoro in corso cambia `lab/rtl-fpga/core-v4/rtl/` (controllati i rami di tutti i thread).

| Per core (Yosys) | Block RAM a 324 core | LUT a 324 core |
| --- | --- | --- |
| oggi | 94,9 % | 81,3 % |
| cassetta nelle LUT | 85,0 % | 89,4-90,5 % |
| solo coda da 128 posti | 94,9 % | 75,3-77,7 % |
| **cassetta nelle LUT e coda da 256** | **85,0 %** | **85,6-87,8 %** |
| cassetta nelle LUT e coda da 128 | 85,0 % | 83,9 % |

I due numeri delle LUT sono i due modi del conto: il core da solo, e dentro una CL di 2 × 2. Conti con la memoria in tutti i core; con 1 su 4 le LUT scendono di 1,6 punti. **Si parte dalla coda da 256:** Rocket ha già usato 100 posti in una prova del compilatore, e passare a 128 fa guadagnare solo 1,7 punti.

Le LUT vere dovrebbero essere meno: per il core del 24/12 Yosys ne contava 1.763 e Vivado 1.560. **Quale forma sia la migliore per Vivado lo dice solo la sintesi.** Per questo il lavoro le rende tutte e due sceglibili dal comando di lancio.

**Obiettivo:** a 324 core Block RAM e LUT sotto il 90 %, con lo stesso comportamento a ogni ciclo. Poi i comandi della sintesi, pronti.

**Legge, senza cambiarli:** al commit 62112e95 `lab/rtl-fpga/core-v4/`, `lab/rtl-fpga/core-v4-shell/`, `lab/rtl-fpga/cl-v4-exchange/`, `lab/rtl-fpga/cl-v4-merge/`; `docs/rtl-fpga/cl-v4-merge/RISULTATI.md`. Per la prova 2 il compilatore che manda i dati presto, che non è ancora sul ramo comune: ramo `claude/project-thread-4rvlj8`, commit 33cb4d88, `lab/rtl-fpga/compilatore-v4/compila4.py` con `--exchange`; i circuiti di Rocket e PicoRV32 come nelle sue prove, lr10 come in `lab/rtl-fpga/lr10-program/compile.sh` (10,4 GB e circa 36 minuti).

**Scrive solo in:** `lab/rtl-fpga/fewer-bram/` e `docs/rtl-fpga/fewer-bram/`, cartelle nuove; `.github/workflows/fewer-bram.yml` se serve. Le prove di `cl-v4-exchange` prendono il core cambiato da una cartella (`XCL_RTL`), senza toccare quello vero. **L'innesto** cambia i file veri solo dopo che il thread "Far girare i core a un clock scelto" ha chiuso il suo: usano gli stessi comandi AWS e lo stesso elenco `lab/rtl-fpga/cl-v4-exchange/sources.txt`. E **mai insieme a un innesto delle memorie da file** (A o B di `CONTROLLO-25-12-memorie.md`), che cambia lo stesso elenco, il caricatore e `prove4.py`. Lo conferma il coordinatore. Se il `git pull` prima del push porta cambi sotto `lab/rtl-fpga/`, si rifanno prima le prove brevi. File veri che può cambiare: `lab/rtl-fpga/core-v4/rtl/fnx4_core.sv`, i parametri nei file di `lab/rtl-fpga/core-v4-shell/rtl/`, `lab/rtl-fpga/core-v4-shell/aws/`, le prove e l'elenco di `lab/rtl-fpga/cl-v4-exchange/`.

**Prove che lo chiudono:**
1. con la coda da 512 il core nuovo, affiancato a quello di K1, è uguale a ogni ciclo su tutti i programmi di `prove4.py`; con la coda da 256 lo è su tutti quelli che ci stanno. Si scrive quanti hanno girato e quanti no, e ogni programma rifiutato deve avere un picco, calcolato a parte, sopra 256. Guasto apposta: il caricatore con il limite a 64, e la prova deve fallire;
2. **quanti posti della coda si usano davvero:** contati sui programmi di oggi, compresi quelli che mandano i dati presto, per Rocket, PicoRV32 e lr10. Finora il massimo è 100 (Rocket). Se uno passa 200, o se lr10 non si riesce a contare, la coda resta da 512: le LUT vanno verso il 90 %, e lo si scrive;
3. 256 valori in coda passano, 257 si fermano con un messaggio: nel caricatore in Python e nel circuito. Guasto apposta: il caricatore lasciato a 512;
4. cassetta letta e scritta nello stesso ciclo allo stesso posto: il valore è quello di prima. Guasto apposta: vale quello nuovo;
5. tutti i guasti del core e della CL, come in K1;
6. spazio a 256, 266 e 324 core rifatto con `space_large.py`, in due modi; percorso più lungo entro il 2 % di quello di oggi (`space.py`);
7. `lancia.sh` accetta la forma e la lunghezza della coda, senza valori di riserva; il suo conto delle Block RAM segue la forma scelta; i rapporti contano nella rete la forma costruita. Una forma diversa da quella chiesta è un errore, e si vede;
8. i rapporti scrivono la memoria massima usata da Vivado, e un arresto per memoria finita si riconosce: oggi non lo dicono;
9. dopo l'innesto: di nuovo 1, 3, 5, 7 sul circuito con l'orologio dentro;
10. **ultimo passo, i comandi della sintesi:** 18 × 18, 32.768 parole, 1 core su 4, 210 MHz. Commit fissato, comandi scaricati per prova, `prova_design.py --taglia` e le prove con AWS finto passate, costo e orari. **Non si danno a Mirco dal thread:** il coordinatore li porta prima a questa sessione gstack;
11. gstack e revisore esterno puliti.

**Trappole:**
- la cassetta si legge al secondo stadio: se il filo si allunga, il clock scende. È la prova 6;
- la lunghezza della coda è già un parametro del top (`XF`) e un registro la dice all'host: chi carica la deve leggere da lì, non averla scritta dentro;
- le LUT usate come memoria sono solo una parte di quelle libere (474.024 su 1.034.432, contate da Vivado il 24/12): vanno contate a parte;
- il server ha 64 GB: con la FPGA quasi piena potrebbero non bastare. La guida del kit di AWS ne consiglia almeno 32, senza un numero per una FPGA quasi piena. Se un'altra fonte ne chiede più di 64, si scrive quanto costa una macchina più grande.

**Fretta:** alta. È l'unico lavoro nuovo prima della sintesi. Stima: 1-2 giorni, **non verificata** (K1, più grande, è durato circa mezza giornata).

## Che cosa aspetta ancora
| Lavoro | Che cosa aspetta |
| --- | --- |
| Sintesi a 324 core | innesto dell'orologio, lavoro 2, poi il lancio di Mirco |
| Innesto A delle memorie da file | solo i lotti del compilatore: K1 c'è (`CONTROLLO-25-12-memorie.md`) |
| CL piccola per 1 FPGA (QK) | l'innesto dell'orologio |
| Sintesi di lr10 (L2) | il compilatore (A3, L1), Verilator, l'orologio. Forse basta quella di qui |
| Coda ancora più corta, meno registri per core | niente li aspetta: si guardano solo se la sintesi dice che la FPGA è troppo piena |

**A chi si scrive adesso:** a nessun thread in corso.

**Per la tabella di marcia:** K1 ed EB sono chiusi. Il lavoro 2 è una riga nuova prima di L2. La aggiorna il suo thread, se il coordinatore glielo dice.

## Testo di incarico pronto
> Prepara una forma del core v4 che usa meno Block RAM (cassetta nelle LUT, coda degli invii più corta), così che 324 core stiano meglio nella FPGA, e poi i comandi della prossima sintesi. Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md` e il paragrafo 2 di `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-k1-sintesi.md`, che contiene obiettivo, file permessi, trappole e prove di chiusura; per la sintesi il paragrafo 1; poi `docs/rtl-fpga/cl-v4-merge/RISULTATI.md`, `lab/rtl-fpga/cl-v4-exchange/README.md`, `lab/rtl-fpga/core-v4-shell/LEGGIMI.md` e il conto già fatto, `lab/rtl-fpga/lavori-lanciabili/less_bram.py`. Scrivi solo in `lab/rtl-fpga/fewer-bram/` e `docs/rtl-fpga/fewer-bram/`, cartelle nuove. Quando la parte in copia è pulita chiedi al coordinatore se l'innesto dell'orologio è chiuso e se nessun innesto delle memorie da file è aperto, e innesta solo dopo la sua risposta: i file veri che puoi cambiare sono elencati nel paragrafo 2. Per le prove lunghe vale la regola 4 di Mirco del 24/12 (istruzioni del progetto), che prevale su quello che `CLAUDE.md` dice di GitHub Actions: se fa finire prima una prova si usa, e per le macchine standard gratuite non serve un altro sì; mai macchine a pagamento, mai chiavi o dati privati nei log, al massimo 4 macchine insieme; il file è `.github/workflows/fewer-bram.yml`, nel checkout serve `fetch-depth: 0` e parte da un push che cambia un file apposta, sul ramo del tuo thread: sul ramo comune va solo il risultato pulito. Strumenti: `bash lab/rtl-fpga/installa.sh` per primo; Yosys è `yowasp-yosys==0.72.0.0.post1310` in un ambiente Python a parte (`FNX_YOSYS`), poi tclsh 8.6 (`FNX_TCLSH`) e il kit AWS intero al commit c0671419 (`FNX_KIT_BASE`). Codice e commit in inglese, documenti per Mirco in italiano semplice. Niente spese, niente cancellazioni, nessun server acceso: la sintesi la decide e la lancia Mirco. Nessuna misura già fatta da rifare, nessun messaggio agli altri thread. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dai tuoi file, fermati.

## Revisione
| Giro | Chi | Critici / alti / medi / bassi |
| --- | --- | --- |
| 1 | gstack `plan-eng-review` (`gstack/22-plan-eng-review-k1-sintesi.md`) | 0 / 0 / 0 / 0 aperti |
| 2 | revisore esterno nuovo (`gstack/23-revisore-esterno-k1-sintesi.md`) | 0 / 1 / 5 / 3, corretti tutti |
| 3 | un altro revisore nuovo (stesso file) | 0 / 0 / 2 / 3, corretti. **Pulito** |
