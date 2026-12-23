module q(input clk, input we, input [3:0] a, input [3:0] ra, input [7:0] d, output [7:0] o, output [7:0] o2);
  reg [7:0] m [0:15]; reg [7:0] k;
  always @(posedge clk) if (we) m[a] <= d;
  always @(posedge clk) k <= m[ra];
  assign o = m[ra]; assign o2 = k;
endmodule
