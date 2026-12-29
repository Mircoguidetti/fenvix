module t(input clk, input [3:0] a, output logic [3:0] y); wire [3:0] w; assign (strong0, weak1) w[0] = a[0]; assign w[3:1] = a[2:0]; always_ff @(posedge clk) y <= w; endmodule
