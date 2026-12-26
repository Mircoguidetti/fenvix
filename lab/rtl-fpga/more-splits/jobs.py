"""The jobs written in run.txt, one for each line `WEIGHT-SEED-EPSILON SHA SEED KIND`, as GitHub wants them."""
import json
import os

with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'run.txt'), encoding='utf-8') as f:
    print(json.dumps([x.strip() for x in f if x.strip() and not x.startswith('#')]))
