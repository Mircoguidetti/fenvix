#!/usr/bin/env bash
# Genera il grafo per PageRank (carichi/gen_pagerank.scala) con Spark in modalità local[4], JVM Zulu, conf vuota.
# Uso: genera_dati.sh <dir_uscita> <numV> [partizioni=32]
set -eu
LAB=/home/user/lab-th
HERE=$(cd "$(dirname "$0")" && pwd)
export SPARK_HOME=$LAB/src/tera_applications/spark/spark-3.3.0
export JAVA_HOME=$LAB/tools/zulu17.70.203-ca-crac-jdk17.0.21.1.1-linux_x64
unset _JAVA_OPTIONS JAVA_TOOL_OPTIONS
export SPARK_CONF_DIR=$(mktemp -d); : > $SPARK_CONF_DIR/spark-defaults.conf; : > $SPARK_CONF_DIR/spark-env.sh
export SPARK_LOCAL_IP=127.0.0.1
[ -e "$1" ] && { echo "esiste già: $1"; exit 1; }
PR_OUT=$1 PR_NUMV=$2 PR_PARTS=${3:-32} $SPARK_HOME/bin/spark-shell --master 'local[4]' --driver-memory 3g \
  --conf spark.ui.enabled=false -i $HERE/carichi/gen_pagerank.scala < /dev/null
du -sb "$1"
