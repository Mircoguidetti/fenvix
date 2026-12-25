. /tmp/rev_g15_a/tools/env.sh; cd $FRONT
for f in "$@"; do f=$(realpath $OLDPWD/$f 2>/dev/null || realpath $f); echo "$(basename $f): $(FRONT_PLAIN=${P:-all} timeout 100 python3 -I check.py $f t - 2>&1 | cut -d' ' -f2- | cut -c1-${C:-420})"; done
