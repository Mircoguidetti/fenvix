module q(input clk, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] k;
  always @(posedge clk) k <= x[0] ? x : 4'bx;
  assign o0 = k; assign o1 = x[1] ? 4'bx : 4'd6;
endmodule
