# Secondo modo, indipendente da mappa.py: stessi conteggi con awk (campi separati da ;).
# Colonne: 3 uvm, 4 principale, 5 cocotb, 6 cpp, 7 verilator, 8 sim_commerciale, 9 emulazione
BEGIN { FS = ";" }
NR > 1 { n++; u += $3; c += $5; p += $6; v += $7; s += $8; e += $9; pr[$4]++
         if ($4 ~ /UVM/) up++; if ($4 ~ /cocotb/) cp++ }
END { printf "aziende: %d\n", n
      printf "UVM nominato: %d su %d = %.1f%%\n", u, n, 100*u/n
      printf "cocotb nominato: %d su %d = %.1f%%\n", c, n, 100*c/n
      printf "C/C++ per i test: %d su %d = %.1f%%\n", p, n, 100*p/n
      printf "Verilator: %d su %d = %.1f%%\n", v, n, 100*v/n
      printf "simulatore commerciale nominato: %d su %d = %.1f%%\n", s, n, 100*s/n
      printf "emulazione o prototipo FPGA: %d su %d = %.1f%%\n", e, n, 100*e/n
      fflush(); cmd = "LC_ALL=C sort"
      for (k in pr) printf "metodo principale %s: %d su %d = %.1f%%\n", k, pr[k], n, 100*pr[k]/n | cmd
      close(cmd)
      printf "UVM come metodo principale (anche con cocotb): %d su %d = %.1f%%\n", up, n, 100*up/n
      printf "cocotb come metodo principale (anche con UVM): %d su %d = %.1f%%\n", cp, n, 100*cp/n }
