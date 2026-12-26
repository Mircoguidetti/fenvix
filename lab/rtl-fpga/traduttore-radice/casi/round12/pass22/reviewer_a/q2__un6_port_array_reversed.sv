// un6 port array reversed
module sub(input [7:0] p [1:0], output [15:0] o); assign o = {p[1], p[0]}; endmodule
module t(input [31:0] s, output logic [15:0] g, h); logic [7:0] m [0:1]; assign m[0]=s[7:0]; assign m[1]=s[15:8]; sub u(m, g); assign h = {m[0], m[1]}; endmodule
