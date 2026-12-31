//C clk=2
module ic_ex65(input clk, input [2:0] a0, input [63:0] a1, input [127:0] a2, input signed [30:0] a3, output [69:0] ow1, output [0:0] ow4);
  logic [69:0] w0; assign w0 = (~(70'h1fc6035ab9ff99a2d5 | 70'(a1)));
  logic [69:0] w1; assign w1 = (-(((70'(a1) ^ (((a0[1] & (a2[31:31] > 1'h0)) ^ ((|a2[53:43]) ^ a2[88])) ? 70'(a0) : 70'(a3))) - ((a3[25:23] == {3{1'b1}}) ? 70'((a3) - 35) : (70'(a3) >> w0[62:56])))));
  logic signed [0:0] w2; always_ff @(posedge clk) w2 <= (a1[54:53] == 2'd0);
  logic [32:0] w3; assign w3 = {w0[18:13], 27'(w0 >> 9)};
  logic signed [0:0] w4; always_ff @(posedge clk) w4 <= a2[7];
  assign ow1 = w1, ow4 = w4;
endmodule
