module q(input clk, input [3:0] x, output reg [3:0] o0); // caffè
  always @(posedge clk) o0 <= x;
endmodule
