//C clk=2
module ic_ex180(input clk, input signed [2:0] a0, input [64:0] a1, input signed [89:0] a2, input [31:0] a3, output [4:0] ow3, output [0:0] ow4, output [4:0] ow5, output [69:0] ow6, output [7:0] ow8, output [39:0] ow9, output [69:0] ow10);
  logic signed [7:0] w0; assign w0 = (((8'(a0) >> a1[27:23]) - 8'(a0)) & 8'd0);
  logic [7:0] w1; assign w1 = {(((-(a2[49:47])) | w0[2:0]) >>> 3), {5{a3[21]}}};
  logic signed [32:0] w2; always_comb begin w2 = {(((~a3[30:1]) << a3[5:4]) - (~a1[64:35])), (-(a1[14:12]))}; if (((4'(a2 >> 40) == {4{1'b1}}) & (|a0[1:1]))) w2 = {24'(a0), 9'((w1) - 1)}; end
  logic [4:0] w3; assign w3 = (w1[5:1] % 5'd31);
  logic [0:0] w4; always_comb begin w4 = (~&a2[81:77]); if (((a3[5] || (!w2[28] != (w3[3] != a2[84]))) ^ ((w1[6:6] <= w2[27:27]) ~^ !a2[2]))) w4 = a2[12:12]; end
  logic [4:0] w5; assign w5 = 5'(a0);
  logic signed [69:0] w6; assign w6 = {70{1'b1}};
  logic [63:0] w7; assign w7 = {64{w3[2]}};
  logic [7:0] w8; assign w8 = 8'((w7) >>> 1);
  logic [39:0] w9; assign w9 = (!w1[5] ? 40'h42e16f9db5 : 40'(w0));
  logic [69:0] w10; assign w10 = 70'((w2) >>> 3);
  assign ow3 = w3, ow4 = w4, ow5 = w5, ow6 = w6, ow8 = w8, ow9 = w9, ow10 = w10;
endmodule
