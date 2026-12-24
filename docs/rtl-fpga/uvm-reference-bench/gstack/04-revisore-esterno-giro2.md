# Revisore esterno, piano, giro 2 (24/12/2026)
Un'altra istanza di Claude, con solo i file e la domanda. Ha provato la disposizione dei blocchi del piano sul 3×3.

**Esito: NON PULITO. 0 CRITICO, 1 ALTO, 1 MEDIO, 0 BASSO.**
- **ALTO.** Il controllo 5 dà falsi errori sul chip giusto: un core che ha finito sta fermo ad aspettare il più lento. Cicli fermi: 2.330 con 7 giri, 5.244 con 14, 8.997 con 28; crescono con la durata, quindi una finestra più larga non basta.
- **MEDIO.** Con 97 core la zona privata non riempie le cache: 20 blocchi per core, uno per gruppo, contro 4 posti. Con quella disposizione 3 core su 6 non restituiscono niente (0 `Release`).

Verificato e giusto: L2 da 64 KiB nei tre chip, 6, 22 e 97 core, risultati su mmio nel primo KiB, prove di chiusura tutte coperte.
