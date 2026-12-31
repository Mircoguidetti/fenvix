// rows: v[r][i] with 3 rows
module n04(input logic clk, input logic [1:0] r, input logic [2:0] i, input logic d, input logic [1:0] rr, output logic [2:0][4:0] v, output logic x);
  always_ff @(posedge clk) v[r][i] <= d;
  assign x = v[rr][i];
endmodule
