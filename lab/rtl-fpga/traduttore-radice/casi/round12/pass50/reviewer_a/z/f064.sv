module t(input clk, input [7:0] a, output tri [7:0] y);
 assign y = a[0] ? a : 'z; assign y = a[0] ? 'z : ~a;
endmodule
