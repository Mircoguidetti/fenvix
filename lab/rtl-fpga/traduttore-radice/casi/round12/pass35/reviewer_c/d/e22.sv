module t(input clk, input en, input [3:0] a, output logic [3:0] y); wire gclk; assign gclk = clk & en; logic [3:0] x; always @(posedge gclk) x <= a; always @(posedge clk) y <= x; endmodule
