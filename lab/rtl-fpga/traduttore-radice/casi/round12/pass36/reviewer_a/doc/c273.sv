module t(input logic clk, input logic [15:0] a, input logic [95:0] e, output logic [15:0] q); always_ff @(posedge clk) q <= (a ** e) >> 1; endmodule
