# Giro 3: rilettura delle correzioni del giro 2 (diff 7b43e49f..ab600a94, 19/12/2026)

## gstack `review` (full review, tutti gli specialisti)

Esito: **PULITO**, 0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO.

- **BASSO** file vuoto `registri/risultati/.log`, nato da una riga vuota data a `corri.sh`.
- Verificati: `costo.py` rifatto = `costo.txt`; `costo.sh` = `costo.py` con n 177 e 256; conti a mano degli incroci
  e dei tetti; larghezze 25 e 28 bit contro `corsia.v` e `isa.csv`; tabelle §1 e §5; piano B sul Rocket a 6 core corto
  (1.924, verifica vuota, stesse opzioni); "dallo 0,5% al 12%"; frase sul `rd` dei `SEND`; commenti; i 9 guasti si
  applicano ancora; nessun segreto.

## Revisore esterno (istanza nuova, solo file e domanda)

Esito: **PULITO**, 0 CRITICI, 0 ALTI, 1 MEDIO, 0 BASSI.

- **MEDIO** il guasto "`SEND` un ciclo dopo" ritardava `sv` e `sdst` ma non `sd`: usciva anche il valore sbagliato,
  quindi non era "di soli tempi" come scritto (prova: attesa ('S', 141, 2705, 1), vista ('S', 142, 2705, 17296)). Un
  guasto di soli tempi vero (anche `sd` ritardato) viene trovato lo stesso.
- Verificati: costo rifatto con tutti e due i programmi, numeri del §1, §3, §4, §5, larghezze, commenti.

## Correzioni (vanno al giro 4)

- MEDIO: nelle due voci del guasto si ritarda anche `sd`; ora il guasto dà valore giusto e ciclo + 1 (attesa ('S',
  141, 2705, 1), vista ('S', 142, 2705, 1)) e viene trovato (16 posti su 16, Lf 2 e Lf 4); `prove-verilator.txt`
  rifatto.
- BASSO: tolto il file vuoto `risultati/.log`.
