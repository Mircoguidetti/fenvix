import sys,os
sys.path.insert(0,os.environ['F'])
import fuzz
from concurrent.futures import ThreadPoolExecutor
for k in fuzz.REVIEWERS:
    s=list(range(50_000,50_060)); a={x:fuzz.circuit(x,k)[2] for x in s}; b={x:fuzz.circuit(x,k)[2] for x in reversed(s)}
    with ThreadPoolExecutor(4) as p: c=dict(zip(s,p.map(lambda x:fuzz.circuit(x,k)[2],s)))
    print(k,sum(a[x]!=b[x] for x in s),sum(a[x]!=c[x] for x in s), len(sys.path))
