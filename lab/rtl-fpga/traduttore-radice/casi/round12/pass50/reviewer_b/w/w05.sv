module w05(input logic clk, input logic [2:0] r, input logic [1:0] d, output logic [4:0][2:0] t); always_ff @(posedge clk) t[r][2:1] <= d; endmodule
