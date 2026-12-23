module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] a, b; wire n = !rst_n; wire nn = !n; wire nnn = !nn;
  always @(negedge clk or posedge nnn) if (nnn) a <= 4'd5; else a <= x;
  always @(negedge clk or negedge nn) if (~nn) b <= 4'd7; else b <= x;
  assign o0 = a; assign o1 = b;
endmodule
