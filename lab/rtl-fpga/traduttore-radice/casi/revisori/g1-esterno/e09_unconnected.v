`unconnected_drive pull1
module s(input clk, input [3:0] x, output reg [3:0] o); always @(posedge clk) o <= x; endmodule
module q(input clk, input we, input [3:0] a, output [3:0] o, output [3:0] p);
  s u(.clk(clk), .x(), .o(o)); s v(.clk(clk), .x(a), .o(p));
endmodule
