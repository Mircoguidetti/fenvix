# Nomi vecchi e nuovi dello scambio (bozza del 24/12/2026)

**Bozza: decisa da Claude, da rivedere; nel codice non è ancora applicata.** La tabella finale la scrive il programma di traduzione, dai nomi usati davvero.

**File:** `LEGGIMI.md`→`README.md`, `banco/`→`bench/`, `banco.cpp`→`bench.cpp`, `dirette.h`→`direct.h`, `durata.h`→`duration.h`, `memoria.h`→`memory.h`, `vera.cpp`/`vera.py`/`vera_top.sv`→`real_cores.cpp`/`real_cores.py`/`real_cores_top.sv`,
`costruisci.sh`→`build.sh`, `guasti.py`→`faults.py`, `prove.py`→`all_tests.py`, `stima_yosys.sh`→`yosys_area.sh`, `risultati/`→`results/` (`tests`, `duration`, `faults`, `yosys-area`), `fnxs_scambio`→`fnxs_exchange`,
`fnxs_manda`→`fnxs_send`, `fnxs_ricevi`→`fnxs_receive`, `genera_crc.py`→`make_crc.py`. Variabile `FNXS_CARTELLA`→`FNXS_BUILD`.

**Parole:** riga=line, lotto=lot, corsa=run, anello=ring, campanello=bell, testata=header, credito=credit, sguardo=poll, coda=tail, letto=head, giro=wrap, rilettura=reread, partecipante=participant, acceso=on, fermo=stopped,
niente=idle, sessione=session, cadenza=cadence, posto=place, tratto=span.

**Interfaccia per l'host:** `fnxs_accendi`→`fnxs_turn_on`, `fnxs_spegni`→`fnxs_turn_off`, `fnxs_manda`→`fnxs_send`, `fnxs_ricevi`→`fnxs_receive`, `fnxs_rendi`→`fnxs_give_back`, `fnxs_credito`→`fnxs_take_credit`, `fnxs_gira`→`fnxs_flush`,
`fnxs_niente`→`fnxs_idle`, `fnxs_guarda`→`fnxs_look`, `fnxs_suona`→`fnxs_ring_bell`, `fnxs_stato`→`fnxs_status`, `fnxs_avanti`→`fnxs_advance`, `fnxs_posto`→`fnxs_place`, `fnxs_zona`→`fnxs_zone_bytes`, `fnxs_anello_byte`→`fnxs_ring_bytes`,
`fnxs_off_anello`→`fnxs_ring_offset`, `fnxs_off_camp`→`fnxs_bell_offset`, `fnxs_piattaforma`→`fnxs_platform`, `fnxs_lotto`→`fnxs_lot`. Campi: `tutte`→`all`, `vir`→`virt`, `fis`→`phys`, `leggi`→`read`, `scrivi`→`write`, `aspetta_us`→`wait_us`,
`errore`→`error`, `mandati`→`sent`, `messaggi`→`messages`, `riletture`→`rereads`, `cadenza`→`cadence`, `coda`→`tail`, `letto_da`→`head_to`, `letto`→`head`, `detto`→`told`, `scritta`→`peer_tail`, `rendi`→`give_back`, `avuti`→`got_back`.

**RTL:** `manda`/`ricevi`→`sender`/`receiver`, `anello_a`→`ring_a`, `attesa`→`credit_wait`, `an_scrivo`→`ring_write`, `an_leggo`→`ring_read`, `camp`→`bell`, `attivo`→`active`, `quieto`→`quiet`, `conta`→`counters`, `mio_*`→`self_*`,
`coda_da`→`tail_to`, `letto_da`→`head_to`, `letto_mio`→`head_from`, `CONFERME`→`MAX_WRITES`, `azzera`→`clear`, `a_giro`→`round_robin`, `crc_pezzi/unisci/avanti/campo`→`crc_pieces/join/advance/field`, `sg_*`→`poll_*`,
stati `P_`, `E_`, `C_`: `SCEGLI/CONTA/DECIDI/FAI`→`CHOOSE/COUNT/DECIDE/DO`, `CAMP/RIGHE`→`BELL/LINES`, `APRI/TRATTO/EMETTI`→`OPEN/SPAN/ISSUE`; `o_pronto/lotto/corsa/riga/ultima`→`o_ready/lot/run/line/last`.

**Prove:** famiglie `caso→random`, `ordine→reorder`, `lontane→far`, `rxpronto→rxready`, `pieno→full`, `mestesso→self`, `spegni→stop`, `dirette→direct`, `durata→duration`; gruppi con i core veri `circuiti→circuits`, `densi→dense`, `cadute→crashes`,
`partenze→starts`, `uscite→outputs`, `ingressi→inputs`, `senza rst→no rst`. Stampe: `MALE`→`FAIL`, `bene`→`ok`. Guasti: `caught  ` / `ESCAPED `. Opzioni: `--veloce`→`--quick`, `--processi`→`--processes`. Chiave `riletture`→`rereads`.
Python: `libreria→library`, `macchina→machine`, `caso→run_case`, `CARTELLA→BUILD`, `FUNZIONI→FUNCTIONS`, `SENZA_RST→NO_RST`, `CASO→RANDOM`, `VERE→REAL`, `N_DIRETTE→N_DIRECT`; restano `CONF`, `RTL`, `A2`, `LR10`.
