# Risultati del test 3 di Fable: knock-out (16/12/2026)

Piano: `PIANO-TEST3.md` (sì di Mirko "Parti con il test 3", 16/12 19:50 UTC). Costo 0 €. Codice solo in
`lab/rtl-fpga/idee-fable/` (`knockout.py`, `test_knockout.py`, `casi/ko.fir`, `test3_senza_banco.py`); uscite in
`lab/rtl-fpga/idee-fable/risultati/test3-*`. Tutti i numeri sono MISURATI su questa macchina, salvo dove scritto.

## Cosa ha verificato / cosa NON ha verificato

- Verificato: quali moduli di Rocket grande hanno le uscite ferme in due programmi (A intero, B con la FPU); quanto
  calcolo si toglie davvero spegnendoli (FNX-IR ricostruito, pulito, legalizzato e compilato); che il chip spento dà
  gli stessi valori dell'originale a ogni ciclo; quando si "sveglia" con un altro programma.
- NON verificato: il ritorno indietro (rollback) e il controllo in ritardo sull'host non sono costruiti; la velocità
  vera sulle FPGA (qui si misurano istruzioni e cammino critico VCPL del compilatore); carichi più lunghi o
  diversi da questi due; Rocket a più core.

## In breve

- **Sì, il knock-out funziona ed è giusto**: con i moduli fermi messi a costante il chip dà gli stessi registri, le
  stesse memorie e le stesse uscite dell'originale a ogni ciclo, in tutti e due i programmi.
- **Regola di Fable sulle istruzioni: VIVA, di poco.** Moduli fermi in tutti e due i programmi (101 istanze):
  spegnendoli si tolgono il **16,1%** delle istruzioni legalizzate e il **15,4-15,9%** dopo la LUT (k = 32, 64, 128),
  tenendo calcolati gli ingressi che l'host deve ricevere (1.892 bit per ciclo). Soglia VIVA: 15%.
- **Ma due cose lo abbassano:**
  1. il 4,9% del costo sta in parti ferme solo perché il nostro banco di prova non le usa (porta AXI esterna,
     controllore delle interruzioni, dispositivo di errore). Senza di loro: **10,3%** → INCERTA;
  2. **il cammino critico (VCPL) quasi non scende**: con k = 64 da 1.847 a 1.768 (−4,3%), sotto il rumore del
     compilatore (circa 5%). Il nostro motore va alla velocità del VCPL, quindi oggi il guadagno in velocità non si
     vede. Nemmeno un risparmio di core è provato: anche senza knock-out il VCPL con 64 core (1.847) è entro il rumore
     di quello con 128 (1.767). A k fisso più piccolo il VCPL scende di più (k = 32: 2.375 → 2.118, −10,8%), ma il
     compilatore con k libero sceglie k = 64 per tutti e due (VCPL 1.847 → 1.768; MISURATO dal revisore esterno giro 2, corsa non salvata nel repo) e il VCPL migliore è lo stesso
     (riferimento 1.767 con k = 128, knock-out 1.768 con k = 64).
- **Il modulo "si sveglia" davvero:** il knock-out fatto sul programma A (108 istanze, −33,5%: anche tutta la FPU)
  fatto girare con il programma B si separa dall'originale al ciclo **12.590**, quando parte la FPU: si svegliano 7
  istanze, tutte della FPU (dfma, sfma, divSqrt, divSqrt_1, fpiu, ifpu, fp_decoder). Serve il ritorno indietro
  dell'idea. Il knock-out di A ∩ B invece resta uguale all'originale anche con il programma B.

## Numeri

Carico A: programma intero, N = 11.869 (segno di fine), K = 1.186. Carico B: programma FPU, N = 18.106, K = 1.810.
284 istanze (cima esclusa). Banco di prova (`mem`, `mmio_mem`) escluso da S ma dentro il totale (1.675 istruzioni,
3,4%): togliendolo anche dal totale le percentuali salgono di poco (A ∩ B con gli ingressi per l'host:
7.919 / 47.631 = 16,6% invece di 16,1%), quindi i numeri della tabella sono prudenti.

| | A | B | A ∩ B |
|---|---|---|---|
| istanze SPENTE (tutte / più alte) | 181 / 108 | 149 / 101 | 149 / 101 (stesse costanti) |
| costo di Fable (attribuito, istruzioni L2) | 14.492 = 29,4% | 6.673 = 13,5% | 6.673 = 13,5% |
| di cui in istanze con registri che cambiano | 1.156 | 1.156 | 1.156 |
| istruzioni legalizzate, knock-out | −33,5% | −17,3% | −17,4% |
| idem, tenendo gli ingressi per l'host | −31,9% | −16,0% | **−16,1%** |
| ingressi per l'host, costanti escluse (valori / bit per ciclo) | 319 / 2.463 | 295 / 1.892 | 295 / 1.892 |
| dopo la LUT, senza nop e copie, con ingressi, k = 32 / 64 / 128 | −31,2 / −30,9 / −30,5% | −16,0 / −15,7 / −15,5% | −15,8 / −15,9 / −15,4% |
| VCPL k = 64: riferimento → knock-out con ingressi | 1.847 → 1.647 | 1.821 → 1.774 | 1.847 → 1.768 |
| VCPL k = 32 / 128 (riferimento → con ingressi) | 2.375 → 2.010 / 1.767 → 1.572 | 2.245 → 2.077 / 1.794 → 1.802 | 2.375 → 2.118 / 1.767 → 1.770 |
| knock-out uguale all'originale da K a N | sì | sì | sì, con A e con B |

- Il knock-out toglie più del costo attribuito (16,1% contro 13,5%) perché la pulizia toglie anche la logica dei
  moduli padre che serviva solo ai moduli spenti, oltre agli ingressi che restano per l'host.
- Senza le 4 istanze ferme per colpa del banco (porta AXI slave 1.625, PLIC 393, error device 226, fbus_buffer 186
  istruzioni attribuite): 97 istanze, **−10,3%** legalizzate e −10,3% dopo la LUT con k = 64, VCPL 1.847 → 1.770,
  1.653 bit per ciclo all'host, knock-out uguale all'originale (controllato con un assert) (`risultati/test3-senza-banco.txt`).
- Le 10 istanze più costose di A ∩ B (istruzioni attribuite): porta AXI slave 1.625; `ptw` (page table walker)
  1.156; `fpuOpt/fpmu` 534; `dcache/tlb_pmp` 495; `plic_domain` 393; `wrapped_error_device` 226; `fbus_buffer` 186;
  `frontend/tlb/pmp` 184; `frontend/tlb/pma` 111; `core/bpu` 108. Le 20 sono in `risultati/test3-knockout.json`.
- `ptw` è il solo caso con registri interni che cambiano ma uscite ferme: è il tipo di modulo che l'idea voleva
  trovare (diverso dalla S2, che chiedeva registri fermi).

## Verdetto

- Regola di Fable sul knock-out misurato, A ∩ B: **VIVA di poco** (16,1% legalizzate, 15,4-15,9% dopo la LUT).
- Regola di Fable alla lettera (costo attribuito): 13,5%, INCERTA.
- Senza le parti ferme solo per il banco: 10,3%, INCERTA.
- In velocità oggi: **nessun guadagno distinguibile** (VCPL −4,3% con k = 64, dentro il rumore); nessun risparmio di
  core provato.

È un risultato buono sul lavoro: un sesto delle istruzioni sparisce in modo fisso e il chip resta giusto. Per
arrivare a un guadagno in velocità, con i numeri:
1. **Mettere due chip dove ne stava uno.** Con un sesto di istruzioni in meno il programma occupa meno parole per
   core: misurare con `compila_fpga` se due Rocket spenti stanno negli stessi core di uno intero con lo stesso VCPL
   (STIMATO 2 ore). Non è provato: è la prima cosa da misurare.
2. **Accorciare il cammino critico, non solo il lavoro:** guardare quali moduli spenti stanno sul cammino critico del
   compilatore e se togliere i loro ingressi verso l'host lo accorcia (STIMATO 3 ore).
3. **Il costo dello scambio con l'host**: 1.892 bit per ciclo (circa 237 byte) da mandare all'host per il
   controllo in ritardo; non misurato qui, va messo nel conto dello scambio (VERIFICA: 2 o 10 µs per ciclo).
4. **Carichi più veri**: il 4,9% legato al banco va provato con un banco che usa la porta AXI e le interruzioni.

Alternative solo dopo questi: lasciare il knock-out come opzione del compilatore (meno istruzioni, stesso risultato),
senza promettere velocità.

## Revisione

Piano: skill gstack `plan-eng-review` + voce esterna 2 giri (giro 1 NON PULITO: 1 CRITICO, 2 ALTI, 1 BASSO,
corretti; giro 2 PULITO: 1 MEDIO, 2 BASSI, corretti). Codice e risultati: skill gstack `review` completa con tutti gli specialisti
(testing, maintainability, reliability, performance, security, api-contract, data-migration, state-machines,
simplification, cross-cutting) più l'audit dei casi limite: 1 CRITICAL (le costanti contate come bit per l'host,
+114 bit) e INFORMATIONAL (finestra che contava anche il cambio K-1 → K, K > N senza errore chiaro, A ∩ B confrontato
solo su A, memorie non provate nel caso a mano, confronto senza assert in `test3_senza_banco.py`), tutti corretti e
corsa rifatta. Revisore esterno giro 1: NON PULITO, 1 ALTO (il "guadagno in core" non segue dai numeri: tolto),
2 BASSI (banco nel totale: scritto; istanze che si svegliano non contate: aggiunte, 7). Giro 2: PULITO (0 CRITICI, 0 ALTI, 4 BASSI: bit per l'host
nel testo, sezione revisione incompleta, VCPL a k libero non riportato, VCPL a k = 32): corretti in questo file, solo
testo, nessun numero nuovo. Giro 3 (solo le correzioni di testo): PULITO, 1 BASSO (k libero non salvato: scritto). In tutto: piano 2 giri, codice e risultati 3 giri; ultimo giro PULITO.
