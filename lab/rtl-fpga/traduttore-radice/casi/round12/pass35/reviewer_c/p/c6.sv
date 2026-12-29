module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] l; always_latch if (!clk) l = a; always @(posedge clk) y <= l; endmodule
