"""What run.txt asks for, as GitHub wants it: `machines N`, how many may work at the same time (9 with those of the other runs), and one job for each line
`WEIGHT-SEED-EPSILON SHA SEED KIND`."""
import json
import os

with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'run.txt'), encoding='utf-8') as f:
    lines = [x.strip() for x in f if x.strip() and not x.startswith('#')]
machines, jobs = int(lines[0].removeprefix('machines ')), lines[1:]
assert 1 <= machines <= 9 and jobs and all(len(x.split()) == 4 for x in jobs) and len(set(jobs)) == len(jobs)
print(f'machines={machines}\njobs={json.dumps(jobs)}')
