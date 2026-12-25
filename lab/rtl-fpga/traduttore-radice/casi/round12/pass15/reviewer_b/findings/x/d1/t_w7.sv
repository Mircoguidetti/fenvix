module drv(input [7:0] d, output [7:0] q); assign q = d; endmodule
module drvc(input clk, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) q <= d; endmodule
module t_w7(input clk, input [1:0] p, input [1:0] d, output logic [7:0] o); logic [3:0][1:0] m; always_ff @(posedge clk) m[p+1] <= d; assign o = m; endmodule
