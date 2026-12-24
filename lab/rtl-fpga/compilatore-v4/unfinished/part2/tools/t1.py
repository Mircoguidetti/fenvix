import sys; sys.path.insert(0,'/tmp/p2/compilatore-v4')
import prove as P, json, time
t=time.time(); n=0; diff=0
for s in range(int(sys.argv[1]), int(sys.argv[2])):
    f,F,o,kw=P.caso(s)
    import random
    r=random.Random(s)
    o.exchange=r.choice([0,r.randrange(1,60),r.randrange(1,3000)]); o.batches_per_pair=r.randint(1,7); o.row_cost=P.C.Fraction(r.randrange(0,40),r.choice([1,7,10]))
    try: doc,prog,info=P.C.compila(f,F,o,**kw)
    except (P.C.ErroreCompila4,P.morti.ErroreMorti) as e:
        if 'controllo' in str(e): print(s,str(e)[:400])
        continue
    n+=1; b=info['batches']; diff+=any(x and x['exchange'] for x in info['scelti'])
    e=P.esegui(f,doc,prog,20,s,tolti=info['tolti'])
    if e: print(s,'WRONG',e)
print(n,diff,time.time()-t)
