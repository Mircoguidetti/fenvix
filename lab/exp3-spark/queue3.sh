#!/bin/bash
# Terza coda: espulsione con ZGC normale (GC completi proattivi attivi): cosa succede senza prodotto
H=/home/user/fenvix-java/lab/exp3-spark
while ! grep -q "CODA2 FINITA" /opt/exp3/queue2.out; do sleep 30; done
python3 -I $H/run_exp3.py pagez_rdd10 rdd 0.1 pagez; $H/analyze.sh /opt/exp3/runs/pagez_rdd10
echo CODA3 FINITA
