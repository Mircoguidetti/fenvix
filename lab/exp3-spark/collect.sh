#!/bin/bash
# Copia i risultati piccoli di ogni prova in results/<prova>/ (heap dump, copie della memoria e bitmap non si salvano)
H=$(dirname "$(readlink -f "$0")")
for d in /opt/exp3/runs/*/; do
  r=$(basename $d); o=$H/results/$r; mkdir -p $o
  for f in config.json run.log gc.log rss.csv after_pageout.csv page_summary.json pages.txt pages_summary.json \
           lz4_cold.txt lz4_heap.txt zram_cold.txt storage.json cold_parts.txt ana.log; do [ -f $d/$f ] && cp $d/$f $o/; done
  [ -f $d/ana/analysis.txt ] && cp $d/ana/analysis.txt $o/
  for f in READY queries.log partmap.txt; do [ -f $d/ctl/$f ] && cp $d/ctl/$f $o/; done
done
du -sh $H/results
