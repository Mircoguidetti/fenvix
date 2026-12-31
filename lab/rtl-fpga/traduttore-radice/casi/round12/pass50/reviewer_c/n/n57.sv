module n57 (input logic clk, input logic [1:0] k, input logic c, i, input logic [1:0][2:0][1:0][7:0] d, output logic [7:0] y); always_ff @(posedge clk) if (k < 3) y <= d[i][k][c]; endmodule
