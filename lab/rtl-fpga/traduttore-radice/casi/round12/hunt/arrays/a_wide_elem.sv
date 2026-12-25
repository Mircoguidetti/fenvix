module a_wide_elem(input clk, input [1:0] i, j, input [6:0] b, input [99:0] d, output [99:0] o, output [7:0] p);
  logic [99:0] m [0:3];
  always_ff @(posedge clk) begin m[i] <= d; m[j][(b < 90 ? b : 7'd3) +: 9] <= d[8:0]; end
  assign o = m[j]; assign p = m[i][(b < 90 ? b : 7'd0) +: 8];
endmodule
