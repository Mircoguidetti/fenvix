# Secondo modo (awk) dei conti principali di calcoli.py, scritti in altra forma.
BEGIN {
  printf "1) %.2f%% (41 MiB su 8192)\n", (54-13)/8192*100
  printf "2) vCPU vendute per vCPU fisica: %.2f\n", 2500/(80*32)
  printf "3) ABSL systrap/nativo: %.3f\n", 33277/21744
  split("0.10 0.22 0.53 1.00", o, " "); for (i=1;i<=4;i++) printf "4) +%s -> %.3f\n", o[i], 1/(1+o[i])
  split("0.35 0.70 0.85", m, " "); for (i=1;i<=3;i++) printf "5) margine %s -> sconto max %.1f%%\n", m[i], (1-m[i])*50
  printf "6) %.1f\n", 4/1.25
  printf "7) %.1f%% job, %.1f%% repo\n", 886/5785*100, 107/185*100
  printf "8) %.1f\n", 80/40
  split("24 48 72", h, " "); for (i=1;i<=3;i++) { c=h[i]*0.1586; if (c>99) c=99; printf "9) %d ore: %.2f EUR\n", h[i], c+49 }
}
