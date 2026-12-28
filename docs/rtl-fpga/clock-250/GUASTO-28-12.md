# La sintesi del 28/12 si è fermata dopo 39 minuti: perché, e che cosa cambia

**In breve.** Il circuito di base di Amazon (la shell) ha già un clock che si chiama `clk_core`, come il nostro. I due circuiti si incontrano solo al collegamento, e lì Vivado ha rifiutato il secondo nome. Il nostro controllo se n'è accorto e ha fermato la corsa. Il circuito non c'entra: sul circuito collegato tutto il resto del controllo era giusto. Il nostro clock adesso si chiama `fnx_core_clk`.

## Cosa ha verificato / cosa NON ha verificato
**Verificato:**
- la causa, nel file vero della shell (pubblico, sha256 `2251c266…`, uguale a quello che Amazon pubblica accanto): `create_generated_clock -name clk_core … WRAPPER/IO_SHIM/PLL_CLK_CORE/…/CLKOUT0`. LETTO;
- la stessa fermata, con gli stessi due messaggi, rifatta gratis con un Vivado finto che conosce i nomi veri della shell. Con il nome nuovo passa. MISURATO;
- le 63 righe della corsa sono intere: l'impronta rifatta dal file è `fcac5c959af4`, quella scritta dalla macchina (`lab/rtl-fpga/clock-250/results/synthesis-28-12.txt`);
- le prove gratis di tutto il lancio, dopo la correzione, con la forma esatta di 306 core: vincoli (61 casi), i file del kit vero di Amazon a 250 MHz, comandi, tutti i casi della macchina, rapporti, `regola.py`. Tutte passate. MISURATO.

**NON verificato:**
- che il Vivado vero accetti il nome nuovo. Nessun clock della shell si chiama così, e la documentazione dice che rinominare un clock generato è permesso (UG903, "Renaming Auto-Derived Clocks"); la prova è la prossima sintesi;
- tutto quello che viene dopo il collegamento con questo circuito: ottimizzazione, piazzamento, fili, tempi. Non c'è un modo gratis di provarlo: il Vivado che conosce questa FPGA vuole una licenza, e noi l'abbiamo solo sulla macchina di AWS;
- quanto a lungo AWS conserva la console di una macchina cancellata: nelle pagine lette il 28/12 non c'è un tempo.

## 1. La causa
| Momento | Che cosa c'è nel progetto | Il nome `clk_core` |
| --- | --- | --- |
| dopo la sintesi | solo il nostro circuito | libero: il nostro clock lo prende, il controllo passa |
| dopo il collegamento | la shell, con i suoi clock, e poi il nostro circuito dentro | preso dalla shell. Vivado scrive `[Constraints 18-870] Cannot rename a clock`, va avanti, e il nostro clock resta con il nome automatico `g_mmcm.clk_out` |

- **La prima lettura non era giusta.** Sembrava che i nostri vincoli fossero letti due volte. Ma in quel caso il nome sarebbe rimasto al nostro clock, e il controllo l'avrebbe trovato. Il file che Vivado nomina, `cl_timing_user.xdc:5`, è solo l'origine della riga: Vivado se la ricorda dentro il file della sintesi. Gli script di Amazon dopo il collegamento non rileggono quel file (`build_level_1_cl.tcl`, letto tutto).
- **Perché il 24/12 non è successo:** quel circuito girava tutto sul clock di Amazon e non dava un nome a nessun clock.
- **Fermarsi era giusto:** senza un nome sicuro, la riga del rapporto che cerca il clock per nome avrebbe preso quello della shell. Il numero finale però sarebbe stato giusto, perché viene dai percorsi che arrivano ai nostri registri, non dal nome (provato da un revisore con il Vivado finto). Quindi la fermata non ha evitato un numero sbagliato, ma un rapporto in parte vuoto.
- **Che cosa sappiamo in più, gratis:** il controllo elenca tutto quello che non va, e ha trovato solo il nome. Quindi sul circuito vero, collegato alla shell, il clock dei core è a 250 MHz, ogni passaggio fra i due clock ha il suo limite e i registri di sicurezza ci sono.

## 2. Perché le prove gratis non l'hanno visto
Il Vivado finto metteva il nostro circuito "dentro la shell" cambiando solo i nomi dei pezzi: la shell era vuota, senza i suoi clock. Che cosa cambia:
- **Il Vivado finto conosce i clock della shell**, con i nomi letti nel file vero (`core-v4-shell/aws/shell_clocks.txt`), e rifiuta un nome già preso, come quello vero. Con i file del lancio del 28/12 la prova si ferma con gli stessi due messaggi.
- **Un controllo sulla macchina, nei primi 2 minuti:** `kit_clock.py` legge i nomi nella shell appena scaricata e si ferma prima della sintesi se il nostro c'è già. Serve se Amazon cambia la shell.

## 3. Gli altri punti dopo il collegamento
Letti tutti gli script di Amazon dal collegamento in poi, i vincoli dentro la shell e i nostri controlli.

| Punto | Che cosa ho trovato | Rischio |
| --- | --- | --- |
| Altri nomi nostri uguali a quelli della shell | nessuno: di nostro c'è un solo clock, e niente altro con un nome | chiuso |
| Il controllo di prima del piazzamento | tutto il resto è già passato sul circuito vero | chiuso, salvo il nome nuovo |
| Vincoli della shell che nascondono i nostri | la shell separa solo `clk_core` da `clk_spi`, tutti e due suoi; l'altra riga del kit la toglie già `kit_clock.py` | chiuso |
| Il nostro generatore di clock, alimentato da quello di Amazon | la shell ha già il permesso che serve sul filo `clk_hbm_ref`, e anche uno script di Amazon lo dà "for clk_wiz instances connected in the CL". `FNX_MMCM_CASCADE` resta spento | basso |
| `Pblock 'pblock_CL' already exists` | viene dai file di Amazon (la shell ce l'ha già dentro) | nessuno |
| I rapporti finali usavano `clk_core` in quattro punti | corretti nel nostro lancio. Il nome è scritto in quattro file del lancio; se non sono uguali le prove o il lancio si fermano, prima di accendere | chiuso qui; nel circuito piccolo da aggiornare |
| **Piazzamento e fili** | vedi §5: lo spazio c'è, ma siamo appena sotto due limiti consigliati e **sopra** quello delle LUT usate come memoria | **resta: si sa solo provando** |
| I rapporti sul circuito finito | provati con un Vivado finto; le parti nuove (corsia, passaggio fra i clock) mai su un file vero | basso: il clock lo dicono anche i rapporti di Amazon |

**Come togliere il rischio degli script e del nome nuovo:** lanciare prima il circuito piccolo, già previsto fra le sintesi approvate. Fa gli stessi passi di Vivado fino in fondo, ma ha 12 core, niente corsia, 14 stadi e 210 MHz: **non dice niente su piazzamento, fili e clock dei 306 core, che restano il rischio più grande**, né sulla riga della corsia nei rapporti.
- Dura forse un'ora o due (STIMATO: il 24/12, con 64 core e senza salvare il file per l'immagine, 61 minuti). Costa 1-2 € se si raccoglie appena finito; il suo foglio prevede 8,43 € e al massimo 18,34 € con il cambio vecchio (`small-cl/RISULTATI-Q2.md`); con quello di qui sono 8,55 e 18,60 €.
- Se al controllo dopo un'ora non è finito, si rifà dopo mezz'ora, senza aspettare l'ora che scrive il comando (5 ore e mezza dall'accensione, 5,22 €).
- Ha lo stesso difetto del nome, e così com'è non parte: va aggiornato prima (§7).

## 4. La macchina che resta accesa a vuoto
Il 28/12 la corsa è finita dopo 39 minuti, la macchina è rimasta accesa circa 1 ora e 50: su circa 1,75 €, 1,10 sono di attesa. Di notte può costare di più: una corsa fermata presto e mai raccolta arriva a 17,65 €, e se si passa l'ora limite si perdono anche i risultati.

| Strada | Che cosa succede | Costo | Decisione |
| --- | --- | --- | --- |
| Come adesso | resta accesa finché non si raccoglie | fino a 17,65 € | si tiene per la prossima corsa |
| Si spegne da sola e basta | si risparmia, ma le righe restano solo nella console di AWS, e non si sa per quanto | risultati persi | **no** |
| **Salva i risultati in un deposito S3 e poi si spegne** | non si perde niente e non si paga l'attesa: si raccoglie quando si vuole | pochi centesimi al mese | **consigliata**, dopo un sì di Mirco |

La terza vuole un deposito e un permesso nuovi nell'account AWS di Mirco. I comandi per crearli e cancellarli esistono già e servono comunque al circuito piccolo (`f2-exchange-prep/aws/storage.sh`, con AWS finto): se il circuito piccolo si fa prima, il deposito c'è già. Collegarlo a questa sintesi è lavoro a 0 €, non ancora fatto.

**Intanto:** il primo controllo si fa dopo un'ora, non dopo due. Le fermate prima del piazzamento si vedono entro circa 40 minuti, e il comando di raccolta spegne la macchina da solo se la corsa è finita. Il lancio adesso lo scrive.

## 5. Lo spazio, dai numeri veri
MISURATO da Vivado dopo la sintesi, 306 core con la corsia. "Per noi" è quello che la shell ci lascia (`util_cl` del 24/12). La percentuale scritta nelle righe (54 %) è su tutto il chip e non è quella giusta.

| | Usati | Per noi | Quanto | Consigliato da AMD | Stima di prima |
| --- | --- | --- | --- | --- | --- |
| LUT | 704.017 | 1.034.432 | **68,1 %** | fino a 70 % | 863.780: ne servono il 18,5 % in meno |
| di cui memoria nelle LUT | 205.753 | 474.024 | **43,4 %** | **fino a 25 %: superato** | non stimata |
| Registri | 369.404 | 2.068.864 | 17,9 % | fino a 50 % | non stimati |
| Block RAM | 1.274,5 | 1.644 | **77,5 %** | fino a 80 % | 1.326: il 3,9 % in meno |
| URAM | 473 | 800 | 59,1 % | fino a 80 % | 466, più 7 di raccolta e consegna che la stima non contava |
| DSP | 314 | 7.320 | 4,3 % | fino a 80 % | 306 core + 8 corsie: torna |

- **Buona notizia: il circuito ci sta, con più margine del previsto.** Il 24/12 dal conto dopo la sintesi a quello finale le LUT sono cresciute dell'1,7 %: qui farebbe circa 716.000, il 69,2 % (STIMATO).
- **Non vuol dire ancora che va a 250 MHz.** I limiti di AMD ([UG1393](https://docs.amd.com/r/2022.2-English/ug1393-vitis-application-acceleration/Timing-Closure-Considerations); quello delle LUT usate come memoria nel loro programma [report_failfast.tcl](https://github.com/Xilinx/XilinxTclStore/blob/master/tclapp/xilinx/designutils/report_failfast.tcl)) non sono divieti, ma sopra è più difficile arrivare al clock. Siamo appena sotto per LUT e Block RAM.
- **Le LUT usate come memoria sono il punto da guardare:** 1,7 volte il limite consigliato. Il 24/12 erano al 6,15 %, quindi quella sintesi qui non dice niente. Rimettere la cassetta dei core nelle Block RAM non aiuta: arriverebbero a circa l'87 % (1.274,5 + mezza per core), sopra il loro limite. Quanto pesa lo dice solo il piazzamento; se i fili non entrano, la prima strada è qualche core in meno.
- **La memoria della macchina basta fin qui:** picco 13 GB su 61. Il piazzamento ne vuole di più.

## 6. Soldi e sintesi
- Questa corsa: circa 1,75 € con IVA (STIMATO dai minuti di accensione).
- La prossima: tipico 8,55 €, raccolta la mattina dopo 13,30 €, massimo 17,65 €. Come prima.
- Delle 5 sintesi approvate ne sono partite 3: **ne restano 2**, una per rifare questa e una per il circuito piccolo. Una con l'idea 4 sarebbe la sesta, e vuole un sì nuovo.

## 7. Il circuito piccolo
È in un altro thread, e i suoi comandi sono una copia di questi: con la correzione vanno rifatti. Provato in una copia a parte, senza toccare i suoi file:
- `make_commands.py` rifà da solo i tre file che cambiano (`lancia.sh`, `sulla_macchina.sh`, `check_crossings.tcl`);
- a mano resta una parola: `clk_core` diventa `fnx_core_clk` in `small-cl/aws/afi_on_machine.sh`, riga 88;
- le sue prove dei comandi, dopo: 36 su 36 passate (`test_commands.py`). MISURATO.

Prima della sua sintesi servono l'unione con questo ramo, le sue prove e una revisione, a 0 €.

## 8. Come è stato deciso, e revisioni
- **La skill gstack per indagare i guasti (`/investigate`) non esiste più**: gli autori l'hanno tolta perché nelle loro prove non migliorava niente. Seguito il metodo che indicano al suo posto: prima la causa letta nei file, poi una prova che fallisce come il 28/12, poi la correzione, poi `review`.
- Codex non è installato: il revisore esterno è un'altra istanza di Claude, che ha ricevuto solo i file e la domanda.

| Giro | Chi | Critici | Alti | Medi | Bassi | Esito |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | gstack `review` completa e `plan-eng-review` | 0 | 0 | 3 | 6 | pulito |
| 1 | revisore esterno | 0 | 0 | 1 | 2 | pulito |
| 2 | revisore esterno nuovo, le correzioni | 0 | 0 | 2 | 2 | pulito |
| 3 | revisore esterno nuovo, le correzioni | 0 | 0 | 0 | 1 | pulito |

Nessun rilievo nei comandi di questo lancio. **Medi del giro 1:** il limite di AMD per le LUT usate come memoria esiste, e lo superiamo (trovato da tutti e due); il commit non era ancora su GitHub; il circuito piccolo così com'è non parte. **Bassi:** la durata in proporzione alle LUT usava la stima vecchia, `LEGGIMI.md` diceva ancora 2 ore, e quattro frasi di questo foglio o di `SINTESI-306.md` erano imprecise. Tutti corretti; il circuito piccolo tocca al suo thread. **Giro 2.** Medi, tutti e due sul consiglio di fare prima il circuito piccolo: diceva che toglie quasi tutto il rischio, mentre toglie solo quello degli script, e dava circa 1 € senza dire che cosa prevede il suo foglio. Bassi: un file di risultati non rifatto, e il conto dei file con il nome. Tutti corretti. **Giro 3.** Un basso, due cambi dell'euro nello stesso punto: corretto con la frase proposta dal revisore, che nessun altro ha riletto.
