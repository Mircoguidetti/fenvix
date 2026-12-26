# Second count of drivers.csv, without check.py. usage: awk -F';' -f check.awk drivers.csv
FNR > 1 {
  n[$1]++
  if ($5 > 0) { dep[$1]++; a[$1, $5]++; b[$1, $6]++; c[$1, $7]++; if ($8 == "yes") back[$1]++ }
  else if ($8 == "yes") blind[$1]++
}
END {
  split("uvm cocotb", kinds, " ")
  for (i = 1; i <= 2; i++) {
    k = kinds[i]
    printf "%s;drivers;%d;depend;%d;A1;%d;A2;%d;stesso;%d;dopo;%d;lento;%d", k, n[k], dep[k], a[k, 1], a[k, 2], b[k, "stesso"], b[k, "dopo"], b[k, "lento"]
    printf ";sì;%d;sì, con memoria;%d;fermata;%d;no;%d;reads_back;%d;reads_back with A=0;%d\n", c[k, "sì"], c[k, "sì, con memoria"], c[k, "fermata"], c[k, "no"], back[k], blind[k]
  }
}
