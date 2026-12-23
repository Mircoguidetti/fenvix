# La corsia nell'interprete del motore (C3)

L'interprete dice qual è il risultato giusto di un programma `isa` = 5: core normali e corsia insieme. Regole: `docs/rtl-fpga/corsia-v4/CORSIA-v4.md`.
Piano, risultati e revisioni: `docs/rtl-fpga/corsia-v4/interprete/`. Solo Python 3, niente da installare, 0 €.

| File | Cosa |
| --- | --- |
| `modello_v5.py` | l'interprete. Estende `isa-v4/modello_v4.py` da fuori, senza cambiarlo |
| `genera_v5.py` | circuiti a caso compilati con la corsia, **solo per le prove**: non è il compilatore (C2) |
| `prove_v5.py` | prove P1-P7 e P9 |
| `guasti_v5.py` | P8: 101 regole tolte o sbagliate una alla volta, le prove devono accorgersene |
| `cambi_automatici.py` | P8, seconda parte: un cambio per ogni confronto, numero, segno, condizione e chiamata del modello |
| `risultati/` | uscite delle ultime corse |

```
python3 -B prove_v5.py                # tutte, circa 4 minuti su 4 core; `prove_v5.py P3 P6` solo quelle, `--veloce` corte
python3 -B guasti_v5.py               # circa 6 minuti su 4 core; `--solo testo`, `--parte 0/4`
python3 -B cambi_automatici.py        # circa 13 minuti su 4 core; `--parte 0/4`
```

## Come si usa (C2, C5a, C7)
```python
import modello_v5 as V5
p = V5.Programma.da_file('prova')     # prova.fnxp.json, prova.fnxp.bin, prova.fnxc.bin; `V5.Errore` ha il numero del controllo in .num
V5.Limiti(p)                          # facoltativo: sta nel core costruito? se no `V5.NonAdatto`
p.controlla_circuito([reg21])         # C7: il registro 21 letto dalla macchina, uno per FPGA (seconda metà del K1)
m = V5.Macchina(p, seme=1)            # poi come `modello_v4.Macchina`: scrivi_ingressi_fermi, corsa, leggi_registro, leggi_uscita, deposita, fotografia, avvelena
V5.scrivi_file('prova', doc, istruzioni, dati)        # controlla tutto, poi scrive
```
`istruzioni` = {(FPGA, core): parole da 64 bit} dei core normali; `dati` = il contenuto di `.fnxc.bin`, fatto da `corsia_isa.scrivi_corsie`.
Un programma `isa` = 4 si dà a `modello_v4.py`.
