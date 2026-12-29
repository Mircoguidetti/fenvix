# FILE:TOP NAME HI LO: the two sides of some bits, with the lets opened
import sys; sys.path.insert(0,"."); import proof
from bitwuzla import Kind
def ask(s,m,model,rules,pairs,*a):
    for n,x,y in pairs:
        if n==sys.argv[2]:
            for z in (x,y):
                b=model.values.get(z); print(b is not None and [p.w for p in b.parts][:6]); p=model.part(b if b is not None else model.value_of_term(z),int(sys.argv[4]),int(sys.argv[3])-int(sys.argv[4])+1); print(str(model.term(p))[-1500:])
    sys.exit()
proof.Proof.ask=ask; proof.main(sys.argv[1:2])
