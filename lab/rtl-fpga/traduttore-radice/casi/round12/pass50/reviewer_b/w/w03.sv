module w03(input logic clk, input logic [2:0] r, input logic [2:0] d, output logic [14:0] t); always_ff @(posedge clk) t[r*3 +: 3] <= d; endmodule
