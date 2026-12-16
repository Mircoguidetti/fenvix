# Concorrenti aggiunti il 16/12/2026: Lotus e FireAxe

Richiesta di Mirco (16/12, 9:29): "aggiungi Lotus". Origine: `debug-e-luce/office-hours-nostra-luce.md` (gstack
`office-hours`, revisore esterno PULITO al giro 2). Questa pagina si aggiunge alla sezione "Concorrenti" di
`PIANO-v3.md`, che il piano v4 richiama (riga 42). Nessun costo nuovo, nessuna fase spostata.

| Concorrente | Metodo | Numeri | Licenza e stato | Punto debole per il cliente |
| --- | --- | --- | --- | --- |
| Lotus (MIT, ISCA 2026) | **stesso metodo nostro**: 2.176 piccoli core su 8 FPGA Alveo U55C, collegate direttamente con fibre ottiche (200 ns tra FPGA) | design Verilog: 116 e 165 kHz contro 4,3 e 2,9 kHz di Verilator parallelo su un server da 128 core, 39,4× di media; più lento di un emulatore stimato a 800 kHz (0,15× e 0,21×) (RIPORTATO, tab. IV, [PDF](https://people.csail.mit.edu/sanchez/papers/2026.lotus.isca.pdf)) | codice aperto (lotus.csail.mit.edu); legge il Verilog con un Verilator **modificato** | serve un sistema proprio da circa 86.000 $ con fibre tra le FPGA; non c'è su AWS; nessuna forma d'onda; non abbiamo verificato chip della taglia di lr10 |
| FireAxe (Berkeley, ISCA 2024) | metodo FireSim (chip messo sulla FPGA) diviso su più FPGA, anche in cloud | SoC con 24 core fuori ordine su 5 FPGA (RIPORTATO dal revisore, [rapporto](https://www2.eecs.berkeley.edu/Pubs/TechRpts/2024/EECS-2024-220.html)) | open source | ore di sintesi a ogni modifica del chip, come FireSim |

Cosa cambia per noi (STIMATO): il metodo non è più un vantaggio tecnico in sé (Lotus lo dimostra su 8 FPGA). Resta da
dimostrare in fase 4: FPGA affittate con scambi attraverso la memoria dell'host (più lenti dei 200 ns di Lotus),
strumenti esterni non modificati, servizio dentro la CI.

Come si confronta in fase 4: Lotus non gira su F2 (servono U55C e fibre dirette), quindi si confronta come Parendi,
con i numeri pubblicati, accanto ai nostri. Prima di farlo va controllato se il codice aperto di Lotus permette di
compilare lr10 gratis sulla nostra macchina per contare i core che servirebbero (non verificato).
