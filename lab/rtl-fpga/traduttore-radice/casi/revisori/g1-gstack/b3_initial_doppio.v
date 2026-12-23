module q(input clk, input we, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] k = 4'd3; reg [3:0] c;
  initial k = 4'd6;
  always @(posedge clk) if (we) k <= x;
  always @(posedge clk) c <= x;
  assign o0 = k; assign o1 = c;
endmodule
