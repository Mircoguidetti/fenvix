// t - -
module t(input [31:0] a, input [39:0] b, output [79:0] d); wire signed [3:0][7:0] sp; wire signed [31:0] p; typedef logic signed [7:0] s8; s8 [3:0] sq; assign sp = a, p = a, sq = a;
assign d = {32'(p[15:8]) != 32'h1, 40'(p)}; endmodule
