# 15c · Chiusura del passaggio a 5.5x (23/12/2026)

- **Numero:** 5.5x, deciso da Mirco (OBIETTIVO per il lancio, non misurato). I primi due giri sono stati fatti a 5x, il numero di quel momento.
- **Giri:** 4, ognuno con gstack `review` e un revisore esterno nuovo. Numeri giusti in tutti i giri.

| Giro | Rapporti | Critici | Alti | Medi | Bassi | Esito |
|---|---|---|---|---|---|---|
| 1 (5x) | `12`, `12b` | 0 | 0 | 1 | 2 | corretto e rifatto |
| 2 (5x) | `13`, `13b` | 0 | 0 | 1 | 4 | corretto e rifatto |
| 3 (5.5x) | `14`, `14b` | 0 | 0 | 1 | 4 | corretto e rifatto |
| 4 (5.5x) | `15`, `15b` | 0 | 0 | 0 | 4 | PULITO per tutti e due |

- **I 4 bassi del giro 4** riguardano solo il testo ingrandito. Corretti (`css/site.css`: puntini su `.cut>span`, `text-size-adjust` su titolo, numeri
  grandi e blocchi) e prove automatiche rifatte: 16 casi da 320 a 430 px, testo dal 100 al 200%, tutte le ore, zero tagli.
- **Conto rifatto in due modi:** 23 durate su 23 uguali.
- **Metodo cambiato** dopo il giro 1: una prova automatica che misura ogni blocco a 81 larghezze per 23 ore, al posto delle sole schermate.
- **Lasciato così:** "All checks have passed" va a capo solo con il testo dal 150% in su (era già così); a 320 px con il testo al 200% nome e tempo della CI si toccano.
- **Non verificato, perché qui non c'è modo:** Safari, Firefox e telefoni veri.
