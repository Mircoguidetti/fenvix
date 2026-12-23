# Revisore esterno, giro 3: compilatore v4, prima parte (23/12/2026)

**Conto: critici 0, alti 1, medi 2, bassi 1. NON PULITO.**
Nessun programma sbagliato trovato. Il compilatore di oggi fa quello che ho provato del §3; il rilievo alto è sulle prove e su una riga dei risultati.
Ho letto tutti i `.py`, LEGGIMI, piano, risultati e i loro file, il contratto ISA. Non ho letto le altre revisioni in `gstack/`. File di lavoro in `/tmp/rv-c3es`.
I guasti sono messi in una copia (`/tmp/rv-c3es/L/compilatore-v4`, con `muta.sh`), mai nel repo.

## Rilievi

### A1 (ALTO): il rimedio (a) dei registri può non fare niente, e nessuna prova se ne accorge
`registri4.py`, ultime righe di `sistema` (`testa[z.n] = max(0, P.prima[...] - ... )`); `prove.py`, `GUASTI` e `caso_uno`.
- **Guasto:** `testa[z.n] = 0`, cioè nessun `SEND` parte più tardi. Risultato di `prove.py`: `caso`, `mano`, `uguale`, `divisione`, `riparto`, `disco`, `comando` danno
  tutti **TUTTO BENE**, e `caso` scrive ancora "55 rimedio a, SEND ritardati" (2.000 circuiti; senza guasto 115).
- **Conseguenza con i parametri veri** (R 2.048, Rn 256, L 14, `vero.py`: una somma larga 200-400 parole con gli addendi fatti in altri core). Oggi compilano 10 casi su 10,
  6 con il rimedio (a), tutti uguali all'interprete. Col guasto quei 6 sono **rifiutati** ("nessun rimedio per i core [(1, (2, 390, 0))]").
- **Righe dei risultati non vere:** P6 "almeno uno per ogni regola del §3": fra i 45 guasti nessuno tocca il rimedio (a), che è una regola del §3.6. P2 "rimedio (a) in 138": `info['ritardi']` conta i core a cui
  si è *provato* a ritardare. Rifatti i 2.400 circuiti (`contaa.py`): 138 contati, ma **68 compilano anche senza ritardare niente**; il rimedio serve in 70.
- **Lo stesso per il rimedio (b):** tolta da `_gruppi` la regola "insieme chi calcola una parola di stato e chi la legge" (piano §3.6), `caso`, `riparto` e `disco` danno TUTTO BENE (rimedio b da 98 a 72).
- **Correzione:** un caso a mano con R 2.048 e Rn 256 che sta solo col rimedio (a) e uno che sta solo con lo spostamento insieme (devono compilare e girare); i due guasti in `GUASTI` con quelle prove;
  contare (a) solo se un `SEND` è partito dopo per il ritardo, o se senza non compila; correggere le due righe dei risultati.

### M1 (MEDIO): lr10 è confrontato con un chip già riscritto dal compilatore, e i risultati non lo dicono
`esegui_grande.py` (`verita` legge `NOME.lavoro/chip.fnx`), `esegui.py --cartella` (`pezzoP.fnx`), RISULTATI §3 e "Verificato".
- `chip.fnx` e `pezzoP.fnx` li scrive il compilatore **dopo** stato morto, catene di MUX e letture anticipate. Si vede dai numeri: il chip senza stato morto ha 2.415.167 operazioni, quello eseguito 2.462.639.
- **Prova:** in `fronte.prepara`, dopo le catene, ho scambiato i due valori di un `mux` a 32 bit; PicoRV32, F 2. Controllo finale: 0 errori. `esegui_grande.py`: **UGUALE**. `esegui.py --cartella`, le due FPGA: **UGUALE**.
  `esegui.py` contro il chip vero: **DIVERSO** al ciclo 0 (`mem_rdata_q`).
- Quindi per lr10 nessuna delle corse vede un errore in quei passi (per lo stato morto c'è lo sha256 di P4). Vale anche per la corsa a caso del 3x3; il 3x3 dal reset, PicoRV32, il Rocket piccolo e P2 invece partono da prima delle catene.
- **Correzione:** scriverlo fra i "NON verificato" e in §3; oppure confrontare `chip.fnx` con lr10 dopo il solo stato morto, interprete contro interprete, per qualche ciclo (su lr10 le letture anticipate sono 0).

### M2 (MEDIO): la riga di comando può ignorare le opzioni, e le prove passano
`compila4.py`, `main`; `prove.py`, `disco_uno` e `riga_di_comando`; RISULTATI P2.
- **Guasti:** `main` che usa sempre il seme 1, due passi e niente `--sposta`; poi `main` che ignora `--osserva` e `--divisione`. Tutti e due: `comando` e `disco` **TUTTO BENE**.
  Passa anche `divisione_da_file` senza il controllo dell'impronta, chiesto dal piano §3 (`comando`, `disco`, `mano`).
- RISULTATI dice "riga di comando contro strada in memoria (240 circuiti)": quella prova chiama `compila_su_disco`, non la riga di comando.
- Oggi il codice è giusto, provato a mano: `--divisione` dà lo stesso programma, byte per byte, e rifiuta un altro chip o un altro F; `--osserva`, `--anche-un-passo`, `--sposta`, N 5 e toro 5 × 3 sul Rocket girano uguali all'interprete.
- **Correzione:** in `comando` una corsa con tutte le opzioni, guardando `opzioni`, candidati e `tolti.txt` nel rapporto, più una con `--divisione` buona e una di un altro chip; cambiare la frase.

### B1 (BASSO): con un parametro che rifiuta `argparse` il programma vecchio resta
`compila4.py`, `main` (`parse_args` viene prima di `togli_vecchi`). LEGGIMI: "si toglie all'inizio, anche se poi i parametri sono sbagliati".
Prova: compilato `t1/a`, poi la stessa riga con `--passi 3`: uscita 2, e `a.fnxp.json` e `a.fnxp.bin` sono ancora lì. Correzione: scriverlo nel LEGGIMI (l'uscita è già diversa da 0).

## Provato senza trovare errori
- **Circuiti che il generatore delle prove non fa** (`fuzz.py`): 2.532 circuiti (1.816 eseguiti, 550 rifiutati per i registri, 164 con lo stato tutto morto, 2 vuoti), larghezze 1-100 bit, tutte le operazioni tranne le divisioni, F 1-8, tori anche 1 × 3 e 2 × 7, N qualunque da 1 a NX·NY, L 1-20, Rn da 1, memorie mai lette
  o mai scritte, registri che copiano sé stessi. Confronto con il chip di **prima** dello stato morto, 16 cicli, uno su 5 anche sul modello Python: 0 diversi, 0 errori del controllo finale. I 2 vuoti danno un `ValueError`: non esce niente.
- **Due compilazioni con lo stesso nome**, 8 volte: una esce giusta, l'altra si ferma. **Padre ucciso** a 12 istanti fra 0,25 e 0,8 s: mai un programma a metà, nessun processo vivo.
- **`prove.py caso`** con 2.000 circuiti: 1.720 eseguiti, 0 sbagliati.
- **Numeri dei risultati:** tornano VCPL, registri, programmi, semi, tempi e memoria di P7 e P8, la tabella dei passi, 12.631 tolti, P3, 45 guasti; i rapporti salvati sono uguali agli originali; i programmi con e senza `--sposta`
  sul 64 core sono identici; 2.510-2.568 di O8 torna. Il codice del compilatore è quello della corsa di lr10 (sha256 uguali); dopo sono cambiati solo `prove.py` ed `esegui_grande.py`.

**Non provato:** non ho ricompilato lr10 né il 64 core (troppo lunghi): per quelli ho controllato file e log. La tabella dei giri (§4) non l'ho controllata, perché non leggo le altre revisioni.
