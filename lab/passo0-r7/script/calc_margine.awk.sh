#!/bin/bash
# Secondo modo per calc_margine.py: stessi conti in awk, leggendo i numeri grezzi con grep dai file JSON.
R=$(dirname "$0")/..; E=$R/../exp2b-namenode-20/risultati
g(){ grep "\"$2\"" "$1" | head -1 | cut -d: -f2 | tr -dc '0-9.'; }
RSS=$(awk 'NF==5{s+=$2;n++}END{printf "%.0f", s/n*1024}' $E/D6_8M_soft5000_arena2/rss.txt)
L3=$(python3 -c "import json;print(json.load(open('$R/risultati/outrefs_8M.json'))['L3']['cold_bytes'])")
L2=$(python3 -c "import json;print(json.load(open('$R/risultati/outrefs_8M.json'))['L2']['cold_bytes'])")
awk -v rss=$RSS -v l3=$L3 -v l2=$L2 -v sh=$(g $R/risultati/names_shared_8M.json bytes_names_used_by_cold_and_hot) \
    -v vi=$(g $R/risultati/list_size_L3.json bytes_varint) -v b4=$(g $R/risultati/list_size_L3.json bytes_4) \
    -v used=$(g $E/S8_snapshot/cold.bin.compress.json zram_lz4_mem_used) -v compr=$(g $E/S8_snapshot/cold.bin.compress.json zram_lz4_compr) \
    -v cb=$(g $E/S8_snapshot/cold.bin.compress.json bytes) -v ceb=$(g $E/S8_snapshot/cold_ext.bin.compress.json bytes) \
    -v z64=$(g $E/S8_snapshot/cold_ext.bin.compress.json zstd3_64k_ratio) -v r=$(g $E/S8_snapshot/objcomp_K4096_L19.json per_oggetti_ratio) '
BEGIN{ ovh=used/compr; dirs=ceb-cb; soglia=0.2*rss
  disco=l3-sh; f=l2-sh; obj=f+dirs-(f/r*ovh+dirs/z64*ovh)
  printf "RSS %.1f MB\n", rss/1e6
  printf "disco corretto, lista varint: %.2f%% margine %+.1f MB\n", (disco-vi)/rss*100, (disco-vi-soglia)/1e6
  printf "disco corretto, lista 4 B:    %.2f%% margine %+.1f MB\n", (disco-b4)/rss*100, (disco-b4-soglia)/1e6
  printf "per oggetti corretto, varint:  %.2f%% margine %+.1f MB\n", (obj-vi)/rss*100, (obj-vi-soglia)/1e6 }'
