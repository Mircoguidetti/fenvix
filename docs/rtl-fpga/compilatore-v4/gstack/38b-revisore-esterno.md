**PULITO** (zero critici e zero alti provati)

CRITICO 0 / ALTO 0 / MEDIO 1 / BASSO 1

Commit f4dad01c, cambiamento `63b83e15..f4dad01c`.

## MEDIO 1. Con costo 0 il taglio nuovo fa più lotti del necessario: un chip che prima compilava ora è rifiutato con ogni K, e il rimedio scritto non funziona
**Dove:** `batches.py:38-50` (`cut_long`), `test_batches.py:458` (`n if cost else len(at)`), `LEGGIMI.md:114`, `PIANO-lotti-invii.md` §2.5 e riga L4 del §4.

`cut_long` taglia all'ultimo ciclo possibile. Così i gruppi sono il minimo, ma i **lotti** no: il taglio tardi spezza anche le coppie che potevano stare in un lotto solo. La ricerca di prima (63b83e15) teneva il minor numero di lotti.

**Prova** (`/tmp/x23-w/chip.py`): 8 FPGA, toro 12 x 12, `--exchange 2000`, costo 0. La FPGA 0 manda 8.200 parole alla FPGA 1 e 1.344 a ciascuna di altre 6 (16.264 in tutto).

| Codice | K | Esito |
| --- | --- | --- |
| prima (63b83e15) | 2 | **compila**: tagli [27, 749], 8 lotti, 1.018 righe, periodo 2.763, uguale all'interprete (5 cicli) |
| adesso | 2, 3, 7 | **rifiutato**: `more than 1,024 rows in one direction: [('out', 0, 1030)]` |
| adesso | 1 | **rifiutato**: `a batch of more than 255 rows: [(0, 8200)]` |

Con 8.180 e 1.320 parole (16.100 in tutto) compilano tutti e due, stesso periodo 2.761: prima 8 lotti, adesso 14.

**Conseguenza:**
- un chip valido vicino al tetto si perde; nessun valore di `--batches` lo salva. Il LEGGIMI dice "vicino al tetto si prova `--batches 1`" e "più basso se sono le righe per verso": qui è falso. Senza `--exchange` compila e avvisa;
- il §2.5 dice ancora "a parità, meno lotti" e L4 chiede "stesso numero di lotti". Con costo 0 non è più così. La prova conta i gruppi e non i lotti: nei suoi 51 casi con costo 0 e taglio i lotti sono per caso anche il minimo, quindi non lo fa vedere. RISULTATI ("quelle tabelle non servono: ora basta una passata") lascia credere che il risultato sia lo stesso.

**Perché non ALTO:** succede solo oltre circa 16.000 parole da una FPGA, zona che il LEGGIMI dichiara a rischio, e il §2.5 ora dice "all'ultimo ciclo possibile": il codice segue quella frase. I chip misurati sono al 27 % del tetto. Il programma non è mai sbagliato.

**Correzione:** a parità di gruppi scegliere i tagli con meno lotti (e poi meno righe), con una passata che non usa tabelle quadrate; rimettere in L4 il conto dei lotti anche con costo 0; aggiungere un caso come questo. Se si tiene il taglio tardi: scrivere nel §2.5 e in L4 che con costo 0 i lotti possono non essere il minimo, e nel LEGGIMI che `--batches 1` non serve se una coppia supera 8.160 parole.

## BASSO 1. Il taglio con costo 0 è provato solo fino a 10 cicli e 4 gruppi
**Dove:** `test_batches.py:441-442`: i casi con 20-40 cicli hanno sempre un costo maggiore di 0 (`cost or Fraction(47, 10)`), e K arriva a 4.

**Prova:** in `batches.py:50` aggiunto `and len(words) <= 10` (oltre 10 cicli un lotto solo, anche se supera 255 righe). `programs`, `same`, `cuts`, `roads`, `queues`, `pace`, `disk`, `masks`, `stopped`, `check`, `command` e `golden.py` (753 casi): tutte `ALL GOOD`. Anche con al più 4 gruppi (`min(most, 4)`) `cuts` dà 3.000 su 3.000.

**Conseguenza:** un chip vero con più di 8.160 parole fra due FPGA ha sempre più di 10 cicli con invii, salvo tori da più di 800 core: proprio il caso per cui esiste `cut_long` non è guardato. Il codice di oggi lì è giusto (sotto).

**Correzione:** una parte dei casi con molti cicli a costo 0, con K fino a 7.

## Controllato e trovato giusto
- **Taglio con costo 0, contro il codice di prima**, 6.000 casi a caso (fino a 30 cicli, 7 FPGA che ricevono, K 1-7): stesso numero di gruppi sempre, stesso giudizio su "255 righe si evitano o no". Più lotti di prima in 9 casi (il medio), mai meno.
- **Taglio con costo maggiore di 0:** identico a prima negli stessi 6.000 casi.
- **Programmi interi con il taglio nuovo:** 60 chip ad anello con il limite abbassato a 1-3 righe, K 1-7, X da 1 a 1.000.000: 44 compilati, tutti uguali all'interprete, periodo mai più lungo del programma di oggi, fino a 6 lotti per coppia; 16 rifiutati, tutti con K troppo piccolo.
- **Casi limite di `cut_long`:** il primo ciclo non può superare 8.160 parole (al più 2.048 core), quindi `before` esiste sempre; nessun invio e un ciclo solo escono prima.
- **Memoria:** 12.000 cicli a costo 0: 0,02 s e 34 MiB, come scritto. Con costo 1 e 4.000 cicli: 687 MiB con K 2, 931-937 MiB con K 7. I 33 secondi dipendono dal chip: qui da 4 a 71.
- **`mutants.txt`:** 289 righe, nessuna vecchia; il motivo cambiato ("without term 2") è vero: con K 1 la ricerca trova lo stesso lotto solo. I 19 cambiamenti di `cut_long` sono tutti visti (11 da `cuts`, 8 da `golden`).
- **Numeri nei documenti:** 4.866 cambiamenti, 289 motivi, 89 guasti (87 nelle regole), 52 pezzi e 41 con guasti, e i conti di L4 rifatti e uguali al log. 4.480 su 16.384 = 27 %.
- **Esempio di RISULTATI** (2.336 parole a 7 FPGA): rifatto sulla funzione dei tagli: 1.022 righe con K 1, 1.036 con K 2 e costo 1,75. Vero, ma con costo 0 K 2 non taglia e resta a 1.022.
- **Il messaggio del rifiuto** ("other --batches") è uguale in memoria e su disco.

## Non controllato
- La corsa intera di cambiamenti e guasti (in corso su GitHub Actions). I cambiamenti di `cut` non li ho finiti: la corsa si è fermata al mio limite di tempo.
- I guasti di `test_batches.py faults`: contati, non rilanciati.
- Rocket a 64 core e lr10: non ricompilati.
- Se il medio possa anche allungare il periodo (quando il ripiego sul programma di oggi riesce): non provato.
- I rapporti delle revisioni precedenti: non letti, come chiesto.
