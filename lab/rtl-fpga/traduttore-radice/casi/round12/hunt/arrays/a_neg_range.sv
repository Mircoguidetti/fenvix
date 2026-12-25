module a_neg_range(input clk, input signed [2:0] i, k, input [7:0] d, output [7:0] o);
  logic [7:0] m [-3:3];
  always_ff @(posedge clk) m[i] <= d;
  assign o = m[k];
endmodule
