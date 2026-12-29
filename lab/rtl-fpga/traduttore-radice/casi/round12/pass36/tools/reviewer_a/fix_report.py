p='/tmp/rev_g36_a/report.md'; t=open(p).read()
def r(a,b):
    global t
    assert t.count(a)==1,(t.count(a),a); t=t.replace(a,b)
r("e almeno 60 a caso (`tools/gen_ai.py`).","e 86 a caso (`tools/gen_ai.py`, semi da 100 a 185).")
r("Nessun valore sbagliato, nessun blocco.","Nessun valore sbagliato, nessun blocco. Per quelli a caso il programma scrive solo gli esiti cattivi e quelli lenti, e non ne ha scritto nessuno cattivo (uno lento, il seme 139: `same`, 128 s). L'ho fermato prima della fine, quindi non ho il conto di quanti siano `same` e quanti `two answers` o `no reference`.")
r("Quelli di `z8.sv` e `r7.sv` che ho rifatto con più tick non danno differenze: lì lo sbaglio non cambia niente.","Tre li ho rifatti con più tick e non danno differenze: `z8.sv` `~sense1`, `r7.sv` `d~was`, `d4.sv` `key~was`.")
r("Gli altri non li ho separati.","Gli altri non li ho separati: possono essere sbagli che non cambiano niente oppure altri casi di G1.\n\nCon `unseen.py`, gli sbagli del progetto: su 13 circuiti miei nessuno `NOT SEEN`; su una parte dei noti (`unseen.py 150 78 7/40`, 4 circuiti) 28 visti, 17 stesso circuito, 0 non visti. La corsa degli sbagli nelle operazioni su 90 noti non ha dato risultato: non conta.")
r("Un commutatore 64 x 64 da 64 bit: 19 s, come prima delle ultime correzioni.","Un commutatore 64 x 64 da 64 bit: 19 s di orologio (non confrontabile con gli altri numeri).")
r("| Cause 266, 267 e 271 | vere, rifatte |","| Cause 266, 267 e 271 | vere, rifatte |\n| Causa 270 | vera: `by_hand.py` su `case_424550211.sv`, 1.200 confronti, 0 sbagliati i nostri, 550 quelli di Verilator |\n| Causa 272 | vera: `X6.sv`, 0 differenze |")
r("- Le cause 261, 262, 268, 269, 270, 272 e 273: lette nel codice, non rifatte con una prova mia. Il circuito che avevo scritto per la 273 non è arrivato alla fine nel tempo dato.","- Le cause 261, 262, 268 e 269: lette nel codice, non rifatte con una prova mia.\n- La causa 273: il mio circuito (`findings/doc/c273.sv`) dà 0 differenze, ma non riproduce l'errore descritto. Quindi non la conferma.")
r("Icarus ha letto solo 10 circuiti dei miei","Icarus ha letto solo 8 circuiti dei miei")
open(p,'w').write(t)
