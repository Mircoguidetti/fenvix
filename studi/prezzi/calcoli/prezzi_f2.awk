# Secondo modo per i prezzi di f2.48xlarge: stessi file del listino, letti in awk (mawk) con un lettore
# CSV scritto qui (campi tra virgolette), colonne trovate per nome nell'intestazione di ogni file.
# Controlla la lettura, non la fonte: il controllo sulla fonte e' il confronto con
# lab/rtl-fpga/dati/prezzi.csv (altro file AWS, letto il 14/12) e con instances.vantage.sh (PREZZI.md).
# Uso: awk -f prezzi_f2.awk ../dati/aws-f2-48xlarge-*.csv
function dividi(s, a,    n, i, ch, dentro, campo) {
  n = 0; campo = ""; dentro = 0
  for (i = 1; i <= length(s); i++) {
    ch = substr(s, i, 1)
    if (ch == "\"") { dentro = !dentro; continue }
    if (ch == "," && !dentro) { a[++n] = campo; campo = ""; continue }
    campo = campo ch
  }
  a[++n] = campo
  return n
}
FNR == 1 { n = dividi($0, h); for (i = 1; i <= n; i++) col[h[i]] = i; next }
{
  dividi($0, f)
  if (f[col["TermType"]] == "OnDemand" && f[col["Operating System"]] == "Linux" &&
      f[col["Tenancy"]] == "Shared" && f[col["Pre Installed S/W"]] == "NA" &&
      f[col["CapacityStatus"]] == "Used" && f[col["Instance Type"]] == "f2.48xlarge")
    printf "%s: %.4f USD/h, %.4f USD per FPGA-ora\n", f[col["Location"]], f[col["PricePerUnit"]], f[col["PricePerUnit"]] / 8
  if (f[col["TermType"]] == "Reserved") ris[FILENAME]++
}
END { for (k in ris) print "righe Reserved in " k ": " ris[k] }
