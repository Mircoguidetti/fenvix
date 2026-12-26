module q1(input signed [31:0] a, b, input [31:0] u, output [31:0] r); assign r = u + (a % b); endmodule
module q2(input signed [31:0] a, b, input [31:0] u, output r); assign r = (a < b) == u[0]; endmodule
module q3(input signed [15:0] a, input signed [31:0] b, input [31:0] u, output [31:0] r); assign r = u + (a / b); endmodule
module q4(input signed [15:0] a, input signed [31:0] b, input [31:0] u, output [31:0] r); assign r = u ^ (b >>> a[3:0]); endmodule
module q5(input signed [15:0] a, input signed [31:0] b, input [31:0] u, output logic [31:0] r); always_comb r = (u[0] ? a : u) + (b >>> 3); endmodule
module q6(input signed [15:0] a, input signed [31:0] b, input [31:0] u, output logic [31:0] r); always_comb case (b) u: r = 1; a: r = 2; default: r = 3; endcase endmodule
module q7(input signed [15:0] a, input signed [31:0] b, input [31:0] u, output [31:0] r); assign r = (a * a) / u + -a; endmodule
module q8(input signed [15:0] a, input signed [31:0] b, input [31:0] u, output [31:0] r, output s); assign r = {a} + b; assign s = b > {a}; endmodule
module q10(input signed [15:0] a, input signed [31:0] b, input [31:0] u, output logic [47:0] r); assign r = (a * b) + u; endmodule
module q11(input signed [15:0] a, input signed [31:0] b, input [31:0] u, output logic [47:0] r); assign r = u[3] ? (a >>> 2) : b[7:0]; endmodule
module q12(input signed [15:0] a, input signed [31:0] b, input [31:0] u, output logic [47:0] r); assign r = {48{1'b0}} | -(a / 16'sd3); endmodule
module q13(input signed [15:0] a, input signed [31:0] b, input [31:0] u, output logic [47:0] r); assign r = (a < b) + $signed(a[7:0]) - 1; endmodule
module q14(input signed [15:0] a, input signed [31:0] b, input [31:0] u, output logic [47:0] r); assign r = ~(a & b[15:0]) + $unsigned(a); endmodule
module q15(input signed [15:0] a, input signed [31:0] b, input [31:0] u, output logic [47:0] r); logic signed [7:0] t; always_comb begin t = a; t += b; t >>>= u[1:0]; r = t; r <<= 2; r -= a; end endmodule
module q16(input signed [15:0] a, input signed [31:0] b, input [31:0] u, output logic [47:0] r); always_comb begin r = a; r[20:3] = a; r[47 -: 8] += a; r = r ** 2; end endmodule
module q17(input signed [15:0] a, input signed [31:0] b, input [31:0] u, output logic [47:0] r); always_comb begin r = u + (b ** 2); r ^= u + (b >>> a[2:0]) ; end endmodule
module q18(input signed [15:0] a, input signed [31:0] b, input [31:0] u, output logic [47:0] r); assign r = u ** b; endmodule
module q19(input signed [15:0] a, input signed [31:0] b, input [31:0] u, output logic [47:0] r); assign r = (u[0] ? a ** 3 : u) ; endmodule
module q20(input signed [47:0] a, input signed [2:0] b, input [31:0] u, output logic [47:0] r); assign r = (u[0] ? a ** b : u) ; endmodule
