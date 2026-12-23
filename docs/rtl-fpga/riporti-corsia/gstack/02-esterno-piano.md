# Revisore esterno sul piano dei riporti spezzati (23/12/2026)

**PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 3 BASSO.** Il metodo risponde alla domanda. Corse del conto non lanciate; prove in `/tmp/rip-est1` (`mio.py`, `due.py`, `corri/`, `una.sh`).

## Cosa ho rifatto
- **Legami, catene, spezzati, awk:** 300 programmi finti a caso con core a caso, contro un conto mio scritto in altro modo: 0 differenze in Python, 0 righe diverse su 300 in `conta.sh`.
- **`alu`/`esegui` contro l'ISA §3:** valutatore mio scritto dal testo, le 23 istruzioni che calcolano (tutte tranne `NOP`, `SEND`, `XSEND`), con e senza riporti azzerati (3.000 confronti), poi PicoRV32 e Rocket piccolo veri (20 e 20 cicli): 0 differenze.
- **Programmi veri, solo compilati:** PicoRV32 1.929 istruzioni e 16 legami; Rocket piccolo 26.909 istruzioni, 108 legami in 51 catene, 0 spezzati nel compilatore. Il riporto lo scrivono solo `ADD`/`ADDC`/`SUB`/`SUBB`.
- **Stesso programma di allora:** `git diff 7ecb292f HEAD` su `fase2/compilatore` e `luce-giro4` è vuoto; in `calendario_corsia.py` cambiano solo il posto del calcolo del limite e 3 `assert`. KaHyPar di `venv` e `venv-o8`: stesso md5 (`5f8bea77…`).
- **Import di `corsia_lr10` a metà corsa:** non cambia nessun attributo dei moduli usati. **Colonne:** l'ordine delle chiamate a `verifica` corrisponde a quello di `colonne`; i calendari senza corsia sono esclusi bene.
- **Verifiche esistenti** (lettura): `verifica` non legge i riporti; `prova_da_capo.py` dà agli arrivi un valore atteso di 16 bit (`valore(z.x, 16)`), cioè riporto 0: un legame spezzato risulta "giusto". Il punto 5 le prova bene.

## Rilievi
1. **MEDIO, `corri.sh`: una prova `--da-capo` che fallisce non ferma niente.** `una` gira in un `bash -c` senza `pipefail`: conta l'uscita di `grep`, che è 0 se la corsa ha stampato una riga che non comincia con `{`. `prova_da_capo.py`
   stampa il suo testo prima del controllo "uguale al pubblicato". In più il `.tsv` si scrive prima di quel controllo, quindi awk conta anche un calendario rifiutato.
   *Prova:* con un Python finto che scrive il `.tsv`, stampa una riga ed esce 1, `corri.sh` esce **0**, senza nessun `.json` e con le righe in `conto-awk.txt`. Nelle corse vere tocca le 3 `--da-capo` (le altre stampano solo righe `{`).
   *Correzione:* `una() { set -euo pipefail; local f=…` (provata sulla copia: esce 123 e awk non parte); in `conta_riporti.py` tenere (W, core) e chiamare `scrivi_tsv` solo dopo i due controlli finali.
2. **MEDIO, `conta_riporti.py`: "uguale al pubblicato" guarda solo i VCPL.** *Prova:* cambiando in una copia del `.json` di `m1_k16_Lf2_s2` `istruzioni_corsia` (827 → 1), `passi` e `nodi`, `colonne` resta uguale. Non è un caso teorico: lì
   155 esce in 4 passi su 39 di `affina`, con insiemi diversi. Oggi il rischio è coperto dal codice non cambiato, ma il programma non lo controlla.
   *Correzione:* confrontare tutto `js['fpga'][0]['varianti']` con `pub['fpga'][0]['varianti']` (ha già istruzioni, nodi, giri, passi, limiti, registri); con `--vincolo` tutto il dizionario tranne `secondi`. Nel piano, punto 2, scrivere il `git diff` vuoto qui sopra.
3. **BASSO, `esegui`: valori di memoria impossibili.** `LLD` dà 16 bit a caso anche dove la parola ne ha meno (48 `LLD` su 232 nel Rocket piccolo; per lo stato invece la larghezza è rispettata). *Effetto misurato:* nessuno (108 legami spezzati, 120 cicli:
   62 sbagliati con e senza taglio). *Correzione:* `getrandbits(min(16, W.memorie[z['mem']]['w'] - 16 * z['i']))`.
4. **BASSO, `con_catene` nel piano B 3.** Il conto parte per ogni `modo == 'separati'`, quindi anche per `separati_da_gruppo`, che però usa `assegna_da_gruppo` e non `assegna_separati`: quel numero non descrive il B 3. *Correzione:* saltarlo lì, o scriverlo nel risultato.
5. **BASSO, piano, "Come" punto 1.** "`verifica` su ogni calendario di cui pubblica il VCPL" non è vero per `separati_da_gruppo` a lista (913 pubblicato): `verifica` è chiamata solo sull'889. Il conto è lo stesso (stesso grafo, stessi core). *Correzione:* aggiungere questa riga e segnare anche 913 se il B 3 ha legami spezzati.

## Aperti (dubbi, non contano)
- Tempo: `danno` sul Rocket piccolo costa circa 0,11 s a prova (10 prove in 1,11 s), quindi circa 2 minuti per ogni calendario con legami spezzati, fino a 12 calendari per corsa. Le 3 corse grandi duravano già 19-26 minuti: i 45 minuti possono non bastare.
- Il secondo conto in awk legge un `.tsv` scritto dallo stesso Python: controlla il conto, non l'estrazione dei core. E nessuno confronta da solo `conto-awk.txt` con i `.json`: conviene farlo in `corri.sh`.
- `prova_da_capo.py` usa solo il `gruppo` B 2 e controlla solo le istruzioni della corsia: se lì non ci sono legami spezzati, la domanda 5(c) resta senza prova diretta e va scritto.
