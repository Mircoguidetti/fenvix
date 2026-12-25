import sys; sys.path.insert(0,"/tmp/rev_g15_c/repo/lab/rtl-fpga/traduttore-radice/front"); import fuzz; print(fuzz.circuit(int(sys.argv[2]),sys.argv[1])[2])
