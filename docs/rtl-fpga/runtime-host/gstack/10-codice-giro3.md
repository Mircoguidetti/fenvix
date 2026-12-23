# Codice del nucleo, giro 3 (23/12/2026, commit c2913fcf)

Skill gstack `review` completa, tutti gli specialisti; revisore esterno nuovo (altra istanza di Claude, solo file e domanda; Codex non c'è).
Voti critici / alti / medi / bassi: **gstack 0 / 0 / 0 / 3 PULITO**, **esterno 0 / 0 / 0 / 4 PULITO**. Solo bassi: corretti, prove rifatte, revisione chiusa senza un altro giro (regola del 22/12). Le correzioni quindi non le ha rilette
un revisore: le controllano le prove e i guasti.

Sezioni della skill non fatte: voce esterna (Codex non c'è, l'ha sostituita il revisore esterno), PR, rete, classi di approvazione (vuole `origin/<base>`).

| Chi, voto | Rilievo (provato) | Correzione |
| --- | --- | --- |
| gstack B1 | un guasto di `json.c` non era né preso né fra i noti | la memoria delle prove può restare finita dopo la prima richiesta fallita; con `[[]]` il guasto si prende |
| gstack B2 | un file di fotografia costruito apposta (2^60 gruppi, programma senza ingressi) teneva `foto_sana` in un giro a vuoto senza fine | il giro si fa solo se i gruppi hanno parole; prova in `prova_limiti` |
| gstack B3, esterno B1 | le righe provate sono 1.410, non 1.397 (il numero era del commit prima) | rimisurate: 1.410 su 1.410 |
| esterno B2 | nessuna prova dice che la memoria finita in coda non entra nella fotografia | aggiunta in `prova_memoria` |
| esterno B3 | nessuna prova fa finire la memoria dove si tengono le costanti dei coni | aggiunta in `prova_programmi` |
| esterno B4 | cinque casi al limite senza prova: voce di memoria oltre 4.095, core oltre 1.023, copia in un'altra FPGA allo stesso posto del padrone, scrittura che va male una volta sola, corsa fino al ciclo 2^64 − 1 | aggiunti tutti (`prova_limiti`, `programmi`, `file_foto`, `confini`) |

Gli otto guasti corrispondenti sono ora in `MIRATI` di `guasti.py`, e le prove li prendono tutti.

**Trovato mentre si correggeva.** `guasti.py` contava come "preso" anche un guasto fermato dal tempo o dal sistema per memoria finita. Con otto prove insieme, più di quante la macchina ne regge, 4 guasti noti sono risultati presi senza
esserlo (rifatti da soli: non presi). Ora il programma distingue i tre casi: chi non finisce si stampa, chi è stato ucciso dal sistema fa uscire con errore.

**Che cosa hanno provato loro e regge (RIPORTATO):** gstack: 22.116 documenti rovinati, 172 casi con la memoria finita per sempre, l'esempio di ISA §8 su una strada sua in C sotto valgrind. Esterno, con strada e riferimento suoi: 1.574
programmi, 26.586 corse, 20.719 depositi, 951 fotografie rimesse in una libreria aperta da capo, 59.903 richieste di memoria fallite, 903 derivati agli estremi. 0 differenze, nessun accesso sbagliato.
