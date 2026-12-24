# par.sh KIND COUNT SEED: a random run with the current code, only what is not same/stop, and the reasons
cd /home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front; . /root/amb.sh; export PYTHONDONTWRITEBYTECODE=1
timeout 115 python3 -I fuzz.py $2 $3 0/1 ${4:-2} $1 2>&1 | grep "different\|broken\|slow\|two answers\|partial\|^REASON\|^COUNT {" | cut -c1-300
