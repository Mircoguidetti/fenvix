# Secondo calcolo, indipendente da Python/pandas/numpy: rilegge i file di dati come testo e
# ricalcola i tre rapporti per i gruppi salvati in campione_gruppi.csv (stessi membri),
# piu' il gruppo "tutte le aziende" del file.
#
# Uso (vedi verifica.sh):
#   awk -v POOL=KIT2016 -v FMT=kit -f verifica.awk campione_gruppi.csv dati/kit50/LoadProfile_20IPs_2016.csv
#   awk -v POOL=BDG2_   -v FMT=bdg -f verifica.awk campione_gruppi.csv dati/bdg2_2017_pulito.csv
#
# Rapporti (stesse definizioni di picco_gruppo.py, scritte di nuovo da zero):
#   anno     = picco annuo della somma / somma picchi annui
#   mese     = somma sui mesi del picco mensile della somma / somma sui mesi dei picchi mensili
#   bolletta = (2,29*12*picco annuo + 3,57*somma picchi mensili) gruppo / stesso per i singoli

function abs(v) { return v < 0 ? -v : v }

FNR == 1 { file++ }
{ sub(/\r$/, "") }                            # i file KIT hanno fine riga Windows (CRLF)

# ---- file 1: campione dei gruppi (CSV con virgole; membri separati da "|")
file == 1 && FNR > 1 {
    split($0, f, ",")
    pool = f[2]
    if (index(pool, POOL) != 1) next          # solo i gruppi di questo dataset
    if (FMT == "kit" && pool != POOL) next   # esclude KIT*_1h (ricampionati) e KIT49_misto
    G++
    py_anno[G] = f[4]; py_mese[G] = f[5]; py_bol[G] = f[6]
    nm[G] = split(f[7], mem, "|")
    for (k = 1; k <= nm[G]; k++) { nome[G, k] = mem[k]; serve[mem[k]] = 1 }
    next
}

# ---- file 2: dati
file == 2 && FMT == "kit" {
    FS = ";"
    if (FNR == 1) next
    $0 = $0
    if (FNR == 2) {                            # intestazione: Time stamp;LG 1;...
        for (c = 2; c <= NF; c++) col[$c] = c
        ncol = NF
        for (g = 1; g <= G; g++) for (k = 1; k <= nm[g]; k++) idx[g, k] = col[nome[g, k]]
        next
    }
    if ($2 == "") next                         # righe vuote a fine 2017
    # "dd.mm.yyyy hh:mm:ss[ b]" ; il time stamp e' la fine del quarto d'ora
    d = substr($1, 1, 2) + 0; m = substr($1, 4, 2) + 0; ora = substr($1, 12, 8)
    if (d == 1 && ora == "00:00:00") { m--; if (m == 0) m = 12 }
    riga()
    next
}

file == 2 && FMT == "bdg" {
    FS = ","
    $0 = $0
    if (FNR == 1) {
        for (c = 2; c <= NF; c++) col[$c] = c
        ncol = 0                                 # niente gruppo "tutti" per BDG2 (siti diversi)
        for (g = 1; g <= G; g++) for (k = 1; k <= nm[g]; k++) idx[g, k] = col[nome[g, k]]
        next
    }
    m = $1 + 0
    riga()
    next
}

function riga(   g, k, s, c) {
    mesi[m] = 1
    for (g = 1; g <= G; g++) {
        s = 0
        for (k = 1; k <= nm[g]; k++) {
            c = idx[g, k]; v = $c + 0; s += v
            if (!((c) in pa) || v > pa[c]) pa[c] = v
            if (!((c, m) in pm) || v > pm[c, m]) pm[c, m] = v
        }
        if (!(g in ga) || s > ga[g]) ga[g] = s
        if (!((g, m) in gm) || s > gm[g, m]) gm[g, m] = s
    }
    if (ncol > 0) {                              # gruppo con TUTTE le colonne del file
        s = 0
        for (c = 2; c <= ncol; c++) {
            if (SALTA != "" && c == col[SALTA]) continue
            v = $c + 0; s += v
            if (!((c) in ta) || v > ta[c]) ta[c] = v
            if (!((c, m) in tm) || v > tm[c, m]) tm[c, m] = v
        }
        if (s > tga || tgset == 0) { tga = s; tgset = 1 }
        if (!(m in tgm) || s > tgm[m]) tgm[m] = s
    }
}

END {
    maxd = 0
    for (g = 1; g <= G; g++) {
        den_a = 0; den_m = 0; num_m = 0
        for (k = 1; k <= nm[g]; k++) {
            c = idx[g, k]; den_a += pa[c]
            for (mm in mesi) den_m += pm[c, mm]
        }
        for (mm in mesi) num_m += gm[g, mm]
        ra = ga[g] / den_a; rm = num_m / den_m
        rb = (2.29 * 12 * ga[g] + 3.57 * num_m) / (2.29 * 12 * den_a + 3.57 * den_m)
        dd = abs(ra - py_anno[g]); if (abs(rm - py_mese[g]) > dd) dd = abs(rm - py_mese[g])
        if (abs(rb - py_bol[g]) > dd) dd = abs(rb - py_bol[g])
        if (dd > maxd) maxd = dd
        if (g <= 3) printf "  gruppo %d (N=%d): awk %.4f %.4f %.4f | python %.4f %.4f %.4f\n", g, nm[g], ra, rm, rb, py_anno[g], py_mese[g], py_bol[g]
    }
    printf "%s: %d gruppi ricalcolati, differenza massima awk-python = %.2e\n", POOL, G, maxd
    if (ncol > 0) {
        den_a = 0; den_m = 0; num_m = 0; n = 0
        for (c = 2; c <= ncol; c++) {
            if (SALTA != "" && c == col[SALTA]) continue
            n++; den_a += ta[c]; for (mm in mesi) den_m += tm[c, mm]
        }
        for (mm in mesi) num_m += tgm[mm]
        printf "%s: tutte le %d aziende insieme: anno %.4f mese %.4f bolletta %.4f\n", POOL, n, tga / den_a, num_m / den_m, (2.29 * 12 * tga + 3.57 * num_m) / (2.29 * 12 * den_a + 3.57 * den_m)
    }
}
