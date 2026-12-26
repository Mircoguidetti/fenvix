module t(input clk, input signed [7:0] a, input [2:0] s, output [15:0] y, e, y1, e1, y2,e2);
assign y = a >>> s;  assign e = {{8{a[7]}},a} >> s | ({16{a[7]}} << (16-s));
assign y1 = {a >>> s}; assign e1 = {8'd0, a >>> s};
assign y2 = (a + 8'sd1) >>> 1; wire signed [15:0] w = a; wire signed [15:0] w1 = w+1; assign e2 = w1>>>1;
endmodule
