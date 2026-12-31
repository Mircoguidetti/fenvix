module t(input clk, input [7:0] a, output logic [7:0] y);
 let mx(p,q) = p>q?p:q; assign y = mx(a, 8'd9);
endmodule
