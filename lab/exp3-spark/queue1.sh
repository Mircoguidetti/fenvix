#!/bin/bash
# Coda delle prove dell'esperimento 3 (una alla volta: stessa macchina, niente interferenze)
H=/home/user/fenvix-java/lab/exp3-spark
R="python3 -I $H/run_exp3.py"
$R page_df10 df 0.1 page; $H/analyze.sh /opt/exp3/runs/page_df10
$R page_rdd40 rdd 0.4 page; $H/analyze.sh /opt/exp3/runs/page_rdd40
$R page_df40 df 0.4 page; $H/analyze.sh /opt/exp3/runs/page_df40
$R base_rdd10 rdd 0.1 base
$R base_df10 df 0.1 base
$R base_rdd40 rdd 0.4 base
$R base_df40 df 0.4 base
echo CODA1 FINITA
