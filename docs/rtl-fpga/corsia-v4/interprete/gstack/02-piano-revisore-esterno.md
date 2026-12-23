# Revisore esterno sul piano di C3 (`../PIANO.md`), 23/12/2026

**Risposta breve.** L'impianto è giusto (estendere il modello v4, controlli doppi, confronto con un interprete RTL). Però quattro punti del piano non reggono come sono scritti: P1, la sola prova legata al circuito, un interprete giusto la rifiuta tutta; P4 chiede un "se e solo se" che è falso; i limiti della scelta 6 non hanno una prova; una cosa che il contratto dà a C3 (`banco4.cpp`) non c'è.

Letti: piano, `CORSIA-v4.md`, `ISA-v4.md`, `modello_v4.py`, `corsia_isa.py`, `prove.py`, `carica4.py`; in parte `prove_v4.py`, `prova_corsia.py`, `banco4.cpp`. Non ho letto altri pareri. Verilator non rilanciato. Programmi delle prove: `/tmp/c3-esterno-piano/` (`a.py`, `b.py`, `c.py`, `d.py`; temporanei, i risultati sono qui).

## Rilievi

### 1. ALTO: i 20 programmi di P1 violano il contratto, un interprete giusto li rifiuta tutti
Piano, riga P1: "l'interprete fa le stesse scritture e gli stessi invii, con ciclo, registro, valore e riporto".
- `prove.py` r. 148 li controlla con `senza=(10,)`: leggono riporti a caso. Con tutti i controlli: **20 rifiutati su 20, tutti da K10** (`a.py`).
- 977 dei loro 1.920 registri iniziali hanno riporto 1. Il file del programma non può dirlo: `init` ha riporto 0 (§7). Rifatti con riporto 0, **375 uscite su 28.834 sono diverse** da quelle confrontate con `corsia.v` (con il riporto vero la mia riesecuzione è uguale a tutte le 28.834).
- I valori che arrivano non vengono dai core: il registro letto dal `SEND` è a caso. In 381 `SEND` su 16.013 lo stesso registro dovrebbe valere un numero diverso da prima (`c.py`).

Quindi P1 passa solo saltando controlli e caricamento, e il piano non lo dice.

**Correzione:** scrivere in P1 che si prova solo l'esecuzione della corsia: K10 spento solo lì (statico e in corsa), registri iniziali {riporto, valore} scritti nel modello e non da `init`, arrivi messi alla porta con il valore di C1. Aggiungere che gli stessi 20 programmi, con K10 acceso, devono essere rifiutati. Il percorso intero (file, core normali, `SEND`) resta a P2.

### 2. MEDIO: il "se e solo se" di P4 è falso anche con due modi giusti
- **Il controllo statico accetta, l'interprete si ferma.** Nell'esempio di C1 cambio un registro (la `OR` del core 1 legge r1810, mai scritto): `corsia_isa.controlla` risponde K0, cioè accettato. `modello_v4.py`, con una lettura uguale, si ferma: "legge r1810, non scritto in questo Vcycle" (`b.py`, a). È normale: il §9 dice che `corsia_isa.py` non guarda i temporanei. Ma "un registro" cambiato è proprio uno dei guasti di P4.
- **Il controllo statico rifiuta, l'interprete non vede niente.** `modello_v4.py` cerca gli scontri nel tempo vero, e una pausa fra i due invii li nasconde (`ISA-v4.md` §4 lo dice). Toro 4 × 3, due `SEND` che arrivano insieme (cicli 0 e 5), scadenza 3, controllo statico tolto: con ritardo 1 lo scontro si vede; **con ritardo 30 e 60, 20 Vcycle, nessuno scontro visto** (`b.py`, b). Per K8 il caso è "corsia contro toro".

Con il piano B della scelta 3 si andrebbe a cercare un errore in C1 che non c'è.

**Correzione:** in P4 confrontare solo le violazioni K4-K12, per numero; quelle solo della v4 (temporanei, fili del toro, lotti, stato) si contano a parte. K8 in corsa si controlla sul tempo logico (j, t), oppure P4 gira senza pause; lo scontro nel tempo vero resta per P5.

### 3. MEDIO: i limiti della scelta 6 non hanno nessuna prova
La scelta 6 aggiunge una funzione per parole, code e tabelle, con il valore della corsia in coda a s + Lf. Nessuna riga da P1 a P7 la prova; P8 parla solo delle "regole dell'interprete" viste da P1-P6.
Conta: 60 `XSEND` di fila da un core solo, L 14, Lf 4, funzione `_riempimento` di `carica4.py`: **picco 5 contando s + L, 15 contando s + Lf**. Con una coda da 8 la regola sbagliata accetta un programma che non ci sta (`d.py`). Nessuna prova del piano se ne accorge.

**Correzione:** una prova in più: per ogni limite un programma al limite esatto (passa) e uno sopra (rifiutato), con un caso della coda in cui s + L e s + Lf danno risposte diverse. Metterla nell'elenco di P8.

### 4. MEDIO: manca `banco4.cpp`, che il contratto dà a C3
`CORSIA-v4.md` r. 158, riga C3: "pausa minima del §6 al posto di hmax, che oggi sta in `modello_v4.py` **e `banco4.cpp`**". Il piano non nomina `banco4.cpp` né dice di rimandarlo. La riga C7 del contratto non lo elenca, quindi resta di nessuno.
Conta: `banco4.cpp` r. 30 e r. 209 accettano ogni pausa da max(1, hmax) in su. Su 18 × 18 passa una pausa di 34 cicli, dove con la corsia ne servono 40.

**Correzione:** o si fa qui (pausa minima come parametro del banco), o si scrive nel piano che passa a C7 e lo si aggiunge alla riga C7 del contratto.

### 5. BASSO: 5 degli 87 guasti di P3 non possono passare dal caricamento con lo stesso numero
- 4 guasti di K1 sono il registro 21 del circuito (`prove.py` r. 355-356): non stanno né nel documento né nei file, e l'interprete non ha un circuito.
- Il guasto K1 "7 posti", passato dal file, dà **K13** (`leggi_corsie`), non K1 (`a.py`).

**Correzione:** scrivere che i 4 del registro 21 si provano con `controlla_circuito` e che "7 posti", dal file, dà K13. Gli altri 82 non li ho passati uno per uno dal file: lo farà P3.

### 6. BASSO: in P5 la pausa della fermata non può dare scontri
Con V = 1 ogni effetto arriva entro VCPL (K6), e la fermata si aspetta a fine periodo: non c'è più niente in volo. Misura su 3 × 2, pausa portata a 1 ciclo: **voli 1, 2.832 corse, 0 scontri**; stesso programma con voli 2, 5.487 corse, 3 scontri (`c.py`). Se "almeno uno" vale per ogni tipo di pausa, P5 non può passare.

**Correzione:** "almeno uno" con lotto in ritardo e con credito; per la fermata si chiede solo zero scontri.

## Controllato e a posto
- Confermati: 866 righe di `modello_v4.py`; commit `1928850c`; r. 497 di `PIANO-v4.md`; tempo della v4 (20 circuiti per 2 voli: 3,9 s qui, il piano dice 3,4).
- Scelte 2, 5 e 7: nessun errore provato. Gli altri compiti della riga C3 (13 controlli, pausa nel modello, nomi fino a 4.095) nel piano ci sono.

## Conteggio
CRITICO 0, ALTO 1, MEDIO 3, BASSO 2.

**Esito: NON PULITO.**
