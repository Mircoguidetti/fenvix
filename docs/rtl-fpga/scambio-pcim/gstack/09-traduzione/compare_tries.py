"""Changes that compare.py must see: the 25 of the first review of the code (9 were not seen then) and one of the second, one at a time in a copy.
   compare_tries.py <old lab/rtl-fpga> <new lab/rtl-fpga> <empty folder for the copies>"""
import os
import shutil
import subprocess
import sys

OLD, N, M = sys.argv[1], sys.argv[2] + '/', sys.argv[3] + '/lab'
COMPARE = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'compare.py')
T=[('scambio-pcim/bench/real_cores.py',"'unique'","'0'",'x-assign/x-initial unique -> 0'),
('scambio-pcim/build.sh','--x-assign unique --x-initial unique','--x-assign 0 --x-initial 0','build.sh: registers no longer random'),
('scambio-pcim/build.sh','-GPOS0','-DNOPOS0','build.sh: POS0 not passed'),
('scambio-pcim/bench/bench.cpp','if (st != 5) bad(','if (0 && st != 5) bad(','a check disabled'),
('scambio-pcim/bench/bench.cpp','{"far", "lontane"}','{"far", "far"}','seed'),
('scambio-pcim/bench/bench.cpp','{"far", "lontane"}','{"farr", "lontane"}','seed2'),
('scambio-pcim/bench/bench.cpp','return i == before.end() ? family : i->second;','return family;','seed_name does nothing (second review)'),
('scambio-pcim/bench/bench.cpp','family == "far"','family == "fer"','family not recognised'),
('scambio-pcim/bench/bench.cpp','printf("FAIL %s %lu','printf("BAD! %s %lu','FAIL label'),
('scambio-pcim/bench/duration.h','printf("FAIL %s','printf("WRONG %s','duration FAIL label'),
('scambio-pcim/bench/real_cores.py',"group == 'dense'","group == 'densi'",'group falls into inputs'),
('scambio-pcim/all_tests.py',"group == 'no rst'","group == 'senza rst'",'no rst in all_tests falls into another'),
('exchange-shell/tests/cores.py',"group == 'no rst'","group == 'senza rst'",'no rst in cores falls'),
('scambio-pcim/all_tests.py',"run_case('crashes'","run_case('cadute'",'crashes'),
('exchange-shell/tests/cores.py',"run_case('crashes'","run_case('cadute'",'crashes in cores'),
('scambio-pcim/all_tests.py',"startswith('FAIL')","startswith('MALE')",'FAIL lines not read'),
('exchange-shell/run_tests.py',"'FAIL' not in t","'MALE' not in t",'duration FAIL not read'),
('exchange-shell/run_tests.py',"startswith('FAIL')","startswith('MALE')",'FAIL lines not read shell'),
('scambio-pcim/faults.py',"'caught ' in x","'preso ' in x",'counter'),
('scambio-pcim/faults.py',"'does not build: '","'x: '",'msg'),
('exchange-shell/run_tests.py',"'FNXS_BUILD'","'FNXS_CARTELLA'",'env one side'),
('scambio-pcim/bench/real_cores.py',"'fnxs_send.sv'","'fnxs_manda.sv'",'file'),
('exchange-shell/run_tests.py',"all_tests.REAL","all_tests.RANDOM",'x'),
('exchange-shell/tests/cores.py',"('xs_', 'OCL'","('ZZZ', 'OCL'",'word'),
('exchange-shell/tests/bench_top.sv',"dut.exchange.stopped","dut.exchange.on",'probe'),
('scambio-pcim/rtl/fnxs_send.sv',"// AXI4, write channels\n","",'comment line removed'),
]
unseen = 0
for f,a,b,w in T:
    if w is None: continue
    shutil.rmtree(M,ignore_errors=True); shutil.copytree(N+'scambio-pcim',M+'/scambio-pcim'); shutil.copytree(N+'exchange-shell',M+'/exchange-shell')
    t=open(f'{M}/{f}').read(); c=t.count(a)
    if not c: print('ABSENT',f,a); continue
    open(f'{M}/{f}','w').write(t.replace(a,b))
    r=subprocess.run(['python3','-B',COMPARE,OLD,M],capture_output=True,text=True)
    unseen += not r.returncode
    l=r.stdout.strip().split('\n')
    print('SEEN  ' if r.returncode else 'UNSEEN',os.path.basename(f),w,f'({c}x)','|',(l[0][:110] if r.returncode and l[0:] else ''),(r.stderr.strip().split('\n')[-1][:80]))
print(unseen, 'not seen')
raise SystemExit(unseen != 0)
