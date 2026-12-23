module q(input clk, input en, input [3:0] d, output reg [3:0] r, output [3:0] u2);
 reg [3:0] u, v, t; parameter P=4'd3; localparam L=4'd9; reg [3:0] w, x;
 always @(*) u = 4'd6;
 always_comb v = 4'd6;
 always @(*) w = P;
 always @(*) x = L;
 always @(u) t = 4'd4;
 assign u2 = u^v^w^x^t;
endmodule
