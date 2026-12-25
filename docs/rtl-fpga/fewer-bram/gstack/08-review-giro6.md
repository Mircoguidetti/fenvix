# Revisione gstack, giro 6

Skill `review` completa, fatta da un'altra istanza di Claude su 0cf899c4 (base d0fc1594). Rapporto accorciato senza cambiare i giudizi.

**PULITO: 0 critici, 0 alti, 1 medio, 1 basso.**

| | Rilievo | Prova | Che cosa si è fatto |
| --- | --- | --- | --- |
| M1 medio | per `small-cl` anche un terzo controllo diventa rosso, e la patch non lo copre: il comando `prova_design.py --taglia "4 3 32768 fff"` del suo `PASSAGGIO.md` vuole anche la forma. L'errore si legge male (`'Namespace' object has no attribute 'error'`), difetto che c'era già per `--design` | rc 1 senza la forma; con `"4 3 32768 fff 512 bram"` passa | scritto in `RISULTATI.md` con il comando nuovo. Il messaggio non è stato cambiato: il comando si ferma comunque |
| B1 basso | "8 su 8, ognuno visto da ogni prova che legge quel file": i casi di `fault_in_real_file.py` sono 11, e ogni caso ha le sue prove | elenco `CASES` | corretto, e lanciati gli altri 3 sui file veri |

**Rifatto e giusto:** la patch si applica (43 file); `fai_aws.py --controlla`; i controlli di `small-cl`, rossi prima della sua patch e verdi dopo, con 29 prove su 29; `masks`, `sources.py check`, `make_rtl.py --check`.

**Non rifatti:** le 17 prove brevi intere, `fault_in_real_file.py`, `space.py`. `specialists/` ha una sola passata, fatta dallo stesso revisore. Codex non è installato: c'è il revisore esterno ([08b](08b-revisore-esterno.md)).
