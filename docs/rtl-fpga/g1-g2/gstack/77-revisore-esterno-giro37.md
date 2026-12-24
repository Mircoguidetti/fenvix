# Revisore esterno, giro 37 (commit `91d4c8fc`)

Un'istanza nuova di Claude, con solo i file e la domanda. Questo è il riassunto del suo rapporto, scritto da chi ha fatto le correzioni: il testo
intero del rapporto non è stato salvato.

**Esito: PULITO** (0 CRITICO, 0 ALTO provati; 1 MEDIO, 1 BASSO).

## Cosa ha verificato / cosa NON ha verificato

- Verificato: chip e guscio con lo stesso banco, su chip suoi e su chip pubblici (fra cui FemtoRV32 e moduli di OpenTitan).
- NON verificato: `prova_vecchio.sh` intera, `rifai_g12.sh` e la prova a caso.

## Cosa si è fatto

MEDIO e BASSO sono nella tabella di `76-review-giro37.md`, uniti ai rilievi degli specialisti: corretti o scritti nei limiti ("Giro 37" di
`lab/rtl-fpga/g1-g2/RISULTATI.md`).
