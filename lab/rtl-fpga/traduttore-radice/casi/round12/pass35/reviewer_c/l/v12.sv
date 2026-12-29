module t(input clk, input [7:0] a, output logic [15:0] y); logic signed [7:0] x; assign x = a; always @(posedge clk) y <= {x} >>> 2 | 16'(x) ^ 16'(signed'(a[3:0])) + $unsigned(x); endmodule
