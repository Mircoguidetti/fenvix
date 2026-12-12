#!/bin/bash
# Scarica i metadati dei compiti di nebius/SWE-rebench-V2 (niente immagini Docker) e controlla lo sha256.
set -euo pipefail
D=${1:?cartella}; R=d7608f017a29ab256400ad4b73d5248d97204966
mkdir -p "$D"
curl -sSfL --retry 3 -o "$D/train-00000-of-00001.parquet" "https://huggingface.co/datasets/nebius/SWE-rebench-V2/resolve/$R/data/train-00000-of-00001.parquet"
echo "0e0bf9355f892ad74ae98d4e1c404f39fd6654a8e351ee3e6ab162e4a64cd3ad  $D/train-00000-of-00001.parquet" | sha256sum -c
