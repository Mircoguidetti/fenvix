module c03(input logic clk, input logic [1:0] b, r, input logic [2:0] j, input logic [6:0] d, output logic [2:0][2:0][4:0][6:0] t);
  always_ff @(posedge clk) t[b][r][j] <= d;
endmodule
