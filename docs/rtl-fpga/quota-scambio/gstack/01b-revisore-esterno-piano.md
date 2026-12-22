# Revisore esterno sul piano `quota-scambio/PIANO.md` (22/12/2026)

**Esito: NON PULITO. 0 critici / 2 alti / 5 medi / 6 bassi.** Il metodo regge: con le correzioni qui sotto il numero si può fidare.

## Cosa ho verificato / cosa NON ho verificato
- **Verificato (lettura e conti a mano):** la regola del piano §2 è quella di ISA-v4 §5.4 e del modello (`modello_v4.py` r. 296-302), segno
  compreso. Il 15 % è 788 / (4.450 + 890) = 14,8 %. Le parole in arrivo per FPGA dalla matrice di A2 sono 2.404-2.666.
- **Cercato nel repository:** nessuna misura già fatta di quando partono gli `XSEND` di Rocket con la voce B. Esistono però dei pezzi da riusare (in fondo).
- **NON verificato:** nessuna compilazione e nessun RTL rifatti (macchina occupata). I dati per core dei rilievi A1 e B4 sono di prima di A2: dopo A2 vanno rimisurati.

## Alti
**A1. "Un `XRCV` in ogni core che la legge" (r. 37) può non stare nel core v4, e gonfia P.**
- La cassetta ha 256 posti per core e il caricatore rifiuta oltre (`carica4.py` r. 25 e 72).
- Rocket 64, k 80, FPGA 0, prima di A2 (`fase2/risultati/registri-k80.txt` r. 8-12): il core 51 legge 459 parole da fuori, il 50 551, il 23 324, il 18 520
  (194 sono contatori, ne restano 326). I core 51, 50 e 23 non hanno copie di contatori (`a2-contatori-k80.txt`, FPGA 0): A2 lì non toglie niente.
- Il core 51 è quello che finisce per ultimo nella sua FPGA (ciclo 4.470). 459 `XRCV` lì sono il 10 % del periodo, non lo 0,6 % di ISA-v4 §9.
- ISA-v4 §9 dice l'altra strada: la parola entra in un core solo e gira con i `SEND`. Un `SEND` in arrivo non costa istruzioni a chi riceve (`contratti/ISA.md` r. 145).
- Verso dell'errore: P troppo alto, o nessun numero. Non è fra i rischi del §6.
- Correzione: contare le parole da fuori per core dopo A2; per ogni parola scegliere `XRCV` diretto o `XRCV` in un core scarico più `SEND`; controllare ≤ 256 posti
  e i 256 registri della rete.

**A2. Il confronto con "il core di oggi" (r. 46-47) mette insieme due grandezze diverse.**
- Alla v4 si conta il lavoro dentro la macchina (381-788 cicli), al core di oggi zero (VCPL + trasporto). Il §5 (r. 58-59) dice che per oggi va aggiunto il tempo
  di scrivere i valori: i due punti si contraddicono.
- Quel tempo non è piccolo. La porta di oggi scrive 8 parole in 8,2 cicli (`contratti/CL.md` §3, MISURATO): 2.666 parole sono almeno 2.744 cicli (STIMATO), senza la
  lettura degli `XSEND`. Con questo conto oggi fa 4.450 + 890 + 2.744 = 8.084 cicli, la v4 senza nascondere niente 6.128: la v4 è 1,32 volte più veloce, non il 15 % più lenta.
- "Il core di oggi che manda mentre calcola" (r. 58-59) oggi non esiste: i comandi sui core valgono solo a motore fermo e gli `XSEND` si leggono fra due Vcycle (`CL.md` §4,
  regole 1 e 2). Anche lo scambio PCIM, da cui vengono gli 890-1.878 cicli, nel core di oggi è un piano C (`CL.md` r. 156).
- Verso dell'errore: la v4 sembra peggiore di quello che è, e la soglia "recuperata se P ≤ VCPL + trasporto" non è il core di oggi.
- Correzione: tenere quella soglia, ma chiamarla "core ideale con consegna gratis"; accanto, il core di oggi con la sua consegna.

## Medi
**M1. Non è detto quale X decide il numero (r. 40-42).** Caricatore 692-1.228, RTL 381-787/788 (`risultati/scambio-a2.txt`): 311-440 cicli di differenza, fino al 10 % di 4.450.
L'X dell'RTL non comprende DP e agenda (`PROGETTO-core-v4.md` r. 151-153). Correzione: dare P con tutti e due; per quello più basso far girare l'RTL con il trasporto vero (890 e 1.878,
non 1) e chiedere **0 pause** dopo il primo periodo. Oggi il piano non lo chiede.

**M2. Il limite del passo 5 non vede gli anelli fra FPGA.** Se A manda a B e B a A, e in ognuna il cammino da `XRCV` a `XSEND` è c, sommando le due regole viene P ≥ c + L + X, qualunque
scadenza. Esempio: c = 2.000, X = 2.666 → P ≥ 4.680, mentre il limite per FPGA può dire 4.450. Se invece usa le scadenze trovate, vale solo per quelle. Così "colpa dell'ordine o della
divisione" può uscire sbagliato. Correzione: aggiungere l'anello, come fa già `lab/rtl-fpga/sovrapposizione/ricorrenze.py`. Su Rocket grande c è circa 57 istruzioni × 14 = 798 cicli: lì non decide.

**M3. Mancano l'host e la fermata.** In v4 anche gli ingressi del chip entrano con `XRCV` e le uscite partono con `XSEND` (ISA §5.1). La fermata non ha la leva della scadenza:
s + L + X ≤ P (§5.4). Con un banco che risponde a ogni ciclo servono due scambi fra uscita e ingresso (§5.5); i chip veri hanno fatto una pausa per Vcycle per questo
(`RISULTATI-core-v4.md` r. 63). Verso: P troppo basso. Correzione: contarli, o scrivere "senza host e senza fermata" accanto al numero.

**M4. Livello (iii): il trasporto 890-1.878 vale per un blocco per coppia** (`conto/otto.py`, funzione `matrice`). La parte fissa (latenze e bandierine) è 628-1.475 cicli, il 71-79 %: con lotti
piccoli non scende, e con più lotti ci sono più righe e più bandierine. Il conto per molti lotti non c'è. Correzione: rifare il trasporto per lotto, o dare il (iii) solo come limite.

**M5. La divisione è scelta per l'obiettivo vecchio.** Lo spostamento prova solo la FPGA più lenta senza scambio: in a0 le FPGA 3 e 2, in a1 la 3, in a2 la 3 e la 6 (`a2-misura/A2-k96-a-a*.txt`,
riga `spostate`). Con le code nuove la più lenta può essere un'altra, mai spostata. Verso: P troppo alto. Correzione: rifare lo spostamento sulla FPGA che decide P, o dichiararlo.

## Bassi
- **B1.** La coda di un `XSEND` è max(L, L + X − a): con a > X la formula di r. 26 lo farebbe finire dopo il periodo, vietato (`modello_v4.py` r. 234). Metterlo fra i guasti.
- **B2.** `alloca_v2` conta solo i nodi `op` e `invio` e tiene gli ingressi fissi (r. 74-84), con F = 1: un nodo `XRCV` di tipo nuovo non verrebbe contato. Serve un guasto apposta.
- **B3.** "Scambio nascosto" (r. 46): P contiene anche le `XRCV`, che non sono scambio, e "X intero" non dice quale X. Separare i due costi.
- **B4.** Manca il controllo delle 4.096 parole di programma. Il margine c'è: al più 3.104 parole a k 96, prima di A2 e senza spostamento (`a2-contatori-k96.txt`).
- **B5.** I 64 lotti per verso comprendono fermata (9 in partenza con 8 FPGA e host), ingressi e uscite: per lo stato ne restano meno. Va scritto anche Q (righe × Q ≤ 1.024).
- **B6.** Il FNX-IR del 64 core non è su questa macchina (nessun file `.fnx` trovato): va rigenerato da `n4-memoria/generati/rocket64.fir.xz` e controllato con lo sha256 `cc58e734...`. Non è nella stima.

## Cosa c'è già e si può riusare
- `fase2/analisi/salva_fpga.py` (salva gli ingressi del calendario) e `limite_calendario.py` (cammino e Jackson per core: è il passo 5 senza scambio).
- `corsia-calendario/calendario_corsia.py`: `verifica` e `limite`, già provati sul 64 core con 8 FPGA.

## Un segnale buono (non è una prova)
A k 256, prima di A2, il cammino più lungo per FPGA è 1.470-1.714 cicli (`limite-calendario.txt`). Con lo scambio intero (1.271-2.666) fa 2.741-4.380, sotto 4.450: il cammino da solo non impedisce di
nascondere tutto. A k 96 va misurato.
