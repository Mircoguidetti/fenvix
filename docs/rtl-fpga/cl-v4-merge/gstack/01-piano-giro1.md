# Piano, giro 1: `plan-eng-review` e revisore esterno (24/12/2026)

Riassunto fedele dei due rapporti, che sono arrivati come messaggi. Tutti e due hanno provato in una copia in `/tmp` con Yosys 0.72 e tclsh 8.6.

**`plan-eng-review`: critici 0 / alti 1 / medi 2 / bassi 1. NON PULITO.**
1. ALTO. Le parole di memoria chieste non le controlla nessuno. Un top che le ignora passa: con 4.096, 8.192 e 16.384 parole il core ha sempre 2 URAM (3 con 32.768), e la prova chiedeva il valore di serie.
2. MEDIO. `prova_rapporti.py:77` legge `fnx_cl`: 797 registri, 0 dello scambio. `rapporti.tcl:91` manda in `ponte` tutto quello che sta fuori da `u_fnx`.
3. MEDIO. `fault_in_real_file.py` si accontentava di una prova fallita: i punti che leggono il circuito sono cinque.
4. BASSO. `core_alone.pair` non sa affiancare K1 a E2: si ferma sui registri `mem_riga`, `mem_quarto`, `mem_oltre`.

**Revisore esterno: critici 0 / alti 0 / medi 4 / bassi 2. PULITO.**
1. MEDIO. Contare i core non basta: 2 × 4 al posto di 4 × 2, maschera al contrario e 8.192 parole danno gli stessi conti.
2. MEDIO. Il programma (`im`), anche lui in una URAM, sta nel pezzo `emissione` e quindi nel numero della strada B. Con `regola.py`: `170 172 220 240` dice V4, senza quella URAM `170 230 220 240` dice SOTTO.
3. MEDIO. Lo stesso rilievo 2 della skill.
4. MEDIO. Con K1 `space.py` si ferma: percorso della CL 2 × 2 a 1,07 volte, limite 1,02. Core da solo 1,00 volte, 4,5 Block RAM, 2 URAM.
5. BASSO. Lo stesso rilievo 3 della skill.
6. BASSO. 80 URAM vale con 16.384 parole; con 32.768, che è il valore del compilatore con la maschera, sono 96.

Controllato senza rilievi: dei 179 guasti di `guasti4.py` solo quello della riga 164 non trova il suo testo; il file `.vh` arriva a Vivado; il caricatore rifiuta già la memoria su un core che non ce l'ha (`carica4.py:77-82`); la riga 0x30 in `CL.md` non disturba `prova_mappa`.

Tutti i rilievi sono stati corretti nel piano.
