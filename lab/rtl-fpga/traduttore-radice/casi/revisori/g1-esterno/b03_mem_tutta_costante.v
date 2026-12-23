module q(input clk, input we, input [3:0] a, output [3:0] o, output [3:0] p, output reg [3:0] z);
  reg [3:0] m [0:1];
  always @(posedge clk) begin if (we) begin m[0] <= 4'd6; m[1] <= 4'd3; end z <= a; end
  assign o = m[0]; assign p = m[1];
endmodule
