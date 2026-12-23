# Revisione 4 (gstack `review`, full review, `--all-specialists`): correzioni dei rapporti 05 e 06 (23/12/2026)

Letti: tutti i file di `lab/rtl-fpga/riporti-corsia/`, `RISULTATI.md`, il `git diff` di `corsia-lr10/RISULTATI.md`, i due documenti pubblicati, il codice agganciato. Specialisti fatti in fila da un solo revisore: sicurezza, prove, prestazioni,
manutenzione, semplificazione, macchine a stati, contratti, dati, affidabilità, trasversale, casi limite. Saltati: preambolo, telemetria, domande, agenti; Codex non è installato. Prove in `/tmp/rip-rev4g`. Corse intere di sr1 non rifatte.

## Rilievi provati

**1. BASSO. §4: i due Rocket più grandi NON si rifanno "come in `corsia-calendario/README.md`"** (frase nuova di questo giro). Quel README usa `prepara_rocket.sh` di oggi, e il convertitore di oggi li rifiuta tutti e due, come il Rocket piccolo.
*Prova* (stessi passi di `prepara_rocket.sh`, sorgenti in `/tmp/ext/demo`): `BigRocket1CoreBusConfig` e `BigRocket3x3CoreMeshConfig` con il codice di oggi → `ERRORE: ... memoria senza valore iniziale ...`, nessun `dt.fnx`.
Con il codice del commit 670f5008: 25 e 69 secondi, impronte `7063d854…` e `8a42bc60…`, uguali al campo `sha` di `br1_k128_Lf4_s4.json` e `br6_k256_Lf4_s4.json`.
È BASSO perché si ferma con un errore chiaro e non dà numeri sbagliati; il rimedio è già nel README di questa cartella, ma solo per il Rocket piccolo.
*Correzione:* in §4 "si rifanno con la ricetta di `lab/rtl-fpga/riporti-corsia/README.md` (codice del commit 670f5008), con `BigRocket1CoreBusConfig` e `BigRocket3x3CoreMeshConfig`"; nel README aggiungere le due righe con le impronte.

**2. BASSO. §2: manca ancora un numero ricavato dai calendari colpiti.** `RISULTATO.md` §4 punto 4 (r. 174-175): "in 5 confronti su 66 il fuso è più alto di 0,01-0,05×".
*Prova* (rifatti i 66 confronti dai `.json`): 3 dei 5 sono del Rocket piccolo (Lf 2 gruppo a lista +0,017; Lf 4 separati B 1 +0,023 e B 2 +0,011); gli altri sono 16 PicoRV32 (+0,019) e PicoRV32 k 16 (+0,047).
La regola scritta sopra la tabella lo copre già, quindi nessuno lo crede buono se la legge. *Correzione:* aggiungere alla riga "§4 e §6": "3 dei 5 confronti in cui il fuso è più alto (su 66)".

## Rilievi di prima: tutti corretti, tranne i due resti qui sopra
- **05 n. 1 e 06 n. 2 (due gruppi):** frasi in In breve 5 e 6, §4 e nota di lr10 giuste. `con_catene` nei `.json`: 1 legame corsia → corsia su Rocket piccolo (3 calendari su 3), 0 su PicoRV32 k 16; separati 3, 7 e 1 come scritto.
- **05 n. 2 e 06 n. 1 (elenco):** riletti i due documenti riga per riga. 14 righe del Rocket piccolo e 4 di k 4; rifatti 2,37, 2,84, 1,74, 1,78, 2,69, 1,61, 2,49, 2,46, 1,028, 1,012, 2,817, 2,696, 2,772, 11,4%: giusti. Le 5.564 letture sono del Rocket piccolo Lf 4
  (`da-capo-sr1_k64_Lf4_s4-guasto4.txt`), le 1.451 di k 16 (non colpite). I 365 registri sono di k 16 (k 4 ne ha 586): giusto non elencarli. Gli altri estremi (0,5-8,4%, 1,2-14,0%, 1,43-2,03×) sono dei Rocket grandi.
- **05 n. 3 (rimisura):** un passo solo, Lf 4. Tempi dai `.json`: 378, 556 e 1.247 secondi = 6, 9 e 21 minuti. 16 PicoRV32 con i banchi: nessun `vincolo-m16*`, vero. Resta solo il rilievo 1.
- **05 n. 4:** asterisco, "da capo" e §5 giusti: 88 calendari, 6 con `"pubblicato": false`, 11 + 3 corse.
- **05 n. 5:** la voce "riporto" va in `misura_fpga`: lì `W` c'è a tutte le chiamate di `verifica`, anche quella del B 3.
- **05 n. 6:** README giusto: `lr10-p5-vecchio.pkl` nei file del progetto ha impronta `5fe5fa7b…`, il nuovo `cbd5de0d…`. **05 n. 7:** scritto in §6. **06 n. 3:** frase corretta.
- **06 n. 4 (salto in `corri.sh`):** provato in una copia con un `conta_riporti.py` finto: cartella vuota → 14 corse rifatte; tutto pieno → 0; manca un `.json` o i `.tsv` di una corsa → solo quella; ci sono solo i `.tsv` di `-dacapo` → la corsa semplice si rifà;
  una corsa che fallisce → uscita 123; un `.tsv` mancante su più → il confronto si ferma, uscita 1. Nessun falso "uguali".

## Altro controllato, regge
- Tabella di §1: 30 righe uguali ai `.json` (VCPL, legami, catene, direzione, cicli). `conta.sh` rilanciato: identico a `conto-awk.txt`, 88 righe.
- `conta_riporti.py` di oggi rilanciato su `m1_k4_Lf2_s2` e `m1_k16_Lf2_s2 --vincolo gruppi2`: `.json` identici byte per byte. Impronte dei due chip giuste. Nessun file di altri cambiato, nessun segreto.
- EDGE-CASE AUDIT (inline): niente di nuovo. Specialisti: nessun altro difetto.

Pre-Landing Review: 2 rilievi (0 critici). Gate edits: none (nessuna prova o soglia allentata).

PULITO: CRITICO 0, ALTO 0, MEDIO 0, BASSO 2
