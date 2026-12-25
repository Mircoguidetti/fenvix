# Consegna: G1-G2 chiuso (24/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- Verificato (MISURATO): le 11 prove di `rifai_g12.sh` passano sul codice finale; il giro 47, completo (gstack `review` con tutte le liste e un revisore esterno nuovo), è pulito: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO scritto come limite. Numeri in `lab/rtl-fpga/g1-g2/RISULTATI.md`, sezione "Rifatto da zero", righe "Chiusura".
- Giri dal 42 al 46: correzioni piccole (da 5 a 30 righe), rilette da un solo revisore nuovo che ha usato anche la lista di gstack. Per questo il giro 47 le ha rilette tutte insieme, con gstack completa e revisore separati.
- NON verificato: il guscio in un simulatore a pagamento (VCS, Xcelium, Questa) o a 4 stati; chip con più clock o reset asincrono (fuori da G1-G2); chip grandi (è G4).

## Che cosa fa
`genera.py` fa da un chip Verilog un modulo con lo stesso nome e le stesse porte: il chip gira nel motore, il banco non cambia. Il banco stampa le stesse righe che con il chip, oppure il guscio non si costruisce o si ferma e dice perché.

## Limiti da sapere
- Casi noti con un valore diverso senza messaggio: un ingresso cambiato con `=` proprio al fronte, e `force` seguito da `release` su due uscite in catena (`docs/rtl-fpga/g3-g4/RISULTATI-g3.md`, limiti 1 e 4); un ingresso cambiato dopo un `#0`, dove è Verilator a sbagliare anche con il chip da solo (limite 8, stesso file); una macro non costante del banco che differisce da quella del chip solo per dove stanno delle virgolette `\"` dentro una stringa (RISULTATI, giri 37-41).
- Con `force` e poi `release` su un'uscita, il valore forzato resta fino al fronte dopo, poi il guscio si ferma.
- Uscite che dipendono dagli ingressi dello stesso ciclo, o da logica dopo i registri: fatte in G3 (`docs/rtl-fpga/g3-g4/CONSEGNA.md`).
- Dopo la chiusura, durante G3, sono stati trovati e corretti due difetti: un'uscita a tre stati che dava 0 senza messaggio, e una riga di cambio mancante al tempo 0 su un'uscita costante. Sono descritti nella consegna di G3 e G4.
- Gli altri limiti sono fermate con il loro messaggio, scritti in RISULTATI giro per giro.

## Comandi
```
cd lab/rtl-fpga/g1-g2
bash rifai_g12.sh /tmp/nuova                # tutto; con dei nomi dopo la cartella, solo quelle prove
bash prova_casi.sh /tmp/casi "^timing_"     # i casi fissi con quel nome
```
Su GitHub Actions: cambiare `github/jobs.txt` sul ramo scritto in `.github/workflows/g1-g2.yml` (oggi `claude/project-thread-wjeslg`).

## Prossimo passo
G3 e G4 sono fatti: vedi `docs/rtl-fpga/g3-g4/CONSEGNA.md`.
