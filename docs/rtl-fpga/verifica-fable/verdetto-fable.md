# Verdetto di Fable (incollato da Mirko nel progetto, 16/12/2026, 13:12 UTC)

Copia del testo ricevuto, senza modifiche di contenuto (le fonti erano solo nomi di dominio).

## Verdetto
Tecniche nuove e difendibili: 3, non 5-8. Le altre candidate forti sono già state pubblicate tra il 2023 e il 2026.
Il collo di bottiglia non è dove dici. Dai tuoi due numeri esce che lo scambio pesa 7-29% del ciclo; il resto è calcolo.
La cosa più utile non è nuova: nascondere lo scambio dentro il calcolo (lo fa già Lotus). Vale fino a +40% e la tua stima sembra non contarla.
Somma STIMATA di sovrapposizione + S2 + S3 a metà: circa 5,5x Verilator, contro 3,99x / 3,08x.

## I conti dai tuoi numeri
Modello: velocità = T_Verilator / (C + L), con C = calcolo per ciclo del chip e L = scambio.
Da 3,99x a 2 µs e 3,08x a 10 µs (DICHIARATI) esce C ≈ 25,1 µs e T_Verilator ≈ 108 µs, cioè 9,3 kHz (STIMATO).
Lo scambio pesa il 7% a 2 µs e il 29% a 10 µs (STIMATO). Con L = 0 il tetto è 4,31x.
La copia del 18,6% è il 15,7% del lavoro. Lo squilibrio 1,178 costa fino al 15%, se il periodo segue la FPGA più carica (STIMATO).

Tre fatti su F2:
- Le FPGA di F2 parlano tra loro solo passando dalla RAM dell'host: niente collegamento diretto e niente peer-to-peer PCIe, per risposta di AWS. (github, repost)
- L'unico dato pubblicato di simulazione RTL via host è FireAxe: 26,4 kHz, contro 1 MHz con il peer-to-peer di F1 (RIPORTATO). Nel tuo modello, 38 µs a ciclo darebbero 1,71x (STIMATO). (joonho3020.github.io, eecs.berkeley.edu)
- Chi ha misurato il PCIe di schede di rete trova circa 1 µs per andata e ritorno con 128 byte; un percorso DPDK + FPGA sta tra 3,4 e 4,6 µs in un altro studio (RIPORTATI). Quindi 2 µs è ottimista, 10 µs è ragionevole. (cl.cam.ac.uk, kom.tu-darmstadt.de)

## Tecniche serie
### S1. Casella postale in RAM host, senza software
Da dove viene: comunicazione "a un lato" di RDMA e HPC. Ogni FPGA scrive i suoi registri di confine in una pagina di RAM host e le altre la leggono da sole. Nessun programma host nel percorso, quindi nessun jitter da sistema operativo.
Prova di novità: la shell di F2 dà alla tua logica un'interfaccia (PCIM) con cui è la FPGA stessa a scrivere e leggere la RAM dell'istanza. Il lavoro pubblico più vicino è una modifica a FireSim di ottobre 2026, limitata al verso FPGA→host. Il giro completo FPGA→RAM→FPGA non l'ho trovato. Novità: 55%.
Guadagno STIMATO: L ≈ 0,5 (scrittura) + 1,0 (lettura) + carico/banda ≈ 1,5-3 µs. Rispetto a 10 µs: 108/(25,1+2,5) = 3,92x contro 3,08x, cioè +27%. Il valore vero è la latenza stabile, che serve alla sovrapposizione.
Esperimento gratuito (mezza giornata): calcola solo il carico (matrice 8x8 dei byte della partizione D di Rocket grande; L(j) = t_write + max_i out(i)/banda + t_read + in(j)/banda per t_write in {0.3,0.5,1.0}, t_read in {0.8,1.0,2.0}, banda in {4,9} GB/s; velocità con T_V = 108.0 e C = 25.07 in coda e nascosto). Regola: se con (0.5, 1.0, 9) L > 5 µs il carico va compattato. La latenza vera richiede 1-2 ore di F2 con 2 FPGA.
Rischio: la virtualizzazione AWS può aggiungere latenza o code lunghe alle letture, e i clock delle schede non sono allineati. Probabilità di arrivare sotto 3 µs: 60%.

### S2. Programma veloce su invarianti probabili, con guardia esatta
Da dove viene: compilatori JIT più estrazione di invarianti dal software. Si osservano i registri che dopo l'avvio non cambiano mai e si compila un programma con quei valori come costanti; la logica del loro prossimo valore resta e fa da guardia; se uno cambia, dal ciclo dopo gira il programma completo. Non c'è rollback.
Prova di novità: per il solo segnale di reset questa scommessa compare già in GSIM (DAC 2025). Estrarre invarianti dalle tracce è un filone noto in verifica (IODINE, GoldMine), dove però servono a generare asserzioni. Usarli per accorciare lo schedule non l'ho trovato. Novità: 60%.
Guadagno STIMATO: C scende a C·(1−f). f = 10%: 108/(22,6+2) = 4,40x (+10%). f = 20%: 4,90x (+23%).
Esperimento gratuito (2 giorni): interprete su Rocket grande, 2 carichi (A per imparare, B per verificare; se ne esiste uno solo, fermarsi), registri con 0 cambi in [K, N], grafo veloce con propagazione delle costanti, f sulla FPGA più carica, q su B, correttezza bit per bit. Regola: f < 5% idea morta; f ≥ 10% con q < 0,1% viva.
Rischio: f piccolo su Rocket, perché Chisel pulisce già molto. Probabilità di f ≥ 10%: 40%.

### S3. Invii a senso unico nello stesso ciclo al posto della copia
Da dove viene: pipeline software e schedule a ritardi. Un valore calcolato su una FPGA può arrivare all'altra nello stesso ciclo del chip; costa quanto mandare il registro a fine ciclo, purché ogni cammino registro→registro attraversi il confine una volta sola.
Prova di novità: gli emulatori a processori fanno da decenni invii nello stesso ciclo (brevetto US 5,551,013). Lotus vieta gli archi dello stesso ciclo tra FPGA. La scelta arco per arco tra copia e invio, con latenze da microsecondi, non l'ho trovata. Novità: 40%.
Guadagno STIMATO: tetto: via tutta la copia e squilibrio a 1,05, cioè C × (1/1,186) × (1,05/1,178) = 18,8 µs e 5,19x (+30%). Con metà dell'effetto: 4,53x (+13%). Richiede la sovrapposizione.
Esperimento gratuito (2 giorni): Parte 0 controllo (copia 18,6%, squilibrio 1,178); Parte 1 limite con sovrapposizione: ResMII, grafo registro→registro con pesi = cammino più lungo + L fra FPGA diverse, RecMII(L) per ciclo a rapporto massimo, P_min(L) per L = 0, 2, 5, 10, 20, 38 µs, test su PicoRV32 contro enumerazione esaustiva; Parte 2 senza copie (cross(v), copia solo dove un cammino attraversa due volte). Regole: P_min(10) < 1,1 C → la sovrapposizione nasconde lo scambio; Parte 2 con più del 12% di copia → S3 morta.
Rischio: cammini che fanno avanti e indietro tra due FPGA nello stesso ciclo. Probabilità di almeno +8%: 40%.

## Scartate perché già fatte
| Idea | Chi l'ha fatta | Cosa farne |
|---|---|---|
| Sovrapporre cicli e nascondere lo scambio | Lotus, ASH | Farla comunque: da 3,08x a 4,31x a 10 µs (STIMATO) |
| Più cicli per ogni scambio | BatchSim | Solo se L misurato supera 15-20 µs |
| Retiming sul taglio | Partizionamento multi-FPGA | Niente |
| Mandare solo i valori cambiati | Brevetto di emulazione | Solo se S1 dice che il carico è grande |
| Piegare istanze identiche con stato in HBM | FoldSim | Leggerlo |
| Dividere il tempo invece dello spazio | MULTES | Niente |

Fonti dichiarate: Lotus (etichette di ciclo, doppia copia degli ingressi, cavi da 200 ns); BatchSim (fino a 4 cicli, RocketChip 0,90x → 1,24x con 4 thread); FoldSim (arXiv novembre 2026, una Alveo V80); MULTES; WaferSim (Cerebras WSE-2, fino a 18,5x su Verilator, "da sei giorni").

## Idee pazze
- P1. Non simulare ciò che non è cambiato (brevetti US 6,321,363 e US 9,183,329; LiveSim 2020). Probabilità 20%.
- P2. Chip stabile sintetizzato sulla FPGA, modulo in modifica sui processori (Cascade, VMware, ASPLOS 2019). Probabilità 15%.
- P3. HBM come tabella di verità (16 GB per scheda, fino a 460 GB/s; Verilator ha una passata a tabelle con tetto 1 MB). Probabilità 8%.
- P4. Simulare solo le differenze tra i 64 core. Probabilità 3%.

## Ordine consigliato da Fable
1. S3 (2 giorni). 2. S1, poi 1-2 ore di F2 con 2 FPGA. 3. S2. 4. P1 e P2 solo dopo.
