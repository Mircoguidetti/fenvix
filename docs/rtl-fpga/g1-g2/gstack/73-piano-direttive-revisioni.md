# G1: revisioni del piano "il guscio porta le direttive del chip" (24/12/2026)

## Cosa ha verificato / cosa NON ha verificato

- Verificato: ogni caso qui sotto è stato costruito e fatto girare dai revisori; ora sono casi fissi in
  `lab/rtl-fpga/g1-g2/cases/round35/` (`prova_casi.sh`).
- NON verificato: i revisori hanno letto il piano, non il codice finito (lo legge il giro 36).

| Revisione | Versione | Esito | Cosa è cambiato |
| --- | --- | --- | --- |
| gstack `plan-eng-review` | 1 | 1 ALTO, 4 MEDIO, 5 BASSO | ALTO: di una macro con una stringa dentro si controllava solo che fosse definita (`string_macro`, `concat_macro`): ora si confronta il testo. MEDI: `ifdef` scritto negli argomenti, moduli scritti da una macro, `begin_keywords`, `include` che manca in un ramo non preso (`ifdef_argument`, `ifdef_in_argument`, `module_macro`, `begin_keywords`, `include_not_taken`) |
| revisore esterno | 1 | 1 ALTO (lo stesso), 4 MEDIO, 1 BASSO | package del chip con una macro e il chip non istanziato (`package_macro`), `timescale` scritto nel corpo del modulo (`directive_in_module`) |
| revisore esterno nuovo | 2 | 0 ALTO, 2 MEDIO, 3 BASSO: pulito | il modulo in più con i confronti cambiava la precisione del tempo (`resetall_bench`): i confronti stanno nel modulo del guscio; una macro di asserzione con una `\` in un header già letto fermava (`assert_macro`); `__LINE__`, `begin_keywords 1364` |
