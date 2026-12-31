module w07(input logic clk, input logic [2:0] r, input logic i, input logic d, output logic [4:0][2:0] t); always_ff @(posedge clk) t[r][i +: 2] <= {d, ~d}; endmodule
