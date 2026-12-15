# gstack plan-eng-review: come si guida il confronto (decisione O1)

- Skill: gstack `plan-eng-review`, bersaglio: S6 di `PROGETTO-fase1.md` (confronto con Verilator), prima di scrivere
  il banco. Decisione "deciso da Claude, da rivedere".

## Problema

S6 dice: banco C++ attorno a Verilator e interprete Python, con "la stessa regola nei due lati" per la memoria
esterna di PicoRV32. Scrivere la stessa regola due volte (C++ e Python) è il red flag 8 di gstack ("hand-synced list"):
una piccola differenza tra i due banchi farebbe vedere differenze che non sono del convertitore, o le nasconderebbe.

## Due forme

- Forma A (S6 com'è): due banchi, uno C++ e uno Python, con la stessa specifica scritta a mano due volte.
- Forma B (scelta): un solo banco in Python che guida tutti e due i simulatori attraverso la stessa interfaccia
  (`imposta(ingressi)`, `valuta()` → uscite, `fronte()`, `stato()` → registri e memorie per nome). Il lato Verilator è
  una piccola libreria C++ nostra (modello Verilator non modificato + VPI per leggere lo stato) caricata con `ctypes`.
- Profondità: B nasconde le differenze tra i due simulatori dietro 4 funzioni; la regola del banco esiste una volta.

## Tempi del ciclo (scritti una volta, uguali per i due lati)

Ciclo k: (1) il banco mette gli ingressi I_k (calcolati solo da quello che ha visto ai cicli prima: memoria con
risposta al ciclo dopo, nessun anello combinatorio tra banco e chip); (2) clock basso, valuta: si leggono le uscite
O_k = f(S_k, I_k); (3) fronte di salita: lo stato passa a S_{k+1}; (4) si leggono registri e memorie. Il confronto
usa O_k e S_{k+1} a ogni ciclo, con l'hash dello stato.

## Sezioni 1-4

- Architettura: un punto unico di verità per il banco; confine `ctypes` piccolo (stringhe esadecimali per valori di
  qualsiasi larghezza).
- Qualità: la libreria C++ non contiene logica del banco, solo accesso al modello.
- Test: lo stesso banco su un circuito minimo (contatore) dà lo stesso hash nei due lati prima di PicoRV32.
- Prestazioni: chiamata `ctypes` + VPI per ciclo: centinaia di segnali per ciclo, adatto a 10^4-10^5 cicli su
  PicoRV32 (STIMATO, da misurare).

## Completion summary

1 decisione (O1, forma B). Unresolved: 0. La verifica esterna è quella del codice del banco (review + revisore).
