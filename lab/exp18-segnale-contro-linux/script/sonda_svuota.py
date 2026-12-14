import sys, time
sys.path.insert(0, '/home/user/fenvix/lab/exp9-densita-vera/script')
import fenvixd
cg = sys.argv[1]
pids = [int(x) for x in open(cg + '/cgroup.procs').read().split()]
t = time.time(); fenvixd.pageout(pids); t1 = time.time()
open(cg + '/memory.force_empty', 'w').write('0'); t2 = time.time()
print('pageout %.2fs force_empty %.2fs' % (t1 - t, t2 - t1))
