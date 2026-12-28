module t(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] m [4]; wire [7:0] w = a & ~a; always @(w) for (int i = 0; i < 4; i++) m[i] = i + 5; assign o = m[a[1:0]]; endmodule
