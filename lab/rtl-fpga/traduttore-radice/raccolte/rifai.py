# rifà casi già scelti (file di esiti) con un'altra sonda: rifai.py ESITI.json PROVA MODO [filtro]
import os,sys; QUI=os.path.dirname(os.path.abspath(__file__)); LAV=os.environ.get('RACC_LAVORO','/tmp/racc-lavoro'); sys.path.insert(0,QUI)
import json
import pilota as K, collections, re
from concurrent.futures import ThreadPoolExecutor
O=json.load(open(sys.argv[1])); K.PROVA=sys.argv[2]; K.MODO=sys.argv[3]; fl=sys.argv[4] if len(sys.argv)>4 else 'DIVERSO'
C=[(o[0],o[1],o[2]) for o in O if fl in o[3]]
with ThreadPoolExecutor(3) as ex: R=list(ex.map(K.caso,C))
print(len(C),dict(collections.Counter(re.sub(r':.*','',r[3]) for r in R)))
for r in R:
    if 'passa' not in r[3]: print(r[1].split('/')[-1],r[2],r[3][:260])
json.dump(R,open(sys.argv[1].replace('.json','_rifatti.json'),'w'))
