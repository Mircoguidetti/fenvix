"""circuits of the project's generators, with `line before each process: many processes are at the same place of the source, as in code that a template program writes"""
import os,sys,re; sys.path.insert(0,os.environ["FRONT"]); import fuzz
K=["order","clocks","rare","corners","p_begin","p_mid","gev","gclk","q_a","gmix","init","mix","p_div","gloop","ra_two","x_lane"]
def split(t): return re.sub(r"(?m)^(\s*)(?=(always|initial|assign|always_\w+)\b)", '`line 7 "x.v" 0\n ', re.sub(r"(?<=;) *(?=(?:always|initial|assign|always_\w+)\b)|(?<=\bend) +(?=(?:always|initial|assign|always_\w+)\b)", "\n", t))
def kind(s): return K[s%len(K)]
def text(s, line=True):
    t=fuzz.circuit(s,kind(s))[2]; return split(t) if line else t
