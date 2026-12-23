# 08 · Design review: il chip che si costruisce

**Verdetto: NON PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 0 BASSI. Il MEDIO si corregge con una riga di CSS, già provata.

- **Cosa ho rivisto:** le modifiche non ancora salvate in git (`index.html`, `css/site.css`, `js/chip.js`, `js/track.js`, `img/base.webp`, `README.md`).
- **Metodo:** skill gstack `design-review` con `craft-audit` e `motion-review`, solo rapporto. Saltati avvio, telemetria e correzioni. Nessun file della pagina è stato toccato.
- **Revisore esterno:** non lanciato da questo giro. Serve a parte, come chiede `CLAUDE.md`.
- **Tempi:** qui il 3D è lento, quindi ho mandato avanti a mano l'orologio della pagina, a passi di 0,1 s. La fluidità su un computer o un telefono vero **non l'ho verificata**.
- Script e immagini in `/tmp/rev7`.

## MEDIO

### M1. La base nera lampeggia di grigio appena parte il 3D
- **Dove:** `css/site.css:90-96` (`#chip`, `#poster` e `.stage.on #poster`).
- **Cosa succede:** l'immagine ferma svanisce mentre il 3D appare, tutti e due in 0,4 s. A metà strada nessuno dei due è pieno e si vede il bianco sotto. Il meccanismo c'era già, ma ora l'immagine è una grande base nera e il lampo si nota. È la prima cosa che si muove, a ogni caricamento.
- **Prova:** colore al centro della base, con le due transizioni fermate a tempi precisi. È uguale a 1440x900 e a 390x844.

| Momento | Colore (rosso, verde, blu) |
|---|---|
| prima | 19, 28, 32 |
| 0,1 s | **75, 82, 86** |
| 0,2 s | 57, 64, 67 |
| 0,3 s | 29, 37, 41 |
| 0,4 s | 19, 28, 32 |

  Immagini: `fade_1440_pre.png`, `fade_1440_100.png`, `fade_1440_200.png`.
- **Correzione:** l'immagine resta piena finché il 3D non l'ha coperta, poi sparisce.
  ```css
  .stage.on #poster{opacity:0;transition:opacity 0s .4s}
  ```
- **Correzione provata** nel browser, senza toccare il file: il centro resta fra 18, 27, 31 e 19, 28, 32 per tutto il passaggio. Quando l'immagine sparisce resta un piccolo cambio su bordi e ombre: a 1440x900 lo 0,3% dei pixel della pagina. Oggi a 0,1 s ne cambia il 15%.

## Controllato e a posto

**Costruzione** a 1440x900, 1920x1080, 768x1024, 390x844 e 844x390
- L'ordine è quello voluto: base, bordi, cache, 64 core a onda, blocchi blu, poi l'onda di lavoro.
- I blocchi non passano mai sul titolo né sui pulsanti, e non finiscono sotto il menu.
- In alto nessun blocco è tagliato: nei fotogrammi guardati (circa uno ogni 0,2 s) il chip sale al massimo di 11 px. A destra, a 1440 e 1920, il chip esce dallo schermo come da finito.
- Titolo e pulsanti si leggono subito.
- Passaggio dalla costruzione al chip finito: nessuna differenza misurata. Anche l'onda di lavoro parte senza scatti.
- A 844x390 il chip è sotto la prima schermata: la costruzione aspetta e parte quando ci si arriva scorrendo.

**Scorrimento**
- Scendendo durante la costruzione, questa accelera e finisce entro l'atto 1. Tornando su non si ripete.
- Saltando a `#pricing` a metà costruzione e poi risalendo all'atto 4, la costruzione finisce in circa 0,2 s, senza immagini rotte.
- Aprendo la pagina su `#how`, il 3D parte con il chip già fatto. Finché non è caricato si vede la base nuda.
- Aprendo su `#pricing` e risalendo dagli atti, il chip è già fatto. Se invece si salta direttamente in cima, la costruzione si vede lì per la prima volta: è coerente con "una volta per caricamento".

**Pulsanti della hero**, 15 larghezze da 320 a 1920 px
- Alti 54 px, testo mai tagliato, nessuno scorrimento orizzontale. Uno sotto l'altro fino a 600 px, affiancati da 601.
- "Read the docs" porta a `#ci` e ha il contorno blu quando ci si arriva da tastiera.

**Atto 1 senza etichette:** pulito, nessun resto nel codice.

**Casi particolari**

| Caso | Risultato |
|---|---|
| "Riduci movimento" (1440, 390) | chip già finito, sia prima sia dopo il 3D; la base nuda non viene nemmeno scaricata |
| Senza WebGL (1440, 390) | immagine del chip finito, nessun errore di pagina |
| `chip.js` non si carica | immagine del chip finito |
| Senza JavaScript (1440) | immagine del chip finito |

**Controllo automatico gstack (`gstack-design-lint`)**
- Segnala 400 ms su `#chip`: è la dissolvenza di M1.
- Segnala due pulsanti pieni nella hero: falso, "Read the docs" ha solo il bordo.
- Gli altri avvisi non riguardano queste modifiche: bianco puro (scelto dal fondatore), spaziature, lunghezza dei testi, cursore della sezione velocità, "4x faster" senza fonte accanto.

## Non controllato
- Perdita e ripristino del contesto WebGL durante la costruzione.
- Movimento del mouse durante la costruzione.
- Telefoni e computer veri.
