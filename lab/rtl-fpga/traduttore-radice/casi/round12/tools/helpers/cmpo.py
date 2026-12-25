import sys,collections
A,B=({tuple(l.split("\t")[:2]):l.rstrip("\n").split("\t",2)[2] for l in open(f)} for f in sys.argv[1:3]); n=0; k=lambda x:x.split()[0] if x.split() else x
print(len(A),len(B),collections.Counter((k(A[x]),k(B[x])) for x in A if x in B and k(A[x])!=k(B[x])))
for x in A:
    if x in B and A[x]!=B[x]: n+=1; print(*x,"|",A[x][:200],"->",B[x][:200]) if n<int(sys.argv[3] if len(sys.argv)>3 else 60) else None
print(n)
