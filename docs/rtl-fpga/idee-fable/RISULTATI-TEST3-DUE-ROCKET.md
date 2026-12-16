# Risultati: Rocket spenti nei core di uno intero (16/12/2026)

Piano: `PIANO-TEST3-DUE-ROCKET.md` (sì di Mirko, 16/12 21:09 UTC). Costo 0 €. Codice: `lab/rtl-fpga/idee-fable/
due_rocket.py`, `test_due_copie.py`; uscite `lab/rtl-fpga/idee-fable/risultati/test3-due-rocket.*` (corsa con
`K_IN_PIU = 9,10,11,12,13,14,20,24`, `K2_IN_PIU = 20,22,24,26,28`). I VCPL, le parole e i nodi per core sono
MISURATI con il nostro compilatore a k fisso; le velocità sono calcolate da quelli.

## Cosa ha verificato / cosa NON ha verificato

- Verificato: VCPL, parole nel core più pieno, nodi nel core più carico e cammino critico di Rocket grande intero e
  spento (A ∩ B del test 3, con gli ingressi per l'host); una copia con k = 8-128 e due copie nello stesso
  programma con k = 16-128; la velocità totale con gli stessi core, con C libero e con C = 266.
- NON verificato: il costo dello scambio con l'host (1.892 bit per ciclo simulato per ogni copia spenta), che pesa
  solo sullo spento e può mangiare il guadagno; il numero vero di core per FPGA (266 è STIMATO, `PROGETTO-fase2.md`
  T1); la velocità sulla FPGA vera; cosa succede quando il carico esce dalla finestra in cui i moduli sono spenti.

## In breve

**Sì: con gli stessi core lo spento fa 1,19 volte le simulazioni dell'intero (1,18 con 266 core per FPGA).** È
sopra la soglia di 1,15 del piano, quindi "utile". Il motivo è semplice: con pochi core per copia il nostro motore
va alla velocità del core più carico, e lo spento ha il 16% di istruzioni in meno (38.138 contro 45.483), quindi sta
in 10-11 core invece di 12-14. Il rapporto delle istruzioni, 45.483 / 38.138 = 1,19, è proprio il guadagno.

Resta una condizione aperta: lo scambio con l'host (sotto, "Rischi").

## Numeri (MISURATI)

Una copia (M1). VCPL / nodi nel core più carico; "no" = più di 4.096 parole in qualche core.

| k | 8-9 | 10 | 11 | 12 | 13 | 14 | 16 | 20 | 32 | 64 | 128 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| intero | no | no | no | 3.952 / 3.939 | 3.620 / 3.607 | 3.385 / 3.372 | 2.989 / 2.942 | 3.126 / 2.361 | 2.375 / 1.521 | 1.847 / 829 | 1.767 / 435 |
| spento | no | 3.971 / 3.889 | 3.619 / 3.606 | 3.632 / 3.301 | 3.185 / 3.014 | 3.289 / 2.789 | 2.979 / 2.491 | 2.822 / 2.057 | 2.118 / 1.307 | 1.768 / 707 | 1.770 / 384 |

Due copie nello stesso programma (M2): l'intero sta da k = 24 (VCPL 3.928), lo spento da k = 20 (VCPL 3.950).

Velocità totale con gli stessi core, ∝ copie / (k × VCPL), ×10⁶, i migliori:

| | 1° | 2° | 3° |
|---|---|---|---|
| intero | M1 k=13: 21,25 | M2 k=24: 21,22 | M1 k=14: 21,10 |
| spento | M2 k=20: 25,32 | M1 k=10: 25,18 | M1 k=11: 25,12 |

- Guadagno al migliore: 25,32 / 21,25 = **1,19**. Con C = 266 (copie = 266 // k): intero M1 k = 14 (19 copie)
  5,61, spento M1 k = 11 (24 copie) 6,63 (×10⁻³), guadagno **1,18**.
- M2 conferma M1: due copie danno lo stesso guadagno (25,32 contro 21,22).
- Con k piccolo i due sono limitati dal lavoro: il VCPL è quasi uguale ai nodi del core più carico (per esempio
  spento k = 11: 3.619 contro 3.606). Il cammino critico è 1.666 per tutti e due e non c'entra.

## Correzione rispetto alla prima stesura

La prima corsa provava solo k = 8, 16, 32, 64, 128 e dava guadagno 1,003: a k = 16 tutti e due stanno, e k = 8
non sta per nessuno dei due, quindi la differenza non si vedeva. La prima stesura dava la colpa al cammino critico:
il revisore esterno (giro 1) ha misurato che il cammino critico è 1.666 contro un VCPL di circa 2.980, quindi non era
lui il limite (ALTO, corretto). Con i k fra 9 e 14 si vede che lo spento sta in meno core.

## Rischi (cosa può togliere il guadagno)

1. **Scambio con l'host (il più importante, NON misurato).** Ogni copia spenta deve mandare all'host 1.892 bit per
   ciclo simulato (test 3). Con 24 copie per FPGA sono circa 45.000 bit per ciclo simulato. Se il canale verso l'host
   non regge questo ritmo, il guadagno scende o sparisce. Va calcolato con la banda vera del canale.
2. **Margine sulle parole.** Lo spento a k = 10 usa 3.889 parole su 4.096 (5% di margine). A k = 11 ne usa 3.606
   (12%) e con C = 266 è comunque il migliore.
3. **Un solo carico e una sola finestra.** Il guadagno vale finché i moduli restano spenti (test 3: A ∩ B, quello
   di questa pagina, su B non diverge; A spento da solo su B diverge al ciclo 12.590). Su altri carichi non è
   provato, e il ritorno all'intero non c'è ancora.
4. **266 core per FPGA è STIMATO**; con C libero il guadagno è 1,19, con 266 è 1,18: il numero di core cambia poco.

## Verdetto

Con la regola del piano: **utile (1,18-1,19 ≥ 1,15)**, MISURATO sul compilatore, a condizione che lo scambio con
l'host non lo annulli. Prossimo passo proposto: calcolare la banda verso l'host che serve (1.892 bit × copie ×
cicli simulati al secondo) e confrontarla con quella del canale della FPGA (STIMATO 1 ora, 0 €).

## Revisione

Piano: skill gstack `plan-eng-review` + voce esterna, giro 1 PULITO (1 MEDIO, 2 BASSI, corretti nel piano).

Codice e risultati, giro 1: skill gstack `review` completa con tutti gli specialisti (testing, maintainability,
security, performance, simplification, state-machines + reliability + data-migration + api-contract in un solo
agente). 0 CRITICAL, 5 INFORMATIONAL, tutti corretti: 18,35 scritto al posto di 18,34; `except Exception` troppo
largo (ora solo i tre errori "non sta" del compilatore); `max()` su tabella vuota e JSON scritto solo alla fine;
test che non controllava la seconda copia (ora sì, e un mutante con c1 fermo viene preso). Revisore esterno giro 1:
NON PULITO (1 ALTO: la causa non era il cammino critico), corretto con le misure di questa pagina.

Giro 2 (correzioni): specialisti di nuovo (testing + testing-reliability + performance; reliability +
state-machines + security + maintainability + simplification + data-migration + api-contract): NO FINDINGS.
Revisore esterno nuovo: PULITO (1 BASSO: il verso dello scambio è dalla FPGA all'host, corretto). Giro 3: revisore esterno nuovo PULITO (1 BASSO:
la frase sulla divergenza parlava di A, non di A ∩ B; corretto). Giro 4 (rilettura della correzione): revisore esterno nuovo PULITO, nessun rilievo; una nota non contata:
A ∩ B coincide con l'insieme spento di B (101 istanze), quindi "non diverge su B" era atteso; non diverge nemmeno su A.

Totale: 4 giri. Giro 1: 1 ALTO + 5 INFORMATIONAL; giro 2: 1 BASSO; giro 3: 1 BASSO; giro 4: 0. Esito: PULITO.
