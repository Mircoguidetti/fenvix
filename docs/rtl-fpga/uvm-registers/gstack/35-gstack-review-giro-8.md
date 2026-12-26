# gstack `review` completa, giro 8 (25/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- **Verificato leggendo:** le modifiche di `list_binds.py`, `prova_binds.py`, `prova_faults.py` e `PIANO.md` (da `67b4cfc1` a `7cc51d13`); l'unione `a27aeb94` e `ef3cb1ef` in `lab/rtl-fpga/g1-g2`, confrontata con il motore (`fase2/modello/motore.cpp`, `esporta.py`).
- **Verificato con prove:** 16 banchi nuovi su `list_binds.py`, con il guscio vero (cartella `/tmp/rev-gstack-c8/t`); due di questi (`a.sv`, `i.sv`) Verilator stesso non li legge, quindi non provano niente; `genera.py --backdoor` su un chip con `$readmemh` e su un chip con un `bind` nel suo file (tutti e due si fermano con un messaggio).
- **Verificato sui log:** i numeri di `RISULTATI.md` contro `/tmp/w/f6.log`, `/tmp/w/f6/*.log` e `/tmp/w/g13.log`.
- **NON verificato:** `@P5@`, `@P8@`, `@FIN@` (prove in corso; `g13c.log` era vuoto); i conteggi della tabella "Revisioni" contro i rapporti di `gstack/`, che non dovevo leggere; le prove lunghe, non rifatte; la lettura per nome di una memoria riempita da file (il guscio non si genera, è il limite 10).

## Come è stata fatta
Skill gstack `review`, completa, con tutti gli specialisti, in sola lettura e senza altri agenti: ambito e piano, controllo critico, test, manutenzione, sicurezza, prestazioni, affidabilità, contratto dei comandi, migrazione dei dati, stati, semplificazione, controllo trasversale, casi limite, codice condiviso. Saltati: domande, telemetria, aggiornamenti, rete. Codex non è installato. Migrazione dei dati e grafica non hanno niente da guardare qui.

## Rilievi

### 1. MEDIO: un `bind` buono che usa una macro ferma tutto l'elenco
`lab/rtl-fpga/g1-g2/list_binds.py`, righe 370 e 374 (`statement`), chiamata alla riga 407 anche per i `bind` che restano.

Un `bind` che guarda solo le porte, ma con una macro nel testo, per esempio la larghezza:
```
`define WIDTH 8
bind chip lim #(.W(`WIDTH)) on_ports_only(.clk(clk), .q(q));
```
Risultato (`/tmp/rev-gstack-c8/t/p.log`): `line 3: the bind of on_ports_only comes from a macro (...), take it away by hand`, uscita 1, nessun elenco. Con `8` al posto della macro (`p8.log`) il `bind` è `KEPT`, uscita 0. Lo stesso banco con la macro si costruisce sia con il chip sia con il guscio (`p-lint.log`): il `bind` non va tolto.

Succede lo stesso con una macro nelle porte (`d.sv`) e nel nome del chip (prima versione di `o.sv`). È una forma normale nei banchi veri. Non si perde niente in silenzio, quindi non è alto; ma il messaggio consiglia di togliere a mano un'asserzione buona. `PIANO.md` parla solo di un `bind` **dentro** una macro, non di una macro dentro un `bind`. C'era già prima di questa modifica (`67b4cfc1`, riga 329).

Come si sistema: per un `bind` che resta, leggere i nomi dal testo dopo le macro, che lo strumento ha già (`self.statements`); oppure scriverlo nei limiti e cambiare il messaggio ("scrivi il valore al posto della macro").

### 2. BASSO: "quattro volte" sono cinque
`docs/rtl-fpga/uvm-registers/RISULTATI.md`, sezione "Revisioni": dice che il metodo è cambiato "quattro volte, scritte in `PIANO.md`". In `PIANO.md` sono cinque: quattro nella riga 3 (asserzioni del testo contro l'albero, istanze del chip, nomi, regola b) e una nella riga 33 (`--wrapper`). Prova: `grep -no "metodo è cambiato\|etodo cambiato"` dà 5 righe. Non cambia nessuna decisione.

## Cosa ha retto
- **Nessun `bind` perso senza messaggio** nei banchi provati: `bind` in un file incluso due volte con macro diverse, tre `bind` sulla stessa riga, file di Windows con accenti, chip in più file trovati con `-y` e `include`, `bind` in un file dato solo con `-f`, interfacce, package, `generate`, percorsi `tb.dut.a` e `$root`, asserzioni scritte con macro.
- **Unione:** il formato 101 si legge con gli stessi conteggi del motore; guscio e controllo dei nomi caricano il programma con la stessa funzione; con letture anticipate la scrittura di un registro dà un messaggio.
- **Numeri di `RISULTATI.md`:** 55 su 55, 69 guasti (72 righe con i 3 controlli senza guasto), 11 e 14 `bind`, valori e scritture di PicoRV32 e Rocket, 637 registri e 35 memorie, 3 e 15 registri senza nome, P0 e P1 su 5 gusci: tutti uguali ai log.
- **Sicurezza:** comandi lanciati come liste, mai con una shell; nessun segreto nelle modifiche guardate.

## Conto
0 CRITICI, 0 ALTI, 1 MEDIO, 1 BASSO.

**PULITO**
