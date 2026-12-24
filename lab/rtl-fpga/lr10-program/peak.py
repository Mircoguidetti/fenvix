"""Runs a command and prints its time and the peak memory of its largest process. Usage: python3 -I peak.py LABEL COMMAND..."""
import resource
import subprocess
import sys
import time

start = time.time()
code = subprocess.run(sys.argv[2:], check=False).returncode
peak = resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss / 1024
print(f'{sys.argv[1]}: exit {code}, {time.time() - start:.1f} s, peak {peak:.0f} MiB', flush=True)
sys.exit(code if code >= 0 else 1)
