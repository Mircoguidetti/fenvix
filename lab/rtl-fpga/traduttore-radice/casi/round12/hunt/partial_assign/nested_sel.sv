module nested_sel(input clk, input [31:0] d, input [1:0] i, input [2:0] j, output [3:0] o, output logic [31:0] q);
  assign o = d[8*i +: 8][j[1:0] +: 4];
  always_ff @(posedge clk) q[8*i +: 8][j] <= d[0];
endmodule
