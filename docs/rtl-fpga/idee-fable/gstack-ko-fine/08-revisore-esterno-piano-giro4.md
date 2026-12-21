# Revisore esterno del piano `PIANO-KO-FINE.md`, giro 4 (21/12/2026)

Domanda: il piano (158 righe, dopo le correzioni dei giri 1-3) è corretto e completo per misurare in modo onesto ed
equo se il knock-out più fine porta il guadagno da 1,095 a 1,15 con 266 core?

Cosa ho fatto: ho letto il piano, `RISULTATI-RISVEGLIO.md`, il rapporto `06-...` del giro 3, `knockout.py`,
`due_rocket.py`, `base_stesso_compilatore.py`, `risveglio.py` (ROM, `corsa`, `seguito`). Ho letto
`risultati/risveglio.json`, `risveglio-base.json`, `risveglio-corsa.txt` e `test3-knockout.json` con piccoli script.
Ho guardato con `git` i cambi di compilatore e convertitore dopo il commit `559e3dca`. Ho fatto una prova piccola
fuori dal repo (`/tmp/rev4/const_fuori.py`). Nessuna misura sul chip: i `.fnx` non ci sono. Nessun file del repo
modificato, tranne questo rapporto.

Ricontrollati e giusti: soglia (`risveglio-base.json` `soglia_1_15`: S' M1 k = 11, 41.323 istruzioni, obiettivo
39.360, tetto 3.245, S' contro intero 1,0954 con C = 266); 5 istanze di W svegliate da un solo carico e 11 da almeno
2 (script su `risveglio.json`); C8 sveglia 7 istanze di W su 16; `risveglio-base.json` è stato fatto con il
compilatore del commit `559e3dca` (stesso compilatore di `ea5d8d5c`: `git diff --stat ea5d8d5c 559e3dca --
lab/rtl-fpga/fase2/compilatore` è vuoto), quindi il piano B con `559e3dca` è giusto. Il compilatore di oggi ha
`sposta=True` di serie anche con F = 1 (`compila_fpga.py`, diff da `559e3dca`): la prova (b) del passo 1
probabilmente non torna e serve davvero la copia a parte; il piano lo prevede.

## Rilievi

### 1. MEDIO: con la regola scritta, B1 non può quasi mai uscire VIVA, perché mette costanti anche nelle 5 istanze svegliate da un solo carico

Il piano stesso dice (r. 101-104) che F-provato probabilmente non arriva a 1,15 e che la strada vera è B1. B1 mette
costanti "su **tutto il chip fuori da S'**" (r. 124-127). Quindi le mette anche nelle 5 istanze di W svegliate da un
solo carico, che F-provato invece lascia intere apposta (r. 83-84). B1 vale VIVA "solo con zero rotture nelle
istanze dove mette costanti" (r. 126).

Dati (`risveglio.json`, carichi che svegliano ogni istanza di W):

| istanza | svegliata da | cicli svegli |
|---|---|---|
| `wrapped_error_device` | solo C5 | 1 |
| `intsource` | solo C2 | 12.659 |
| `TLBroadcastTracker_1` | solo C7 | 203.038 |
| `fpmu` | solo C1 | 12.435 |
| `ptw` | solo C3 | 12.629 |

Una porta "sveglia" è un valore nato dentro l'istanza che, in quel carico, diventa diverso dalla costante di A
(`risveglio.py` r. 100-130). Negli altri 10 carichi quella porta resta ferma sul valore di A. Quindi, nel
lascia-uno-fuori senza C3, la porta di `ptw` si impara come costante e C3 la rompe. Lo stesso vale per C1, C2, C5 e
C7. Ci sono quindi rotture sicure in tutte e 5 le istanze. B1 esce VIVA solo se non mette nemmeno una costante in
nessuna di queste 5 istanze. Questo vorrebbe dire che ogni loro valore cambia nel suo unico carico, cosa
improbabile (`wrapped_error_device` è sveglia per 1 solo ciclo). Oggi non si può controllare sui `.fnx`, perché
non ci sono: va guardato al passo 2, sulle tracce.

Conseguenza: B1, come è scritto, è un tetto quasi per costruzione, come F-tutto. Manca la versione provata di B1
(per esempio B1 senza le 5 istanze, o senza le istanze con rotture nel lascia-uno-fuori). Senza questa versione
la corsa non può dire se la strada realistica arriva a 1,15 in modo robusto. Servirebbe un altro giro. Il
risultato non sarebbe disonesto (la regola è prudente), ma alla domanda il piano non risponde.

Correzione possibile: in B1 trattare le istanze come in F-provato. Si compilano B1-provato (costanti solo nelle
istanze senza rotture nel lascia-uno-fuori, o almeno senza le 5) e B1-tutto (tetto). Il verdetto si decide su
B1-provato.

### 2. BASSO: il controllo nel codice del passo 3 si ferma con errore su una `const` nata fuori da S' e W

Il piano, r. 61-63: "ogni operazione viva nell'intero con la stessa pulizia e nata fuori da S' e W deve essere viva
anche nella variante, se no errore". Però le costanti sono escluse dagli ingressi (r. 57, come `ingressi_di` r. 191,
"una costante non si spedisce"). Prendiamo una `const` nata nel padre, per esempio quella che lega una porta, letta
solo dalla logica tolta. Questa `const` muore nella variante e il controllo dà errore, anche se tutto è giusto.

Prova (`/tmp/rev4/const_fuori.py`, con `knockout.py` così com'è e la regola del piano): una `const` 5 nell'istanza
`x`, letta solo da un `add` di W messo a costante. Uscita:

```
logica tolta [3] ingressi [2]
operazioni vive nell'intero, nate fuori da S' e W, morte nella variante: [1] ['const']
confronta (None, '')
```

La variante è giusta (`confronta` None), ma il controllo scritto la fermerebbe. Il codice di `ingressi_di` r. 191
mostra che nel Rocket ci sono `const` nate fuori da S e lette dentro S. Se qualcuna è letta *solo* dalla logica tolta oggi non
si può controllare, perché i `.fnx` non ci sono. L'effetto è una corsa fermata, non un numero sbagliato. Correzione: nel controllo escludere le
`const`, come già si fa nel conto delle operazioni (r. 87).

### 3. BASSO: la stima del tempo di confronti e compilazioni è circa la metà del vero, e i numeri di compilazioni non tornano fra loro

- Il passo 5 (r. 71) dice "circa 390 compilazioni" (8 × 49 = 392). La stima (r. 115) dice "circa 300". Nessuna
  delle due conta B1 (almeno 2 varianti in più, circa 98 compilazioni, più 22 confronti).
- Confronti: in `risveglio-corsa.txt` la parte di S' (11 `confronta` in fila più 16 compilazioni M1 da circa
  5 s) dura `fine 1364 s`. Quindi sono circa 100-110 s per confronto. Il passo 4 ne chiede 8 × 11 = 88:
  circa 9.000-9.700 s, cioè circa 38-40 min con 4 processi.
- Compilazioni: in `risveglio-base.json` una variante costa circa 300-320 s (M1 102-114 s, M2 187-204 s). 8 varianti
  in 4 processi fanno circa 10-11 min.
- Totale circa 50 min, più B1, contro i 25 min della riga 115. Il totale passa da 4-4,5 h a circa 5 h (STIMATO).
  Non cambia la misura.

### 4. BASSO: la regola di decisione si può leggere in due modi

R. 93-94: "il verdetto si decide con F-provato **contro S'** ... ≥ 1,15 VIVA". Letta alla lettera vuol dire
velocità(F-provato) / velocità(S') ≥ 1,15. Questo è impossibile: il tetto è S/S' = 1,191/1,095 ≈ 1,09. Le
r. 73-74 dicono invece che 1,15 è il guadagno contro l'intero, con S' come base di confronto. Una regola scritta
prima della misura deve avere una lettura sola. Correzione: scrivere "guadagno di F-provato contro l'intero (stessa
pulizia) ≥ 1,15, e accanto il guadagno di S' con la stessa regola e la stessa pulizia".

## Controllati e senza errori

- Le correzioni del giro 3: la logica tolta è solo quella nata dentro S' e W, con il controllo nel codice; il
  verdetto è contro S' con la stessa regola; il lascia-uno-fuori si fa istanza per istanza; ci sono 8 varianti
  nei passi 4-5; l'attesa è scritta prima; le `const` sono escluse da tutti e due i conti; la riga doppia è tolta.
- Registri di W messi a costante: `knockout` li salta come radici (r. 206 e 211) e `confronta` non li cerca in g
  (r. 274). Una costante presa sulla traccia da K_S fino a N vale in tutto il tratto confrontato.
- F2 si applica uguale all'intero e a ogni variante. Ogni variante si confronta con l'intero che ha la stessa
  pulizia. `velocita` prende il k migliore fra M1 e M2 per ognuna.

## Esito

**PULITO**: 0 CRITICO, 0 ALTO. Restano 1 MEDIO (rilievo 1, B1 quasi certamente solo tetto) e 3 BASSI (rilievi
2-4). Il rilievo 1 conviene correggerlo prima della corsa. Il piano oggi può misurare in modo onesto F-provato,
F-tutto e B1-tutto, ma non la versione provata della strada che il piano stesso ritiene necessaria per 1,15.
