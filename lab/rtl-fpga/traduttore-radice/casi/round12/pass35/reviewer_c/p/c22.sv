module t(input clk, input c2, input [3:0] a, output logic [3:0] y); logic [3:0] r; always_latch if (clk) r = a; always @(posedge c2) y <= r; endmodule
