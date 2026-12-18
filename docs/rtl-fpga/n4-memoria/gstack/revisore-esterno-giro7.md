# Revisore esterno, giro 7 (rilettura del commit 3adc5f6)

Revisore: istanza di Claude nuova, con solo i file e la domanda. Non ho letto il contenuto dei file in
`docs/rtl-fpga/n4-memoria/gstack/` (solo nomi e orari). Uscite di lavoro in `/tmp/rev7e/`.

## Domanda
La correzione di `git diff 01cea1e 3adc5f6 -- docs/rtl-fpga/n4-memoria/N4-MEMORIA.md` è giusta?

## Controlli fatti

1. **"80 → 50-61 (da -23% a -37%)" contro `lab/rtl-fpga/n4-memoria/risultati/o8-o5-conti.txt`.**
   Il file dice (righe 83 e 91, ripetute a 188/196 e 293/301):
   - `O5, s 0.2391, G 32: ... URAM di programma 80 -> 61 (risparmio 19, 23.2%)`
   - `O5, s 0.3851, G 32: ... URAM di programma 80 -> 50 (risparmio 30, 37.3%)`
   Rifatto con la formula URAM di programma = 80 × ((1 − s) + s / 32) (`python3`, uscita in `/tmp/rev7e/conto.txt`):
   - s 0,2391 → 61,47 URAM, -23,16%
   - s 0,3851 → 50,15 URAM, -37,31%
   Torna: 50-61 URAM, da -23% a -37%. Il primo estremo (-23%) va con 61 e il secondo (-37%) con 50: l'ordine dei
   numeri non è lo stesso nelle due parti, ma è un intervallo (s da 23,9% a 38,5%) e non è sbagliato.

2. **Restano intervalli scritti "x% / y%" che non sono prudente / tetto?**
   `grep -nE '%\s*/\s*'` e `grep -nE '[0-9]+ / [0-9]+%'` sul documento. Restano solo:
   - riga 177: `420 / 504 (+58% / +57%)`. È prudente / tetto: 420/266 − 1 = +57,9% e 504/320 − 1 = +57,5%
     (266 / 320 è la riga "Oggi" della stessa tabella). Giusto.
   - righe 331 e 332 (tabella dei giri): citano tra virgolette le scritte vecchie ("+23% / +31%", "(-23% / -37%)")
     come rilievi dei giri 5 e 6. Sono citazioni, non intervalli del documento.
   Nessun altro caso.

3. **Orari delle righe 5 e 6 della tabella dei giri (§6).**
   `git log --format='%h %ad' --date=iso`:
   - 2f360b7 11:18:05 (correzioni del giro 4, inizio del giro 5)
   - 01cea1e 11:23:43 (correzioni del giro 5)
   - 3adc5f6 11:27:34 (correzioni del giro 6)
   Ora di modifica dei file (UTC): `05-review-giro5.md` 11:22:48, `revisore-esterno-giro5.md` 11:23:01,
   `revisore-esterno-giro6.md` 11:25:10, `06-review-giro6.md` 11:27:00.
   - Riga 5 "revisione 11:18-11:23, correzioni fino alle 11:24": torna (11:18:05; 11:23:01; 11:23:43).
   - Riga 6 "11:24-11:27": torna (dopo il commit delle 11:23:43; ultimo rapporto alle 11:27:00).
   Nota senza voto: le righe 2, 3 e 4 scrivono l'ora del commit troncata al minuto (10:59:34 → 10:59,
   11:09:29 → 11:09, 11:18:05 → 11:18), la riga 5 la arrotonda (11:23:43 → 11:24). Entrambe le scritte sono
   dentro il minuto giusto; non è un errore.

4. **Resto del diff.** La riga 5 non rimanda più a una riga che non c'era; la riga 6 è aggiunta e descrive
   i 2 bassi del gstack e 1 del revisore del giro 6 come correzioni fatte. Le correzioni dette fatte sono nel diff.

## Rilievi
Nessun rilievo provato.
- CRITICO: 0
- ALTO: 0
- MEDIO: 0
- BASSO: 0

## Esito
**PULITO** (zero CRITICO e zero ALTO provati; anche zero MEDIO e zero BASSO).
