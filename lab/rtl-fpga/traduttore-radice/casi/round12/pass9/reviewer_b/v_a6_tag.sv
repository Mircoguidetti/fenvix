module t(input clk, input [64:0] a, b, input [3:0] c, output o, p, output [3:0] q);
  logic [64:0] s; assign s = a - b;
  assign o = s[64] & c[0]; assign p = s[64] ^ c[1] ^ c[2]; assign q = {s[64], c[2:0]} ^ c;
endmodule
