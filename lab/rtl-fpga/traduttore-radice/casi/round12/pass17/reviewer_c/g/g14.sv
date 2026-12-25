module t(input clk, input [3:0] d, output logic [3:0] o); logic en; always_latch if (!clk) en = d[0]; wire gc = clk & en; always @(posedge gc) o <= d; endmodule
