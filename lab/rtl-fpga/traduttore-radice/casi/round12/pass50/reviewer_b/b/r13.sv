module r13(input logic clk, input logic [1:0] b, input logic [1:0] r, input logic [2:0] j, input logic [6:0] d, output logic [2:0][2:0][4:0][6:0] t);
  always_ff @(posedge clk) if (b < 3 && r < 3 && j < 5) t[b][r][j] <= d;
endmodule
