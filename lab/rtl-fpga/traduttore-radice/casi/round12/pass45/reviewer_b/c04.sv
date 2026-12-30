module lat2(input clk, en, d, output logic q); logic m; always_latch if (!clk) m <= en ? d : q; always_latch if (clk) q <= m; endmodule
module c04(input clk, en, input [3:0] d, output [3:0] q, output [3:0] r); lat2 u[3:0](.clk, .en, .d, .q); lat2 w[3:0](.clk(clk), .en(1'b1), .d(q ^ d), .q(r)); endmodule
