#!/bin/bash
# Usage: make_list.sh <commit> <outdir>. Classifies every tracked file as removed or kept.
set -euo pipefail
commit=$1; out=$2
candidates='^(fenvix/|docs/handoff\.md$|docs/memos/|docs/mercato/|docs/ricerca-idee/|docs/mappa-repo/|lab/)'
keep='^lab/rtl-fpga/|^docs/memos/rtl-fpga-'                                   # FPGA product
keep+='|^docs/mappa-repo/(01-radice-fpga|01b-storia-fpga)\.md$'                # FPGA history
keep+='|^lab/exp19-teraheap/|^docs/memos/java-|^docs/mappa-repo/16-teraheap'   # Java, undecided
keep+='|^docs/ricerca-idee/fonti/(java-12-domande/|java-red-flag/|D042-|D043-)'
keep+='|^docs/ricerca-idee/calcoli/J_(namenode_valore|spark_gestito)'
keep+='|^docs/mappa-repo/(2[0-8]-altri-rami|fonti-altri-rami)'                 # other branches, undecided
git -c core.quotePath=false ls-tree -r --name-only "$commit" > "$out/all.txt"
grep -E "$candidates" "$out/all.txt" | grep -vE "$keep" > "$out/removed.txt"
grep -vxFf "$out/removed.txt" "$out/all.txt" > "$out/kept.txt"
wc -l "$out"/{all,removed,kept}.txt
