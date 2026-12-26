module nm3c(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] \x.y ; always_ff @(posedge clk) \x.y <= a; nm3d x(clk, a, q); wire [7:0] k = \x.y ; endmodule
module nm3d(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] y; always_ff @(posedge clk) y <= y + a; assign q = y; endmodule
module nm3(input clk, input [7:0] a, output logic [7:0] q, r); nm3c u(clk, a, q); assign r = u.\x.y ; endmodule
