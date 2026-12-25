module a_offset(input clk, input [3:0] i, k, input [7:0] d, output [7:0] o);
  logic [7:0] m [12:5];
  always_ff @(posedge clk) m[i] <= d;
  assign o = m[k];
endmodule
