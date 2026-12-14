# Revisore S giro 3 (rilievo G3-M2), metodo B indipendente: blocchi discreti (M=4000), un blocco alla volta, budget assoluto
# = rallentamento del caso D=25 (30% piu' freddo su NVMe). a=1, S_n=18,2. Uso: awk -f budget_fisso.awk </dev/null
function kprime(ln,   n,c){ c=0; n=0; while (n<M-1){ if (c+ln*R[M-n]>B) break; c+=ln*R[M-n]; n++ } return n }
function pool(ln,lp,cap,   n,c,i,k){ # greedy: blocchi spostati piu' caldi nel pool (fino a cap), resto NVMe
  best=0
  for (n=1;n<M-1;n++){ c=0; for(i=M-n+1;i<=M;i++){ if (i<=M-n+cap) c+=lp*R[i]; else c+=ln*R[i] } if (c>B) break; best=n }
  return best }
BEGIN{ M=4000; for(i=1;i<=M;i++) R[i]=1/i; SN=18.2
  B=0; kk=int(0.3*M+0.5); for(i=M-kk+1;i<=M;i++) B+=(SN+25)*R[i]
  split("0.90 0.49 0.29",P," "); split("0.016 0.08 0.18",S," "); split("VPS Azure8 dedicati",NM," ")
  for(s=1;s<=3;s++) for(d=1;d<=3;d++){ D=(d==1?25:(d==2?80:120)); ln=SN+D; k2=kprime(ln)
    A=P[s]*51200*(k2/M)/(1-k2/M); cap=int(S[s]/P[s]*M)
    x=10.9; n=pool(ln,SN+x,cap); g=P[s]*51200*(n-k2)/M; if (g<0) g=0
    printf "%-9s D=%3d K'=%5.1f%% (A)=%6.0f X=10.9: pool +%5.0f GB (%5.1f%% di A)\n",NM[s],D,100*k2/M,A,g,100*g/A }
}
