# Revisore esterno, giro 1: lr10 nel FNX-IR (22/12/2026)

**Esito: PULITO.** CRITICO 0, ALTO 0, MEDIO 2, BASSO 2.

Rivisti: tutti i file di `lab/rtl-fpga/lr10-fnxir/` e `RISULTATI-LR10.md`, in sola lettura. Esclusi, perché ancora in corso: i punti
`@@...@@`, la tabella del §4 e i VCPL a 266 core. I programmi delle prove, scritti da capo, stanno in `/tmp/rev1-esterno/` (cartella
temporanea).

## Da correggere

**M1. MEDIO. `RISULTATI-LR10.md` §2, "Conseguenza per altri", e §6 punto 5.** Il documento dice che il 3.889 del 6 core è
probabilmente troppo alto per via del passo `--hw-aggregate-to-comb`, e di rifarlo "con il passo tolto". Sul 6 core la causa non è
quella.
- Prova (`camw1.py`: `catene_mux`, `legalizza`, `bilancia`, poi la catena più lunga di istruzioni dipendenti verso un registro):

  | FNX-IR del 3x3 | Catena più lunga | Dove finisce |
  | --- | --- | --- |
  | `/tmp/lr/3x3-vecchio` (con il passo) | 204 istruzioni | `noc/debug_sa_stall_ctr` |
  | `/tmp/lr/3x3b` (senza il passo) | 204 istruzioni | `noc/debug_sa_stall_ctr` |
  | `/tmp/lr/3x3m` (senza stato morto) | 106 istruzioni | `vc_allocator/mask` |

- `3x3-vecchio` è proprio il file del 3.889: il suo sha256 comincia con `8a42bc609cba2f08`, come in
  `luce-giro4/latenza/risultati/L_brocket6.json`. Lì il VCPL è fermato dal cammino (3.871), non dal carico (1.485).
- La catena dei contatori di debug è uguale con e senza il passo. Togliere solo il passo non la accorcia; togliere lo stato morto sì.
- Correzione: scrivere che il 3.889 va rifatto **senza lo stato morto**, e che il solo passo tolto non accorcia la catena più lunga.
  Per i Rocket a 1 core non l'ho controllato.

**M2. MEDIO. `RISULTATI-LR10.md`, "Limiti della conversione", e §3 ("lo stato che nessuno può vedere", "Il prezzo").** Manca un limite:
i controlli e le stampe del Verilog restano fuori dal FNX-IR.
- Prova: `cat /tmp/lr/10x10/src/*.sv | grep -c '\$fatal'` dà 3.713; con `'\$fwrite'` dà 933. Il FNX-IR ha solo 20 uscite, tutte porte
  `mem_tl` e `mmio_tl`.
- Una parte dello stato tolto nel Verilog si vede: `Router.sv` stampa `debug_tsc` e `util_ctr` (`$fwrite "nocsample ..."`), e
  `togli-morti-10x10.txt` li elenca fra i tolti.
- Il confronto con Parendi resta alla pari: il suo `workloads/medium/rocket/Makefile` usa anche lui `PRINTF_COND=0`, `STOP_COND=0`
  e `ASSERT_VERBOSE_COND=0`.
- Per il cliente conta: in CI un test spesso si ferma proprio su un `$fatal`.
- Correzione: aggiungere il limite, e scrivere "che non arriva alle uscite del chip (stampe e `$fatal` esclusi)" al posto di
  "che nessuno può vedere".

**B1. BASSO. `RISULTATI-LR10.md` §3, "da lì vengono l'85% del traffico".** L'85% è quanto riceve la FPGA 0 (18.806 parole su 22.233),
non quanto viene dai due contatori.
- Prova (`abl.py` su `/tmp/lr/10x10/pezzi/p0.fnx`, stessa divisione): senza i due contatori la FPGA 0 legge ancora 4.156 parole. Ai
  contatori da soli vanno 14.650 parole, il 66% del totale.
- Correzione: "circa due terzi del traffico (14.650 parole su 22.233)". La conclusione non cambia.

**B2. BASSO. `RISULTATI-LR10.md` §3, riga "Il minimo possibile senza comprimere" (7.672), e §4, "circa 3.200 parole".** 7.672 non è il
minimo: conta anche bit che nessuno legge.
- Prova (`nl2.py` su `p0.fnx`): delle 18.806 parole che arrivano alla FPGA 0, 3.206 non sono lette da nessuna istruzione. Sono 44.894
  bit, cioè 2.806 parole piene. Senza, il minimo scende a circa 4.866 e le parole scambiate da 22.233 a 19.027.
- Tutte e 3.206 vengono da registri `anticipa/...`, cioè dalle letture anticipate che aggiunge il nostro compilatore, non dal chip.
- Nella versione senza stato morto il problema non c'è sulla FPGA 5 (0 parole non lette su 928) e le letture anticipate sono 0.
- Correzione: chiamarlo "minimo contando i registri interi" e scrivere da dove vengono le 3.206 parole.

## Confermati (rifatti da me)

- **Operazioni, registri, memorie:** 2.454.447 / 184.767 / 9.770. Dopo aver tolto lo stato morto: 2.415.167 / 172.138 / 9.768
  (`raggiungi.py`, senza `fnx.py`).
- **`togli_morti.py` non cambia il chip:** sul 3x3, 8 stati a caso per 3 cicli, 318.408 confronti fra uscite, registri e memorie
  rimasti, 0 diversi (`morti.py`).
- **Traffico:** 17.083 valori e 22.233 parole; 2.399 valori e 3.239 parole. Lettore più carico 37.824 byte (FPGA 0, 85%) e 2.112 byte
  (FPGA 5, 29%). Ricalcolati dai due `.tsv.xz`.
- **t_x e margini:** `matrice_otto.sh` ridà 0,19-0,25 con VCPL 31.918, e 6,38 e 6,14 µs nel caso pesante senza stato morto.
- **La fila di somme:** nel pezzo della FPGA 0 ci sono 833 `add` in fila verso `debug_sa_stall_ctr` e 435 verso `debug_va_stall_ctr`; in
  istruzioni 1.716 e 938, contro 101 del registro che viene dopo. A 14 cicli l'una sono almeno 24.024 cicli: la fila è la parte più grande del VCPL di 31.918. In `NoC.sv` i due registri servono solo a
  se stessi e a `debug_any_stall_ctr`, che nessuno legge.
- **La FPGA 0 che si ferma:** `calendario.py` r. 170 mette davvero nel primo core gli ingressi che nessuno legge.
- **Memorie contro N4:** 5.592 uguali su 5.600; le 8 che mancano fanno 698 bit. In `TLBToNoC.sv` il `valid` della coda è fisso a 0.
- **Memorie sciolte dal passo:** 60 sul 3x3 (banchi dei registri dei core, code della rete, liste della L2).
- **Confronto con Verilator:** le somme tornano con `prova-verilator-3x3.txt` (4.316.202 confronti, 4.398 saltati, 3 guasti visti su 8).
  Le corse non le ho rifatte.
- **Altri numeri:** 45% (15.694 su 34.865), stima 115.794, 8,15 porte per operazione, 1.153 e 959 operazioni per core, circa 13% fra i
  semi del 64 core. Il convertitore di oggi si ferma sulle memorie `*_combMem`, come scritto.

## Aperti

- **Quanto scende il 3.889.** Lo decide una compilazione a k 256 e 1 FPGA di `3x3b` e di `3x3m` con `sweep_L.py`: circa 4 minuti l'una,
  oltre il limite di tempo che avevo.
- **La strada di lr10 intero contro Verilator** resta provata solo sul 3x3, come il documento dichiara.
- **Quanto costano i `$fatal`** se un cliente li vuole nel motore: lo decide una conversione che li tiene come uscite.
