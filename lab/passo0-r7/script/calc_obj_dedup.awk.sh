#!/bin/bash
# Secondo modo per calc_obj_dedup.py (solo K=4096 livello 19), in awk dai numeri grezzi.
R=$(dirname "$0")/..; E=$R/../exp2b-namenode-20/risultati
g(){ grep "\"$2\"" "$1" | head -1 | cut -d: -f2 | tr -dc '0-9.'; }
awk -v rss=$(awk 'NF==5{s+=$2;n++}END{printf "%.0f", s/n*1024}' $E/D6_8M_soft5000_arena2/rss.txt) \
    -v fb=$(g $R/risultati/oc_dedup_K4096_L19.json bytes) -v comp=$(g $R/risultati/oc_dedup_K4096_L19.json per_oggetti) \
    -v sh=$(g $R/risultati/names_shared_8M.json bytes_names_used_by_cold_and_hot) -v vi=$(g $R/risultati/list_size_L3.json bytes_varint) \
    -v used=$(g $E/S8_snapshot/cold.bin.compress.json zram_lz4_mem_used) -v compr=$(g $E/S8_snapshot/cold.bin.compress.json zram_lz4_compr) \
    -v cb=$(g $E/S8_snapshot/cold.bin.compress.json bytes) -v ceb=$(g $E/S8_snapshot/cold_ext.bin.compress.json bytes) \
    -v z64=$(g $E/S8_snapshot/cold_ext.bin.compress.json zstd3_64k_ratio) '
BEGIN{ o=used/compr; d=ceb-cb; f=fb-sh; fr=f+d-(comp*o+d/z64*o); a=fr-vi; b=a+(f+d)*2/64
 printf "liberati %.2f%% | con lista %.2f%% margine %+.1f MB | + remset %.2f%% margine %+.1f MB\n", fr/rss*100, a/rss*100, (a-0.2*rss)/1e6, b/rss*100, (b-0.2*rss)/1e6 }'
