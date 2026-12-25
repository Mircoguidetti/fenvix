source /tmp/rev_g15_c/env.sh; cd $F
python3 -I fuzz.py 150 865000000 0/1 1 p_ring
python3 -I fuzz.py 60 865100000 0/1 1 init
python3 -I fuzz.py 60 865200000 0/1 1 zero
python3 -I fuzz.py 60 865300000 0/1 1 p_begin
