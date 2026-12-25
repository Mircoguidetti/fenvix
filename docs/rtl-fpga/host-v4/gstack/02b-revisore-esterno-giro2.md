**Esito: 0 critici, 0 alti, 1 medio, 2 bassi. PULITO.**

# Revisore esterno, giro 2, sul piano H1 (24/12/2026)
File rivisto: `docs/rtl-fpga/host-v4/PIANO.md`. Non ho letto gli altri rapporti di questa cartella. Prove in `/tmp/rev2-ext`, niente cambiato nel repository tranne questo file.

## Rilievi

### M1 (MEDIO): il numero di `/dev/xdma` non è sempre il numero dello slot
**Dove:** §5, "la FPGA numero i è lo slot `slot[i]` … per i registri, per il DMA e per lo scambio"; §1, `aws.c` "fa quello che fa `piattaforma_vera.c`", con una sola differenza dichiarata (gli slot contati di fila).

**Prova:**
- `lab/rtl-fpga/fase3/host/piattaforma_vera.c:62-63` apre `/dev/xdma%d_h2c_0` e `/dev/xdma%d_c2h_0` mettendo lì il numero dello slot.
- Il documento di AWS, `/home/claude/ext/aws-fpga-f3/hdk/docs/XDMA_Install.md:89`, dice: "`<N>` is the driver's device number, **which is not always the FPGA slot number**. Use `fpga_pci_get_dma_device_num()` … to look up the device number for a slot."
- L'SDK di AWS fa proprio così: `sdk/userspace/fpga_libs/fpga_dma/fpga_dma_utils.c:114` cerca il numero prima di comporre il nome, confrontando l'indirizzo PCI (righe 179 e seguenti).

**Che cosa succede:** se i due numeri sono diversi, i registri vanno a una scheda e il DMA a un'altra. È lo stesso guasto che il §5 vuole evitare. Il controllo su 0x0C lo ferma: il contatore della scheda giusta non sale. Quindi non escono valori sbagliati, ma **ogni caricamento fallisce**. Le prove in simulazione non lo vedono, se il finto `/dev/xdma` usa anche lui il numero dello slot: si scoprirebbe sulla F2, a pagamento.

**Perché MEDIO e non ALTO:** l'errore si vede subito e non dà risultati sbagliati; si corregge in poche righe. Quanto spesso i numeri siano diversi su una F2 vera non l'ho verificato: serve la macchina.

**Correzione:** nel §5 scrivere che il numero del dispositivo si chiede con `fpga_pci_get_dma_device_num(FPGA_DMA_XDMA, slot[i], &n)`. Nella prova 3, il caso "uno slot senza scambio davanti" deve avere numeri xdma **diversi** dagli slot.

### B1 (BASSO): nel §4 due regole, prese alla lettera, danno un errore falso
1. **"Ogni FPGA" e "tutte le FPGA" devono voler dire quelle del programma.** Il §5 permette FPGA aperte in più. Dopo il `reset` una FPGA in più ha j = 0 (`fnx4_passo.sv`, ramo `rst`). Con 3 FPGA aperte, un programma da 2 e una corsa di 10 cicli, la fine del §4.4 aspetta j = 10 anche dalla terza, che non parte: scatta il tempo massimo. Se invece si avvia anche la terza, corre senza programma.
2. **Manca la corsa reattiva.** Il §4.2 ferma i gruppi solo con Q copie e 64 cicli. Il nucleo vuole anche che il gruppo k si chieda dopo le uscite di k − 1: `runtime-host/src/run.c`, `give_group`, `if (p->reactive && k != p->outputs)` torna l'errore "the backend asks for a group before giving the outputs of the previous cycle". Con Q = 2 il secondo gruppo parte subito, e la corsa finisce in `FNXRT_EBACKEND`.

**Perché BASSO:** le prove 2 e 3 hanno già tutti e due i casi e li vedono subito; il secondo è scritto anche in `fnx_backend.h`.
**Correzione:** una riga per ognuno nel §4.

### B2 (BASSO): `register_errors` non torna mai a 0
**Dove:** §2, `check` guarda `register_errors`; §3 punto 5, "se non sono 0 si riparte dal punto 1".
**Prova:** in `exchange-shell/host/` quel conto si alza in `exchange_platform.c:39` e `:45`, e si azzera solo con il `memset` di `xs_open`. Né `fnxs_turn_on` né la sequenza di `reset` del §5 lo toccano. Dopo un solo accesso rifiutato, i tre tentativi del caricamento falliscono tutti, e anche quelli dopo, finché non si chiude il programma.
**Perché BASSO:** nell'SDK (`fpga_pci.c`, `fpga_pci_peek`) l'accesso è rifiutato solo se il collegamento o l'indirizzo non sono validi: non è un guasto che passa da solo.
**Correzione:** `check` confronta con il valore letto all'ultimo `reset`, oppure il piano dice che dopo quell'errore si chiude e si riapre.

## Che cosa ho provato: la corsa del §4 sul circuito vero
Ho messo il giro del §4 (consegna solo dopo aver chiesto il gruppo, credito all'arrivo entro 16 cicli, gruppi fino a 64, fine con cicli consegnati, stato e j, errore su ogni lotto inatteso) al posto dell'host di `real_cores.cpp`, in una copia. Sotto ci sono i core v4 e lo scambio in Verilator, senza la shell di AWS. Uscite, parola della fermata e stato finale sono confrontati con il modello C++.

| Prova | Esito |
| --- | --- |
| programmi dei banchi già fatti (`circuits`, `dense`, `starts`, `outputs`, `inputs`, `crashes`), partenze sfalsate fino a 30.000 cicli | 97 giusti, 0 sbagliati (altri 13 non si compilano per queste misure) |
| programmi miei: 2-3 FPGA, alcune senza ingressi o senza uscite, uscite prima degli ingressi, fermata da una FPGA qualunque, Q da 1 a 4, host lento, partenze sfalsate fino a 200.000 cicli, i tre modi | semi 0-169: 170 giusti, 0 blocchi. Semi 200-259: 60 giusti |

- Nei semi 0-169 il credito è stato trattenuto in 51 corse su 680, e in 86 un ciclo era completo prima di chiederne il gruppo: i due casi difficili ci sono davvero. Il ciclo più avanti arrivato era 18 oltre il prossimo da consegnare, dentro il limite di 16 + Q.
- **La prova vede gli errori:** se il credito trattenuto non torna mai, 5 programmi su 40 si bloccano.
- Nel primo lancio 23 programmi su 200 sembravano bloccati. Era il limite di tempo del banco, più corto della partenza sfalsata: con il limite più lungo i semi 0-169 passano tutti. I semi 170-199 non li ho rifatti con il limite nuovo.

## Che cosa ho letto e trovato giusto
- **Crediti:** chi aspetta un credito trattenuto è almeno 16 cicli avanti. I conti non passano 1.024, la coda di `fnxs_host.h` (al più 64 lotti × 4 copie).
- **Fine della corsa:** con V = 1 nessuna uscita del ciclo dopo la fermata parte (`fnx4_passo.sv`, `via`). Quindi "un lotto inatteso è un errore" è giusto. Guardare j oltre allo stato serve davvero.
- **Lotti di ingresso vecchi:** da ferma la FPGA li butta e rende il credito; nella corsa dopo li riconosce dal numero di corsa (`fnx4_consegna.sv`). Il ripristino senza caricamento, come fa il nucleo, va bene.
- **`reset`:** l'ordine è quello di `SCAMBIO.md` regola 7 e di `RISULTATI.md` §3. L'errore 0x08 si pulisce dopo il `rst`, e gli anelli si azzerano dopo 1 ms.
- **Tempo massimo:** stato, j e t si leggono anche in corsa senza accendere errori (`cmd_vietato` in `fnx4_macchina.sv`).
- **Contatore 0x0C:** conta solo le parole intere scritte con il DMA, come dice il piano.
- **Prova 4:** l'anello pieno si ottiene solo con 512 righe, ed E2 l'ha già fatto. Con il programma host di H1 bisogna fermare l'host dentro una funzione del banco o farlo morire, perché da solo svuota sempre.
- **Prove di chiusura:** i nove punti dell'incarico ci sono tutti.

## Che cosa non ho verificato
La shell vera e la F2; la sequenza di `reset` del piano (letta, non eseguita: E2 ha provato la sua); il caricatore in C, che non c'è ancora.
