// s12 latch gate
module t(input clk, input [7:0] a, output logic [7:0] g, h); logic en; always_latch if (!clk) en = a[0]; wire gc = clk & en; always_ff @(posedge gc) g <= a; always_ff @(negedge clk) h <= g; endmodule
