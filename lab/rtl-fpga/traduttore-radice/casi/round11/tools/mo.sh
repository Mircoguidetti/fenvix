# mo.sh PART PARTS JOBS SEED
. /root/amb.sh; export PYTHONDONTWRITEBYTECODE=1; cd /home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front
timeout 118 python3 -I fuzz.py all ${4:-0} $1/$2 $3 moments
