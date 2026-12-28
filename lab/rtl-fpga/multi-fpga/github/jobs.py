"""The jobs written in run.txt, one for each line `SPLIT SEED KIND`, as GitHub wants them; or those of the file given (checks.txt)."""
import json
import os
import sys

with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), (sys.argv[1:] or ['run.txt'])[0]), encoding='utf-8') as f:
    print(json.dumps([x.strip() for x in f if x.strip() and not x.startswith('#')]))
