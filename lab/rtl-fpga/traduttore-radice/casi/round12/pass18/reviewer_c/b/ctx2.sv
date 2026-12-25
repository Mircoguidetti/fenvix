module t(input [3:0] a,b, input [2:0] n, output [7:0] p, q, r, s, output [31:0] v, output [15:0] w);
 assign p = 1'b1 << n; assign q = '1 << n; assign r = (a*b) >> 4; assign s = {1'b1 << n, a}; assign v = 2**n; assign w = 2'd2 ** n; endmodule
