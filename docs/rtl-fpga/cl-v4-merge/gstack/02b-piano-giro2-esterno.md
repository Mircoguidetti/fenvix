# Piano, giro 2: revisore esterno (24/12/2026)

Ho ricevuto solo file e domanda. Prove in `/tmp/rev2b` (Yosys 0.72, tclsh 8.6).

**Risposta:** quasi. Il piano copre l'incarico, ma una riga nuova dei rapporti può ribaltare la risposta di una sintesi pagata, e nessuna delle prove previste se ne accorge.

## 1. ALTO. Il pezzo "altro" prende anche i registri di AWS e li conta contro la v4
Il piano (riga `rapporti.tcl`) dice: un nome fuori da `u_fnx`, che non è né dello scambio né del top, va in "altro" e non più in `ponte`.

Ma il circuito finito contiene anche la shell di AWS: `build_level_1_cl.tcl` unisce `cl_bb_routed` alla nostra parte, che sta sotto `WRAPPER/CL`. I nomi della shell (per esempio `WRAPPER/IO_SHIM/...`, `aws_clock_properties.tcl:40`) finiscono in "altro", che sta in `DA_V4` e `A_V4`: conta come "solo v4".

**Prova.** Quella riga in una copia di `rapporti.tcl`, con il Vivado finto di `prova_rapporti.py`. Stessi percorsi nei due casi; il più lento va dallo scambio alla shell, a 200 MHz. Nome del registro della shell e ritardi sono inventati: il file vero della shell qui non c'è.

| `rapporti.tcl` | S | host | Risposta di `regola.py` |
| --- | --- | --- | --- |
| di oggi | 238,1 | 200,0 | V4, si corregge la porta dell'host |
| come dice il piano | 200,0 | 250,0 | **SOTTO** (86,99 %), si rifà la sintesi |

Una seconda sintesi si paga, e un altro SOTTO porta alla strada B.

**Perché le prove non lo vedono:** `prova_rapporti.py` prende i nomi da Yosys, dove la shell non c'è. Nel top intero, fuori da `u_fnx` e `u_exchange`, ci sono solo `rst_n_q` e `rst_n_qq`.

**Correzione:** "altro" vale solo per i nomi sotto `WRAPPER/CL/`. Quello che sta fuori è un pezzo `shell`, in classe `host`. In `prova_rapporti.py` si aggiungono a mano percorsi scambio-shell, shell-ponte e shell-shell, e devono finire in `host`. Guasto apposta: tolta la riga `shell`, la prova fallisce.

## 2. MEDIO. Con K1 il percorso più lungo resta senza limite
Il piano dice che il 2 % "non si alza". Però lo tiene solo sui percorsi che toccano la coda; il più lungo in tutto è soltanto "scritto nei risultati". Oggi si ferma.

**Prova,** core da solo, filo da 0,4 ns:

| Core | Più lungo | Più lungo che tocca la coda |
| --- | --- | --- |
| E2 | 6,12 ns | 2,55 ns |
| K1 | 6,62 ns | 3,01 ns |
| K1 con una moltiplicazione lenta aggiunta apposta | **11,16 ns** | 3,01 ns |

Il terzo core è 1,82 volte E2 e passa. Il limite sulla coda è 6,24 ns: può raddoppiare senza che si veda.

**Correzione:** la prova si ferma anche se il più lungo supera quello misurato e spiegato di K1, più il 2 %. La coda si confronta con la coda di K1, non con il più lungo di E2. Guasto apposta: il core lento qui sopra deve fallire.

## 3. BASSO. `space.py` non può fallire con un guasto di funzionamento
Il piano vuole "un guasto nel file vero" e che ogni prova del core fallisca da sola, `space.py` compreso. Ma `space.py` guarda solo memorie e tempi.

**Prova:** con il guasto "il quarto non è tenuto" (`mem_riga[16*m_ra[1:0] +: 16]`) dà 4,5 Block RAM, 2 URAM e 6,12 ns, dentro i limiti.

**Correzione:** scrivere quale guasto va con quale prova: per il core almeno due, uno di funzionamento e uno di memoria.

## 4. BASSO. "Potenza di 2 ammessa" non dice quali
65.536 è una potenza di 2, ma nel core `16'(W)` diventa 0 e la memoria non si scrive mai (`m_wa < 16'(W)`).

**Prova:** Yosys conta 3 URAM con 32.768 parole e **1 sola** con 65.536: resta il programma, i dati spariscono.

**Correzione:** scrivere il massimo, 32.768, e provare che `lancia.sh` rifiuta 65.536.

## Controllato, senza rilievi
- La maschera per 4 × 2 con 1 su 4 è `0x41` (core 0 e 6): al contrario è diversa, quindi il guasto si vede. Per 8 × 8 sono 16 core.
- K1 dà 4,5 Block RAM e 2 URAM per core; il kit copia anche i `.vh`.

**Conteggi: critici 0 / alti 1 / medi 1 / bassi 2. NON PULITO.**
