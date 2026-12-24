import sys
R=int(sys.argv[1]); print(f"""module ascon(input clk, input start, input [319:0] s_in, output reg [319:0] s);
function automatic [63:0] ror(input [63:0] x, input integer n); ror = (x >> n) | (x << (64 - n)); endfunction
function automatic [319:0] rnd(input [319:0] s, input [7:0] c); logic [63:0] a, b, d, e, f, t0, t1, t2, t3, t4; begin {{a,b,d,e,f}} = s; d = d ^ c; a = a ^ f; f = f ^ e; d = d ^ b;
 t0 = a ^ (~b & d); t1 = b ^ (~d & e); t2 = d ^ (~e & f); t3 = e ^ (~f & a); t4 = f ^ (~a & b); t1 = t1 ^ t0; t0 = t0 ^ t4; t3 = t3 ^ t2; t2 = ~t2;
 a = t0 ^ ror(t0,19) ^ ror(t0,28); b = t1 ^ ror(t1,61) ^ ror(t1,39); d = t2 ^ ror(t2,1) ^ ror(t2,6); e = t3 ^ ror(t3,10) ^ ror(t3,17); f = t4 ^ ror(t4,7) ^ ror(t4,41); rnd = {{a,b,d,e,f}}; end endfunction
 reg [319:0] x; integer i; always @* begin x = start ? s_in : s; for (i = 0; i < {R}; i = i + 1) x = rnd(x, 8'hf0 - i*15); end always @(posedge clk) s <= x; endmodule""")
