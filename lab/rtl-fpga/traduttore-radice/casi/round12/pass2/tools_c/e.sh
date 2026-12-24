. /home/claude/strumenti/ambiente.sh
export PYTHONDONTWRITEBYTECODE=1 TMPDIR=/tmp/rev_g12p2_c/tmp FRONT_CACHE=/tmp/rev_g12p2_c/tmp/front-cache
export F=/tmp/rev_g12p2_c/repo/lab/rtl-fpga/traduttore-radice/front W=/tmp/rev_g12p2_c/w
ck() { python3 -I $F/check.py "$@"; }
