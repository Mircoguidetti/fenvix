"""Prototype (throwaway): compare the bench's REAL preprocessor run with the text the wrapper was made from.
A: chip text inside the real build (files before + chip, real flags) == chip text used by genera.py (chip alone)
B: bench text after the chip, in the real build == same with the current wrapper in place of the chip (here an empty module stands in for the wrapper).
VELOCE etc.: cases taken from prova_vecchio.sh; the round 27 cases are not on the branch, so not tried"""
import subprocess, os, tempfile, sys
V='/home/claude/strumenti/inst/bin/verilator'
C='/tmp/ag/lab/rtl-fpga/g1-g2/chip/'; B='/tmp/ag/lab/rtl-fpga/g1-g2/banco/'
d=tempfile.mkdtemp(); a,b=d+'/a.sv',d+'/b.sv'
open(a,'w').write('FNX_CHIP_BEGIN\n'); open(b,'w').write('FNX_CHIP_END\n')
def chip_text(flags,before,chip,inc):
    r=subprocess.run([V,'-E','-P','--timing','-Wno-fatal',*inc,*flags,*before,a,*chip,b],capture_output=True,text=True)
    if r.returncode: return 'ERR '+r.stderr[:200]
    t=r.stdout; return t[t.index('FNX_CHIP_BEGIN')+14:t.index('FNX_CHIP_END')].split()
VEL=['+define+VELOCE']; PU=[B+'prima_undefineall.sv']
# (name, chip, -I, flags, files before, does the chip change?)  expected answers from prova_vecchio.sh / RISULTATI.md
cases=[
('macro_banco',['macro_banco.v'],[],['+define+LUNGO'],[],1),
('macro_serie',['macro_serie.v'],[],["+define+PASSO=8'h05"],[],1),
('macro_dentro',['macro_dentro.v'],[],['+define+FPGA','+define+USA_DSP'],[],1),
('macro_corpo',['macro_corpo.v'],[],['+define+GRANDE'],[],1),
('macro_header_tolta',['macro_header/macro_header.v'],['macro_header'],[],[B+'prima_macro_header_tolta.sv'],1),
('undefineall',['undefineall.v'],[],VEL,[],1),
('macro_parametro',['macro_parametro.v'],[],VEL,[],1),
('macro_incollata',['macro_incollata.v'],[],['+define+USA_VELOCE'],[],1),
('macro_name_next_line',['macro_name_next_line.v'],[],VEL,[],1),
('macro_name_from_macro',['macro_name_from_macro.v'],[],VEL,[],1),
('comment_backslash_param',['comment_backslash_param.v'],[],VEL,[],1),
('directive_in_string',['directive_in_string.v'],[],['+define+MS_PASSO'],[],1),
('guardia_provata',['guardia_provata/gu.v'],['guardia_provata/inc'],[],[B+'prima_guardia_provata.sv'],1),
('guard_untaken',['guard_untaken/gu2.v'],['guardia_provata/inc'],[],[B+'prima_guardia_provata.sv'],1),
('header_untaken_branch',['header_untaken_branch/hh.v'],['header_untaken_branch/inc'],['+define+HH_A','+define+HH_B'],[],1),
('guard_around_include',['guard_around_include/xg.v'],['guard_around_include/inc'],["+define+X_PASSO=8'd5"],[],1),
('serie_header',['serie_header/vs.v'],['serie_header'],["+define+PASSO=8'h05"],[],1),
('guard_around_include, same header before',['guard_around_include/xg.v'],['guard_around_include/inc'],[],[B+'before_guard_around_include.sv'],0),
('macro_verilator',['macro_verilator.v'],[],[],[],0),
('macro_banco, unrelated define',['macro_banco.v'],[],['+define+ALTRO'],[],0),
('undefineall_coda, file before',['undefineall_coda.v'],[],[],PU,0),
]
bad=0
for n,chip,inc,fl,bef,exp in cases:
    chip=[C+x for x in chip]; inc=['-I'+C+x for x in inc]
    ref=chip_text([],[],chip,inc); real=chip_text(fl,bef,chip,inc)
    err=isinstance(ref,str) or isinstance(real,str)
    got=int(ref!=real); ok=(got==exp) and not err; bad+=not ok
    print('ok ' if ok else 'BAD',n,'differs' if got else 'same','' if not err else (ref if isinstance(ref,str) else real))
print('wrong:',bad,'of',len(cases))
# header with the same name found first through the bench's own -I (limit declared open in RISULTATI.md)
x=chip_text([],[],[C+'serie_header/vs.v'],['-I'+C+'serie_header']); y=chip_text([],[],[C+'serie_header/vs.v'],['-I/tmp/rv/alt','-I'+C+'serie_header'])
print('ok ' if x!=y and not isinstance(y,str) else 'BAD','other header through -I','differs' if x!=y else 'same')
# B: bench text after the chip, against the same with an empty module in place of the chip (a wrapper that repeats nothing)
def after(first,bef,bench):
    r=subprocess.run([V,'-E','-P','--timing','-Wno-fatal',*bef,*first,b,bench],capture_output=True,text=True)
    t=r.stdout; return t[t.index('FNX_CHIP_END'):].split() if not r.returncode else 'ERR'+r.stderr[:200]
stub=d+'/stub.sv'; open(stub,'w').write('module stub; endmodule\n')
for n,chip,bef,bench,exp in [('macro_tolta','macro_tolta.v',[B+'prima_macro_tolta.sv'],'tb_macro_tolta.sv',1),
  ('undef_in_macro','undef_in_macro.v',PU,'tb_undefineall_pa.sv',1),('undefineall_macro','undefineall_macro.v',PU,'tb_undefineall_pa.sv',1),
  ('undefineall_ramo','undefineall_ramo.v',PU,'tb_undefineall_pa.sv',0),('macro_banco','macro_banco.v',[],'tb_macro_banco.sv',1)]:
    x,y=after([C+chip],bef,B+bench),after([stub],bef,B+bench)
    print('B','ok ' if (x!=y)==bool(exp) and not isinstance(x,str) else 'BAD',n,'differs' if x!=y else 'same')
