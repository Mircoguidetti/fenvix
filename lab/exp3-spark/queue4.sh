#!/bin/bash
H=/home/user/fenvix-java/lab/exp3-spark
while ! grep -q "CODA3 FINITA" /opt/exp3/queue3.out; do sleep 30; done
python3 -I $H/run_exp3.py pagez_df10 df 0.1 pagez; $H/analyze.sh /opt/exp3/runs/pagez_df10
echo CODA4 FINITA
