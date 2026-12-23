# Confronto D4, giro 18: gstack `plan-ceo-review` (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 4 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata; sezione 11 saltata (nessuna interfaccia), voce esterna della skill non lanciata (c'è il revisore esterno, `82`), su `19e850ad`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: `prova_casi.sh`, tabelle, crescite rifatte, passo 4 simulato 20.000 volte senza vicoli ciechi.
- NON verificato: misure sull'RTL, compilazioni, clock e area, giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | al passo 5 il margine di B si legge con il clock della v4: con v4 205 MHz e B 235 si dice che B non arriva (0,92) quando arriva (1,01) | ogni strada con il suo clock |
| B1 | passo 5: non dice se l'ordine si risceglie | si rifà il controllo del passo 4 tale e quale |
| B2 | "Piano B" non conta il cambio dopo il passo 5 | aggiunto |
| B3 | fra le soluzioni manca l'altra strada, se arriva | aggiunta |
| B4 | O8 a 320 core: tace che le LUT sono all'86 % | aggiunto |
