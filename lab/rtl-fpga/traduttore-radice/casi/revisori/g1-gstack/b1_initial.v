module q(input clk, input we, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] k; reg [3:0] c;
  initial begin k = 4'd6; c = 4'd9; end
  always @(posedge clk) if (we) k <= x;
  always @(posedge clk) c <= c + 4'd1;
  assign o0 = k; assign o1 = c;
endmodule
