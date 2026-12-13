# O2 — stesso calcolo di O2_prezzo_ram.py in awk. Uso: awk -f O2_prezzo_ram.awk O2_prezzo_ram.tsv
/^#/ { next }
{
  if ($4 == 0) { printf "%s: %.2f -> %.2f EUR/mese (+%.0f%%) [%s]\n", $1, $2, $3, ($3/$2-1)*100, $5; next }
  pa = $2/$4; pb = $3/$4
  printf "%s: %.3f -> %.3f EUR/GB-mese (+%.0f%%) [%s]\n", $1, pa, pb, (pb/pa-1)*100, $5
  if ($1 ~ /^(OVH_VPS|netcup)/) for (i = 0; i < 2; i++) { fr = (i == 0) ? 0.25 : 0.35
    printf "   host 512 GB, fredda %d%%: %.0f GB liberati -> ricavo lordo %.0f EUR/anno (prima %.0f)\n", fr*100, 512*fr, 512*fr*pb*12, 512*fr*pa*12 }
}
