module qb2(input clk, input [7:0] a, b, input signed [3:0] s, input signed [7:0] t, input [3:0] n, output e1, e2, e3, e4, e5, output [7:0] o);
wire [7:0] #0 y = a; assign e1 = 0; reg q; always @(a or b) q = ^a ^ ^b; assign e2 = q != ^{a, b}; wire z; assign z = &n ? 1'b1 : |n ? 1'b0 : n == 0; assign e3 = z != (n == 0 || n == 15); assign {e4,e5} = 0; assign o = 0;
endmodule
