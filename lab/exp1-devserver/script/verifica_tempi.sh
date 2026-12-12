#!/usr/bin/env bash
# Secondo modo per i tempi di avvio del dev server: shell + curl, indipendente da prova_anteprima.cjs.
# Uso: bash verifica_tempi.sh <cartella_app> <n_prove> > risultati/verifica_tempi.tsv
# Prova a freddo: FREDDO=1 cancella la cache .vite; la cache dei file va svuotata prima, da root:
#   sync; echo 3 > /proc/sys/vm/drop_caches
APP="$1"; N="${2:-3}"
echo -e "prova\tavvio_ms\tpronto_ms\tesito"
for i in $(seq 1 "$N"); do
  pkill -f "node_modules/.bin/vite" 2>/dev/null; sleep 1
  [ "${FREDDO:-0}" = 1 ] && rm -rf "$APP/node_modules/.vite"
  t0=$(date +%s%N)
  (cd "$APP" && FORCE_COLOR=0 setsid npm run dev >/dev/null 2>&1 &)
  until [ "$(curl -s -m 2 -o /dev/null -w '%{http_code}' -H 'Accept: text/html' http://127.0.0.1:5173/)" = "200" ]; do
    sleep 0.02
    [ $(( ($(date +%s%N) - t0) / 1000000 )) -gt 60000 ] && { esito=timeout; break; }
  done
  t1=$(date +%s%N)
  # pronto: anche main.jsx e index.css trasformati (cio che serve per disegnare la pagina)
  for f in src/main.jsx src/App.jsx src/index.css; do
    curl -sf -m 30 -o /dev/null "http://127.0.0.1:5173/$f" || esito="errore_$f"
  done
  t2=$(date +%s%N)
  echo -e "$i\t$(( (t1 - t0) / 1000000 ))\t$(( (t2 - t0) / 1000000 ))\t${esito:-ok}"; esito=
  pkill -f "node_modules/.bin/vite"; pkill -f "npm run dev"; sleep 1
done
