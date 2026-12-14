# secondo modo: conta con awk le righe "| x.y | gg/mm/aa(aa) |" (registro gateway) e "| x.y.z | gg/mm/aaaa |" (checklist)
FNR==1{f++}
f==1 && /^\| *[0-9]+\.[0-9]+ *\| *[0-9][0-9]\/[0-9][0-9]\/[0-9]+ *\|/ { split($0,a,"|"); d=a[3]; gsub(/ /,"",d); n=split(d,b,"/"); y=b[3]; if (length(y)==2) y="20" y; g[y]++; tot++ }
f==2 && /^\| *[0-9]+\.[0-9]+\.[0-9]+[ \t]*\|/ { ck++ }
END{ print "versioni specifiche Gateway nel registro", tot; for (y in g) print "  anno", y, "versioni", g[y]; print "versioni checklist accreditamento", ck }
