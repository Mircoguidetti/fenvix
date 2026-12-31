// 3 rows guarded
module n05(input logic clk, input logic [1:0] r, input logic [2:0] i, input logic d, output logic [2:0][7:0] v);
  always_ff @(posedge clk) if (r < 3) v[r][i] <= d;
endmodule
