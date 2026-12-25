"""The list of the jobs of .github/workflows/compiler-v4.yml, as JSON: every long test of the compiler, one command for each machine."""
import json

MUTANTS, REASONS = 18, ('dividi4 fronte', 'compila4 documento morti', 'tempi registri4 processi controlla4 batches check_batches')
JOBS = {'faults-0': 'prove.py guasti', 'faults-5000': 'prove.py guasti --da 5000', 'room': 'prove.py room --quanti 1600', 'disk': 'prove.py disco --quanti 2400',
        'case': 'prove.py caso --quanti 2400', 'same': 'prove.py uguale --quanti 1600', 'split': 'prove.py riparto --quanti 1600', 'batches': 'test_batches.py'}
JOBS |= {f'mutants-{i}': f'coverage_check.py mutants --part {i} {MUTANTS}' for i in range(MUTANTS)}
JOBS |= {f'reasons-{i}': f'coverage_check.py reasons --modules {m}' for i, m in enumerate(REASONS)}
print(json.dumps([{'name': n, 'command': c} for n, c in JOBS.items()]))
