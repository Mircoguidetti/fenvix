module drv(input [7:0] d, output [7:0] q); assign q = d; endmodule
module drvc(input clk, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) q <= d; endmodule
module t_w22(input clk, input [1:0] p, input [7:0] d, output logic [7:0] o); logic [4:1][7:0] m; always_ff @(posedge clk) m[p] <= d; assign o = m[4]; endmodule
