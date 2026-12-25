source /home/claude/strumenti/ambiente.sh; export LD_LIBRARY_PATH=/home/claude/strumenti/inst/lib TMPDIR=/tmp/rev_g16_c/tmp; cd $TMPDIR
b=$(basename $1 .sv); for o in "" -O0 -O3 --public-flat-rw; do rm -rf d; verilator --cc --exe --build -Wno-fatal $o --prefix Vt --top $b -Mdir d $1 $2 >o.log 2>&1 || tail -3 o.log; echo "$b [$o] $(d/Vt)"; done; rm -rf d
