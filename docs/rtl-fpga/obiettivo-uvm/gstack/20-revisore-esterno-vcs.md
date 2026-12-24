# Revisore esterno: la velocità di VCS su OpenTitan (24/12/2026)

Revisore indipendente, ha ricevuto solo i file e la domanda. Non ha usato una skill gstack.

## Verdetto: NON PULITO
**0 CRITICI, 1 ALTO, 1 MEDIO, 3 BASSI.** I numeri copiati e le formule sono giusti. È troppo forte la conclusione.

## Cosa ho verificato / cosa NON ho verificato
- **Verificato:** `vcs_public.py` e `.awk` danno l'uscita di `vcs_public.txt`. La formula è giusta: banco `b`, motore `e` volte VCS, guadagno `1/(b+1/e)`; con i pacchetti `(b/4+1-b)/(b/4+1/e)`. Con il banco al 20% e senza pacchetti il tetto è 5, quindi "5 volte non si raggiunge" è vero. Al 50% con i pacchetti il tetto è 5: "quasi" è giusto.
- **Verificato sul codice di OpenTitan, commit `9f20940d49` (quello del rapporto):** come si calcolano i tempi e il modello del clock.
- **Letto con lo strumento che riassume le pagine:** il rapporto dell'8/2/2025. Le 23 righe del CSV coincidono tutte. Anche i 100 MHz della scheda.
- **NON verificato:** ogni riga del rapporto una per una (lo strumento non dà la tabella intera); per quanto tempo ogni test gira a clock ridotto; quanto pesa il banco UVM.

## Rilievi

### 1. ALTO. "La velocità del motore conta poco" non segue dai dati
- **Testo:** "su un chip così VCS è tanto lento che la velocità del motore conta poco. **Decide quanto pesa il banco UVM.** […] Con i pacchetti e un banco al 20% sì".
- **Prova 1, la mediana viene da un solo tipo di test.** 12 righe su 23 sono `rom_e2e_*`, varianti dell'avvio dalla ROM: 276-306 cicli/s. Le altre 11 hanno mediana 574, quasi il doppio.
- **Prova 2, i test più corti vanno più veloci.** Stesso rapporto, stesso conto a 100 MHz: 26 test da 11 a 54 minuti, mediana 549; 53 test sotto gli 11 minuti, mediana 888 (592-1.563). Sono campioni scelti da me fra le righe lette, non tutte: fuori i test della sola rete interna (`xbar_*`), e fra quelli da 11 a 54 minuti fuori anche quelli con sonno o clock diverso dal normale.
- **Prova 3, il "sì" non vale sempre.** Con motore a 5 kHz, banco al 20% e pacchetti:

| VCS (cicli/s) | Guadagno | Motore minimo per 5 volte |
| --- | --- | --- |
| 306, mediana del documento | 7,6× | 2,6 kHz |
| 574, test lunghi non ROM | 5,2× | 4,8 kHz |
| 641, `chip_sw_lc_walkthrough_dev` | 4,8× | 5,3 kHz |
| 888, test sotto gli 11 minuti | 3,7× | 7,4 kHz |
| 999, `chip_csr_bit_bash` | 3,4× | 8,3 kHz |

- **Prova 4, la tabella del documento lo smentisce.** Con i pacchetti e il banco al 20%, da 5 a 64 kHz il guadagno raddoppia: da 7,6 a 15,5.
- **Testo sostitutivo, primo punto:** "Sui 23 letti VCS fa 276-999 cicli al secondo, mediana 306. La mediana è bassa perché 12 sono test di avvio dalla ROM (276-306); gli altri 11 hanno mediana 574. I test più corti vanno più veloci: mediana 888 su 53 test sotto gli 11 minuti."
- **Testo sostitutivo, conclusione:** "**Che cosa vuol dire:** contano tutti e due, il peso del banco e la velocità del motore. Senza pacchetti, con un banco al 20% o più, 5 volte non si raggiunge con nessun motore. Con i pacchetti e un banco al 20% si raggiunge se il motore fa almeno 2,6 kHz sul test mediano, 4,8 sui test lunghi non ROM e 8,3 sul più veloce dei 23. Con un banco al 50% 5 volte è il tetto e non si raggiunge."
- **Testo sostitutivo, sopra la tabella:** "La tabella usa la mediana di 306 cicli/s. Con 574, a 5 kHz e con i pacchetti, 7,6 diventa 5,2 e 3,4 diventa 2,6."

### 2. MEDIO. Mancano due test fra i più lunghi
- **Testo:** "I test più lunghi durano da 1,6 a 5,8 ore."
- **Prova:** il più lungo è `chip_sw_csrng_edn_concurrency_reduced_freq`, 5,988 ore e 147,709 ms. È fuori perché il clock è ridotto, ma il documento non lo dice. `rom_e2e_self_hash`, 2,311 ore e 27,203 ms, non ha un clock ridotto dichiarato e manca dal CSV: fa 327 cicli/s. Aggiungendolo i test sono 24 e la mediana è 317.
- **Testo sostitutivo:** aggiungere al CSV `rom_e2e_self_hash;2.311;27.203`, rifare i conti e scrivere: "I test più lunghi a clock pieno durano da 1,6 a 5,8 ore; uno a clock ridotto, escluso dal conto, ne dura 6,0."

### 3. BASSO. "A clock pieno" non è esatto
- **Prova:** in `hw/top_earlgrey/ip/ast/rtl/sys_osc.sv` il clock parte fra 25 e 60 MHz e va a 100 MHz solo dopo la calibrazione; con il jitter acceso oscilla fra 80 e 100. I tre `chip_sw_lc_walkthrough_*` chiamano `switch_to_external_clock()`, che senza altre opzioni usa un clock esterno di 48 MHz, per una parte del test.
- **Effetto:** i cicli veri sono uguali o meno di quelli calcolati, quindi VCS è uguale o più lento di quanto scritto. L'errore è a nostro sfavore.
- **Testo sostitutivo, nei limiti:** "i cicli sono contati a 100 MHz fissi: è un massimo, perché all'avvio e in alcuni test il clock è più lento".

### 4. BASSO. Un limite scritto non esiste
- **Testo:** "non è scritto se il tempo simulato è dello stesso test".
- **Prova:** `util/dvsim/SimResults.py`, `_add_run`: quando trova una corsa più lunga copia insieme `job_runtime` e `simulated_time` di quella corsa.
- **Testo sostitutivo:** "i tempi sono della corsa più lunga di ogni test, e il tempo simulato è della stessa corsa (`util/dvsim/SimResults.py`)".

### 5. BASSO. Le ore sono di CPU, non di attesa
- **Prova:** `util/dvsim/sim_utils.py`, `vcs_job_runtime`, legge la riga "CPU Time" del registro di VCS. Solo se manca, `Deploy.py` usa il tempo misurato dal lanciatore.
- **Testo sostitutivo, nei limiti:** "le ore sono il tempo di CPU dichiarato da VCS, senza compilazione né coda: l'attesa vera può essere più lunga".

## Una cosa da tenere presente, non è un rilievo
I kHz della tabella devono comprendere lo scambio di dati fra il computer del banco e la FPGA. Il documento non lo dice e nessuno l'ha misurato.
