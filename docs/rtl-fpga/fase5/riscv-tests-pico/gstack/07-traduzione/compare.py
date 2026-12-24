"""Checks that the English version of riscv-tests-pico does the same things as the Italian one.

  git worktree add /tmp/before 86e3ac6a      # the last commit with the Italian version
  python3 compare.py /tmp/before .           # from the root of the repository

- Python: same tree of the code, names one to one inside every function, same numbers in the texts under 200 characters (compare.py of runtime-host does it);
- .S and .v files: the same lines once the comments are removed, apart from the two macros PROVA and PROVA_RET;
- a text or keyword translated in one place is translated in the same way everywhere (KEEP has the exceptions, with the reason);
- results: every row is exactly the row of before with its words translated (WORDS), apart from the seconds. The results must have been
  redone with the new code: a file equal to the one of before is an error, a hand-translated copy is not noticed.
A name or a message left in Italian everywhere is not noticed: that is for the person who reads.
Then it prints the pairs of short texts, and the texts left as they were, to be read by a person. Exits with 1 if something differs."""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(HERE, '..', '..', '..', '..', 'runtime-host', 'gstack', '11-traduzione'))
import compare as C  # noqa: E402

FOLDER = 'lab/rtl-fpga/fase5/riscv-tests-pico'
CODE = {'avvio.S': 'start.S', 'chip_muldiv.v': 'chip_muldiv.v', 'nostri/sltu.S': 'ours/sltu.S'}
RESULTS = {'risultati/prova.txt': 'results/run.txt', 'risultati/guasti.txt': 'results/faults.txt'}
WORDS = [line.split(' = ') for line in """# Guasti messi apposta in prova.py (guasti.py; fase1 e fase2 al commit = # Faults made on purpose in run_tests.py (faults.py; fase1 and fase2 at commit
# Test RISC-V del PicoRV32 sul modello C++ contro Verilator (prova.py; fase1 e fase2 al commit = # RISC-V tests of PicoRV32 on the C++ model against Verilator (run_tests.py; fase1 and fase2 at commit
; tutto MISURATO = ; everything MEASURED
NON PRESO  = NOT CAUGHT 
preso      = caught     
TUTTI PRESI = ALL CAUGHT
TUTTO PASSATO = ALL PASSED
(preparazione = (preparation
, corse  = , runs 
esito:  = outcome: 
: modulo  = : module 
 operazioni,  =  operations, 
 registri; =  registers;
programma cicli accessi hash_finale bit_stretti bit_X esito = program cycles accesses final_hash strict_bits X_bits outcome
: passati  = : passed 
 passato =  passed
7 su 37 della raccolta e 1 su 1 nostri = 7 of 37 of the collection and 1 of 1 ours
5 su 45 della raccolta e 1 su 1 nostri = 5 of 45 of the collection and 1 of 1 ours
; cicli confrontati  = ; cycles compared 
; nomi mai confrontati in modo stretto in nessuna corsa:  = ; names never compared strictly in any run: 
solo errore del modello = model error only
errore del modello = model error
ERRORE DEL MODELLO:  = MODEL ERROR: 
DIFFERENZA CON VERILATOR:  = DIFFERENCE FROM VERILATOR: 
COPERTURA DEI NOMI:  = COVERAGE OF THE NAMES: 
senza Verilator:  = without Verilator: 
testo sbagliato = wrong text
 istruzione  =  instruction 
40 istruzioni cambiate (seme 1, programmi  = 40 instructions changed (seed 1, programs 
almeno 16 differenze con Verilator = at least 16 differences from Verilator
nessuna = none
differenza = difference
niente = nothing
(guasto) = (fault)
valore atteso sbagliato in add.S = wrong expected value in add.S
testo 'add..ERROR = text 'add..ERROR
"testo ' = "text '
valore di fine  = final value 
 sul chip base (trap) =  on the base chip (trap)
tetto di 500 cicli = limit of 500 cycles
il chip non si è fermato entro il tetto di cicli = the chip did not stop within the cycle limit
elenco giusto: non si ferma = right list: it does not stop
programma tolto dalla cartella: programmi diversi dai 45 attesi: mancano ['xor'], in più [] = program removed from the folder: programs other than the 45 expected: missing ['xor'], extra []
fase1 diversa dal commit fissato: fase1/, fase2/ o isa.csv diversi dal commit = fase1 different from the fixed commit: fase1/, fase2/ or isa.csv differ from commit
 cambiato al ciclo 500 in  =  changed at cycle 500 in 
registro con un nome inventato = register with an invented name
mul/inventato = mul/invented
seconda corsa diversa: ["la corsa con il solo modello è diversa: = second run different: ["the run with the model alone is different:
 contro  =  against 
verdetto giusto: nessun errore = right verdict: no error
verdetto: un programma non corso: ['i programmi corsi non sono quelli attesi'] = verdict: a program not run: ['the programs run are not the expected ones']
verdetto: un programma non passato: ['programmi non passati'] = verdict: a program not passed: ['programs not passed']
verdetto: un nome mai stretto in più: ["nomi mai stretti diversi da quelli dichiarati = verdict: one more never-strict name: ["never-strict names other than the declared ones""".split('\n')]
# texts with more than one translation: each is both a key of ours and a key of what fase1 and fase2 give
KEEP = {'cicli': {'cicli', 'cycles'}, 'mai_stretti': {'mai_stretti', 'never_strict'}, 'nome': {'nome', 'name'}}


def code(text, file):
    mark = '//' if file.endswith('.v') else r'(?<!\S)#(?!include|define|undef|if|el|endif)'
    lines = [re.sub(rf'\s*{mark}.*', '', r) for r in re.sub(r'\bPROVA(?=\b|_RET)', 'PROGRAM', text).split('\n')]
    return [r for r in lines if r.strip()]


def rows(text, translate):
    """the rows without the seconds; the ones of before in the words of today, with the message of the model cut at 90 characters as faults.py does"""
    if translate:
        names = {a: b for a, b in WORDS}
        text = re.sub('|'.join(map(re.escape, sorted(names, key=len, reverse=True))), lambda m: names[m.group(0)], text)
        text = re.sub(r'(?m)^(  core .*?; (?:add|lb|sh|bge): )(.*)$', lambda m: m[1] + m[2][:90], text)
    return [re.sub(r'\d+ s\b', '', r) for r in text.split('\n')]


def main():
    before, after = (os.path.join(os.path.abspath(p), FOLDER) for p in sys.argv[1:3])
    for a, b in CODE.items():
        x, y = code(C.read(before, a), a), code(C.read(after, b), b)
        if x != y:
            C.problem(f'{a}: {[(p, q) for p, q in zip(x, y) if p != q][:3]}')
        print(f'{b}: {len(y)} lines of code')
    read = C.read
    C.read = lambda folder, name: read(folder, name).replace('from prova import', 'from run_tests import')
    C.PY_FILES = {'prova.py': 'run_tests.py', 'guasti.py': 'faults.py'}
    changed = C.compare_python(before, after)
    for x, ys in C.texts.items():
        if len(ys) > 1 and ys != KEEP.get(x):
            C.problem(f'{x!r} has more than one translation: {sorted(map(str, ys))}')
    for a, b in RESULTS.items():
        if read(before, a) == read(after, b):
            C.problem(f'{b}: not redone with the new code')
            continue
        x, y = rows(read(before, a), True), rows(read(after, b), False)
        for p, q in zip(x, y):
            # faults.py cuts the message of an instruction at 90 characters: with words of another length it ends at most 8 letters before or after
            cut = p.startswith('  core') and min(len(p), len(q)) > 100 and abs(len(p) - len(q)) <= 8 and (p.startswith(q) or q.startswith(p))
            if p != q and not cut:
                C.problem(f'{b}:\n    {p}\n    {q}')
        if len(x) != len(y):
            C.problem(f'{b}: {len(x)} rows, now {len(y)}')
        print(f'{b}: {len(y)} rows compared')
    print('left as they were:', sorted(x for x, ys in C.texts.items() if ys == {x} and isinstance(x, str) and re.search('[a-z]{3}', x) and len(x) < 60))
    for a, b in sorted((str(a), sorted(map(str, b))) for a, b in changed.items() if len(str(a)) < 60):
        print(f'  {a!r} -> {" / ".join(b)!r}')
    print(f'{len(C.problems)} differences')
    sys.exit(bool(C.problems))


if __name__ == '__main__':
    main()
