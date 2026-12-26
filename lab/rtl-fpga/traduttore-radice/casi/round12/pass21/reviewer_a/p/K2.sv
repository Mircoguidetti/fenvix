
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 function automatic logic [7:0] f(input logic [7:0] x); logic [7:0] m[4]; m[0]=1; m[1]=x; m[2]=5; m[3]=9; return m[x[1:0]]; endfunction assign g=f(a); assign h=g;
endmodule
