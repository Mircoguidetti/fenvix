# Secondo modo: il cammino piu' lungo a ritroso (margine = fine - inizio - coda piu' lunga), con rilassamenti ripetuti.
BEGIN{ if(F=="") F="lavori.txt"; split("C7 SI CMP1",v," ")
 while((getline r < F)>0){ if(r~/^#/||r~/^ *$/) continue; split(r,a," "); N[++k]=a[1]; G[a[1]]=a[2]; D[a[1]]=a[3] }
 for(s=1;s<=3;s++){ delete I; delete C
  for(p=0;p<40;p++) for(i=1;i<=k;i++){ n=N[i]; d=D[n]; gsub("@CORSIA@",v[s],d); m=split(d,b,",")
    for(j=1;j<=m;j++) if(b[j]!="-"){ q=b[j]; if(I[q]+G[q]>I[n]+0) I[n]=I[q]+G[q]; if(C[n]+G[n]>C[q]+0) C[q]=C[n]+G[n] } }
  T=0; for(i=1;i<=k;i++){n=N[i]; if(I[n]+G[n]>T)T=I[n]+G[n]}
  printf "%s: fine %g, lr10 %g;",v[s],T,I["LR10"]+G["LR10"]
  w=split("C1 C3 CMP2 RT1 PCIM URAM SV4",z," "); for(i=1;i<=w;i++){n=z[i]; printf " %s %.1f",n,T-I[n]-G[n]-C[n]} print "" } }
