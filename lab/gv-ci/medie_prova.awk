# Modo 2: media (non mediana) dei 3 giri, con awk. Uso: awk -f medie_prova.awk prova_locale.tsv
NR>1 { s[$1" "$2]+=$4; k[$1" "$2]++ }
END { split("go_std py git forkexec cpu", c, " ");
  for (i=1;i<=5;i++){ n=s[c[i]" nativo"]/k[c[i]" nativo"]; g=s[c[i]" gvisor"]/k[c[i]" gvisor"];
    printf "%-9s nativo %6.2fs  gvisor %6.2fs  rapporto %5.2fx\n", c[i], n, g, g/n } }
