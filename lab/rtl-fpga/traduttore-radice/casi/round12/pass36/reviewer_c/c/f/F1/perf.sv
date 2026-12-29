module t(input logic clk, input logic [7:0] a, output logic [7:0] y); int unsigned cyc; always_ff @(posedge clk) cyc++; always_ff @(posedge clk) y <= a + cyc[7:0]; endmodule
