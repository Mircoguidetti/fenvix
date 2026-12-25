module a_whole_copy(input clk, input s, input [1:0] i, input [7:0] d, output [7:0] o);
  logic [7:0] m [0:3], n [3:0];
  always_ff @(posedge clk) begin m[i] <= d; if (s) n <= m; end
  assign o = n[i];
endmodule
