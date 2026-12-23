module tick_literals(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) q <= 'h1ff + 'd3 + 'b11 + 'o17 + 4 'd3;
endmodule

