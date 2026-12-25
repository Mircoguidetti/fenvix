# snap.sh NAME: copy of front that can run on its own; then translate-only over the known list in the background. The end is when /tmp/o2_NAME.txt has one line for each known circuit
. /tmp/env.sh; mkdir -p /tmp/w/traduttore-radice; for x in n5-clock fase1; do [ -e /tmp/w/$x ] || ln -s $FENVIX/lab/rtl-fpga/$x /tmp/w/$x; done   # front/ looks for them two folders up
[ -e /tmp/w/traduttore-radice/$1 ] && { echo "the name $1 is already there"; exit 1; }
cp -r $R/front /tmp/w/traduttore-radice/$1; (cd /tmp/w/traduttore-radice/$1 && python3 -c 'import sys; sys.path.insert(0, "."); import check') || { echo "the copy does not run"; exit 1; }
(setsid python3 /tmp/outs2.py /tmp/w/traduttore-radice/$1 > /tmp/o2_$1.txt 2>/tmp/o2_$1.err &)
