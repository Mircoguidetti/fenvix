# Secondo metodo (awk, formule riscritte in altro ordine) per M3_in_casa.py
BEGIN {
  d=40; n=1
  only=d*2048; mix=1024*(d+n); r=only-mix
  printf "A host 2TB DRAM $%d; 1TB DRAM+1TB NVMe $%d; risparmio $%d (%.1f%%)\n", only, mix, r, 100*(1-mix/only)
  split("1.0 3.84", caps, " ")
  for (i=1;i<=2;i++) for (w=1; w<=3; w+=2) printf "B disco %s TB, %d DWPD -> %.1f MB/s medi di scrittura\n", caps[i], w, caps[i]*w*1e6/86400
  for (i=1;i<=2;i++) printf "B memtierd 50 MB/s continui su %s TB = %.3f DWPD\n", caps[i], (50*86400/1e6)/caps[i]
  printf "C shmem migrazione 32s->13s: x%.2f; p99 100ms->30us: x%.0f\n", 32/13, 100000/30
  printf "C anon migrazione 25s->12s: x%.2f; p99 40ms->400us: x%.0f\n", 25/12, 40000/400
  printf "C con swap ~40s vs senza ~6s: x%.1f\n", 40/6
  p=1024*1024*1024*1024/4096
  printf "D pagine 4KiB in 1 TiB = %d; metadati 1 B/pagina = %d MiB\n", p, p/1048576
  printf "E recuperabile senza THP 33-49%%, con THP 16-25%%: rapporto %.2f-%.2f\n", 16/33, 25/49
}
