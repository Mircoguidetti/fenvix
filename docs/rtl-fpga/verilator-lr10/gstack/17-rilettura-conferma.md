# 17. Rilettura della conferma: `RISULTATI-KIT.md`, sezione 3, punto 1 (24/12/2026)
Revisore esterno nuovo. Confrontati il testo, `bench.sh` e il commit 2ea5d561. Le corse non sono state rifatte: letti i loro risultati salvati.

**Critici 0, alti 0, medi 0, bassi 1.**

**BASSO: "uguale a quello su tutti i 451.521 cicli" non dice che cosa è uguale.** Sono i 40 segnali dei due bus, non tutto il chip. Prova: `results/lr10-mt-mm_32.txt` dice "451521 cycles ... 40 outputs, 19 of them change"; `lr10-program/RISULTATI.md` dice che su lr10 i registri interni non sono confrontati con Verilator. Basta scrivere "sui 40 segnali dei due bus, in tutti i 451.521 cicli confrontati".

**Tornano:**
- commit di Parendi 46cb8a77, controllato da tutti e due gli script; `mt-mm_32` 0cc13ba3… (impronta rifatta sul file); memoria da 8.192 voci, 64 KiB;
- sorgenti rifatti nei due modi: cambia solo `TestHarness.sv`, dove il lavoro 1 aggiunge un blocco che legge i bus; l'impronta del kit, faf54e0e…, torna;
- ultimo ciclo 451.524; la riga con accessi e impronte è identica a quella attesa da `bench.sh`;
- memoria finale uguale (400aef38…); fine del motore al 453.354, cioè 1.830 cicli dopo, quanto il reset più lungo (ultimo ciclo di reset 1.834 invece di 4);
- 2.862 cicli del motore con un solo seme per FPGA; 2.556 è di un lr10 senza la memoria.

PULITO
