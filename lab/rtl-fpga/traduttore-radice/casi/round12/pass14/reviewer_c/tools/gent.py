import sys; F="/tmp/rev_g14_c/repo/lab/rtl-fpga/traduttore-radice/front"; sys.path.insert(0,F); sys.path.insert(1,"/tmp/rev_g14_c/tools"); import sc
k,n,f=sys.argv[1],int(sys.argv[2]),sys.argv[3]; open(f,"w").write(sc.X[k][1](n))
