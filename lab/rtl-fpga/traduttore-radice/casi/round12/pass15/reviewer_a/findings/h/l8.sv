module t(input clk, f, input [2:0] p, input [7:0] a, d, output logic [7:0] o); logic [7:0] x; always @(edge clk) x <= d; assign o = x; endmodule
