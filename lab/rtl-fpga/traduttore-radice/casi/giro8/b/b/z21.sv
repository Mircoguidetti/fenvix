module ch_z21(input x, input clk, output reg y); always @(posedge clk) y <= x === 1'bz; endmodule
module z21(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p); wire x = a ? b : 1'bz; wire y; ch_z21 u(x, clk, y); always @(posedge clk) begin q <= y; p <= x; end endmodule
