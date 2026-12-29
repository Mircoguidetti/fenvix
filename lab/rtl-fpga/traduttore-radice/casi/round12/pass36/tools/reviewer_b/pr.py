"""pr.py MUTATION FILE: only what the proof says of a wrong translation"""
import os,sys; sys.path.insert(0,"/tmp/rev_g36_b/tools"); import mutate, proof
m,_,a=sys.argv[1].partition(":"); m!="none" and mutate.M[m](a)
for f in sys.argv[2:]: proof.main([f+":"+os.path.basename(f)[:-3]])
