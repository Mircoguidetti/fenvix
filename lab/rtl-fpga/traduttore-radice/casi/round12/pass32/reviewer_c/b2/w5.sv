module t(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] w; assign w = 8'd5; logic [7:0] x; assign x = w + 1; always @(x or w) o = a + w; endmodule
