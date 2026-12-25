# snap.sh NAME: copy of front that can run on its own; then translate-only over the known list in the background
. /tmp/env.sh; rm -rf /tmp/w/traduttore-radice/$1; cp -r $R/front /tmp/w/traduttore-radice/$1
(setsid python3 /tmp/outs2.py /tmp/w/traduttore-radice/$1 > /tmp/o2_$1.txt 2>/tmp/o2_$1.err &)
