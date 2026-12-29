module t(input clk, input [7:0] a, b, output logic [3:0] n, output [7:0] s, m); wire [7:0] w = (a + b) ^ 8'h3; assign s = (a + b) + 1; assign m = (a+b) & a; always @(w) n = n + 1; endmodule
