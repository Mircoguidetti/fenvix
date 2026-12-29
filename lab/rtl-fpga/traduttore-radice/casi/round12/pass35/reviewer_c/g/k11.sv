module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] x; assign x[1:0] = a[1:0], x[3:2] = a[1:0]; always_ff @(posedge clk) y <= x; bind t b u(.clk(clk), .a(x)); endmodule
module b(input clk, input [3:0] a); logic [3:0] z; always @(posedge clk) z <= a; endmodule
