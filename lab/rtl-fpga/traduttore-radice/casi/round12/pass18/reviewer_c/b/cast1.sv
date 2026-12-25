module t(input [3:0] a,b, input signed [3:0] s, u, output [7:0] o, p, q, r, output [4:0] v, output [15:0] w);
 assign o = 5'(a+b); assign p = 8'(a*b); assign q = int'(a+b); assign r = 8'(s+u); assign v = 5'(s-u)+a; assign w = 16'(signed'(a+b)); endmodule
