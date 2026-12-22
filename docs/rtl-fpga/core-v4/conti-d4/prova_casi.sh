#!/bin/sh
# python e awk danno le stesse righe, uguali a quelle salvate: conti interi e casi per ogni scelta, appena sopra e appena sotto le soglie. Uso: sh prova_casi.sh
cd "$(dirname "$0")" || exit 1
casi() {
  while read -r m; do "$@" "$m"; done <<'FINE'
250 250 4450 60 4450 40
250 250 4980 40 4800 -10
136 228 5011 60 5392 43
137 244 5184 65 4821 16
140 186 4948 34 4653 3
140 216 4942 66 4583 100
140 221 4659 54 4484 19
141 207 5806 42 5283 20
142 179 5011 44 5689 -9
143 191 5125 25 5112 53
143 202 4741 76 5100 10
144 236 4357 74 5189 18
145 239 4356 75 5229 74
147 240 4848 81 5245 24
148 180 5482 26 5733 0
151 196 5630 25 5419 6
153 255 5967 68 5477 -10
154 246 5601 51 4778 24
156 259 4855 75 5599 82
157 251 5178 61 5643 -9
158 188 5850 46 5656 72
158 247 5002 37 5673 0
159 219 4865 40 5673 9
164 253 5590 79 4390 51
171 255 4813 66 4442 36
179 247 4907 63 5901 30
188 196 4540 47 4525 51
190 194 5830 35 5544 63
192 141 4371 85 4706 45
194 198 4784 56 5928 50
206 149 4999 64 4693 52
228 240 5449 61 5842 53
230 241 5253 63 5532 -7
232 187 4305 46 4829 90
233 225 5375 55 4489 49
236 173 4313 24 4989 56
237 256 4754 69 5974 54
238 221 4309 35 5349 41
258 190 5145 40 5150 78
FINE
}
py() { echo "$1: $(python3 conti_d4.py $1)"; }
aw() { echo "$1: $(awk -v misure="$1" -f conti_d4.awk)"; }
t=$(mktemp -d) || exit 1
trap 'rm -r "$t"' EXIT
casi py > "$t/py"; casi aw > "$t/awk"
python3 conti_d4.py > "$t/conti_py"; awk -f conti_d4.awk > "$t/conti_awk"
[ "$1" = salva ] && { cp "$t/py" casi.txt; cp "$t/conti_py" risultato.txt; }
diff "$t/py" "$t/awk" && diff casi.txt "$t/py" && diff "$t/conti_py" "$t/conti_awk" && diff risultato.txt "$t/conti_py" && echo "tutto uguale"
