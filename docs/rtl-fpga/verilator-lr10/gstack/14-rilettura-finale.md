# Rilettura finale delle ultime correzioni (24/12/2026)

**0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO.** Guardate solo le tre correzioni chieste, non il resto del kit.

1. **I tre casi nuovi di `test_choose.py`: giusti** secondo il piano (§3 punti 2-4, §2).
   - Due corse non bastano per vincere la scelta; profilo-tutto non parte da "articolo" o "guida-gcc"; parte da profilo-thread se è più veloce.
   - `python3 test_choose.py 50` passa.
   - Ho rimesso i tre errori del giro 6, uguali nelle copie dei due programmi: ora ogni caso ferma il suo.
2. **La frase del punto 9: vera.** Corse giuste a 12 e 9,6 kHz: i due programmi avvisano. Con in più una corsa sbagliata non avvisano; con una corsa fuori tempo avvisano ancora. La riga 6 della tabella dei giri è uguale a `13-revisore-esterno-giro6.md` (0 critici, 0 alti, 1 medio, 1 basso, PULITO).
3. **Le righe lr10 con 4 e 2 thread di `RISULTATI-KIT.md`: uguali al file.** Quattro corse su quattro finiscono al ciclo 451.524, con accessi e impronte di `bench.sh` e di `corsa-s8192.txt`. Tornano anche 423, 966, 387 e 1.519 s e 7,5 GB (7.181,6 MB di Verilator, contati come MiB).

PULITO
