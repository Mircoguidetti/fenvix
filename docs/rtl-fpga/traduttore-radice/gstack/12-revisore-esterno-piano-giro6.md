# Revisore esterno, piano "radice", giro 6 (23/12/2026)

## Cosa ha verificato / cosa NON ha verificato

Verificato (eseguito su questa macchina, Verilator 5.054, circt-verilog 1.165; i Verilog sono in `/tmp/rev_g6_est/`):
- passo 1 (`ALWNEVER`): 15 file miei più `ax`, `star2` e `star5`. La sonda non fa ancora questo passo: l'ho aggiunto io **alla lettera** (avviso sul
  testo unico, blocco sostituito con spazi, riferimento = file originale) in `/tmp/rev_g6_est/prova_mia.py`;
- passo 2 (Modifica 3): circa 35 file miei con la sonda "radice", circa 20 anche con il convertitore di oggi;
- sezione 5.4: somme della tabella rifatte dal file degli esiti; ChiBench contato (file, copie uguali, licenze, progetti);
  moduli utili contati con il solo Verilator su 1.000 file distinti (nessuna conversione);
- filtro di sicurezza provato con file miei; regola del riferimento instabile provata con 2 file miei;
- sezione 6: registri dei 3 lavori della corsa 51350990803 letti, conti rifatti.

NON verificato:
- passi 3-9 (solo quanto passa dalla sonda), sezioni 5.2 e 5.3, piano B, stime in ore di lavoro;
- quanto spesso le forme trovate escono nel codice vero: ho solo un conteggio per parole su un quarto di ChiBench;
- l'elenco "moduli utili" delle raccolte diverse da ChiBench; la cache di GitHub (nessuna corsa l'ha ancora usata);
- se il modulo `sub_parser` di ChiBench ricade nel rilievo M1.

## Rilievi CRITICI

### C1. La Modifica 3 rende sbagliati in silenzio vettori che oggi sono giusti (indice basso diverso da 0)
Per `[33:8] v` circt scrive `i - 8` e poi legge. Il piano taglia quel risultato a 5 bit; Verilator invece **non** taglia,
controlla se esce (`0x19 >= (0x3f & (i - 8))`) e dà 0. La frase "Verilator taglia l'indice ai bit che servono" (M5) vale solo
se il vettore parte da 0.

| Forma | Oggi | "radice" |
| --- | --- | --- |
| `input [33:8] v; input [5:0] i; q <= v[i]` (`k5`) | 0 differenze | DIVERSO, tick 2: 1 contro 0 di Verilator |
| `[39:8] v`, `i` di 4 bit (`k6`) | 0 differenze | DIVERSO, tick 0: 1 contro 0 |
| `[39:8] v`, `v[i +: 4]` (`k16`) | 0 differenze | DIVERSO, 0x3 contro 0 |
| `[32:1] v`, `i` di 6 bit e di 5 bit (`k17`, `k22`) | 0 differenze | DIVERSO, 1 contro 0 |
| `[39:8] v`, `v[i - 3]` (`k20`); `[63:32] v`, `v[i]` (`k24`) | 0 differenze | DIVERSO, 1 contro 0 |

È "passa → diverso", vietato dalla 5.2. Nessuno dei 5 file di `casi/indice/` ha un indice basso diverso da 0, quindi la 5.1 non
lo vede. **Correzione:** tagliare solo se il vettore parte da 0; se no lasciare l'indice com'è (oggi quei 7 file sono
giusti). `[39:8] v; v[i + 8]` con `i` di 8 bit (`k21`) è sbagliato sia oggi sia con "radice" e va trattato a parte. I
file entrano nella 5.1.

### C2. La Modifica 3 non cura l'indice più stretto del necessario (`-:` e indici con segno)
Il taglio agisce solo se l'indice è troppo largo. Se è stretto, circt fa il conto nella larghezza dell'indice e poi
allunga con zeri; Verilator allunga prima, e con il segno. Sbagliati in silenzio oggi e con "radice":

| Forma | "radice" | Verilator |
| --- | --- | --- |
| `[25:0] v`, `i` di 3 bit, `v[i -: 4]` (`k1`) | 0x3 | 0x0 |
| `[31:0] v`, `i` di 3 bit, `v[i -: 4]` (`k2`) | 0x8 | 0x1 |
| `[31:0] v`, `i` con segno di 4 bit, `v[i +: 8]` (`k3`) | 0x9f | 0x1e |
| `[31:0] v`, `i` con segno di 4 bit, `v[i]` (`k4`) | 1 | 0 |
| scrittura `q[i] <= x[0]`, `i` con segno di 3 bit, `[15:0] q` (`k10`) | 0x0024 | 0x2004 |

In `k10` passa anche il controllo H6-bis, che non guarda il segno. **Correzione:** il segno nel formato intermedio non c'è più
(`moore.zext`), quindi la forma dell'indice va presa dall'albero di Verilator del testo unico (è già letto per H6-bis):
se l'indice non può uscire non si tocca; se può uscire si ricostruisce come fa Verilator (estensione con il segno, conto
nella larghezza del vettore) o ci si ferma. H6-bis deve contare gli indici negativi.

### C3. Una forma nuova: vettore crescente e `+:`, sbagliato con un indice **valido**
`input [0:31] v; input [3:0] i; q <= v[i +: 4];` (`k8`). circt calcola `i + 3` in 4 bit: da `i = 13` in su il conto
riparte da 0. I bit 13-16 esistono, quindi lo standard dà un valore preciso: non è la 18ª forma.
- `k19` (`i` sempre 13 o 15): 0x1 contro 0x9 e 0xc di Verilator, oggi e con "radice";
- `k18` (stesso file, `i` al massimo 12): 0 differenze.

**Correzione:** scriverla come 19ª forma e curarla con lo stesso pezzo di C2 (somma nella larghezza del vettore). `k8` e
`k19` in 5.1.

### C4. `ALWNEVER` non esce se il sorgente lo spegne, e il blocco resta
`verilator -E -P` tiene i commenti `lint_off`. Con `// verilator lint_off ALWNEVER` attorno a `always @(*) eop = 1'b1;`
(`al1`) Verilator non avvisa, ma continua a non eseguire il blocco. La regola del piano non trova niente: 0 contro 1 al
tick 0, 4 corse su 4. `-Wwarn-ALWNEVER`, `-Werror-ALWNEVER` e `-Wall` non bastano: l'avviso resta spento. In ChiBench nessun
file (su 47.088) ha questo commento: è raro, ma è silenzioso ed è la forma che il passo 1 dice di curare.
**Correzione:** cercare gli avvisi su una copia del testo unico senza i commenti `verilator lint_*` (provato: l'avviso torna).

### C5. Sostituire il blocco con spazi cambia il circuito quando il `generate` non ha `begin/end`
```
if (REG) always @(*) eop = a;
else     always @(*) eop = 1'b1;
always @(posedge clk) q <= ~eop;
```
Tolto il secondo `always`, l'`else` si prende la riga dopo. Con due istanze (`REG` 0 e 1, `al9`) il registro dell'istanza
con `REG = 1` sparisce: `q1` resta 0, Verilator dà 1, 4 corse su 4, nessun messaggio. Con `generate … endgenerate`
(`al12`) il testo non si legge più (errore di sintassi): la 17ª forma si ferma, mentre in 5.1 deve passare. Con un `for` (`al11`) si ferma per
registri doppi. In un quarto di ChiBench 12 file su 11.169 hanno un `always @(*)` attaccato così a un `if` o `else`
(conteggio per parole). **Correzione:** al posto del blocco mettere `initial;` più spazi (stessa lunghezza): `al9`, `al11`
e `al12` danno 0 differenze. I tre file in 5.1.

### C6. La regola "poco provato" toglie dal conto proprio dei moduli sbagliati
Sezione 5.4: un modulo è confrontato solo se almeno metà dei bit "tolti i costanti" cambia, "se no è *poco provato* e
non entra nel conto". *Costante* è ciò che **in Verilator** non cambia mai. In `casi/aperte/ax` (17ª forma) l'unico registro
in Verilator è sempre 0: tolti i costanti restano 0 bit, quindi il modulo è "poco provato" e fuori dal conto, anche se il
traduttore dà 1 contro 0 (rifatto: DIVERSO 4 corse su 4, oggi e con la sonda). Lo stesso per `al4`. Seguendo la frase alla
lettera, il lotto di esame può dire "0 errori, chiuso" con errori dentro. **Correzione:** "poco provato" si applica solo a un
modulo con 0 differenze; ogni differenza conta sempre, anche su un bit costante in Verilator.

## Rilievi ALTI

### A1. ChiBench non basta per 3 lotti di esame: basta per circa 1 e mezzo
Il piano conta 34.000 **moduli**, ma il lotto prende **un modulo per file** e i moduli uguali contano una volta. Rifatto:
47.088 file leggibili sotto 200 kB, solo **32.053 distinti** (senza commenti né spazi). Su 1.000 file distinti a caso, 431 hanno un
modulo utile (`conta.py`, solo Verilator). Quindi circa **13.800 file** (tra 12.800 e 14.800 al 95%). Servono 3 × 8.800 +
1.500 = 27.900. Anche prendendo tutti i moduli di ogni file sono circa 24.100. Se il primo lotto non è pulito, il secondo non
arriva a 3.000 confrontati: la regola "al massimo 3 lotti" non si può eseguire. **Correzione:** scrivere 1 lotto pieno più uno
ridotto, oppure prendere più moduli per file e far passare più forme prima dell'esame, oppure aggiungere un'altra
raccolta di codice vero; rifare il conto con i file distinti.

## Rilievi MEDI

### M1. La prova del "riferimento instabile" non vede il caso più semplice
Una lettura oltre la fine di un vettore largo spesso prende il **segnale vicino** nel modello, che è uguale a ogni corsa.
`h[i*8 +: 48]` su 1.024 bit con un altro registro accanto (`inst/a/ra.v`, `inst/b/rb.v`): 3 corse con
`MALLOC_PERTURB_` 1, 90 e 200 danno sempre lo stesso valore di Verilator (0xaecf00000000 contro 0). Per la regola resta
*diverso*, ma nessun traduttore può essere uguale. Non dice "chiuso" a torto: fa il contrario, può bruciare un lotto di
esame senza un errore nostro. Nella prova piccola la forma è uscita 1 volta su 103. **Correzione:** riconoscerla dall'albero di
Verilator (lettura larga con indice variabile che può superare la fine) e controllare a quel tick che l'indice esca davvero;
solo allora contarla a parte, con il nome.

### M2. Con 3 tentativi la sicurezza non è più il 95%
Se il traduttore sbagliasse 1 modulo su 1.000, un lotto da 3.000 uscirebbe pulito per caso nel 5% dei casi; con 3 lotti
almeno uno esce pulito nel 14% (1 − 0,95³). La frase "sicurezza al 95%" vale solo se è pulito il **primo** lotto.
**Correzione:** scrivere la sicurezza secondo il numero di lotti aperti (95%, 90%, 86%), oppure usare 4.100 confrontati a lotto.

### M3. Il filtro di sicurezza si aggira
Con il convertitore di oggi due file miei sono passati dal filtro di `pilota.py` e hanno **eseguito codice C** sulla macchina
(hanno creato un file): `$cpure("…")` e `` `systemc_implementation ``, tutti e due dentro `` `ifdef VERILATOR `` (`sic/s4.v`,
`sic/s5.v`, esito "clock passa"). Con "radice" si fermano, perché circt legge lo stesso testo. Nei file scaricati oggi: 0 in
ChiBench, 5 nelle altre raccolte. Il rischio pratico è basso, ma la frase "si saltano quelli con `$c`, DPI" non è vera.
**Correzione:** aggiungere al filtro `$c` seguito da qualunque lettera (`$cpure`) e tutte le direttive `` `systemc_* ``.

## Rilievi BASSI
- **B1.** In 5.4 "0 errori silenziosi" e "traduttore morto vale come diverso" non dicono la stessa cosa, e "lento" (1 su 300 in
  ChiBench) non ha una regola. Scrivere: 0 fra diversi e guasti; i lenti si contano a parte, con il nome.
- **B2.** I guasti elencati in 5.1 sono 9, nella sezione 6 sono "8" (due volte).
- **B3.** ChiBench è chiamato "codice vero", ma 2.462 file (5,2%) vengono da `steveicarus/ivtest`, che è già nel lotto di
  lavoro. Escluderli dall'esame per indirizzo, non solo per impronta.
- **B4.** Le due macchine GitHub non erano uguali: una EPYC 9V45, l'altra 9V74. Non cambia gli esiti.
- **B5.** Il repo `chimera` ha come licenza generale GPL-3; il piano scrive solo "mista per file". Non cambia la scelta: i file
  non entrano nel nostro repo.
- **B6.** `r[i] <= x` con `i` di 6 bit su 32 bit (`ix6`) nella sonda si ferma ancora per H6-bis, mentre il passo 2 dice che le
  potenze di 2 passano. Da sistemare scrivendo il codice.
- **B7.** `star5` in 5.1 deve passare, ma così com'è si ferma sempre: `clk` non è usato da niente ("la porta non è usata"), anche
  dopo aver tolto i blocchi. Serve l'involucro con il clock (quello delle raccolte) o un registro nel file.

## Cosa regge
- Tabella della prova piccola: tutte le somme tornano con il file degli esiti (1.651 file, 433 confrontati, 424 uguali, 8 sbagliati, 1
  riferimento instabile, 879 fermati). "Circa 1 su 4 GPL" torna (11.587 su 47.088).
- GitHub: 180 esiti uguali su 180, zero diversi dall'atteso; 292 e 350 s di installazione, 41 e 63 s di scarico. Il costo di
  12,5 s a modulo confrontato torna (27 casi). Le stime di ore e di attesa della sezione 6 tornano. La scelta (raccolte su
  GitHub, il resto qui) è giusta; il workflow ha solo il permesso di lettura.
- Passo 1 su `ax`, `star2`, `al4`, `al7` (due blocchi sulla stessa riga, uno vivo): 0 differenze. Blocchi con parametri che
  Verilator non segnala (`al2`, `al3`): 0 differenze anche senza toglierli.
- Modifica 3 con vettori che partono da 0 e indice largo senza segno, anche in funzioni, parametri e memorie (`n2`-`n5`,
  `k12`, `k23`): 0 differenze.

## Verdetto
**NON PULITO**: 6 critici, 1 alto, 3 medi, 7 bassi. La strada si può tenere: C1-C5 si correggono nei passi 1 e 2, C6 con una
frase. Prima di costruire vanno corretti nel testo e i file indicati aggiunti alla 5.1; A1 va deciso prima di aprire il
lotto di esame.
