# Dividere il chip fra le 8 FPGA contando il lavoro urgente: risultati (23/12/2026)

**Risposta: il periodo scende, ma poco: con la regola scritta prima di misurare l'esito è "NON VALE".** La divisione nuova da sola toglie in media il 4 % (lento 4,3 %, veloce 3,7 %), contro una stima da verificare del 9 % (a0 lento) e
del 5-12 % (veloce). La soglia era 3 % in tutte e tre le compilazioni, con il seme scelto FPGA per FPGA: lì fa −3,5 / −0,8 / −2,4 %. Resta nei limiti del core v4.
**Contro i numeri di ieri,** divisione nuova più 3 tentativi della divisione fra i core: lento da 4.679-4.696 a **4.437-4.441** cicli (circa −5 %; 4.418-4.440 alzando X in a0, §4), veloce da 4.163-4.643 a **3.949-3.994** (−5 / −15 / −8 %).
**Chi rende:** col lento rende di più la divisione nuova (−4,7 % in media con un seme solo, contro −1,9 % dei soli tentativi). Col veloce sono quasi pari (−6 e −7 %), e i tentativi non costano quasi niente.

## Cosa ha verificato / cosa NON ha verificato
**Verificato (MISURATO, questa macchina, 0 €):**
- 11 compilazioni complete del Rocket a 64 core, divise fra le 8 FPGA in 5 modi (oggi, nuova, tre cieche), ognuna con 3 semi e coi due trasporti: 88 calendari;
- tutti gli 88 calendari riletti dal controllo scritto a parte: 0 errori nei tempi. **I 24 della divisione nuova stanno tutti nei limiti del core v4**; dei 64 di confronto 2 non ci stanno (oggi, a2, seme 2: 331 registri di rete su 256). I 24 nuovi sono anche provati sull'RTL del core v4 (Verilator) con tutte le parole. In 23 su 24 l'RTL fa gli stessi cicli del calendario; in uno ne fa
  4.441 invece di 4.360, e qui **vale il numero dell'RTL**;
- il circuito è lo stesso: 77.018 fra registri e memorie, ognuno una volta sola, in tutte e tre le compilazioni (`risultati/prove.txt`). La compilazione corta, con la divisione di oggi, dà programmi identici a quelli di `quota-scambio` (a1, 8 FPGA su 8);
- la tabella rifatta in un secondo modo (`conto.awk`): uguale.

**Non verificato:**
- il trasporto vero fra 8 FPGA: 890 e 1.878 cicli sono STIMATI. Serve la quota AWS;
- lo scambio usato nei calendari nuovi (X = 2.717 e 1.746) è una proporzione sulle parole, STIMATA: per questo decide l'RTL. Sull'RTL ci sono tutti i calendari nuovi e, delle divisioni di confronto, 13, fra cui tutti i migliori di oggi (tutti uguali al calendario);
- altri chip: qui la parte comune è una sola e molto grande;
- tutto quello che `quota-scambio/RISULTATI.md` dice di non aver verificato (valori calcolati, host e fermata, clock) vale anche qui.

## 1. I numeri
Cicli per ogni ciclo del chip simulato: meno è meglio. "Cieca" = divisione rifatta senza guardare il lavoro urgente. Tutto in `risultati/confronto.txt`.

**Tre semi da soli** (seme 1 / 2 / 3; * = non sta nei limiti del core v4, conta solo per la media):

| Trasporto | Divisione | a0 | a1 | a2 | Media dei 9 | Nuova contro questa |
| --- | --- | --- | --- | --- | --- | --- |
| lento | oggi | 4.690 / 4.770 / 4.716 | 4.696 / 4.473 / 4.794 | 4.679 / 4.651* / 4.682 | 4.683 | −4,3 % |
| lento | cieca (seme 2) | 4.716 / 4.685 / 4.664 | 4.668 / 4.706 / 4.610 | 4.679 / 4.595 / 4.521 | 4.649 | −3,6 % |
| lento | **nuova** | 4.463 / 4.441 / 4.445 | 4.437 / 4.445 / 4.595 | 4.507 / 4.440 / 4.575 | **4.483** | |
| veloce | oggi | 4.163 / 4.277 / 4.188 | 4.643 / 4.097 / 4.226 | 4.327 / 4.036* / 4.101 | 4.229 | −3,7 % |
| veloce | cieca (seme 2) | 4.124 / 4.097 / 3.989 | 4.248 / 4.025 / 4.251 | 4.412 / 4.316 / 4.185 | 4.183 | −2,6 % |
| veloce | **nuova** | 4.113 / 4.202 / 3.958 | 3.964 / 4.082 / 3.965 | 4.196 / 4.100 / 4.078 | **4.073** | |

**Il numero che userebbe il prodotto:** si calcolano quattro periodi (i tre semi, e per ogni FPGA il seme col calcolo più corto) e si tiene il più basso fra quelli che stanno nei limiti.

| Trasporto | | a0 | a1 | a2 |
| --- | --- | --- | --- | --- |
| lento | ieri (un seme) | 4.690 | 4.696 | 4.679 |
| lento | oggi, il migliore di 4 | 4.650 | 4.473 | 4.679 |
| lento | **nuova, il migliore di 4** | **4.441** (−4,5 %) | **4.437** (−0,8 %) | **4.440** (−5,1 %) |
| veloce | ieri (un seme) | 4.163 | 4.643 | 4.327 |
| veloce | oggi, il migliore di 4 | 4.163 | 3.999 | 4.038 |
| veloce | **nuova, il migliore di 4** | **3.949** (−5,1 %) | **3.964** (−0,9 %) | **3.994** (−1,1 %) |

(Fra parentesi: contro oggi, a parità di tentativi; in media −3,5 % col lento e −2,4 % col veloce.) Le altre due cieche, provate solo su a0, stanno a 4.601-4.697 (lento) e 4.018-4.627 (veloce).

- **Il merito è dell'idea, col trasporto lento:** in a0 e a1 tutti i 6 semi della nuova stanno sotto tutti i semi delle cieche. In a2 no: un seme cieco fa 4.521.
- **La stima del revisore di ieri** (−9 % in a0 lento; −6 / −12 / −5 % veloce) era troppo alta: contava la FPGA 3 come se non pesasse niente. Il −12 % di a1 era quasi tutto un seme sfortunato.
- **Il caso pesa quanto l'idea:** fra i tre semi della stessa divisione ci sono fino a 321 cicli col lento e 546 col veloce (oggi), 158 e 244 (nuova): la nuova è più stabile in 4 casi su 6. In 4 casi su 6 la differenza fra i semi è più grande del guadagno mediano (lento a1; veloce a0, a1 e a2). Col veloce,
  scegliendo il seme FPGA per FPGA, in a1 la nuova va peggio di oggi (4.082 contro 3.999, +2,1 %).
- **Limiti del core v4, caso peggiore dei 24:** registri di rete 235 su 256, registri della pipeline 1.120 su 1.792, cassetta 250 su 256, programma 3.331 parole su 4.096, 49 lotti per verso su 64.

## 2. Che cosa è successo
**La causa.** Sulla FPGA 3 stanno 2.048 contatori della porta di memoria: circa 23.300 istruzioni urgenti solo loro, su 64.524. Le altre FPGA ne hanno 23.949-36.453 in tutto.

| Cosa ho provato | Istruzioni urgenti nella FPGA più carica | Esito |
| --- | --- | --- |
| oggi | 64.524 | |
| dividere prima il lavoro urgente, poi il resto (come fra i core) | in operazioni: da 65.323 a 72.737 | peggio: spezzare la parte comune crea lavoro urgente nuovo. Fermata dopo un giro |
| spostare gruppi contando le operazioni | 42.475 | a0: lento 4.792 (peggio), veloce 3.951. Guardava la FPGA sbagliata |
| **spostare gruppi contando istruzioni vere, con i contatori già sparsi su 4 FPGA** | **36.077** | la divisione nuova |

Il lavoro totale e le parole quasi non cambiano: parole da 20.165 a 20.607 (+2 %), ma la FPGA che ne riceve di più passa da 2.666 a 2.787, e lo scambio si allunga di circa 50 cicli: l'1 % del periodo, già dentro i numeri.
In tutto ho fatto 15 corse di ricerca della divisione; 2 sono state compilate, la seconda in tutte e tre le compilazioni.

**Perché non scende di più.** Tolta la FPGA 3, col trasporto lento decide la catena più lunga fra due FPGA: circa 1.530 cicli di calcolo più lo scambio. `limite.py`, sulle divisioni che danno i periodi migliori
(semi 2 / 1 / 2), dice che nessun calendario può stare sotto 4.257 / 4.280 / 4.209: restano al più il 4,1 / 3,5 / 5,2 %. Vale con X = 2.717 (STIMATO: ogni ciclo di scambio in meno abbassa il limite di circa un ciclo) e **solo per queste divisioni**: quella di oggi, che è più lenta, ha un limite più basso (4.173 / 4.174 / 4.177), ma con X = 2.666; a parità di X, in a2 no: 4.228 contro 4.209.

## 3. La regola scritta prima, applicata
Il piano (§4) chiede almeno il 3 % in meno col trasporto lento, col seme scelto FPGA per FPGA, contro oggi e contro la cieca, senza peggiorare il veloce di più dell'1 %.

| Esito possibile, in ordine | Misura | Torna? |
| --- | --- | --- |
| Vale: almeno 3 % in tutte e tre | lento −3,5 / −0,8 / −2,4 %; veloce −5,7 / +2,1 / −1,1 % | no |
| Vale in parte: almeno 3 % in media, o in tutte e tre con un trasporto solo | in media −2,2 % e −1,6 % | no |
| Basta cambiare seme: batte oggi ma non la cieca, o il guadagno viene dai semi | batte anche la cieca: lento −3,2 / −6,9 / −1,6 %; veloce −1,7 / +1,1 / −7,5 %. A parità di semi un guadagno resta (§1) | no |
| **Non vale** | | **sì** |

**Esito: non vale. Mi fermo.** In `quota-scambio/RISULTATI.md` questo era il rimedio 1, e il rimedio 2 (V = 2) aspettava questo esito: ora V = 2 dipende solo dalla misura AWS. Quel file non l'ho toccato. Le altre misure sono migliori (mediana dei semi −5,7 / −5,3 / −3,7 % col lento; il migliore di 4 −4,5 / −0,8 / −5,1 %), ma la regola non si cambia dopo aver visto i numeri. Una nota
sulla regola: scegliere il seme FPGA per FPGA non guarda lo scambio, e col lento sceglie male (4.487 in a0, quando un seme solo fa 4.441).

**Che cosa consiglio:**
1. **Nel compilatore v4: 3 semi, più la scelta FPGA per FPGA, e si tiene il periodo più corto fra quelli che stanno nei limiti.** 0 €. Con la divisione di oggi, contro ieri, vale 0,9 / 4,7 / 0 % (lento) e 0 / 13,9 / 6,7 % (veloce), e protegge
   dai semi sfortunati. Il controllo dei limiti è obbligatorio: un calendario di oggi non ci stava (a2, seme 2). Costa circa 2 minuti in più per FPGA e 1-3 minuti per ogni periodo da calcolare; poche righe di codice.
2. **La divisione nuova non si mette adesso.** I programmi restano qui. L'unico caso in cui la riprenderei è se il trasporto misurato su AWS è vicino a quello lento: lì, a parità di tentativi, vale in media il 3,5 % (4,5 / 0,8 / 5,1 %), con circa mezza giornata di lavoro
   (STIMATO: i programmi ci sono, si spostano nel compilatore e si provano). Sarebbe un'eccezione alla regola: la decide Mirco, coi numeri di AWS in mano.
3. **Non cerco altre divisioni:** è una scelta di costo, non un limite dimostrato. Per 15 corse di ricerca il guadagno è stato del 3-4 %. Col trasporto lento si guadagna di più accorciando lo scambio o con due cicli in volo (V = 2), già nel
   piano: si decide con la misura AWS.

## 4. Scelte e cambi rispetto al piano
- Le compilazioni di confronto su a1 e a2 usano la cieca col seme 2, partita prima che finissero le altre. In a0 la cieca più corta col lento è la 3 (4.601 contro 4.664, 1,4 % in meno): anche contro quella la nuova fa −3,5 %.
- In a0, seme 2, lento, lo scambio vero è più lungo di X = 2.717: l'RTL fa 4.441 cicli contro 4.360 del calendario. Il piano (§3.6) dice di alzare X; fatto dopo, con `prova_x.sh` (`risultati/x-a0/`, controlli tutti OK): X = 2.740 → 4.465 sull'RTL (ancora corto), **X = 2.770 → 4.418, uguale sull'RTL**, X = 2.800 → 4.501.
  Le tabelle tengono 4.441, con lo stesso X per tutti; con 4.418 il migliore di 4 in a0 fa −5,0 % invece di −4,5 % (media −3,6 % invece di −3,5 %). L'esito della regola non cambia: usa il seme scelto FPGA per FPGA (4.487).
- Lo scambio vero supera X in 15 prove su 24, ma allunga il periodo solo in quel caso. Con X = 2.770 il limite di a0 è 4.310: resta al più il 2,4 %, non il 4,1 %.
- `limite.py` è stato fatto su 6 divisioni nuove (semi 1 e 2) e su oggi a2 seme 1, non su ogni caso come diceva il piano: serve solo a dire quanto resta.
- La prima strada è stata fermata dopo un giro invece di 3: era già peggio di oggi (72.737 operazioni urgenti contro 65.323 nella più carica, e almeno 46.130 in ogni FPGA).
- Provato e lasciato: scegliere i semi guardando lo scambio (`scartato/scegli_semi.py`): 4.651 contro 4.650, in 3 minuti e mezzo.

## 5. Come rifarlo
`lab/rtl-fpga/divisione-urgenti/tutto.sh` (circa 6 ore, 15 GB; in testa dice che cosa non rifà) dopo `quota-scambio/tutto.sh`. Core v4 fermo a `5ce5786d`, compilatore a `924dc4a9`. Tempo speso: circa 3 h e mezza più le revisioni, contro le 6 h stimate, con due riavvii della macchina.

## 6. Revisione dei risultati
| Giro | gstack `review` | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 | NON PULITO: 0 / 0 / 3 medi / 3 bassi (`gstack/05`) | NON PULITO: 0 / 0 / 4 medi / 3 bassi (`gstack/05b`) | periodi e tabelle confermati. Corretti: esito della regola scritto ("non vale"), calendari fuori limite scartati (oggi a2 seme 2), chi rende di più, limite detto solo per queste divisioni, `tutto.sh` in ordine; aggiunti controllo su tutti gli 88 calendari e RTL sui migliori di confronto |
| 2 | NON PULITO: 0 / 0 / 1 medio / 5 bassi (`gstack/06`) | **PULITO**: 0 / 0 / 0 / 2 bassi (`gstack/06b`) | numeri ed esito confermati. Corretti: `tutto.sh` carica Verilator e si ferma se una prova RTL non finisce, regola riportata intera, X non alzato dichiarato, un arrotondamento |
| 3 | NON PULITO: 0 / 0 / 0 / 1 basso (`gstack/07`, liste lette in parte), poi 0 / 0 / 1 medio / 5 bassi (`gstack/07c`, liste complete) | **PULITO**: 0 / 0 / 0 / 2 bassi (`gstack/07b`) | corretti: X alzato in a0 seme 2 (4.418), limite detto con il suo X, elenco di `tutto.sh`, ripartenza della prima strada. E i 3 bassi: `tutto.sh` si ferma se un calendario fuori limite ha anche errori nei tempi, limite legato a X, prova con X = 2.800 salvata |
| 4 | **PULITO**: 0 / 0 / 0 / 3 bassi (`gstack/08`) | **PULITO**: 0 / 0 / 0 / 3 bassi (`gstack/08b`) | corretti i 6 bassi (percorsi relativi, prova del circuito anche su a1 e a2, 3,5 % detto caso per caso, limite con X = 2.770), rifatte le prove automatiche. Chiuso |
