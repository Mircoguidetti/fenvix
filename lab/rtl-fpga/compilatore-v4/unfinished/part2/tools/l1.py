"""L1: golden.txt of the first part against the new code, after dropping the written list of new things."""
import sys; sys.path.insert(0,'/tmp/p2/compilatore-v4')
import golden, prove as P
NEW={'exchange','batches_per_pair','row_cost','sends','period','batches','collection','out.batches.json'}
golden.TIMES = golden.TIMES | NEW
P.tempi.libreria(); P.veloce.libreria()
c=golden.check_all(4)
for k,n in sorted(c.items())[:30]: print(n,k[:200])
