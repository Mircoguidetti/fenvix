module r06(input logic clk, input logic [1:0] r, input logic [2:0] j, input logic [3:0] d, output logic [2:0][19:0] t);
  always_ff @(posedge clk) if (j < 5) t[r][4*j +: 4] <= d;
endmodule
