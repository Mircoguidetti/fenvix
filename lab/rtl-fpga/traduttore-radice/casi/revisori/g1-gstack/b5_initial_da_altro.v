module q(input clk, input we, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] k = 4'd6; reg [3:0] c = k;
  always @(posedge clk) if (we) k <= x;
  always @(posedge clk) if (we) c <= x;
  assign o0 = k; assign o1 = c;
endmodule
