// s9 posedge in comb derived ordering
module t(input clk, input [7:0] a, output logic [7:0] g, h); wire c2 = clk & a[0]; always_ff @(posedge clk) g <= a; always_ff @(posedge c2) h <= g; endmodule
