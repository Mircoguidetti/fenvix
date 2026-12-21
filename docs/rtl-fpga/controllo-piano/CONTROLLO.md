# Controllo del piano v4: ogni idea e decisione, dove sta o perché è fuori (18/12/2026)

Richiesta: Mirco, 18/12 08:10 UTC ("Fai partire controllo"), sul messaggio del coordinatore delle 08:10. Costo 0 €.
Nessun file del motore, del compilatore, dell'interprete o della fase 2 toccato. Programmi in
`lab/rtl-fpga/controllo-piano/`.

**Cosa vendiamo e a chi (riga di riferimento, `PIANO-v4.md` r. 36-38):** ore di simulazione RTL più veloci di
Verilator, dentro la CI, a startup di chip (RISC-V, IA) che usano Verilator e non comprano emulatori.

Etichette: MISURATO (misurato da noi), STIMATO (calcolo o giudizio nostro), RIPORTATO (fonte terza o altro file del
repo), DICHIARATO (detto da un venditore). "r." = riga del file al commit `924dc4a` del ramo `claude/agenti`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (letto):** `HANDOFF.md`, `CLAUDE.md`, `PIANO-v4.md` intero; in `docs/rtl-fpga/` le cartelle
  idee-fable, verifica-fable, esecuzione-selettiva, sovrapposizione, debug-e-luce, testbench-clienti, ordine-uvm,
  vendita (con landing), concorrenti, `CONCORRENTI-16-12.md`, provider, gemmini, aziende-ai, aziende-ai-revisione,
  capacita, contratti, fase1 e fase2 (risultati e limiti); in più `studi/prezzi/PREZZI.md` (fuori da
  `docs/rtl-fpga/`, non era nella lista del coordinatore) e `lab/rtl-fpga/verilator-veloce/RISULTATI.md`. Per ogni
  file ho letto la risposta breve, le raccomandazioni e le proposte, non tutte le righe dei rapporti gstack.
- **Verificato (programma):** i file in `/mnt/project-files/` sono copie di quelli del repo (diff: 0 righe diverse,
  tranne `testbench-clienti/STIMA.md`, dove il repo ha una nota in più del 17/12); `debug-fpga/memo-debug-v1..v3` sono
  versioni vecchie del v4; `lezione-chip` e `mappa-repo` non contengono idee né decisioni nuove (la mappa è del 14/12,
  le sue domande aperte §6.7 sono chiuse dai documenti dopo).
- **Verificato (git):** la misura di Gemmini (commit `35211c7`) è stata fatta prima del riparto dei registri della
  fase 2 (commit `9407c5b`, più recente).
- **Verificato (fonte):** Verilator "is mostly a two-state simulator, not a four-state simulator" (RIPORTATO,
  `docs/guide/languages.rst` r. 263 del repo github.com/verilator/verilator, ramo master, letto oggi).
- **NON verificato:** se le porte delle URAM della VU47P lasciano libera una porta per l'host (serve a N1); se il codice
  aperto di Lotus contiene i sorgenti di Vl-NTT e Vl-Chronos (serve a N7). Le durate delle aggiunte sono STIMATE.
- **Guardato, non letto per intero:** le 18 immagini caricate in `/mnt/project-files/uploads/hearth/`, viste insieme in
  piccolo. Sono schermate: domanda di quota F2 a 192 vCPU del 15/12 "Pending Amazon action", spazio di GitHub Actions
  usato al 100% (2,0 GB su 2 GB, si azzera il 01/01/2027), annunci di lavoro di Olix, bozze della pagina del sito, un
  thread del progetto. Nessuna contiene un'idea o una decisione che non sia già nella tabella; lo spazio di GitHub
  Actions pieno conta per una misura futura di Verilator (riga 57).

## In breve

1. **Il piano non era completo.** Su 60 idee e decisioni trovate: 9 sono nel piano, 11 sono fatte o superate, 19
   sono fuori con un motivo scritto, **17 mancano e dovrebbero esserci** (raggruppate in 9 aggiunte, N1-N9, più le
   correzioni di testo N0), 4 righe sono decisioni aperte di Mirco; in tutto le decisioni da prendere sono D1-D6, più tre non urgenti. Conteggio fatto da
   `lab/rtl-fpga/controllo-piano/conta_stati.py`, rifatto in `conta_stati.awk`: stesso risultato. Tabella nella
   sezione 1.
2. **Le aggiunte costano 0 €, tranne N2 (fino a 8,90 € di FPGA, da chiedere con la 5b), e 24-34,75 giorni di
   lavoro** (STIMATO, `lab/rtl-fpga/controllo-piano/somma.py`,
   rifatto in `somma.awk`: stesso numero). Sul calendario del piano spostano la fine della fase 6 di **3-5,5 giorni** (da 86,5 a
   89,5-92,0; nel caso alto N2, nella 5b, finisce mezza giornata dopo, a 92,5; STIMATO, `calendario.py` del piano rifatto con le righe nuove, secondo modo `calendario_awk.sh`: stesso
   risultato). Sul cammino critico stanno N1 (core della fase 3), N6 parte b, N7f (prova di Lotus sulle FPGA, dopo
   le sintesi della fase 4) e N2 solo come fine del progetto nel caso alto (nessun lavoro dipende da N2). Il debug sul motore vero va nella
   5b, dopo la prova finale, perché la fase 5 ha già il
   margine occupato da guscio e UVM (r. 478-481). Come nel piano, il calendario non conta le aggiunte del 17/12. Se Mirco dice no a N2 e N7 (D6), la fine si sposta
   di 2,5-4,5 giorni (89,0-91,0, `lab/rtl-fpga/controllo-piano/senza-d6/`, nei due modi). N4 e N6a nel calendario
   cadono prima di oggi perché il calendario parte dal 16/12: si fanno appena le aggiunte sono approvate, prima del core.
3. **Due correzioni al messaggio del coordinatore di stamattina, con la prova:**
   - **Esecuzione selettiva e scambio sovrapposto "si sommano": i dati del repo dicono di no, con il compilatore che
     abbiamo.** Il compilatore della fase 2 usa l'alternativa D (copia della logica, un solo scambio per ciclo,
     `fase2/FRA-FPGA.md` r. 85, "come RepCut"). Con D il guadagno dell'esecuzione selettiva è 1,00 (`esecuzione-selettiva/RISULTATO.md` r. 114 "per D solo 1,00", r. 132 "il salto selettivo qui non aggiunge
     niente", r. 255 "misurato 1,0001" dal revisore del giro 4, MISURATO). L'1,08-1,44× MISURATO vale per il disegno
     a giri, che la fase 2 non ha costruito. La decisione resta di Mirco (sezione 3, D1).
   - **Il debug "passo A in fase 5 a 0 €" è già fatto, sul modello.** La prova gratis dell'alternativa A, e anche
     della B, è chiusa nella fase 2 (MISURATO, `fase2/RISULTATI-fase2.md` r. 28; `fase2/DEBUG-B.md` r. 19: rigioco
     in Verilator con VCD identica byte per byte, fili compresi). Manca la versione sul motore vero (N2). E il punto
     della riga 63 del memo non è solo `$display`: è **leggere lo stato dei core dall'host**, che serve a `$display`,
     alla fotografia del debug, all'accesso "da dietro" di UVM (U3) e al "corri da solo" (N1).
4. **Da CEO non sono d'accordo con una scelta del coordinatore:** proponeva di mettere nel piano l'esecuzione
   selettiva e di lasciare fuori lo "spento" (knock-out). I dati dicono il contrario: lo spento toglie istruzioni in
   modo fisso e il nostro motore a istruzioni fisse lo sfrutta (MISURATO 1,095 su 11 carichi scritti per la prova
   che girano dalla RAM come un programma vero, `idee-fable/RISULTATI-RISVEGLIO.md` r. 25; una suite di test vera non è
   provata, r. 19); la selettiva su D dà 1,0001 (MISURATO dal revisore, sopra). 1,095 è vicino alla soglia di 1,15: è un
   buon risultato. La strada proposta è il knock-out più fine (circa 3 ore, 0 €, r. 103-107); la fonte stessa dice che
   è difficile e da misurare (r. 106-107). Lo
   metto nella riserva delle leve (sezione 2, R2), non lo decido io (D2).

## 1. Tabella: ogni idea e decisione

Stato: **PIANO** = c'è nel piano v4 (riga); **FATTO** = già chiuso con un risultato; **SUPERATO** = sostituito da un
risultato dopo; **FUORI** = non nel piano, con il motivo; **MANCA** = dovrebbe esserci, aggiunto (sezione 2);
**APERTO** = decisione di Mirco (sezione 3).

### Velocità del motore

| # | Idea o decisione | Fonte | Stato | Dove nel piano, o perché fuori (prova) |
| --- | --- | --- | --- | --- |
| 1 | Scambio sovrapposto al calcolo (sì di Mirco 16/12) | `sovrapposizione/RISULTATO.md` r. 21 | PIANO | `PIANO-v4.md` r. 275-325 |
| 2 | Alternativa D: copiare logica, un solo scambio per ciclo | `esecuzione-selettiva/RISULTATO.md` r. 26; `PIANO-copia-D.md`, `PIANO-ribilancia-D.md` | FATTO | costruita in fase 2 (`fase2/FRA-FPGA.md` r. 85). Il piano la elenca ancora come voce D futura (`PIANO-v4.md` r. 269): testo da aggiornare (sezione 2, N0) |
| 3 | Esecuzione selettiva (saltare i pezzi fermi), 1,08-1,44× | `esecuzione-selettiva/RISULTATO.md` r. 5 | DECISO NO (D1, Mirco 21/12) | con D vale 1,0001 (stesso file r. 114, r. 132, r. 255, MISURATO dal revisore) |
| 4 | Divisione bilanciata per giro | stesso file r. 134 | SUPERATO | con 10 µs resta molto sotto D (stesso file r. 134-137) |
| 5 | Obiettivo ambizioso 5,6-9,6× | `debug-e-luce/ceo-review-39x-contro-3x.md` r. 51 | SUPERATO | "non regge così com'è" (`esecuzione-selettiva/RISULTATO.md` r. 120-122) |
| 6 | Voce C della fase 2 (compilatore ottimizzato, +14 g) | `fase2/NUMERI.md` §3 | FUORI | non serve: R misurato 2,65-2,68 sotto la soglia (`NUMERI.md` r. 179) |
| 7 | Clock extra 375-500 MHz | piano v3 | PIANO | r. 267 (fase 2 voce B), r. 372 (fase 3 voce C) |
| 8 | Knock-out / "spento" (Fable 3), 1,095 su carichi dalla RAM | `idee-fable/RISULTATI-RISVEGLIO.md` r. 25, r. 103 | DECISO SÌ A R2 (D2, Mirco 21/12), FATTO | knock-out più fine misurato il 21/12: 1,119 con 266 core, sotto 1,15 (`idee-fable/RISULTATI-KO-FINE.md`); nella tabella delle leve (R2) |
| 9 | Banda verso l'host per lo spento | `idee-fable/RISULTATI-BANDA-HOST.md` r. 24 | FATTO | "la banda basta"; resta da misurare su F2 solo se lo spento entra |
| 10 | Fable idee 2, 7, 1, 4, 6, 8 (test non fatti) | `idee-fable/REVISIONE.md` r. 29, r. 246-256 | FUORI | in riserva: Mirco ha messo Gemmini prima delle altre idee (`PIANO-GEMMINI.md` r. 3-5); leve R4 |
| 11 | Fable 5 (tabella delle trasposizioni), 9 (rilassamento), 10 (versioni del chip) | stesso file r. 162, r. 214, r. 224 | FUORI | 5 già fatta (brevetto Cadence 2005); 9 perde per costruzione (r. 23); 10 è un altro prodotto, solo se Mirco lo vuole |
| 12 | Fable S1: casella postale in RAM host | `verifica-fable/VERIFICA.md` r. 87, r. 121 | MANCA | "è il disegno da provare nel passo 3a": la 3a oggi misura solo un circuito (r. 335) → N3 |
| 13 | Fable S2: invarianti probabili con guardia | stesso file r. 97, r. 123 | FUORI | leva di riserva R5 (serve un secondo carico di prova, 2-3 g) |
| 14 | Fable S3 parte 2: togliere le copie | stesso file r. 124; `sovrapposizione/RISULTATO.md` r. 102 | FUORI | leva di riserva R3 (+16% al massimo a 2 µs, STIMATO) |
| 15 | Fable P1-P4 (idee pazze) | stesso file r. 109 | FUORI | P3 e P4 basse (8% e 3% per Fable); P1 e P2 cambiano il prodotto |
| 16 | Idee "luce" giro 1: previsione e ritorno, riuso dei risultati | `debug-e-luce/office-hours-idee-luce.md` r. 107 | FUORI | già fatte da altri dal 2005 (KAIST, ASH, Cadence) |
| 17 | Idee "luce" giro 2: e-graph (4 g), fette di tempo (3,5 g) | `office-hours-idee-luce-giro2.md` r. 110 | FUORI | probabilità bassa (Manticore meno del 10% con un metodo simile, r. 108-109); e-graph nella riserva (R6) |
| 18 | Contatori copiati in 8 FPGA: 45% delle parole scambiate (A2) | `fase2/RISULTATI-fase2.md` r. 42 | FUORI | lavoro solo se t_x della 3a cresce con le parole: leva condizionata R7 |
| 19 | FPGA 0 riceve tutti gli ingressi del chip | `fase2/RISULTATI-fase2.md` r. 40 | MANCA | blocca chip con migliaia di ingressi: voce N6c, condizionata |
| 20 | F_LARGO: salvataggio dei temporanei in memoria (voce E) | `fase2/RISULTATI-fase2.md` r. 38 | MANCA | voce N6c, condizionata (serve solo se un chip si ferma lì) |

### Debug e prodotto

| # | Idea o decisione | Fonte | Stato | Dove nel piano, o perché fuori (prova) |
| --- | --- | --- | --- | --- |
| 21 | Lettura dello stato dei core dall'host, nel progetto del core | `debug-e-luce/memo-debug-v4.md` r. 63 | MANCA | il piano fa passare `$display` dal runtime (r. 69) ma il core non ha una via per leggere lo stato → N1 |
| 22 | Debug A e B, prova gratis sul modello | memo r. 115, r. 124-143 | FATTO | fase 2 (`RISULTATI-fase2.md` r. 28; `DEBUG-B.md` r. 19) |
| 23 | Debug A e B sul motore vero, registrazione degli ingressi | memo r. 71, r. 145 | MANCA | → N2 |
| 24 | Debug C (due corse sfasate) | memo r. 108 | FUORI | costa il doppio delle FPGA sempre (memo r. 110-112) |
| 25 | Nomi dei fili in FNX-IR (1,5 g) | memo r. 87 | SUPERATO | il rigioco in Verilator dà i fili con il nome (`DEBUG-B.md` r. 19) |
| 26 | Copiare la funzione di debug, non farne la differenza | `office-hours-copiare-o-distinguere.md` r. 74 | FATTO | decisione di metodo; nessun lavoro in più |
| 27 | "La nostra luce" = metodo + confronto con Lotus e FireAxe in fase 4 | `office-hours-nostra-luce.md` r. 74 | PIANO | r. 414 (con i numeri pubblicati) |
| 28 | Confronto con Lotus sullo stesso design | `CONCORRENTI-16-12.md` r. 17-21 | MANCA | "va stimata e approvata da Mirco prima della fase 4": il piano dice "da stimare" (r. 414) → N7 |

### Banco del cliente

| # | Idea o decisione | Fonte | Stato | Dove nel piano, o perché fuori (prova) |
| --- | --- | --- | --- | --- |
| 29 | "Corri da solo" (sì di Mirco 17/12) | `testbench-clienti/STIMA.md` §2 | PIANO | r. 376-404, r. 416 |
| 30 | UVM in fase 5, cocotb in 5b (ordine di Mirco 17/12) | `STIMA.md` §3-4; `ordine-uvm/gstack/` | PIANO | r. 443-525 |
| 31 | UVM "a transazioni" | `STIMA.md` r. 232 | PIANO | piano B dopo la fase 6 (r. 503-505) |
| 32 | Più clock e reset asincrono (U6) | `STIMA.md` r. 201; `aziende-ai/ANALISI.md` r. 469 | MANCA | nel piano solo come voce 9 della sezione 9, "senza fase né padrone" (r. 492-496, r. 601) → N5 |
| 33 | Valori X (quattro stati) | `fase1/RISULTATI-fase1.md` r. 43; memo r. 67 | FUORI | il cliente usa Verilator, che è a due stati come noi (RIPORTATO, manuale Verilator, sopra) |
| 34 | Memorie caricate da file | `aziende-ai/ANALISI.md` r. 460 | PIANO | r. 432 (primitive della fase 5) |

### Chip IA e capacità

| # | Idea o decisione | Fonte | Stato | Dove nel piano, o perché fuori (prova) |
| --- | --- | --- | --- | --- |
| 35 | Gemmini nel banco (decisione di Mirco 17/12) | `gemmini/PIANO-GEMMINI.md` r. 3 | FATTO | passa uguale a Verilator (`RISULTATI-GEMMINI.md` §In breve) |
| 36 | Limiti del compilatore su Gemmini (registri, memorie, VCPL fermo a circa 3.300) | `RISULTATI-GEMMINI.md` r. 126-133 | MANCA | nessuna fase li ha presi; misurati prima del riparto dei registri → N6 |
| 37 | Rimisurare su Gemmini knock-out, idea 7, sovrapposizione | stesso file r. 165-167 | FUORI | come le idee di Fable (riga 10): riserva |
| 38 | Memoria più grande di lr10 entro 64 KiB (O7) | `capacita/CAPACITA.md` r. 282 | MANCA | se non sta, il core o il compilatore cambiano: va saputo prima del core → N4 |
| 39 | Memoria dati diversa per core, +57-58% di core per FPGA (O8) | stesso file r. 281 | MANCA | è una scelta del core della fase 3 → N4 |
| 40 | Programma condiviso fra core (O5, idea I1) | stesso file r. 279 | MANCA | è una scelta del core e dell'ISA → N4 |
| 41 | Tetto del programma dopo il salvataggio dei registri (O2) | stesso file r. 276 | SUPERATO | la fase 2 ha usato il riparto e la corsa k 80 compila (`NUMERI.md` r. 175-181) |
| 42 | Porte per operazione con Yosys, quota di Gemmini, porte di un chip IA (O3, O4, O6) | stesso file r. 277-280 | FUORI | numeri per spiegare la capacità, nessuna fase li usa |
| 43 | Idee per le aziende IA I1-I7 | `aziende-ai/ANALISI.md` r. 482 | FUORI | prove a 0 €, ognuna con il sì di Mirco; nessuna fase le usa (I1 tocca O5, in N4) |
| 44 | Riga del cliente nuova (S1) | `aziende-ai-revisione/REVISIONE.md` r. 187 | APERTO (non urgente) | serve nel messaggio della fase 6, non prima |
| 45 | Banco del cliente prima della velocità (S2) | stesso file r. 194 | FATTO | decisa: UVM in fase 5 (r. 451) |
| 46 | Prezzi di ZeBu Cloud e Palladium Cloud (S3) | stesso file r. 198 | FATTO | "nessun prezzo orario pubblico" (`studi/prezzi/PREZZI.md` r. 123) |
| 47 | Censimento più largo (S5) | stesso file r. 202 | FUORI | ricerca di mercato, nessuna fase la usa |

### Vendita, concorrenti, provider

| # | Idea o decisione | Fonte | Stato | Dove nel piano, o perché fuori (prova) |
| --- | --- | --- | --- | --- |
| 48 | Prima vendita: Marketplace con offerta privata | `vendita/COME-VENDERE.md` r. 190 | MANCA (solo la decisione) | serve in fase 6; la sezione 9 del piano non la elenca → voce nuova in §9 (N0) |
| 49 | Compilatore e runtime senza chiamate a noi; compilatore come pacchetto chiuso | stesso file r. 219-224 | MANCA | "costano poco ora e molto dopo" → regola in fase 4, lavoro in fase 6 (N9) |
| 50 | Nitro Enclave come difesa | stesso file r. 207 | FUORI | difesa pronta, non subito; prova solo con il sì di Mirco e con una sessione F2 già pagata |
| 51 | Prezzi di Fenvix (tre prezzi) | `studi/prezzi/PREZZI.md` r. 35 | MANCA (solo la decisione) | dipende da S della fase 4: voce nuova in §9 (N0) |
| 52 | Messaggio "niente sintesi a ogni modifica" da provare con un numero | `concorrenti/VERIFIRE.md` r. 145 | MANCA | il piano misura solo la velocità → N8 |
| 53 | Seguire le release di FireSim e SilverLining | stesso file r. 155 | FUORI | sorveglianza: un controllo all'inizio della fase 4 e della 6, dentro N8 |
| 54 | Restare su F2; testbed solo per una misura pubblicabile | `provider/CONFRONTO-PROVIDER-FPGA.md` r. 41 | PIANO | tutto il piano; ma l'ordine dei testbed della 3a (E1-E4) non è entrato (r. 348-349 ha solo OCT) → N3 |
| 55 | Misurare anche lo scambio avviato dalla FPGA, non solo con il driver | stesso file r. 67-71 | MANCA | → N3 |
| 56 | GEM e Parendi nel confronto | piano v3 | PIANO | r. 414 |
| 57 | Verilator su macchine GitHub gratuite: 1,62-1,85 volte la nostra macchina vecchia sui chip grandi; aperti Verilator a più thread e CPU da banco | `lab/rtl-fpga/verilator-veloce/RISULTATI.md` r. 35, r. 47-53 | FUORI | il termine di confronto del piano è il 9,27 kHz di Parendi su lr10, preso su un server Xeon 6348 da 56 core; sulla stessa riga l'EPYC 9554, più nuovo, dà 6,27 kHz (RIPORTATO, Parendi tab. 3, `lab/rtl-fpga/dati/parendi_tab3.csv` riga lr10; le due macchine sono nella tab. 2 dell'articolo: 2 × 28 e 2 × 64 core). Toglierla è deciso da Claude, da rivedere. Una misura su 4 vCPU e sul 64 core non si confronta con quel numero: nessun lavoro di piano |
| 58 | Sette pagine del sito | `vendita/landing/PIANO-PAGINE.md` r. 107-109 | APERTO (non urgente) | sito, non motore; la domanda "Sì a questo piano?" aspetta Mirco (oggi c'è solo la Home, repo `fenvix-landing`) |
| 59 | A 3× le regressioni notturne non si vendono: servono S ≥ 13,6 contro Verilator multithread, S ≥ 41,3 contro Verilator a 1 thread su tutti i core | `studi/prezzi/PREZZI.md` r. 60-66, r. 229-239 | MANCA | il piano usa la regressione come ripiego in tre catene (r. 271, r. 346, r. 419) senza dirlo → nota nelle tre voci (N0) |
| 60 | Più cicli per ogni scambio (BatchSim) | `verifica-fable/verdetto-fable.md` r. 48 | FUORI | solo se lo scambio misurato supera 15-20 µs: leva di riserva R8 |

In più una decisione del piano stesso non è chiusa: **quando scrivere l'ISA v4 dello scambio sovrapposto** (fino al 19/12 "ISA v2": il 2 l'ha preso il banco dei registri diviso, il 3 la regola degli ingressi, `contratti/ISA.md` §9) rispetto al
core della fase 3 (`PIANO-v4.md` r. 310-318, "decisione di Mirco alla fine della fase 2"). La fase 2 è chiusa il 18/12
(`RISULTATI-fase2.md` r. 1): la decisione è dovuta adesso (D4).

Conteggio per stato (programma `conta_stati.py`, rifatto in `conta_stati.awk`, uscite `risultato_conta_stati*.txt`):
PIANO 9, FATTO 7, SUPERATO 4, FUORI 19, MANCA 17, APERTO 4; totale 60. Le righe MANCA sono raggruppate per fase nelle
aggiunte N0-N9.

## 2. Aggiunte al piano (stime da senior, lavoro per lavoro)

Tutte 0 €, tranne le ore di FPGA di N2 (fino a 8,90 €). Durate in giorni del piano (la stessa unità delle tabelle della sezione 6 del piano), STIMATE. Le righe
sono in `lab/rtl-fpga/controllo-piano/lavori.csv` (caso alto) e `minimo/lavori.csv` (caso basso).

### N0. Testo del piano (0 g)

- r. 269: la voce D della catena della fase 2 è fatta (D è il compilatore della fase 2): si scrive "fatta".
- Sezione 9, voce 8: aggiungere tre decisioni di Mirco dopo i numeri della fase 4: forma della prima vendita
  (Marketplace con offerta privata, `COME-VENDERE.md` r. 190), prezzo (`studi/prezzi/PREZZI.md`) e prova gratuita per il
  cliente (`COME-VENDERE.md` r. 227-232: "la scelta è di Mirko insieme al prezzo").
- Catene della fase 2 (voce E, r. 271), della 3a (voce B, r. 346) e della fase 4 (voce B, r. 419): accanto alla
  regressione si scrive che a 3× le regressioni notturne non si vendono (servono S ≥ 13,6, STIMATO,
  `studi/prezzi/PREZZI.md` r. 60-66): il ripiego vale come numero tecnico, non come prodotto da vendere.

### N1. Fase 3: leggere e scrivere lo stato dei core dall'host (2,5-4 g, sul cammino critico)

Perché: la riga 63 del memo; senza, `$display` e `$finish` della fase 5 (r. 69), la fotografia del debug (N2), il
"corri da solo" su un segnale (r. 389) e la lettura "da dietro" di UVM (U3, r. 467) non hanno una via sulla FPGA. La
scrittura serve a ripristinare una fotografia (oggi impossibile su FPGA, r. 471) e al deposito di U3. Se si aggiunge
dopo le 30 sintesi, servono 1-2 sintesi in più (14,50-29 €, stesso prezzo di r. 403).

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Voce nel contratto `CL.md` e regola nell'ISA (solo fra due Vcycle, a motore fermo), chiesta al padrone dell'ISA | 0,5 g | testo breve; la regola dei contratti della sezione 5 |
| Porta dell'host sulle memorie e sui registri dei core, in RTL | 1-2 g | il caricamento delle istruzioni (r. 362) scrive già nella memoria dei core: si estende la stessa via a dati e registri |
| Prove in Verilator: tutto lo stato letto uguale al modello C++ a fine Vcycle; scrittura e rilettura; nessun effetto a motore in corsa | 1 g | come le prove del core |
| Scrittura dello stato (ripristino della fotografia) | 0-0,5 g | stessa porta; 0 se la porta è già a due vie |
| **Totale** | **2,5-4 g, 0 €** | dentro le sintesi già in piano |

Piano B: se una porta in più non entra (le URAM sono a due porte e il core le usa già: NON VERIFICATO), un programma di
"scarico" che l'host carica fra due Vcycle e che manda fuori lo stato con `XSEND`: nessun RTL, 1-2 g nel runtime della
fase 4, più lento (da misurare in fase 3). Serve una regola nuova nell'ISA, perché oggi il programma si carica una volta
sola (`contratti/ISA.md` r. 57 della versione 2; era la r. 46 della versione 1).

Con l'ISA v4 (due cicli in volo, stato in doppia copia, r. 282-287) la regola "a motore fermo fra due Vcycle" va
riscritta: la lettura deve prendere la copia del ciclo giusto. Si stima con l'ISA v4, come gli altri costi che l'ISA
v4 porta (r. 286-287).

### N2. Fase 5b: debug a fotografia sul motore vero (5,5-7,5 g, dopo la prova finale della fase 5)

Perché: memo r. 71 (registrare gli ingressi), r. 115 (A poi B), r. 145 (le parti vere si stimano nelle fasi 3-5).

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Nel runtime host: comando "fotografia" (usa N1) e anello degli ingressi degli ultimi W + K cicli; comando `debug` nella riga di comando | 2-2,5 g | il runtime scrive già gli ingressi a ogni Vcycle; il comando 0,5 g |
| Fotografie periodiche ogni K cicli (alternativa B), con il costo di una fotografia misurato | 1-1,5 g | la dimensione dello stato di lr10 non è nota (memo r. 149) |
| Collegare `debug_a.py` e `debug_b.py` della fase 2, usati da fuori, alla fotografia letta dalla FPGA | 0,5-1 g | oggi leggono la fotografia dal modello C++ |
| Prova su 1 FPGA: errore messo apposta al ciclo N, forme d'onda uguali a Verilator nella finestra | 1-1,5 g | 2-4 h di f2.6xlarge (sotto) |
| gstack e revisore | 1 g | come le altre righe |
| **Totale** | **5,5-7,5 g, fino a 8,90 € di FPGA** | |

Piano B: se gli ingressi da registrare sono troppi, prima versione solo con test sintetizzabili (memo r. 119-120, già
voce B della fase 5); se le fotografie periodiche costano troppo, solo A (rilancio fino a N − W). Dove: nella 5b, dopo la
prova finale della fase 5, come cocotb. Motivo: la fase 5 ha già il margine occupato da guscio e UVM (12,08-12,50 g col
rimedio su 13,5, r. 478-481): anche con la sola parte A dentro la fase 5 mancherebbero 3,6-4 g (conto della revisione,
`gstack/02-plan-eng-review.md`), e nessun lavoro della fase 6 usa il debug. Deciso da Claude, da rivedere. Le ore su
FPGA (2-4 h di f2.6xlarge) non sono più dentro le 40 h della prova finale: fino a 8,90 € (4 h × 1,98 $/h ÷ 1,0855 × 1,22, come `PIANO-v4.md` r. 191),
da chiedere con la 5b. Anche il lavoro stesso va approvato da Mirco: il memo dice "questo memo propone, Mirco decide"
(memo r. 6), e il suo sì del 15/12 copriva solo la prova gratis della fase 2 (D6).

### N3. Fase 3a: due modi di scambio e testbed in ordine (1,5-2 g)

Perché: Fable S1 (`VERIFICA.md` r. 87, r. 121) e il consiglio del confronto dei provider (`CONFRONTO-PROVIDER-FPGA.md`
r. 67-71: una chiamata al driver costa circa 30 µs, uno scambio lanciato dalla FPGA sotto 3 µs, RIPORTATO su FPGA
Paderborn): se la 3a misura solo il driver, misura il driver e non il percorso.

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Conto del carico: matrice 8 × 8 dei byte per ciclo dai programmi della fase 2 (64 core, k 80 e k 96), con i vincoli di PCIM (risposta entro 8 µs, niente attraversamento dei 4 KB) | 0,5 g | `VERIFICA.md` r. 121; i dati ci sono in `fase2/risultati/` |
| Secondo modo nel circuito di misura: la FPGA scrive in memoria host con PCIM e l'altra legge con attesa attiva, accanto al modo con il driver | 1-1,5 g | stesso circuito, stessa sessione da 4 h di f2.48xlarge: 0 € in più |
| Catena 3a voce E: Open Cloud Testbed sostituito dall'ordine E1 HACC ETH, E2 Paderborn, E3 EPCC, E4 OCT | 0 g | testo (`CONFRONTO-PROVIDER-FPGA.md` r. 41-46) |

Piano B: se PCIM non regge gli 8 µs, si tiene solo il modo con il driver (come oggi).

### N4. Prima del core della fase 3: tre misure che decidono la forma del core (1-1,5 g)

Perché: `CAPACITA.md` r. 279-282. Il core si sintetizza 30 volte: cambiare la memoria per core dopo vuol dire sintesi
nuove.

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| O7: memoria più grande di lr10 dalla sua configurazione (cache e scratchpad), contro i 64 KiB per core | 0,5 g | la configurazione di lr10 è nella fonte di Parendi; il FNX-IR di lr10 non c'è (`RISULTATI-fase2.md` r. 14) |
| O8: quante URAM di dati servono se le memorie stanno solo in alcuni core (programmi già compilati) | 0,25-0,5 g | `CAPACITA.md` r. 281: circa 1 h la conta |
| O5: quanta memoria di programma si risparmia con un programma condiviso fra core uguali (64 core, Gemmini) | 0,25-0,5 g | stesso metodo, programmi già compilati |

Le misure le faccio io (0 €). Le scelte O5 e O8 restano di Mirco (`CAPACITA.md` r. 279 e r. 281 le scrivono
"decisione di Mirco"): le porto con i numeri (D5). O7 non è una scelta: è un vincolo da sapere. Piano B per O5 e O8:
una memoria di programma e una di dati per core, come oggi (le righe "Piano B" di `CAPACITA.md` r. 279 e r. 281). Piano B
per O7: se la memoria di lr10 non sta in 64 KiB, una memoria divisa fra due core nel compilatore (oggi non c'è:
3-5 g, STIMATO, con plan-eng-review prima) oppure 4 URAM per i core che la tengono.

### N5. Più clock e reset asincrono (U6) (8,5-11,5 g, in parallelo)

Perché: limite vero del motore oggi (FNX-IR un solo clock), in 4 aziende IA su 13 (`ANALISI.md` r. 469); senza, la
prova dell'estraneo della fase 6 (r. 533) fallisce se il design pubblico ha più clock, e UVM su chip con più clock
non si può offrire (r. 492-496).

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| FNX-IR v2: clock di ogni registro e rapporto fra i clock, solo dentro il convertitore e l'interprete; verso il compilatore esce ancora un FNX-IR a un clock | 1 g | contratto del padrone FNX-IR (fase 1 chiusa: passa a questo lavoro) |
| Convertitore: clock con rapporto intero che arrivano da fuori (porte del chip, o porte di clock con abilitazione) diventano un solo clock base con un'abilitazione per dominio | 2-3 g | motore, ISA e compilatore non cambiano: un'abilitazione è logica normale (STIMATO) |
| Interprete e prove contro Verilator su un chip con 2 clock (uno nostro piccolo, uno pubblico) | 3-4 g | Verilator simula più clock da solo |
| Reset asincrono trattato al tick base, con il limite scritto | 0,5 g | uguale a Verilator ai fronti; diverso fra due fronti |
| Guscio della fase 5 con più clock: gli ingressi passano al fronte del loro dominio | 0,5-1,5 g | il guscio oggi segue un clock solo (r. 445); stima della revisione |
| gstack e revisore | 1,5 g | contratto nuovo |
| **Totale** | **8,5-11,5 g, 0 €** | un thread suo, dopo la fase 2, prima della prova della fase 6 |

Limite trovato dalla revisione (`gstack/02-plan-eng-review.md`, rilievo 3): la trasformazione è esatta ai fronti solo
per clock e reset che arrivano da fuori. Per un clock fatto da un registro del chip (divisore) o un reset fatto da un
sincronizzatore, un registro sul clock diviso legge il valore nuovo secondo SystemVerilog, mentre FNX-IR legge quello
di inizio ciclo: un ciclo di differenza (STIMATO dalla regola dello standard, non provato con Verilator). Quindi nella
v1 il convertitore ferma con un messaggio i clock generati dentro il chip. Piano B: clock senza rapporto intero e clock
generati dentro il chip dichiarati non supportati nella v1, con un messaggio; il caso del divisore si stima a parte,
con una prova contro Verilator (circa 10 minuti, 0 €) come primo passo del thread.
Costo nascosto da misurare: un multiplexer in più per registro dei domini lenti (istruzioni in più).

### N6. Gemmini e i limiti del compilatore per i chip IA (1-1,5 g, più lavoro condizionato)

Perché: il mercato principale sono i chip IA (`PIANO-GEMMINI.md` r. 3-4, decisione di Mirco); i tre limiti di
`RISULTATI-GEMMINI.md` r. 126-133 non hanno un padrone.

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| a. Rimisurare Gemmini (piccolo e di serie) con il compilatore di fine fase 2, usato da fuori | 0,5 g | la misura è di prima del riparto dei registri (git): il limite dei 2.048 registri può essere già sparito |
| b. Gemmini sulla FPGA in fase 3, accanto a PicoRV32 e Rocket piccolo | 0,5-1 g | dentro le 60 h di f2.6xlarge (r. 365); sta in 1 FPGA (80 core, `CAPACITA.md` §1) |
| c. Condizionati, solo se a. li mostra ancora (o un chip del cliente li tocca): memorie che non si dividono, VCPL fermo, FPGA 0 con tutti gli ingressi (riga 19), salvataggio dei temporanei (riga 20) | da stimare dopo a., con plan-eng-review | oggi non si sa se esistono ancora |

Piano B per a: se una corsa non finisce sulla macchina da 15 GB, si rimisura solo Gemmini piccolo e si scrive il
limite. Piano B per b: se Gemmini di serie non sta con il core vero, Gemmini piccolo (8 × 8).

### N7. Fase 4: Lotus sullo stesso design (2-3,75 g)

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Controllare se il codice aperto di Lotus ha i sorgenti di Vl-NTT e Vl-Chronos | 0,25 g | `CONCORRENTI-16-12.md` r. 17-19 |
| I due design nel nostro flusso (convertitore, compilatore) e velocità sul modello | 1-2 g | il flusso c'è; possibili costrutti nuovi |
| Velocità sulle FPGA, dopo le 20 sintesi della fase 4 | 0,5-1 g | dentro le 30 h di f2.48xlarge della fase 4 (r. 414); sta sul cammino critico |
| gstack e revisore | 0,25-0,5 g | |

Va approvato da Mirco prima della fase 4 (`CONCORRENTI-16-12.md` r. 20: "va stimata e approvata da Mirco"): qui c'è la
stima, il sì è D6. Piano B: senza sorgenti, o senza il sì, solo i numeri pubblicati (come oggi). La strada (b) (lr10 nel compilatore di Lotus) la propongo solo se la (a) non si può fare, e la decide Mirco (D6): al nostro compilatore lr10 chiede 256 GiB (r. 412); quanta memoria serva a quello di Lotus non è misurato
(STIMATO: simile), quindi probabilmente ore di r7i a pagamento, con il sì di Mirco.

### N8. Fase 4: il numero "da modifica dell'RTL a test finito" (1 g)

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Tempo di compilazione nostro su lr10, già nelle 60 h di r7i (r. 412): solo registrarlo bene | 0 g | |
| Tempi di costruzione pubblicati (FireSim, VeriFire 30 min), controllo della frase di Oboe, release di FireSim e SilverLining | 0,5 g | `VERIFIRE.md` r. 145-155 |
| Tabella per la pagina della fase 6; gstack e revisore | 0,5 g | |

Piano B: se il tempo di compilazione su lr10 non si può registrare (corsa fermata), si misura sul Rocket a 64 core
sulla macchina da 15 GB. La sintesi di un chip del cliente su F2 per misurarlo noi (9,97-14,50 €, `VERIFIRE.md` r. 150) resta fuori: chiede il
sì di Mirco.

### N9. Fase 4 e 6: pacchetto chiuso, nessuna chiamata a noi (1-2 g)

- Fase 4, regola di disegno del runtime (0 g): nessuna chiamata a servizi nostri.
- Fase 6: compilatore e runtime installati come pacchetto chiuso con gli strumenti esterni così come sono (1-2 g).
  Piano B: pacchetto da sorgenti in un'immagine nostra, solo per la prova nel nostro conto.

### Riserva delle leve di velocità (nessun lavoro finché la 3a non dà t_x, tranne R2 deciso da Mirco il 21/12)

Oggi lr10 sta dentro il traguardo con margine 1,40-1,65 a 2 µs e 1,07-1,26 a 10 µs (STIMATO, `RISULTATI-fase2.md`
§Il numero). Le leve servono se la 3a misura uno scambio lento. Ordine: dal costo più basso.

| # | Leva | Guadagno | Costo | Fonte |
| --- | --- | --- | --- | --- |
| R1 | Scambio sovrapposto | fino a 4,30× invece di 3,08× a 10 µs (STIMATO, limite alto) | 20 g, già nel piano | `sovrapposizione/RISULTATO.md` r. 21 |
| R2 | Knock-out più fine (spento) | 1,119 con 266 core (MISURATO il 21/12; +1,3% su S' con la stessa pulizia, ±1,5%; soglia 1,15 non raggiunta; con tutte le 16 istanze 1,146 (MISURATO, F2; che non basti per 1,15 è STIMATO); K più alto fino a 2.600: nessuna costante in più per F-provato); strade: K più alto e carichi nuovi (0 €, poche ore, guadagno atteso piccolo), divisione attenta alla memoria nel compilatore (via di Mirco) | fatto (2,5 h, 0 €) | `idee-fable/RISULTATI-KO-FINE.md` |
| R3 | Togliere le copie (S3 parte 2) | fino a +16% a 2 µs (STIMATO) | 1-2 g | `VERIFICA.md` r. 124 |
| R4 | Fable 2 e 7 (scheletro, chip compilato col suo programma) | non misurato | 3 h e 1,25 g | `idee-fable/REVISIONE.md` r. 246-256 |
| R5 | Invarianti con guardia (S2) | non misurato | 2-3 g | `VERIFICA.md` r. 123 |
| R6 | E-graph nel compilatore | meno del 10% in Manticore (RIPORTATO) | 4 g | `office-hours-idee-luce-giro2.md` r. 108-110 |
| R7 | Contatori non copiati (A2) | solo se t_x cresce con le parole | da stimare | `RISULTATI-fase2.md` r. 42 |
| R8 | Più cicli per ogni scambio (BatchSim) | solo se lo scambio misurato supera 15-20 µs | da stimare | `verifica-fable/verdetto-fable.md` r. 48 |

L'esecuzione selettiva non è nella riserva: Mirco ha deciso D1 il 21/12 (no). Su D vale 1,0001 (MISURATO dal revisore,
`esecuzione-selettiva/RISULTATO.md` r. 255). R2 si fa subito, prima della 3a (D2, 21/12): 0 €, risultato in
`idee-fable/RISULTATI-KO-FINE.md`.

## 3. Decisioni di Mirco (aperte il 18/12, prese: D5 il 18/12, D1-D4 e D6 il 21/12/2026)

**Prese.** D5: Mirco, 18/12 12:59 UTC, "O8 sì, O5 no per ora" (`n4-memoria/N4-MEMORIA.md` r. 90-91). D1, D2, D3, D4
e D6: Mirco, 21/12 11:51 UTC, "Sì a tutto" alle raccomandazioni della colonna di destra qui sotto (messaggio del
coordinatore delle 11:45 UTC). Quindi: D1 no alla selettiva; D2 sì al knock-out più fine (R2) e no alla misura
insieme; D3 sì alla spesa della 3a (il giorno della prima macchina pagata si chiede comunque il sì a quella spesa, e
non prima della quota F2); D4 core su ISA v1 subito, ISA v4 in parallelo, scelta con i due costi prima delle 30
sintesi; D6 sì a N2 (fino a 8,90 €, chiesti con la 5b) e a N7 strada (a). Cosa cambia nel piano: `PIANO-v4.md`
sezione 11, "Decisioni D1-D6 di Mirco". La tabella qui sotto resta com'era il 18/12, con la colonna "Decisione" in più.

| # | Domanda | Cosa dicono i dati | Mia raccomandazione | Decisione |
| --- | --- | --- | --- | --- |
| D1 | Esecuzione selettiva nel piano? | 1,08-1,44× sul disegno a giri (MISURATO); 1,0001 su D, che è il compilatore che abbiamo (`esecuzione-selettiva/RISULTATO.md` r. 114, r. 132, r. 255) | No. Al suo posto lo spento (R2), che lavora con istruzioni fisse | No (21/12) |
| D2 | Misura 0 € di selettiva + spento insieme? | spento 1,095 MISURATO su carichi dalla RAM; selettiva su D 1,0001 | Prima R2 (3 h, 0 €); la misura insieme non serve finché la selettiva su D resta a 1,00 | Sì a R2, no alla misura insieme (21/12) |
| D3 | Sì alla spesa della fase 3a | 78,46 € stimati, tetto 129,46 € (`PIANO-v4.md` r. 344); N3 non cambia la spesa | Sì: è l'unico dato che manca al numero (margine a 10 µs 1,07-1,26) | Sì (21/12); sì alla spesa il giorno della prima macchina |
| D4 | ISA v4 prima o dopo il core della fase 3? | strada 1: ISA v4 prima delle sintesi (+3 g più il cambio del core); strada 2: core v1, poi sintesi in più (r. 310-318). Il core parte solo quando il generatore ha compilato un chip vero con la sua ISA (r. 63): con l'ISA v4 vuol dire almeno 8 g dopo (0,5 + 2,5 + 5, r. 291-293) | Il core parte sull'ISA v1 adesso (regola r. 63 rispettata, nessun ritardo); l'ISA v4 si scrive in parallelo; prima delle 30 sintesi si confrontano il costo del cambio del core e quello delle sintesi in più, e si sceglie con quei due numeri | ISA v1 subito, v4 in parallelo (21/12) |
| D5 | Programma condiviso fra core (O5) e memoria dati solo in alcuni core (O8)? | da misurare in N4 (0 €) | decidere con i numeri di N4, prima del core della fase 3 | O8 sì, O5 no per ora (18/12) |
| D6 | Sì a N2 (debug sul motore vero, 5b) e a N7 (Lotus sullo stesso design, fase 4), e quale strada per Lotus: (a) i loro design nel nostro motore, (b) lr10 nel loro compilatore? | i file li lasciano a Mirco (memo-debug-v4 r. 6; `CONCORRENTI-16-12.md` r. 18-21); stime e piani B in §2; la (b) non è stimata in memoria e probabilmente chiede ore di r7i | sì a N2 (fino a 8,90 € chiesti con la 5b) e a N7 strada (a), 0 €; la (b) solo se la (a) non si può fare. Se no a N2: si spedisce senza debug sul motore vero e resta la prova sul modello della fase 2 | Sì a N2 e a N7 strada (a) (21/12) |
| - | Riga del cliente nuova (S1) | `aziende-ai-revisione/REVISIONE.md` r. 187 | non urgente: serve in fase 6 | aperta |
| - | Sette pagine del sito | `vendita/landing/PIANO-PAGINE.md` r. 109 | non urgente: non tocca il motore | aperta |
| - | Sì a N5 (più clock) | già voce 9 della sezione 9 | sì, in parallelo, prima della fase 6 | già voce 9 |

## 4. gstack e revisore esterno

Skill gstack (repo garrytan/gstack, commit `a7273c0`, non installata: sezioni lette e seguite a mano da istanze di
Claude separate; gli script `bin` saltati): `plan-ceo-review` (HOLD SCOPE) e `plan-eng-review`. Revisore esterno: ogni
giro un'istanza di Claude nuova con solo i file e la domanda (Codex non è installato). Rapporti in `gstack/`.

| Giro | Skill | CRITICO | ALTO | MEDIO | BASSO | Revisore esterno | Esito |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | plan-ceo-review | 0 | 4 | 3 | 5 | 0 C, 0 A, 3 M, 3 B | NON PULITO (skill); corretti tutti (`04-...`) |
| 1 | plan-eng-review | 0 | 0 | 4 | 5 | (stesso giro) | PULITO; corretti |
| 2 | plan-ceo-review | 0 | 0 | 3 | 6 | 0 C, 1 A, 2 M, 5 B | NON PULITO (esterno); corretti tutti (`07-...`) |
| 3 | plan-ceo-review | 0 | 0 | 1 | 3 | 0 C, 0 A, 2 M, 5 B | **PULITO** tutti e due; medi e bassi corretti (`10-...`) |
| 4 | plan-ceo-review sulle correzioni del giro 3 | 0 | 0 | 0 | 3 | (stessa istanza, solo file e domanda) | **PULITO**; i 3 BASSI corretti nel testo, non riletti |

Decisioni prese da Claude ai punti di approvazione, da rivedere: N2 nella 5b; N10 tolta; ordine delle leve di riserva;
raccomandazioni di D1-D6 (sono raccomandazioni, le decisioni restano di Mirco).
