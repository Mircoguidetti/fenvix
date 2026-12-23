module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] a; reg [3:0] b; wire r; assign r = rst_n ? 1'b0 : 1'b1; wire s = rst_n ^ 1'b1;
  always @(posedge clk or posedge r) if (r) a <= 4'd5; else a <= x;
  always @(posedge clk or posedge s) if (s) b <= 4'd9; else b <= x;
  assign o0 = a; assign o1 = b;
endmodule
