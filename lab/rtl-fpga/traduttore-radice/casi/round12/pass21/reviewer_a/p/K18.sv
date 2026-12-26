
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 generate if (f(1)==3) assign g=1; else assign g=2; endgenerate function automatic logic [7:0] f(input logic [3:0] x); logic [7:0] m[4]; m='{1,3,3,4}; return m[x[1:0]]; endfunction assign h=1;
endmodule
