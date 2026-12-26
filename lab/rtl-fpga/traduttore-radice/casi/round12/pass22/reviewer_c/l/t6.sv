module t6(input clk, input [7:0] a, output logic [7:0] y); logic en; always_latch if (!clk) en = a[0]; wire g = clk & en; always_ff @(posedge g) y<=a; endmodule
