# Compilatore per più FPGA: come si riprende (in pausa dal 28/12/2026)

**In breve.** Il compilatore è finito e revisionato (commit `1a11bbbc`, `gstack/08`: pulito). In pausa sono rimaste le prove che controllano le prove. Tutto è sul ramo `claude/project-thread-43o7eb`, **non unito** a `claude/agenti`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO, 28/12):** 1.799 programmi su 1.799 identici a prima; 102 guasti su 102 visti; tutte le prove di `tests.py` cambiate oggi, per intero, 0 sbagliati: `random` 2.000 casi, `rules` 3.000, `spoiled` 400, `remedies` 27, `files` 12.
- **NON verificato:** tutto quello che è scritto in "Che cosa manca". Le ultime correzioni ai documenti e a `mutants.txt` non le ha rilette nessuno.

## Che cosa manca, in ordine
1. **Quattro prove da scrivere** in `tests.py`: i chip sono già trovati, in `gstack/09`. Finché mancano, `coverage_check.py` dice `NOT SEEN` per quelle quattro modifiche, ed è giusto così.
2. **Trenta modifiche non viste da leggere** (elenco sotto): una prova, o una riga in `mutants.txt` con il motivo.
3. **La corsa delle modifiche a macchina, quasi da rifare.** Delle 8 parti della corsa GitHub 52311067324 (commit `c39d0ea5`, elenco vuoto) **solo la 1 è arrivata in fondo**. La 5 l'ho fermata io; le altre 6 sono cadute da sole: `coverage_check.py` si ferma quando una modifica fa cadere il processo delle prove con un segnale (6 o 11), invece di contarla come vista. Il contatore scrive ogni 50, quindi le provate sono almeno queste:

   | Parte | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
   | --- | --- | --- | --- | --- | --- | --- | --- | --- |
   | provate, su circa 338 | 200 | tutte | 200 | meno di 50 | 100 | 150 | meno di 50 | 50 |

   **Prima si corregge quel punto** (`attempt`: solo il segnale 9 vuol dire memoria finita), poi si rilanciano le parti tranne la 1. Con `--include-listed` la divisione in parti è quella di prima, ma i nomi nuovi di `mutants.txt` si riprovano.
4. **lr10 con `--keep-dead-state`,** prima e dopo: le due righe `lr10-record` sono già in `github/checks.txt`. Le impronte devono essere uguali; poi si scrivono in `github/golden_lr10.txt`. La corsa 52334501997 è stata annullata prima di partire.
5. **Revisione:** `review` completa e un revisore esterno nuovo su `git diff 1a11bbbc`, fino a "pulito".
6. **Unione** a `claude/agenti`. Al 28/12 nessun file è cambiato da tutte e due le parti. Dopo l'unione si rilancia `host-lane/words.py`, che là è cambiato.

Le prove lunghe partono quando cambia `github/checks.txt`, solo dal ramo scritto nel workflow. In coda ci sta una corsa sola: una nuova annulla quella che aspetta.

## Le trenta modifiche da leggere
```
compile_multi | Options.__init__ | without the last | ((NX >= 1 and NY >= 1 and (NX * NY <= compile_lane.CORES), f'torus {NX}x{NY}'), (every >= 1, f'memories in one core out of {every}'), (seeds, 'no seeds'), (exch | for good, what in ((NX >= 1 and NY >= 1 and (NX * NY <= compile_lane.CORES), f'torus {NX}x{NY}'), (every >= 1, f'memories in one core out of {every}'), (seeds, 'no seeds'), (exchange >= 1, f'exchange 
compile_multi | build | call removed | tell(f"{count} levels, deadlines: {[(t['part'], t['cycles']) for t in tried]}")
compile_multi | choose_deadlines | always the second | best[1] if best else low + o.exchange + o.L | aim = deadlines.shortest(behinds, low, best[1] if best else low + o.exchange + o.L)
compile_multi | compile_chip | if never | not out.machine.reattivo | if not out.machine.reattivo:
compile_multi | compile_chip | not caught | (program_images.ImagesError, lane.MODEL4.ErroreV4, modello_v5.ErroreV4, modello_v5.Errore) | try:
compile_multi | compile_chip | without the last argument | round(time.time() - t0, 1) | out.report = dict(isa=out.doc['isa'], fpgas=F, **facts, seeds={p: x.seed for p, x in placed.items()}, computation={p: min(x.computation, facts['cycles']) for p, x in placed.items()}, tried=tried, refu
compile_multi | main | without argument default | a.add_argument('--processes', type=int, default=1)
compile_multi | needed | constant + 1 | 1 | deliver = lambda f: sum((paths.LOADER4.CICLI_LOTTO + max(1, x.passi) for x in loader.arrivi[f] if x.tipo != 'ingresso'))
compile_multi | needed | without the filter | x.tipo != 'ingresso' | deliver = lambda f: sum((paths.LOADER4.CICLI_LOTTO + max(1, x.passi) for x in loader.arrivi[f] if x.tipo != 'ingresso'))
compile_multi | remove_old | without the last | ('.removed.txt', '.removed.txt.tmp') | for x in ('.removed.txt', '.removed.txt.tmp'):
deadlines | between | sorted -> list | sorted(set((owner[w] for w in late))) | for p in sorted(set((owner[w] for w in late))):
emit_multi | join | without the last argument | deadline.get(w, 0) | groups[deadline.get(w, 0)].append((s, w))
emit_multi | join | without the last | ('registri', 'uscite', 'memorie', 'ingressi') | for k in ('registri', 'uscite', 'memorie', 'ingressi'):
fast_multi | Machine.__init__ | always the first | LANE if at[1] == self.lane else NORMAL | base['end'] = base[at] + (LANE if at[1] == self.lane else NORMAL)
fast_multi | Machine.__init__ | sorted -> list | sorted(cores) | for at in sorted(cores):
fast_multi | Machine._table.stream | constant + 1 | 0 | k, more = (v.get('k', v.get('lo', v.get('v', 0))), v.get('w', 0)) #2
lane_choice | numbers | without argument strict | zip(s['parole'], s['next'], strict=True) | state = [(x, n) for s in W.stato.values() for x, n in zip(s['parole'], s['next'], strict=True)]
lane_choice | program | without the last argument | os.replace(part, name)
multi_graph | MultiGraph.duration | constant + 1 | 0 | return d + max(0, self.X - self.deadline.get(self.state_slots[z.dest], 0)) if self.leaves(z) else d #2
placement | Search.attempt | if never | broken | if broken:
run_chip | program | call removed | hold(held)
verify_multi | OneFpga.at_the_end | call removed | self.wrong('a word of a batch that nobody sends', s, *w)
verify_multi | OneFpga.batches | without the last | places | for q in places:
verify_multi | OneFpga.places_at_start | the first two swapped | ('registri', 'uscite') | for what in ('registri', 'uscite'):
verify_multi | OneFpga.places_at_start | without the last | places | if any((q[0] != self.part.p for q in places)):
verify_multi | check | slice without upper | sorted(set(outputs) ^ set(doc['uscite']))[:verify_program.SHOWN] | errors['outputs without one owner'] = sorted(set(outputs) ^ set(doc['uscite']))[:verify_program.SHOWN]
verify_multi | check | sorted -> list | sorted(set(owners) ^ set(doc['registri'])) | errors['registers without one owner'] = [*twice, *sorted(set(owners) ^ set(doc['registri']))][:verify_program.SHOWN]
work_folder | source_files | without the last | OURS | out = [os.path.join(lane.HERE, x) for x in OURS]
verify_multi | check | constant + 1 | 1 | if any((k > 1 for k in outputs.values())) or set(outputs) != set(doc['uscite']):
work_folder | _sha | slice without upper | h.hexdigest()[:16] | return h.hexdigest()[:16]
```
