module ch_z22(input x, input clk, output reg y); always @(posedge clk) y <= x === 1'bz; endmodule
module z22(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p); wire y; ch_z22 u(b, clk, y); always @(posedge clk) begin q <= y; p <= a; end endmodule
