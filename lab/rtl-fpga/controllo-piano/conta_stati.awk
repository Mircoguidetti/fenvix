BEGIN { FS="|" }
$2 ~ /^ [0-9]+ $/ { s=$5; gsub(/^ +/,"",s); split(s,a," "); n[a[1]]++; t++ }
END { for (k in n) print k "," n[k] | "sort"; close("sort"); print "totale," t }
