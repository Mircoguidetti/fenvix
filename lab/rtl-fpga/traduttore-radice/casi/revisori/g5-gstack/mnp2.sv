module q(input clk, input we, input [2:0] a, input [2:0] ra, input [7:0] d, output [7:0] o);
  reg [7:0] m [0:4];
  always @(posedge clk) if (we) m[a] <= d;
  assign o = m[ra];
endmodule
