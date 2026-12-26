#!/bin/bash
# uvm-light-stops/stage.sh new, then two small changes in the copy for a chip where only some cores are watched: UVM knows all the cores of the chip (NTILES), the
# reader of the rings only the watched ones (WATCHED). With all of them watched nothing is different. Usage: bash stage.sh DIR WATCHED        -> DIR/uvm-ring-sum
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); T=$2; bash "$HERE/../uvm-light-stops/stage.sh" "$1" new; D=$1/uvm-ring-sum
once() { [ "$(grep -cF -- "$2" "$D/$1")" = "$3" ] || { echo "$1 has changed: $2"; exit 1; }; }
once tb_attach.sv 'attach_open(path, agents, `NTILES,' 1; sed -i 's/attach_open(path, agents, `NTILES,/attach_open(path, agents, `WATCHED,/' "$D/tb_attach.sv"
old='  +define+NTILES="$NT" +incdir+"$D" +incdir+"$BU" +incdir+"$UP/uvm" "$UVM"'; once build.sh "$old" 1
sed -i 's/^  +define+NTILES="$NT" +incdir+"$D" +incdir+"$BU" +incdir+"$UP\/uvm" "$UVM"/  +define+WATCHED='"$T"' +define+NTILES="$NT" +incdir+"$D" +incdir+"$BU" +incdir+"$UP\/uvm" "$UVM"/' "$D/build.sh"
once build.sh "+define+WATCHED=$T " 1
once link_faults.sh "LIMIT=300" 1; sed -i 's/LIMIT=300/LIMIT=${LIMIT:-300}/' "$D/link_faults.sh"            # the model of the new engine is slower than the old one
