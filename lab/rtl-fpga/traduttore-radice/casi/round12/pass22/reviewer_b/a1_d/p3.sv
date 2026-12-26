module t(input clk, input [7:0] a, b, input c, output [15:0] y,e,y1,e1, y2, e2);
assign y = c ? a+b : $signed(4'sb1000); wire [15:0] s={8'd0,a}+{8'd0,b}; assign e= c? s : 16'd8;
assign y1 = c ? -8'sd1 : 4'sd1; assign e1 = c? 16'hffff:16'h1;
assign y2 = c ? 'x : '1; assign e2 = c ? 0 : 16'hffff;
endmodule
