#!/usr/bin/env python3
"""U1 - Idea E, correzione NVMe (rilievo U1-9). COSA SI CONTA: di quanto e' cambiato il prezzo della RAM
RISPETTO a quello del disco (SSD/NVMe) negli acquisti OVHcloud. Se il rapporto RAM/disco sale, tenere
in RAM solo i dati caldi (e il resto su disco) vale PIU' di prima, non meno.
Dati [U1023]: indice giugno 2025=100 -> giugno 2026: memoria 604, SSD 323, dischi 148 (r.211);
RAM 6x giugno 2026, 9x settembre 2026 (r.212); "NVMe drives are at 7x", data non indicata (r.216).
Due modi: rapporto dei moltiplicatori e differenza dei logaritmi."""
import math
casi = (("giugno 2026, indici r.211 (RAM 604 / SSD 323)", 6.04, 3.23),
        ("RAM 9x (settembre) / NVMe 7x (data ignota)", 9.0, 7.0),
        ("RAM 6x (giugno) / NVMe 7x (caso peggiore per l'idea)", 6.0, 7.0))
for nome, ram, ssd in casi:
    r1 = ram / ssd
    r2 = math.exp(math.log(ram) - math.log(ssd))
    print(f"{nome}: rapporto RAM/disco = {r1:.2f}x (secondo modo {r2:.2f}x)")
