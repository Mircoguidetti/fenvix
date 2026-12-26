# gstack plan-eng-review sul PIANO.md (versione 2), 25/12/2026

Skill seguita a mano: niente preambolo, telemetria, domande o rete. Dove la skill chiede, ho preso la raccomandazione: **deciso da Claude, da rivedere**.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** piano, incarico, i due rapporti sulla versione 1, il codice in corso (una copia in `/tmp/rev-gstack-v2/lab`, uguale ai file del repo a fine lavoro). Cinque circuiti piccoli miei, generati con `genera.py --backdoor` e fatti girare con lo stesso banco sul chip e sul guscio. Su PicoRV32: dei `full_case` ne resta davvero uno solo, quello di `mem_wordsize`.
- **NON verificato:** i numeri del piano su PicoRV32 (142 registri, 9.000 scritture, 3,8 milioni di parole) e la prova di `instr_jal`: la compilazione non finisce nei 100 secondi che avevo per comando. UVM intero e le due versioni di UVM: nei miei banchi le funzioni `uvm_hdl_*` sono chiamate senza UVM. Rocket e asserzioni. Nessun revisore esterno lanciato da qui.

## Rilievi

### 1. ALTO, architettura (fiducia 9/10): scrittura nello stesso istante del fronte, ma prima che il clock salga
- **Piano, riga 16:** "Fra due fronti si legge e si scrive"; ci si ferma solo "dopo il fronte". Ma la riga 7 dice che nel chip "la logica si ricalcola all'evento dopo": se in quell'istante sale il clock, il registro prende la logica vecchia. Il motore usa quella nuova.
- **Prova:** `wire n = r + 1; always @(posedge clk) begin q <= n; r <= d; end`; il banco scrive `r = 40` (esadecimale).

| Banco | Chip | Guscio |
| --- | --- | --- |
| scrive, poi `clk = 1` senza ritardo | `q=01` | `q=41`, nessun messaggio |
| `#25` in un processo, clock che sale a 25 in un altro (due ordini) | `q=01` | `q=41`, nessun messaggio |
| controllo: un'unità di tempo prima del clock | `q=41` | `q=41` |

- **La prova a caso non lo vede:** `deposit_check.cpp`, `Chip::write`, chiama `eval()` subito dopo ogni scrittura.
- **Correzione:** il guscio segna l'istante di ogni scrittura accettata; se il fronte arriva nello stesso istante, si ferma con un messaggio. Va aggiunto agli errori (riga 19), ai momenti del paragrafo 4 e ai guasti del paragrafo 5.

### 2. ALTO, architettura (fiducia 9/10): la regola (b) blocca solo il registro che sceglie, non quelli che lo riempiono
- **Piano, riga 15:** "(b) il registro sceglie un `case` di cui il convertitore tiene il `full_case`". Un registro a monte può portare lì, un ciclo dopo, un valore senza voce.
- **Prova:** `pre` vale solo 0, 1 o 2; `sel <= key == 32'hC0DE1234 ? pre : 0`; `(* full_case *) case (sel)` ha le voci 0, 1, 2 (la 2 dà 55). `genera.py`: 64 scritture, 0 registri fermati dalla prova a caso, in sola lettura solo `sel`. Il banco dà la chiave e scrive `pre = 3`: due fronti dopo il chip ha `q=00`, il guscio `q=55`, nessun messaggio.
- È la stessa classe del CRITICO della versione 1 (la chiave a 32 bit nasconde la differenza). La riga 40, "le regole (a) e (b) coprono le due cause conosciute", oggi non è vera.
- **Su PicoRV32 non succede:** `mem_wordsize` riceve solo le costanti 0, 1 e 2 (`picorv32.v:1493, 1861-1863, 1886-1888`).
- **Correzione:** seguire i valori che arrivano al registro della scelta: se sono solo costanti con una voce, o il registro stesso, va bene; se no si bloccano anche i registri da cui arrivano, fino in fondo. In alternativa, dopo una scrittura il guscio controlla a ogni ciclo che la scelta abbia una voce, e se no si ferma. Questo chip diventa un guasto del paragrafo 5.

### 3. MEDIO, codice (fiducia 9/10): il codice in corso non fa quello che dice la regola (b)
- **Piano:** "se la scelta non è fatta di soli registri, non si scrive nessun registro". Giusto. `deposit_check.py` però confronta solo l'ultimo pezzo del nome (`last = {e: re.split(r'[./]', e)[-1] ...}`), senza guardare il modulo.
- **Prova:** in un modulo interno la scelta è un filo `sel`; nel modulo di cima c'è un registro che si chiama anche lui `sel`. Viene bloccato quello sbagliato e `u.pre` resta scrivibile: chip `q=00`, guscio `q=55`, nessun messaggio.
- È MEDIO perché il piano è giusto e il codice non è finito; nella revisione del codice sarebbe ALTO. **Correzione:** cercare il nome dentro il modulo del `case`, e aggiungere questo caso alle prove.

### 4. BASSO, prove (fiducia 10/10): i nomi doppi sono tre, non due
- **Piano, riga 28:** "`mix` e `k` ci sono due volte". Anche il modulo `a`: `tri_state/e3.sv` e `pull/h_pullup.v`. La regola "un nome doppio è un errore" lo prende: basta correggere l'elenco.

## I rilievi della versione 1
| Rilievo | Nella versione 2 |
| --- | --- |
| 01-1, 02-1: letture anticipate fra FPGA | **risolto**, provato con 2 FPGA: `ptr` in sola lettura, il registro prima si scrive e dà i valori del chip. La parte di 02-1 sugli stati che il chip non raggiunge è risolta a metà: rilievo 2 |
| 02-2: scrittura al fronte | **a metà**: dopo il fronte sì, prima nello stesso istante no (rilievo 1) |
| 01-2 larghezza, 01-4 casi di errore, 01-5 due UVM, 01-6 `full_case` | risolti nel testo |
| 01-3: gruppi di opzioni (53 righe, 15 con opzione: ricontate) | risolto, manca `a` (rilievo 4) |
| 02-3 riferimenti gerarchici, 02-4 memorie su PicoRV32 e Rocket | risolti nel testo |

## Sezioni della skill
- **Ambito:** va bene, non si riduce. **Fuori:** scrittura delle memorie, FPGA vera, asserzioni dentro il motore. **Già esistente e riusato:** `nomi.cpp`, `prova_casi.sh`, `backdoor.sh`.
- **Architettura:** rilievi 1 e 2. **Codice:** 3. **Prove:** 4, più i casi nuovi di 1, 2 e 3. **Velocità:** nessun rilievo provato.
- **Percorso:** `banco -> uvm_hdl_* -> nome -> si può scrivere? [2, 3] -> momento giusto? [1] -> motore e copie -> uscite`.
- **Guasti silenziosi senza prova né messaggio:** due, i rilievi 1 e 2. **Lavoro in parallelo:** no, un solo gruppo di file.
- **Da fare prima di chiudere:** T1 rilievo 1, T2 rilievo 2, T3 rilievo 3; T4 rilievo 4. Prove rifacibili in `/tmp/rev-gstack-v2` (`go.sh`; cartelle `t1`, `t1b`, `t2`, `t4`, `t6`), cartella temporanea.

## Conto
CRITICO 0, ALTO 2, MEDIO 1, BASSO 1.

**NON PULITO**
