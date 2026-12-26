module so(input [3:0] a, output [3:0] q); assign q = a ^ 4'h3; endmodule
module d13(input clk, input [3:0] a, output [7:0] y, output [3:0] z); logic [1:0][3:0] m = '0; logic [3:0] k = '0; so s(a, m[0]); so t(~a, m[1]); so u(m[0],k); assign y = m; assign z=k; endmodule
