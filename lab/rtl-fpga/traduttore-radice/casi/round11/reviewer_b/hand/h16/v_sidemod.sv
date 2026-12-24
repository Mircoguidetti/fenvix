//C clk=2
module v_sidemod(input clk, input [3:0] a, input b, output reg [3:0] q, output reg [3:0] n); initial n = 0; function logic f(input [3:0] x); n = n + 1; return x[0]; endfunction always @(posedge clk) q <= (b && f(a)) ? a : ~a; endmodule
