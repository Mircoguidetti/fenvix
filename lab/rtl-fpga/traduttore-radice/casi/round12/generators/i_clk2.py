"""clocks through hierarchy, functions, arrays and generate blocks, to every use; written apart from gen_given.py"""
def module(name, r):
    names=["ca","cb","cc"]; given=sorted(r.sample(names,r.choice([1,2,2,3]))); L=["//C "+",".join(f"{n}={p}@{r.randrange(p//2)}" for n in given for p in [r.choice([2,4,4,6,8])])]
    L.append(f"module gt{name}(input c, input e, output logic g); logic q; always_latch if (!c) q = e; assign g = c & q; endmodule")
    L.append(f"module lt{name}(input c, input [1:0] e, output logic [1:0] g); always @(*) if (c) g = e; endmodule")
    L.append(f"module dv{name}(input c, input r, output logic g); always_ff @({r.choice(['posedge','negedge'])} c or posedge r) if (r) g <= 0; else g <= ~g; endmodule")
    L.append(f"module {name}(input ca, cb, cc, f, input [7:0] a, output logic [7:0] o, p, output logic q);"); made=[]
    some=lambda: r.choice(names+made+made)
    for k in range(r.choice([1,2,3,4])):
        x,y=some(),some(); v=f"w{k}"
        L.append(r.choice([f"wire {v}; gt{name} u{k}({x}, {y}, {v});",f"wire {v}; gt{name} u{k}({x}, {y}, {v});",f"wire {v}, t{k}; lt{name} u{k}({x}, {{{y}, a[0]}}, {{{v}, t{k}}});",f"wire {v}; dv{name} u{k}({x}, {r.choice(['f','1'+chr(39)+'b0',y])}, {v});",
          f"wire {v} = a[{k}] ? {x} : {y};",f"logic {v}; always_comb case ({{{x}, f}}) 2'b10: {v} = {y}; 2'b11: {v} = 1; default: {v} = 0; endcase",f"logic [1:0] z{k}; always_latch if ({x}) z{k}[a[1]] = {y}; wire {v} = ^z{k};",
          f"logic {v}; always_ff @(posedge {x}) if ({y}) {v} <= a[{k}]; else {v} <= ~{v};",f"logic {v}; always_latch begin if (f) {v} = {x}; else if ({y}) {v} = a[2]; end"])); made.append(v)
    e=lambda: r.choice(["posedge","negedge"])
    L.append(r.choice([f"always_ff @({e()} {some()}) o <= o + a;",f"always_ff @({e()} {some()} iff {some()}) o <= o + 1;",f"always @({some()}) o = a;",f"always_ff @({e()} {some()} or posedge {some()}) o <= o + 1;" if 0 else f"always_ff @({e()} {some()}) if (f) o <= 0; else o <= {{o[6:0], {some()}}};"]))
    L.append(r.choice([f"always_latch if ({some()}) p = o ^ a;",f"logic [7:0] m [4]; always_ff @({e()} {some()}) m[a[1:0]] <= o; assign p = m[{{{some()}, f}}];",f"always_comb begin p = a; if ({some()}) p[a[2:0]] = {some()}; end","assign p = 0;"]))
    L.append(r.choice([f"assign q = {some()};",f"always_ff @({e()} {some()}) q <= {some()};","assign q = f;"])); L.append("endmodule"); return "\n".join(L)+"\n"


make = module
