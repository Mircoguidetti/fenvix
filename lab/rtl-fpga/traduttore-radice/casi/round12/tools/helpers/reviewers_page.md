# Common part of the task (three readers get this same page; each one works alone)

**What is under review.** A translator from Verilog/SystemVerilog to a netlist language (FNX-IR v2), in `lab/rtl-fpga/traduttore-radice/front/` (Python). It reads the tree that Verilator 5.054 (not modified) dumps after some of
its passes, runs the processes symbolically and writes a netlist. The judge (`check.py`, `bench.py`) runs the netlist next to the C++ model of Verilator, tick by tick. The plan is `docs/rtl-fpga/traduttore-radice/PIANO.md`,
the handoff `CONSEGNA.md` in the same folder, how to start things `lab/rtl-fpga/traduttore-radice/LEGGIMI.md`. The rules of the project are in `CLAUDE.md` at the top of the repository.

**The question.** Is there still a way for the translator to give a WRONG VALUE WITHOUT SAYING SO (no stop, no NOTE on the point), to break, to stop legal common code that the plan does not list as stopped, to be far too slow, or for
the judge to miss or excuse a wrong value? Is what the documents say true? The newest code is `git diff c20d7f0d..HEAD -- lab/rtl-fpga/traduttore-radice/front` ; the whole translator is `git diff 4e21426c..HEAD` on the same folder
(it is all in scope). Earlier reports of other reviewers are in `docs/rtl-fpga/traduttore-radice/gstack/`: do not trust that what they found is closed, and do not stop at what they looked at: look where nobody looked.

This is the fifteenth reading of round 12: the first four each found critical defects, the fifth two high ones, the sixth six high ones, the seventh two critical and ten high ones, the eighth seven high ones, the ninth five high ones, the tenth four high ones, the eleventh five high ones, the twelfth one critical and seven high ones, the thirteenth six high ones (a crash, two missing notes, three times), the fourteenth four (two missing notes, two times); a separate hunt with a second simulator found 11 silent errors in an older version, 3 of which were still there; in every reading some were born with the corrections of the reading before, or were only half closed by them. So look hard at the newest diff, and at what the newest diff may have made worse.

**What counts as a finding.** Only what is serious and PROVEN: for each finding a small circuit (or a command) that you ran, its output, and why the right value is the right one (the standard, or several versions of Verilator: normal, `-O0`, `-O3`,
`--public-flat-rw`). "It could be" is not a finding. A vote for each: CRITICO (wrong value in silence, different from every version of Verilator and from the standard), ALTO (two answers of Verilator without a NOTE; crash;
the judge excuses or misses a wrong value; minutes of time on ordinary code), MEDIO (false stop of common code not listed in section 3 of the plan, false NOTE that can hide a difference, a wrong statement in the documents that changes what a reader would do),
BASSO (the rest). A form that stops with a message and is listed in section 3 of the plan is not a finding. Before you write a finding, try to prove yourself wrong. If you find nothing serious, say so: do not inflate.

**Outcome.** The first line of your report is `PULITO` (zero CRITICO and zero ALTO proven) or `NON PULITO`, with the count per vote. Then a table of the findings, then for each one: circuit, command, output, line of the code, how it could be corrected.
Then "Cosa ho verificato / cosa NON ho verificato", with the number of circuits. Write in Italian, simple words.

**Practical.**
- Environment: `source /home/claude/strumenti/ambiente.sh; export LD_LIBRARY_PATH=/home/claude/strumenti/inst/lib PYTHONDONTWRITEBYTECODE=1` and `TMPDIR=` your own `tmp` folder. Sources of Verilator: `/home/claude/strumenti/src-verilator/src` (read only).
- From `front/`: `python3 -I check.py FILE.sv TOP - clk=2` judges one circuit (add `FRONT_PLAIN=all` in the environment to compare also with `-O0`); `python3 -I fuzz.py COUNT SEED 0/1 2 GENERATOR` judges random circuits (use seeds from 800,000,000 to 899,999,999; the youngest generator is `p_begin`); `known.py` the known ones; `scale.py` (new) how the time grows with the size on 26 families of circuits: a family that it does not have is a good place to look.
- Work ONLY inside your own folder (given below). Your copy of the repository is `repo/` in it: you may change it to try things. Never touch `/home/claude/fenvix`, never push, never commit elsewhere, never write to GitHub or to any outside service. Save circuits in `findings/`, scripts in `tools/`.
- The files of ChiBench from place 4,000 on (seed 20261223) are a closed exam: never open them. Do not run the whole known list or the long runs of the project: they run elsewhere.
- The machine has 4 cores for three readers: at most 2 processes of yours at once. Every command under about 100 seconds (split long work, or run it in the background and read it later). Stop only what you started. Do not use more than 3 GB of memory.
- Limit yourself to about 90 minutes in all, and write `report.md` in your folder as you go, so that nothing is lost. Your last message must be the first line of the report, the table of the findings, and the path of the report.
- The disk is shared too: the tree that Verilator writes grows quickly on circuits with thousands of processes. Look at the size before you try more than 5,000 of them, and never leave more than 5 GB in your folder.
- Known and written, so not a finding by itself: an outcome `no witness` of the judge (every model of Verilator is wrong in the same place, with the note) has to be worked out by hand (`by_hand.py`); it is a finding only if the value worked out by hand is not ours, or if the judge says it where a model of Verilator is right.
- In the same way, `different` or `unwarned` on a circuit that writes past the last word of a wide vector: Verilator writes over its own variables. `guarded.py FILE.sv:TOP` judges it with a copy of its library that does not; it is a finding only if it is different there too, or if that copy itself is wrong, or if there is no note.
- Never use `pkill -f` or `killall`: other readers and other jobs run programs with the same names. Stop your own by process id.
- The expected outcomes in `casi/known.tsv` are those with `FRONT_PLAIN=all`. Without it some circuits give another one, and that is not a finding.
- Known and written, so not a finding: the forms where Verilator does not do what the standard says and the translator does the same as Verilator, WITH a note (`standard.py`, rule R5 of the plan). It is a finding if such a form has no note.
