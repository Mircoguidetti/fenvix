// b30 value in the child for an initial that reads
module s(input clk, input [3:0] a, output logic [3:0] q); always @(posedge clk) q <= a; endmodule
module t(input clk, input [3:0] a, output [3:0] y, output reg [3:0] r); logic [3:0] w = 4'd2; s u(clk, a, w); initial r = w; always @(posedge clk) r <= r + 1; assign y = w; endmodule
