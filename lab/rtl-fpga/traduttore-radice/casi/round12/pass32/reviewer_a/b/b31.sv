// b31 register of a register
module s(input clk, input [3:0] a, output logic [3:0] q); always @(posedge clk) q <= a; endmodule
module t(input clk, input [3:0] a, output [3:0] y, output reg [3:0] r); logic [3:0] w = 4'd2; logic [3:0] v = w; s u(clk, a, w); always @(posedge clk) v <= v ^ w; assign r = v; assign y = w; endmodule
