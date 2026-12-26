# Revisore esterno sul piano del circuito della corsia: 26/12/2026

Un'altra istanza di Claude, nuova: solo i file e la domanda. **Esito: "non pulito", 0 critici, 1 alto, 6 medi, 6 bassi**, tutti corretti nel piano.

| Voto | Rilievo | Che cosa ho fatto |
| --- | --- | --- |
| ALTO | un programma senza corsia, caricato dopo uno con la corsia, lascia attivo quello vecchio: i suoi `SEND` scrivono nei core senza errore | lunghezze a 0 con il reset e scritte sempre dal caricatore; prova in T4 |
| MEDIO | gli errori della corsia non erano nel piano | §3.1 |
| MEDIO | con le maschere già in testa, la lettura dell'host si mescola con la prima istruzione | maschere spente a motore fermo |
| MEDIO | uno stadio in più prima della testa rompe la partenza con `NPREP` = 4 | scritto nella regola 2 |
| MEDIO | "esattamente i cicli dell'interprete" non era provato, e la pausa cambia sulle FPGA senza corsia | regola riscritta, confronto dei cicli con e senza corsia |
| MEDIO | elenco dei file della CL incompleto | §3.3 |
| MEDIO | con `LANE` = 0 la rete resta uguale, ma impronte e guasti di altri lavori cercano il testo di quei file | `fnx4_passo.sv` non si tocca più; T0 rifà quelle prove |
| BASSO | scolo: guasto senza effetto; Sc < 4 nei programmi a caso; banco con `HR` = 0; massimo 2.047 core; Block RAM al 90%; che cosa vuol dire passare la regola del clock | corretti |

Controllati da lui dal Verilog e giusti: i tempi dei due incroci, la coda degli `XSEND` anche con L = 5 e Lf = 4, la pausa, la risposta dell'host in 7 cicli, la raccolta con un core in più.
