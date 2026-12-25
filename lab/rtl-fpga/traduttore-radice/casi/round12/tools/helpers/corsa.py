import os; os.chdir(os.environ['R'])   # change the seed, the list and the second line before
L=[("5000","xa"),("5000","xb"),("3000","b_wide"),("3000","d_part"),("6000","p_div"),("3000","p_mem"),("5000","p_mid"),("1600","p_wide"),("1600","p_pos"),("1600","p_units"),("1600","p_table"),("1600","c_gt"),("1600","c_gt2"),("800","c_gt3"),("1600","x_lane"),("2500","w_int"),("1600","n_wide"),("1600","h_idx"),("1600","c_small"),("1600","garr"),("1600","n_tab"),("2000","twice"),("2500","order"),("2500","rare"),("3000",""),("2500","chain"),("2000","corners"),("2000","mix"),("2000","refused")]
s=277000000; o=["# one run per line: "+open("github/corsa.txt").readline().split(": ",1)[1].strip(),"# fifteenth run (25/12/2026), short: the known circuits, now judged against -O0 too, the new generators p_div, p_mem and p_mid, and the parts of the code changed after the eleventh pass. The whole one is corsa_intera.txt","plain all","known"]
for n,g in L: o.append(f"fuzz {n} {s} {g}".strip()); s+=100000
o+=["plain on",f"mutants 200 {s}",f"graph 1500 {s+100000}"]
open("github/corsa.txt","w").write("\n".join(o)+"\n")
