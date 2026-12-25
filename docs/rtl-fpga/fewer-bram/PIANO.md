# Meno Block RAM per core: piano corto (25/12/2026)

Incarico: `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-k1-sintesi.md`, paragrafo 2 (le undici prove di chiusura sono scritte lì). Qui ci sono solo le scelte che quel testo lascia aperte. Costo: 0 €. Le scelte sono "decise da Claude, da rivedere".

Parole usate: **cassetta** è la memoria dove un core riceve i dati dalle altre FPGA; **coda** è quella dei dati che un core manda; **LUT** è la logica della FPGA, che può fare anche da memoria piccola; **innesto** è mettere nei file veri le modifiche provate in copia; **K1** è il lavoro di ieri, che ha portato la coda nelle LUT.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO con Yosys:** l'attributo della memoria dato da un parametro di testo funziona: 4,5 Block RAM con la forma di oggi, 4 con la cassetta nelle LUT (+258 LUT per core con la coda da 512, +138 con 256: gli stessi numeri di `less_bram.txt`).
- **LETTO:** AMD scrive l'attributo nello stesso identico modo (un parametro di testo dato direttamente all'attributo, senza conti in mezzo) in una sua libreria per Vivado (`finn-rtllib/memstream/hdl/memstream.sv`, `(* RAM_STYLE = RAM_STYLE *)`). La guida dell'attributo (UG912) non lo dice né lo nega.
- **LETTO:** per la nostra FPGA (XCVU47P) AMD dà 25 GB di memoria tipici e 37 di picco, per Vivado con le LUT piene a circa il 75 % (pagina "Buy Vivado", sezione memoria). Il server ne ha 64. Con la FPGA più piena ne serve di più: quanto, AMD non lo scrive.
- **NON verificabile gratis:** che cosa fa Vivado con queste memorie, il clock, la memoria che userà davvero.

## 1. Come si lavora
| Scelta | Perché |
| --- | --- |
| Le modifiche ai file veri stanno in un file solo, `lab/rtl-fpga/fewer-bram/graft.patch`; `try_copy.sh` fa una copia del repository, applica le modifiche e lancia le prove **vere** da lì. Il punto di partenza è in `base.txt`: un commit del ramo comune, che dal 25/12 ha l'orologio dentro | nessun file vero cambia prima dell'innesto, e quello che si prova ha già l'orologio dentro |
| Se il lavoro dell'orologio cambia ancora, il file si rifà sopra la versione nuova e **prima** di innestare si ripetono sulla copia le prove dei file cambiati, dalla 1 alla 8 | un file nato sulla versione vecchia non si applica più (visto in revisione), e corretto a mano non sarebbe quello provato |
| Due parti: circuito e prove del circuito subito; comandi AWS dopo, sulla stessa copia | l'orologio cambia gli stessi comandi AWS: farli sulla versione vecchia vorrebbe dire farli due volte |
| Il core di K1 resta in una copia ferma, `cl-v4-exchange/frozen/k1/` | serve per il confronto a ogni ciclo |

## 2. Circuito
- **Core:** un parametro nuovo, `CAS_STYLE` (`"distributed"`: cassetta nelle LUT; `"block"`: Block RAM, come oggi). Un altro nome ferma la costruzione, perché gli strumenti lo ignorerebbero in silenzio. La lettura resta con il suo registro: stessi cicli. La lunghezza della coda è già un parametro (`XF`).
- **Passaggio:** `CAS_STYLE` scende dal top al core accanto a `XF`; tutti e due si prendono da `fnx4_sizes.vh`, come le altre quattro misure.
- **Valori di serie: quelli di oggi** (coda 512, cassetta in Block RAM), così le prove degli altri lavori non cambiano. La forma nuova la sceglie il comando di lancio.
- **Chi carica il programma** oggi confronta il registro 19 con il 512 scritto dentro di lui, non con i posti che il programma usa: su un circuito da 256 rifiuterebbe **ogni** programma. Si corregge `carica4.py`: conta i posti del programma e li confronta con quelli letti dal circuito.

**File veri fuori dall'elenco dell'incarico** che servono lo stesso, da chiedere al coordinatore insieme all'innesto: `core-v4/rtl/fnx4_macchina.sv` (crea i core: `CAS_STYLE` passa da lì), `core-v4-shell/fai_ponte.py` (scrive `fnx4_cl.sv`), `core-v4/modello/carica4.py` con la sua prova in `core-v4/prove4.py`, `core-v4-shell/banco/macchina_finta.sv` e `prove_ponte.py` (il pezzo finto deve avere lo stesso parametro), `cl-v4-merge/space_large.py` e `fault_in_real_file.py` (hanno 4,5 Block RAM per core scritto dentro, e le prove di ieri); e, per i comandi AWS, `core-v4-shell/regola.py` (deve riconoscere una forma diversa da quella chiesta e la memoria finita), `core-v4-shell/LEGGIMI.md` (i due valori nuovi del comando) e `cl-v4-merge/memory_mask_check.py` (chiede la stessa taglia a `prova_design.py`).

## 3. Prove del circuito
| Prova | Come |
| --- | --- |
| 1. uguale a K1 a ogni ciclo | `core_alone.py pair-k1`: il core nuovo con dentro quello di K1, stessi ingressi, tutti i registri, le uscite e le memorie. Con la coda da 512: tutti i 2.042 programmi. Con 256: il core nuovo ha 256 posti e quello di K1 512; dei puntatori si confronta tutto tranne il bit in più, poi quanti valori ci sono in coda e ogni valore. Il valore in testa si confronta quando al ciclo prima ce n'era uno: a coda vuota il core rilegge un posto vecchio, diverso nelle due code, che nessuno usa. Il programma rifiutato vale solo se il suo picco, contato da un programma scritto a parte, supera 256. Guasti: limite del caricatore a 64; testa della coda letta un ciclo tardi, metà coda, coda piena al posto sbagliato |
| 2. posti usati davvero | i programmi compilati si leggono con due contatori scritti da persone diverse: il caricatore (`_raccolta`) e il controllo del compilatore (`check_batches.py`). Rocket piccolo, PicoRV32, Rocket a 64 core se il chip si rifà gratis, lr10 con il programma vero. Ognuno con gli invii presto (scambio da circa 1.400 e 2.300-2.700 cicli) e senza. Regola già scritta: oltre 200, o lr10 non contato, resta 512 |
| 3. 256 passano, 257 no | un core che mette in coda 256 valori prima che la raccolta ne tolga uno, e uno che ne mette 257: il caricatore rifiuta il secondo, e caricato di forza accende l'errore "coda piena" del circuito. Un caricatore che crede in 512 posti si ferma quando legge i 256 del circuito. Guasto: caricatore lasciato a 512 |
| 4. stesso posto, stesso ciclo | l'attributo non cambia la simulazione, quindi questa prova da sola sul codice direbbe poco. Si fa due volte: sul codice, e **sulla rete che esce da Yosys** con la cassetta nelle LUT, affiancate con ingressi a caso (consegna e `XRCV` sullo stesso posto nello stesso ciclo). Si conta quante volte è successo. Guasto: vale il valore nuovo |
| 5. guasti | `guasti4.py` e `run_faults.py` interi, più i nuovi. `CAS_STYLE` e `XF` persi per strada a ogni livello non cambiano la simulazione: li cerca `form.py`, che legge il circuito intero con Yosys e guarda la forma di ogni core |
| 6. spazio e percorso | `space_large.py` e `space.py` con le due forme: al più 4 Block RAM per core con la cassetta nelle LUT, 4,5 con quella di oggi. I percorsi della cassetta si misurano a parte, perché il peggiore del core è molto più lungo e li nasconderebbe; guasto: una moltiplicazione subito dopo. A 324 core Block RAM e LUT sotto il 90 %, contate in due modi: è un limite della prova. Con la coda da 512 le LUT arrivano a circa il 90,5 %: se la prova 2 obbliga a quella, si scrive e basta. Le LUT usate come memoria si contano a parte, sulle 474.024 libere |

Quelle lunghe su GitHub Actions, al massimo 4 macchine insieme, dal ramo di questo thread.

## 4. Comandi AWS
- `lancia.sh` vuole due valori in più, senza riserva: `FNX_CODA` (256 o 512) e `FNX_CASSETTA` (`lut` o `bram`). Altri valori: si ferma prima di chiamare AWS.
- **Il conto dello spazio segue la forma:** Block RAM 4,5 o 4 per core più 102. Con 4 il limite delle Block RAM sale a 385 core, e lì le LUT sono al 99,8 % con la coda da 256; con quella da 512 finiscono prima, a 368 core. Quindi si contano anche le LUT, con i numeri di `space_large.py`, e si ferma chi supera quelle libere.
- **I rapporti contano la forma nella rete costruita:** dove sta la cassetta di ogni core (Block RAM o LUT) e quanti posti ha la coda (dai bit dei suoi puntatori). Se è diversa da quella chiesta è un errore, e la regola non decide. Guasto: il valore copiato dal comando.
- `prova_design.py --taglia` guarda anche queste due cose, prima di pagare.
- **Memoria di Vivado:** i rapporti scrivono il picco che Vivado dichiara nel suo log e la memoria libera più bassa vista sulla macchina. Un arresto per memoria finita lo dice il registro del sistema (processo ucciso per memoria); la conferma è "exited with status 137" in `build.log`. Il codice di uscita da solo non basta: il programma del kit AWS esce con 1 per ogni errore di Vivado, e il 137 di fuori viene dal tempo massimo. Ha un esito suo, diverso da "tempo finito" e da "non ci sta". Nella prova si uccide il Vivado finto sotto il programma vero del kit; un tempo finito deve restare tempo finito.

## 5. Ordine
1. Parte in copia, con l'orologio dentro: circuito e prove 1-6, revisione pulita.
2. Comandi AWS sulla stessa copia, prove 7 e 8, revisione pulita.
3. Domanda al coordinatore. Dopo la risposta: copia rifatta sui file veri di quel momento, prove ripetute lì se qualcosa è cambiato, poi innesto e di nuovo 1, 3, 5, 7 e 8 sui file veri.
4. Comandi della sintesi (18 × 18, 32.768 parole, memoria in 1 core su 4, 210 MHz, `FNX_CASSETTA=lut`, `FNX_CODA=256`, o 512 se lo dice la prova 2): al coordinatore, non a Mirco.

## Che cosa può andare storto
| Rischio | Come ci si accorge |
| --- | --- |
| Vivado non segue l'attributo e mette la cassetta altrove | i rapporti contano la forma: è un errore scritto e la regola non decide. Il clock resta scritto nella riga `FNX|regola|finale` dei rapporti |
| Un programma vero supera 200 posti | prova 2: la coda resta 512, e basta cambiare un valore nel comando |
| La cassetta nelle LUT allunga il percorso | prova 6: i suoi percorsi misurati a parte, limite 2 % |
| Le prove guardano ancora il core vecchio | i guasti messi nel file vero (`fault_in_real_file.py`) |

Non si fa: coda da 128 (guadagna 1,7 punti e Rocket ha già usato 100 posti), meno registri per core, la scelta della taglia, il lancio.

## Revisioni
| Giro | Chi | Critici | Alti | Medi | Bassi | Esito |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | gstack `plan-eng-review` ([01](gstack/01-plan-eng-review.md)) | 0 | 1 | 3 | 0 | da correggere: con la coda da 256 la prova 1 avrebbe bocciato un circuito giusto |
| 1 | revisore esterno ([01b](gstack/01b-revisore-esterno.md)) | 0 | 0 | 3 | 3 | pulito; medi e bassi corretti |
| 2 | revisore esterno nuovo ([02](gstack/02-revisore-esterno.md)) | 0 | 0 | 1 | 3 | **pulito**; medio e bassi corretti, si rileggono con la revisione del circuito |
