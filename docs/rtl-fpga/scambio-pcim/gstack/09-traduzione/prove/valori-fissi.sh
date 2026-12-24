# fix.sh <scambio-pcim folder>: fixed start values, only in this copy
set -e; cd "$1"
for f in $(grep -rl 'randReset(2)' --include=*.cpp .); do sed -i 's/randReset(2)/randReset(0)/' $f; done
for f in costruisci.sh build.sh; do [ -f $f ] && sed -i 's/--x-assign unique --x-initial unique/--x-assign 0 --x-initial 0/' $f; done
for f in banco/vera.py bench/real_cores.py; do [ -f $f ] && perl -0pi -e "s/'--x-assign', 'unique'/'--x-assign', '0'/; s/'--x-initial', 'unique'/'--x-initial', '0'/" $f; done
grep -rn "randReset\|x-assign\|x-initial" . --include=*.cpp --include=*.sh --include=*.py
