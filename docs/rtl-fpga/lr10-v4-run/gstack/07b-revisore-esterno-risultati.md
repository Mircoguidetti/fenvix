**Esito: NON pulito. 0 critici, 1 alto, 1 medio, 1 basso.**

# Revisore esterno sui risultati, giro 3 (27/12/2026, commit `6e4856be`)

**Il risultato principale è vero e provato dai log.** L'alto è nel §6: dice chiusa una revisione che non è stata fatta. Non tocca la prova di lr10. La riga "Risultati, 3 | in corso" non è contata. I rapporti vecchi li ho letti dopo essermi fatto la mia idea; `07-review-risultati.md`, di questo stesso giro, non l'ho letto.

## ALTO
**A1. §6, riga "Revisioni gstack ed esterno puliti": "Fatto per `../multi-fpga/`". È falso: sul codice di `multi-fpga` la `review` di gstack non risulta fatta.**
- **Che cosa chiede il punto** (`../../compilatore-v4/PASSAGGIO.md` §5): "Ogni giro: gstack `review` completa (`--all-specialists`) più un revisore esterno nuovo [...] Finisce quando sono puliti tutti e due".
- **Che cosa c'è:** `ls docs/rtl-fpga/multi-fpga/gstack` dà 11 rapporti. Di gstack sono 3: `01` e `03` (`plan-eng-review`, sul piano e sulla prova di lr10) e `05` (`plan-ceo-review`, sulla corsia). Gli altri 8 sono del revisore esterno. Nessuna `review`. La stessa lista è su `origin/claude/agenti`.
- **Lo dice anche quel foglio:** in `../../multi-fpga/PIANO.md` §7 la colonna gstack è vuota nei giri 2, 4 e 5 del codice; nel giro 1 c'è solo "dopo lr10 senza corsia"; nel giro 3 c'è `gstack/03`, che è un piano. `../../multi-fpga/RISULTATI.md` §4 parla solo di revisori esterni.
- **Cercato anche altrove:** nei rapporti degli altri lavori che nominano `multi-fpga` non c'è una `review` del suo codice.
- **Perché alto:** è il compilatore che ha fatto i due programmi di qui. Per `CLAUDE.md` "il revisore esterno da solo non sostituisce la skill gstack". Il foglio conclude "restano due cose": sono tre, e chi legge chiuderebbe il punto senza la revisione obbligatoria.
- **Correzione:** "**In parte:** revisore esterno sì, la `review` di gstack sul codice non risulta", e "restano tre cose".

## MEDIO
**M1. §4, "Quel modello è cambiato sul ramo comune mentre queste prove giravano": è cambiato anche il programma host con il suo caricatore, cioè quello che il §4 prova. E le prove della tabella erano già finite.**
- **Che cosa è cambiato:** `git diff --stat 1155e951 HEAD` su `host-v4` e `runtime-host` (`src`, `include`, `machines`): 15 file, 536 righe aggiunte. Il modello ne ha 46 cambiate; `check.c` 191, `flight.c` 118, `program.c` 103, `image.c` 48.
- **Quando:** commit `1bcffa8f` e `38cc149f`, 26/12 alle 20:35 e 20:43 UTC. La prova di lr10 finisce alle 10:03 (`words-1-first-none.txt`); il log del 6 core è salvato alle 14:11 (commit `1c61a225`).
- **Effetto:** il foglio dice che la tabella è "con la versione di prima", ma non che è di prima anche il programma host. lr10 con quello di oggi non risulta provato nel foglio.
- **L'ho provato io**, stesso programma (`aeac6b71…`), codice di oggi: `EQUAL: outputs at every one of 1000 cycles, then 172243 registers and 9773 memories by name`. Quindi nessun errore trovato: è la frase da correggere.
- **Correzione:** "Dopo queste prove sono cambiati il modello, il caricatore e il programma host".

## BASSO
**B1. §6, riga 1: "Python: 1-8 FPGA" e poi "Sul circuito e sul modello C++ [...] 5 e 7 no". Anche in Python 5 e 7 non sono provati.**
- `lab/rtl-fpga/multi-fpga/tests.py:171`: `r.choice([1, 2, 2, 3, 4, 4, 6, 8])`. Le altre prove di quel file usano da 2 a 4 FPGA.
- Rifatta la scelta per 4.000 semi: 1, 2, 3, 4, 6 e 8 FPGA; 5 e 7 mai.
- **Correzione:** "5 e 7 non sono provati da nessuna parte".

## Ricalcolato e giusto
| Che cosa | Esito |
| --- | --- |
| §1 | 491.400 cicli uguali, stessa impronta di `expected.txt`, memoria uguale, fine a 491.634; 6.417 e 5.269 secondi (77 e 93 cicli al secondo); `compare_logs.py`: 51 righe uguali, uguali anche le finestre |
| §2 | 83.331 e 83.479 cicli, 13.715 registri, 780 memorie; 1.824 + 176 = 2.000 programmi. Rifatti 40 chip nuovi (semi 9000-9039): 66 programmi, 0 sbagliati |
| §3 | 0 pause al limite, almeno una con un ciclo in più, valori sempre uguali; 68.395 − 68.360 = 35; 15.005 e 19.741 registri, 546 e 670 memorie |
| §4 | 3 serie sul 6 core, 12.000 cicli di lr10, 12.000 cicli del 6 core con il codice di oggi: come nei log |
| §5 | istruzioni: 10 + 15 = 25 viste, 3 + 9 = 12 dai soli bus, 15 + 10 = 25 senza effetto; bit: 10 su 10, 3 dai bus; lr10: 3 su 3 nei due programmi |
| §6, il resto | 753 casi, 87 guasti, 200 e 171 programmi, lr10 con la corsia nel programma host: come nelle fonti. `PASSAGGIO.md` e `CONSEGNA.md` non aggiornati: vero. In `multi-fpga/` nessuna prova con cambiamenti a macchina: vero |
| §7 | i conti dei giri chiusi sono quelli scritti nei rapporti |
| Limiti dichiarati | 19 segnali su 40, 19.403 registri dopo il ciclo 80.000, primo 12% della corsa, 2.240 cicli visti sul circuito, 2.142 per lo scambio lento: giusti |

**Non rifatto:** le corse intere, le finestre con i ritardi, i guasti, `golden.py`. Per quelli valgono i log.
