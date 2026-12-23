module q(input clk, input we, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] k; reg [3:0] c;
  initial begin k[1:0] = 2'd2; k[3:2] = 2'd1; end
  always @(posedge clk) if (we) k <= x;
  always @(posedge clk) c <= x;
  assign o0 = k; assign o1 = c;
endmodule
