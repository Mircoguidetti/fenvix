> **Diciottesima lettura del giro 12 (25/12/2026): questo lettore dice pulito (0 critici, 0 alti), gli altri due no.** Rapporto salvato così come l'ha scritto il revisore, sul codice `3ee90d10`. I rilievi sono corretti dopo questa lettura, o scritti fra i limiti del piano. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass18/reviewer_c/`.

PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 1 BASSO

# Lettore C (cross-cutting), diciottesima lettura, commit 3ee90d10

Nessun valore nostro diverso da Verilator, nessuna coppia di Verilator in disaccordo senza avviso, nessun guasto, nessun tempo di minuti nel traduttore. I due medi stanno nelle correzioni della diciassettesima lettura.

| N. | Voto | Cosa | Dove | Nato con l'ultimo diff |
| --- | --- | --- | --- | --- |
| M1 | MEDIO | La prova nuova con Icarus non può far diventare rossa la corsa quando serve: manca dalla corsa intera; sui casi noti una DIFF esce con codice 0; se Icarus non parte (tutto `norun`) esce 0; `tot.py` e `bad.sh`, con cui i documenti dicono di leggere la corsa, non mostrano quelle righe | `front/other_simulator.py:126`; `github/corsa_intera.txt`; `casi/round11/tools/tot.py`, `bad.sh`; `CONSEGNA.md`, "Prossimo passo" | sì |
| M2 | MEDIO | Avviso **falso** "logic that never changes" quando il segnale dipende da due numeri insieme (`addr == K1 && data == K2`), e quell'avviso scusa le differenze su quel segnale e su ciò che ne deriva | `front/netlist.py`, `fixed` e `numbers_in` | chiuso a metà lì (causa 86) |
| B1 | BASSO | `LEGGIMI.md` non nomina `other_simulator.py` né `variants.py`; `variants.py` non è in `corri.sh`, quindi su GitHub non può partire | `LEGGIMI.md`, `github/corri.sh` | sì |

## M1. La prova con Icarus non ferma niente

Il piano (riga della diciassettesima lettura) la presenta come il metodo nuovo contro gli avvisi che mancano. `CONSEGNA.md` dice che il lavoro finisce quando la corsa intera è a zero, e che la corsa si lancia copiando `corsa_intera.txt` e si legge con `tot.py`. Quattro prove:

1. **Non è nella corsa intera.** `grep -c "r_forms\|r_whole\|^other\|variants" github/corsa_intera.txt` -> `0`. Mancano `other known`, `other ... r_forms` e i due generatori nuovi. Ci sono solo in `corsa.txt`, la corsa corta.
2. **Una DIFF nei casi noti esce con 0.** `ICARUS=/tmp/ic/root python3 -I other_simulator.py known 7/260 2` (registro in `findings/M1/known_7_260.txt`):
   ```
   DIFF round12/pass15/reviewer_c/findings/gb/g866000047.sv | o at tick 0: Icarus 5, ours 0
   COUNT other simulator {'same': 23, 'norun': 12, 'noted': 5, 'DIFF': 1}
   exit 0
   ```
   Questa DIFF è un valore di passaggio al tempo zero (un latch con un `initial`), non un errore: la prova è che il programma non la conta.
3. **Se Icarus non parte, è verde.** Con una copia dove `vvp` esce subito con 127 (libreria mancante), `other_simulator.py fuzz r_forms 1050000100 1050000110 1` -> `COUNT other simulator {'norun': 10}`, `exit 0`. Zero confronti fatti, nessun errore.
4. **I programmi che leggono la corsa la saltano.** `tot.py` e `bad.sh` sul registro del punto 2 (cambiato solo il percorso): nessuna riga con DIFF, tutti i conti a zero. `tot.py` non riconosce `COUNT other simulator`, `bad.sh` cerca solo `CASE`.

**Prova contraria:** per `other COUNT SEED GENERATOR` una DIFF dà 1 (riga 126), quindi `r_forms` nella corsa corta funziona. Non è ALTO: è una prova in più, il giudice vero (`check.py`) non è toccato.

**Correzione:** mettere le righe `other`, `r_forms` e `r_whole` in `corsa_intera.txt`; una lista delle DIFF note già guardate, e uscita 1 per quelle nuove; uscita 1 se i confrontati sono zero o sotto una soglia; far leggere `DIFF` e `COUNT other simulator` a `tot.py` e `bad.sh`.

## M2. Avviso falso, e scusa troppo

`findings/M2/two.sv`:
```verilog
module t(input clk, input [31:0] addr, input [31:0] data, output logic hit, output logic [7:0] n);
  initial hit = 1;
  always @* hit = addr == 32'h4000_1000 && data == 32'hcafe_0001;
  always_ff @(posedge clk) if (hit) n <= n + 1;
endmodule
```
`FRONT_PLAIN=all python3 -I check.py two.sv t - -`:
`0 differenze (...; NOTE a variable with a value from an `initial` and another one from logic that never changes: Verilator may run the `initial` as the last: t.hit)`

- **Perché è falso:** con `addr = 40001000` e `data = cafe0001` `hit` vale 1, con ogni altro valore 0. Quindi cambia.
- **Stesso esito:** `slv.sv` (decodificatore: `wr && be == 4'b0110 && addr[31:12] == 20'h40013`), `cat.sv` (`{a, b} == 32'h40001000`), `s/red.sv` (`a + b == K`).
- **Senza avviso, come deve essere:** `one.sv` (un confronto solo), `half.sv` (due pezzi della stessa variabile), `s/cas.sv`.
- **Può nascondere una differenza:** `tools/expl.py` chiede a `Netlist.explained` se una differenza su `hit` o `n` sarebbe scusata. `two.sv`: sì per tutti e due, con tutti e tre i modelli. `one.sv`: no.

**Causa.** `fixed` prova prima numeri a caso, poi i numeri scritti nei confronti, ma dà **lo stesso numero a tutte le variabili insieme**. Due confronti con numeri diversi non sono mai veri nello stesso momento.

**Correzione (non provata):** per ogni confronto fra dei bit di una variabile e un numero, mettere quel numero in quei bit, tutti insieme in un solo tentativo. Oppure, quando non si sono provati tutti i valori, dare l'avviso senza variabili: resta un avviso prudente e non scusa niente.

**Quanto capita:** serve un `initial` con un valore diverso da quello a riposo. Raro nel codice vero.

## Cosa ho verificato / cosa NON ho verificato

**Verificato**
- Letto: il diff `9582833d..HEAD` su `front/` e `github/`; `standard.py`; di `execute.py` espressioni, istruzioni, chiamate; di `netlist.py` gli avvisi, la prima valutazione, `unfolded`, `fixed`; la parte centrale di `check.py`; piano (sezioni 2 e 3), consegna, LEGGIMI, workflow.
- 213 circuiti piccoli scritti a mano, quasi tutti giudicati con `FRONT_PLAIN=all`, e quelli che Icarus 12 accetta confrontati anche con lui. Forme: conversioni e larghezze, segno, porte e array di istanze, vettori al contrario, `case` di ogni tipo, cifre `x`, bit girati, interfacce, package, classi, parametri di tipo, FIFO a due clock, porte di clock, reset al tempo zero, array interi, impulsi nello stesso istante, divisioni per 0 e letture oltre la fine.
- Gli avvisi della diciassettesima lettura su forme sorelle (in un package, in un'interfaccia, in una classe, in un ciclo, in una funzione): ci sono tutti in quelle provate.
- 32 circuiti grandi per il tempo: quasi tutti in pochi secondi (una tabella di 4.096 x 32 si ferma, è nel piano), tranne un AES intero con 160 S-box (41 s di traduzione e 51 di avvisi con la macchina carica, 48 s di processore in tutto) e 1.024 contatori (il tempo raddoppia quando raddoppia la misura, provato fino a 2.048). 13 di questi giudicati contro Verilator: uguali.
- Con Icarus, 60 circuiti a caso per ognuno di 32 generatori (semi da 1.050.000.000). Ho guardato a mano una parte delle DIFF: quelle guardate sembrano corse fra clock, valori di passaggio, fronti da `x` a 0 al tempo zero, o limiti di Icarus. Nessuna si è rivelata un errore nostro.
- `variants.py`, parti 11/160 e 27/40: 58 circuiti, 0 senza avviso.
- Nei documenti tornano: righe dei programmi (2.181), casi noti (12.014), famiglie di `scale.py` (37).

**NON verificato**
- Le DIFF di Icarus non guardate a mano una per una, e per alcune la causa è solo la più probabile (per esempio `w16b_1050000005` e `expressions_1050000050`, non ridotte).
- Molti circuiti a caso Icarus non li accetta (`norun`): lì vale solo Verilator, e quei circuiti a caso non li ho passati da `check.py`.
- I casi noti interi, `mutants.py`, `past_end.py`, `fuzz.py`, la corsa su GitHub.
- La correzione proposta per M2.
