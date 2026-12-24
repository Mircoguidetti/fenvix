# plan-ceo-review (HOLD SCOPE), soglie 4× Verilator e 5× VCS, 24/12/2026

**Esito: NON PULITO. 0 CRITICO, 1 ALTO, 5 MEDIO, 4 BASSO.** La decisione di Mirco non è in discussione.

Decisione bloccata (24/12, 18:50, "Sì, 5× contro VCS"): "Cambio la tabella di marcia: per vendere sul chip grande serve 5× VCS, test compreso. Prima di andare da un cliente serve 4× Verilator, misurato da noi."

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** `git diff` dei 6 documenti; `TABELLA-DI-MARCIA.md` e `SINTESI.md` letti interi, `OBIETTIVO.md`, `COSTO-CLIENTE.md`, `VELOCITA-SIMULATORI-A-PAGAMENTO.md` letti, `PIANO-v4.md` nelle parti su UVM, VCS e costi; ricerca di 2,45 e dei numeri che ne vengono; motore minimo rifatto con la formula di `uvm55.py`; ore della tappa 7.
- **NON verificato:** la scheda originale (ho solo il testo che mi è stato dato); date e prezzi all'origine; le ricerche web. Esclusi `lavori-lanciabili/` e `uvm-reference-bench/`, di altri thread.
- **Skill:** gstack letto e seguito a mano. Saltati: script di avvio, registri, telemetria, domande e voce esterna, come chiesto. Il revisore esterno va lanciato a parte. Le correzioni sono proposte, non applicate.

## Risposte
- **4× e 5× scritti ovunque?** Sì in tutti e 6 i documenti. In `VELOCITA` c'è però una condizione in più attribuita a Mirco (M1).
- **Il 2,45× è ancora dato per valido?** Come numero nudo nel piano e nella tabella no. Ma nel piano restano validi i numeri che ne vengono (A1), e in `OBIETTIVO.md` il test di riferimento e il §4 (M2).
- **Date:** nessuna da spostare. Il 4× si misura nella tappa 7 (22/02), prima del prodotto (06/03). Manca il posto del 5× (M3).
- **Costi:** reggono. La tappa 7 conta circa 10 ore per tre corse da 8 ore: a 2,45× erano 9,8, a 4× sono 6. I 110 € ora sono prudenti. Il totale di 2.204 € non cambia, ma non contiene la prova del 5×.

## Rilievi

### A1. ALTO. Il piano dice ancora che basta un motore da 2,69-2,87×: è il conto del 2,45×
- `PIANO-v4.md` r. 86-88: "Quanto deve fare il motore: per il test di riferimento almeno 2,69-2,87×. lr10 vero è stimato a 4,9-8,6× [...] sulla carta basta". Le r. 78-79 chiedono ancora 2,3-2,4× con 3 corse per compilazione; la r. 92 ora dice una corsa.
- **Prova 1:** `lab/rtl-fpga/tabella-di-marcia/uvm55.txt` r. 9: "to give 2.45x with packets, bench 20 %: engine 2.69 (no trip), 2.87 (2.5 us)".
- **Prova 2:** stessa formula, pacchetti che alleggeriscono il banco 4 volte, viaggio da 0 a 2,5 µs:

| Per dare | Banco 20% | Banco 50% |
| --- | --- | --- |
| 2,45× | motore 2,69-2,87× | 3,84-4,22× |
| **4×** | motore **4,92-5,56×** | **16,0-25,4×** |

- Quindi con 4,9× non basta, e con il banco al 50% non basta nemmeno 8,6×. Con un motore al 3× il 4× è impossibile. Chi legge il piano crede di essere già arrivato.

**Testo nuovo, r. 78-80** (da "Contro Verilator, per un test" a "dati veri (P3)."):
> Contro Verilator, per un test da 8 ore su lr10 con una corsa per compilazione, serve banco compreso circa **4×** (3,98, `obiettivo-uvm/COSTO-CLIENTE.md`, STIMATO). Contro VCS si aggiunge la licenza: la soglia è 4,3-4,8×, cioè **5×** per stare sicuri (STIMATO).

**Testo nuovo, r. 86-88** (da "Quanto deve fare il motore" a "su FPGA non è provato."):
> **Quanto deve fare il motore per dare 4× con i pacchetti:** 4,92-5,56× se il banco pesa il 20%, 16-25× se pesa il 50% (STIMATO). lr10 vero è stimato a 4,9-8,6×, alle condizioni scritte nell'obiettivo 1: con il banco al 20% ci si arriva solo se il motore supera circa 5,6×, con il banco al 50% no. Su FPGA non è provato. Con il motore al 3× il 4× non si raggiunge.

### M1. MEDIO. `VELOCITA` attribuisce a Mirco una condizione che la scheda non ha
- Il titolo dice "sì di Mirco, 24/12/2026, 18:50". Il passaggio 1 (r. 64) chiede, **per andare da un cliente**, 4× Verilator "**e almeno 5 volte il suo VCS nel nostro conto**, fatto con i suoi tempi". La scheda chiede solo il 4×. Piano, tabella e sintesi anche.
- C'è pure un giro a vuoto: i suoi tempi li dà il cliente, quindi bisogna averlo già contattato.

**Testo nuovo, r. 64-65:**
> 1. **Per andare da un cliente:** 4 volte il miglior Verilator, banco UVM compreso, misurato da noi su FPGA vera. Sotto il 4× non ci presentiamo.
> 2. **Per vendere sul chip grande:** 5 volte VCS, banco compreso, misurate da lui, in privato, se la sua licenza lo permette. Se non lo permette il 5× resta non provato: non si vende, e decide Mirco.
>
> Fra i due passaggi (deciso da Claude, da rivedere): se il cliente può darci i suoi tempi e il peso del suo banco, facciamo prima il conto in casa. Se non dà 5×, la prova non si propone.

Il punto 2 chiude anche il caso "la licenza non lo permette", che oggi nessun documento dice come finisce.

### M2. MEDIO. `OBIETTIVO.md`: test di riferimento e §4 usano ancora il 2,45×
- La nota in cima (r. 6) supera solo "le soglie di costo del §3". Restano senza avviso: r. 98-101 (3 corse per compilazione, "circa da 2,45× in su") e tutto il §4 (r. 105 e seguenti).
- `PIANO-v4.md` r. 767-768 manda proprio al §4 per giudicare i pacchetti. Un banco al 20% alleggerito di 2,86 volte lì passa; per il 4× non passa con nessun alleggerimento se il motore fa 3×, e ne servono fino a 4,17 se fa 5,5×.

**Testo da aggiungere dopo r. 7:**
> Sono superati anche il test di riferimento del §3 (ora: una corsa per compilazione, almeno 4×) e la tabella del §4, che è per il 2,45× con il motore al 3×. Per il 4× con il motore al 5,5× il banco deve costare 2,75-4,17 volte meno se pesa il 20%, 11-17 se pesa il 50% (viaggio da 0 a 2,5 µs, STIMATO); con il motore al 3× non ci si arriva.

**Testo nuovo, `PIANO-v4.md` r. 767-768:**
> Il risultato si confronta con la soglia del 4× (`obiettivo-uvm/OBIETTIVO.md`, nota in cima), rifatta sulla quota misurata.

### M3. MEDIO. Il 5× contro VCS non ha una data, un costo né una riga in "Serve Mirco"
- `TABELLA` r. 32 mette la "vendita" nella tappa 8, 06/03. La tappa 7 (r. 30) dice che il 5× si prova dopo, con il primo cliente, prima di vendergli. Quindi il 06/03 il prodotto è pronto, ma sul chip grande non si può ancora vendere. Non è scritto.
- In §4 non c'è la prova dal cliente: né chi paga le ore di FPGA (17,80 € l'ora), né che sono fuori dai 2.204 €.

**Testo da aggiungere in fondo a "Quando" (r. 15):**
> Il 6 marzo il prodotto è pronto, non venduto: sul chip grande si vende solo dopo il 5× contro VCS provato dal primo cliente. Quella prova non ha ancora una data.

**Riga da aggiungere nel §4, prima di "Prima del lancio":**
> | Con il primo cliente, dopo il 4× | sì alla prova del 5× contro VCS, e chi paga le ore delle FPGA | 17,80 € l'ora per 8 FPGA; ore da stimare. Fuori dal totale |

### M4. MEDIO. La riga "a chi vendiamo" parla solo di chi usa Verilator
- `TABELLA` r. 4: "ad aziende che fanno chip e oggi usano Verilator". La r. 14 dello stesso file: "il concorrente è VCS". Il piano (r. 107) ha già il secondo cliente dal 22/12.

**Testo nuovo, r. 4:**
> **Cosa vendiamo e a chi:** ore di simulazione di chip più veloci, ad aziende con chip grandi. Due clienti: chi oggi usa Verilator, e chi ha test UVM lunghi e paga VCS, che è il concorrente (Mirco, 24/12).

### M5. MEDIO. P3 è proposto "quando vuoi", ma le condizioni lette lo vietano
- `TABELLA` r. 134: "Quando vuoi | P3: licenza di VCS, Xcelium o Questa". `VELOCITA`, "Attenzione al piano": con le condizioni lette (Synopsys, Siemens) "non si fa senza un permesso scritto del venditore". Con VCS come condizione di vendita, la riga invita a comprare una licenza che non si può usare per il confronto.

**Testo nuovo, r. 134:**
> | Solo con il permesso scritto del venditore | P3: licenza di VCS, Xcelium o Questa. Con le condizioni lette il confronto è vietato (`../obiettivo-uvm/VELOCITA-SIMULATORI-A-PAGAMENTO.md`) | da chiedere |

### B1. BASSO. `SINTESI.md`: il 5× è più stretto e meno preciso della scheda
- r. 9: "Per vendere a chi paga VCS". La scheda dice "per vendere sul chip grande", a chiunque. Mancano "misurato da noi" e, per VCS, "banco compreso".

**Testo nuovo, fine di r. 9:**
> [...] e almeno 4 volte più veloce del miglior Verilator, banco compreso, misurato da noi, a costo più basso (tappa 7): serve per andare da un cliente. Per vendere sul chip grande servono almeno 5 volte VCS, il concorrente, banco compreso: si prova con il primo cliente, prima di vendergli.

### B2. BASSO. `TABELLA` r. 11: "più veloce che in Verilator" senza soglia
**Testo nuovo:** "con lo stesso esito e almeno 4 volte più veloce del miglior Verilator (tappa 7)".

### B3. BASSO. `COSTO-CLIENTE.md`: due frasi rimaste indietro
- r. 42 chiama "superata" la proposta, ma la r. 40 dice che il suo 4× resta. **Testo nuovo, r. 42:** "**Proposta di partenza. Il punto 1 ora è la condizione per andare da un cliente, non per vendere:**"
- r. 188: "la tabella non si tocca prima del sì di Mirco". Il sì c'è e la tabella è cambiata. **Testo nuovo:** "la tabella ha le soglie nuove dal 24/12, dopo il sì di Mirco; le stime del §3 non cambiano."

### B4. BASSO. `SINTESI.md` r. 11: il 4× sembra raggiunto con il banco al 20%
- Il conto dà 3,97-4,35×, cioè sotto il 4× se i viaggi sono lenti. La tabella dice "al massimo il 19-27%", la sintesi no.

**Testo nuovo, fine di r. 11:** "Con un motore da 5,5× il 4× si raggiunge solo se il banco pesa al massimo il 19-27% (stimato)."

## Le sezioni della skill
**Passo 0.** Problema giusto: il 2,45× era un pareggio. Non fare niente lascerebbe una soglia che non fa risparmiare. Si riusano i conti già fatti, non serve codice nuovo. Complessità: 6 file, nessun pezzo nuovo. Prima cosa che blocca chi continua: con quale soglia giudicare i pacchetti (A1, M2).

```
motore 5,5x (tappa 6) -> 4x Verilator, banco compreso, noi (tappa 7) -> si va dal cliente
        | no                     | no: decide Mirco                         |
   si rimisura             non ci si presenta                5x VCS, dal cliente
                                                             | si        | no o vietato
                                                           vendita    non si vende (M1)
```

| Sezione | Esito |
| --- | --- |
| 1 Architettura delle condizioni | A1, M1, M3 |
| 2 Errori e rimedi | sotto 4× decide Mirco: scritto. Licenza che vieta la misura: manca (M1) |
| 3 Sicurezza e legale | M5. Nessun dato di clienti nei documenti |
| 4 Casi limite | banco al 50%: scritto che il 4× non si raggiunge; non nel piano (A1) |
| 5 Qualità dei testi | M4, B1-B4 |
| 6 Prove | 4×: tappa 7. 5×: prova senza data (M3) |
| 7 Velocità | conti rifatti, A1 e M2 |
| 8 Che cosa si vede | si scrivono sempre i numeri insieme: sì |
| 9 Lancio | ordine giusto, vendita e prodotto pronto confusi (M3) |
| 10 Lungo periodo | si può cambiare facilmente: 5 su 5. Debito: numeri vecchi in più file |
| 11 Grafica | saltata, niente schermate |

**Righe di realtà**
- REALITY: premise-table finding "sulla carta basta" è falso per il 4× PIANO-v4.md:86
- REALITY: already-done pass i 6 documenti hanno le soglie nuove TABELLA-DI-MARCIA.md:14
- REALITY: surface-check finding §4 di OBIETTIVO ancora sul 2,45× OBIETTIVO.md:105
- REALITY: binding-decisions finding condizione in più VELOCITA-SIMULATORI-A-PAGAMENTO.md:64
- REALITY: numbers finding motore minimo uvm55.txt:9
- REALITY: deferred-asks pass nessuna richiesta collegata TABELLA-DI-MARCIA.md:30
- REALITY: pr-count pass nessuna pull request TABELLA-DI-MARCIA.md:30

Il controllo automatico `gstack-plan-reality` non è stato lanciato (gstack non è installato).

**Fuori da questo lavoro:** cambiare le soglie; i due lavori degli altri thread. **Esiste già:** `uvm55.py`, `soglie.py`, `customer_cost.py`. **Fra 12 mesi:** un cliente che paga VCS misura 5× da solo; questi testi danno la condizione, non la prova.

## Lavori
- [ ] **T1 (P1)** correggere A1 in `PIANO-v4.md`. Prova: nessun "2,69" o "2,3-2,4×" dato come soglia.
- [ ] **T2 (P2)** correggere M1-M5. Prova: rilettura dei passaggi e delle due tabelle.
- [ ] **T3 (P3)** correggere B1-B4.
- [ ] **T4 (P1)** revisore esterno nuovo sulle correzioni.

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | soglie nuove | 1, non registrato | ISSUES OPEN | HOLD SCOPE: 0 critici, 1 alto, 5 medi, 4 bassi |
| Outside Review | a parte | seconda opinione | 0 | saltato, come chiesto | nessuna revisione esterna fatta |

- **OUTSIDE COVERAGE:** saltata in questo passo, da fare.
- **VERDICT:** NON PULITO, per A1.

**UNRESOLVED DECISIONS:**
- Correzioni A1, M1-M5, B1-B4: proposte, da applicare.
