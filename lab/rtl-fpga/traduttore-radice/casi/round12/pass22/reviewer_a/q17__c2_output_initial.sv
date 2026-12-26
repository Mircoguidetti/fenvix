// c2 output initial
module t(input clk, input [7:0] a, output logic [7:0] g = 5, h); initial h = 5; always_ff @(posedge clk) if (a[0]) begin g <= a; h <= a; end endmodule
