# Secondo modo (awk): stesse conte, senza unire i fornitori equivalenti (solo maiuscole e via spazi/punti)
BEGIN{FS="|"}
/^\|/ && !/^\|---/ && !/^\|Fornitore/ {
  gsub(/\\\|/,"/");
  n++; v=toupper($2); gsub(/[ _.\-]/,"",v); sub(/(SRLS|SRL|SPA|SAS|SNC)$/,"",v);
  vend[v]=1; app[v "#" toupper($4)]=1; y=substr($9,1,4); yr[y]++;
  k=split($7,t,","); for(i=1;i<=k;i++){ cov[t[i] SUBSEP v "#" toupper($4)]=1 }
  if (toupper($4) ~ /FSE|CONNECTOR|GATEWAY|ADAPTER|SENDER|ENABLER|GTW/) strato[v "#" toupper($4)]=1
  if ($9>last) last=$9
}
END{
  print "righe tabella", n; nv=0; for(x in vend) nv++; print "fornitori distinti (senza unire equivalenti)", nv;
  na=0; for(x in app) na++; print "applicativi distinti", na;
  for(x in cov){ split(x,p,SUBSEP); c[p[1]]++ } for(tt in c) print "tipo", tt, "applicativi", c[tt];
  for(y in yr) print "righe anno", y, yr[y]; print "ultima data", last;
  ns=0; for(x in strato) ns++; print "applicativi con nome da strato/connettore", ns
}
