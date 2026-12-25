"""one statement of SystemVerilog at a time (task, function, port, loop, case, parameter, array, struct, compound assignment...) with narrow operands, with a sign or without: made for other_simulator.py, so the forms
that Icarus 12 itself gets wrong are left out (q <<= E, an expression given to a wider port, and (t << c) > g - 3 with g a genvar)"""

W = {"a": 4, "b": 7, "s": 4, "t": 7, "c": 2, "e": 12}
r = None

def var():
    return r.choice(["a","b","s","t","c","e"])
def ex(d=2):
    k=r.random()
    if d==0 or k<.25: return var()
    if k<.32: return r.choice(["4'd9","-3","5'sd7","8'hf0","2","'1","-4'sd3","1'b1"])
    if k<.62: return f"({ex(d-1)} {r.choice(['+','-','*','&','|','^','+','-','~^','^~'])} {ex(d-1)})"
    if k<.70: return f"({ex(d-1)} {r.choice(['<','>=','==','!=','<=','===','!==','&&','||'])} {ex(d-1)})"
    if k<.78: return f"({ex(d-1)} {r.choice(['<<','>>','>>>','<<<'])} {r.choice(['c','2','a[1:0]','s[1:0]'])})"
    if k<.84: return f"({ex(0)}[{r.choice(['0','1'])}] ? {ex(d-1)} : {ex(d-1)})" if 0 else f"({var()} ? {ex(d-1)} : {ex(d-1)})"
    if k<.90: return f"{r.choice(['$signed','$unsigned'])}({ex(d-1)})"
    if k<.94: return f"{{{ex(d-1)}, {var()}}}".replace("'1,","1'b1,")
    if k<.97: return f"{r.choice(['-','~','!','^'])}({ex(d-1)})"
    return f"{r.choice([3,6,9])}'({ex(d-1)})"
def d(): return r.choice(["","signed "])+f"[{r.choice([1,3,4,6,8,11])}:0]"
def bad(x): return "'1" in x
def one():
    f=r.choice("repeat taskout taskinout func port_in port_out for case casez concat compound incr while ifx nba gen index arr local ret param enumx struct cmpd2 blockvar partcmp partcmp casex casex reduce arr2 initx gfor neg modc shiftw fnread latch arrfn".split()); E=ex(); pre=""; body=""
    if f=="repeat": body=f"o = 0; repeat ({E} & 15) o = o + 3;" if r.random()<.5 else f"o = 0; repeat ({r.choice(['a','c','a[1:0]'])} {r.choice('+-*')} {r.choice(['c','2','a'])}) if (o < 90) o = o + 3;"
    elif f=="taskout": pre=f"task k(input {d()} x, output {d()} y); y = x; endtask"; body=f"o = 0; k({E}, {r.choice(['o','q','o[9:2]','{q, z}'])}); o = o ^ q ^ z;"
    elif f=="taskinout": pre=f"task k(inout {d()} y); y = y + 1; endtask"; body=f"q = {E}; k(q); o = q;"
    elif f=="func": pre=f"function {d()} k(input {d()} x, input {d()} y); k = x + y; endfunction"; body=f"o = k({E}, {ex()}) {r.choice(['+ s','+ a','','> t','- 1'])};"
    elif f=="ret": pre=f"function automatic {d()} k(input {d()} x); return x - {ex(1).replace('e','x')}; endfunction"; body=f"o = k({E});"
    elif f in("port_in","port_out"): pre=f"wire {d()} w; sub u(.x({var()}), .y(w));"; body="o = w;"
    elif f=="for": body=f"o = 0; for (i = {r.choice(['0','c','-3'])}; i < {r.choice(['a','s','c + 2',E+' % 8'])}; i = i + 1) if (o < 5000) o = o + i;"
    elif f in("case","casez"): body=f"{f} ({E}) {r.choice(['4','s','-1','a'])}: o = 1; {r.choice(['2','3',chr(39)+'h0f','t'])}: o = 2; {r.choice(['b','4'+chr(39)+'d8','-3'])}: o = 3; default: o = {ex()}; endcase"
    elif f=="concat": body=f"{{q, z}} = {E}; o = {{z, q}};"
    elif f=="compound": body=f"q = {ex()}; q {r.choice(['+=','-=','*=','|=','^=','&='])} {ex(1)}; o = q;"
    elif f=="cmpd2": body=f"z = {ex()}; z {r.choice(['+=','-=','*='])} {ex(1)}; o = z;"
    elif f=="incr": body=f"q = {E}; q{r.choice(['++','--'])}; o = q;"
    elif f=="while": body=f"o = 0; q = {E}; while (q > {r.choice(['a','s','3'])} && o < 20) begin q = q - {r.choice(['1','c + 1'])}; o = o + 1; end"
    elif f=="ifx": body=f"if ({E}) o = 1; else if ({ex()}) o = 2; else o = {ex()};"
    elif f=="gen": pre=f"wire [23:0] w; genvar g; generate for (g = {r.choice([-2,0,1])}; g < 4; g = g + 1) begin : gg wire {d()} v; assign v = {ex(1)} + g; end endgenerate assign w = gg[1].v ^ gg[3].v;"; body="o = w;"
    elif f=="index": body=f"q = {E}; o = q[{r.choice(['c','a[1:0]','2'])} +: 3] + {r.choice(['s','a','t'])};"
    elif f=="arr": pre=f"reg {d()} m [0:15];"; body=f"m[a] = {E}; o = m[a] {r.choice(['+ s','','- b'])};"
    elif f=="local": pre=f"localparam {r.choice(['',d()+' ','signed ','integer '])}P = {r.choice(['-3',chr(39)+'hff','4'+chr(39)+'sd9','8'+chr(39)+'d200','-4'+chr(39)+'sd3'])};"; body=f"o = P {r.choice('+-*&')} {ex(1)};"
    elif f=="param": pre=f"wire [23:0] w; pp #(.P({r.choice(['-3','9','-1','255'])})) u(.x({var()}), .y(w));"; body="o = w;"
    elif f=="enumx": pre=f"typedef enum logic {r.choice(['','signed '])}[3:0] {{E0 = 4'd9, E1 = 4'd3}} en; en v;"; body=f"v = a[0] ? E0 : E1; o = v + {ex(1)};"
    elif f=="struct": pre=f"typedef struct packed {{logic {d()} x; logic {d()} y;}} st; st v;"; body=f"v.x = {E}; v.y = {ex(1)}; o = v.x + v.y;"
    elif f=="blockvar": body=f"begin : bb reg {d()} l; l = {E}; o = l {r.choice(['+ s','* a','> t'])}; end"
    elif f=="partcmp": body=f"q = {E}; q[{r.choice(['a[0]','1','0','c[0]'])} {r.choice(['+: 1','+: 2'])}] {r.choice(['=','+=','-=','|=','^=','*='])} {ex(1)}; o = q;"
    elif f=="casex": body=f"{r.choice(['casex','casez','case'])} ({r.choice([E,'{a[0], b[0]}','c[1:0]','t[2:0]'])}) 4'b1x?0: o = 1; {r.choice(['3','-2','3'+chr(39)+'d1'])}, {r.choice(['4'+chr(39)+'d11','-1'])}: o = 2; {r.choice(['2'+chr(39)+'bx1','5'+chr(39)+'sd3'])}: o = 3; default: ; endcase"
    elif f=="reduce": body=f"o = {r.choice(['&','|','^','~&','~|','~^'])}({E}) {r.choice(['+ s','- b','<< c',''])};"
    elif f=="arr2": pre=f"reg {d()} m [0:3][0:3];"; body=f"m[c][a[1:0]] = {E}; o = m[c][a[1:0]] {r.choice(['+ s','','- b'])};"
    elif f=="gfor": pre=f"wire [15:0] w; genvar g; generate for (g = 0; g < 16; g = g + 1) begin : gg assign w[g] = {ex(1).replace("<<<", "*").replace("<<", "*")} > g - {r.choice(['3','c',chr(39)+'d3'])}; end endgenerate"; body="o = w;"
    elif f=="modc": body=f"o = ({E}) {r.choice(['/','%'])} {r.choice(['3','-3','5'+chr(39)+'sd7','8'+chr(39)+'d5','2'])};"
    elif f=="shiftw": body=f"o = {r.choice(['s','t','a','b','$signed(e)'])} {r.choice(['<<','>>','>>>','<<<'])} {r.choice(['b','a','t','s','(a + c)'])};"
    elif f=="fnread": pre=f"function automatic {d()} k(input {d()} x); reg {d()} l; l = x; l = l {r.choice('+-*')} 3; if (l > 5) return l; return x; endfunction"; body=f"o = k({E}) {r.choice(['+ s','- t',''])};"
    elif f=="arrfn": pre=f"localparam {d()} T [0:3] = '{{-1, 7, 'h15, 3}};"; body=f"o = T[c] {r.choice('+-*')} {ex(1)};"
    elif f=="neg": body=f"o = {r.choice(['-','~'])}{var()} {r.choice(['+','-','*','>','==','<<'])} {ex(1)};"
    else: body=f"o = {E};"
    return f,pre,body


def make(name, source):
    global r
    r = source
    _, pre, body = one()
    return (f"module pp #(parameter {r.choice(['', 'signed ', '[3:0] ', 'integer '])}P = 1)(input [3:0] x, output [23:0] y); assign y = x + P; endmodule\nmodule sub(input {d()} x, output {d()} y); assign y = x; endmodule\n"
            f"module {name}(input clk, input [3:0] a, input [6:0] b, input signed [3:0] s, input signed [6:0] t, input [1:0] c, input [11:0] e, output reg [23:0] o);\n  integer i; reg {d()} q; reg {d()} z;\n  {pre}\n  always @(posedge clk) begin q = 0; z = 0; {body} end\nendmodule\n")
