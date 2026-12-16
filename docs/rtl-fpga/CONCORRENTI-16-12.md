# Concorrenti aggiunti il 16/12/2026: Lotus e FireAxe

Richiesta di Mirco (16/12, 9:29): "aggiungi Lotus". Origine: `debug-e-luce/office-hours-nostra-luce.md` (gstack
`office-hours`, revisore esterno PULITO al giro 2). Questa pagina si aggiunge alla sezione "Concorrenti" di
`PIANO-v3.md`, che il piano v4 richiama (riga 42). Nessun costo nuovo, nessuna fase spostata.

| Concorrente | Metodo | Numeri | Licenza e stato | Punto debole per il cliente |
| --- | --- | --- | --- | --- |
| Lotus (MIT, ISCA 2026) | **stesso metodo nostro**: 2.176 piccoli core su 8 FPGA Alveo U55C, collegate direttamente con fibre ottiche (200 ns tra FPGA) | design Verilog: 116 e 165 kHz contro 4,3 e 2,9 kHz di Verilator parallelo su un server da 128 core, 39,4× di media; più lento di un emulatore stimato a 800 kHz (0,15× e 0,21×) (RIPORTATO, tab. IV, [PDF](https://people.csail.mit.edu/sanchez/papers/2026.lotus.isca.pdf)) | codice aperto (lotus.csail.mit.edu); legge il Verilog con un Verilator **modificato** | serve un sistema proprio da circa 86.000 $ con fibre tra le FPGA; non c'è su AWS; nessuna forma d'onda; non abbiamo verificato chip della taglia di lr10; gli autori scrivono che dal Verilog è "very hard to scale to thousands of cores" |
| FireAxe (Berkeley; ISCA 2024 secondo il rif. [42] di Lotus) | metodo FireSim (chip messo sulla FPGA) diviso su più FPGA, anche in cloud | SoC con 24 core fuori ordine su 5 FPGA; 1,6 MHz con FPGA proprie, 1 MHz su AWS F1 (RIPORTATO dal revisore, [rapporto](https://www2.eecs.berkeley.edu/Pubs/TechRpts/2024/EECS-2024-220.html)) | open source | ore di sintesi a ogni modifica del chip, come FireSim |

Cosa cambia per noi (STIMATO): il metodo non è più un vantaggio tecnico in sé (Lotus lo dimostra su 8 FPGA). Resta da
dimostrare in fase 4: FPGA affittate con scambi attraverso la memoria dell'host (più lenti dei 200 ns di Lotus),
strumenti esterni non modificati, servizio dentro la CI.

Come si confronta in fase 4: Lotus è costruito per U55C con fibre dirette; che non giri su F2 è STIMATO (non
verificato). **A differenza di Parendi, Lotus non pubblica numeri su lr10** (solo Vl-NTT e Vl-Chronos), quindi oggi non
c'è un numero sullo stesso design. Due strade: (a) far girare il nostro motore anche su Vl-NTT e Vl-Chronos, se i
sorgenti sono nel codice aperto di Lotus; (b) compilare lr10 con il compilatore aperto di Lotus sulla nostra macchina,
gratis, per vedere se ci riesce e con quanti core. Nessuna delle due è stimata: va stimata e approvata da Mirco prima
della fase 4. La riga del piano "nessuna ora in più" vale solo per il confronto con i numeri pubblicati.
