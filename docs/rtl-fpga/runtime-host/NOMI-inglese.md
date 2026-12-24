# Il programma dell'host in inglese: nomi vecchi e nuovi (23/12/2026)

Serve a leggere i rapporti in `gstack/` fino a `10`, che usano i nomi di prima. Il codice di prima è al commit `86e3ac6a`.
**Cosa ha verificato:** i nomi vengono dalla tabella usata per tradurre. **Cosa NON ha verificato:** niente altro. Le chiavi del file del programma (ISA v4 §8) e i nomi di `fase1/fnxir` e `fase2/compilatore` non sono cambiati.

## File
| Prima | Adesso |
| --- | --- |
| `LEGGIMI.md` | `README.md` |
| `include/fnx_strada.h` | `include/fnx_backend.h` |
| `src/programma.c` | `src/program.c` |
| `src/stato.c` | `src/state.c` |
| `src/derivati.c` | `src/derived.c` |
| `src/corsa.c` | `src/run.c` |
| `src/interno.h` | `src/internal.h` |
| `prove/prove.py` | `tests/run_tests.py` |
| `prove/finta.py` | `tests/fake.py` |
| `prove/sequenze.py` | `tests/sequences.py` |
| `prove/lib.py` | `tests/lib.py` |
| `prove/memoria.c` | `tests/memory.c` |
| `prove/guasti.py` | `tests/faults.py` |
| `prove/guasti-noti.txt` | `tests/known-faults.txt` |
| - | `tests/fault-choices.txt` (nuovo: quale guasto si fa su ogni riga) |

## Interfaccia per chi usa la libreria (`fnx_rt.h`)
| Prima | Adesso |
| --- | --- |
| `FNXRT_EARGOMENTI` | `FNXRT_EARGUMENT` |
| `FNXRT_EBANCO` | `FNXRT_EBENCH` |
| `FNXRT_EMACCHINA` | `FNXRT_EMACHINE` |
| `FNXRT_EMEMORIA` | `FNXRT_EMEMORY` |
| `FNXRT_ENONADATTO` | `FNXRT_EUNSUITABLE` |
| `FNXRT_EPROGRAMMA` | `FNXRT_EPROGRAM` |
| `FNXRT_ESTATO` | `FNXRT_ESTATE` |
| `FNXRT_ESTRADA` | `FNXRT_EBACKEND` |
| `FNXRT_ETEMPO` | `FNXRT_ETIMEOUT` |
| `FNXRT_INGRESSO` | `FNXRT_INPUT` |
| `FNXRT_MEMORIA` | `FNXRT_MEMORY` |
| `FNXRT_NESSUN_POSTO` | `FNXRT_NO_PLACE` |
| `FNXRT_PARTE` | `FNXRT_PART` |
| `FNXRT_PEZZO` | `FNXRT_CHUNK` |
| `FNXRT_PORTA_IN` | `FNXRT_PORT_IN` |
| `FNXRT_PORTA_OUT` | `FNXRT_PORT_OUT` |
| `FNXRT_REGISTRO` | `FNXRT_REGISTER` |
| `FNXRT_STATO` | `FNXRT_STATE` |
| `FNXRT_USCITA` | `FNXRT_OUTPUT` |
| `fnxrt_apri` | `fnxrt_open` |
| `fnxrt_avvisi` | `fnxrt_warnings` |
| `fnxrt_banco` | `fnxrt_bench` |
| `fnxrt_carica` | `fnxrt_load` |
| `fnxrt_cerca` | `fnxrt_find` |
| `fnxrt_chiudi` | `fnxrt_close` |
| `fnxrt_ciclo` | `fnxrt_cycle` |
| `fnxrt_condizione` | `fnxrt_condition` |
| `fnxrt_corri` | `fnxrt_run` |
| `fnxrt_deposita` | `fnxrt_deposit` |
| `fnxrt_errore` | `fnxrt_error` |
| `fnxrt_esito` | `fnxrt_outcome` |
| `fnxrt_foto` | `fnxrt_snap` |
| `fnxrt_foto_ciclo` | `fnxrt_snap_cycle` |
| `fnxrt_foto_leggi` | `fnxrt_snap_read` |
| `fnxrt_foto_libera` | `fnxrt_snap_free` |
| `fnxrt_foto_salva` | `fnxrt_snap_save` |
| `fnxrt_fotografa` | `fnxrt_snapshot` |
| `fnxrt_gruppi_in_coda` | `fnxrt_queued_groups` |
| `fnxrt_imposta` | `fnxrt_set` |
| `fnxrt_ingresso` | `fnxrt_set_input` |
| `fnxrt_leggi` | `fnxrt_read` |
| `fnxrt_parole_ingressi` | `fnxrt_input_words` |
| `fnxrt_parole_uscite` | `fnxrt_output_words` |
| `fnxrt_quanti` | `fnxrt_count` |
| `fnxrt_ripristina` | `fnxrt_restore` |
| `fnxrt_scarta_gruppi` | `fnxrt_drop_groups` |

## Verso la macchina (`fnx_backend.h`)
| Prima | Adesso |
| --- | --- |
| `fnx_strada` | `fnx_backend` |
| `fnx_corsa` | `fnx_run` |
| `fnx_posto` | `fnx_place` |
| `FNX_TESTO` | `FNX_TEXT` |
| `FNX_NEL_GRUPPO` | `FNX_MAX_WORDS` |
| `FNX_INDIRIZZO` | `FNX_ADDRESS` |
| `programma`, `avvisi`, `carica`, `leggi`, `scrivi`, `scrivi_ciclo` | `program`, `warnings`, `load`, `read`, `write`, `write_cycle` |
| `ingressi_fermi`, `corsa`, `posto`, `fuori`, `arriva` | `held_inputs`, `run`, `place`, `outside`, `arrives` |
| `gruppo`, `uscite`, `maschera`, `fermi`, `reattivo` | `group`, `outputs`, `mask`, `held`, `reactive` |

## Prove
| Prima | Adesso |
| --- | --- |
| `prova_accessi` | `check_accesses` |
| `prova_condizioni` | `check_conditions` |
| `prova_confini` | `check_bounds` |
| `prova_dal_banco` | `check_from_bench` |
| `prova_errori_banco` | `check_bench_errors` |
| `prova_file_foto` | `check_snap_file` |
| `prova_forma` | `check_shape` |
| `prova_guasti_strada` | `check_backend_faults` |
| `prova_json` | `check_json` |
| `prova_limiti` | `check_limits` |
| `prova_memoria` | `check_memory` |
| `prova_operazioni` | `check_operations` |
| `prova_programmi` | `check_programs` |
| `prova_sequenze` | `check_sequences` |
| `prova_sha256` | `check_sha256` |
| `prova_sporco` | `check_dirty` |
| `prova_strada_rotta` | `check_broken_backend` |
| `MIRATI`, `MIRATE`, `ORDINE`, `NOTI` | `TARGETED`, `TARGETED_TESTS`, `ORDER`, `KNOWN` |
| `--processi`, `--semi`, `--giro`, `--parte` | `--processes`, `--seeds`, `--round`, `--part` |
| NON PRESO, preso, non finisce, non compila, UCCISO | NOT CAUGHT, caught, does not finish, does not compile, KILLED |

## Parole
| Prima | Adesso |
| --- | --- |
| strada | backend |
| banco | bench |
| esito | outcome |
| fotografia | snapshot, snap |
| pezzo di una corsa | chunk |
| pezzo di un registro | part |
| pacco | pack |
| registro derivato | derived register |
| ingressi fermi | held inputs |
| a flusso | streaming |
| reattivo | reactive |
| fermata | stopped |
| maschera | mask |
| parola delle condizioni | word of the conditions |
| posto | place |
| copie di fuori | outside copies |
| padrone | master |
| voce | entry |
| classe | scope |
| tipo | type |
| riporto | carry |
| anticipo | lookahead |
| macchina finta | fake machine |
| riferimento | reference |
| guasto | fault |
| guasto noto | known fault |
