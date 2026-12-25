source /home/claude/strumenti/ambiente.sh
export LD_LIBRARY_PATH=/home/claude/strumenti/inst/lib PYTHONDONTWRITEBYTECODE=1 TMPDIR=/tmp/rev_g12p12_c/tmp
R=/tmp/rev_g12p12_c; F=$R/repo/lab/rtl-fpga/traduttore-radice/front; K=$R/repo/lab/rtl-fpga/traduttore-radice/casi
j() { (cd ${FR:-$F}; for x in "$@"; do timeout 95 python3 -I check.py $R/findings/$x.sv ${TOP:-$x} - ${CK:-clk=2} 2>&1 | sed "s|$R/findings/||" | cut -c1-${W:-700}; done) }
OLD=$R/old/lab/rtl-fpga/traduttore-radice/front
