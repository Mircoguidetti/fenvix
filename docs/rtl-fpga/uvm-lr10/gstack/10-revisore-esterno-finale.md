# Codice e risultati, giro 6: revisore esterno nuovo (commit b61668b9c)
Ha ricevuto solo i file, l'incarico e le domande. Riassunto fedele. **Esito: PULITO.** 0 critici, 0 alti, 2 medi, 2 bassi.
1. **MEDIO.** "Una scrittura cambia una parola" vuol dire almeno un bit, ma il programma scrive a pezzi di 16 bit: 2 istruzioni su 2.962 si potevano togliere senza che la prova se ne accorgesse. Corretto: deve cambiare ogni pezzo. Il suo programma guasto adesso si vede.
2. **MEDIO.** Il foglio non diceva quanto la prova è debole fuori dalle memorie. Rompendo un'istruzione di calcolo alla volta, circa metà delle rotture non si vede nei 39 stati (tante sono innocue); 21 su 205 si vedono solo con altri 158 stati. Scritto nel foglio. Non aggiunti altri stati: su lr10 costano circa 7 secondi l'uno per ogni programma.
3. **BASSO.** Con `--keep` a mano si poteva usare la corsa di un altro chip. Corretto: il file dice di quale chip è.
4. **BASSO.** Il limite prudente dello scambio era scritto in modo impreciso, e a 2.700 con la corsia il margine è di 5 cicli. Corretto.
- **Verificato:** ha rifatto il conto del 4x con un programma suo, dai dati grezzi: tutte le 8 righe uguali.
