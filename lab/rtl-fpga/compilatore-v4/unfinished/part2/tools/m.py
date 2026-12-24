import sys; sys.path.insert(0,'/tmp/p2/compilatore-v4')
import coverage_check as V
for m in ('batches','check_batches','compila4','tempi','registri4'): print(m,len(V.mutations(m)))
