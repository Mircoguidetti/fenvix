# 14 · Review del passaggio a 5.5x (23/12/2026)
**Verdetto: NON PULITO.** Critici 0, alti 0, medi 1, bassi 2. Numeri e testi a 5.5x sono tutti giusti; con il testo a grandezza
normale l'unico difetto è il n. 2. Il medio esce solo con il testo ingrandito sul telefono e nasce dalla correzione della tabella CI.
Skill: gstack `review`, solo rapporto: checklist e liste cross-cutting, testing, maintainability, simplification, performance,
design. Non pertinenti: security, api-contract, data-migration, state-machines. Gate edits: none (`gstack-gate-diff`: 0).
Il revisore esterno è un passo separato.
## Rilievi
**1. MEDIO · `css/site.css:152-155` · testo ingrandito sul telefono: a ogni giro dell'animazione CI la pagina sotto salta.**
Le colonne ora seguono il contenuto: da "0m" a "1h 26m" la terza si allarga, i nomi vanno a capo e la scheda cambia altezza.
- Prova: 320 px al 150%, altezza da 590 a 671 px e ritorno, ogni 12,6 secondi; la sezione "debug" si sposta con lei. Salto: 81 px
  a 320/150%, 93 a 360/175%, 180 a 390/200%, 8 a 390/150%. Zero fino al 140% e al 100%. Prima della modifica (HEAD): zero.
- Correzione: `.tests .t2{min-width:6.2ch}`. Provata: zero salti della tabella in 36 casi (6 larghezze da 320 a 430, dal 115 al
  200%), al 100% non cambia niente. Restano 36 px a 320/150% e 48 a 390/200%: è la riga "All checks have passed" che va a capo.
**2. BASSO · `js/page.js:51,53` · a 4 h i blocchi Fenvix sono vuoti, senza tempo e senza spunta.**
A 5.5x una prova da 4 h dura 44 minuti, il 7,3% della giornata: finisce sotto la soglia dell'8%. A 4x e a 5x la spunta c'era.
- Prova: 4 h, tutte le 148 larghezze da 320 a 1920 px: 8 blocchi vuoti su 8 (a 1920 px sono larghi 77 px, il posto c'è).
- Correzione: nella riga 53 `w < 8` diventa `w < 7` (due volte). Provata da 320 a 1920 px: spunta intera, zero difetti.
**3. BASSO · `css/site.css:124-126` · testo ingrandito dal 150% in su: il tempo nei blocchi può essere tagliato.**
Le soglie sono in px e non crescono con il testo (con `em` non migliora: provato).
- Prova: 390 px al 150%, 15 h: "2 h 44 min" esce di 3 px dal blocco; al 200%, 15-20 h, fino a 33 px. Al 130% e alle 8 h di
  partenza niente. A HEAD era peggio (già dal 115%). L'ora del primo risultato si legge comunque sopra la barra.
- Correzione: `.f>span{min-width:0;overflow:hidden;text-overflow:ellipsis}` (provata: puntini invece del taglio, al 100% nessun
  cambio), oppure lasciarlo scrivendo il motivo.

## Controllato, a posto
- **Resti di 4x o 5x:** nessuno in testi, meta, aria-label, noscript, valori iniziali, `js/`, `css/`. Nel README solo "al posto di 4x".
- **Giornata, 2-24 h:** conto rifatto minuto per minuto, 23 su 23 uguali (corse, primo risultato, testi, lettori di schermo). A 8 h: 10:27, 5 a 1.
- **CI:** 472, 312, 200 diviso 5,5 = 85,8, 56,7, 36,4: 1h 26m, 57m, 36m. "Less than a fifth" è vero (18%).
- **Rilievi di 12, 12b e 13b:** corretti nei casi segnalati. Tabella CI: 12 px fra le colonne a 320 px; nessuna riga accavallata.
  Solo a 320 px al 200% nome e tempo si coprono ancora di 19 px (a HEAD 87): caso estremo, nessun voto.
- **148 larghezze per 23 durate, al 100%:** zero testi tagliati, zero sovrapposti, zero scorrimento laterale, larghezze dei blocchi vere.
- **Animazioni, 7 larghezze al 100%:** numero e testo sempre d'accordo, altezze ferme. Cursore mosso a metà: valori finali giusti.
- **Senza JavaScript:** si legge la frase con 1 h 27 min. Nessun errore JavaScript, anche con il 3D acceso.

Solo Chromium: Safari, Firefox e telefoni veri non provati (testo ingrandito simulato con `text-size-adjust`). Prove in `/tmp/rev14a`.
