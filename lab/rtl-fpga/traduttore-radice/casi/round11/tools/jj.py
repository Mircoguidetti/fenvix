import sys; sys.path.insert(0,'/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front')
import check
for x in sys.argv[1:]:
    f,t=x.split(':'); print(f.split('/')[-1],*check.apart(120,[f],t))
