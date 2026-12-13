# Secondo modo (awk, indipendente dal .py): ritmo dei dazi lordi apr-ott 2026, fattore su FY2024,
# media rimborsi FY2014-2024, cliente tipo. Uso: awk -F, -f J3_rimborsi.awk J3-dati/fy.csv J3-dati/m.csv
FNR==1 {next}
FILENAME ~ /fy.csv/ { if ($1==2024) fy24=$2/1e9; if ($1>=2014 && $1<=2024) {s+=$3/1e9; n++} }
FILENAME ~ /m.csv/ { if ($1>="2026-04" && $1<="2026-10") {tot+=$5/1e9; k++} }
END {
  ritmo = tot/k*12
  printf "ritmo %.1f mld$/anno, FY2024 %.1f, fattore %.2f, rimborsi medi 2014-24 %.2f mld$\n", ritmo, fy24, ritmo/fy24, s/n
  printf "drawback A %.1f mld$, B %.1f mld$\n", ritmo*0.04*0.75, (1/0.30)*(ritmo/fy24)*0.75
  printf "cliente tipo rimborso %.0f k$, commissione 20%% %.0f k$\n", 2e6*0.2*0.99/1e3, 2e6*0.2*0.99*0.2/1e3
}
