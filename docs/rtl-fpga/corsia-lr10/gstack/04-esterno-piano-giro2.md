# Revisore esterno, giro 2: piano e programmi della corsia su lr10 (23/12/2026)

Revisore nuovo, solo file e domanda; i rapporti in `gstack/` non letti. Nessun file del repo cambiato, tranne questo. Prove in `/tmp/rev4/`, un processo alla volta, al più 0,9 GB.
Durante la revisione sono finite le due corse vere del seme 1 a 315 core (`/tmp/cl/r/`): FPGA 5 **2.029**, FPGA 6 **2.541**. Le ho usate come prova.

**Risposta:** il piano risponde alle due domande, e i programmi misurano quello che dicono. La regola però può non chiudersi mai (M1), e la prova dei guasti fallisce su un calendario buono (M2).

## Da correggere

**M1 — MEDIO. Con la regola 1 "non serve" è quasi irraggiungibile, anche a guadagno mediano nullo** (PIANO, "Regola per decidere", punti 1 e 3).
- "Non serve" chiede che *tutti* i semi stiano sotto il 5%. Il 331 senza corsia (N 4) fa come macchina 2.570 / **2.843** / 2.568 con i semi 1 / 2 / 3 (da `o8-memorie/risultati/lr10sm/`; il 2.843 è la FPGA 5).
- Seme 1: la FPGA 6 con la corsia fa 2.541, quindi la macchina va al più (2.570+685)/(2.541+685) = **1,009**: sotto il 5%, sicuro.
- Seme 2: (2.843+685)/(V+685) è almeno 1,05 per ogni V fino a 2.675 (con V = 2.541 fa 1,094). Il 2.843 è prima della priorità corretta, che sulla FPGA 5 a 315 core toglie lo 0,7% (2.687 → 2.669).
- Basta quel seme per escludere "non serve". Il punto 3 aggiunge 3 semi ma cambia solo la condizione del "serve": il seme 2 resta sopra il 5%, quindi con una mediana sotto il 5% (per esempio 1,01) l'esito è "non deciso" per costruzione, con 3 semi e con 6. La regola 2 ha la stessa forma.
- **Correzione**, punto 3, dopo "almeno 5 semi su 6 sopra 1)": "**Non serve** / **non servono**, con 6 semi, se la mediana è sotto il 5% e almeno 4 semi su 6 sono sotto il 5%. Solo il resto è non deciso." Scrivere che è cambiata dopo aver visto le FPGA 5 e 6 del seme 1.

**M2 — MEDIO. Il guasto "stato" di `ricontrolla.py` non viene preso sul calendario vero della FPGA 5.**
- `ricontrolla.py /tmp/lr/sm/pezzi /tmp/cl/d/p5-k315-N4-s1.pkl --guasti` → `guasto stato: NON PRESO {'dati': 2, 'posti': 1}`, `errori`, uscita 1. Sulla FPGA 6 invece è preso.
- Il controllo è giusto, è sbagliato il guasto: `lento` è la prima `scrivi` con t > 100, e lì (parola 955, core 18) nessuno legge il valore vecchio in quel core. 2.175 `scrivi` su 25.716 sono così.
- **Correzione** in `guasti()`: `letti = {(I[z[3]][f], z[1]) for z in nodi if z[0] == 'op' and z[5] > 0 for f in CAMPI if f in I[z[3]]}` e
  `lento = primo(lambda z: z[0] == 'scrivi' and z[5] > 100 and (z[4], z[1]) in letti)`. Provata: `{'dati': 2, 'stato': 1, 'posti': 1}`, preso.
  Aggiungere lo stesso per `copia` con `(z[4], z[2]) in letti`: provato, preso.

**B1 — BASSO. I 30 passi del piano B 2 non arrivano a fermarsi, e sulla FPGA 6 non possono servire.** `affina` confronta calendari con 2 giri di `migliora` con una partenza che ne ha 10.
- FPGA 6: partenza 2.541 con 10 giri, 2.833 con 2; i 30 passi scendono da 2.833 a 2.675 e nessuno è tenuto. FPGA 5: il migliore è al passo 29 di 30, ancora in discesa.
- Effetto misurato, piccolo: sulla FPGA 6 con 10 giri a ogni passo si arriva a **2.522** in 8 passi (−0,7%); l'insieme dopo i 30 passi, con 10 giri, dà 2.555. Sulla FPGA 5 l'insieme finale con 10 giri dà 2.025 invece di 2.029.
- **Correzione:** scrivere che ogni VCPL con la corsia è un limite alto (non solo "con meno passi"), e rifare con `--migliora-affina 10` la FPGA che comanda, a 315 e a 420 core, prima del verdetto.

**B2 — BASSO. "A 420 pesa di più quasi ovunque" è falso con il conto usato nella stessa riga.** 1.242-1.655 sono le parole di programma per core (invii compresi). Lo stesso conto a 420 dà 1.289 1.287 1.035 1.287 1.287 1.006 1.317 1.289:
la fila (1.260; 1.386 nella 5) pesa di più solo in **2 FPGA su 8** (2 e 5). O8 §2 lo dice: contando gli invii il punto è a 430 core. **Correzione:** "a 420 solo nelle FPGA 2 e 5; senza contare gli invii, in tutte".

**B3 — BASSO. `esegui.sh` salta una corsa se c'è il `.json` anche quando il calendario non c'è più, e non chiama mai `ricontrolla.py`.** Prova su una copia: `.json` presente, `DISEGNI` vuota → uscita 0 e nessun messaggio.
I calendari stanno in `/tmp`: dopo un riavvio la seconda prova non si può fare e nessuno lo dice. **Correzione:** senza `SENZA`, saltare solo se c'è anche `$DISEGNI/p$p-k$k-N$N-s$s.pkl`; alla fine lanciare `ricontrolla.py` sui calendari, con `--o`.

## Confermati (rifatti)

- 2.570 = massimo delle 8 FPGA a 331, N 4, seme 1; da 331 a 420 core la velocità va 0,959 / 1,050 / 0,995 (t_x 2,74); file, fila 90-99, 1.260-1.386; 1.873 parole nella FPGA 6 e 234 registri di rete nella FPGA 2.
- (1.086.366 − 53.384) / 3.273 = 315,6; a 420 core 2.446-2.460 LUT per core, logica −33%; 1,30 e 1,23 come tetto dell'attesa; memoria di O8 5,5 e 6,8-6,9 GB.
- Opzioni uguali a `vincolo-br6_k256_Lf4_s4` (10 / 30 / 8 / 2); stessa divisione e stesso controllo contro O8; la sostituzione di `calendario_lista` e `affina` fa quello che dice.
- `ricontrolla.py` sui due calendari veri: **0 errori**, VCPL 2.029 e 2.541, nodi, carico, core che mandano e ricevono e registri per banco uguali ai `.json`. Guasti miei in più (copia anticipata, copia tolta, `XSEND` tolto): tutti presi.
- FPGA 5: 78 core con memoria, tutti nei posti di `o8.posti_memoria(315, 18, 18, 4)`, al più 32.768 parole. I 30 passi della FPGA 6 rifatti da me danno gli stessi VCPL della corsa.
- Tempi veri a 315 core: 18 e 27 minuti, picchi 4,6 e 5,8 GB, due insieme: dentro la stima.

## Aperti (non sono errori provati)

- L'attesa 1,1-1,25 è già smentita per il seme 1: la macchina a 315 core è almeno 2.541, cioè al più circa 1,01 volte (con queste opzioni). Va lasciata com'è e scritta così nei risultati.
- `ricontrolla.py` non vede il termine di paragone: con `--senza` il calendario non si salva (`dove`), quindi il 331 con la priorità corretta ha solo il controllo `verifica`.
- Le altre 6 FPGA a 315 core e tutte quelle a 420 non erano finite: chi comanda non si sa ancora.

## Esito

**PULITO** (zero CRITICO e zero ALTO): CRITICO 0, ALTO 0, MEDIO 2, BASSO 3. M1 va corretta prima di leggere il verdetto, M2 prima di dichiarare la prova dei guasti.
