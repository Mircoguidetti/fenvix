# A2, risultati: correzioni dopo il giro 6 (22/12/2026)

Giro 6 sui risultati: **NON PULITO** per tutti e due, per lo stesso errore ALTO, mio, in un programma di prova
(non nei dati né nel verdetto). `19c-review-risultati.md` (gstack `review`, full, `--all-specialists`, specialisti
in linea) 1 ALTO e 1 BASSO; `19b-revisore-esterno-risultati.md` (revisore esterno) 1 ALTO. Tutti e due confermano
che il verdetto "A2 tiene" e tutti i numeri del documento non cambiano.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (eseguito):** `a2/mutanti_controllo.sh` corretto: copia con la forma del repo e con
  `fase2/numeri/dati.txt`, prova di base sulla copia non cambiata prima dei mutanti (si ferma se non passa), e ogni
  mutante deve cambiare il file. Prima della correzione dei casi dava 15 su 18 (gli stessi numeri dei due revisori);
  con i 3 casi nuovi di parità esatta in `a2/prova_controllo.sh` dà **18 su 18**
  (`lab/rtl-fpga/fase3a/risultati/a2-mutanti-controllo.txt`). Il conto del rumore su s2 e s3 (sotto) è rifatto dai
  file di `risultati/a2-ingresso-verdetto.txt` e `risultati/a2-misura-extra/`.
- **Cosa è successo, detto com'è:** dal giro 2 `prova_controllo.sh` chiama anche `verdetto.py`, che legge
  `fase2/numeri/dati.txt`. Le copie che usavo per i miei mutanti non avevano quel file, quindi la prova falliva
  sempre e ogni mutante sembrava preso. Per questo i conti dei mutanti scritti da me in `16-`, `17-`, `18-` e
  `19-correzioni-*.md` ("9 su 9", "5 su 5", "14", "18 su 18") **non valgono**. I mutanti fatti dai revisori dei giri
  3-5 sulle loro copie (con i loro numeri, scritti nei loro rapporti) restano validi. Ora la prova di base sulla
  copia non cambiata impedisce che succeda di nuovo.

## Rilievi e correzioni

| Rilievo | Voto | Correzione |
| --- | --- | --- |
| 19b, 19c ALTO 1: `mutanti_controllo.sh` non può dire che un mutante sfugge (manca `dati.txt` nella copia) | ALTO | copia con la forma del repo e `dati.txt`; prova di base sulla copia non cambiata; mutante che non cambia il file → non applicato; uscita rifatta |
| 19b, 19c: con la copia giusta sfuggono `>=`, `<=`, "a0 tolto dal minimo pesante" (solo a parità esatta) | — | 3 casi di parità esatta in `prova_controllo.sh` (`pari_a0` → piano B, `tocca` → piano B, `toccaleggero` → tiene), confrontati anche con `verdetto.py`: 18 su 18 |
| 19c BASSO 1: su s3 "il guadagno di margine sì" regge solo contando il rumore di A2 | BASSO | con il rumore d'ordine di tutti e due (A2 al peggiore, oggi al migliore): su s2 regge 4 su 4, su s3 1 su 4; scritto "su s3 probabile ma non provato" |

## Giro 7 (22/12/2026): PULITO per tutti e due

`20c-review-risultati.md` (gstack `review` full, `--all-specialists`; il revisore non aveva lo strumento per lanciare
i 10 specialisti e ne ha applicato le liste da solo, scritto nel registro come `completed: false`; il revisore esterno
della skill manca, Codex non installato): 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO. `20b-revisore-esterno-risultati.md`
(revisore esterno nuovo): 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO. Tutti e due rifanno 18 su 18 sulla copia giusta,
la copia non cambiata che passa e un mutante che non cambia niente come `NON APPLICATO`.

| Rilievo | Voto | Correzione |
| --- | --- | --- |
| 20c BASSO 1: commento di `toccaleggero` dice "A2 pesante 1,32", vero 1,3479 | BASSO | scritto 1,35 |
| 20b BASSO 1: la parentesi dava il rumore massimo (+16 %, +15 %) ma il conto usa il rumore di ogni k | BASSO | scritti i rumori per k: A2 +15,7 % / +13,3 %, oggi +3,4 % / +14,7 % |

Aperti segnalati da 20b, non rilievi: l'awk si ferma su una riga vuota e su t_x sopra 35.000 ns, `verdetto.py` no
(sull'ingresso vero non cambia niente: è il controllo più severo, voluto); nessun caso prova "a parità vince (a)"
nell'awk (lo prova `a2/prova_verdetto.sh` su `verdetto.py`, che fa fede).

## Giro 8 (22/12/2026): PULITO per tutti e due

`21c-review-risultati.md` (gstack `review` full, `--all-specialists`, specialisti applicati dal revisore, `completed:
false`; revisore esterno della skill assente) e `21b-revisore-esterno-risultati.md` (revisore esterno nuovo): 0
CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO ciascuno, lo stesso: "oggi +3,4 % a k 80" era troncato, 6294/6084 = +3,45 % →
scritto **+3,5 %**. Nessun esito cambia (s3 k 80 pesante regge con 3,4 o 3,5).

## Giro 9 (22/12/2026): PULITO, nessun rilievo

`22c-review-risultati.md` (gstack `review` full, `--all-specialists`, specialisti applicati dal revisore; revisore
esterno della skill assente) e `22b-revisore-esterno-risultati.md` (revisore esterno nuovo): 0 rilievi in ogni
classe. I 4 rumori d'ordine rifatti: +15,7 %, +13,3 %, +3,5 %, +14,7 %, tutti arrotondati allo stesso modo.

Riepilogo dei giri sui risultati: giri 1-5 puliti; giro 6 NON PULITO (1 ALTO, 1 BASSO); giro 7 pulito (2 BASSI);
giro 8 pulito (1 BASSO); giro 9 pulito, zero rilievi. Lavoro finito.
