# Numeri della sintesi di prova del core v4 (24/12/2026)

**Tutti RIPORTATI da 4 screenshot di Mirco, non dal file.** Il file intero (`righe-i-0ee7270495d3c255b.txt`) è sul computer di Mirco. Quando arriva, si legge con `python3 regola.py --corsa FILE` in `lab/rtl-fpga/core-v4-shell/` e questa pagina si corregge o si conferma. Gli stessi numeri, per i programmi, sono in `lab/rtl-fpga/lavori-lanciabili/synthesis_numbers.csv`.

Corsa: cartella `fnx-v4-20261224-111539`, commit e32130cb (RIPORTATO dal coordinatore), 64 core, 61 minuti, 0 errori, 148 righe su 148, impronta 030547e067dc. Circuito collegato tutto. Macchine accese, allarmi e dischi rimasti: 0.

## Clock
| Pezzo | MHz |
| --- | --- |
| Quello che ha solo la v4 (S) | 238,4 |
| Pezzi che ci sono già nel core di oggi | **229,9**, il più lento |
| Raccolta e consegna | 232,9 |
| Porta dell'host e resto | 230,5 |

- **Regola:** 100,00 %, conto severo 103,70 %, risposta "si tiene il core v4". Rifatta qui con `regola.py 238.4 229.9 232.9 230.5`: stesso esito. È la lettura con i quattro numeri, non quella ufficiale con il file.
- **250 MHz non ci sono ancora:** mancano 0,349 ns su 4 (post_route). Prima dell'instradamento: −0,345 post_opt, −0,398 post_phy_opt, −0,623 post_place.
- Accanto alla riga dell'host il programma ha scritto "il generale ne ha uno peggiore: vale quello": 230,5 è già il valore peggiore dei due.

## Spazio della parte nostra (util_cl)
| Risorsa | Usate | Libere per noi | % |
| --- | --- | --- | --- |
| LUT | 126.995 | 1.034.432 | 12,28 |
| di cui LUT come memoria | 29.170 | 474.024 | 6,15 |
| Registri | 55.839 | 2.068.864 | 2,70 |
| **Block RAM** (blocchi da 36 Kb) | **833** | **1.644** | **50,67** |
| URAM | 71 | 800 | 8,88 |
| DSP | 64 | 7.320 | 0,87 |

Prima dell'innesto nella shell (util_synth): 124.901 LUT, 55.905 registri, 833 Block RAM, 71 URAM, 64 DSP.

## Pezzo per pezzo (util_pezzi)
| Pezzo | LUT | Registri | RAMB36 | RAMB18 | URAM | DSP |
| --- | --- | --- | --- | --- | --- | --- |
| Macchina intera con l'anello (`u_m`) | 121.842 | 53.763 | 705 | 256 | 71 | 64 |
| Macchina v4 (`u_m4`) | 121.076 | 52.747 | 705 | 256 | 71 | 64 |
| Un core (`g_core[0].u_core`) | 1.560 | 423 | 11 | 3 | 1 | 1 |
| di cui banco dei registri | 825 | 70 | 4 | 0 | 0 | 0 |
| di cui ALU | 131 | 0 | 0 | 0 | 0 | 1 |
| Consegna | 9.218 | 5.099 | 0 | 32 | 4 | 0 |
| Raccolta | 8.178 | 3.059 | 0 | 32 | 3 | 0 |
| Passo | 1.529 | 888 | 0 | 0 | 0 | 0 |
| Anello (solo per la prova) | 483 | 783 | 0 | 0 | 0 | 0 |

**I conti tornano** (`speed_synthesis.py`): 705 + 256/2 = 833 Block RAM; 64 core × 11 + 1 = 705; 64 × 3 + 32 + 32 = 256; 64 + 4 + 3 = 71 URAM; le percentuali sono quelle degli screenshot; 0,349 ns di ritardo danno 229,9 MHz. Un numero copiato male in queste somme si sarebbe visto.
**Che cosa non si vede dagli screenshot:** da dove a dove va il percorso più lento, e quale delle due memorie grandi di ogni core (programma o dati) è già in una URAM.
