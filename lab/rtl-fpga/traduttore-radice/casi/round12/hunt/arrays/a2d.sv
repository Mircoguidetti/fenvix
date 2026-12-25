module a2d(input clk, input [1:0] i, input [2:0] j, k, input [7:0] d, output [7:0] o, output logic [7:0] p);
  logic [7:0] m [0:2][0:4];
  always_ff @(posedge clk) begin m[i][j] <= d; p <= m[k[1:0]][j]; end
  assign o = m[i][k];
endmodule
