import json,glob,sys
d=sys.argv[1]; t=json.load(open(glob.glob(d+'/*_width.tree.json')[0])); ad={}
def walk(n):
    if isinstance(n,dict):
        if n.get('addr'): ad[n['addr']]=n
        for v in n.values(): walk(v)
    elif isinstance(n,list):
        for x in n: walk(x)
walk(t)
def dt(n):
    d=ad.get(n.get('dtypep'),{}); return f"{'s' if d.get('signed') else 'u'}{d.get('range','1b') if d.get('type')=='BASICDTYPE' else d.get('type')}"
def show(n,k=0):
    print('  '*k,n['type'],n.get('name',''),n.get('loc'),dt(n),n.get('declRange',''))
    for v in n.values():
        if isinstance(v,list):
            for x in v:
                if isinstance(x,dict) and 'type' in x: show(x,k+1)
def f(n):
    if isinstance(n,dict):
        if n.get('type') in ('ASSIGNDLY','ASSIGN') and any(1 for x in [1]): show(n)
        else:
            for v in n.values(): f(v)
    elif isinstance(n,list):
        for x in n: f(x)
f(t)
