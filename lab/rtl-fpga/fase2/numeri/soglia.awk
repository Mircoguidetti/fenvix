# T8, secondo conto (regola del progetto): stessi dati di soglia.py, scritto da capo in awk (nessun codice in comune).
# Rifà i numeri che NUMERI.md cita (salvo quelli copiati dai file dei risultati): tabella dell'ammessa, VCPL ammesso, confronto e pendenze del piano v2,
# efficienza, proiezione su lr10, velocità e rapporto con Verilator, VCPL di lr10 dal lavoro per core (righe ops).
# Uso: awk -f soglia.awk dati.txt
$1 == "obiettivo_hz" { periodo = 1000000 / $2 }
$1 == "lr10_x86"     { x86 = $2; split("250 250 375 375", cf2, " "); split("2 10 2 10", ct2, " ") }
$1 == "ops"          { m++; onome[m] = $2; otot[m] = $3; omax[m] = $4; ovm[m] = $5; oalt[m] = $6; ovalt[m] = $7; osom[m] = $8 }
$1 == "chip"         { n++; nome[n] = $2; cpf[n] = $3; vcpl[n] = $4; vx[n] = $5; vhz[n] = $6; fpga[n] = $7 }
END {
    split("225 256 266 320 398 400 480", righe, " ")
    split("250 375 500", fm, " ")
    split("0 2 5 10", tx, " ")
    printf "periodo %.4f us\n", periodo
    for (i = 1; i <= 7; i++) {
        r = sprintf("%4d", righe[i])
        for (j = 1; j <= 3; j++) for (k = 1; k <= 4; k++) r = r sprintf(" %6.2f", 8 * righe[i] * fm[j] * (periodo - tx[k]) / x86)
        print r
    }
    r = "VCPL ammesso"
    for (j = 1; j <= 3; j++) for (k = 1; k <= 4; k++) r = r sprintf(" %d/%d:%.0f", fm[j], tx[k], fm[j] * (periodo - tx[k]))
    print r
    # piano v2: 4,81 / 4,61 / 4,22 a 2 / 5 / 10 us
    printf "piano v2 contro questo conto (398, 250 MHz): 4.81/%.2f 4.61/%.2f 4.22/%.2f; pendenze %.4f %.4f\n", \
        3184 * 250 * (periodo - 2) / x86, 3184 * 250 * (periodo - 5) / x86, 3184 * 250 * (periodo - 10) / x86, \
        (4.61 - 4.81) / 3, (4.22 - 4.61) / 5
    for (i = 1; i <= n; i++) {
        c = cpf[i] * fpga[i]
        e = c * vcpl[i] / vx[i]
        printf "%s core %d efficienza %.2f lr10 VCPL %.0f (2048) %.0f (3184)", nome[i], c, e, e * x86 / 2048, e * x86 / 3184
        for (j = 1; j <= 3; j++) {
            if (fpga[i] == 1) printf " | %d MHz %.1f kHz %.2fx", fm[j], fm[j] * 1000 / vcpl[i], fm[j] * 1e6 / vcpl[i] / vhz[i]
            else {
                for (k = 1; k <= 4; k++) printf " | %d/%d %.1f kHz", fm[j], tx[k], 1000 / (vcpl[i] / fm[j] + tx[k])
                printf " (%.1f-%.1fx)", 1e6 / (vcpl[i] / fm[j]) / vhz[i], 1e6 / (vcpl[i] / fm[j] + 10) / vhz[i]
            }
        }
        printf "\n"
    }
    for (i = 1; i <= n; i++) {          # come soglia.py: ogni chip ha la sua riga ops
        for (q = 1; q <= m; q++) if (onome[q] == nome[i]) break
        if (q > m) { print "ERRORE: manca la riga ops di " nome[i] " in dati.txt"; exit 1 }
    }
    # VCPL di lr10: R = VCPL x core in tutto / operazioni del chip; lr10 = R x (x86 lr10 / x86 per operazione del 64 core) / core
    for (q = 1; q <= m; q++) {
        for (i = 1; i <= n; i++) if (nome[i] == onome[q]) break
        if (i > n) { print "ERRORE: riga ops senza chip: " onome[q]; exit 1 }
        cc = cpf[i] * fpga[i]
        printf "lavoro %s per core %.0f R %.2f", onome[q], otot[q] / cc, vcpl[i] * cc / otot[q]
        if (oalt[q] > 0) {
            ro = vcpl[i] * cc / otot[q]; rc = ovalt[q] * cc / otot[q]; xop = vx[i] / otot[q]
            printf " | corretta R %.2f efficienza %.2f | x86/op %.3f lr10/64core %.2f ops nelle FPGA %.4f carico %.4f", rc, cc * ovalt[q] / vx[i], xop, x86 / vx[i], osom[q] / otot[q], omax[q] * fpga[i] / osom[q]
        }
        printf "\n"
    }
    if (xop == 0) { print "ERRORE: manca la riga ops del 64 core"; exit 1 }
    # R al carico per core di lr10: per ogni riga ops con più FPGA, lr10 con le stesse operazioni per core
    for (q = 1; q <= m; q++) {
        if (oalt[q] == 0) continue
        for (i = 1; i <= n; i++) if (nome[i] == onome[q]) break
        cc = cpf[i] * fpga[i]; pq = otot[q] / cc; nq = x86 / xop / (8 * pq)
        r = sprintf("carico %s per core %.0f R %.2f/%.2f lr10 %.1f core/FPGA VCPL %.0f/%.0f", onome[q], pq, vcpl[i] * cc / otot[q], ovalt[q] * cc / otot[q], nq, vcpl[i] * cc / otot[q] * x86 / xop / (8 * nq), ovalt[q] * cc / otot[q] * x86 / xop / (8 * nq))
        for (v = 1; v <= 4; v++) { am = cf2[v] * (periodo - ct2[v]); r = r sprintf(" | %d/%d %.2f/%.2f", cf2[v], ct2[v], am / vcpl[i], am / ovalt[q]) }
        print r sprintf(" | MHz min %.0f/%.0f", vcpl[i] / (periodo - 2), ovalt[q] / (periodo - 2))
    }
    split("250 250 375 375", cf, " "); split("2 10 2 10", ct, " "); split("256 266 320 398", cn, " ")
    for (u = 1; u <= 4; u++) {
        pc = x86 / xop / (8 * cn[u])
        r = sprintf("lr10 %d core/FPGA per core %.0f VCPL %.0f / %.0f", cn[u], pc, ro * pc, rc * pc)
        for (v = 1; v <= 4; v++) { am = cf[v] * (periodo - ct[v]); r = r sprintf(" | %d/%d %.0f %.2f/%.2f Rmax %.2f", cf[v], ct[v], am, am / (ro * pc), am / (rc * pc), am / pc) }
        r = r sprintf(" | t_x max %.2f/%.2f | MHz min %.0f/%.0f", periodo - ro * pc / 250, periodo - rc * pc / 250, ro * pc / (periodo - 2), rc * pc / (periodo - 2))
        print r
    }
}
