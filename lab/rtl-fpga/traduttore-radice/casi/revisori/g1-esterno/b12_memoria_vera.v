module q(input clk, input we, input [3:0] i, input [3:0] a, output [3:0] o, output reg [3:0] z);
  reg [3:0] m [0:15];
  always @(posedge clk) begin if (we) m[i] <= a; z <= a; end
  assign o = m[z];
endmodule
