# one.sh SEED... : the circuit and its outcome
. /root/amb.sh; export PYTHONDONTWRITEBYTECODE=1; mkdir -p /tmp/cr/g11/c; cd /tmp/cr/g11/c
for s in "$@"; do python3 -I -c "
import sys; sys.path.insert(0,'/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front'); import fuzz; open('case_$s.sv','w').write(fuzz.circuit($s,'moments')[2])"; done
python3 -I /tmp/cr/g11/all.py $(for s in "$@"; do echo case_$s.sv; done)
