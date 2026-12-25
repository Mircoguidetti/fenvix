"""random: how an `initial` and a process write the same register, with loops of every length, and who reads it"""
import random
def make(name, r):
    n=r.choice((4,8,16,40,80,100)); w=r.choice((1,1,2,4)); arr=r.random()<.3; N=n*w
    decl=f"logic [{w-1}:0] m [{n}];" if arr else f"logic [{N-1}:0] m;"
    el=lambda i: f"m[{i}]" if arr else (f"m[{i}]" if w==1 else f"m[({i})*{w} +: {w}]")
    op=lambda: r.choice(("<=","<=","="))
    val=r.choice((f"{w}'(i)",f"{w}'(i >> 1)",f"{w}'(i[0])"))
    one=r.choice(("0","1","3"))
    ini=r.choice((f"for (int i = 0; i < {n}; i++) {el('i')} {op()} {val};",)*2+(f"begin {el('0')} {op()} {one}; {el('1')} {op()} 1; end",)+(() if arr else (f"m {op()} {one};",f"begin m = {one}; for (int i = 0; i < {n}; i++) if (i % 3 == 0) {el('i')} <= {val}; end")))
    k=r.randrange(4)
    if k==0: body=f"for (int i = 0; i < {n}; i++) if ({r.choice(('c','a[i%8]','i == a','1'))}) {el('i')} <= {r.choice((val,'a[i%8]',el(f'(i+1)%{n}')))};"
    elif k==1 and not arr: body=f"if (c) m <= {{m, a}};"
    else: body=f"if (a[0]) {el(f'a%{n}')} <= b;"
    pr=f"always_ff @(posedge clk) {body}"
    if r.random()<.15: pr=f"always_latch if (c) {el(f'b%{n}')} = a;"
    rd=f"{el(f'a%{n}')} ^ {el(f'b%{n}')}"
    return f"module {name}(input clk, c, input [7:0] a, b, output [{w-1}:0] o);\n {decl}\n initial {ini}\n {pr}\n assign o = {rd};\nendmodule\n"
