"""q_a and q_b with the comments that people who use Verilator write in their sources: no_inline_task, no_inline_module, split_var, public, isolate"""
import re, q_a, q_b
def make(name, r):
    t=(q_a if r.random()<.6 else q_b).make(name,r)
    def f(m): return m.group(0)+(" /*verilator no_inline_task*/" if r.random()<.7 else "")
    t=re.sub(r"(function automatic [^;]*;)",f,t)
    if r.random()<.5: t=re.sub(r"(logic \[3:0\] m \[\d\]|logic \[\d:0\]\[3:0\] m|logic \[7:0\] arr \[8\]|\bs_t s|\bu_t u);",lambda m:m.group(1)+" /*verilator split_var*/;",t)
    if r.random()<.4: t=t.replace("{%s_if.dst"%name,"{%s_if.dst"%name).replace("(%s_if.dst i, %s_if.src o);"%(name,name),"(%s_if.dst i, %s_if.src o); /*verilator no_inline_module*/"%(name,name))
    t=re.sub(r"(fire\(\);) /\*verilator no_inline_task\*/",r"\1",t)
    return t
