"""Prezzo di listino di MEXT per server (dato NON verificato: 3,99 $ per GB l'anno,
comunicato del 7 aprile 2026 letto solo in un riassunto di ricerca; nessuna seconda fonte).
Cosa si conta: quanto pagherebbe all'anno un server per la memoria gestita da MEXT,
se il prezzo vale per GB di memoria "MEXT" (la parte su flash) o per GB totali.
Non è un numero di mercato: serve solo a confrontare con la nostra stima precedente
(100-300 $ per server l'anno, memo del 10 dicembre)."""
PREZZO = 3.99  # $ per GB l'anno [non verificato]
casi = [("server 512 GB: 256 GB DRAM + 256 GB flash", 256, 512),
        ("server 1.536 GB (brief AMD: 768 DRAM + 768 MEXT)", 768, 1536)]
for nome, gb_flash, gb_totali in casi:
    print(f"{nome}: {PREZZO*gb_flash:,.0f} $/anno se per GB di flash; {PREZZO*gb_totali:,.0f} $/anno se per GB totali")
