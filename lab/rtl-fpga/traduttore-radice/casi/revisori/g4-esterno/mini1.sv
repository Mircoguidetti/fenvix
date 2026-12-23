module q(input clk, input we, input [1:0] a, input [1:0] ra, input [7:0] d, output [7:0] o);
  logic [3:0][7:0] m; initial m = 32'h01020304;
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign o = m[ra];
endmodule
