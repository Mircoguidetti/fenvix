module t(input clk, input [3:0] a, input [3:0] b, input [3:0] c, output [3:0] x, output [3:0] y, output logic [3:0] q);
  wand [3:0] x1; wor [3:0] y1; assign x1 = a; assign x1 = b; assign x1[2:0]=c[2:0]; assign y1 = a & b; assign y1 = c; assign y1 = {4{q[0]}};
  always_ff @(posedge clk) q <= x1 ^ y1 + q; assign x=x1; assign y=y1;
endmodule
