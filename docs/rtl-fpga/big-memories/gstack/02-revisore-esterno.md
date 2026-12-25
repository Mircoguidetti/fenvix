# Revisore esterno del piano (un'altra istanza di Claude, nuova a ogni giro: riceve solo i file e la domanda)

| Giro | Critici / alti / medi / bassi | Esito |
| --- | --- | --- |
| 1 | 0 / 1 / 1 / 3 | non pulito; corretti tutti |
| 2 | 0 / 0 / 3 / 0 | **pulito**; corretti tutti nel piano, e riletti dal revisore del codice |

## Giro 1
1. ALTO: "una strada non preparata si ferma" era falso per chi entra da `compila_fpga.prepara` o `fronte.prepara`: il taglio fa accettare la memoria, i pezzi hanno altri nomi e `attach` e `check` lasciano cadere l'immagine senza avviso (provato: la prima lettura dà 0 e non 0x100). **Corretto:** il taglio si chiede; `attach` e `check` si fermano sui pezzi sciolti; prova 2c.
2. MEDIO: `documento.da_sola` non si fermava più per una memoria tagliata con l'immagine. **Corretto.**
3. BASSO: `same.py` non guarda la fase 2 con 1 FPGA, `compila_v2.py` e `programma.py`. **Corretto:** nella prova 6.
4. BASSO: `lr10-program/run_model.cpp` include il modello e usa il numero di core della memoria. **Corretto:** quei campi spariscono, si adatta insieme al modello.
5. BASSO: la prova 1 poteva passare con 2 FPGA senza una sola lettura anticipata della memoria divisa. **Corretto.**

## Giro 2
Il revisore ha scritto un suo prototipo del taglio: 131.072 × 76 bit compila con 1 e 2 FPGA in 20 pezzi, e 12 circuiti a caso con indirizzi ai confini danno 0 differenze dall'interprete.
1. MEDIO: nella corsia `carica4.py` e `verify_program.py` leggono la forma di ieri e non erano fra i file da cambiare. **Corretto:** guardano i pezzi ancora sciolti, e si riunisce alla fine.
2. MEDIO: `same.py` prende di serie `15_init16.sv`, che ha una memoria grande: ieri si fermava, ora compila. **Corretto:** quei circuiti si contano a parte, con l'elenco.
3. MEDIO: quattro prove esistenti chiedono il rifiuto di ieri o il testo che cambia. **Corretto:** prova 6b.
