#!/usr/bin/env python3
"""U1 - Idea E, correzione NVMe (rilievo U1-9). COSA SI CONTA: di quanto e' cambiato il prezzo della RAM
RISPETTO a quello del disco (SSD/NVMe) negli acquisti OVHcloud. Se il rapporto RAM/disco sale, tenere
in RAM solo i dati caldi (e il resto su disco) vale PIU' di prima, non meno.
Dati [U1023]: indice giugno 2025=100 -> giugno 2026: memoria 604, SSD 323, dischi 148 (r.211);
RAM 6x giugno 2026, 9x settembre 2026 (r.212); "NVMe drives are at 7x", data non indicata (r.216).
Due modi: rapporto dei moltiplicatori e differenza dei logaritmi (NB revisione giro 2, G2-15: e' la stessa
operazione; il secondo modo vero e' U1_ram_nvme_rapporto.awk, altro programma). Caso 0,86x: contraddetto dalla
fonte: nella stessa r.216 "hard drives at 3.5x" contro indice dischi 148 a giugno (r.211), quindi 7x/3,5x NON
sono di giugno; lo tengo solo come caso escluso. Aggiunto 12x (inizio 2027) / 7x."""
import math
casi = (("giugno 2026, indici r.211 (RAM 604 / SSD 323)", 6.04, 3.23),
        ("RAM 9x (settembre) / NVMe 7x (data ignota)", 9.0, 7.0),
        ("RAM 12x (previsione inizio 2027) / NVMe 7x", 12.0, 7.0),
        ("RAM 6x (giugno) / NVMe 7x (ESCLUSO: 7x non e' di giugno, r.211 vs r.216)", 6.0, 7.0))
for nome, ram, ssd in casi:
    r1 = ram / ssd
    r2 = math.exp(math.log(ram) - math.log(ssd))
    print(f"{nome}: rapporto RAM/disco = {r1:.2f}x (secondo modo {r2:.2f}x)")
