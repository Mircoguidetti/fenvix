module qa8(input clk, input [7:0] a, b, input signed [3:0] s, input signed [7:0] t, input [3:0] n, output e1, e2, e3, e4, e5, output [7:0] o);
wire [7:0] y = n[0] ? 'z : a; assign e1 = !n[0] && y != a; assign {e2,e3,e4,e5} = 0; assign o = 0;
endmodule
