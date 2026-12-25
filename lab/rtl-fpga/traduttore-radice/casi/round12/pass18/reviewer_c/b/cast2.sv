module t(input [3:0] a,b, input signed [3:0] s, u, output [7:0] o, p, q, r, output [4:0] v, output [15:0] w);
 assign o = signed'(a) + s; assign p = unsigned'(s) + u; assign q = $signed(a+b); assign r = {a+b} + 8'd1; assign v = $unsigned(s-u); assign w = signed'({a,b}) * 2; endmodule
