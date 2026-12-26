# Revisore esterno, giro 2 sul codice: 25/12/2026

Un'altra istanza di Claude, nuova: solo i file e la domanda. Contano solo i rilievi provati. **Esito: 1 critico, 3 alti, 0 medi, 3 bassi. Non pulito.** I numeri del rapporto (ciclo, scambio tollerato, limite, ciclo con un banco che risponde) sono risultati veri in tutte le sue prove.

| Voto | Rilievo | Che cosa ho fatto |
| --- | --- | --- |
| CRITICO | la cartella di lavoro (`--work`) riusa file che non valgono più: una compilazione fermata a metà, un compilatore cambiato, un nome relativo. Il programma che esce può essere quello di un altro chip | `work_folder.py`: ogni file dice da che cosa è nato (chip, divisione, opzioni, **tutti** i sorgenti che il compilatore può caricare) e ha la sua impronta; l'indice sparisce prima di rifare i file. Un file cambiato da altri è un errore |
| ALTO | nessuna prova guardava quella cartella | prova `files`: due chip nella stessa cartella, una compilazione fermata a metà, cartella con nome relativo e spostata, sorgenti cambiati, un file rovinato. È nei guasti, con 5 guasti suoi |
| ALTO | un compilatore che rifiuta un programma corto, o che allunga il ciclo di 7 volte, passa tutte le prove | in `rules` ci sono circuiti con il ciclo **scritto a mano** (32 e 58 cicli), e nelle prove a caso un rifiuto inatteso ora è un errore |
| ALTO | con le letture anticipate, un host che scrive i registri a mano ottiene altri valori, e niente lo dice | il rapporto lo scrive in `warnings`, e la prova lo chiede |
| BASSO | "zero pause dopo il primo ciclo" (M2) non è vero con ingressi a flusso e FPGA in catena: si perde una volta circa uno scambio, poi il passo è giusto | frase corretta nel piano |
| BASSO | opzioni senza controllo (trasporto negativo, 0 processi, file di divisione sbagliato) | errori con un messaggio |
| BASSO | `run_chip.py` con memorie già piene dava un errore incomprensibile | rifiuto con un messaggio |

Un suo sospetto era vero: `faults.py` contava come "visto" anche una prova che non finisce, e `--first-only` si bloccava all'uscita. Ora si contano a parte, e nessuno è permesso.
