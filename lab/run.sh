#!/bin/bash
# usage: run.sh <name> <limit_mb|0> <java opts...> -- <app args...>
name=$1; limit=$2; shift 2
jopts=(); while [ "$1" != "--" ]; do jopts+=("$1"); shift; done; shift
D=$(dirname $(readlink -f $0)); R=$D/results/$name; mkdir -p $R
CG=/sys/fs/cgroup/memory/$name
[ -d $CG ] && { cat $CG/cgroup.procs | xargs -r kill -9; sleep 1; rmdir $CG; }
mkdir $CG; echo 100 > $CG/memory.swappiness
[ "$limit" != "0" ] && echo $((limit*1024*1024)) > $CG/memory.limit_in_bytes
( while [ -d $CG ]; do
    u=$(cat $CG/memory.usage_in_bytes 2>/dev/null) || break
    st=$(awk '/^total_rss /{r=$2}/^total_cache /{c=$2}/^total_swap /{s=$2} END{print r,c,s}' $CG/memory.stat 2>/dev/null)
    sw=$(awk '/^total_swap /{print $2}' $CG/memory.stat); echo "$(date +%s) $u $st" >> $R/mem.tsv; sleep 1; done ) &
SAMP=$!
cp /proc/vmstat $R/vmstat_before
[ -n "$HEADROOM" ] && { python3 $D/headroom.py $CG $limit $R/headroom.log & HR=$!; }
sh -c "echo \$\$ > $CG/cgroup.procs; exec java ${jopts[*]} -Xlog:gc:file=$R/gc.log -cp $D ${MAIN:-CacheService} $* tag=$name" 2>&1 | grep -v "Picked up" > $R/out.txt
cp /proc/vmstat $R/vmstat_after; awk 'NR==FNR{a[$1]=$2;next}{d=$2-a[$1]; if($1~/^(allocstall|pgscan_direct|pgsteal_direct|pgscan_kswapd|pswpin|pswpout|pgmajfault)/ && d>0) print $1, d}' $R/vmstat_before $R/vmstat_after > $R/vmstat_delta.txt
grep -E "pgmajfault|total_swap" $CG/memory.stat > $R/memstat_end.txt 2>/dev/null
cat $CG/memory.max_usage_in_bytes > $R/max_usage.txt
kill $SAMP 2>/dev/null; [ -n "$HR" ] && kill $HR 2>/dev/null; sleep 1; rmdir $CG 2>/dev/null
grep -E "LOADED|RESULT" $R/out.txt
awk '{u=$2/1048576; if(u>m)m=u; s+=u; n++} END{printf "mem_usage_MB max=%.0f avg=%.0f\n", m, s/n}' $R/mem.tsv
