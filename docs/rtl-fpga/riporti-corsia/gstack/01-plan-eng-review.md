# Revisione 1 del piano "riporti-corsia" (gstack `plan-eng-review`, 23/12/2026)

Letti: PIANO, i 4 programmi, il codice contato, compilatore, ISA. Nessuna corsa del conto lanciata; prove piccole in `/tmp/rip-rev1`. Skill fatta da un solo revisore, in fila, senza preambolo e telemetria, ricerca web, agenti e voce esterna:
il revisore esterno va lanciato a parte. Scelte prese: bersaglio = il piano indicato dal coordinatore; `office-hours` saltato; portata tenuta com'è.

## Rilievi provati
**1. ALTO: 5 corse su 14 non partono.** `porte.corse()` lascia scritto `$TUTTE` nelle opzioni; `vincolo.py` e `prova_da_capo.py` lo sostituiscono, il ramo normale di `conta_riporti.py` no.
Prova (`t2.py`, chip inesistente): m1 k16, m1 k4, sr1 Lf2, Lf4 e nf16 danno `AssertionError ['$TUTTE']`. Sono 60 colonne, con dentro tutti i `separati` tranne il B 3.
Correzione dopo `chip, F, ... = corse()[o.nome]` (più `import re`): `tutte = re.search(r'^TUTTE=(\S+)$', open(os.path.join(CORSIA, 'rifai.sh')).read(), re.M).group(1); opz = [tutte if x == '$TUTTE' else x for x in opz]`.
Provata (`t7.py`): tutte arrivano ad aprire il chip.

**2. MEDIO: `corri.sh` nasconde una corsa fallita.** `pipefail` non passa a `bash -c`: conta l'uscita di `grep`. Prova (programma finto): 3 prove da capo si fermano con "non è uguale a quella pubblicata", `corri.sh` esce 0 e scrive lo stesso `conto-awk.txt`.
Correzione: `una() { set -o pipefail; local f=...; [ -e "$f" ] || $PY ... | { grep -v '^{' || :; }; }`. Provata: esce 123.

**3. MEDIO: il secondo conto non viene confrontato con il primo.** `corri.sh` scrive solo `conto-awk.txt`. Prova (stessa corsa finta): 11 `.json`, 10 righe awk, uscita 0. Succede anche se si riparte con `risultati/` pieno e i `.tsv` di `/tmp` persi.
Correzione: alla fine, per ogni `.json` e ogni calendario i, la riga `corsa-i` deve esserci con gli stessi legami, legami spezzati e catene spezzate, e i `.json` devono essere 14; altrimenti uscita 1.

**4. MEDIO: "Fa danno?" sul Rocket usa memorie impossibili.** `esegui` riempie ogni parola di memoria con 16 bit a caso anche se la memoria è larga 3 o 21 bit. Prova contro `fase1/fnxir/interprete.py`, senza riporti rotti: sr1, 10 cicli, 11 differenze; m1, 200 cicli, 0.
Correzione: `getrandbits(min(16, m['w'] - 16 * (a[1] % m['n'])))` con `m = W.memorie[z['mem']]`. Provata (`t6.py`): sr1, 20 cicli, 0 differenze. Mettere questo confronto in `prova_conto.py`: oggi nessuna prova controlla `esegui`.

**5. MEDIO: il tempo stimato non conta il passo 6.** Un ciclo di `esegui` su sr1 costa 0,10 s (misurato): 1.000 prove, giusto e rotto, sono circa 200 s per calendario con riporti spezzati, fino a 12 calendari per corsa = 40 minuti, oltre ai 25 pubblicati (1.525 s) della nf16.
Correzione: `esegui` giusto una volta sola per seme; `danno` non rifatto se i legami spezzati sono gli stessi (lista e B 1 lo sono sempre); 200 prove su sr1; nel piano "circa 45 minuti senza il passo 6".

**6. BASSO: "è il calendario pubblicato" si controlla con il solo VCPL.** VCPL uguale non vuol dire calendario uguale (m1 k16: lista 200 e B 1 200). Per i banchi e la prova da capo non si controlla nemmeno lo sha del chip.
Correzione: confrontare tutto `fpga[0]` tranne `secondi` e `memoria_max_mb`, e lo sha del chip in ogni modo.

**7. BASSO: la riga d'uso scrive nelle cartelle di altri.** Dice `python -I` senza `-B`: Python scrive `__pycache__` accanto ai moduli importati (provato con un modulo finto; git lo ignora). Correzione: `sys.dont_write_bytecode = True` prima degli import nei due programmi.

**8. BASSO: `corri.sh` rimanda a un `README.md` che non c'è.** Scriverlo, con come si rifanno i due chip (commit 670f5008).

## Risposte
- **Conta i calendari giusti?** Sì, una volta corretto il rilievo 1 (letto nel codice). `verifica` viene dopo l'ultimo calendario di ogni colonna, nell'ordine lista, B 1, B 2 e, in fondo, B 3; i calendari senza corsia si saltano; se il numero di colonne non torna si ferma. Banchi e prova da capo passano dallo stesso aggancio.
- **Definizione:** giusta e completa. Per l'ISA leggono il riporto solo `ADDC`/`SUBB` (c) e `GETC` (a); `SET` ha riporto 0; F = 1, quindi niente `XSEND`. Nei due chip: 16 legami in 9 catene (m1), 108 in 51 (sr1), nessuno da `SET`.
- **Secondo modo:** indipendente nel conto (caso finto: 3 legami, 3 spezzati, 2 catene in tutti e due), non nei dati: istruzioni e core li scrive lo stesso Python. Va detto nel piano.
- **Regola di lettura:** onesta. **Scritture:** con `-B` niente nelle cartelle di altri; in `/tmp` nascono `vincolo-*.json`, `da-capo-*.json` e `da_capo_*/` con nomi fissi, oggi non usati da nessuno.

## Aperti
- La regola di lettura non dice cosa si scrive se `separati` resta spezzato anche con `con_catene`: aggiungere "per `separati` la correzione di lr10 non basta".

Fuori portata: nuove rimisure. Esistono già: `con_catene` e il controllo dei riporti di `ricontrolla.py`.

**NON PULITO**: CRITICO 0, ALTO 1, MEDIO 4, BASSO 3.
