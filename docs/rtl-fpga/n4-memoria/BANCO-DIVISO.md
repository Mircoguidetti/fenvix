# Banco dei registri diviso: quanti registri per la pipeline e quanti per la rete (19/12/2026)

Richiesta: Mirco, 19/12. Alle 07:40 UTC ha scelto il banco diviso sulla card "Come cambiare l'ISA §4 perché il banco
dei registri usi 4 BRAM?". Alle 07:49 ha detto sì ad aggiornare il contratto `contratti/ISA.md`. Il contratto
aggiornato è `ISA.md` versione 2. Questo file dice perché la parte della rete è di 256 registri e non della metà.
Programmi in `lab/rtl-fpga/n4-memoria/banco-diviso/`. Costo 0 €, su questa macchina.

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO:** i registri usati dai programmi della fase 2, compilati di nuovo con il compilatore della fase 2 senza
  cambiarlo: 64 core su 8 FPGA a k 256, FNX-IR 8c776d27000c6f7c, VCPL 2.927; Gemmini 16×16 a k 80, FNX-IR
  028ab908a756c89e. Sono gli stessi FNX-IR e gli stessi k di N4. Il conto dei valori vivi insieme è fatto in due modi,
  con gli stessi numeri: Gemmini su 80 core su 80, il 64 core su 200 core a caso (`risultati/*-vivi_b.txt`:
  "diversi 0"). Inoltre la sintesi Yosys 0.72 (UltraScale+) delle varianti con la parte della rete più piccola, e la
  simulazione con Verilator 5.054 della variante scelta contro un modello.
- **STIMATO:** i core per FPGA (formula di `a2/conti_a2.sh`). Che 256 registri per la rete bastino ad altri chip: sono
  misurati solo questi due. Che un allocatore per parti stia nei registri: i valori vivi sono un minimo. I revisori
  del giro 1 l'hanno provato con un'allocazione vera (RIPORTATO dai loro rapporti in `gstack/`): uno con un allocatore
  avido (pipeline al più 1.504 registri, rete 133), l'altro riallocando i programmi con la pipeline in 0-1.791 e i
  `SEND` in 1.792-2.047 e facendo girare il modello di riferimento (Gemmini 1.527 e 84 registri, stesse uscite in 12
  Vcycle; 64 core 1.246 e 133, 2 Vcycle). Un allocatore semplice può quindi usare molti più registri dei valori vivi
  (1.504 contro 952 in un core), ma sta nei 1.792.
- **Non contato:** il registro della costante 0 (letto, mai scritto, vale 0 dal caricamento), uno per core: il margine
  resta di centinaia di registri (Pv + Nv + Hv al più 1.252 su 2.048).
- **NON verificato:** i tempi (Yosys non piazza); come cambiano il VCPL e il numero di core quando il compilatore
  rispetta la regola (il compilatore non è cambiato).

## Cosa si conta

Per ogni core (`banco-diviso/registri_divisi.py`) ci sono due conti.

**Registri distinti scritti dal programma di oggi.** P sono quelli scritti dalla pipeline, N quelli scritti dai `SEND`
che arrivano. Questo conto dice come sceglie i registri il compilatore di oggi, non quanti ne servono, perché un
registro si riusa nel Vcycle. Oggi in tutti i core del 64 core tranne uno, e in tutti quelli di Gemmini, c'è almeno un
registro scritto sia dalla pipeline sia dalla rete (al più 82 per core). Quindi il compilatore va cambiato in ogni
caso: oggi sceglie i registri dei `SEND` senza guardare la parte.

**Valori vivi insieme, ciclo per ciclo.**
- Pv = massimo dei valori della pipeline vivi nello stesso ciclo.
- Nv = lo stesso per la rete.
- Hv = valori scritti dall'host.

Un valore è vivo dal ciclo dopo l'istruzione che lo scrive fino all'ultima lettura che lo usa, anche nel Vcycle dopo e
anche da parte dell'host a fine Vcycle. Un core sta nel banco diviso con Rn registri per la rete se valgono tutte e
tre:
- Pv ≤ 2.048 − Rn;
- Nv ≤ Rn;
- Hv ≤ 2.048 − Pv − Nv. I valori dell'host si scrivono fra due Vcycle e possono stare in una parte qualsiasi.

Secondo modo (`vivi_b.py`, scritto a parte): per ogni registro si guarda all'indietro, ciclo per ciclo, se serve
ancora. Poi ogni ciclo si attribuisce alla scrittura che ha dato il valore.

## Risultato (MISURATO, `risultati/gemmini16-k80.txt`, `c64-f8-k256.txt`, `rete-parametro.txt`)

| Chip | Pv massimo | Nv massimo | Hv massimo | Core che stanno con Rn = 1.024 (metà) | Rn = 512 | Rn = 256 | Rn = 128 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Gemmini 16×16, k 80 | 1.187 | 84 | 428 | **77 su 80** | 80 su 80 | **80 su 80** | 80 su 80 |
| 64 core, 8 FPGA, k 256 | 350 | 133 | 1.041 | 2.048 su 2.048 | 2.048 su 2.048 | **2.048 su 2.048** | 2.047 su 2.048 |

- **A metà non bastano i registri della pipeline.** In Gemmini i core 28, 30 e 36 hanno 1.187, 1.149 e 1.096 valori
  della pipeline vivi insieme, più dei 1.024 della metà. Con la metà il compilatore dovrebbe spostare lavoro da quei
  core, e questo può allungare il VCPL (non misurato).
- **La rete ne usa pochi:** al più 133 valori vivi insieme (64 core) e 84 (Gemmini).
- **256 registri per la rete bastano a tutti e due i chip:** la pipeline ha 1.792 registri (Pv massimo 1.187), la rete
  256 (Nv massimo 133). Con 128 non sta un core del 64 core (Nv 133 > 128).

## Quanto costa nella FPGA (MISURATO con Yosys, `sintesi_rete.sh`, `risultati/rete-sintesi.txt`, `rete-conti.txt`)

| Variante | BRAM da 36 Kb | LUT in più | LUTRAM | Core per FPGA (STIMATO) |
| --- | --- | --- | --- | --- |
| Metà e metà (`a2/rf_2w4r_diviso.v`, variante 3 di A2) | 4 | 68 | — | 420 / 504 |
| Rete 256, tutta in BRAM (`rf_diviso_rete256.v`) | 6 (4 RAMB36 + 4 RAMB18) | 72 | — | 280 / 336 |
| **Rete 256 in LUTRAM** (`rf_diviso_rete256_lutram.v`) | **4** | 540 (156 di logica + 48 RAM64M8) | 24.576 bit | **420 / 504** |
| Rete 512 in LUTRAM (`rf_diviso_rete512_lutram.v`) | 4 | 1.076 | 49.152 bit | 420 / 504 |

La parte della pipeline ha 4 copie da 2.048 × 17 in RAMB36 (le voci sopra 1.791 non si usano). La parte della rete ha
4 copie da 256 × 17 in LUTRAM; senza l'attributo `ram_style = "distributed"` Yosys le mette in 4 RAMB18 e i core
scendono a 280 / 336. I conti sono fatti in due modi (python e awk) con gli stessi numeri.

La simulazione (`equivalenza_rete.sh`, `risultati/rete-equivalenza.txt`) ha controllato 799.992 letture contro il
modello in 200.000 cicli. Le scritture erano a caso, spesso vicino al confine 1.792, con la pipeline e la rete nello
stesso ciclo. Risultato: 0 cicli con errori. La stessa variante rotta apposta (una copia della rete perde metà delle
scritture) dà 31.292 cicli con errori.

## Scelta per il contratto

**Rn = 256 (proposto da Claude, confermato da Mirco il 19/12 alle 09:33 UTC):** i registri 1.792-2.047 li scrive solo la rete, i registri 0-1.791 solo
la pipeline. Restano i 420 / 504 core per FPGA della variante 3 di A2, e tutti i core dei due chip misurati stanno.
Nel contratto Rn è un parametro: `ISA.md` v2 dà la regola e il valore 256. Se un chip ha bisogno di più registri per
la rete, si alza Rn (con 512 restano 420 / 504, con più LUTRAM).

**Cosa resta da fare (lavori a parte, non fatti qui):**
- il compilatore della fase 2 deve scegliere i registri dei `SEND` solo fra 1.792 e 2.047 e quelli della pipeline
  solo sotto, riusando i registri quando un valore muore (oggi il core 28 di Gemmini usa 1.995 registri distinti della
  pipeline per 1.187 valori vivi: senza riuso non sta nei 1.792), poi rimisurare il VCPL;
- il modello di riferimento e il modello C++ devono controllare la regola nuova (oggi sono alla v1);
- la fase 3 deve fare il banco come `rf_diviso_rete256_lutram.v`.

## Revisione

| Giro | gstack `review` (full, `--all-specialists`) | Revisore esterno (altra istanza di Claude, solo file e domanda) | Correzioni |
| --- | --- | --- | --- |
| 1 | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 6 BASSO (etichetta MISURATO su "stanno tutti"; costante 0 non contata; numeri di riga di `ISA.md` spostati in `RISULTATI-A4-A2.md` e `PIANO-v4.md`; cambio scritto in cima invece che in fondo e frase "la versione 1 resta aperta"; "In breve" di `N4-MEMORIA.md` senza la decisione; testi vecchi negli script) — `gstack/18-review-isa-v2.md` | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO (Rn = 256 senza "deciso da Claude, da rivedere" in `ISA.md`), 2 BASSO ("con un clock solo"; costante 0) — `gstack/revisore-esterno-isa-v2.md` | tutte, tranne i numeri di riga in `PIANO-v4.md` (file di un altro thread: passati al coordinatore) |
| 2 | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO (citazioni di righe di `ISA.md` spostate in `N4-MEMORIA.md` e in tre file di altri thread; "contratto di oggi" e "`ISA.md` §4 com'è" per la v1) — `gstack/19-review-isa-v2-giro2.md` | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 4 BASSO (stesse due; "confermato dai revisori" senza RIPORTATO in `ISA.md`; `isa` = 2 già previsto da `PIANO-v4.md` per lo scambio sovrapposto) — `gstack/revisore-esterno-isa-v2-giro2.md` | "v1" e righe v1/v2 in `N4-MEMORIA.md` e `RISULTATI-A4-A2.md`; RIPORTATO e "nelle forme provate" in `ISA.md`; nota in §9 sul prossimo cambio (`isa` = 3); le citazioni nei file di altri thread (`CONTROLLO.md`, `luce-giro4/RISULTATO.md`, `sovrapposizione/ricorrenze.py`, `PIANO-v4.md`) passate al coordinatore |
| 3 | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO (la nota sul numero di versione riportava male `PIANO-v4.md` r. 396; `PIANO-A4-A2.md` citava `ISA.md` r. 122-123 senza "v1") — `gstack/20-review-isa-v2-giro3.md` | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO (stessa nota: `isa` = 2 era della regola degli ingressi nel giro di N Vcycle, non dello scambio sovrapposto), 1 BASSO (`N4-MEMORIA.md` §5 A2 senza "v1") — `gstack/revisore-esterno-isa-v2-giro3.md` | nota riscritta (regola degli ingressi `isa` = 3, scambio sovrapposto il numero dopo; `PIANO-v4.md` r. 396, che dice ancora `isa` = 2, passata al coordinatore); "v1" nei due punti |
| 4 | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO (riga 2 di questa tabella con la lettura sbagliata di `PIANO-v4.md`; `PIANO-v4.md` r. 396 non detto se passata al coordinatore; commento di `a2/rf_2w4r_lvt.v` senza "v1") — `gstack/21-review-isa-v2-giro4.md` | PULITO: 0 rilievi — `gstack/revisore-esterno-isa-v2-giro4.md` | riga 3 della tabella completata; commento con "v1". La riga 2 resta com'era scritta allora, ma il suo riassunto di `PIANO-v4.md` è sbagliato: la lettura giusta è nella riga 3 |
| 5 | PULITO: 0 rilievi — `gstack/22-review-isa-v2-giro5.md` | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO (il motivo scritto nella riga 4 non era vero: la riga 2 riassumeva male) — `gstack/revisore-esterno-isa-v2-giro5.md` | motivo della riga 4 riscritto; citazione v1 "r. 123-124" invece di "r. 122-123" in `PIANO-A4-A2.md` e in `a2/rf_2w4r_lvt.v`. Queste ultime correzioni (solo testo del registro e una citazione) non sono state rilette: 5 giri fatti, tutti PULITO |
| 6 (19/12, dopo la conferma di Mirco su Rn = 256) | PULITO: 0 rilievi — `gstack/23-review-rn256-confermato.md` | PULITO: 0 rilievi — `gstack/revisore-esterno-rn256-confermato.md` | "deciso da Claude, da rivedere" diventa "confermato da Mirco" in `ISA.md` §9, qui, `N4-MEMORIA.md`, `RISULTATI-A4-A2.md` |

