import sys; sys.path.insert(0,"."); import proof
proof.SMALL,proof.LARGE=map(int,sys.argv[1].split(",")); proof.main(sys.argv[2:])
