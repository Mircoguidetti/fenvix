# Review delle correzioni dopo il giro 3 (commit f4dad01c, differenza da 63b83e15)

**Verdetto: PULITO.** Critici 0, alti 0, medi 1, bassi 1.

Nessun programma sbagliato. `cut_long` rispetta la regola scritta nel piano in tutti i casi provati e il difetto di memoria è chiuso.
Un caso è peggiorato: un chip costruito apposta, al 99,8 % del tetto delle parole, prima compilava e ora si rifiuta.

Skill: gstack `review`, "full review" con `--all-specialists` (c'è un solo specialista, `cross-cutting`, fatto da chi scrive). Script in `/tmp/g23-w/s/`, uscite in `/tmp/g23-w/out/`.

---

## M1 - MEDIO - Con costo 0 il taglio "all'ultimo ciclo possibile" può fare lotti in più: un chip che prima compilava ora si rifiuta, e `--batches` non rimedia
**Dove:** `batches.py:38-50` (`cut_long`); la descrizione di `cut` (`batches.py:53-55`, "among those the ones with fewer batches"); `PIANO-lotti-invii.md:38` ("a parità, meno lotti"); `LEGGIMI.md:114` ("più basso se sono le righe per verso").

**Perché:** prima, a parità di fine, si sceglieva il taglio con meno lotti in tutto. Ora si taglia il più tardi possibile, senza guardare le altre coppie. Se in quel ciclo anche le altre stanno mandando, si spezzano tutte: fino a una riga in più per coppia.

**Prova 1, solo i tagli** (costo 0, K 2, una coppia da 9.100 parole e una da 80):
```
prima  tagli [0, 5]  3 lotti
ora    tagli [4, 5]  4 lotti
```
**Prova 2, un chip intero** (`s/split.py`): 8 FPGA, toro 16x16, X 2.000, costo 0. La FPGA 0 manda 8.864 parole alla FPGA 1 e 1.248 a ognuna delle altre 6: 16.352 in tutto, sotto 16.384.
```
63b83e15, K 2:  COMPILED, periodo 3191, 1.024 righe, uguale all'interprete per 5 cicli
f4dad01c, K 2:  REFUSED 'more than 1,024 rows in one direction': [('out', 0, 1036)]
f4dad01c, K 3:  REFUSED, uguale, 1036
f4dad01c, K 7:  REFUSED, uguale, 1036
f4dad01c, K 1:  REFUSED 'a batch of more than 255 rows': [(0, 8864)]
f4dad01c, K 2, --row-cost 0.000000001:  REFUSED, 1032 righe
```
**Conseguenza:** il LEGGIMI consiglia `--batches 1` vicino al tetto. Qui K 1 cade sull'altro limite, quindi nessun K provato (1, 2, 3, 7) va bene.

**Perché non ALTO:** i documenti non promettono questo chip. Il LEGGIMI scrive il limite di "circa 16.000 in tutto" e che ogni lotto in più può costare una riga. Servono insieme più di 8.160 parole verso una sola FPGA, il totale quasi al tetto (con 6 coppie spezzate, circa dal 98,8 %) e costo 0. I chip misurati sono al 27 %. Senza `--exchange` avvisa e basta.

**Correzione proposta:** fra i tagli con lo stesso numero di gruppi, scegliere quello con meno righe. Con due gruppi basta una passata: il taglio più tardi lo dà la passata di oggi, il più presto la stessa fatta dalla fine; fra i due si contano le righe con le somme progressive. Oppure scrivere il caso nel LEGGIMI e correggere la descrizione di `cut`.

## B1 - BASSO - Nessuna prova guarda `cut_long` con più di 16 cicli di invio
**Dove:** `test_batches.py`, `cuts`. I casi nuovi con 20-40 cicli hanno sempre un costo maggiore di 0 (`cost or Fraction(47, 10)`), quindi non passano mai da `cut_long`. Con costo 0 si arriva a 10 cicli.

**Prova:** ho aggiunto a `cut_long` la riga `if len(words) > 16: return [max(words)]`. Restano verdi `cuts`, `programs`, `roads`, `disk`, `stopped`, `check`, `same`, `command` e `golden.py`. Ma il chip da 9.000 parole, che con il codice giusto compila (lotti da 8.152 e 848), si rifiuta: `'a batch of more than 255 rows': [(0, 9000)]`.

**Conseguenza:** oggi nessuna, il codice è giusto anche lì. È lo stesso rilievo basso del giro 3 (`37b`, punto 2), chiuso per il costo maggiore di 0 e rimasto aperto per la funzione nuova.
**Correzione proposta:** in una parte dei casi con molti cicli usare costo 0 e lotti al più di 2 righe.

---

## Rilievi del giro 3, uno per uno
| Rilievo | Stato | Prova |
| --- | --- | --- |
| Memoria (`37` M1) | chiuso | 12.000 cicli: 0,0 s e 34 MiB. Il chip da 12.000 parole (toro 8x4, 9.379 cicli di invio) compila con 2.670 MiB: prima delle 255 righe erano 2.671 |
| Tetto vero nel LEGGIMI (`37` B1) | chiuso | 16.384 = 512 righe da 32 parole; il controllo conta le righe senza testata |
| 1.024 righe per verso (`37b` 1) | motivo vero per quel chip | 2.336 parole a 7 FPGA: K 1 compila (periodo 2.717,06, 1.022 righe), K 2 si rifiuta (1.036). Il motivo non copre M1 |
| Tagli con tanti cicli (`37b` 2) | chiuso a metà | con costo maggiore di 0 il guasto è preso; con costo 0 resta B1 |
| Costo a 9 cifre (`37b` 3) | chiuso | il guasto "the cost of a row loses digits" è preso con tutti e due i gruppi di semi |

## Che cosa ho controllato e va bene
- **`cut_long` contro un conto mio di tutti i tagli** (`s/cutcmp.py`): 6.000 casi su 6.000 uguali. FPGA che ricevono da 1 a 12, K 1-7, parole senza destinazione, 956 casi con un ciclo solo. Se i lotti non bastano, esito uguale a prima in tutti i casi.
- **Confini:** 8.160 parole danno un lotto, 8.161 due (8.160 e 1). 16.320 con K 2 danno due lotti pieni. 16.321 con K 2 un lotto solo, che il controllo segnala; con K 3 tre lotti.
- **Un ciclo solo non supera mai 8.160 parole:** `Opzioni` accetta al più 2.048 core e un core emette al più una parola per ciclo.
- **Cambiamenti a macchina di `cut_long`:** 19 su 19 visti (11 da `cuts`, 8 da `golden`). A mano altri 5, tutti visti: solo il primo che riceve, somma di tutti, 8.160 già troppo, parole del ciclo di taglio perse, un gruppo in più di K.
- **Senza `--exchange`:** `golden.py` 753 su 753; contro la prima parte (5714919c) 563 su 563.
- **Guasti:** rifatti tutti, 89 su 89 presi due volte. `coverage_check.py rules`: tutto bene.
- **Prove:** `cuts` dà gli stessi numeri del log; `command` passa. Con semi nuovi (da 2.300.000) passano `cuts` 6.000, `programs` 300, `stopped` 20.
- **Numeri dei documenti:** 4.866 cambiamenti a macchina e 289 righe in `mutants.txt` contati dal codice. Giusti anche 89 guasti, 52 pezzi (41 e 11), 134 su 969, 68, 183, 75 casi, 13 giri (10-22) e il 27 % del tetto.
- **I rapporti `37` e `37b`** nel repo sono identici agli originali.

## Che cosa NON ho controllato
- La corsa intera di guasti e cambiamenti a macchina: gira su GitHub Actions.
- I cambiamenti a macchina di `cut` e degli altri file: contati, non rifatti.
- Rocket e lr10: non ricompilati.
- I 687 MB e 945 MB con costo maggiore di 0: numeri del revisore di prima, non rimisurati.
- Se un chip molto largo (2.048 core) può superare K lotti con meno parole di quelle scritte nel LEGGIMI: la prova (12.600 parole, toro 64x32) non è finita in 295 secondi. Non è un rilievo.

## Formato della skill
Pre-Landing Review: 2 rilievi (0 CRITICAL, 2 INFORMATIONAL; i voti sono quelli chiesti per questo giro).
**Cross-cutting, danni che non si annullano:** nessuno. Nessun segreto trovato nel diff.
**Gate edits:** `gstack-gate-diff 63b83e15` eseguito; nella parte che ho letto nessun punto segnato. Letti a mano i cambiamenti alle prove: `cuts` con costo 0 ora chiede meno gruppi e il taglio più tardo, non più meno lotti in tutto. Segue la frase nuova del piano, cambiata nello stesso commit: è la regola che M1 mette in dubbio. Il resto è più severo.
**Saltato:** preambolo, telemetria e registro; Codex e secondo modello; altri agenti; aggiornamento della base, PR e rete; correzioni (sola lettura). `/tmp/g23` non è cambiato; ci sono tre copie di lavoro in `/tmp/g23-w` (`clone`, `old`, `mut`).
