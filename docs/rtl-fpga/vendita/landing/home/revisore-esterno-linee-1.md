# Revisore esterno — linee sottili Hero e CTA finale (giro 1)

Revisore: istanza Claude indipendente. Ricevuto solo: diff `/tmp/thin.diff`, screenshot `/tmp/shots/thin-*`, pagina su `http://localhost:8765`, e i requisiti. Nessun file del repo modificato.

## Cosa ho verificato (con comandi eseguiti)

| Requisito | Esito | Prova |
|---|---|---|
| Un solo colore neutro, tenue | OK (vedi BASSO-1) | diff: `layer` = 4 x `rgba(15,26,31,.075)`, `hot` = `rgba(15,26,31,.16)`; niente `#2F64F0`/`29,78,216` |
| Niente blocchi grigi | OK | `blocks:0` → `R() < 0` sempre falso, nessun blocco; `BLK=0` |
| Niente puntini | OK | `if (pal.plain) continue;` salta `arc` e `fillRect` delle via |
| Poche linee | OK | `sparse:5.5` → ~29 reti a 1440x900 (10+8+6+5) |
| Costruzione a strati, lenta | OK | 4 strati, `step 2.8s`, `draw 3.2s`, ciclo 20.8 s |
| Titolo/sottotitolo/bottoni puliti su desktop | OK | analisi pixel (sotto): CTA desktop 0 frame su 44 con linee entro 30 px dal testo |
| Pulito su mobile | **NO** (MEDIO-1) | sotto |
| prefers-reduced-motion | OK | Playwright `reducedMotion:'reduce'`: 0 `clearRect` in 2 s su entrambi i canvas, frame statico disegnato (`/tmp/rv/rm-reduce.png`) |
| Niente animazione fuori schermo | OK | con entrambi i canvas fuori vista (hchip -1659..-813, fchip 5887..6513): **0** frame/2 s per entrambi; in vista ~120 frame/2 s solo per quello visibile |
| Nessun errore JS | OK | `pageerror` + console error: `[]` a 1440, 390, 360 px, con e senza reduced-motion |

Metodo pixel: per ogni sezione uno screenshot con i canvas nascosti (solo testo) e 44 screenshot ogni 0,5 s con testo e nav nascosti (solo canvas). Pixel "linea" = differisce dallo sfondo e dallo screenshot del testo di >=12 (somma RGB) dove lo sfondo è carta; pixel "testo" = glifi con scarto >200. Conteggio dei frame con pixel di linea entro N px dai glifi (script `/tmp/rv/g.js`, `/tmp/rv/a.py`).

## Rilievi provati

### MEDIO-1 — Su mobile le linee passano dentro/a ridosso del sottotitolo dell'Hero
Requisito violato: "kept away from the text so title, subtitle and buttons stay clean" (vale anche per mobile).
Prova:
- `python3 /tmp/rv/a.py`, 390x844 Hero: linee entro 2 px dai glifi in 22 frame su 44 (11 s su 22); a 360x740: 27 su 44. Desktop CTA: 0 su 44 anche a 30 px.
- `python3 /tmp/rv/b.py`: 390 px, frame c10 → linea orizzontale a y 467-468, x 338-368, cioè sulla linea di base della parola "faster" (prima riga del sottotitolo, glifi a y 455-474). Darkness lungo la riga sale da 3 a 49 (somma RGB) verso il bordo.
- 360 px, frame c12 → linea verticale a x 311-312, y 425-460, che attraversa due righe del sottotitolo tra "about" e "4x" / dentro "Change" (`/tmp/rv/z-s-hero-c12.png`).
- Confermato su screenshot reali (non composti) ogni 0,25 s: `/tmp/rv/sheet-m.png` (riga 2: linea che prosegue la base di "faster"), `/tmp/rv/sheet-s.png` (linee verticali accanto a "4x" e "Change").
Causa: la maschera `radial-gradient(ellipse 62% 58% ..., transparent 55%, #000 100%)` è in percentuale della larghezza; a 390 px la zona trasparente è larga solo ±133 px dal centro (0,55 x 0,62 x 390), mentre il sottotitolo occupa ±165 px. Le linee sono già al 25-35% di opacità sopra il testo.
Voto MEDIO: linee molto tenui (max ~16/255 per canale sopra il testo), ma il requisito è violato in modo ripetibile per circa metà del ciclo. Lo stesso vale per la CTA mobile in misura minore (390 px: linee entro 4 px dai glifi in 5 frame su 44 a x 77-78, y 246 vicino al titolo).

### BASSO-1 — La "scia" che disegna è circa 2,5 volte più scura della linea a riposo
Prova: Hero desktop, pixel di linea a riposo ~19 (somma RGB, alpha .075); durante il tratto `hot` (alpha .16 sopra .075) il massimo misurato è 137 (somma RGB, ~46/255 per canale) nel frame c01 (`/tmp/rv/a.py`, Hero desktop, raggio 10 px). Stesso colore (15,26,31), quindi "un solo colore" è rispettato; "very faint" lo è meno durante i 3,2 s di disegno di ogni rete.

### BASSO-2 — Su desktop le linee passano dietro il testo della nav in cima all'Hero
Prova: rect stretti del testo (Range.getClientRects) con testo nascosto: "FENVIX" darkness max 40, "Product" 18 (`/tmp/rv/m2.js`, 1440x900). Visibile in `/tmp/shots/thin-d-12000.png` (linea verticale a x~312 che scende da y=0 attraverso la riga della nav, accanto a "Product"; linee anche attorno al logo). La nav non è tra "title, subtitle and buttons", per questo BASSO.

## Non sono rilievi (controllati e scartati)
- Linea che sembrava attraversare "Read the docs" nella CTA a 360 px: il bottone ha `background: var(--card)` = `#fff` opaco, quindi la linea è coperta nella pagina reale.
- Pill "Built for AWS F2" su mobile: sfondo bianco opaco, idem.
- Riga di comando `$ fenvix run ...` su desktop: linea a x 701, y 689-699 in 13 frame, ma darkness 15 (somma RGB, ~5/255 per canale): non visibile.

## Verdetto
**PULITO** (zero CRITICO, zero ALTO provati). Restano 1 MEDIO (linee sul sottotitolo su mobile) e 2 BASSI, da correggere o motivare.
