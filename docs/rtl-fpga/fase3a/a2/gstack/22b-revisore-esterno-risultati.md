# Revisore esterno 22b — rumori d'ordine nel "controllo in più" di RISULTATI-A2.md

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** i 4 rumori d'ordine nella parentesi di `docs/rtl-fpga/fase3a/a2/RISULTATI-A2.md` (righe 103-104,
  commit 702b2a08): "A2 +15,7 % a k 80 e +13,3 % a k 96, oggi +3,5 % a k 80 e +14,7 % a k 96". Rifatti come
  massimo/minimo − 1 dei VCPL dei 3 ordini a0, a1, a2 della divisione (a), letti da
  `lab/rtl-fpga/fase3a/risultati/a2-ingresso-verdetto.txt`, con due programmi miei indipendenti (Python con
  `Decimal` e arrotondamento a metà in su; awk). Controllati anche, nella stessa frase alla riga 101, gli intervalli
  "4.980-5.763 a k 80, 4.450-5.040 a k 96" e il "13-16 %".
- **NON verificato:** il resto del memo (tabella delle 6 coppie, "regge in 4 casi su s2 / 1 su 4 su s3", la
  simulazione 12,57 %/5,48 %, i rumori di margine 0,098/0,018/0,096/0,088), né come è stato prodotto il file di
  ingresso dai log di compilazione (`a2/righe.py`). Non ho letto i file in `gstack/` con numero 20 o più.

## Prova

Programma in `mktemp -d` (/tmp/rev22b.JMXa/rumore.py), `python3 -I rumore.py lab/rtl-fpga/fase3a/risultati/a2-ingresso-verdetto.txt`:

```
('A2', '80')   a0 5266, a1 4980, a2 5763  max 5763 min 4980 rap=1.157229 pct= 15.7
('A2', '96')   a0 4605, a1 5040, a2 4450  max 5040 min 4450 rap=1.132584 pct= 13.3
('oggi', '80') a0 6084, a1 6294, a2 6123  max 6294 min 6084 rap=1.034517 pct= 3.5
('oggi', '96') a0 5135, a1 5846, a2 5888  max 5888 min 5135 rap=1.146641 pct= 14.7
```

Secondo modo (awk sulle stesse righe con divisione `a`): A2 80 15,7229 %; A2 96 13,2584 %; oggi 80 3,4517 %;
oggi 96 14,6641 %. Nessun valore è vicino a un confine di arrotondamento (la seconda cifra decimale è lontana da 5),
quindi l'arrotondamento a una cifra non è ambiguo.

## Punti

**Confermati**
1. A2 k 80: +15,7 % (5763/4980). Giusto.
2. A2 k 96: +13,3 % (5040/4450). Giusto.
3. oggi k 80: +3,5 % (6294/6084). Giusto.
4. oggi k 96: +14,7 % (5888/5135). Giusto.
5. Riga 101: intervalli 4.980-5.763 (k 80) e 4.450-5.040 (k 96) e "13-16 %" coerenti con i punti 1-2.

**Corretti:** nessuno.

**Aperti:** nessuno sulla domanda posta.

Rilievi per voto: CRITICO 0, ALTO 0, MEDIO 0, BASSO 0.

## Esito

**PULITO.**
