# Rilettura breve di RISULTATI.md (commit f9d20bf2)

## Rilievi: 0 CRITICI, 0 ALTI, 1 MEDIO, 0 BASSI
**1. MEDIO: riga 6 della tabella, "56 chip, con e senza `--backdoor` (112 gusci): tutti i file uguali" è falsa.**
- `prova_same.py` prova ogni chip in un modo solo: `['--backdoor'] if j[0] % 2 else []`.
- `same_check.py` (in questa cartella): `chips()` dà 112 file diversi; l'ordine di `/tmp/finD/same.log` è proprio uno per file, uno sì e uno no. Risultato: 56 con `--backdoor`, 56 senza, nessun file nei due modi.
- I gusci confrontati sono 103, non 112: in 9 casi (`grep -c 'both stop'`) i due generatori si fermano con lo stesso messaggio.
- Frase giusta: "112 chip, 56 con `--backdoor` e 56 senza: 103 gusci con i file uguali (tranne le righe con comando e versioni), 9 fermati con lo stesso messaggio". Anche il commento in cima a `prova_same.py` ("Half of the chips also with") va corretto.
- Nessun guscio diverso trovato: è sbagliato quello che la pagina dice di aver coperto. I chip nel modo mancante: prova avviata, non finita nel tempo dato.

## Foglio 18: i 6 rilievi sono corretti
Fase spiegata nella pagina e nel messaggio (1), frase sul motore (2), limite 6 (3), riga 1 (4), 543 righe (5), 0,9 e 2,8 ms (6).

## Controllato e giusto
- **Fase**, chip `two.v`, confronto ogni 250 ps, 2.169 righe: `ca=6000`, `cb=9000@1500` uguale al chip; `ca=14000@4000`, `cb=6000` uguale. Senza fase, o con 1200 al posto di 1500, si ferma con un messaggio.
- **Limite 6**, banchi già costruiti rilanciati: attivo basso rifiutato a 43 ns e accettato a 48; attivo alto rifiutato in tutti e due; scrittura sul fronte ferma la simulazione.
- **Riga 1**: 37/11 e 24/24; 8 banchi su 8 uguali a prima, 24 in tutto: 16 corse di prima e 32 nuove per chip. **Riga 7**: `read_speed.py` rifatto, 2,8 e 0,9 ms; 8 su 8; `-D` 7 su 7.
- **Tabella delle revisioni**: uguale ai fogli 04-18. **Righe cambiate**: uguali a `git diff --numstat`.
- Limite 5, tetti e 127/245: non rifatti da me, visti nel foglio 18.

Nessun errore critico o alto; il medio va corretto e riletto.
PULITO
