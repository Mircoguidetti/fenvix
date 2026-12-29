`define P(a,b) (d[a] ^ d[a+b])
module t(input [7:0] v, input [2:0] s, r, output y); wire [8:1] d=v; assign y=`P(s,r); endmodule
