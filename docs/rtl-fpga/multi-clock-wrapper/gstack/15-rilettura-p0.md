# Revisione breve del commit addbe0ac (variabili dichiarate prima dell'uso + prova_p0_p1.py)
Lavoro fatto in /tmp/rev-short-7, su due copie intere: `new` (HEAD) e `old` (6772b6fe, stesso codice di /home/claude/final). Nessun file dei worktree toccato.

**1. Dichiarate una volta sola e prima dell'uso? Sì.**
- `check1.py` genera i gusci con le due versioni, `check2.py` conta dichiarazioni e primo uso. Chip: mix, both, sel, due, più tre scritti da me: `nores` (2 orologi senza reset), `neg` (solo fronte di discesa), `one` (con e senza `--clock`).
- Versione nuova: 0 errori in tutti i 16 gusci. Versione vecchia con `--backdoor` e `--clock`: da 1 a 8 variabili usate prima della dichiarazione, da 2 a 19 errori di slang (mix 16, due 19).
- Il chip `tre` (3 orologi) l'ho controllato solo con slang, versione nuova: 0 errori con e senza `--backdoor`.
- `moment()` c'è se e solo se c'è `_backdoor()`: genera.py le chiama tutte e due con le stesse condizioni (`multi` e `backdoor`, righe 2109-2113 e 2145-2149; multi_clock.py 482) e nessun altro file le chiama. Nei gusci generati `fnx_put` e le variabili ci sono solo con `--backdoor`.

**2. Senza `--backdoor`, e a un orologio senza `--clock`, uguale byte per byte? Sì.**
- 8 gusci senza `--backdoor`: tutti i file sono uguali, tolto il percorso della cartella. Uguale anche `one` senza `--clock`, con e senza `--backdoor`.
- Con `--backdoor` e più orologi o reset asincrono cambia solo `guscio_TOP.sv`: stesse righe in altro ordine.

**3. Con `--backdoor` si comporta come prima? Sì, per quanto provato.**
- `fuzz_multi.py CARTELLA 1:2 200 names`: exit 0, 12 corse uguali al chip, 26 scritture rifiutate con il messaggio previsto.
- `fuzz_multi.py CARTELLA 6:6 200 names` (3 orologi): exit 0, 9 corse uguali, 0 fermate.

**4. prova_p0_p1.py può passare su un guscio sbagliato?**
- Con il multi_clock.py di prima fallisce, come deve: `WRONG P0 mix-names: errors 16`, exit 1. Fatto solo sul chip mix (`p01mix.py`), per tempo. Con il codice nuovo la prova intera dà 8 gusci, 0 sbagliati, exit 0.
- Sì, in un caso: vedi il rilievo.

## Rilievi
- **BASSO, provato: la prova non controlla che il guscio "-names" abbia davvero l'accesso per nome.** Ho messo `a.backdoor = False` in una copia di genera.py (`fault/`). `FNX_G12=.../fault/... p01mix.py` dà `ok P0 mix-names` ed exit 0, ma `grep -c 'export "DPI-C"' q4-fault/mix-names/guscio_mix.sv` dà 0 (dovrebbe dare 4). La prova sorella `uvm-registers/prova_p0_p1.sh` questo controllo ce l'ha (`-eq 3`). Rimedio: con `--backdoor` pretendere `len(exported) == 4`, senza 0. Non tocca il codice del prodotto.

## Non fatto
- Il confronto vecchio/nuovo sui chip a caso di fuzz_multi e su `tre`: ho fermato io quel mio lavoro, per tempo.
- La prova intera con il codice vecchio: il primo tentativo è finito fuori tempo (580 s). Durata totale circa 40 minuti, non 15: macchina carica.

CRITICO 0, ALTO 0, MEDIO 0, BASSO 1. **PULITO**
