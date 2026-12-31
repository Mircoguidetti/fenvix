//TOP top
module top(input clk, input [1:0] r, input [2:0] i, input a, output logic [14:0] y);
  logic [2:0][4:0] v;                       // three rows of five bits: r = 3 is no row
  always_ff @(posedge clk) v[r][i] <= a;
  assign y = v;
endmodule
