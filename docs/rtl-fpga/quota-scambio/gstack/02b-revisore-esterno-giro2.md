# Revisore esterno, giro 2, sul piano `quota-scambio/PIANO.md` (22/12/2026)

**Esito: PULITO. 0 critici / 0 alti / 4 medi / 3 bassi.** Il P che esce è giusto o prudente. La conclusione "recuperata se P ≤ VCPL + trasporto" regge,
con tre condizioni da scrivere: trasporto della soglia fisso a 890 / 1.878, stesso programma di partenza, chip senza banco che risponde a ogni ciclo.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (lettura):** la regola del §2 è ISA-v4 §5.4 (`modello_v4.py` r. 302); la coda max(L, ...) rispetta ISA §2.2; `scambio_massimo` conta dall'arrivo dell'`XSEND` in coda,
  quindi L non è contato due volte; 890-1.878 = 3,56-7,51 µs × 250 MHz; il margine di A2 usa VCPL + t_x (`otto.py`), cioè la stessa soglia del piano.
- **MISURATO:** programmi a 2 FPGA sul modello Python dell'ISA (`/tmp/rev2-quota/f.py`, usa `/tmp/rev-quota/fasi.py` del giro 1).
- **NON verificato:** niente su Rocket vero, niente RTL, nessuna compilazione. Il codice già in `lab/rtl-fpga/quota-scambio/` letto solo in parte e non rivisto.

## Medi
**M1. Con le fasi il controllo "dopo il primo periodo 0 pause" (r. 46) boccia anche un P giusto, e il caricatore rifiuta il programma.**
- VCPL 300, L 14, `XSEND` a 250 e a 20, scadenze 0, trasporto 100. P con le fasi = 300 e il modello fa 300 cicli per Vcycle. Ma la FPGA 1 fa 64 cicli di pausa nel
  **secondo** periodo (nel primo lo stato è già nella cassetta, ISA §5.2), poi 0. Con P 349 e trasporto 200: 115 cicli, sempre nel secondo.
- Con l'X vero nel file `MV.Programma` si ferma: "scadenza prima dell'arrivo (§5.4)". `carica4.py` r. 66 passa sempre da lì. Se si abbassa l'X nel file per passare, quel controllo diventa cieco.
- Effetto: falso allarme sul P con le fasi, non un P sbagliato in silenzio.
- Correzione: per il P con le fasi, 0 pause **a regime** e cicli veri per Vcycle = P sulle ultime corse; lotti in tempo controllati a parte con le fasi. Per il P senza fasi resta la regola di oggi.

**M2. "Niente nascosto" = VCPL + X intero del caricatore (r. 51-52) gonfia il recupero.**
- Il caricatore è un limite alto: 1.228 contro 788 misurati sull'RTL (`core-v4/risultati/scambio-a2.txt`). Per P è prudente, per il punto di partenza è il contrario.
- Conto: 4.450 + 890 + 1.228 = 6.568 contro 6.128, cioè +7,2 % di velocità "recuperata" che non c'è (5,7-7,2 % sui quattro capi). La perdita diventa 23,0 % invece di 14,8 %.
- In più l'X cambia con il programma (692 sparsi, 1.228 insieme): va detto di quale programma è l'"X intero".
- Correzione: "niente nascosto" con l'X dell'RTL accanto a quello del caricatore, preso sul calendario di oggi. La soglia di r. 53 non cambia.

**M3. La soglia può spostarsi insieme al risultato (r. 51-53, 65-66 e passo 6).**
- Con 9 lotti "si usa" 982-2.032. Se entra anche nella soglia, la alza di 92-154 cicli (1,7-2,4 %) e un P non recuperato sembra recuperato.
- Lo stesso con lo spostamento rifatto (passo 6): il VCPL cambia. E 4.450-5.040 sono tre ordini diversi: il P di un ordine non si confronta con il VCPL di un altro.
- Correzione: soglia = VCPL di A2 dello **stesso ordine**, come salvato nel repo, + 890 o 1.878, sempre. Il trasporto dei lotti entra solo in P.

**M4. La conclusione non porta con sé la condizione "senza host" (r. 53 contro r. 65).**
- Con un banco che risponde a ogni ciclo servono L e due scambi (ISA §5.5). Se lo scambio con l'host costa come quello fra FPGA (ipotesi, STIMATO): a P = soglia, fra ultima uscita e primo
  ingresso restano 5.340 − 14 − 2 × 2.118 = 1.090 cicli nel caso leggero e 6.328 − 14 − 2 × 3.106 = 102 nel pesante.
- La fermata (s + L + X ≤ P) deve partire entro il ciclo 3.208 su 5.340, e con le fasi si sposta ancora.
- Correzione: scrivere accanto al numero "per un chip che gira senza banco reattivo e senza fermata", non solo nel §5.

## Bassi
- **B1.** 9 lotti per coppia sono 63 per verso; la FPGA della fermata ne manda altri 9: 72, sopra i 64 di `carica4.py` r. 99. Con la fermata sono 7 per coppia (932-1.935 cicli, `gstack/01` B2).
- **B2.** Il passo 4 non dice che le `voci` vanno nell'ordine degli `XSEND`. Con un ordine a caso la raccolta passa da circa 550 a 840-2.350 passi (`PROGETTO-core-v4.md` §2.1). Verso: P troppo alto.
- **B3.** "Si rifà il calendario finché l'X usato copre quello trovato" (r. 44-45) può non fermarsi, perché l'X cambia con il calendario. Serve un tetto di giri e tenere il P più piccolo già coperto.
