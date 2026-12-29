module t(input clk, input [3:0] a, output [3:0] y); let mx(p,q)=p>q?p:q; assign y=mx(a,4'd5); endmodule
