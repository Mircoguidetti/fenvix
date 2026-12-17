# T9, secondo conto (regola del progetto): rifà le istruzioni per ciclo dalle righe RISULTATO del file dei risultati.
# Uso: awk -f istruzioni.awk ../risultati/istruzioni-verilator.txt
# Riga: RISULTATO chip n1 N1 n2 N2 ir1 A ir2 B ev1 C ev2 D core K ...
$1 == "RISULTATO" {
    n = $6 - $4
    printf "%s istruzioni/ciclo %.0f eval %.0f per-core %.0f\n", $2, ($10 - $8) / n, ($14 - $12) / n, ($10 - $8) / n / $16
}
