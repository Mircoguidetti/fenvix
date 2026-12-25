module drv(input [7:0] d, output [7:0] q); assign q = d; endmodule
module drvc(input clk, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) q <= d; endmodule
module t_w17(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m [4:11]; always_ff @(posedge clk) m[p] <= d; assign o = m[p+4]; endmodule
