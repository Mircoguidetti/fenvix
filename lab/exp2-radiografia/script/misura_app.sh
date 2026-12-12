#!/usr/bin/env bash
# Misura la RAM del dev server di un'app vera fatta con Lovable, in un container Node 20 usa e getta,
# dopo l'uso dell'anteprima e 30 s di attesa (come un'attesa del modello).
# Uso: bash misura_app.sh <cartella_app> <nome> <cartella_risultati>
set -u
APP="$1"; NOME="$2"; OUT="$3"; mkdir -p "$OUT"
S="$(cd "$(dirname "$0")" && pwd)"
C="lov_$NOME"
docker rm -f "$C" >/dev/null 2>&1
# rete: in questa macchina i container escono solo dal proxy dell'host (vedi ~/.ccr/README.md)
CA=/root/.ccr/ca-bundle.crt
docker run -d --name "$C" --network host -e HTTPS_PROXY -e HTTP_PROXY -e NO_PROXY -e https_proxy -e http_proxy -e no_proxy \
  -v "$CA":/ca.crt:ro -e NODE_EXTRA_CA_CERTS=/ca.crt -e npm_config_cafile=/ca.crt \
  -v "$APP":/src:ro -w /app mirror.gcr.io/library/node:20 \
  bash -c 'cp -r /src/. /app && rm -rf node_modules && npm install --no-audit --no-fund >/tmp/npm.log 2>&1 && npm run dev -- --host 0.0.0.0 --port 8080 >/tmp/vite.log 2>&1' >/dev/null
IP=127.0.0.1
ID=$(docker inspect -f '{{.Id}}' "$C")
ok=0
for i in $(seq 1 600); do
  if [ "$(curl -s -m 2 -o /dev/null -w '%{http_code}' -H 'Accept: text/html' "http://$IP:8080/")" = 200 ]; then ok=1; break; fi
  sleep 1
done
echo "pronto=$ok dopo ${i}s" > "$OUT/$NOME.log"
if [ "$ok" = 1 ]; then
  node "$S/visita.cjs" "http://$IP:8080/" >> "$OUT/$NOME.log" 2>&1
  sleep 30
  cat /sys/fs/cgroup/memory/docker/"$ID"/memory.stat > "$OUT/$NOME.memstat"
  docker exec "$C" bash -c 'for p in /proc/[0-9]*; do n=$(cat $p/comm 2>/dev/null) || continue; a=$(tr "\0" " " < $p/cmdline 2>/dev/null | cut -c1-120); s=$(grep -E "^Pss:" $p/smaps_rollup 2>/dev/null | awk "{print \$2}"); r=$(grep -E "^VmRSS:" $p/status 2>/dev/null | awk "{print \$2}"); echo -e "${p#/proc/}\t$n\t${s:-0}\t${r:-0}\t$a"; done' > "$OUT/$NOME.proc.tsv"
else
  docker logs "$C" > "$OUT/$NOME.dockerlog" 2>&1
fi
docker rm -f "$C" >/dev/null
