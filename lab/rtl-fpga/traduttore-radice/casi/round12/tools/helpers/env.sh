# the repository in another folder: export FENVIX=... before. known.tsv holds what the judge says with FRONT_PLAIN=all (from the fifteenth run on)
source /home/claude/strumenti/ambiente.sh; export LD_LIBRARY_PATH=/home/claude/strumenti/inst/lib PYTHONDONTWRITEBYTECODE=1 FRONT_PLAIN=all
export FENVIX=${FENVIX:-/home/claude/fenvix}; export R=$FENVIX/lab/rtl-fpga/traduttore-radice; mkdir -p /tmp/n/d /tmp/cr/b3; cd $R/front
