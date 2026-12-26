module pb2(input clk, input [7:0] a, b, input signed [3:0] s, input signed [7:0] t, input [3:0] n, output e1, e2, e3, e4, e5, output [7:0] o);
wire [15:0] y = {s, s} >>> 1; assign e1 = y != 16'({s, s} >> 1); assign e2 = (s >>> 1) != $signed({s[3], s[3:1]}); wire [7:0] z = s >>> 1; assign e3 = z != {{5{s[3]}}, s[3:1]}; wire [7:0] w = (s >>> 1) + 8'd0; assign e4 = w != {5'd0, s[3:1]}; wire [7:0] x = b[0] ? s : a; assign e5 = x != (b[0] ? {4'd0, s} : a); assign o = 0;
endmodule
