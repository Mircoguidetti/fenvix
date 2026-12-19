# Secondo modo di confronta_github.py, scritto da capo, con le stesse voci e le stesse definizioni.
# Per ogni ricerca (azienda;org;parola; con una chiave doppia vale l'ultima riga, come nel .py) confronta fra il file
# vecchio e il nuovo: righe lette e chiavi doppie; chiavi solo da una parte; ricerche fallite (-1 o vuoto) in ciascun
# file e in uno solo dei due; passaggi da 0 a >0 e da >0 a 0; e, per le ricerche con risultati in tutti e due, totale
# cambiato (confronto numerico), insieme dei repo dei primi 10 file (parte del campo 5 prima di ":") e insieme dei file.
# Formato richiesto (controllato da tutti e due i programmi, che si fermano con codice 2 e un messaggio se un file non lo
# rispetta; un file di 0 byte è accettato): prima riga esattamente "azienda;org;parola;risultati;file" (niente BOM);
# solo caratteri ASCII stampabili (da spazio a "~": niente \r, tab, byte non ASCII); ogni altra riga con 5 campi
# separati da ";", senza virgolette; risultati vuoto, -1 o solo cifre 0-9 (al
# più 15); campo file vuoto o elementi separati da " | ", ognuno nella forma org/repo:percorso, senza spazi, "|", ";"
# o virgolette (quindi niente " (fork)"). Dentro questo formato i due modi danno gli stessi numeri (prova:
# prova_confronta_github.py). I 4 CSV veri lo rispettano (i programmi non si fermano).
# Uso (da lab/rtl-fpga/mercato): awk -F';' -f ricontrollo/confronta_github.awk VECCHIO.csv NUOVO.csv
function fallita(x) { return x == "" || x == "-1" }
# insieme ordinato e senza doppi degli elementi di campo (separati da " | "); se solo_repo, tiene la parte prima di ":"
function insieme(campo, solo_repo,    n, p, i, j, t, u, q, m2, out) {
  n = split(campo, p, / \| /); m2 = 0
  for (i = 1; i <= n; i++) { if (p[i] == "") continue; t = p[i]; if (solo_repo) sub(/:.*/, "", t); if (!(t in u)) { u[t] = 1; q[++m2] = t } }
  for (i = 2; i <= m2; i++) { t = q[i]; for (j = i - 1; j >= 1 && q[j] > t; j--) q[j + 1] = q[j]; q[j + 1] = t }
  out = ""; for (i = 1; i <= m2; i++) out = out (i > 1 ? " " : "") q[i]
  return out
}
function ferma(msg) { printf "%s riga %d: %s\n", FILENAME, FNR, msg > "/dev/stderr"; errore = 1; exit 2 }
function elemento_ok(t) { return t ~ /^[^ \/:|;"]+\/[^ \/:|;"]+:[^ |;"]+$/ }
FNR == 1 { f = (f == 0 && FILENAME == ARGV[1]) ? 1 : 2 }   # anche con il vecchio vuoto o lo stesso file due volte
$0 ~ /[^ -~]/ { ferma("carattere non ASCII stampabile") }
FNR == 1 { if ($0 != "azienda;org;parola;risultati;file") ferma("intestazione diversa"); next }
{ if (NF != 5) ferma("non ha 5 campi")
  if ($0 ~ /["]/) ferma("virgolette")
  if ($4 !~ /^(-1|[0-9]*)$/ || length($4) > 15) ferma("risultati non valido: " $4)
  if ($5 != "") { ne = split($5, el, / \| /); for (ie = 1; ie <= ne; ie++) if (!elemento_ok(el[ie])) ferma("file non valido: " el[ie]) } }
{ k = $1 ";" $2 ";" $3; r[f]++
  if ((f, k) in tot) d[f]++; else { n[f]++; ord[f, n[f]] = k }
  tot[f, k] = $4; rep[f, k] = insieme($5, 1); fil[f, k] = insieme($5, 0) }
END {
  if (errore) exit 2
  printf "righe lette: vecchie %d, nuove %d; chiavi doppie: vecchie %d, nuove %d\n", r[1], r[2], d[1] + 0, d[2] + 0
  for (g = 1; g <= 2; g++) for (i = 1; i <= n[g]; i++) {
    k = ord[g, i]; if (!((3 - g, k) in tot)) solo[g]++; if (fallita(tot[g, k])) fall[g]++ }
  for (i = 1; i <= n[1]; i++) {
    k = ord[1, i]; if (!((2, k) in tot)) continue
    x = tot[1, k]; y = tot[2, k]
    if (fallita(x) != fallita(y)) { una++; print "  fallita in una sola: " k; continue }
    if (fallita(x)) continue
    if (x + 0 == 0 && y + 0 > 0) { su++; print "  da 0 a >0: " k ": " y }
    else if (x + 0 > 0 && y + 0 == 0) { giu++; print "  da >0 a 0: " k ": " x }
    else if (x + 0 > 0 && y + 0 > 0) {
      if (x + 0 != y + 0) { totali++; print "  totale cambiato: " k ": " x " -> " y }
      if (rep[1, k] != rep[2, k]) { repo++; print "  repo cambiati: " k }
      else if (fil[1, k] != fil[2, k]) { file++; print "  stessi repo, file cambiati: " k }
    }
  }
  printf "chiavi vecchie %d, nuove %d, in comune %d\n", n[1], n[2], n[1] - solo[1]
  printf "solo vecchie %d, solo nuove %d; fallite: nella vecchia %d, nella nuova %d, in una sola %d\n", solo[1] + 0, solo[2] + 0, fall[1] + 0, fall[2] + 0, una + 0
  printf "da 0 a >0 %d, da >0 a 0 %d\n", su + 0, giu + 0
  printf "con risultati in tutte e due: totale cambiato %d, repo dei primi 10 cambiati %d, stessi repo ma file cambiati %d\n", totali + 0, repo + 0, file + 0
}
