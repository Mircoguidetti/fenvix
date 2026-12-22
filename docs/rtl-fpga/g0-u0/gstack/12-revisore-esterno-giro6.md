# G0 e U0: revisore esterno, giro 6 (21/12/2026)

**Cosa ho rivisto:** `git diff 3da2abec a1216b89 -- lab/rtl-fpga/g0-u0` (6 file, +38 −14), contro i rilievi di
`09-review-giro5.md` e `10-revisore-esterno-giro5.md`.

**Contro cosa ho controllato le frasi nuove:**
- `risultati/` (`traccia.txt`, `rifai.txt`, `u0_rotti.txt`, `verilator_tag.txt`);
- `uvm-pico/pico_pkg.sv`, `traccia.sh` e `costruisci.sh`;
- `fase1/banco/banco_pico.py`;
- i log della quinta corsa in `/home/claude/g0u0-giro4`, letti e non toccati;
- i rapporti `07`, `08`, `09` e `10`.

Fra `a1216b89` e `HEAD` (`a63340ce`) le due cartelle non cambiano, e `git status` è pulito. Ho lanciato un solo
comando di rete, `git ls-remote --tags` di Verilator. Non ho costruito niente e non ho creato cartelle in `/tmp`.
Nel repo ho scritto solo questo file, senza commit.

## Esito: PULITO (0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO)

Quattro rilievi del giro 5 su cinque sono corretti davvero. Le frasi nuove sono vere rispetto ai file.

Il BASSO dell'esterno è corretto solo in parte: la frase falsa è stata sistemata in due punti, ma resta, con le stesse
parole, in altri tre (rilievo 1 qui sotto). La conclusione non cambia, perché `mem_instr` lo copre la traccia completa.

## I rilievi del giro 5 sono corretti?

| Rilievo del giro 5 | Cosa ho controllato | Esito |
|---|---|---|
| BASSO esterno: l'impronta non copre `mem_instr`, che il monitor legge | r. 14-16 di `RISULTATI.md` e `pico_pkg.sv` r. 5-7 ora sono giuste. L'impronta mescola `trap` e `mem_valid` a ogni ciclo dopo il reset (`pico_pkg.sv` r. 116), e indirizzo, strobe e byte scritti a ogni accesso nuovo (r. 124-126). È proprio `banco_pico.usate()` (`fase1/banco/banco_pico.py` r. 25-36). `t.instr` si scrive alla r. 129 e non lo legge nessuno: `git grep '\.instr'` trova solo quella riga nel banco UVM | **in parte**: restano tre frasi (rilievo 1) |
| BASSO gstack 1: "con `istr` `traccia.sh` si ferma" | Ora r. 177-178: "esce con 0 perché lo prende, e si fermerebbe se `tutto` restasse uguale a quello del chip". `traccia.sh` r. 24 chiede `[ $r4 -eq 0 ]`, `G0 base: OK`, `[ -n "$c" ]` e `[ "$c" != "$a" ]`. In `risultati/traccia.txt` r. 4 l'uscita è 0, con `tutto b642092267ecad95` | corretto |
| BASSO gstack 2: l'origine di 9,00-12,45 era scritta come certa | Ora r. 292-294: "molto probabilmente … non è verificabile". La parte nuova "quella cartella è stata cancellata per fare spazio" non esce da un file. È però coerente con r. 285-286 ("tolte le mie cartelle vecchie e rifatta da zero"): in `/home/claude` non c'è il log di una corsa fermata, e `g0u0-giro4.log` è quello della quinta corsa, con `FINE 0`. Nessun file la contraddice | corretto |
| BASSO gstack 3: `Null pointer`, 12:48:13 e v5.054 senza file | Vedi le tre righe qui sotto | corretto |
| Note: commenti di `costruisci.sh` e `traccia.sh` | `costruisci.sh` r. 4 ora nomina `-traccia` e `istr`. Il `case` alle r. 29-45 accetta proprio quelle varianti. `traccia.sh` r. 7 dice "una di queste cose" | corretto |

**Dettagli del rilievo gstack 3:**
- **`u0_rotti.txt`:** le due righe sono uguali, carattere per carattere, a `g0u0-giro4/corsa-u0-rotto-17.log` r. 75 e
  a `corsa-u0-rotto-20.log` r. 22. `risultati/rifai.txt` r. 1 dice "scritti in /home/claude/g0u0-giro4", quindi
  "dalla quinta corsa" è giusto.
- **`verilator_tag.txt`:** ho rifatto `git ls-remote --tags` alle 17:21 UTC. L'ultimo tag è `v5.054`, e i tre tag più
  recenti sono `v5.050`, `v5.052` e `v5.054`, come nel file.
- **11:55 e 12:48:13:** `git grep` su tutto il repo li trova solo in `RISULTATI.md`, nei rapporti di revisione e in fonti
  che non c'entrano (`docs/ricerca-idee/fonti/`). Quindi "nessuno dei due orari è in un file del repo" è vero.

**Altre frasi nuove o cambiate, controllate e vere:**
- **r. 35-37 "traccia completa, `traccia.sh`":** in `traccia.txt` chip e guscio danno lo stesso `tutto`, e
  `tb_traccia.sv` mescola tutte e 6 le uscite.
- **Tabella delle revisioni, righe 4 e 5:**
  - `07` dice PULITO con 0/0/1/1 (r. 17-19);
  - `08` dice PULITO con 0/0/1/0 (r. 10);
  - `09` dice PULITO con 0/0/0/3;
  - `10` dice PULITO con 0/0/0/1.
- **"Solo testi, commenti e due file di prova; nessun codice che misura cambiato":** nel diff cambiano solo righe di
  commento in `costruisci.sh`, `traccia.sh` e `pico_pkg.sv`, più i due file nuovi in `risultati/`.

## Rilievi

### 1. BASSO: la frase "l'impronta copre ogni bit che il banco legge" resta in tre punti, e la nota del giro 5 dice che è corretta

**Dove resta:**
- `RISULTATI.md` r. 173-174: "l'impronta di sopra copre i bit che il banco legge";
- `RISULTATI.md` r. 207: "La prova seria del guscio resta quella di G0 (impronta di ogni bit letto, a ogni ciclo)";
- `uvm-pico/pico_pkg.sv` r. 199-200: "un guscio che sbaglia anche un solo bit letto dal banco in un solo ciclo la
  cambia".

La nota del giro 5 (r. 304-306) dice invece che la frase è "corretta qui e nel commento di `pico_pkg.sv`".

**Prova dal codice, al commit `a1216b89`:**
- `pico_pkg.sv` r. 129: `t.instr = vif.cb.mem_instr;`. Il monitor legge `mem_instr` a ogni accesso nuovo.
- r. 116 e 126: le sole chiamate a `mescola` usano `trap`, `mem_valid`, `mem_addr`, `mem_wstrb` e `mem_wdata & mask`.
  Non usano `mem_instr`.
- Quindi un guscio che sbaglia `mem_instr` nei cicli di accesso sbaglia un bit letto dal banco, e l'impronta non cambia.

**Prova con una corsa:** il revisore esterno del giro 5 l'ha già fatta (`10-revisore-esterno-giro5.md`, BASSO 1).
Ha usato il guscio `istrv`, con `if (u.valid) v.instr ^= 1;`. Con UVM 2017 il banco ha dato uscita 0, `UVM_ERROR 0` e
impronta `68aff4b0567ced7e`, uguale a quella del chip. Il codice dell'impronta da allora non è cambiato: il diff tocca
solo le righe di commento 5-7.

**Un'incoerenza nello stesso file:** r. 15 dice "`mem_instr`, che il monitor copia nella transazione … non è
nell'impronta". r. 174 e r. 207 dicono che l'impronta copre i bit letti. Tutte e due le cose non possono essere vere.

**Perché BASSO:** è lo stesso errore di descrizione del giro 5. La traccia completa prende anche questo caso: `tutto`
`520f…` invece di `05a0…` nella prova del giro 5. La conclusione "bit per bit sulle 6 uscite" resta vera.

**Come si sistema (proposta):**
- r. 174: "copre i bit che il banco usa per rispondere (non `mem_instr`)";
- r. 207: "impronta dei bit usati dal banco, a ogni ciclo, più la traccia completa";
- `pico_pkg.sv` r. 199-200: "… un solo bit usato dal banco (banco_pico.usate) …".

Poi va corretta la nota del giro 5, r. 304-306.

## Note (non sono rilievi)

- **`verilator_tag.txt`:** contiene solo gli ultimi tre tag, ordinati e senza hash. Non è l'uscita grezza di
  `git ls-remote`, e il file non scrive il filtro usato. Il dato ("l'ultimo è v5.054") è giusto.
- **`u0_rotti.txt`:** l'ha scritto qualcuno a mano dai log della quinta corsa. Nessuno script lo rifà: una nuova corsa
  di `rifai.sh` non lo aggiornerebbe. Il file dice da dove viene ("dalla quinta corsa", r. 310).

## Conteggi

| Voto | Numero |
|---|---|
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 1 (la correzione del BASSO esterno del giro 5 è incompleta: la stessa frase resta in tre punti) |

**Esito: PULITO.**
