# Secondo modo, indipendente: awk -F';' -f conta_emu.awk ../dati/emulatore-13.csv ../dati/emulatore-usa-canada.csv ../dati/emulatore-resto-del-mondo.csv
FNR==1 {next}
$1 ~ /\(big tech\)/ {big[$6]++; nb++; next}
{ tot++; c[$6]++; if (FILENAME ~ /13/) {t13++; c13[$6]++} else {to++; co[$6]++}
  if ($10=="1") ver++
  f=tolower($3); if (f ~ /^seed/ || f ~ /^series a/ || f ~ /^series b/ || f=="a" || f=="b") {p++; cp[$6]++} }
END {
  printf "13: P %d A %d F %d N %d X %d\n", c13["P"], c13["A"], c13["F"], c13["N"], c13["X"]
  printf "altre: %d; P %d A %d F %d N %d X %d\n", to, co["P"], co["A"], co["F"], co["N"], co["X"]
  info = tot - c["X"]
  printf "tutte: %d; con dati %d; P+A %.1f%%; N %.1f%%\n", tot, info, 100*(c["P"]+c["A"])/info, 100*c["N"]/info
  printf "big tech: %d; A %d\n", nb, big["A"]
  printf "presto: %d; P %d A %d F %d N %d X %d\n", p, cp["P"], cp["A"], cp["F"], cp["N"], cp["X"]
  printf "Verilator: %d su %d\n", ver, tot
}
END { }
FNR>1 && $6=="N" && $1 !~ /big tech/ { nN++; if ($8 ~ /VCS|Xcelium|Questa|Cadence/) nc++; if ($11=="1"||$11=="si") nu++ }
END { printf "gruppo N: %d; simulatore commerciale %d; UVM %d\n", nN, nc, nu }
FNR>1 && $1 !~ /big tech/ && $9=="1" { coc++ }
FNR>1 && $1 !~ /big tech/ && $10=="1" { f=tolower($3); if (f ~ /^seed/ || f ~ /^series a/ || f ~ /^series b/) vp++ }
END { printf "cocotb: %d; Verilator fra seed/A/B: %d\n", coc, vp }
