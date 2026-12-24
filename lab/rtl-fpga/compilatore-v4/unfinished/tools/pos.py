import sys,random; sys.path.insert(0,'/tmp/mut/compilatore-v4')
import coverage_check as V
every={f'{m} | {n}':(m,k) for m in V.MODULES for k,n in enumerate(V.mutations(m))}
todo=list(every); random.Random(0).shuffle(todo); at={n:i for i,n in enumerate(todo)}
import re
p=[at.get(re.sub(r'^listed, but a test notices \(.*?\)+: ','',l.rstrip('\n'))) for l in open('/tmp/off.log')]
print(len(todo),[x for x in p if x is not None][-8:])
