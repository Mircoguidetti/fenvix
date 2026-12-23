# 09 · Secondo giro di revisione: il chip che si costruisce (23/12/2026)

**Verdetto: PULITO.** CRITICI 0, ALTI 0, MEDI 0, BASSI 1 (una frase del README).

- **Cosa ho rivisto:** solo le correzioni ai rilievi di `08` e `08b`, e se hanno rotto altro. Nessun file della pagina è stato toccato.
- **Metodo:** criteri della skill gstack `design-review`, solo rapporto, giro stretto. Pagina vera su `localhost:8101`, Chromium con 3D via software.
- Script e immagini in `/tmp/rev9`.

## Stato dei rilievi del primo giro

| Rilievo | Stato | Prova |
|---|---|---|
| 08 M1, base che lampeggia di grigio | **Corretto** | tabella sotto |
| 08b 1, contesto WebGL perso durante la costruzione | **Corretto** | perso a `built` 0,55-0,65: appare `chip.webp`. Dopo il ripristino `built` non scende mai sotto 2, a 1000x640 e 390x844; il 3D torna visibile e continua a disegnare |
| 08b 2, `chip.webp` che non si scarica | **Corretto** | bloccata + contesto perso, e 404 + niente WebGL: resta `base.webp` (larga 1100 px, piena), non il vuoto |
| 08b 3, `base.webp` scaricata senza JavaScript | Accettato così | non riprovato |
| 08b 4, frase del README | **Corretto in parte** | vedi BASSO 1 |

**M1:** colore al centro della base, con le transizioni della pagina ferme a tempi precisi.

| Momento | 1440x900 | 390x844 | Pixel della pagina cambiati (1440 / 390) |
|---|---|---|---|
| prima | 19, 28, 32 | 19, 28, 32 | - |
| 0,05 s | 18, 27, 31 | 18, 27, 31 | 0,05% / 0,09% |
| 0,1 s (prima della correzione: 75, 82, 86) | 18, 27, 32 | 18, 27, 32 | 0,12% / 0,19% |
| 0,2 s | 18, 27, 31 | 18, 27, 31 | 0,49% / 0,52% |
| 0,399 s | 18, 27, 31 | 18, 27, 31 | 0,53% / 0,59% |
| fine | 19, 28, 32 | 19, 28, 32 | 0,15% / 0,33% |

## Rilievo nuovo

### BASSO 1. README: "se la pagina si apre più in basso il chip è già pronto" non vale sempre
- Dove: `README.md:43`.
- Prova: aprendo su `#how` il chip è già pronto (`built` = 2 dal primo fotogramma). Aprendo su `#ci` e saltando in cima,
  la costruzione parte lì (`built` da -0,25 a 2,05). Il comportamento va bene, è solo la frase.
- Correzione: "se la pagina si apre più in basso, sul chip già aperto, il chip è già pronto".

## Le correzioni non hanno rotto altro

| Caso | Risultato |
|---|---|
| Apertura normale, 1440x900 e 390x844 | `built` sale fino a 2,05 senza tornare indietro, poi l'onda di lavoro si muove (due schermate a circa 0,7 s sono diverse nella zona del chip) |
| Senza WebGL, 1440x900 | chip finito (`chip.webp`) |
| three.js 404, 390x844 | chip finito (`chip.webp`) |
| three.js bloccato + "riduci movimento" | chip finito (`chip.webp`) |
| "Riduci movimento", 1440x900 | 3D attivo con il chip già costruito, console vuota |
| Console | nessun errore nell'apertura normale (solo avvisi del 3D via software, dovuti alla prova). Con i guasti provocati: solo il messaggio di three.js senza WebGL e i file bloccati |

## Non verificato
- Fluidità su computer e telefoni veri: qui il 3D gira via software.
