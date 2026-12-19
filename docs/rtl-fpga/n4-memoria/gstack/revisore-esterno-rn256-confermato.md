# Revisore esterno (altra istanza di Claude, solo diff e domanda): Rn = 256 confermato da Mirco

Esito: **PULITO**, 0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO.
- ISA.md §9 r. 209-216: parentesi bilanciate (9/9), backtick pari, `git diff --check` pulito; la frase nuova si legge bene.
- Ricerca `grep -rn -i "da rivedere|deciso da Claude"` in `contratti/`, `n4-memoria/` (fuori da `gstack/`) e
  `lab/rtl-fpga/n4-memoria/banco-diviso/`: nessun altro punto su Rn (restano ISA.md r. 8 e r. 146, FNX-IR-v2.md r. 65,
  e la tabella storica del giro 1 in BANCO-DIVISO.md r. 103, che non riguardano la decisione su Rn o sono storia).
- Nessuna contraddizione: ISA.md §0 e §1 danno Rn = 256 senza dire chi l'ha deciso; N4-MEMORIA.md r. 312 ora vero anche per 256.
