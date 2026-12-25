# Revisore esterno, 97 core, giro 3 (25/12/2026)

**Esito: 0 critici, 0 alti, 1 medio, 2 bassi.** Le due correzioni funzionano e non hanno rotto `launch.sh` né `collect.sh`. Resta però un caso raro in cui il blocco non vede una misura già partita.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, su una copia in `/tmp/rev25`:** `test_bench.sh allcores` passa (27 s), `test_fake_aws.py` passa (gruppi 24, 15, 1), 9 guasti piantati, 8 percorsi di rilancio con AWS finto, tempi e costi di `COME-SI-LANCIA.md` contro `limits.sh` e `cost.py`.
- **NON verificato:** AWS vero. Nel rilievo 1 la risposta persa è simulata: non so quanto è probabile. Non ho rifatto `test_machine.sh`, né le corse vere su lr10 e 3×3.

## I test nuovi vedono i guasti? Sì, 9 su 9
| Guasto piantato | Visto da |
| --- | --- |
| tolto il 10% in più; tolto tutto il controllo del tempo; stima della coppia con un programma solo; velocità sbagliata per la seconda configurazione; stima non aggiornata con l'ultima coppia; corsa non fermata alla fine del tempo | `test_bench.sh allcores`, tutti e 6 |
| `launch.sh` non guarda `unknown.txt`; non lo scrive; accetta `FNX_ANCORA` con qualsiasi parola | `test_fake_aws.py`, tutti e 3 |

## Rilievi provati
**1. MEDIO: un secondo lancio a pagamento, senza `FNX_ANCORA=si`, è ancora possibile.** `machine.txt` e `unknown.txt` si scrivono solo dopo la risposta di AWS. Se AWS accende e la risposta si perde, o la pagina si chiude in quel momento, nella cartella non resta nessuno dei due. Prova con AWS finto:
```
risposta persa:  code 1, accensioni 1, macchina accesa, allarme no, "ERRORE:  Read timeout on endpoint URL"
  rilancio con la macchina accesa:                 si ferma (vede l'etichetta), accensioni 1
  rilancio dopo che si è cancellata, mai raccolta: code 0, accensioni 2
pagina chiusa:   rc -9, macchina accesa, nella cartella solo files e user-data.sh
  rilancio dopo che si è cancellata:               rc 0, accensioni 2
```
Se invece si raccoglie prima, il blocco funziona: `collect.sh` scrive lui `machine.txt`.
Nello stesso caso è falsa la frase di `COME-SI-LANCIA.md` "Se il lancio dice ERRORE: o non ha acceso niente, o ha già spento da solo la macchina, o scrive che cosa fare": la macchina è accesa e il messaggio non dice niente.
Perché non è alto: serve un guasto raro proprio in quel momento, poi nessuna raccolta per ore e un rilancio che le istruzioni vietano. I due freni dentro la macchina restano.
Rimedio: scrivere `unknown.txt` **prima** dell'accensione vera e toglierlo solo quando AWS rifiuta in modo chiaro (`An error occurred (...)`) o quando c'è `machine.txt`. Nelle istruzioni: dopo un ERRORE che non spiega, lanciare la raccolta.

**2. BASSO: `FNX_ANCORA=si` resta attivo nella pagina.** Le istruzioni lo fanno mettere accanto a `FNX_TIPO`, cioè dentro `export`. Dopo una seconda misura concordata, il comando 1 normale nella stessa pagina ne accende una terza. Prova: `third paste, without ANCORA: CORSA PARTITA ... starts 3`.
Rimedio: metterlo solo davanti a `bash` (`| FNX_ANCORA=si bash`).

**3. BASSO: i documenti non dicono di `unknown.txt`.** `COME-SI-LANCIA.md` ("Il blocco è il file `machine.txt`") e `PIANO-97-CORE.md` §5 citano solo `machine.txt`; `launch.sh` righe 23 e 106 usano anche l'altro.

## `COME-SI-LANCIA.md` è vero e sicuro?
Sì, tranne i punti 1, 2 e 3. Tornano: 35 minuti, 2 ore e 20, 4 ore e 50, 5 ore e 30, 12,91 € tipici, 22,39 € massimi, circa 3,90 € l'ora.

PULITO
