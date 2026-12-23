# Revisore esterno, giro 2 (23/12/2026): programmi e piano dei riporti spezzati

Letti: `PIANO.md`, i 5 programmi, `calendario_corsia.py`, `registri/{vincolo,prova_da_capo,porte}.py`, `dividi.py`, ISA §3-4. Prove ridotte (pochi giri) in `/tmp/rip-est2`; nessuna corsa completa.

## Rilievi provati

1. **MEDIO. La prova da capo lavora in una cartella fissa, `/tmp/da_capo_NOME`** (`prova_da_capo.main`), non in quella temporanea di `conta_riporti.py`. Se due processi rifanno la stessa corsa si rovinano a vicenda.
   Successo davvero alle 06:24: `stimoli.hex` di 340 righe (di un altro processo, `-GN=340`) con il mio banco compilato per 337; il banco cade con uscita 134. Con una cartella privata la stessa prova passa.
   Non nasconde niente: la corsa si ferma. Ma ferma una corsa buona. **Correzione** (provata), in `conta_riporti.py` prima di `prova_da_capo.main()`:
   `src = inspect.getsource(prova_da_capo.main); assert src.count('/tmp/da_capo_') == 1; exec(src.replace('/tmp/da_capo_', os.path.join(tmp, 'da_capo_')), prova_da_capo.__dict__)` (con `import inspect`).
2. **BASSO. `PIANO.md` §5 (b) dice che `verifica_banchi` guarda "i calendari con i banchi": guarda solo l'ultimo, B 2.** Prova: contate le chiamate con `--vincolo gruppo` e `gruppi2`: 1 su 3 calendari, sempre il terzo.
   Per lista e B 1 non si può scrivere "la verifica dei banchi lo lascia passare". **Correzione:** scrivere "sul calendario B 2", oppure in `verifica_e_conta`, se `o.vincolo or o.da_capo`:
   `n['errori_banchi'] = calendario_vincolato.verifica_banchi(P, R)[0]` (provato: rende un esito per tutti e 3).
3. **BASSO. Nella prova da capo il confronto fra colonne e calendari è sempre vero:** `col` prende i VCPL da `trovati` e poi li confronta con `trovati`. Il pubblicato ha solo il VCPL di B 2 (`da-capo-*.txt`, prima riga), ma il `.json` scrive
   `uguale_al_pubblicato: true` per tutti e 3. Per `sr1_k64_Lf4_s4` lista e B 1 con i banchi non sono pubblicati da nessuna parte (manca `vincolo-sr1_k64_Lf4_s4-*`). **Correzione:** nelle corse `--da-capo` scrivere `n['pubblicato'] = False` per lista e B 1
   (non toglierli: i nomi dei `.tsv` non tornerebbero più con il `.json`), non contarli fra i calendari pubblicati, e confrontare il VCPL di B 2 con quello letto nella prima riga del testo pubblicato.

## Controllato, regge

- **Definizione** contro ISA §3-4: leggono il riporto solo `ADDC`/`SUBB` (c) e `GETC` (a); l'arrivo di un `SEND` scrive C[rd] = 0. Uguale a `dividi.Grafo`.
- **Conto:** rifatto da me dai nodi (`z.scrive`, `z.core`), uguale su tutte le corse ridotte; nessuna istruzione doppia. Con un legame spezzato apposta: 1 nel mio, in Python e in awk, su 6 calendari su 6. Rocket ridotto: 6 legami nei tre modi, 5 catene in Python e awk (le catene non le ho rifatte io).
- **Calendario pubblicato:** corsa con opzioni diverse -> si ferma ("non è uguale") e non scrive né `.json` né `.tsv`. Impronte dei due chip giuste. Banchi e prova da capo passano dal conto (3 calendari l'una).
- **Corsa fallita:** `corri.sh` con programmi finti: corsa rotta -> uscita 123; conto diverso -> uscita 1; ripresa con cartella dei `.tsv` nuova -> uscita 2; tutto buono -> uscita 0 con 14 corse.
- **File di altri:** elenco, date e misure di `lab/rtl-fpga` identici prima e dopo le corse ridotte. Fuori dal repo restano `/tmp/vincolo-NOME.json`, `/tmp/da-capo-NOME.json` (scritti e mai riletti) e la cartella del rilievo 1.

## Aperti (non provati)

- `con_catene` (piano §4) e la divisione `da_a` non hanno il secondo conto in awk: il piano non lo dice.

**PULITO.** CRITICO 0, ALTO 0, MEDIO 1, BASSO 2.
