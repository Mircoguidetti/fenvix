# 10 — `review` completa (`--all-specialists`), giro 6, dopo le correzioni (23/12/2026)

**Come è stata eseguita:** letti `SKILL.md`, `checklist.md` e l'inizio di Review Army ed edge-case (tempo massimo 12 minuti). Non si possono lanciare agenti: prove, manutenzione, sicurezza, prestazioni, contratti, semplificazione, incrociato ed edge-case li ho fatti io in fila,
senza rileggere per intero le liste dei singoli specialisti; grafica, migrazioni e macchine a stati non si applicano. Base e9cbbb31 più i file non in commit. Non fatti: aggiornamento, telemetria, registro di gstack, Codex (non installato). Prove in `/tmp/rev10`.

## Confermati (MISURATO oggi)
1. **Le correzioni del giro 5 ci sono tutte** (08: 1-6; 09: M1-M3 e B1; B2 sono i segnaposto) e i numeri nuovi sono giusti. Restano due frasi imprecise, sotto.
2. **Numeri nuovi rifatti dai 96 JSON con un programma mio** (`r.py`): limiti 331 2.441 / 2.424 / 2.416 → 1,086 / 1,078 / 1,074; limiti 315 2.099 / 2.111 / 2.109 → 1,063 / 1,061 / 1,068; limite più basso per FPGA nel seme 1 2.059 → **1,048** (1,036 con t_x 6,38);
   22 coppie su 24; 19 e 1 banchi pieni; 0,1%-8,6%; 6 core 15-43 cicli secondo il conto (21 e 43 con i due modi del testo); 1,128 / 1,097 / 1,168 da 2.570. `conti.py` e `conti.sh` rifatti: uguali ai file salvati e fra loro.
3. **La coda di §3** (`coda.py`, dai `.cal`): FPGA 5 a 331 core, ultimi quattro decimi: 8, 4, 1, 0% nel seme 1; 4, 2, 0, 0% nel 2; 7, 4, 1, 0% nel 3. A 420 core senza corsia resta (4, 2, 0, 0 / 3, 1, 0, 0 / 5, 3, 1, 0). FPGA 6 a 420 con la corsia: 21, 15, 6% negli ultimi tre.
4. **La catena di §3** (`fila2.py` rieseguito): FPGA 6 seme 1, 56 istruzioni da 14 cicli prima, 35 da 4 e 10 da 14 dopo. Vale anche negli altri semi (44 e 2; 40 e 4). La fila da 90 resta fuori dalla corsia in FPGA 6 (3 semi) e FPGA 2 (semi 1 e 3); nella 5 ci va in parte (88 su 99).
5. **512 registri:** 2.197, fino a 318. Quelle corse erano nate con una copia vecchia del sorgente (`/tmp/cl/corsia512.cpp`): rifatti con il `corsia.cpp` di oggi e `--registri 512` i primi 12 passi delle FPGA 5 e 6, sono uguali. `/tmp/cl/corsia` è uguale al sorgente ricompilato (`cmp`).
6. **`banchi512.sh`** con percorsi relativi e programmi finti: 8 ricerche, i `.div.pkl` si trovano, esce con 0. **`esegui.sh`** 2b: letto, ordine giusto (`prepara.py` salta le divisioni già fatte); `bash -n` pulito; non rieseguito tutto.
7. **Soglie (`gstack-gate-diff e9cbbb31`):** 2 pezzi segnati, RH-13; nei `.py` della cartella i `noqa` sono tutti E402, cioè ordine degli import: non nascondono errori. **Regola:** il punto 4 cambiato dopo i primi numeri adesso è dichiarato in testa, con 2.541 → 2.194. Ricerca uguale nei 48 JSON con la corsia. Dopo e9cbbb31 nessun file fuori da `corsia-lr10` è cambiato. Nessun segreto nei file.

## Da correggere
1. **BASSO (10/10) — `RISULTATI.md` r. 80: "Le FPGA che prima comandavano ora sono le più veloci" è falso per la 6.** *Prova*, §1: a 331 core nel seme 1 comandano insieme la 5 e la 6 (2.549 e 2.549), e con la corsia la 6 è la più lenta in tutti e tre i semi. E a 315 core, seme 3, la più veloce è la 2 (1.606), non la 5 (1.629).
   *Correzione:* "**La FPGA 5, che senza corsia comanda (nel seme 1 alla pari con la 6), con la corsia è fra le più veloci:** scende a 1.578-1.629. Adesso comanda la 6, che ha più lavoro."
2. **BASSO (10/10) — `RISULTATI.md` r. 5 e r. 25: la regola non è riportata esatta.** *Prova:* r. 5 dice "i punti 1-3 sono scritti prima", ma `PIANO.md` r. 67 dice che la parte "non serve" con 6 semi del punto 3 "è stata aggiunta dopo aver visto le FPGA 5 e 6 del seme 1".
   E r. 25 dice "almeno 5% di velocità, tutti e tre i semi"; `PIANO.md` r. 63 chiede 5% **come mediana** e tutti e tre i semi più veloci. Il verdetto non cambia: il punto 3 non è servito e i semi sono tutti sopra il 5%.
   *Correzione* r. 5: "Le soglie e i punti 1 e 2 sono scritti prima. Nel punto 3 (6 semi) la parte "non serve" è stata aggiunta dopo aver visto le FPGA 5 e 6 a 315 core, seme 1, ma il punto 3 non è servito. Il punto 4 (vale il numero della ricerca lunga) è cambiato dopo le stesse due corse, e pesa: …"
   r. 25: "(regola: almeno 5% di velocità come mediana, e più veloce in tutti e tre i semi)".

## Aperti (non sono errori provati, non contano)
- `@@LUNGA@@`, `@@REV@@`, `@@FINE@@` da riempire. La frase su `@@LUNGA@@` non l'ha letta nessun revisore: se la ricerca più lunga a 315 core scende di più di quella a 420, tocca la risposta 2 e va riletta.
- "In breve" 2 dice "servono" senza rimandare al limite di §2 (1,048 nel caso più stretto visto): chi legge solo l'inizio non lo sa. Consiglio: "(misurato; non è una garanzia, §2)".
- r. 76: i valori della coda sono del seme 1; gli altri due semi sono simili (punto 3).

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO.**
