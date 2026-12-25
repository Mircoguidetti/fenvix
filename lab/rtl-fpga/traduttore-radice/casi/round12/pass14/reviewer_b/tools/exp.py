"""each line: declarations/logic ; output expr ; expected function of inputs (python). inputs: a 8 bits, b 8 bits signed, c 4 bits. All in one module; compares Verilator (= the translator, judged apart) with values written by hand from the standard"""
import subprocess,random,tempfile,shutil,os
s8=lambda x:(x&255)-256 if x&128 else x&255
s4=lambda x:(x&15)-16 if x&8 else x&15
T=[
("wire signed [15:0] y# = b[7:0];","16'(y#)",lambda a,b,c:b),
("wire signed [15:0] y# = {b};","y#",lambda a,b,c:b),
("logic signed [1:0][3:0] p#; assign p# = a; wire signed [15:0] y# = p#[1];","y#",lambda a,b,c:a>>4),
("typedef logic signed [3:0] n#_t; n#_t [1:0] p#; assign p# = a; wire signed [15:0] y# = p#[1];","y#",lambda a,b,c:s4(a>>4)&0xffff),
("typedef struct packed {logic signed [3:0] h; logic [3:0] l;} s#_t; s#_t p#; assign p# = a; wire signed [15:0] y# = p#.h;","y#",lambda a,b,c:s4(a>>4)&0xffff),
("wire signed m# = a[0]; wire [15:0] y# = m#;","y#",lambda a,b,c:0xffff if a&1 else 0),
("wire [15:0] y#; subs u#(a[3:0], y#[7:0]); assign y#[15:8] = 0;","y#",lambda a,b,c:s4(a)&255),
("wire [15:0] y#; subi u#(b, y#);","y#",lambda a,b,c:s8(b)&0xffff),
("wire [15:0] y#; subi u#($signed(c), y#);","y#",lambda a,b,c:s4(c)&0xffff),
("wire [15:0] y#; subi u#(b[7:0], y#);","y#",lambda a,b,c:b),
("wire [7:0] y#; bitm u#[3:0](a[3:0], a[7:4], y#);","y#",lambda a,b,c:sum(((a>>i&1)<<1|(a>>4+i&1))<<2*i for i in range(4))),
("wire [7:0] y#; bitm u#[0:3](a[3:0], a[7:4], y#);","y#",lambda a,b,c:sum(((a>>i&1)<<1|(a>>4+i&1))<<2*i for i in range(4))),
("wire [1:0] y#[3:0]; bitn u#[0:3](a, y#);","{y#[3],y#[2],y#[1],y#[0]}",None),
("logic [3:0] x#[0:1], z#[1:0]; assign x#[0]=a[3:0]; assign x#[1]=a[7:4]; assign z# = x#;","{z#[1],z#[0]}",lambda a,b,c:(a&15)<<4|a>>4),
("wire [0:7] x# = a;","x#[2 +: 3]",lambda a,b,c:a>>3&7),
("wire [0:7] x# = a;","x#[5 -: 3]",lambda a,b,c:a>>2&7),
("wire [0:7] x# = a;","x#[c[2:0]]",lambda a,b,c:a>>(7-(c&7))&1),
("wire [7:0] y# = {<<3{a}};","y#",lambda a,b,c:(a&7)<<5|(a>>3&7)<<2|a>>6),
("wire [11:0] y# = {<<4{a, c}};","y#",lambda a,b,c:c<<8|(a&15)<<4|a>>4),
("wire [15:0] y#; assign y# = {<<{a}};","y#",lambda a,b,c:int(f"{a:08b}"[::-1],2)<<8),
("logic [7:0] y#; always_comb begin y# = 1; foreach (a[i]) if (a[i]) y# = y# * 3 + i; end","y#",lambda a,b,c:__import__('functools').reduce(lambda y,i:(y*3+i)&255 if a>>i&1 else y,range(7,-1,-1),1)),
("","16'(-a ** 2)",lambda a,b,c:((-a)**2)&0xffff),
("wire [15:0] y# = 2 ** c[1:0] ** 2;","y#",lambda a,b,c:(2**(c&3))**2),
("","!a == c",lambda a,b,c:int((a==0)==c)),
("","a & b == c",lambda a,b,c:a&int((s8(b)&255)==c)),
("","8'(a << 1 + c[0])",lambda a,b,c:a<<(1+(c&1))&255),
("","a[0] ? b[0] ? 1 : 2 : c[0] ? 3 : 4",lambda a,b,c:(1 if b&1 else 2) if a&1 else 3 if c&1 else 4),
("","~a[3:0] ^ c",lambda a,b,c:(~(a&15)^c)&0xffffffffffffffff if 0 else ((~a)&15)^c),
("","16'(4'd20 + a)",lambda a,b,c:4+a),
("logic [3:0] y#; always_comb case (c) -1: y# = 1; 4'hf: y# = 2; default: y# = 3; endcase","y#",lambda a,b,c:2 if c==15 else 3),
("logic [3:0] y#; always_comb case (b) -1: y# = 1; 8'hff: y# = 2; default: y# = 3; endcase","y#",lambda a,b,c:2 if b==255 else 3),
("logic [3:0] y#; always_comb case (b) -1: y# = 1; -8'sd3: y# = 2; default: y# = 3; endcase","y#",lambda a,b,c:1 if b==255 else 2 if b==253 else 3),
("typedef enum {A#=-1,B#=5} e#_t; e#_t v#; always_comb v# = a[0] ? A# : B#;","v# < 0",lambda a,b,c:a&1),
("","b inside {[-3:3]}",lambda a,b,c:int(-3<=s8(b)<=3)),
("","b > c",lambda a,b,c:int(b>c)),
("","b > 4'sd3",lambda a,b,c:int(s8(b)>3)),
("","$clog2(a)",lambda a,b,c:max(a-1,0).bit_length()),
("function [15:0] f#(input signed [15:0] x); f# = x; endfunction","f#(b)",lambda a,b,c:s8(b)&0xffff),
("function [15:0] f#(input signed [15:0] x); f# = x; endfunction","f#(b[7:0] + c)",lambda a,b,c:b+c),
("wire [15:0] y# = a + ($signed(b) >>> 2);","y#",lambda a,b,c:(a+((b)>>2))&0xffff),
("wire signed [15:0] y# = b + ($signed(b) >>> 2);","y#",lambda a,b,c:(s8(b)+(s8(b)>>2))&0xffff),
("wire [15:0] y# = (b >>> 1) + 0;","y#",lambda a,b,c:(s8(b)>>1)&0xffff),
("wire [15:0] y# = (b >>> 1) + 1'b0;","y#",lambda a,b,c:b>>1),
("wire signed [15:0] y# = a[0] ? b : c;","y#",lambda a,b,c:b if a&1 else c),
("wire [15:0] y# = {2{b}} >>> 4;","y#",lambda a,b,c:(b<<8|b)>>4),
("logic [7:0] y#; always_comb begin y# = a; y#[3:0] += c; y#[7:4]++; end","y#",lambda a,b,c:(a&15)+c&15|((a>>4)+1&15)<<4),
("logic signed [7:0] y#; always_comb begin y# = b; y# >>>= 2; end","y# < 0",lambda a,b,c:b>>7),
("logic signed [7:0] y#; always_comb begin y# = b; y# /= 4; end","8'(y#)",lambda a,b,c:int(s8(b)/4)&255),
("logic [15:0] y#; always_comb begin y# = 0; y# -= b; end","y#",lambda a,b,c:-s8(b)&0xffff),
("logic [15:0] y#; always_comb {y#[3:0], y#[15:4]} = {c, 12'(b)};","y#",lambda a,b,c:c|(s8(b)&0xfff)<<4),
("wire [15:0] y# = '1 ^ b;","y#",lambda a,b,c:0xffff^b),
("wire [15:0] y# = $signed({1'b1, c}) * 5'sd3;","y#",lambda a,b,c:(c-16)*3&0xffff),
("wire [15:0] y# = signed'(c) + b;","y#",lambda a,b,c:(s4(c)+s8(b))&0xffff),
("wire [15:0] y# = 12'(b) ;","y#",lambda a,b,c:s8(b)&0xffff),
("wire [15:0] y# = unsigned'(12'(b));","y#",lambda a,b,c:s8(b)&0xfff),
("wire [15:0] y# = byte'(a);","y#",lambda a,b,c:s8(a)&0xffff),
("logic [15:0] y#; always_comb begin int k; k = b; y# = k >> 28; end","y#",lambda a,b,c:(s8(b)&0xffffffff)>>28),
("wire [15:0] y# = (a > 3) + (c > 3) + 1'b1;","y#",lambda a,b,c:int(a>3)+int(c>3)+1),
("wire y# = (a[0] + a[1]) == 2;","y#",lambda a,b,c:int((a&3)==3)),
("wire y# = {a[0] + a[1]} == 2'd2;","y#",lambda a,b,c:0),
("wire [7:0] y# = {a[7:4] + c, 4'h0};","y#",lambda a,b,c:((a>>4)+c&15)<<4),
("wire [7:0] y# = $bits(a + 16'd1) + $bits({a,b}) + $size(a);","y#",lambda a,b,c:40),
("logic [2:0] y#; always_comb begin y# = 0; casez (a) 8'b1???????: y# = 7; 8'b01??????: y# = 6; 8'b??1?????: y# = 5; endcase end","y#",lambda a,b,c:7 if a>>7 else 6 if a>>6&1 else 5 if a>>5&1 else 0),
("logic [3:0] m#[2][3]; always_comb begin foreach (m#[i,j]) m#[i][j] = a[3:0] + i*3 + j; end wire [3:0] t#[3] = m#[c[0]];","t#[2]",lambda a,b,c:(a&15)+(c&1)*3+2&15),
("wire [7:0] y# = 8'(b * b >>> 8);","y#",lambda a,b,c:(s8(b)**2&0xff if 0 else (lambda v:(v-(1<<32) if v>>31 else v)>>8)(s8(b)**2&0xffffffff))&255 if 0 else ((s8(b)**2&255)-256 if s8(b)**2&128 else s8(b)**2&255)>>8&255),
]
src="module subs(input signed [3:0] i, output signed [3:0] o); assign o = i; endmodule\nmodule subi(input [15:0] i, output [15:0] o); assign o = i; endmodule\nmodule bitm(input x, y, output [1:0] z); assign z = {x, y}; endmodule\nmodule bitn(input [1:0] x, output [1:0] z); assign z = x; endmodule\n"
src+=f"module t_exp(input [7:0] a, input signed [7:0] b, input [3:0] c, output [{len(T)-1}:0][15:0] o);\n"+"\n".join(f" {d.replace('#',str(i))} wire [15:0] o{i} = {e.replace('#',str(i))}; assign o[{i}] = o{i};" for i,(d,e,_) in enumerate(T))+"\nendmodule\n"
open("/tmp/rev_g14_b/findings/t/exp.sv","w").write(src); D=tempfile.mkdtemp(); r=random.Random(7); S=[(r.randrange(256),r.choice([r.randrange(256),255,253,128,0]),r.randrange(16)) for _ in range(200)]
open(D+"/m.cpp","w").write('#include "V.h"\n#include <cstdio>\nint main(){auto t=new V;'+"".join(f"t->a={a};t->b={b};t->c={c};t->eval();for(int i=0;i<{len(T)};i++)printf(\"%x \",t->o[i/2]>>i%2*16&0xffff);puts(\"\");" for a,b,c in S)+"}")
q=subprocess.run(["verilator","--cc","--exe","--build","--prefix","V","--top-module","t_exp","--no-timing","-Wno-fatal","-Wno-lint","-Wno-style","-Mdir",D+"/o","-o","x","/tmp/rev_g14_b/findings/t/exp.sv",D+"/m.cpp"],capture_output=True,text=True)
if q.returncode: print(q.stderr[:1500])
else:
    bad={}
    for s,l in zip(S,subprocess.run([D+"/o/x"],capture_output=True,text=True).stdout.splitlines()):
        for i,v in enumerate(l.split()):
            f=T[i][2]
            if f and int(v,16)!=f(*s)&0xffff: bad.setdefault(i,(s,hex(f(*s)&0xffff),v))
    print(len(T),"forms, different:",len(bad))
    for i,x in bad.items(): print(i,T[i][:2],x)
shutil.rmtree(D)
