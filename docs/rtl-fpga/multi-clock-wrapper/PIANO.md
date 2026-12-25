# Guscio per chip con reset asincrono e più orologi (RA): piano, versione 3 (26/12/2026)

Incarico: `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-sera.md`, paragrafo 1 (file permessi, trappole, 10 prove). Contratto: `FNX-IR-v2.md` §5.

## Cosa ha verificato / cosa NON ha verificato
- **Letto:** `genera.py`, `cone.py`, `deposit_check.py`, `confronto_casuale.py`, `programma.py`, `abbassa.py`, `converti2.py` (ingressi e uscite), il guscio di prova di N5 con le sue 25 forme.
- **Provato dai due revisori della versione 1** (`gstack/01`, `gstack/02`): le regole sulle uscite e sui reset, con una copia in Python su `due.v`, `tre.v` e un chip piccolo, 9.000 corse a caso senza differenze; `initial rst = 1` dà un fronte in Verilator, il valore nella dichiarazione no.
- **NON verificato:** il guscio vero, che non esiste ancora; le prove sono in fondo.

## Prima: le due scomodità
1. Rilettura veloce: il metodo di `genera_fast.py` entra in `confronto_casuale.ModelloVerilator`, con il controllo intero ogni 50 cicli.
2. `-D NOME[=VALORE]`: va a ogni lancio di Verilator che legge i file del chip. Il testo unico è già preprocessato, quindi il convertitore non le rivede. Il guscio controlla le macro: una definizione diversa fra chip e banco si ferma (stesso meccanismo di `directives.py`).

## RA: come funziona
- **Ingresso:** `--clock NOME=PERIODO[@FASE]` (ripetuto) con `--verilog` usa `converti2.py`; oppure `--fnx` con un testo `fnxir 2` o `102`. Senza `--clock` un reset asincrono si ferma come oggi e il messaggio dice l'opzione. Tutto il nuovo sta in `g1-g2/multi_clock.py`; `genera.py` ha solo agganci. La versione 0 non cambia di un byte.
- **Motore:** `abbassa.py` fa la forma a un orologio; un passo del motore è un tick attivo.
- **Uscite fra due fronti:** il FNX-IR legge un registro con reset asincrono come `mux(E, V, q)`. Per le uscite il guscio tiene una copia di `q` che prende V con `<=` sul fronte del reset, come il chip, e prende il valore del motore dopo ogni passo. Nel cono `mux(E, V, q)` diventa la copia: `fnx_rp_` non serve più lì, e una porta che è un registro resta un registro.
- **Fronti:** un blocco per ogni fronte di ogni orologio. Il primo fronte usato dell'istante campiona gli ingressi e fa il passo; gli altri dello stesso istante controllano soltanto. Con due o più orologi ogni orologio ha il suo prossimo tick: un fronte deve essere il più vicino di tutti, nel verso giusto, e finite le `<=` tutti quelli attesi devono essere arrivati. Così si vedono fase, periodo, orologio scambiato, orologio fatto con `<=`, orologio che parte da 1. Con un orologio solo si guarda soltanto l'ordine salita-discesa, e solo se il chip usa tutte e due.
- **Ingressi e reset cambiati con `=` sul fronte:** si ferma sempre, anche con un orologio solo. La versione 1 diceva che chip e guscio leggono lo stesso valore: è falso. Verilator fa girare i blocchi `posedge clk or posedge rst` prima della scrittura del banco e i `posedge clk` dopo, e un reset dato con `=` sul fronte lascia agli altri registri il valore vecchio (chip 55, motore 54). Si guarda sia se il cambio è già passato quando il guscio campiona, sia se il primo cambio visto dopo il campione, e prima delle `<=`, ha il valore campionato (solo il primo: un ingresso che risponde alle uscite può tornare a quel valore, `gstack/03`). Con `<=` va bene. Limite: `@(posedge clk); #0 x = ...` non si ferma, ma lì chip e guscio leggono tutti e due il valore vecchio.
- **Reset:** dopo il primo passo, un reset che torna al valore dell'ultimo campione senza un passo in mezzo è un impulso: si ferma. Prima del primo passo: se tutti i registri di quel reset hanno valore iniziale uguale a V, ogni forma è giusta (il reset non cambia niente) e passa; se no valgono le regole del contratto: attivo alto a 1 senza un fronte visto, attivo basso sceso, o un reset dato e tolto, si fermano.
- **Una differenza dal contratto:** un reset attivo alto che *sale* prima del primo passo passa. Il chip va a V al fronte, la copia anche, il motore al primo passo: valori uguali. È la forma più comune (`initial rst = 1`). Prova apposta, anche con V diverso dal valore iniziale e con un secondo orologio.
- **Accesso per nome:** solo da FNX-IR v2. Finite le `<=` del fronte del reset, il guscio scrive V nel motore per **tutti** i registri di quel reset, con o senza nome (nessun effetto sul passo dopo, che legge `mux(E, V, q)` con E = 1). Così una lettura è giusta subito, e dopo una scrittura le copie ricaricate dal motore restano giuste. Prima della fine delle `<=` si legge il valore vecchio, come nel chip. La stessa scrittura toglie i valori che il guscio ricorda di una scrittura del banco fatta prima. Una scrittura del banco su uno di quei registri si ferma con un messaggio quando il passo dopo la coprirebbe: reset attivo alto ancora attivo, o attivo basso appena sceso e nessun passo fatto. Il momento della lettura guarda i fronti di tutti gli orologi usati.
- **Confronto a caso con Verilator prima di scrivere il guscio:** resta acceso. Con la v2 usa `banco2.py` di N5 con la maschera P1 (serve ai PicoRV32; i bit non confrontati si scrivono nel resoconto), la rilettura veloce, i 6 cicli di reset iniziali e, se i nomi non si traducono, le sole uscite, come oggi. I reset sono quelli delle righe `areset`, con il loro verso, più quelli riconosciuti dal nome come oggi, e resta la corsa con ogni bit a caso (servono tutte e due: `gstack/03`). In più confronta le uscite dopo ogni cambio di reset fra due tick. Il controllo delle scritture (`deposit_check`) guida tutti gli orologi con lo stesso calendario.
- **Aggancio al codice di oggi:** ogni uso di `f.clock` in `genera.py` passa a un elenco di orologi (porte, sonde del tempo 0, costruzione di prova); la fermata di `uscite_bloccanti` sui blocchi con più di un fronte resta solo per la versione 0. I file di N5 si caricano con il loro `calendario.py`, che ha lo stesso nome di uno della fase 2. Il controllo "uscita scritta da fuori" confronta con un valore atteso che cambia insieme all'uscita, anche sul reset. L'avviso `MULTIDRIVEN` si spegne solo in questi gusci, e le prove costruiscono anche senza `-Wno-fatal` e con `-Wall`.

## Differenze dal contratto §5, tutte provate
1. Un reset attivo alto che sale prima del primo passo passa (sopra).
2. Se il valore iniziale è uguale a V per tutti i registri di un reset, prima del primo passo passa ogni forma.
3. Il calendario controlla l'ordine dei fronti, non i tempi: due calendari con lo stesso ordine danno lo stesso risultato (per esempio 8@1 e 8@3). I guasti della prova 8 cambiano l'ordine.
4. Con un orologio solo, che parte da 1 va bene se il chip usa un solo verso.

**Fermata tenuta anche se si potrebbe evitare:** `rst_n` a 1, poi a 0 prima del primo fronte, con V diverso dal valore iniziale. Il foglio vuole ferme le 12 forme di N5, e tre sono questa. Il messaggio dice come cambiare il banco. Toglierla è un lavoro piccolo, da decidere.

## Prove
Le 10 del foglio, in `lab/rtl-fpga/multi-clock-wrapper/`: `prova_outputs.sh` (1), `prova_uvm_adder.sh` (2), `prova_forms.py` (3), `fuzz_multi.py` (4), accesso per nome (5), `prova_same.sh` contro il generatore di prima (6), `prova_reading.py` e `prova_defines.sh` (7), `prova_faults.py` (8), poi P0/P1, `rifai_g12.sh`, `rifai_uvm.sh` (9), revisioni (10). Per la 1 un modulo confronta le uscite di chip e guscio a ogni istante in cui qualcosa cambia, finite tutte le `<=`.

## Limiti previsti
- Senza `--clock` niente RA. Fronti dello stesso tick in `eval` diversi da un banco C++: come nel contratto, non visti.
- `programma.py` si legge e basta: il convertitore v2 passa da lì con un oggetto che ha le stesse tre funzioni di `converti`. Quando le memorie grandi saranno su `claude/agenti` diventa un argomento.
