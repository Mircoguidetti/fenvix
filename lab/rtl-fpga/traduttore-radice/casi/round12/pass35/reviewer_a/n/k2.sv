`define P(a,b) (d[a+b] ^ d[a])
module t(input [7:0] v, input [2:0] s, r, output y); wire [8:1] d=v; assign y=`P(s,r); endmodule
