# Revisore esterno: piano dei registri UVM (versione 1, 25/12/2026)

**No: così com'è il piano non rispetta ancora l'incarico.** Ci sono due casi in cui un banco UVM avrebbe un valore sbagliato senza messaggio. Tutti e due si correggono nel piano.

**Verificato:** codice al commit 940e6d6e, Verilator 5.054, due prove piccole mie. **Non verificato:** il codice nuovo non esiste ancora, quindi la prova 2 usa un guscio finto; niente provato su PicoRV32 o Rocket; UVM 2017 non provato.

## 1. CRITICO: la prova a caso può dichiarare sicuro un registro che non lo è
**Dove:** `PIANO.md`, punto 1.3. Se la prova a caso non vede differenze, il registro si può scrivere.

**Perché non basta:** con 2 FPGA il compilatore legge alcune memorie un ciclo prima e tiene il dato in un registro suo (`fase2/compilatore/anticipa.py`, "Ogni uso di `d` diventa un uso di `D`"). Se il banco scrive il registro dell'indirizzo, quel dato resta vecchio. Se durante la prova la memoria è vuota, vecchio e nuovo valgono 0 e la differenza non si vede.

**Controesempio (interprete della fase 1, `anticipa()` vera):** `q <= m[ptr]`, memoria di 16 voci scritta solo se `key == 32'hA5A55A5A`.
- Ingressi a caso, 20 semi da 8.000 cicli: 32.128 scritture di `ptr`, **0 differenze**. Il registro passa.
- Stesso registro, memoria riempita dal banco, 100 cicli: 18 scritture, **17 cicli sbagliati**. Il primo: giusto `0x21`, dato `0x01`.

Il codice conosce già questo limite: per il confronto a caso, `programma.py` scrive che dietro un indirizzo fisso a 32 bit "non arriva mai".

**Correzione:** decidere dalla struttura, non dalla prova. Ogni registro da cui dipende l'indirizzo di una lettura anticipata non si scrive (oppure si ricalcola il dato anticipato). Lo stesso per gli stati che il chip non raggiunge, quando il convertitore li ha segnalati. La prova a caso resta come controllo in più, con le memorie riempite.

## 2. ALTO: scrittura subito dopo `@(posedge clk)`, prima che il guscio veda il fronte
**Dove:** `PIANO.md`, punto 1.4. Il messaggio c'è solo fra il fronte e l'aggiornamento `<=`; "altrove" si scrive. Il piano non dice come riconoscere un fronte già avvenuto che il guscio non ha ancora elaborato.

**Perché conta:** Verilator sveglia prima il processo del banco e poi esegue i blocchi `always @(posedge clk)`. In quel momento i contatori che il guscio ha già (`fnx_edges`, `fnx_edges_done`) sono uguali, quindi non si accorgono di niente. Nel chip i fili calcolati sono ancora vecchi; il motore invece ricalcola tutto dal valore nuovo.

**Controesempio (Verilator 5.054, `--public-flat-rw`, scrittura con VPI, guscio finto):** `wire n = r + 1; q <= n;`, `r` vale 0, il banco scrive `r = 40` (esadecimale) dopo `@(posedge clk)`:
```
25 deposit 40; shell edges 2 done 2
26 chip q=01 shell q=41
```
È un modo normale di scrivere da un banco UVM.

**Correzione:** riconoscere anche questo momento (per esempio: clock alto e fronte non ancora contato) e fermarsi con un messaggio. Aggiungerlo ai casi di errore e ai guasti messi apposta.

## 3. MEDIO: togliere dal banco i riferimenti gerarchici può cambiare la prova
**Dove:** `PIANO.md`, paragrafo 2: la copia del banco è "senza di loro", e "loro" comprende ogni riferimento gerarchico, non solo i `bind`. L'incarico (prova 4) parla solo dei `bind`.

**Controesempio (ragionamento, non eseguito):** `if (dut.r == 3) errori++;`. Tolta la riga, il banco non conta più quell'errore e la prova passa. L'elenco lo dice, ma il risultato del banco no. Oggi invece un riferimento a un nome interno non si costruisce e dice quale (`genera.py`, "A generate block with the name of each signal").

**Correzione:** togliere solo i `bind`; gli altri riferimenti si elencano e restano una fermata.

## 4. BASSO: manca una prova chiesta
La prova 1 dell'incarico chiede la lettura "da dietro" delle **memorie** su PicoRV32 e Rocket, uguale fra chip e guscio. Il paragrafo 3 del piano, per quei due chip, parla solo di scritture di registri e impronta di stato e uscite. Va scritta.

## Conto
CRITICO 1, ALTO 1, MEDIO 1, BASSO 1. **NON PULITO.**
