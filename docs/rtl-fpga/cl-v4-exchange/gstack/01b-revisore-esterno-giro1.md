# Revisore esterno del piano E2, giro 1 (24/12/2026)

**Critici 0, alti 1, medi 2, bassi 2. Esito: NON PULITO.**
Revisore: un'altra istanza di Claude, solo file e domanda. Le altre pagine di questa cartella non sono state aperte. Prove fatte fuori dal repository.

## Cosa ha verificato / cosa NON ha verificato
**Verificato con una prova o un conto:**
- il top `fnx_cl_f2` con lo scambio (fatto con `integration_top.py`), il ponte e il core v4 e le porte vere di AWS si costruisce in Verilator 5.054 in 16 secondi: la prova 1 dalle porte della shell è possibile;
- con le due memorie scritte come dice il §3, Yosys conta per core 5 Block RAM (4 + 2 mezze) e 2 URAM: il limite della prova 6 si può rispettare;
- i programmi "core v4 vero" del repository sono 271 (rifatti tutti dai generatori, senza simulare i circuiti).

**Verificato leggendo:**
- 0x30 non è fra i posti che `prova_registri_ocl` vuole a 0 (`test_cl.py` r. 213); il bit 4 di 0x08 è libero;
- la scrittura e la lettura del programma nello stesso ciclo capitano solo quando scrive l'host, e il ponte butta quella lettura;
- una `LLD` con una `LST` in volo sullo stesso indirizzo la rifiuta il modello (`modello_v4.py` r. 541), anche con il predicato a 0;
- dopo il `rst` dei soli core si può ricaricare tutto: le tabelle le riscrive l'host, conti e code si azzerano;
- UG901 (2023.1, Inference Capabilities): porta A sempre prima della B; se legge A e scrive B si vede il valore vecchio; le scritture a byte ci sono. Quello che il piano dice delle URAM è giusto. Il "mai nello stesso ciclo" AMD lo scrive per le memorie a due porte complete.

**NON verificato:** Vivado, il clock, la shell vera, i tempi su GitHub, il codice (non c'è ancora). Le 271 prove e `prove4.py` non sono state rifatte girare.

## Rilievi

### 1. ALTO: la prova 6 passa anche se il pezzo 2 non si fa
Il piano (§4, r. 6) chiede a Yosys "con le URAM accese" al più 5 Block RAM e 2 URAM per core. Con le URAM accese (`synth_xilinx -uram`) Yosys sposta le memorie da solo, qualunque cosa ci sia scritta nel core.
Prova: `read_slang` + `synth_xilinx [-uram] -flatten -family xcup -top fnx4_core`, Yosys 0.72. Block RAM contate in blocchi da 36 Kb.

| Core | senza `-uram` | con `-uram` |
| --- | --- | --- |
| quello di oggi, **non cambiato** | 21 Block RAM, 0 URAM | **5 Block RAM, 2 URAM: passa** |
| con le due memorie nuove e `ram_style = "ultra"` | 5 Block RAM, 2 URAM | 5 Block RAM, 2 URAM |
| con le memorie nuove e l'attributo scritto male | 21 Block RAM, 0 URAM | **5 Block RAM, 2 URAM: passa** |

Nessun'altra prova del piano se ne accorge: un attributo mancante o sbagliato non cambia i valori, quindi simulazioni e confronto fra i due core passano lo stesso. Si vedrebbe solo alla prossima sintesi a pagamento. Vivado oggi lascia davvero una delle due memorie nelle Block RAM (12,5 blocchi per core, 1 URAM).
**Rimedio:** contare **senza** `-uram`: lì decide l'attributo (tabella, colonna di mezzo). Aggiungere due controlli che devono fallire: il core di oggi, e il core nuovo senza l'attributo, una memoria alla volta. Scrivere nel piano che la frase dell'incarico "Yosys usa le URAM solo se glielo si chiede" vale anche per l'attributo.

### 2. MEDIO: lo "scambio pieno" della prova 4 non arriva mai con i programmi che ci sono
Il piano dice: l'host smette di leggere finché ogni FPGA ha un messaggio pronto e niente posto nell'anello (registro 23 che cresce). Ma se l'host non legge, non ridà nemmeno i crediti, e la FPGA si ferma prima: di ogni lotto manda al più Q copie.
Prova: per ognuno dei 271 programmi, le righe che una FPGA può avere nell'anello verso l'host senza che lui legga, cioè Q × (righe del lotto + 1 di testata) sommate, più i crediti. **Massimo 48 righe.** L'anello più piccolo ammesso ne ha 512 (A da 9 a 15, SCAMBIO §3; `exchange_platform.c` r. 226 rifiuta meno). Fra FPGA non si riempie: chi riceve legge sempre.
Il piano non dice che serve un programma apposta: scritta così, l'attesa non finisce.
**Rimedio:** un programma fatto per questo. Uno possibile, accettato dal caricatore e dal modello: un lotto per l'host da 129 righe (4 core, 1.032 `XSEND` l'uno), Q = 4, A = 9: 4 × 130 = 520 righe, più di 512, e 516 righe in memoria su 1.024. Serve su **ogni** FPGA. Mettere un tetto di cicli all'attesa: se scade, la prova è sbagliata.

### 3. MEDIO: le misure vere e i valori "se non detti" non girano mai nella CL nuova
- L'incarico (prova 3) dice che la parte di `prove_cl4.py` legata all'anello "si riscrive con lo scambio e una memoria dell'host simulata". Il piano (§4, r. 3) promette solo una tabella "resta, cambia, cade": non dice che le prove cambiate si scrivono e si lanciano.
- Lì dentro c'è il gruppo `grande`, l'unico che prova la CL a 8 × 8 core, L 14, 16.384 parole: le misure della sintesi.
- La prova 1 non lo sostituisce. Contati i 271 programmi: 134 con 2 × 2 core, L 4, DP 2 e 137 con 2 × 3, L 7, DP 3, **tutti con 64 parole di memoria**.
- Il costruttore delle librerie (`exchange-shell/tests/cores.py`, `par`) passa a mano tutti i limiti con `-G`. Quindi "con i valori di oggi se non detti", chiesto dalla prova 1 dell'incarico, non lo guarda nessuno. Esempio: un top con `DP` = 2 di partenza invece di 3 passa tutte le prove del piano, e la sintesi usa proprio i valori di partenza.
**Rimedio:** scrivere nel piano che i gruppi "cambia" si rifanno e girano, `grande` compreso; costruire almeno una volta il top **senza nessun `-G`** e rileggere le misure dai registri 18-20 della macchina, confrontandole con quelle di oggi (`controlla_misure` lo fa già).

### 4. BASSO: i due core affiancati risultano diversi anche se sono uguali
I banchi accendono registri e memorie a caso (`randReset(2)`). Confrontare "a ogni ciclo tutti i registri interni" dà allora differenze finte finché tutto non è scritto. Prova: lo **stesso** core di oggi messo due volte, stessi ingressi, letture della memoria non scritta: il registro `mem_q` è diverso in 999 cicli su 1.000.
**Rimedio:** dire che i due core partono con lo stesso contenuto, copiato dal primo al secondo (con le righe tradotte), oppure confrontare solo dopo il caricamento intero. Non spegnere il caso: serve a vedere i reset mancanti.

### 5. BASSO: "niente errori silenziosi" non copre l'ultimo ciclo prima del reset
Il bit 4 si accende per una richiesta che parte a core già in reset. Una richiesta partita il ciclo **prima** si perde lo stesso: `fnx4_per_cl.sv` r. 51 e 54, `v_req = n_req && !rst` la butta dal registro d'entrata. Con una scrittura PCIS in corso mentre l'OCL scrive 1 in 0x30, l'ultima parola può sparire senza che si accenda niente. Letto nel codice, non simulato. Il danno è piccolo, perché dopo il reset l'host ricarica tutto.
**Rimedio:** accendere il bit 4 anche se in quel ciclo c'è una scrittura PCIS non finita (`p_scrittura_in_corso` c'è già nel ponte), o scrivere la regola per l'host: prima finire i DMA, poi il bit.

## Per chiudere
Il rilievo 1 va corretto prima di cominciare. Il 2 e il 3 sono righe da aggiungere al piano; nessuno dei cinque cambia il disegno del circuito.
